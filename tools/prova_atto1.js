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
// esegue il passo attuale dell'Atto I con le azioni vere del gioco (parlare, andare, combattere, aspettare la notte)
const FAI=`const attesa=ms=>new Promise(r=>setTimeout(r,ms));
async function fai(){const c=a1Cur();if(!c)throw new Error('nessun passo attivo (s='+a1Fix().s+', st='+P.st+')');const T=A1C[c.c].passi[c.p],s0=a1Fix().s;
  if(T.req&&!T.req())throw new Error('passo '+s0+' in attesa: '+a1Obj());
  if(T.t==='talk'){P.gt=Math.floor(gNow()/DAYM)*DAYM+12*60;load(T.z,'town');try{cl()}catch(e){}const e=ents.find(q=>q.k==='npc'&&q.nid===T.who);if(!e)throw new Error(T.who+' non è in '+T.z);npcMarks();if(e.qm!=='!')throw new Error('niente ! sopra '+T.who);PA=e;pn('npc');if(!/a1qb/.test($('pn').innerHTML))throw new Error(T.who+' non dice niente dell\u2019Atto I');a1Talk();try{cl()}catch(e){}}
  else if(T.t==='go'){load(T.z,'town');try{cl()}catch(e){}}
  else if(T.t==='notte'){P.gt=Math.floor(gNow()/DAYM)*DAYM+23*60;load(T.z,'town');try{cl()}catch(e){}for(let i=0;i<5;i++)upd(1/30)}
  else if(T.t==='kill'||T.t==='col'){load(T.z,'town');try{cl()}catch(e){}for(let i=0;i<60&&a1Fix().s===s0;i++){const e=mk(T.e[i%T.e.length],P.px|0,P.py|0);ents.push(e);kill(e)}}
  if(a1Fix().s===s0)throw new Error('il passo '+s0+' ('+T.t+' '+(T.who||T.z)+') non va avanti')}
async function entra(z,dg){load(z,'town');try{cl()}catch(e){}const po=ents.find(e=>e.k==='po'&&String(e.to).split('@')[0]===dg);if(!po)throw new Error('in '+z+' non c\u2019è l\u2019ingresso di '+dg);act(po);if(PM==='mal43')malGo(0);await attesa(1600);return Zk}`;
// la battaglia dell'Occhio, fase per fase: si abbattono le parti della fase in corso
const OCCH=`const passa=(n)=>{for(let i=0;i<n;i++){upd(1/30);P.hp=P.mx;if(OCC&&OCC.intro)OCC.intro=null}};
function abbatti(L){for(const e of ents.filter(q=>q.k==='en'&&L.includes(q.t)))kill(e)}
function finoA(ph,L){for(let i=0;i<120&&OCC&&OCC.ph<ph;i++){abbatti(L);passa(15)}if(!OCC||OCC.ph<ph)throw new Error('la battaglia non arriva alla fase '+ph+' (fase '+(OCC&&OCC.ph)+')')}
const PARTI=['abo_braccio','abo_ventre','elara_ombra','anima'];
function entraOcchio(){P.te=1;P.key=1;P.lv=30;recalc();DEV.god=1;load('occhio','culto');try{cl()}catch(e){}if(OCC&&OCC.intro)OCC.intro=null;passa(5)}`;
const PROVE=[
  ['stato nuovo',`${NUOVA}if(a1Fix().s!==0)throw new Error('il passo non parte da 0: '+a1Fix().s);save();const s=LS.get(SAVEK,null);if(!s||!s.p||!s.p.a1x)throw new Error('a1x non è nel salvataggio')`],
  ['vecchio salvataggio',`const c0=localStorage.getItem('voxelia_crown80');LS.set(SAVEK,{v:4,df:1,p:{st:1,sh:['tana'],lv:9}});localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;begin(1,LS.get(SAVEK,null));
    if(P.lv!==1||P.sh.length!==0)throw new Error('la partita vecchia si è aperta: livello '+P.lv+', frammenti '+P.sh.length);const el=$('a1old');if(!el||el.hidden||getComputedStyle(el).display==='none')throw new Error('manca l\\u2019avviso');
    if(localStorage.getItem('voxelia_crown80')!==c0)throw new Error('le schegge della Corona sono cambiate')`],
  ['tana chiusa',`${NUOVA}${FAI}P.st=1;const z=await entra('forest','tana');if(z!=='forest')throw new Error('la Tana si apre senza il capitolo: '+z)`],
  ['capitolo 1',`${NUOVA}${FAI}P.st=1;for(let i=0;i<20&&!a1Fix().ch.c1;i++)await fai();if(!a1Open('tana'))throw new Error('la Tana resta chiusa');const z=await entra('forest','tana');if(!String(z).startsWith('tana'))throw new Error('l\u2019ingresso porta in '+z)`],
  ['ciclo dopo il frammento',`${NUOVA}${FAI}P.st=1;a1Fix().ch.c1=1;P.sh=['tana'];P.runs={tana:2};const z=await entra('forest','tana');if(!String(z).startsWith('tana'))throw new Error('al secondo ciclo la Tana è chiusa: '+z)`],
  ['salva e ricarica a metà capitolo',`${NUOVA}${FAI}P.st=1;await fai();await fai();const s=a1Fix().s,T=A1C[a1Cur().c].passi[a1Cur().p];save();const sv=LS.get(SAVEK,null);toMenu();begin(1,sv);try{cl()}catch(e){}
    if(a1Fix().s!==s)throw new Error('dopo il riavvio il passo è '+a1Fix().s+' invece di '+s);if(T.who){load(T.z,'town');npcMarks();const e=ents.find(q=>q.nid===T.who);if(!e||e.qm!=='!')throw new Error('dopo il riavvio niente ! sopra '+T.who)}`],
  ['mondo condiviso',`${NUOVA}P.st=1;NET.tm=1;if(!a1Open('abisso'))throw new Error('nel mondo condiviso l\u2019Abisso è chiuso');NET.tm=null`],
  ['tutta la catena',`${NUOVA}${FAI}P.st=1;P.lv=20;recalc();DEV.god=1;for(let i=0;i<120&&a1Cur();i++){const T=a1T();if(T.req&&!T.req()){const C=A1C[a1Cur().c-1];if(!C)throw new Error('passo '+a1Fix().s+' in attesa senza capitolo prima');if(!P.sh.includes(C.dg)&&SHARDS.includes(C.dg))P.sh.push(C.dg);if(P.sh.length>=6&&P.st===1)P.st=2;if(T.req&&!T.req())throw new Error('passo '+a1Fix().s+' resta in attesa: '+a1Obj());continue}await fai()}
    for(const C of A1C)if(!a1Fix().ch[C.id])throw new Error('il capitolo '+C.id+' non è finito');if(A1C.length!==7)throw new Error('i capitoli sono '+A1C.length);if(!a1Open('cittadella'))throw new Error('la Cittadella resta chiusa');story(3);if(P.st!==3)throw new Error('dopo il capitolo 7 la Corona non si riforgia: fase '+P.st);DEV.god=0`],
  ['leggende',`${NUOVA}P.st=1;const o=a1Fix();let n=0;for(let c=0;c<4;c++){o.ch[A1C[c].id]=1;n+=A1C[c].passi.length}o.s=n;load('in_castle','town');try{cl()}catch(e){}PA=ents.find(e=>e.nid==='re');pn('npc');const h=$('pn').innerHTML;
    for(const q of A1LEG)if(!h.includes(q.who.re[0])&&!h.includes(i18En(q.who.re[0])))throw new Error('il Re non ha la domanda: '+q.who.re[0]);a1Leg('re',0);if(!o.leg.culto)throw new Error('ascoltare la leggenda non la segna')`],
  ['inglese',`const nt=L88.filter(([it,en])=>it!==en&&!it.includes('{')&&i18En(it)===it).map(q=>q[0].slice(0,50));if(nt.length)throw new Error(nt.length+' testi senza inglese: '+nt.slice(0,3).join(' · '))`],
  ['filmato arrivo',`${NUOVA}if(!FLIST().includes('a1_arrivo'))throw new Error('il filmato non è nell\u2019elenco');let fine=0;SET.film=1;filmPlay('a1_arrivo',()=>{fine=1});await new Promise(r=>setTimeout(r,2500));if(typeof cineSkip==='function')for(let i=0;i<4&&!fine;i++){try{cineSkip()}catch(e){}await new Promise(r=>setTimeout(r,400))}if(!fine)throw new Error('il filmato non finisce')`],
  ['apparizione',`${NUOVA}P.st=1;P.gt=Math.floor(gNow()/DAYM)*DAYM+19*60;load('town','in_castle');try{cl()}catch(e){}for(let i=0;i<40;i++)upd(1/30);const f=ents.find(e=>e.k==='a1cu');if(!f)throw new Error('al tramonto nessuno ti osserva');
    P.px=f.px+1;P.py=f.py;for(let i=0;i<20;i++)upd(1/30);if(ents.includes(f))throw new Error('la figura non sparisce');if(!a1Fix().cu[f.id])throw new Error('l\u2019apparizione non è segnata come vista')`],
  ['apparizione non blocca',`${NUOVA}${FAI}P.st=1;P.sh=['tana'];const o=a1Fix();o.ch.c1=1;o.s=A1C[0].passi.length;for(let i=0;i<20&&!o.ch.c2;i++)await fai();if(!o.ch.c2)throw new Error('il capitolo 2 non si chiude');if(!A1CU.some(c=>c.cap==='c2'))throw new Error('nessuna apparizione nel capitolo 2')`],
  ['palazzo',`${NUOVA}P.vdug=1;load('vecchia','town');try{cl()}catch(e){}const po=ents.find(e=>e.k==='po'&&e.to==='tolomino');if(!po)throw new Error('ad Aldoria Vecchia manca l\u2019ingresso del Palazzo di Tolomino');
    let d=bfs(P.px|0,P.py|0);if(![[0,0],[1,0],[-1,0],[0,1],[0,-1]].some(([a,b])=>d[((po.py|0)+b)*N+(po.px|0)+a]>=0))throw new Error('l\u2019ingresso del palazzo non si raggiunge');
    load('tolomino','vecchia');try{cl()}catch(e){}for(let i=0;i<20;i++){upd(1/30);draw()}const c=dv3Check();if(c.bad.length)throw new Error(c.bad.join(' · '));const L=ents.filter(e=>e.k==='a1tol');if(L.length!==TOL1.length||TOL1.length!==6)throw new Error('segreti nel palazzo: '+L.length);
    d=bfs(P.px|0,P.py|0);for(const e of L.concat(ents.filter(e=>e.k==='po'))){const x=e.px|0,y=e.py|0;if(![[0,0],[1,0],[-1,0],[0,1],[0,-1]].some(([a,b])=>d[(y+b)*N+x+a]>=0))throw new Error('nel palazzo non si arriva a '+(e.id||e.to))}`],
  ['verità invariata',`${NUOVA}P.vdug=1;load('tolomino','vecchia');try{cl()}catch(e){}const g0=P.g;for(const e of ents.filter(e=>e.k==='a1tol'))act(e);try{cl()}catch(e){}if(Object.keys(a1Fix().tol).length!==6)throw new Error('i segreti letti non si contano');if(P.g<g0+800)throw new Error('niente premio per tutti i segreti');if(truthDone())throw new Error('i segreti di Tolomino contano per la verità')`],
  ['fase segreta',`${NUOVA}${OCCH}entraOcchio();finoA(4,PARTI);passa(10);const cu=ents.filter(e=>e.k==='en'&&String(e.t).startsWith('cult_'));if(cu.length!==5)throw new Error('alla fase 4 i membri del culto sono '+cu.length);if(!partAt('ciamb_occ').length)throw new Error('alla fase 4 manca il Ciambellano');
    abbatti(['cult_adepto','cult_veggente']);passa(150);if(partAt('ciamb_occ').length)throw new Error('il Ciambellano non viene divorato');finoA(6,['abo_testa','abo_cuore','anima','cult_adepto']);passa(10);const b=partAt('abo_orsino')[0];if(!b)throw new Error('nella fase 6 manca il Ciambellano dell\u2019Occhio');
    for(let i=0;i<60;i++)passa(3);kill(b);passa(110);if(P.te!==2)throw new Error('vinta la fase segreta il vero finale non parte: te='+P.te);if(!ents.some(e=>e.k==='a1veste')&&!a1Fix().veste)throw new Error('non resta la veste del Ciambellano');DEV.god=0`],
  ['morte nella fase segreta',`${NUOVA}${OCCH}entraOcchio();finoA(4,PARTI);abbatti(['cult_adepto','cult_veggente']);passa(150);finoA(6,['abo_testa','abo_cuore','anima','cult_adepto']);DEV.god=0;die();try{cl()}catch(e){}await new Promise(r=>setTimeout(r,800));
    entraOcchio();if(!OCC||OCC.ph!==1)throw new Error('rientrando la battaglia non riparte dalla fase 1');finoA(4,PARTI);passa(10);if(!partAt('ciamb_occ').length)throw new Error('rientrando il Ciambellano non torna alla fase 4');DEV.god=0`],
  ['giornale nel finale',`${NUOVA}P.te=1;SET.film=1;trueEnding();let el=null;for(let i=0;i<60&&!(el&&!el.hidden);i++){try{cineSkip()}catch(e){}await new Promise(r=>setTimeout(r,250));el=$('a1news')}
    if(!el||el.hidden)throw new Error('la Gazzetta non compare nel finale');if(!/ARRESTATO IL RE ALDRIC|KING ALDRIC ARRESTED/.test(el.innerText))throw new Error('manca il titolo');if(el.querySelectorAll('article').length<5)throw new Error('articoli: '+el.querySelectorAll('article').length);if(!a1Fix().np)throw new Error('la Gazzetta non risulta letta');
    el.querySelector('button').click();for(let i=0;i<60&&!started;i++){try{cineSkip()}catch(e){}await new Promise(r=>setTimeout(r,250))}if(!started)throw new Error('dopo la Gazzetta il finale non riprende');if(P.te!==2)throw new Error('te='+P.te)`],
  ['giornale dal diario',`${NUOVA}P.te=2;a1Fix().np=1;save();const g=P.g,x=P.xp;newsShow(true);const el=$('a1news');if(!el||el.hidden)throw new Error('la Gazzetta non si apre dal diario');el.querySelector('button').click();await new Promise(r=>setTimeout(r,300));if(P.g!==g||P.xp!==x||P.te!==2)throw new Error('rileggere la Gazzetta cambia la partita');if(!started)throw new Error('il gioco resta fermo');
    if(!secretsHTML().includes('newsShow(true)'))throw new Error('nel diario non c\u2019è la Gazzetta')`],
  ['nessun arresto',`const re=/[Aa]rrest[^.]*Ciambellano|Con lui, il Ciambellano/;const L=[ENDC.map(s=>s.tx).join(' '),FILMS.verofinale.L.map(s=>s.tx||'').join(' '),JSON.stringify(QA.malakar),JSON.stringify(QA.aldric_p)];for(const s of L)if(re.test(s))throw new Error('il Ciambellano risulta ancora arrestato: '+s.match(re)[0])`],
  ['pannello',`${NUOVA}P.st=1;DEV.on=true;DEV.tab='a1';try{devOpen()}catch(e){}devRender();const el=$('devp');if(!el)throw new Error('il pannello non si apre');const bt=[...el.querySelectorAll('.dvt button')].find(b=>b.dataset.dva1);if(!bt)throw new Error('manca la scheda Atto I');
    const B=[...el.querySelectorAll('#dvc button')].map(b=>b.getAttribute('onclick')).filter(Boolean);for(const k of['dv_a1Do','dv_a1Dg(1)','dv_a1Dg(0)','dv_a1Cu','dv_a1Tol','dv_a1Fin','newsShow'])if(!B.some(c=>c.includes(k)))throw new Error('manca il pulsante '+k);
    const s0=a1Fix().s;dv_a1Do();if(a1Fix().s!==s0+1)throw new Error('«Finisci il passo» non va avanti');dv_a1Set(7);if(a1Fix().s!==7)throw new Error('il passo scelto non si imposta');dv_a1Dg(1);if(!A1C.every(C=>a1Open(C.dg)))throw new Error('i dungeon non si aprono');dv_a1Dg(0);if(a1Open('tana'))throw new Error('i dungeon non si chiudono');
    dv_a1Cu('cu1');if(!ents.some(e=>e.k==='a1cu'))throw new Error('l\u2019apparizione non parte');dv_a1Tol();await new Promise(r=>setTimeout(r,1800));if(Zk!=='tolomino')throw new Error('non porta al palazzo: '+Zk);newsShow(true);$('a1news').querySelector('button').click();
    dv_a1Fin();await new Promise(r=>setTimeout(r,1800));if(!OCC||OCC.ph!==6)throw new Error('la battaglia non parte dalla fase 6: '+(OCC&&OCC.ph));DEV.god=0`],
  ['aspetto nella fase segreta',`${NUOVA}${OCCH}entraOcchio();finoA(4,PARTI);abbatti(['cult_adepto','cult_veggente']);passa(150);finoA(6,['abo_testa','abo_cuore','anima','cult_adepto']);if(OCCph()!==3)throw new Error('nella fase 6 il mostro si disegna come nella fase '+OCCph()+' (con le braccia)');DEV.god=0`],
];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));if(process.env.AV)p.on('console',m=>{if(m.type()==='warning'||m.type()==='error')console.log('  [console] '+m.text().slice(0,300))});
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
