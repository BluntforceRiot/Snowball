"use client";
import {useEffect, useState} from "react";
type Standing = {id:number;rank:number;name:string;mode:"normal"|"hard";score:number};
type Scores = {mode:string;count:number;page:number;pages:number;entries:Standing[]};
const game = "https://bluntforceriot.github.io/Snowball/";

export default function Board() {
  const [query,setQuery]=useState({mode:"all",page:0});
  const [data,setData]=useState<Scores|null>(null);
  const [error,setError]=useState(false);
  useEffect(()=>{
    const abort=new AbortController();
    setData(null);setError(false);
    const timeout=setTimeout(()=>{abort.abort();setError(true)},12000);
    fetch("/api/scores?mode="+query.mode+"&page="+query.page,{signal:abort.signal,cache:"no-store"})
      .then(async r=>{if(!r.ok)throw Error(); const x=await r.json() as Scores;
        if(!Array.isArray(x?.entries))throw Error();
        if(!abort.signal.aborted)setData(x);})
      .catch(()=>{if(!abort.signal.aborted)setError(true)})
      .finally(()=>clearTimeout(timeout));
    return ()=>{abort.abort();clearTimeout(timeout)};
  },[query]);
  return <main>
    <div className="banner">
      <a href={game}><img src="/cover.png" width="1774" height="887" alt="Snowball. Santa bowls on a frozen lake beneath the northern lights."/></a>
      <div className="actions"><a href={game}>Play Snowball</a><a href={game+"downloads/"}>Downloads</a></div>
      <p>Finish ten frames and choose <strong>Yes, enter name</strong> to post your score. Use a nickname or first name of up to 12 letters.</p>
    </div>
    <section>
      <h1>World leaderboard</h1>
      <nav aria-label="Difficulty">{["all","normal","hard"].map(m=>
        <button key={m} aria-pressed={query.mode===m} onClick={()=>setQuery({mode:m,page:0})}>{m==="all"?"All scores":m==="normal"?"Normal":"Hard"}</button>)}</nav>
      <div className="scores" aria-live="polite">
      {error?<p>Can’t reach the leaderboard. Try refreshing.</p>:!data?<p>Loading scores…</p>:
        data.entries.length===0?<p>No scores yet. Be the first on the ice!</p>:
        <table><thead><tr><th>Rank</th><th>Bowler</th><th>Mode</th><th>Score</th></tr></thead>
        <tbody>{data.entries.map(s=><tr key={s.id}>
          <td className={s.rank<=3?"gold":""}>#{s.rank}</td><td><bdi>{s.name}</bdi></td>
          <td className={s.mode}>{s.mode==="hard"?"Hard":"Normal"}</td><td>{s.score}</td>
        </tr>)}</tbody></table>}
      </div>
      <div className="pagers">
       <button disabled={!data||data.page<1} onClick={()=>data&&setQuery({...query,page:data.page-1})}>Previous</button>
       <span>{data? (data.page+1)+" / "+data.pages : "—"}</span>
       <button disabled={!data||data.page>=data.pages-1} onClick={()=>data&&setQuery({...query,page:data.page+1})}>Next</button>
       <button onClick={()=>setQuery({...query})}>Refresh</button>
      </div>
      <p className="note">Sharing is optional. Each name on a device keeps its best game per mode. Equal scores share a rank.</p>
    </section>
  </main>;
}
