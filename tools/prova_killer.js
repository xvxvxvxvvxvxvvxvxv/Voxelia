#!/usr/bin/env node
/* Prove della missione del Killer Dragon (8.20): Carlo, il Porto, la nave, Montalbo, la casa blu, la stanza nascosta,
   le tre scelte e i tre finali. Una pagina nuova per prova; i filmati (tranne l'ultima prova) passano subito.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_killer.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
const VELOCE=`filmPlay=(id,cb)=>{if(!FILMS[id])throw new Error('manca il filmato '+id);if(cb)cb()};newsRender=(N0,r,then)=>{window.__news=N0;if(then)then()};`;
const H=`const KD=kdO();const vai=(z,from)=>{load(z,from||Zk);try{cl()}catch(_){}};const cerca=f=>ents.find(f);const leggi=id=>{const e=cerca(q=>q.k==='kdi'&&q.id===id);if(!e)throw new Error('manca l\\u2019indizio '+id+' in '+Zk);if(!WK(M[e.py|0][e.px|0])&&M[e.py|0][e.px|0]!==6)throw new Error('indizio '+id+' su una casella dove non si arriva');kdRead(e);cl()};
  const parla=nid=>{const e=cerca(q=>q.nid===nid);if(!e)throw new Error(nid+' non è in '+Zk);act(e);PA=e;pn('npc');return document.body.innerText};
  const finoA=s=>{if(KD.s<1){vai('in_gazzetta','town');parla('carlo');kdInizia()}if(s<=1)return;vai('porto','town');leggi('sacco');leggi('toppa');vai('in_capitaneria','porto');leggi('registro');vai('porto','in_capitaneria');if(s<=2)return;kdParti();if(s<=3)return;
    vai('montalbo','porto');leggi('corda');leggi('fiori');parla('kd_marisol');parla('teo');cl();if(s<=4)return;vai('in_teo','montalbo');leggi('scatola');leggi('giacca');if(s<=5)return;vai('in_stanza','in_teo');leggi('parete')};`;
const PROVE=[
  ['Carlo propone la missione',`${NUOVA}${VELOCE}${H}vai('in_gazzetta','town');let tx=parla('carlo');const e=cerca(q=>q.nid==='carlo');npcMarks();if(e.qm!=='!')throw new Error('manca il ! sopra Carlo');
    if(!/Posso aiutarla a trovarlo/.test(tx))throw new Error('manca la proposta nel dialogo di Carlo');kdInizia();if(KD.s!==1)throw new Error('la missione non parte');hud();if(!/Killer Dragon/.test($('qt').textContent))throw new Error('manca l\\u2019obiettivo in alto');
    pn('q');if(!/Killer Dragon/.test($('pn').innerText))throw new Error('manca nel pannello delle missioni')`],
  ['gli indizi del Porto',`${NUOVA}${VELOCE}${H}finoA(1);vai('porto','town');if(cerca(q=>q.k==='po'&&q.to==='montalbo'))throw new Error('la nave c\\u2019è già');if(cerca(q=>q.k==='kdi'&&q.id==='registro'))throw new Error('il registro è ancora fuori');leggi('sacco');leggi('toppa');vai('in_capitaneria','porto');const r=cerca(q=>q.k==='kdi'&&q.id==='registro');if(!r||r.look!=='registro')throw new Error('il registro non è dentro la capitaneria, o non ha la forma di un registro');
    leggi('registro');if(KD.s!==2)throw new Error('dopo i tre indizi non si torna da Carlo: '+KD.s)`],
  ['la nave per Andorra',`${NUOVA}${VELOCE}${H}finoA(2);vai('in_gazzetta','porto');const tx=parla('carlo');if(!/Parto per Andorra/.test(tx))throw new Error('manca il pulsante per partire');kdParti();if(KD.s!==3)throw new Error('non si parte');
    vai('porto','in_gazzetta');const n=cerca(q=>q.k==='po'&&q.to==='montalbo');if(!n)throw new Error('manca la nave per Andorra');vai('montalbo','porto');if(Zk!=='montalbo')throw new Error('Andorra non si carica');
    if(Math.hypot(P.px-23.5,P.py-45.5)>4)throw new Error('non si arriva al molo: '+P.px+','+P.py);if(ents.filter(q=>q.k==='kdp').length<8)throw new Error('mancano le palme');for(const id of['teo','kd_marisol','kd_pescatore'])if(!cerca(q=>q.nid===id))throw new Error('manca '+id);
    if(!cerca(q=>q.nid==='teo').m.cf)throw new Error('Teo non ha il suo modello');const d=cerca(q=>q.k==='po'&&q.to==='in_teo');if(!d)throw new Error('manca la porta della casa blu');act(d);if(Zk!=='montalbo')throw new Error('la casa blu è aperta troppo presto');
    vai('porto','montalbo');if(Math.hypot(P.px-24.5,P.py-47.5)>2)throw new Error('al ritorno non sei sul molo del Porto')`],
  ['l\\u2019indagine a Montalbo',`${NUOVA}${VELOCE}${H}finoA(3);vai('montalbo','porto');leggi('corda');leggi('fiori');const a=parla('kd_marisol');if(!/Teo/.test(a)||!/plastica/.test(a))throw new Error('Marisol non parla di Teo');
    const b=parla('teo');if(!/casa blu/.test(b))throw new Error('Teo non dice dove abita');cl();if(KD.s!==4)throw new Error('dopo i quattro indizi non si va alla casa blu: '+KD.s);const d=cerca(q=>q.k==='po'&&q.to==='in_teo');act(d);for(let i=0;i<60&&Zk!=='in_teo';i++)upd(1/30);if(Zk!=='in_teo')throw new Error('la casa blu resta chiusa')`],
  ['la casa blu e la stanza nascosta',`${NUOVA}${VELOCE}${H}finoA(4);vai('in_teo','montalbo');if(cerca(q=>q.k==='po'&&q.to==='in_stanza'))throw new Error('la porta nascosta si vede subito');leggi('scatola');leggi('giacca');if(KD.s!==5)throw new Error('passo '+KD.s);
    if(!cerca(q=>q.k==='po'&&q.to==='in_stanza'))throw new Error('manca la porta dietro la libreria');vai('in_stanza','in_teo');for(const t2 of['tavolo','vassoio','lampada','foto','telo'])if(!cerca(q=>q.k==='kdr'&&q.t===t2))throw new Error('nella stanza manca: '+t2);
    upd(1/30);draw();leggi('parete');await new Promise(r=>setTimeout(r,1200));if(KD.s!==6)throw new Error('Teo non ti scopre');const tx=document.body.innerText;for(const w of['Uccidilo','Arrestalo','Lascialo andare'])if(!tx.includes(w))throw new Error('manca la scelta: '+w)`],
  ['finale: arrestarlo',`${NUOVA}${VELOCE}${H}finoA(6);await new Promise(r=>setTimeout(r,1200));const g0=P.g;kdArresta();if(KD.f!=='arresto'||KD.s!==7)throw new Error('finale '+KD.f);if(P.g-g0!==1500)throw new Error('ricompensa '+(P.g-g0));
    if(!window.__news||!/KILLER DRAGON/.test(window.__news.titolo))throw new Error('manca la prima pagina');if(cerca(q=>q.nid==='teo'))throw new Error('Teo è ancora lì');vai('montalbo','porto');if(cerca(q=>q.nid==='teo'))throw new Error('Teo è ancora al mercato');
    vai('in_gazzetta','montalbo');if(!/stessa stanza/.test(parla('carlo')))throw new Error('Carlo non commenta l\\u2019arresto');vai('porto','in_gazzetta');if(cerca(q=>q.k==='po'&&q.to==='montalbo'))throw new Error('la nave resta anche a missione finita')`],
  ['finale: lasciarlo andare',`${NUOVA}${VELOCE}${H}finoA(6);await new Promise(r=>setTimeout(r,1200));kdLibera();if(KD.f!=='libero')throw new Error('finale '+KD.f);vai('in_gazzetta','in_stanza');if(!/sparito/.test(parla('carlo')))throw new Error('Carlo non nota la sparizione')`],
  ['finale: provare a ucciderlo',`${NUOVA}${VELOCE}${H}P.kills=37;P.g=512;finoA(6);await new Promise(r=>setTimeout(r,1200));let tav=null;filmPlay=(id,cb)=>{if(id==='kd_tavolo')tav=FILMS[id];if(cb)cb()};kdUccidi();
    if(!tav)throw new Error('manca il filmato del tavolo');const T=tav.L.map(s=>s.tx).join(' ');if(!T.includes('37')||!T.includes('512'))throw new Error('Teo non elenca i tuoi crimini veri');if(!tav.L.some(s=>(s.act||[]).some(a=>a.hero&&a.lie)))throw new Error('l\\u2019eroe non è sul tavolo');
    if(Zk!=='town')throw new Error('non ti risvegli ad Aldoria: '+Zk);if(KD.f!=='morto')throw new Error('finale '+KD.f);if(P.hp!==P.mx)throw new Error('ti svegli ferito');
    const seen=[];for(let i=0;i<KDVOCE.length;i++){const tx=document.body.innerText;seen.push(tx);if(!tx.includes(KDVOCE[i].slice(0,30)))throw new Error('pagina '+(i+1)+' del racconto mancante');const b=[...document.querySelectorAll('.qa button')].pop();b.click()}
    if($('pn').style.display!=='none')throw new Error('il racconto non si chiude');vai('in_gazzetta','town');if(!/pallido/.test(parla('carlo')))throw new Error('Carlo non nota niente')`],
  ['l\\u2019eroe parla solo qui',`${NUOVA}const n=Object.keys(FILMS).filter(k=>FILMS[k].L&&FILMS[k].L.some(s=>s.who&&s.who===kdHeroName()));if(n.length)throw new Error('l\\u2019eroe parla anche in: '+n);if(KDVOCE.length<5)throw new Error('il racconto è troppo corto')`],
  ['i filmati veri',`${NUOVA}${H}SET.film=1;finoA(5);await new Promise(r=>setTimeout(r,400));for(const id of['kd_scoperto','kd_arresto','kd_libero','kd_ko',kdTavoloFilm()]){let fine=0;filmPlay(id,()=>{fine=1});await new Promise(r=>setTimeout(r,2500));if(typeof filmSkip==='function')filmSkip();else{const b=document.querySelector('#film button, .film button');if(b)b.click()}await new Promise(r=>setTimeout(r,600))}`],
  ['si salva',`${NUOVA}${VELOCE}${H}finoA(3);save();const raw=JSON.stringify(localStorage);if(!/"kd"/.test(raw)&&!/\\\\"kd\\\\"/.test(raw))throw new Error('la missione non finisce nel salvataggio')`],
  ['tutto tradotto',`${NUOVA}const L=[...Object.values(KDI).flatMap(q=>[q.ti,q.tx]),...KDVOCE,...Object.values(KDTEO),Z.montalbo.n,Z.in_teo.n,Z.in_stanza.n,NPCS.teo.n,NPCS.kd_marisol.n,...kdCrimini()];for(const k of L)if(k&&ENX[k]==null&&i18En(k)===k)throw new Error('non tradotto: '+k.slice(0,50));
    for(const id of['kd_scoperto','kd_arresto','kd_libero','kd_ko',kdTavoloFilm()])for(const s of FILMS[id].L)if(s.tx&&ENX[s.tx]==null&&i18En(s.tx)===s.tx)throw new Error('filmato '+id+': '+s.tx.slice(0,40))`]];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
