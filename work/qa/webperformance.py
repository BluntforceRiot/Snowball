from playwright.sync_api import sync_playwright
import json,sys,time
from pathlib import Path
stage=Path('work/qa')
with sync_playwright() as pw:
    flags=['--window-position=8500,9500','--window-size=1180,820','--enable-gpu','--ozone-platform=x11','--disable-backgrounding-occluded-windows','--disable-renderer-backgrounding','--disable-background-timer-throttling','--autoplay-policy=no-user-gesture-required']
    if 'egl' in sys.argv:
        flags+=['--use-gl=angle','--use-angle=gl']
    b=pw.chromium.launch(executable_path='/usr/bin/google-chrome',headless=False,args=flags)
    c=b.new_context(viewport={'width':1180,'height':820},has_touch=True,is_mobile=True,device_scale_factor=2)
    p=c.new_page()
    p.on("console",lambda m:print(m.type,m.text[:185],flush=True) if m.type!='debug' else None)
    p.on('pageerror',lambda m:print('problem',m,flush=True))
    p.set_default_timeout(30000)
    p.add_init_script("""()=>{
      window.m={draws:0,vertices:0,count:0,times:[],go:false};
      for(const k of ['drawElements','drawElementsInstanced','drawArrays','drawArraysInstanced']){
        const origin=WebGL2RenderingContext.prototype[k];
        WebGL2RenderingContext.prototype[k]=function(...v){
          const out=origin.apply(this,v);
          const x=window.m;
          if(x.go){
            x.draws++;
            x.vertices+=v[k.includes('Elements')?1:2]*(k.includes('Instanced')?v[v.length-1]:1);
          }
          return out;
        };
      }
      let last;
      const tick=(n)=>{
        if (window.m.go && last) {window.m.count++;window.m.times.push(n-last)}
        last=n; requestAnimationFrame(tick);
      };requestAnimationFrame(tick);
    }""".replace("()=>{","(function(){",1)+" )()")
    which = 'reference' if 'reference' in sys.argv else 'Snowball'
    p.goto('http://127.0.0.1:8777/'+which+'/')
    p.wait_for_function("!document.getElementById('status')",timeout=48000)
    p.wait_for_timeout(2350)
    gpu=p.evaluate("""() => {const cv=document.getElementById("canvas"), gl=cv.getContext('webgl2'), ext=gl.getExtension('WEBGL_debug_renderer_info'); return [cv.width,cv.height,ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL):'WebGL2'];}""")
    print('Renderer',gpu,flush=True)
    def tap(old,current,delay=360):
        if which == 'reference':
            x,y=old
            p.touchscreen.tap(x*1180/1600,(820-1180*9/16)/2+y*1180/1600)
        else:
            p.touchscreen.tap(*current)
        p.wait_for_timeout(delay)
    def stats(k,delay=4300):
        p.evaluate('window.m={draws:0,vertices:0,count:0,times:[],go:true}')
        p.wait_for_timeout(delay)
        s=p.evaluate('window.m.go=false; window.m')
        vals=sorted(s['times'])
        print(k,'n',s['count'],'frames/s',round(len(vals)*1000/sum(vals),2),'p95',round(vals[int(.95*len(vals))],2),'draws/frame',round(s['draws']/max(1,len(vals))),'tris/frame',round(s['vertices']/max(3,3*len(vals))),flush=True)
        p.screenshot(path=stage/('hw-'+which+'-'+k+'.png'),scale='css')
    tap((455,641),(380,658))
    tap((660,632),(365,591))
    tap((981,570),(815,541))
    tap((800,716),(590,682))
    tap((800,716),(590,682))
    tap((350,550),(259,430),1900)
    tap((1494,844),(1072,761),2100)
    stats('smooth')
    tap((1534,65),(1117,60))
    tap((800,420),(590,334))
    tap((659,628),(365,591))
    tap((810,346),(585,213))
    tap((803,717),(590,682))
    tap((804,727),(590,682))
    tap((800,323),(590,217),1350)
    stats('fast')
    tap((800,830),(514,752))
    stats('rolling')
    b.close()
