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
  ['oggetti da guardare',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);const L=ents.filter(e=>e.k==='alg'&&e.t!=='libro');if(L.length<3)throw new Error('fase '+f+': pochi oggetti da guardare');
    for(const e of L){if(!vicino(e))throw new Error('fase '+f+': '+e.t+' non si raggiunge');PA=null;act(e);if(!PA||!PA.tx||PA.tx.length<40)throw new Error('fase '+f+': '+e.t+' non ha un testo');if(i18En(PA.tx)===PA.tx)throw new Error('non tradotto: '+PA.tx.slice(0,40));if(i18En(PA.ti)===PA.ti)throw new Error('titolo non tradotto: '+PA.ti);cl()}}`],
  ['niente doppioni',`${NUOVA}${H}fase(3);load('town','town');const a=ents.filter(e=>e.k==='alv'||e.k==='alg').length;load('town','town');load('town','town');const b=ents.filter(e=>e.k==='alv'||e.k==='alg').length;if(a!==b)throw new Error(a+' → '+b)`],
  ['decorazioni · niente sulle strade',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);for(const e of ents.filter(e=>(e.k==='alv'||e.k==='alg')&&!['barca','pesce','sasso','rifiuto','erba','scarico','nomi','occhio','crepa','impalcatura','maceria'].includes(e.t))){const c=M[e.py|0][e.px|0];if(c!==0)throw new Error('fase '+f+': '+e.t+' su una casella '+c+' a '+(e.px|0)+','+(e.py|0));
    for(const q of ents)if((q.k==='po'||q.k==='npc')&&Math.hypot(q.px-e.px,q.py-e.py)<.9)throw new Error('fase '+f+': '+e.t+' addosso a '+(q.nid||q.to))}}`],
  ['personaggi · chi c\\u2019è in ogni fase',`${NUOVA}${H}const ci=n=>ents.filter(e=>e.k==='npc'&&e.nid===n).length;
    for(const f of[0,1,2,3,4]){fase(f);if(ci('remo')!==1)throw new Error('fase '+f+': Nonno Remo '+ci('remo'));if((ci('banditore')>0)!==(f>=1))throw new Error('fase '+f+': banditore '+ci('banditore'));
      for(const n of['al_sop1','al_sop2','al_sop3'])if((ci(n)>0)!==(f>=3))throw new Error('fase '+f+': '+n);for(const n of['al_scriba1','al_scriba2','capomastro'])if((ci(n)>0)!==(f>=4))throw new Error('fase '+f+': '+n);
      if(f===4&&ci('muratore')<3)throw new Error('pochi muratori: '+ci('muratore'));if(f<4&&ci('muratore'))throw new Error('muratori troppo presto');if((f===1||f===2)&&ents.filter(e=>e.k==='npc'&&e.alg).length<4)throw new Error('mancano le guardie in più')}`],
  ['personaggi · Remo racconta la storia della fase',`${NUOVA}${H}const viste=new Set();for(const f of[0,1,2,3,4]){fase(f);const e=ents.find(q=>q.nid==='remo');PA=e;act(e);pn('npc');if(!/Ascolta una storia/.test(document.body.innerText))throw new Error('fase '+f+': manca il pulsante');
      alStoria();if(!PA||PA.tx!==ALST[f].tx)throw new Error('fase '+f+': storia sbagliata');if(viste.has(PA.tx))throw new Error('storia ripetuta');viste.add(PA.tx);cl()}`],
  ['personaggi · le battute cambiano',`${NUOVA}${H}const dice=(n)=>{const e=ents.find(q=>q.nid===n);if(!e)throw new Error(n+' non c\\u2019è');PA=e;act(e);pn('npc');return $('dlgl')?$('dlgl').dataset.t:document.body.innerText};
    fase(0);const a=new Set();for(let i=0;i<12;i++)a.add(dice('nino'));fase(4);const b=new Set();for(let i=0;i<12;i++)b.add(dice('nino'));for(const x of b)if(a.has(x))throw new Error('Nino dice la stessa cosa: '+x);
    fase(2);let c=0;for(const e of ents.filter(q=>q.k==='npc'&&!q.alg)){PA=e;act(e);pn('npc');if(/Campione/.test(document.body.innerText))c++;cl()}if(c<3)throw new Error('pochi passanti salutano il Campione: '+c)`],
  ['personaggi · tutti raggiungibili e tradotti',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);for(const e of ents.filter(q=>q.k==='npc'&&ALNPC.includes(q.nid))){if(!vicino(e))throw new Error('fase '+f+': '+e.nid+' non si raggiunge');if(i18En(e.n)===e.n)throw new Error('nome non tradotto: '+e.n)}}
    for(const n in ALLN)for(const f in ALLN[n])for(const l of ALLN[n][f])if(i18En(l)===l)throw new Error('non tradotto: '+l.slice(0,40));for(const q of ALST)if(i18En(q.tx)===q.tx||i18En(q.ti)===q.ti)throw new Error('storia non tradotta: '+q.ti)`],
  ['terremoti · i danni nella fase 4',`${NUOVA}${H}fase(4);if(ALDAN.length!==4)throw new Error('edifici danneggiati: '+ALDAN.length);for(const d of ALDAN){const b=TB[d.i];if(!b)throw new Error('edificio mancante');if(!d.cx.length)throw new Error('nessuna casella crollata');
      const vic=t=>alv(t).some(e=>e.px>=b.x-1.5&&e.px<=b.x+b.w+1.5&&e.py>=b.y-1.5&&e.py<=b.y+b.h+1.5);if(!vic('impalcatura'))throw new Error('manca l\\u2019impalcatura a '+b.x+','+b.y);if(!vic('maceria'))throw new Error('mancano le macerie a '+b.x+','+b.y)}
    if(alv('crepa').length<6)throw new Error('poche crepe: '+alv('crepa').length);if(!alv('carro').length)throw new Error('manca il carro di pietre');if(!alv('torre_rotta').length)throw new Error('manca la torre rotta')`],
  ['terremoti · niente danni prima',`${NUOVA}${H}for(const f of[0,1,2]){fase(f);if(alDanno().length||alv('crepa').length||alv('impalcatura').length)throw new Error('danni in fase '+f)}fase(3);if(alv('crepa').length)throw new Error('crepe senza Atto II');P.a88={s:2,b:{}};load('town','town');if(!alv('crepa').length)throw new Error('mancano le prime crepe durante l\\u2019Atto II');if(alv('impalcatura').length)throw new Error('cantieri troppo presto')`],
  ['terremoti · le porte funzionano',`${NUOVA}${H}fase(4);for(const d of ALDAN){const b=TB[d.i];for(const q of ents.filter(e=>e.k==='po'&&(e.px|0)>=b.x&&(e.px|0)<b.x+b.w&&(e.py|0)>=b.y-1&&(e.py|0)<=b.y+b.h)){if(d.cx.some(c=>c[0]===(q.px|0)))throw new Error('la porta di '+q.to+' è nella parte crollata');if(!vicino(q))throw new Error('la porta di '+q.to+' non si raggiunge')}}`],
  ['terremoti · i muratori lavorano',`${NUOVA}${H}fase(4);const M2=ents.filter(e=>e.nid==='muratore');for(const e of M2){if(!e.mA||!e.mB||e.mA===e.mB)throw new Error('muratore senza animazione');t=1;ent(e);const a=e.m;t=1.2;ent(e);const b=e.m;t=1.4;ent(e);if(a===b&&b===e.m)throw new Error('il martello non si muove');
      if(!ALDAN.some(d=>{const B=TB[d.i];return Math.hypot(e.px-(B.x+B.w/2),e.py-(B.y+B.h/2))<B.w/2+B.h/2+3}))throw new Error('muratore lontano dai cantieri: '+(e.px|0)+','+(e.py|0))}`],
  ['terremoti · si disegna',`${NUOVA}${H}fase(4);for(const d of ALDAN){const b=TB[d.i];P.px=b.x+b.w/2;P.py=b.y+b.h+1.5;for(let i=0;i<3;i++)upd(1/30);draw()}P.px=69.5;P.py=33.5;upd(1/30);draw()`],
  ['libro · c\\u2019è solo nella fase 4',`${NUOVA}${H}for(const f of[0,1,2,3]){fase(f);if(alv('libro').length)throw new Error('libro in fase '+f)}fase(4);const L=alv('libro');if(L.length!==1)throw new Error('libri: '+L.length);if(!ALRV.has((L[0].py|0)*N+(L[0].px|0)))throw new Error('il libro non è nel letto del fiume');if(!vicino(L[0]))throw new Error('il libro non si raggiunge')`],
  ['libro · senza piccone non si scava',`${NUOVA}${H}fase(4);P.pick=0;const e=alv('libro')[0];act(e);if(!/piccone/i.test(document.body.innerText))throw new Error('manca il messaggio del piccone');if(alO().lib)throw new Error('trovato senza piccone')`],
  ['libro · col piccone si trova',`${NUOVA}${H}fase(4);P.pick=1;const e=alv('libro')[0];act(e);if(alO().lib!==1)throw new Error('non trovato');if(alv('libro').length)throw new Error('il libro resta nel fango');const w=$('a502');if(!w||w.style.display==='none')throw new Error('il libro non si apre');
    if(A502.length!==7)throw new Error('pagine: '+A502.length);if(!/senza forma/.test(A502[6].tx))throw new Error('l\\u2019ultima pagina non è firmata');for(let i=0;i<7;i++){a502Show(i);if(!w.innerText.includes(A502[i].ti))throw new Error('pagina '+(i+1)+' non si vede')}a502Close();if(w.style.display!=='none')throw new Error('non si chiude')`],
  ['libro · resta nel Diario',`${NUOVA}${H}fase(4);if(/A502/.test(secretsHTML()))throw new Error('nel Diario prima di trovarlo');P.pick=1;act(alv('libro')[0]);a502Close();if(!/a502Show/.test(secretsHTML()))throw new Error('manca nel Diario')`],
  ['libro · si salva',`${NUOVA}${H}fase(4);P.pick=1;act(alv('libro')[0]);a502Close();save();if(!/alc/.test(JSON.stringify(localStorage)))throw new Error('non finisce nel salvataggio');load('town','town');if(alv('libro').length)throw new Error('il libro ricompare')`],
  ['libro · tradotto',`${NUOVA}for(const q of A502)if(i18En(q.tx)===q.tx||i18En(q.ti)===q.ti)throw new Error('non tradotto: '+q.ti)`],
  ['tutto tradotto',`${NUOVA}const L=[...ALCAMP,...ALNPC.filter(n=>n!=='nino').map(n=>NPCS[n].n),'Nonno Remo racconta','Ascolta una storia','Il libro della dimensione A502','Leggi il libro','Trovato nel letto del fiume','Qualcosa nel fango','DIMENSIONE','Guardia del Re','Lo scarico fognario','Manifesto','Fiori al muro','Candele nere','Un occhio sul muro','La statua del Campione','Il memoriale','Le mura dei nomi'];
    for(const k of L)if(i18En(k)===k)throw new Error('non tradotto: '+k.slice(0,50))`],
  ['nessun errore nelle cinque fasi',`${NUOVA}${H}for(const f of[0,1,2,3,4]){fase(f);for(const[x,y]of[[35,40],[30,66],[46,32],[24,58],[8,49],[26,3]]){P.px=x+.5;P.py=y+.5;for(let i=0;i<4;i++)upd(1/30);draw()}for(const e of ents.filter(q=>q.k==='npc'&&ALNPC.includes(q.nid))){PA=e;act(e);pn('npc');cl()}}`],
  ['personaggi · l\\u2019Atto I ha la precedenza',`${NUOVA}${H}fase(2);const e=ents.find(q=>q.k==='npc'&&q.nid==='nino');PA=e;act(e);A1SAY={nid:'nino',pg:['PAGINA DI PROVA DELL ATTO'],i:0,ch:'x',ti:'y'};pn('npc');if(!/PAGINA DI PROVA/.test(document.body.innerText))throw new Error('la battuta di fase copre la pagina dell\\u2019Atto I')`],
  ['modelli · i dettagli guardano verso chi gioca',`${NUOVA}${H}const fr=q=>q[1]+q[4];
    // [fase, tipo, colori del dettaglio, colori del corpo]: il dettaglio deve stare davanti al corpo (verso +y, il lato che si vede)
    const casi=[[0,'manifesto',['#efe4c8'],['#7a5a3a']],[3,'manifesto',['#f4ecdc'],['#7a5a3a']],[1,'occhio',['#1a0a0a'],['#efe4c8']],[3,'occhio',['#b8a89a'],['#d8ccc0']],[3,'memoriale',['#6a6a6a','#5a2a8a'],['#ecead8']],[4,'nomi',['#3a3a42'],['#d8d4c4']]];
    for(const[f,t,D,B]of casi){fase(f);const e=alv(t).find(q=>q.k==='alg')||alv(t)[0];const L=ALMOD[t](e);const d=L.filter(q=>D.includes(q[6])),b=L.filter(q=>B.includes(q[6]));if(!d.length||!b.length)throw new Error(t+': colori cambiati');
      if(Math.min(...d.map(fr))<=Math.max(...b.map(fr)))throw new Error(t+' (fase '+f+'): i dettagli sono sul retro')}
    fase(3);const s=alv('statua')[0],G=ALMOD.statua(s).find(q=>q[6]==='#d4af37');if(!G||G[1]<.45)throw new Error('la targa della statua è sul retro')`],
  ['modelli · i murali stanno sul muro',`${NUOVA}${H}const lo=e=>e.py+Math.min(...ALMOD[e.t](e).map(q=>q[1]));fase(1);const o=alv('occhio')[0];if(lo(o)<26-.001||lo(o)>26.08)throw new Error('occhio staccato dal muro: '+lo(o).toFixed(2));
    fase(4);for(const e of alv('nomi'))if(lo(e)<1-.001||lo(e)>1.08)throw new Error('nomi staccati dal muro: '+lo(e).toFixed(2))`],
  ['in inglese',`${NUOVA}${H}SET.lang='en';fase(3);const e=ents.find(q=>q.nid==='remo');PA=e;act(e);pn('npc');const tx=document.body.innerText;if(tx.includes(ALLN.remo[3][0]))throw new Error('Remo parla italiano: '+ALLN.remo[3][0].slice(0,30));if(!tx.includes(i18En(ALLN.remo[3][0]).slice(0,30)))throw new Error('manca la battuta inglese');
    alStoria();await new Promise(r=>setTimeout(r,400));if(!document.body.innerText.includes('There was no fire'))throw new Error('la storia non è in inglese');cl();act(alv('memoriale')[0]);await new Promise(r=>setTimeout(r,400));if(!/WHITE|white stone/i.test(document.body.innerText))throw new Error('il memoriale non è in inglese')`],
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
