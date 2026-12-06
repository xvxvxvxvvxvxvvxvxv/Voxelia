#!/usr/bin/env node
// sh build.sh && node tools/prova_controller.js
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const assert=require('node:assert/strict');
const FILE=pathToFileURL(path.resolve(__dirname,'../voxelia.html')).href;
const profiles=[
  ['telefono',true,430,860],
  ['telefono orizzontale',true,640,320],
  ['desktop (ruota)',false,1280,800],
  ['desktop (barra)',false,1280,800,true],
];
async function prova(browser,[nome,touch,width,height,oldbar]){
  const page=await browser.newPage({viewport:{width,height},hasTouch:touch,isMobile:touch,reducedMotion:'reduce'});
  const errors=[];page.on('pageerror',e=>errors.push(e.message));
  try{
    await page.addInitScript(()=>{
      window.testPad={id:'Xbox test',index:0,connected:false,mapping:'standard',
        axes:[0,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))};
      Object.defineProperty(navigator,'getGamepads',{value:()=>[testPad]});
    });
    await page.goto(FILE);
    await page.evaluate(({oldbar})=>{
      localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');
      SET.tch=0;SET.film=0;SET.cine=0;SET.lang='it';SET.oldbar=oldbar?1:0;SET.rw=1;D3.on=0;
      begin(1,null);try{cl()}catch(_){}load('town');touchApply();
      P.skl[SKL[0].id]=1;P.a3={s:0,ph:{}};skBar();
    },{oldbar});
    const id=touch?'tmn':oldbar?'bar':'ruota';
    const wait=(fn,arg)=>page.waitForFunction(fn,arg,{timeout:5000});
    const visible=x=>page.evaluate(x=>padVis(x),x);
    const press=async n=>{
      await page.evaluate(n=>{testPad.buttons[n].pressed=true},n);
      await wait(n=>!!PAD.prev['b'+n],n);
      await page.evaluate(n=>{testPad.buttons[n].pressed=false},n);
      await wait(n=>!PAD.prev['b'+n],n);
    };
    const open=async()=>{await press(13);
      try{await wait(id=>PAD.hud===id&&padRoot().id===id&&padFocusOk(),id)}
      catch(e){console.error(nome,await page.evaluate(id=>({hud:PAD.hud,ui:PAD.ui,root:padRoot().id,body:document.body.className,rw:SET.rw,style:$(id).style.cssText,disp:getComputedStyle($(id)).display,focus:PAD.f?.outerHTML.slice(0,200),cands:padCands().length}),id));throw e}};
    const closed=()=>wait(()=>!PAD.hud&&!PAD.ui);
    if(touch){
      await wait(()=>!!TCH.on&&padVis('t-menu')&&padVis('t-area'));
      assert.equal(await visible('ruota'),false);
      await page.evaluate(()=>{TCH.jid=5;TCH.mag=1;TCH.jx=1});
    }else{
      assert.equal(await visible(id),true);
    }
    await page.evaluate(()=>{testPad.connected=true;testPad.axes[0]=.8});
    await wait(()=>!!padDir());
    if(touch){
      assert.deepEqual(await page.evaluate(()=>['tjz','t-area','t-lunge','t-dodge','t-pot','t-menu'].filter(padVis)),[]);
      assert.equal(await page.evaluate(()=>TCH.jid),null);
      assert.equal(await page.locator('#tsk button:visible').count(),0);
    }
    assert.equal(await visible(id),false);
    await page.evaluate(()=>{testPad.axes[0]=0});
    await open();
    const buttons=await page.evaluate(()=>padCands().map(({el})=>[el.textContent,el.getAttribute('onclick')]));
    assert.ok(buttons.some(([text,action])=>text.includes('Zaino')||action==="tog('inv')"),JSON.stringify(buttons));
    await press(15);
    assert.ok(await page.evaluate(()=>padFocusOk()));
    await press(1);await closed();
    assert.equal(await visible(id),false);
    assert.equal(await page.evaluate(()=>SET.rw),1);
    // Conferma un pulsante realmente visibile e riporta il focus alla sua finestra.
    await open();
    await page.evaluate(()=>{const e=padCands().find(({el})=>el.textContent.includes('Zaino')||el.getAttribute('onclick')==="tog('inv')");padFocus(e.el)});
    await press(0);
    await wait(()=>!PAD.hud&&PM==='inv'&&padRoot().id==='pn');
    await press(1);await closed();
    if(touch){
      await open();
      await wait(()=>padCands().some(({el})=>el.textContent.includes('Phobes')));
      await page.evaluate(()=>{const e=padCands().find(({el})=>el.textContent.includes('Phobes'));padFocus(e.el)});
      await press(0);await closed();
      assert.ok(await page.evaluate(()=>P.skc.phobes>t));
      await open();await page.mouse.click(5,height-5);await closed();
      // Il joystick e la pozione restano disponibili con un pad privo di assi e senza tasto pozione.
      await page.evaluate(()=>{testPad.axes=[];testPad.buttons=testPad.buttons.slice(0,12);testPad.mapping='';testPad.id='Generic test'});
      await wait(()=>padVis('tjz')&&padVis('t-pot')&&!padVis('t-area'));
      await page.evaluate(()=>{testPad.mapping='standard';testPad.id='Xbox test';testPad.buttons=Array.from({length:17},()=>({pressed:false,value:0}))});
      await wait(()=>!padVis('t-pot'));
    }else if(!oldbar){
      await page.evaluate(()=>{SET.rw=0;wheelApply()});
      await open();await press(1);await closed();
      assert.equal(await page.evaluate(()=>SET.rw),0);
      await page.evaluate(()=>{SET.rw=1;wheelApply()});
    }
    await open();
    await page.evaluate(()=>{testPad.connected=false});
    await wait(id=>!PAD.g&&!PAD.hud&&padVis(id),touch?'t-menu':id);
    assert.equal(await visible(touch?'tmn':'hude'),false);
    assert.deepEqual(errors,[]);
    console.log('✓ '+nome+': menu rapido, conferma, indietro e ripristino alla disconnessione');
  }finally{await page.close()}
}
(async()=>{
  const browser=await chromium.launch();
  try{for(const profile of profiles.filter(p=>p[0].includes(process.argv[2]||'')))await prova(browser,profile)}
  finally{await browser.close()}
})().catch(err=>{console.error(err);process.exitCode=1});
