#!/usr/bin/env node
// sh build.sh && node tools/prova_mappa_controller.js
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const assert=require('node:assert/strict');
const FILE=process.env.VOXELIA_TEST_HTML||path.join(__dirname,'../voxelia.html');

(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH||undefined});
  try{
    for(const viewport of [{width:1280,height:800},{width:430,height:860}]){
      const touch=viewport.width<500;
      const p=await browser.newPage({viewport,hasTouch:touch,isMobile:touch,reducedMotion:'reduce'});
      const errors=[];p.on('pageerror',e=>errors.push(e.message));
      try{
        await p.addInitScript(()=>{
          window.testPad={id:'Xbox test',index:0,connected:true,mapping:'standard',
            axes:[0,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))};
          Object.defineProperty(navigator,'getGamepads',{value:()=>[testPad]});
        });
        await p.goto(pathToFileURL(FILE).href);
        await p.evaluate(()=>{
          localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');
          localStorage.setItem('voxelia_unl55',JSON.stringify({ow:1}));
          SET.film=0;SET.cine=0;SET.lang='it';D3.on=0;
          toMenu();owGo(1,null);for(let i=0;i<5;i++){try{introEnd()}catch(_){}try{cineSkip()}catch(_){}}
          cl();
        });
        const wait=(fn,arg)=>p.waitForFunction(fn,arg,{timeout:8000});
        const press=async n=>{
          await p.evaluate(n=>{testPad.buttons[n].pressed=true},n);await wait(n=>!!PAD.prev['b'+n],n);
          await p.evaluate(n=>{testPad.buttons[n].pressed=false},n);await wait(n=>!PAD.prev['b'+n],n);
        };
        await wait(()=>started&&Zk==='tw:0,0'&&PAD.g&&!PAD.ui);
        await press(8);await wait(()=>PM==='twmap'&&PAD.f?.id==='twmpick');
        await press(0);await wait(()=>TWM.pick&&!$('twmhelp').hidden);
        await press(15);await wait(()=>TWM.sel[0]===1&&TWM.sel[1]===0);
        await p.evaluate(()=>{testPad.axes[1]=-.9});await wait(()=>TWM.sel[1]===-1);
        await p.evaluate(()=>{testPad.axes[1]=0});await wait(()=>!PAD.nav);
        await press(0);await wait(()=>!TWM.pick&&P.tw.wp==='tw:1,-1');
        assert.equal(await p.evaluate(()=>LS.get(OWK,null)?.p?.tw?.wp),'tw:1,-1');
        await press(0);await wait(()=>TWM.pick);
        await press(13);await wait(()=>TWM.sel[1]===0);
        await press(1);await wait(()=>!TWM.pick&&PM==='twmap');
        assert.equal(await p.evaluate(()=>P.tw.wp),'tw:1,-1');
        await press(1);await wait(()=>!PAD.ui);
        await press(8);await wait(()=>PM==='twmap');
        await p.locator('#twmc').scrollIntoViewIfNeeded();
        const pt=await p.evaluate(()=>{
          const c=$('twmc'),r=c.getBoundingClientRect();
          return {x:r.left+r.width/2+TWM.z*r.width/c.width,y:r.top+r.height/2};
        });
        if(touch)await p.touchscreen.tap(pt.x,pt.y);else await p.mouse.click(pt.x,pt.y);
        await wait(()=>TWM.sel[0]===1&&TWM.sel[1]===0);
        await p.getByRole('button',{name:'Imposta come destinazione'}).click();
        await wait(()=>P.tw.wp==='tw:1,0');
        assert.deepEqual(errors,[]);
        console.log('✓ '+viewport.width+' px: selezione, bandierina persistente, Indietro e puntatore');
      }finally{await p.close()}
    }
  }finally{await browser.close()}
})().catch(err=>{console.error(err);process.exitCode=1});
