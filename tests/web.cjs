// Run after a web export. Requires playwright-core and installed Chrome.
const { chromium }=require('playwright-core')
const path=require('node:path')
const assert=require('node:assert')
;(async()=>{
 const b=await chromium.launch({channel:'chrome',headless:true,args:['--use-angle=d3d11','--enable-unsafe-swiftshader','--disable-dev-shm-usage']})
 try {
 const p=await b.newPage({viewport:{width:844,height:390},hasTouch:true,isMobile:true})
 const failures=[]
 p.on('console',m=>{console.log(m.type(),m.text().slice(0,200));if(m.type()==='error') failures.push(m.text())})
 p.on('pageerror',m=>{console.log('pageerror',m.message);failures.push(String(m))})
 if(!process.env.GAME_URL) await p.route('https://game.test/**',r=>{
 const file=path.basename(new URL(r.request().url()).pathname)
 return r.fulfill({path:path.resolve(__dirname,'../build/web',file)})
 })
 console.log("created");await p.goto(process.env.GAME_URL||'https://game.test/index.html')
 await p.waitForFunction(()=>!document.getElementById('status'),null,{timeout:180000,polling:300})
 console.log('started');await p.waitForTimeout(2500)
 await p.screenshot({path:'build/mobile.png'})
 const dev=await p.context().newCDPSession(p)
 await dev.send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x:800,y:343}]})
 await p.waitForTimeout(1300)
 await dev.send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]})
 await p.screenshot({path:'build/driving.png'})
 console.log('Runtime errors',failures.slice(0,6))
 assert.equal(failures.length,0)
 }finally{await b.close()}
})().catch(err=>{console.error(err);process.exitCode=1})
