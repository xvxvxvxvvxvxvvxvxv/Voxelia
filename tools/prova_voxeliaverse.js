#!/usr/bin/env node
/* Prove del Voxeliaverse rifatto (9.1): le mappe vecchie, la Riva secca, le quattro Aldorie del «e se...», il finale.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_voxeliaverse.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
const H=`const f7=()=>{const o=cr80();o.cu9=Object.assign(o.cu9||{},{f7:1});LS.set(CRK80,o)};const arriva=e=>{const x=e.px|0,y=e.py|0;for(let a=-1;a<2;a++)for(let b=-1;b<2;b++){const u=x+a,v=y+b;if(u>=0&&v>=0&&u<N&&v<N&&WK(M[v][u])&&path(P.px|0,P.py|0,u,v).length)return true}return false};`;
const PROVE=[
  ['mappe vecchie',`for(const[k,N,nb]of[['v20',24,4],['v40',48,11],['v51',48,12],['v60',72,25]]){const m=VVMAP[k];if(!m)throw new Error('manca '+k);if(m.N!==N)throw new Error(k+': N '+m.N);
      if(m.M.length!==N||m.M.some(r=>r.length!==N)||m.D.length!==N||m.D.some(r=>r.length!==N))throw new Error(k+': righe sbagliate');if(m.TB.length!==nb)throw new Error(k+': edifici '+m.TB.length);
      if(!m.np.length)throw new Error(k+': nessun personaggio');const c=m.M[m.sp[1]][m.sp[0]];if(c!=='0'&&c!=='4')throw new Error(k+': partenza su '+c);if(!m.col||!m.col.a)throw new Error(k+': colori')}`],
  ['il Voxeliaverse di prima non c\\u2019è più',`${NUOVA}if(Z.vx2stanza)throw new Error('c\\u2019è ancora la stanza dietro la Corona');for(const f of['vx2Room','vxv','vx2Leave'])if(typeof window[f]!=='undefined'||(()=>{try{return eval('typeof '+f)!=='undefined'}catch(_){return false}})())throw new Error('c\\u2019è ancora '+f)`],
  ['dalla settima gemma alla Riva secca',`${NUOVA}${H}f7();cr7Sync();const g=CRGEM.find(q=>q.k==='settima');if(!g)throw new Error('manca la settima gemma');if(!/e se/i.test(g.d))throw new Error('la gemma parla ancora della stanza: '+g.d);g.go();await new Promise(r=>setTimeout(r,900));if(Zk!=='vvriva')throw new Error('si arriva in '+Zk)`],
  ['dopo il filmato alla Riva secca',`${NUOVA}${H}f7();f9After(false);await new Promise(r=>setTimeout(r,1200));if(Zk!=='vvriva')throw new Error('si arriva in '+Zk)`],
  ['la Riva secca',`${NUOVA}${H}f7();load('vvriva','town');const sf=ents.filter(e=>e.nid==='senzaforma');if(sf.length!==1)throw new Error('uomo senza forma: '+sf.length);const P5=ents.filter(e=>e.k==='vvp');if(P5.length!==5)throw new Error('porte: '+P5.length);
      for(const r of['ciamb','pietra','thal','occhi','menu'])if(!P5.some(e=>e.r===r))throw new Error('manca la porta '+r);for(const e of[...P5,sf[0]])if(!arriva(e))throw new Error('non si raggiunge '+(e.r||e.nid));P.px=7.5;P.py=7.5;for(let i=0;i<3;i++)upd(1/30);draw()`],
  ['senza libro le porte sono chiuse',`${NUOVA}${H}f7();P.alc={lib:0};load('vvriva','town');const e=ents.find(q=>q.k==='vvp'&&q.r==='ciamb');const detti=[],m0=msg;msg=x=>{detti.push(x);m0(x)};act(e);await new Promise(r=>setTimeout(r,500));if(Zk!=='vvriva')throw new Error('si entra senza libro');if(!detti.some(x=>/libro/i.test(x)))throw new Error('manca il messaggio del libro')`],
  ['la porta del menu',`${NUOVA}${H}f7();load('vvriva','town');act(ents.find(q=>q.k==='vvp'&&q.r==='menu'));await new Promise(r=>setTimeout(r,500));if(started)throw new Error('non torna al menu')`],
  //__ALTRE__
];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
