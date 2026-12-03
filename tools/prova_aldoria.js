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
  const alv=t=>ents.filter(e=>(e.k==='alv'||e.k==='alg')&&(!t||e.t===t));const acqua=y=>{let n=0;for(let x=1;x<71;x++)if(x<53||x>56)n+=M[y][x]===2;return n};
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
  ['fiume · niente fasi fuori dalla Storia',`${NUOVA}${H}fase(4);MODE='dim';if(alF()!==0)throw new Error('fase fuori dalla Storia: '+alF())`],
  ['decorazioni · fase 0',`${NUOVA}${H}fase(0);if(alv('stA').length<6)throw new Error('stendardi di Aldric: '+alv('stA').length);if(alv('manifesto').length<3)throw new Error('mancano i manifesti');if(!alv('fiori').length)throw new Error('mancano i fiori al muro');
    for(const t of['oro','palco','candele','occhio','statua','memoriale','nomi','stM'])if(alv(t).length)throw new Error('in fase 0 c\\u2019è già '+t)`],
  ['decorazioni · fase 1',`${NUOVA}${H}fase(1);for(const t of['oro','palco','candele','occhio','stA'])if(!alv(t).length)throw new Error('manca '+t);if(alv('statua').length)throw new Error('la statua è troppo presto')`],
  ['decorazioni · fase 2',`${NUOVA}${H}fase(2);const s=alv('statua');if(s.length!==1||!s[0].cantiere)throw new Error('manca la statua in costruzione');if(!alv('palco').length)throw new Error('la festa è finita troppo presto')`],
  ['decorazioni · fase 3',`${NUOVA}${H}fase(3);if(alv('stA').length)throw new Error('ci sono ancora stendardi di Aldric interi');if(alv('stM').length<3)throw new Error('mancano gli stendardi di Malakar');if(!alv('stS').length)throw new Error('mancano gli stendardi strappati');
    const s=alv('statua');if(s.length!==1||s[0].cantiere)throw new Error('la statua non è finita');if(!alv('memoriale').length)throw new Error('manca il memoriale');if(alv('palco').length||alv('candele').length)throw new Error('festa e candele del culto restano')`],
  ['decorazioni · fase 4',`${NUOVA}${H}fase(4);if(alv('nomi').length<3)throw new Error('mancano le mura dei nomi');if(!alv('memoriale').length||!alv('statua').length)throw new Error('memoriale e statua devono restare');if(alv('stS').length)throw new Error('restano gli stendardi strappati')`],
  ['oggetti da guardare',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);const L=ents.filter(e=>e.k==='alg');if(L.length<3)throw new Error('fase '+f+': pochi oggetti da guardare');
    for(const e of L){if(!vicino(e))throw new Error('fase '+f+': '+e.t+' non si raggiunge');PA=null;act(e);if(!PA||!PA.tx||PA.tx.length<40)throw new Error('fase '+f+': '+e.t+' non ha un testo');if(i18En(PA.tx)===PA.tx)throw new Error('non tradotto: '+PA.tx.slice(0,40));if(i18En(PA.ti)===PA.ti)throw new Error('titolo non tradotto: '+PA.ti);cl()}}`],
  ['niente doppioni',`${NUOVA}${H}fase(3);const a=ents.filter(e=>e.k==='alv'||e.k==='alg').length;load('town','town');load('town','town');const b=ents.filter(e=>e.k==='alv'||e.k==='alg').length;if(a!==b)throw new Error(a+' → '+b)`],
  ['decorazioni · niente sulle strade',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);for(const e of ents.filter(e=>(e.k==='alv'||e.k==='alg')&&!['barca','pesce','sasso','rifiuto','erba','scarico','nomi','occhio'].includes(e.t))){const c=M[e.py|0][e.px|0];if(c!==0)throw new Error('fase '+f+': '+e.t+' su una casella '+c+' a '+(e.px|0)+','+(e.py|0));
    for(const q of ents)if((q.k==='po'||q.k==='npc')&&Math.hypot(q.px-e.px,q.py-e.py)<.9)throw new Error('fase '+f+': '+e.t+' addosso a '+(q.nid||q.to))}}`]];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
