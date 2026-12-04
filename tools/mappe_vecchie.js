#!/usr/bin/env node
/* 9.1 · Copia le mappe di Aldoria dalle versioni vecchie del gioco (cartella releases/) e le scrive come dati in
   src/voxeliaverse/8zzzzv_mappe.js, per le Aldorie del «e se...» del Voxeliaverse.
   Per ogni versione: apre la build, avvia una partita, entra in città e legge le caselle, le decorazioni, gli edifici,
   i posti dei personaggi, i cancelli, il punto di partenza e i colori. Nella 2.0 gli edifici non hanno ancora una
   descrizione: i blocchi di caselle 3 diventano edifici.
   Uso, dalla cartella del progetto:  node tools/mappe_vecchie.js   (poi sh build.sh)   */
const path=require('path'),fs=require('fs');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright');process.exit(2)}
const ROOT=path.resolve(__dirname,'..');
const VER=[['v20','2.0'],['v40','4.0'],['v51','5.1'],['v60','6.0']];
(async()=>{const b=await chromium.launch();const out={};
  for(const[k,v]of VER){const p=await b.newPage();const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto('file://'+path.join(ROOT,'releases','voxelia_v'+v+'.html'));await p.waitForTimeout(1500);
    const m=await p.evaluate(()=>{try{localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1')}catch(_){}try{SET.film=0;SET.cine=0}catch(_){}
      const g=s=>{try{return eval(s)}catch(_){return undefined}};
      if(typeof begin==='function')begin(1,null);else start(1);try{cl()}catch(_){}load('town');try{cl()}catch(_){}
      const NN=g('N'),MM=g('M'),DD=g('DEC'),TT=g('TB'),EE=g('ents')||[],Zt=g('Z.town'),Pp=g('P');
      const MS=MM.map(r=>r.map(c=>String(c)).join(''));
      const Dr=DD?DD.map(r=>r.map(c=>c&&c.length===1?c:' ').join('')):MS.map(r=>' '.repeat(NN));
      let TBL=TT?TT.map(o=>({x:o.x,y:o.y,w:o.w,h:o.h,st:o.st||null,wall:o.wall||null,roof:o.roof||null,ht:o.ht||null,to:o.to||null,dx:o.dx==null?null:o.dx})):[];
      if(!TT){const seen=new Set();for(let y=0;y<NN;y++)for(let x=0;x<NN;x++){if(MM[y][x]!==3||seen.has(y*NN+x))continue;let w=0,h=0;while(x+w<NN&&MM[y][x+w]===3)w++;while(y+h<NN&&MM[y+h][x]===3)h++;
        for(let j=y;j<y+h;j++)for(let i=x;i<x+w;i++)seen.add(j*NN+i);TBL.push({x,y,w,h,st:null,wall:null,roof:null,ht:null,to:null,dx:x+(w>>1)})}}
      const np=EE.filter(e=>e.k==='npc').map(e=>[e.nid||e.n||'?',Math.floor(e.px),Math.floor(e.py)]);
      const tbDoor=new Set(TBL.filter(o=>o.to).map(o=>o.dx+','+(o.y+o.h)));
      const gt=EE.filter(e=>e.k==='po'&&!tbDoor.has(Math.floor(e.px)+','+Math.floor(e.py))).map(e=>[Math.floor(e.px),Math.floor(e.py)]);
      const bd=EE.filter(e=>e.k==='board').map(e=>[Math.floor(e.px),Math.floor(e.py)]);
      return{N:NN,M:MS,D:Dr,TB:TBL,np,gt,bd,sp:[Math.floor(Pp.px),Math.floor(Pp.py)],col:{a:Zt.a,b:Zt.b,o:Zt.o||null,bg:Zt.bg||null}}});
    m.v=v;out[k]=m;console.log('✓ '+v+': '+m.N+'×'+m.N+', '+m.TB.length+' edifici, '+m.np.length+' personaggi, '+m.gt.length+' cancelli'+(err.length?' (errori: '+err.length+')':''));await p.close()}
  await b.close();
  const js='/* ================= 9.1 · Le mappe di Aldoria delle versioni vecchie =================\n'+
    '   Scritto da tools/mappe_vecchie.js: non modificare a mano. Una cifra per casella in M (0 terreno, 1 muro, 2 acqua,\n'+
    '   3 edificio, 4 strada, 6 decorazione), un carattere per casella in D (spazio = niente). */\n'+
    'const VVMAP='+JSON.stringify(out)+';\n';
  fs.writeFileSync(path.join(ROOT,'src','voxeliaverse','8zzzzv_mappe.js'),js);console.log('Scritto src/voxeliaverse/8zzzzv_mappe.js ('+Math.round(js.length/1024)+' KB)')})();
