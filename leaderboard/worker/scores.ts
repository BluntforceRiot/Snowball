// Each name and difficulty has a random, device-held editing key.
// Only its digest is stored. The public listing does not expose that digest.
export const PAGE_SIZE = 6;
const MODES = ["normal", "hard"];
const GAME = "https://bluntforceriot.github.io";
const LIMIT = 1600;
const MAX_WRITES = 32;
const windows = new Map<string, {until: number; count: number}>();

export function total(frames: unknown): number | null {
  if (!Array.isArray(frames) || frames.length !== 10) return null;
  const rolls: number[] = [], start: number[] = [];
  for (const [i, f] of frames.entries()) {
    if (!Array.isArray(f) || !f.length || f.length > 3 ||
        !f.every(n => Number.isInteger(n) && n >= 0 && n <= 10)) return null;
    const [a,b,c] = f;
    if (i < 9) {
      if (f.length !== (a === 10 ? 1 : 2) || (a < 10 && a+b > 10)) return null;
    } else {
      if (f.length < 2 || (a < 10 && a+b > 10)) return null;
      if (f.length !== (a+b >= 10 ? 3 : 2)) return null;
      if (a === 10 && b < 10 && b+c > 10) return null;
    }
    start.push(rolls.length);
    rolls.push(...f);
  }
  let sum=0;
  for (const [i, k] of start.entries()) {
    sum += rolls[k] + rolls[k+1];
    if (rolls[k] + rolls[k+1] >= 10) sum += rolls[k+2];
  }
  return sum;
}

export function cleanName(v: unknown): string | null {
  if (typeof v !== "string") return null;
  const name = v.trim().normalize("NFC");
  if (!/^\p{L}{1,12}$/u.test(name)) return null;
  const check = name.normalize("NFKD").replace(/\p{M}/gu,"").toLowerCase();
  if (/fuck|shit|bitch|cunt|nigg[ae]|fagg|porn|dickhead|asshole|^ass$|^admin$|^moderator$/.test(check)) return null;
  return name;
}

async function digest(value: string) {
  const bytes = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(bytes), n=>n.toString(16).padStart(2,"0")).join("");
}

// A short-lived, best-effort burst limit per edge process. No address in D1.
async function busy(req: Request, owner: string) {
  const now = Date.now();
  const ip = req.headers.get("cf-connecting-ip");
  const key = ip ? await digest(Math.floor(now/60000) + "/" + ip) : owner;
  if (windows.size > 1024) {
    for (const [k,v] of windows) if (v.until <= now) windows.delete(k);
    if (windows.size > 1024) windows.clear();
  }
  const w = windows.get(key);
  if (!w || w.until <= now) {
    windows.set(key,{count:1,until:now + 60000});
    return false;
  }
  return ++w.count > MAX_WRITES;
}

async function list(db: D1Database, mode: string, page: number, focus?: number) {
  const where = mode === "all" ? "" : " WHERE mode=?";
  const args = mode === "all" ? [] : [mode];
  const selection = " FROM standings" + where;
  const count = Number(await db.prepare("SELECT COUNT(*)" + selection).bind(...args).first<number>("COUNT(*)"));
  const pages = Math.max(1, Math.ceil(count / PAGE_SIZE));
  if (focus) {
    const pos=await db.prepare(
      "SELECT COUNT(*) AS n" + selection + (where ? " AND " : " WHERE ") +
      "(score > (SELECT score FROM standings WHERE id=?) OR (score = (SELECT score FROM standings WHERE id=?) AND id < ?))"
    ).bind(...args,focus,focus,focus).first<number>("n");
    page = Math.floor(Number(pos)/PAGE_SIZE);
  }
  page=Math.min(page,pages-1);
  const rows = (await db.prepare(
    "SELECT id,name,mode,score" + selection + " ORDER BY score DESC, id ASC LIMIT ? OFFSET ?"
  ).bind(...args,PAGE_SIZE,page * PAGE_SIZE).all<{id:number;name:string;mode:string;score:number}>()).results;
  // Ties share a rank, including when the tie crosses a page boundary.
  let rank=1;
  if (page && rows.length) rank += Number(await db.prepare(
    "SELECT COUNT(*) AS n"+selection+(where?" AND":" WHERE")+" score > ?"
  ).bind(...args,rows[0].score).first<number>("n"));
  const entries=rows.map((row,i)=>{
    if (i>0 && row.score!==rows[i-1].score) rank=page*PAGE_SIZE+i+1;
    return { ...row,rank };
  });
  return {mode, page, pages, count, entries};
}

export async function serveScores(request: Request, db: D1Database) {
  const url = new URL(request.url);
  const from = request.headers.get("origin");
  const headers = new Headers({
    "Cache-Control":"no-store", "Access-Control-Allow-Origin": GAME,
    "Access-Control-Allow-Headers":"Content-Type", "Access-Control-Allow-Methods":"GET, POST, OPTIONS",
    "Access-Control-Max-Age":"3600", "X-Content-Type-Options":"nosniff","Vary":"Origin",
  });
  const reply = (data: object,status=200) => Response.json(data,{status,headers});
  if (from && from !== GAME && from !== url.origin &&
      !(["localhost","127.0.0.1"].includes(url.hostname) && /^http:\/\/(localhost|127\.0\.0\.1):\d+$/.test(from))) {
    return reply({error:"origin"},403);
  }
  if (from) headers.set("Access-Control-Allow-Origin",from);
  if (request.method === "OPTIONS") return new Response(null,{status:204,headers});
  try {
    if (request.method === "GET") {
      const mode=url.searchParams.get("mode") ?? "all", page=Number(url.searchParams.get("page") ?? "0");
      if (![...MODES,"all"].includes(mode) || !Number.isSafeInteger(page) || page<0)
        return reply({error:"selection"},400);
      return reply(await list(db,mode,page));
    }
    if (request.method!=="POST") return reply({error:"method"},405);
    if (Number(request.headers.get("content-length"))>LIMIT) return reply({error:"length"},413);
    const reader=request.body?.getReader();
    if (!reader) return reply({error:"body"},400);
    const buffer=new Uint8Array(LIMIT);
    let used=0;
    for (;;) {
      const {value,done}=await reader.read();
      if (done) break;
      if (used+value.length>LIMIT) { await reader.cancel();return reply({error:"length"},413); }
      buffer.set(value,used);used+=value.length;
    }
    let data;
    try { data=JSON.parse(new TextDecoder().decode(buffer.subarray(0,used))); }
    catch { return reply({error:"body"},400); }
    if (!data || typeof data!=="object" || !MODES.includes(data.mode) ||
        typeof data.key!=="string" || !/^[0-9a-f]{64}$/.test(data.key)) return reply({error:"player"},400);
    const {mode}=data;
    const owner=await digest(data.key);
    if (await busy(request,owner)) return reply({error:"wait"},429);
    if (data.action==="remove") {
      await db.prepare("DELETE FROM standings WHERE owner=? AND mode=?").bind(owner,mode).run();
      return reply({removed:true});
    }
    if (data.action!=="post") return reply({error:"action"},400);
    const name=cleanName(data.name);
    if (!name) return reply({error:"name"},422);
    const score=total(data.frames);
    if (score===null || score!==data.score) return reply({error:"card"},422);
    const [write,record]=await db.batch<{id:number;score:number;name:string}>([
      db.prepare("INSERT INTO standings(owner,name,mode,score) VALUES(?,?,?,?) " +
          "ON CONFLICT(owner,mode) DO UPDATE SET score=excluded.score, name=excluded.name WHERE excluded.score>standings.score")
        .bind(owner,name,mode,score),
      db.prepare("SELECT id,score,name FROM standings WHERE owner=? AND mode=?").bind(owner,mode)
    ]);
    const saved=record.results[0];
    return reply({ ...await list(db,mode,0,saved.id), saved, improved:write.meta.changes>0 });
  } catch {
    return reply({error:"unavailable"},503);
  }
}
