// Integration checks only touch a local preview with disposable test entries.
import assert from "node:assert/strict";
import {randomBytes} from 'node:crypto';
const endpoint="http://127.0.0.1:8792/api/scores", origin="https://bluntforceriot.github.io";
async function call(query="",data=null,status=200) {
 const res=await fetch(endpoint+query,{headers:{Origin:origin,"Content-Type":"text/plain"},method:data?"POST":"GET",body:data?JSON.stringify(data):undefined});
 const json=await res.json();
 assert.equal(res.status,status,JSON.stringify(json));
 assert.equal(res.headers.get('access-control-allow-origin'),origin);
 assert(!JSON.stringify(json).includes('"owner"'));assert(!JSON.stringify(json).includes('"key"'));
 return json;
}
const reg=(name,mode,pins)=>({action:"post",name,mode,key:randomBytes(32).toString("hex"),score:pins*10,frames:Array(10).fill([pins,0])});
const bowlers=["Mika","PJ","Gus","Lumi","Millie","Finn","Jo","Ivy","Nori"].map((name,i)=>reg(name,i%2?"hard":"normal",Math.min(4,10-i)));
const prior=await call();
try {
 const player=bowlers[0];
 await call("",{...player,name:"TwelvePlusOne"},422);
 await call("",{...player,score:300},422);
 await call("",{...player,frames:[]},422);
 await call("",{...player,mode:"practice"},400);
 const first=await call("",player);
 assert.equal(first.saved.score,40);
 assert(first.improved);
 let posted=await call("",{...player,frames:Array(10).fill([5,0]),score:50});
 assert.equal(posted.saved.id,first.saved.id);
 assert.equal(posted.saved.score,50);assert(posted.improved);
 posted=await call("",player);assert.equal(posted.saved.score,50);assert(!posted.improved);
 for(const b of bowlers.slice(1))await call("",b);
 const all=await call();
 assert.equal(all.count,prior.count+9);
 assert.equal(all.entries.length,6);
 assert.equal((await call("?mode=hard")).entries.every(r=>r.mode==="hard"),true);
 const last=await call("?mode=normal&page=10000");
 assert(last.entries.every(r=>r.mode==="normal"));
 if(!prior.count) {
  assert.deepEqual(all.entries.map(x=>x.rank),[1,2,2,2,2,2]);
  assert.deepEqual((await call("?page=1")).entries.map(x=>x.rank),[2,8,9]);
 }
 console.log("Validated score cards, names, upgrades, retry, ties, filtering and paging");
}finally{
 for(const b of bowlers)await call("",{...b,action:"remove"});
 assert.equal((await call()).count,prior.count);
 console.log("Removed test scores");
}
