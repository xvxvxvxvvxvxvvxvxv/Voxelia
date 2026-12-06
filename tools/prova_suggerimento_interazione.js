#!/usr/bin/env node
// sh build.sh && node tools/prova_suggerimento_interazione.js
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const assert=require('node:assert/strict');
(async()=>{
 const b=await chromium.launch({executablePath:process.env.CHROMIUM_PATH||undefined});
 try{
  const p=await b.newPage({viewport:{width:1280,height:800},reducedMotion:'reduce'});
  const errors=[];p.on('pageerror',e=>errors.push(e.message));
  await p.addInitScript(()=>{window.testPad={id:'Xbox test',index:0,connected:true,mapping:'standard',axes:[0,0,0,0],buttons:Array.from({length:17},()=>({pressed:false,value:0}))};Object.defineProperty(navigator,'getGamepads',{value:()=>[testPad]})});
  await p.goto(pathToFileURL(process.env.VOXELIA_TEST_HTML||path.join(__dirname,'../voxelia.html')).href);
  await p.evaluate(()=>{localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.tch=2;SET.wasd=1;SET.film=0;SET.cine=0;SET.lang='it';touchApply();D3.on=0;
    begin(1,null);try{cl()}catch(_){}load('town');P.path=[];P.tg=null;
    const k0=keycap;keycap=function(x,y,k){const f=g.fillText;g.fillText=function(s,...r){window.hintNow={text:s,kind:IT?.k,name:IT?.n||'',id:IT?.nid||IT?.to||'',mode:D3.act?'3D':'2D'};return f.call(this,s,...r)};try{return k0.apply(this,arguments)}finally{g.fillText=f}};});
  const wait=(f,a)=>p.waitForFunction(f,a,{timeout:15000});
  const near=async kind=>{await p.evaluate(k=>{const e=k==='po'?ents.find(e=>e.k==='po'&&e.st==='door'&&e.to==='in_tavern')||ents.find(e=>e.k==='po'&&e.st==='door'):ents.find(e=>e.k==='npc'&&e.nid==='ugo')||ents.find(e=>e.k==='npc');if(!e)throw Error('Missing '+k);P.px=e.px+.3;P.py=e.py+.3;P.path=[];P.tg=null;window.hintNow=null;},kind);await wait(k=>window.hintNow?.kind===k,kind)};
  const read=()=>p.evaluate(()=>({...hintNow,dev:KH.dev,connected:!!PAD.g,expected:khLab('use','R',false),mapping:padOf('use')}));
  await wait(()=>!!PAD.g&&!PAD.ui);
  const expectHint=async(kind,label,mode='2D')=>{
    await near(kind);
    const row=await read();
    assert.equal(row.mode,mode,kind);
    assert.equal(row.text,label,mode+' '+row.name+' ('+row.dev+')');
  };
  for(const kind of ['po','npc'])await expectHint(kind,'R');
  async function wakePad(){
    await p.evaluate(()=>{testPad.axes[0]=.8});await wait(()=>KH.dev==='pad');
    await p.evaluate(()=>{testPad.axes[0]=0});
  }
  await wakePad();
  for(const kind of ['po','npc'])await expectHint(kind,'X');
  await p.evaluate(()=>{padAssign('use','b5');});
  for(const kind of ['po','npc'])await expectHint(kind,'RB');
  await p.evaluate(()=>{testPad.id='DualSense test'});await wait(()=>PAD.ty==='ps');
  for(const kind of ['po','npc'])await expectHint(kind,'R1');
  await p.evaluate(()=>{D3.yaw=Math.PI/4;d3Toggle(1)});
  await wait(()=>!!D3.act);
  for(const kind of ['po','npc'])await expectHint(kind,'R1','3D');
  await p.evaluate(()=>{d3Toggle(0);kbAssign('use','u')});
  await p.keyboard.press('F9');await wait(()=>KH.dev==='kb');
  await expectHint('npc','U');
  await wakePad();await expectHint('npc','R1');
  await p.evaluate(()=>{SET.tch=1;touchApply()});
  await wait(()=>{const e=$('t-use');return e?.getClientRects().length&&e.querySelector('.t-use-key')?.textContent==='R1'});
  await p.evaluate(()=>{testPad.connected=false});
  await wait(()=>!PAD.g&&$('t-use').querySelector('.t-use-key').hidden);
  assert.ok(await p.evaluate(()=>!$('t-use').hidden));
  assert.deepEqual(errors,[]);
  console.log('✓ Porte e NPC: glifi Xbox e PlayStation, riassegnazione, 2D/3D, tastiera e touch');
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
