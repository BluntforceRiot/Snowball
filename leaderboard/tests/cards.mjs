import test from 'node:test';
import assert from 'node:assert/strict';
import {total, cleanName} from '../worker/scores.ts';
const nine=Array.from({length:9},()=>[10]);
test("complete games and bonus rolls",()=>{
 assert.equal(total([...nine,[10,10,10]]),300);
 assert.equal(total([...nine,[10,4,6]]),284);
 assert.equal(total(Array.from({length:10},(_,i)=>i===9?[5,5,5]:[5,5])),150);
 assert.equal(total(Array(10).fill([0,0])),0);
 assert.equal(total([[10],[6,4],[10],[8,1],[1,9],[0,10],[6,2],[3,4],[3,6],[4,5]]),127);
 assert.equal(total([[10],[7,3],[9,0],[10],[0,8],[8,2],[0,6],[10],[10],[10,8,1]]),167);
});
test("reject incomplete games, extra throws and invalid racks",()=>{
 for(const card of [[],nine,[...nine,[10,10]],[...nine,[10,2,9]],[...nine,[10,8,10]],[...nine,[6,5,1]],[...nine,[3,3,2]],[...nine,[2,8]],[...nine,[0.1,9]],[...nine,[-1,1]],[...nine,["1",0]],Array(10).fill([10,0])]) assert.equal(total(card),null);
});
test("nickname rules",()=>{
 assert.equal(cleanName(" Mýra "),"Mýra");
 assert.equal(cleanName("abcdefghijkl"),"abcdefghijkl");
 assert.equal(cleanName("雪"),"雪");
 for(const v of ["","a-b","a1","two words","abcdefghijklm","admin","x@example.com",123]) assert.equal(cleanName(v),null);
});
