#!/usr/bin/env node
/* 10.1: PROVA DEL NATALE. Il gioco si apre con l'orologio fermo su date diverse e si controlla che il tema natalizio ci sia solo
   in dicembre (o con ?natale=1), che il primo gennaio sparisca da solo, che il cappellino si scelga solo in dicembre e che i titoli
   delle feste e dei veterani arrivino quando devono, senza indossarsi da soli. Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_natale.js */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html');
const CASI=[
  ['prima dell’anniversario dopo il 29 febbraio','2024-12-19T23:59:00','',{on:1,no:['vet1']},{voxelia_dal:'"2023-12-20"'}],
  ['anniversario a mezzanotte','2026-12-20T00:00:00','',{on:1,tit:['vet1']},{voxelia_dal:'"2025-12-20"'}],
  // [nome, data, indirizzo, cosa ci si aspetta, localStorage iniziale]
  ['17 dicembre','2026-12-17T10:00:00','',{on:1,tit:['dal2026','xm2026']}],
  ['vigilia','2026-12-24T21:00:00','',{on:1,tit:['xm2026','vig2026']}],
  ['10 gennaio: tutto spento','2027-01-10T10:00:00','',{on:0,tit:[],no:['xm2027']}],
  ['capodanno','2027-01-01T10:00:00','',{on:0,tit:['cap2027']}],
  ['marzo con ?natale=1','2027-03-02T10:00:00','?natale=1',{on:1}],
  ['veterano di due anni','2026-12-20T10:00:00','',{on:1,tit:['dal2024','vet1','vet2']},{voxelia_dal:'"2024-11-30"'}],
  ['secondo dicembre','2027-12-05T10:00:00','',{on:1,tit:['xm2027','xmvet']},{voxelia_feste:'{"y":[2026],"g":{},"d":{}}'}]];
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[nome,data,q,att,ls]of CASI){const ctx=await b.newContext({viewport:{width:1280,height:720}}),p=await ctx.newPage();const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.clock.setFixedTime(new Date(data));if(ls)await p.addInitScript(o=>{for(const k in o)localStorage.setItem(k,o[k])},ls);
    await p.goto(FILE+q);await p.waitForTimeout(1500);let r={};
    try{r=await p.evaluate(async()=>{const r={cls:document.documentElement.classList.contains('xmas')};music('menu');r.mus=AU.want;openLook();r.look=/Cappellino|Santa hat/.test($('look').innerHTML);closeLook();
      localStorage.setItem('voxelia_tour','1');localStorage.setItem('voxelia_intro','1');SET.film=0;SET.cine=0;begin(1,null);try{cl()}catch(e){}await new Promise(z=>setTimeout(z,3200));
      r.ents=ents.filter(e=>e.k.startsWith('xm')).length;r.snow=ZZ.__xa!=null;r.tit=Object.keys(P.tit48&&P.tit48.own||{});r.on=P.tit48&&P.tit48.on||'';
      const a=apFix(Object.assign({},APD,{xh:1}));r.hat=heroL(a,-1,-1,0,3,-1,0,eqTy({})).some(x=>x[6]==='#xh');
      const g0=P.g;if(r.ents){act(ents.find(e=>e.k==='xmg'));r.gift=P.g>g0;const g1=P.g;act(ents.find(e=>e.k==='xmg'));r.gift2=P.g>g1}return r})}catch(e){err.push(e.message.split('\n')[0])}
    const F=[];const on=!!att.on;
    if(r.cls!==on)F.push('tema '+(on?'spento':'acceso'));if((r.mus==='xm_menu')!==on)F.push('musica del menu: '+r.mus);if(r.look!==on)F.push('pulsante del cappellino '+(on?'assente':'presente'));
    if(r.hat!==on)F.push('cappellino '+(on?'non disegnato':'disegnato fuori stagione'));if(on&&!(r.ents>=4&&r.snow))F.push('in città mancano albero, renne o neve');if(!on&&(r.ents||r.snow))F.push('decorazioni fuori stagione');
    if(on&&(!r.gift||r.gift2))F.push('il regalo non è uno al giorno');
    for(const id of att.tit||[])if(!(r.tit||[]).includes(id))F.push('manca il titolo '+id);for(const id of att.no||[])if((r.tit||[]).includes(id))F.push('titolo di troppo '+id);
    if(r.on)F.push('titolo indossato senza sceglierlo: '+r.on);if(err.length)F.push(err.join(' | '));
    if(F.length){ko=1;console.log('✗ '+nome+' — '+F.join('; '))}else console.log('✓ '+nome);await ctx.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+CASI.length+' prove).')})();
