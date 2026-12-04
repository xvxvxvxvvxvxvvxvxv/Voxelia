#!/usr/bin/env node
/* Prove del Voxeliaverse rifatto (9.1): le mappe vecchie, la Riva secca, le quattro Aldorie del «e se...», il finale.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_voxeliaverse.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
const H=``;
const PROVE=[
  ['mappe vecchie',`for(const[k,N,nb]of[['v20',24,4],['v40',48,11],['v51',48,12],['v60',72,25]]){const m=VVMAP[k];if(!m)throw new Error('manca '+k);if(m.N!==N)throw new Error(k+': N '+m.N);
      if(m.M.length!==N||m.M.some(r=>r.length!==N)||m.D.length!==N||m.D.some(r=>r.length!==N))throw new Error(k+': righe sbagliate');if(m.TB.length!==nb)throw new Error(k+': edifici '+m.TB.length);
      if(!m.np.length)throw new Error(k+': nessun personaggio');const c=m.M[m.sp[1]][m.sp[0]];if(c!=='0'&&c!=='4')throw new Error(k+': partenza su '+c);if(!m.col||!m.col.a)throw new Error(k+': colori')}`],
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
