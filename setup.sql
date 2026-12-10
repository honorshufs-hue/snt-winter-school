-- Supabase SQL Editor에서 1회 실행. 기존 테이블 삭제 없음.
create table if not exists public.snt_registrations (
 ref text primary key, student text not null, school text not null, grade text not null,
 phone text not null, payer text not null, courses jsonb not null,
 subtotal integer not null check (subtotal>0), discount integer not null check(discount>=0),
 total integer not null check(total=subtotal-discount and total>0), consent boolean not null check(consent),
 status text not null default 'pending' check(status in ('pending','paid')),
 created_at timestamptz not null default now(), paid_at timestamptz
);
alter table public.snt_registrations enable row level security;
revoke all on public.snt_registrations from public, anon, authenticated;
grant select,insert,update on public.snt_registrations to service_role;
create table if not exists public.snt_login_attempts (key text primary key, window_start timestamptz not null, attempts integer not null);
alter table public.snt_login_attempts enable row level security;
revoke all on public.snt_login_attempts from public, anon, authenticated;
create or replace function public.snt_login_attempt(p_key text) returns boolean language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
 delete from public.snt_login_attempts where window_start < now()-interval '1 day';
 insert into public.snt_login_attempts as a (key,window_start,attempts) values(p_key,now(),1)
 on conflict(key) do update set attempts=case when a.window_start<now()-interval '15 minutes' then 1 else a.attempts+1 end,
 window_start=case when a.window_start<now()-interval '15 minutes' then now() else a.window_start end returning attempts into n;
 return n<=8;
end;$$;
revoke all on function public.snt_login_attempt(text) from public, anon, authenticated;
grant execute on function public.snt_login_attempt(text) to service_role;
