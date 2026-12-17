#!/usr/bin/env node
/* 9.0.3: PROVA DEI MODELLI CONTRO UN DISEGNO ESATTO. Ogni personaggio (tutte le schede, in 4 direzioni), ogni nemico e l'eroe con
   gli equipaggiamenti delle fazioni vengono disegnati due volte: come li disegna il gioco (i pezzi in ordine, dal fondo in avanti)
   e con un «ray tracing» esatto, che per ogni pixel guarda quale pezzo si vede davvero. Ogni pezzo ha un colore suo, così si
   contano i pixel in cui il gioco mostra il pezzo sbagliato (si saltano i bordi di un pixel e le facce che coincidono).
   La prova fallisce se un modello ha più di SOGLIA pixel sbagliati: un occhio che buca la barba, una corona coperta dai capelli,
   pezzi che si mescolano. Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_modelli.js [npc|nemici|eroe]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),SOGLIA=25;
const PARTI={npc:'npc',nemici:'enemy',eroe:'hero',natale:'natale'},SCELTA=process.argv[2]?[process.argv[2]]:Object.keys(PARTI);
(async()=>{const b=await chromium.launch();let ko=0;
  for(const n of SCELTA){const which=PARTI[n];if(!which){console.error('✗ parte sconosciuta: '+n);process.exit(1)}
    const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));await p.goto(FILE);await p.waitForTimeout(1200);
    let R=[];try{R=await p.evaluate(async(which)=>{localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;begin(1,null);try{cl()}catch(e){}
 const SC=6;// pixel per unità di schermo
 function check(L0,odd){const L=L0.filter(q=>q&&q.length>=7&&q[3]>0&&q[4]>0&&q[5]>0).map((q,i)=>{const r=q.slice();r[6]='#'+(i+1).toString(16).padStart(6,'0');return r});if(L.length<2)return null;
  const O=isoOrder(L,odd);
  let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9;for(const q of L){for(const[x,y,z]of[[q[0],q[1],q[2]],[q[0]+q[3],q[1]+q[4],q[2]+q[5]],[q[0]+q[3],q[1],q[2]],[q[0],q[1]+q[4],q[2]+q[5]],[q[0],q[1],q[2]+q[5]],[q[0]+q[3],q[1]+q[4],q[2]]]){const sx=(x-y)*32,sy=(x+y)*16-z;x0=Math.min(x0,sx);x1=Math.max(x1,sx);y0=Math.min(y0,sy);y1=Math.max(y1,sy)}}
  const W=Math.ceil((x1-x0)*SC)+4,H=Math.ceil((y1-y0)*SC)+4;const c=document.createElement('canvas');c.width=W;c.height=H;const q2=c.getContext('2d');
  const P=(x,y,z)=>[((x-y)*32-x0)*SC+2,((x+y)*16-z-y0)*SC+2];
  for(const q of O){const[x,y,z,w,d,h]=q;const a=[P(x+w,y,z+h),P(x+w,y,z),P(x+w,y+d,z),P(x,y+d,z),P(x,y+d,z+h),P(x,y,z+h)];q2.fillStyle=q[6];q2.beginPath();q2.moveTo(...a[0]);for(const v of a.slice(1))q2.lineTo(...v);q2.closePath();q2.fill()}
  const D=q2.getImageData(0,0,W,H).data;let bad=0,tot=0;const ex=[];const MK=new Uint8Array(W*H);
  for(let py=1;py<H-1;py++)for(let px=1;px<W-1;px++){const sx=(px+.5-2)/SC+x0,sy=(py+.5-2)/SC+y0;
    // il raggio verso l'osservatore: x=sx/64+t, y=-sx/64+t, z=32t-sy
    let best=-1,bt=-1e9,second=-1e9;
    for(let i=0;i<L.length;i++){const q=L[i];let lo=-1e9,hi=1e9;
      lo=Math.max(lo,q[0]-sx/64);hi=Math.min(hi,q[0]+q[3]-sx/64);lo=Math.max(lo,q[1]+sx/64);hi=Math.min(hi,q[1]+q[4]+sx/64);lo=Math.max(lo,(q[2]+sy)/32);hi=Math.min(hi,(q[2]+q[5]+sy)/32);
      if(hi>lo+1e-6){if(hi>bt){second=bt;bt=hi;best=i}else if(hi>second)second=hi}}
    const k=(py*W+px)*4;if(D[k+3]<255)continue;// bordo sfumato: si salta
    if(best<0)continue;if(bt-second<.0008)continue;// due facce allo stesso punto: indeciso, si salta
    // i pixel vicini devono essere dello stesso colore (niente bordi)
    const id=D[k]*65536+D[k+1]*256+D[k+2]-1;let edge=false;for(const o of[-4,4,-W*4,W*4]){const j=k+o;if(D[j]*65536+D[j+1]*256+D[j+2]-1!==id){edge=true;break}}if(edge)continue;
    tot++;if(id!==best){MK[py*W+px]=1;if(ex.length<3)ex.push([L0[id]&&L0[id].slice(0,7),L0[best]&&L0[best].slice(0,7)])}}
  for(let py=1;py<H-1;py++)for(let px=1;px<W-1;px++){const k=py*W+px;if(MK[k]&&MK[k-1]&&MK[k+1]&&MK[k-W]&&MK[k+W])bad++}
  return{bad,tot,ex}}
 const out=[];const pose=e=>{const L=e.m;return L.rg&&L.g?npcPose(L,e):L};const MODE=which;
 const run=(name,L,rots)=>{for(const r of rots){let R2;try{R2=r==null?L:rotL(L,r)}catch(_){continue}const res=check(R2,0);if(res&&res.bad)out.push([name+' r'+r,res.bad,res.tot,JSON.stringify(res.ex)])}};
 if(MODE==='npc'){const ids=[...new Set([...Object.keys(NPS),...Object.keys(NPCS)])];for(const id of ids){let e;try{e=mkNpc(id,5,5,{})}catch(_){continue}if(e&&e.m&&e.m.length>1){run(id,pose(e),[0,1,2,3]);if(typeof xmHat==='function'&&e.m.rg)run(id+' cappellino',xmHat(pose(e)),[0])}}}
 if(MODE==='natale'&&typeof XTREE!=='undefined')for(const[n,L]of[['albero',XTREE],['regali',XGIFT],['renna',XRENNA],['pupazzo',XPUPAZZO]])run(n,L,[0,1,2,3]);
 if(MODE==='enemy'){for(const k in E){const m=E[k]&&E[k].m;if(!m||!Array.isArray(m)||m.length<2)continue;let L=m;try{if(m.rg&&typeof rigPose==='function')L=rigPose(m,{id:1,nph:0,px:0,py:0,path:[],mvT:-9,atkT:-9,cdt:1,sp:1})}catch(_){L=m}run('E:'+k,L,[0,1,2,3])}}
 if(MODE==='hero'){const ap=apFix(APD);const tys=['','swd.helm.plate.kite','axe.hood.robe.buck','spr.crn.mail.pav','kat.hgua.cgua.tor','sci.hgil.cgil.rot','mzc.hcol.ccol.chi'];
   for(const ty of tys)for(const r of[-1,1,3])run('hero '+ty+' '+r,heroL(ap,r,r,Math.max(0,r),12,r,0,ty),[0,1,2,3]);
   // 10.1: il cappellino di Natale, sulla testa nuda e sopra gli elmi
   if(typeof xmHat==='function')for(const ty of tys)run('hero cappellino '+ty,xmHat(heroL(ap,1,1,1,12,1,0,ty)),[0,1,2,3])}
 return out},which)}catch(e){err.push(e.message.split('\n')[0])}
    const bad=R.filter(r=>r[1]>SOGLIA).sort((a,c)=>c[1]-a[1]);
    if(err.length||bad.length){ko=1;console.log('✗ '+n+(err.length?' — '+err.join(' | '):''));for(const r of bad.slice(0,12))console.log('   '+r[0]+': '+r[1]+' pixel sbagliati su '+r[2])}
    else console.log('✓ '+n+' — '+(R.length?R.length+' modelli con al massimo '+Math.max(...R.map(r=>r[1]))+' pixel di differenza':'tutti identici al disegno esatto'));await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+SCELTA.length+' prove).')})();
