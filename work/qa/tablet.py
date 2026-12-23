import sys,time,os,traceback
from pathlib import Path
from playwright.sync_api import sync_playwright
name=sys.argv[1]
root=Path(os.environ.get('SNOWBALL_TEST_DIR') or 'work/qa')
with sync_playwright() as pw:
    opts={'headless': True}
    if name=='chromium':
        opts['executable_path']='/usr/bin/google-chrome'
        opts['args']=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader','--autoplay-policy=no-user-gesture-required']
    browser=getattr(pw,name).launch(**opts)
    context=browser.new_context(is_mobile=True,has_touch=True,viewport={'width':1024,'height':768},device_scale_factor=1)
    page=context.new_page()
    page.on('console',lambda m: print(m.type,m.text[:400],flush=True) if m.type not in ['debug'] else None)
    page.on('pageerror',lambda m: print('pageerror',str(m)[:450],flush=True))
    page.on('requestfailed',lambda r: print('failed',r.url,r.failure,flush=True))
    page.on('crash',lambda p: print('page crashed',flush=True))
    page.set_default_timeout(35000)
    def snap(tag):
        page.screenshot(path=root/(name+'-'+tag+'.png'), timeout=18000)
        print('captured',tag,round(time.monotonic()-start,2),flush=True)
    def tap(x,y):
        page.touchscreen.tap(x,y)
        page.wait_for_timeout(725)
    start=time.monotonic()
    try:
        page.goto(os.environ.get("SNOWBALL_URL", "http://127.0.0.1:8777/Snowball/"),wait_until='domcontentloaded')
        page.wait_for_function("!document.getElementById('status')",timeout=45000)
        page.wait_for_timeout(2200)
        snap('title')
        tap(329,599)
        snap('settings')
        tap(317,541)
        snap('graphics')
        tap(707,498)
        tap(512,620)
        tap(512,620)
        tap(225,402)
        page.wait_for_timeout(1800)
        snap('intro')
        tap(929,718)
        page.wait_for_timeout(1700)
        snap('play')
        tap(91,716)
        tap(938,716)
        snap('choice')
        tap(446,709)
        page.wait_for_timeout(1450)
        snap('action')
        page.wait_for_timeout(5500)
        snap('next')
        page.set_viewport_size({'width':768,'height':1024})
        page.wait_for_timeout(1600)
        snap('portrait')
        page.wait_for_function("!!navigator.serviceWorker.controller", timeout=25000)
        print("worker",page.evaluate("!!navigator.serviceWorker.controller"),flush=True)
        print('caches',page.evaluate("caches.keys()"),flush=True)
        context.set_offline(True)
        page.reload(wait_until='domcontentloaded',timeout=18000)
        page.wait_for_function("!document.getElementById('status')",timeout=28000)
        page.wait_for_timeout(1550)
        snap('offline')
    except Exception:
        traceback.print_exc()
        if not page.is_closed():
            snap('failed')
        raise
    finally:
        browser.close()
