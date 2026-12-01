#!/usr/bin/env node
/* Prove dell'Atto I · Le voci di Aldoria (8.18). Apre voxelia.html in un browser senza finestra, una pagina nuova per
   ogni prova, e fa girare il codice della prova dentro la pagina: la prova fallisce se lancia un errore o se la pagina
   ne lancia uno. Serve Playwright con Chromium (come tools/prova.js).
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_atto1.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
// una partita nuova della Storia, senza filmati né giro guidato
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;begin(1,null);try{cl()}catch(e){}`;
const PROVE=[
  ['stato nuovo',`${NUOVA}if(a1Fix().s!==0)throw new Error('il passo non parte da 0: '+a1Fix().s);save();const s=LS.get(SAVEK,null);if(!s||!s.p||!s.p.a1x)throw new Error('a1x non è nel salvataggio')`],
  ['vecchio salvataggio',`const c0=localStorage.getItem('voxelia_crown80');LS.set(SAVEK,{v:4,df:1,p:{st:1,sh:['tana'],lv:9}});localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;begin(1,LS.get(SAVEK,null));
    if(P.lv!==1||P.sh.length!==0)throw new Error('la partita vecchia si è aperta: livello '+P.lv+', frammenti '+P.sh.length);const el=$('a1old');if(!el||el.hidden||getComputedStyle(el).display==='none')throw new Error('manca l\\u2019avviso');
    if(localStorage.getItem('voxelia_crown80')!==c0)throw new Error('le schegge della Corona sono cambiate')`],
];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
