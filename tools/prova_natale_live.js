#!/usr/bin/env node
// Verifica il tema senza ricaricare Aldoria: usare una build locale e un profilo temporaneo.
const assert=require('node:assert/strict');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright');
const url=pathToFileURL(path.resolve(__dirname,'../voxelia.html')).href;
const dec=new Date(2026,11,31,23,58),jan=new Date(2027,0,1,0,1);
async function run(){
 const b=await chromium.launch();
 try{
  const c=await b.newContext({viewport:{width:1280,height:800}}),p=await c.newPage(),errors=[];
  p.on('pageerror',e=>errors.push(e.message));
  await p.clock.install({time:dec});
  await p.addInitScript(()=>{localStorage.setItem('voxelia_set',JSON.stringify({cine:0,film:0,glx:0,xmas:1}));localStorage.setItem('voxelia_tour','1');localStorage.setItem('voxelia_intro','1')});
  await p.goto(url);
  await p.evaluate(()=>{if(document.querySelector('#mstory').hidden)mode('story')});
  await p.locator('button[onclick="newGame(1)"]').click();
  await p.waitForFunction(()=>started&&Zk==='town'&&ents.some(e=>e.k==='xmg')&&P.tit48?.own?.sil2026);
  const state=()=>p.evaluate(()=>({zone:Zk,props:ents.filter(e=>/^xm[tgrs]$/.test(e.k)).map(e=>e.k).sort(),theme:document.documentElement.classList.contains('xmas'),snow:!!ZZ.__xa,gold:P.g,gift:P.xmg,x:P.px,y:P.py,titles:Object.keys(P.tit48.own)}));
  const toggle=async checked=>{
   await p.keyboard.press('o');
   const gen=p.locator('button[onclick="setCat(\'gen\')"]');
   await gen.click();
   await p.locator('#s_xmas').setChecked(checked);
   await p.locator('#set .stx').click();
  };
  const initial=await state();
  const tree=await p.evaluate(()=>{const e=ents.find(e=>e.k==='xmt');const x=e.px|0,y=e.py|0;return{x,y,original:e.prevTile,blocked:blk(x+.5,y+.5)}});
  assert.equal(tree.blocked,true);
  await p.evaluate(()=>{const gift=ents.find(e=>e.k==='xmg');act(gift);cl();window.xmTestKeep={zone:ZZ,player:P,npc:ents.find(e=>e.k==='npc')}});
  const afterGift=await state();
  assert.ok(afterGift.gold>initial.gold&&afterGift.gift==='2026-12-31');
  await toggle(false);
  const off=await state();
  console.log('Christmas disabled in Aldoria:',off.props, 'collision:',await p.evaluate(({x,y})=>blk(x+.5,y+.5),tree));
  assert.deepEqual(off.props,[],'Christmas props stayed in Aldoria with the theme disabled');
  assert.equal(off.theme,false);assert.equal(off.snow,false);
  assert.equal(await p.evaluate(({x,y})=>blk(x+.5,y+.5),tree),false);
  assert.deepEqual(await p.evaluate(({x,y})=>[M[y][x],TOWNMAP.M[y][x]],tree),[tree.original,tree.original]);
  await toggle(true);
  const on=await state();
  assert.deepEqual(on.props,initial.props);
  assert.equal(on.theme,true);assert.equal(on.snow,true);
  await p.evaluate(()=>{act(ents.find(e=>e.k==='xmg'));cl()});
  assert.equal((await state()).gold,afterGift.gold,'A toggle made today’s gift available twice');
  assert.equal((await state()).gift,afterGift.gift);
  assert.equal(await p.evaluate(()=>ZZ===xmTestKeep.zone&&P===xmTestKeep.player&&(!xmTestKeep.npc||ents.includes(xmTestKeep.npc))),true,'An unrelated part of Aldoria was reloaded');
  await p.clock.setSystemTime(jan);
  await p.clock.fastForward(61000);
  await p.waitForFunction(()=>P.tit48.own.cap2027);
  const rolled=await state();
  assert.deepEqual(rolled.props,[]);assert.equal(rolled.theme,false);assert.equal(rolled.snow,false);
  assert.ok(rolled.titles.includes('sil2026')&&rolled.titles.includes('cap2027'));
  assert.equal(rolled.gift,afterGift.gift);assert.deepEqual([rolled.x,rolled.y],[initial.x,initial.y]);assert.deepEqual(errors,[]);
  console.log('PASS: toggle off/on, collision, one gift, intact hero/zone, and live New Year transition.');
 }finally{await b.close()}
}
run().catch(e=>{console.error(e);process.exitCode=1});
