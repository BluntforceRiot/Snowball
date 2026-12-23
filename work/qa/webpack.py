"""Adapt a single-thread Godot Web export for a self-contained Pages folder."""
import gzip, sys, shutil, json, hashlib
from pathlib import Path
src=Path(sys.argv[1])
dst=Path(sys.argv[2])
dst.mkdir(parents=True,exist_ok=True)
for f in src.iterdir():
    if f.is_file() and f.suffix!='.wasm':
        shutil.copy(f,dst/f.name)
binary=src/'index.wasm'
(dst/'index.engine.bin').write_bytes(gzip.compress(binary.read_bytes(),compresslevel=8,mtime=0))
p=dst/'index.js'
s=p.read_text()
marker='return fetch(file).then(function (response) {'
assert s.count(marker)==1
s=s.replace(marker,"""const request = file.endsWith('index.wasm')
            ? fetch(file.slice(0, -4) + 'engine.bin').then(function (packed) {
                if (!packed.ok) return packed;
                if (!window.DecompressionStream) throw Error("This browser needs an update to open Snowball. Try a recent version of Safari, Firefox or Chrome.");
                return new Response(packed.body.pipeThrough(new DecompressionStream('gzip')), {
                    headers: { 'Content-Type': 'application/wasm' }
                });
            })
            : fetch(file);
        return request.then(function (response) {""")
# Preserve crisp type on phones without allocating a 3x (or 4x) WebGL
# buffer. Scaling of the 3D layer is handled separately by the game.
ratio="GodotDisplayScreen.hidpi?window.devicePixelRatio||1:1"
assert s.count(ratio)==1
s=s.replace(ratio,"GodotDisplayScreen.hidpi?Math.min(window.devicePixelRatio||1,innerWidth*innerHeight<560000?2:1):1")
p.write_text(s)
p=dst/'index.manifest.json'
m=json.loads(p.read_text())
m.update(short_name='Snowball',orientation='any',scope='./',theme_color='#071834',display='standalone',id='./')
p.write_text(json.dumps(m,indent=2))
p=dst/'index.html'
s=p.read_text().replace('<title>Snowball</title>','''<title>Snowball</title>
    <meta name="description" content="Bowl against ten heckling snowmen under the northern lights. Play Snowball free in your browser, on iPhone or on iPad.">
    <meta property="og:type" content="website">
    <meta property="og:title" content="Snowball · Christmas bowling on Lake Superior">
    <meta property="og:description" content="Santa bowls. The snowmen heckle. Tap to play free.">
    <meta property="og:image" content="https://bluntforceriot.github.io/Snowball/downloads/images/snowball.png">
    <meta property="og:image:alt" content="Santa sends a green bowling ball down the ice toward three startled snowmen.">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="apple-mobile-web-app-title" content="Snowball">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <meta name="theme-color" content="#071834">
    <meta name="mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-capable" content="yes">''')
s=s.replace('''src="index.png"''','''src="index.180x180.png"''').replace('fullsize--true use-filter--true','fullsize--false use-filter--true')
s=s.replace('</style>','''body, #status {background:radial-gradient(ellipse at 50% -25%,#165568 0%,#0e2444 42%,#06142b 93%); color:#f6f7ed; font:600 17px system-ui,sans-serif;}
#status-splash {position:static; margin:0 auto; width:min(21vw,21vh,150px); height:auto;}
#status-progress {accent-color:#8eefdc; position:static; margin:22px auto; width:min(48vw,320px); height:10px;}
#status-notice {max-width:560px;}
#status h1 {font:italic 750 clamp(28px,6vh,57px) Georgia,serif; margin:12px auto 0; letter-spacing:-2px;}
</style>''')
s=s.replace('<progress id="status-progress">','<h1>Snowball</h1>\n\t\t\t<progress id="status-progress">')
s=s.replace("initial-scale=1.0","initial-scale=1.0, viewport-fit=cover")
s=s.replace("<noscript>",Path(__file__).with_name("screen.html").read_text()+"<noscript>")
p.write_text(s)
(dst/'.nojekyll').touch()
# Cache a coherent copy for subsequent offline starts, including navigations
# to the repository root. Scope cache updates to this single Pages project.
files=sorted(f.name for f in dst.iterdir() if f.is_file() and f.name not in ['index.service.worker.js','.nojekyll'])
digest=hashlib.sha256()
for name in files: digest.update((dst/name).read_bytes())
sw="""const prefix = 'snowball-' + self.registration.scope + '-';
const name = prefix + '%s';
const assets = %s;
const urls = new Set(assets.map(a => new URL(a, self.registration.scope).href));
self.addEventListener('install', event => event.waitUntil((async () => {
  const cache = await caches.open(name);
  await cache.addAll(assets.map(a => new Request(new URL(a,self.registration.scope), {cache:'reload'})));
  await self.skipWaiting();
})()));
self.addEventListener('activate', event => event.waitUntil((async () => {
  for (const key of await caches.keys()) {
    if (key.startsWith(prefix) && key !== name) await caches.delete(key);
  }
  await self.clients.claim();
})()));
self.addEventListener('fetch', event => {
  if(event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  url.search = ''; url.hash = '';
  if (url.href === self.registration.scope) url.pathname += 'index.html';
  if (!urls.has(url.href)) return;
  event.respondWith(caches.open(name).then(async cache =>
    (await cache.match(url.href)) || fetch(event.request)));
});
"""%(digest.hexdigest()[:14],json.dumps(files))
(dst/'index.service.worker.js').write_text(sw)
assert max(f.stat().st_size for f in dst.iterdir()) < 25*1024**2
print('Prepared',len(files),'assets',digest.hexdigest()[:14])

