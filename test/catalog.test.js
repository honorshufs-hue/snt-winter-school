import test from 'node:test';import assert from 'node:assert/strict';import {calculate} from '../public/catalog.js';
test('한 과목 할인 없음',()=>assert.equal(calculate(['kor']).total,340000));
test('국어 수학 2과목',()=>assert.deepEqual([calculate(['kor','math']).subtotal,calculate(['kor','math']).discount,calculate(['kor','math']).total],[930000,100000,830000]));
test('세 과목',()=>assert.equal(calculate(['kor','eng1','eng2']).total,870000));
test('중복 또는 임의 과목 거부',()=>{for(const ids of [[],['kor','kor'],['fake']])assert.throws(()=>calculate(ids));});
