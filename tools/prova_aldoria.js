#!/usr/bin/env node
/* Prove di Aldoria che cambia con la storia (9.0): le cinque fasi, il fiume che cala, lo scarico, le decorazioni,
   i personaggi, i terremoti e il libro della dimensione A502. Una pagina nuova per prova.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_aldoria.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
// fase(f): porta il salvataggio alla fase f e rientra in città
const H=`const fase=f=>{P.st=f>=2?5:f>=1?3:0;P.te=f>=3?2:0;if(f>=4)P.a88={s:7,b:{}};else delete P.a88;load('town','town');try{cl()}catch(_){}};
  const alv=t=>ents.filter(e=>e.k==='alv'&&(!t||e.t===t));const acqua=y=>{let n=0;for(let x=1;x<71;x++)if(x<53||x>56)n+=M[y][x]===2;return n};
  const arriva=(x,y)=>{if(!WK(M[y][x]))return false;return path(35,40,x,y).length>0};
  const vicino=e=>{const x=e.px|0,y=e.py|0;for(let a=-1;a<2;a++)for(let b=-1;b<2;b++)if(arriva(x+a,y+b))return true;return false};`;
const PROVE=[
  ['fiume · fase 0 pieno',`${NUOVA}${H}fase(0);if(alF()!==0)throw new Error('fase '+alF());for(let y=64;y<71;y++)if(acqua(y)!==66)throw new Error('riga '+y+': acqua '+acqua(y))`],
  ['fiume · fase 1 riva in secca',`${NUOVA}${H}fase(1);if(alF()!==1)throw new Error('fase '+alF());for(const y of[64,65])if(acqua(y))throw new Error('riga '+y+' ancora con acqua');if(acqua(68)!==66)throw new Error('il fiume è sparito troppo presto');
    if(ALRV.get(64*N+10)!=='sab')throw new Error('la riva non è sabbia');if(alv('barca').length<3)throw new Error('mancano le barche in secca')`],
  ['fiume · fase 3 fango e pozze',`${NUOVA}${H}fase(3);if(alF()!==3)throw new Error('fase '+alF());let w=0;for(let y=64;y<71;y++){if(acqua(y)===66)throw new Error('riga '+y+' ancora piena');w+=acqua(y)}
    if(w<4)throw new Error('mancano le pozze');if(alv('pesce').length<3)throw new Error('mancano i pesci morti');if(ALRV.get(67*N+20)!=='fan'&&M[67][20]!==2)throw new Error('il letto non è fango')`],
  ['fiume · fase 4 asciutto',`${NUOVA}${H}fase(4);if(alF()!==4)throw new Error('fase '+alF());for(let y=64;y<71;y++)if(acqua(y))throw new Error('riga '+y+' ancora con acqua');
    if(alv('sasso').length+alv('rifiuto').length+alv('erba').length<8)throw new Error('mancano sassi, immondizia ed erba');if(ALRV.get(67*N+20)!=='sec')throw new Error('il letto non è fango secco')`],
  ['fiume · lo scarico c\\u2019è sempre',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);if(alv('scarico').length!==1)throw new Error('fase '+f+': scarico '+alv('scarico').length)}`],
  ['fiume · il molo si raggiunge',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);if(!arriva(54,69))throw new Error('fase '+f+': il molo non si raggiunge')}`],
  ['fiume · si disegna',`${NUOVA}${H}const err=[];for(const f of[0,1,3,4]){fase(f);P.px=30.5;P.py=66.5;for(let i=0;i<3;i++)upd(1/30);draw()}`],
  ['fiume · niente fasi fuori dalla Storia',`${NUOVA}${H}fase(4);MODE='dim';if(alF()!==0)throw new Error('fase fuori dalla Storia: '+alF())`]];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
