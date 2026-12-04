#!/usr/bin/env node
/* Prove dei tasti giusti per il dispositivo (9.2.1): col controller le scritte mostrano i suoi pulsanti, con tastiera e
   mouse i tasti (quelli riassegnati, se cambiati). Uso, dalla cartella del progetto:
   sh build.sh && node tools/prova_tasti.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
// pad(ty): finge un controller standard di quel tipo in uso; kb(): torna a tastiera e mouse; dorme(): lascia lavorare gli osservatori
const H=`const dorme=(ms)=>new Promise(r=>setTimeout(r,ms||60));
  const pad=async(ty)=>{PAD.ty=ty||'xbox';PAD.std=true;document.body.classList.add('pad');await dorme()};
  const kb=async()=>{document.body.classList.remove('pad');await dorme()};
  const tb=id=>{const b=[...document.querySelectorAll('#bar kbd')].find(k=>k.getAttribute('data-k0')===id);if(!b)throw new Error('manca il kbd '+id+' nella barra');return b.textContent};
  // una scritta in una finestrella tutta sua (i messaggi del gioco possono arrivare in mezzo: un drago, una meteora…)
  const PV=()=>{let d=$('prova_kh');if(!d){d=document.createElement('div');d.id='prova_kh';document.body.appendChild(d)}return d};
  const scritta=async(s)=>{PV().textContent=s;await dorme();return PV().textContent};
  const G=id=>padGlyph(padOf(id)),GT=id=>khGT(G(id));`;
const PROVE=[
  ['col controller Xbox la barra mostra i pulsanti',`${NUOVA}${H}if(tb('␣')!=='␣')throw new Error('con la tastiera l\\'attacco non è ␣: '+tb('␣'));
    await pad('xbox');if(tb('␣')!=='A')throw new Error('attacco: '+tb('␣'));if(tb('Q')!==G('pot'))throw new Error('pozione: '+tb('Q')+' invece di '+G('pot'))`],
  ['col controller PlayStation i simboli cambiano',`${NUOVA}${H}await pad('ps');if(tb('␣')!=='✕')throw new Error('attacco: '+tb('␣'));if(tb('⇧')!=='○')throw new Error('schivata: '+tb('⇧'))`],
  ['un tasto vero riporta alla tastiera',`${NUOVA}${H}await pad('xbox');window.__kd=1`],
  ['le azioni senza pulsante non hanno scritta nella barra',`${NUOVA}${H}await pad('xbox');const b=[...document.querySelectorAll('#bar kbd')].find(k=>k.getAttribute('data-k0')==='L');if(b&&b.offsetParent&&b.textContent.trim())throw new Error('la classifica mostra «'+b.textContent+'»')`],
  ['il messaggio del cavallo',`${NUOVA}${H}await pad('xbox');const t=await scritta('In sella al tuo Baio (H per scendere)');if(t!=='In sella al tuo Baio ('+GT('horse')+' per scendere)')throw new Error(t);
    await kb();const t2=PV().textContent;if(t2!=='In sella al tuo Baio (H per scendere)')throw new Error('tornando alla tastiera: '+t2)`],
  ['tasto diventa pulsante',`${NUOVA}${H}await pad('xbox');const t=await scritta('In battaglia si bevono con il tasto Q: tienine sempre qualcuna.');if(t!=='In battaglia si bevono con il pulsante croce ↑: tienine sempre qualcuna.')throw new Error(t)`],
  ['il tasto riassegnato',`${NUOVA}${H}INP.kb.use='e';INP.kb.dodge='r';inpSave();await dorme();const t=await scritta('Avvicinati e premi R per interagire');if(t!=='Avvicinati e premi E per interagire')throw new Error(t);
    delete INP.kb.use;delete INP.kb.dodge;inpSave()`],
  ['in inglese',`${NUOVA}${H}setLang('en');await pad('xbox');const t=await scritta('In sella al tuo Baio (H per scendere)');if(!t.includes(GT('horse'))||/\\bH\\b/.test(t))throw new Error(t);setLang('it')`],
  ['niente falsi positivi',`${NUOVA}${H}await pad('xbox');for(const s of['E per questo il re tace.','Paga 5 per la Banca.','A per A, dente per dente.','I tuoi compagni ti aspettano.','Thalassa sommersa · I due Re','Il forziere chiede una chiave · I mostri se ne vanno','The chest asks for a key that no longer exists'])
    {const t=await scritta(s);if(t!==s)throw new Error('«'+s+'» è diventato «'+t+'»')}`],
  ['le azioni senza pulsante passano dalla ruota',`${NUOVA}${H}await pad('xbox');const t=await scritta('Il tasto V apre e chiude l\\'editor.');if(t!=='Il pulsante '+GT('menu')+' (ruota) apre e chiude l\\'editor.')throw new Error(t);if(/[✚🎡]/.test(t))throw new Error('simboli che diventano icone: '+t)`],
  ['i tasti utili e WASD',`${NUOVA}${H}await pad('xbox');const t=await scritta('I tasti utili: I zaino, J missioni, WASD o frecce per muoverti, R per interagire, Q pozione, Spazio colpo ad area, Shift o E schivata.');
    const atteso='I pulsanti utili: croce ← zaino, croce → missioni, levetta sinistra per muoverti, '+G('use')+' per interagire, croce ↑ pozione, A colpo ad area, B schivata.';
    if(t!==atteso)throw new Error(t+'  ≠  '+atteso)`],
  ['le abilità',`${NUOVA}${H}P.skl=P.skl||{};P.skl.palmo=1;skBar();await pad('xbox');skBar();await dorme();const k=document.querySelector('#skbar kbd');if(!k)throw new Error('nessuna abilità nella barra');
    if(k.textContent!==G('sk1'))throw new Error('abilità 1: '+k.textContent);await kb();skBar();await dorme();if(document.querySelector('#skbar kbd').textContent!=='1')throw new Error('tornando alla tastiera: '+document.querySelector('#skbar kbd').textContent)`],
  ['la barra delle abilità non si ridisegna di continuo',`${NUOVA}${H}P.skl=P.skl||{};P.skl.palmo=1;skBar();await pad('xbox');skBar();await dorme();const k=document.querySelector('#skbar kbd');skBar();skBar();await dorme();
    if(document.querySelector('#skbar kbd')!==k)throw new Error('ridisegnata a ogni aggiornamento');await kb();const k2=document.querySelector('#skbar kbd');skBar();await dorme();if(document.querySelector('#skbar kbd')!==k2)throw new Error('ridisegnata con la tastiera')`],
  ['la ruota ricorda i tasti di partenza',`${NUOVA}${H}await pad('xbox');try{wheelBuild()}catch(e){}await dorme();const r=$('ruota');if(!r)return;for(const k of r.querySelectorAll('kbd'))if(!k.getAttribute('data-k0'))throw new Error('un kbd della ruota non sa da che tasto viene');
    await kb();for(const k of r.querySelectorAll('kbd'))if(k.textContent!==k.getAttribute('data-k0'))throw new Error('la ruota resta col controller: '+k.textContent)`],
  ['Impostazioni restano come prima',`${NUOVA}${H}await pad('xbox');openSet();try{SETC='ctrl';openSet()}catch(e){}await dorme();for(const k of document.querySelectorAll('#set kbd'))if(k.getAttribute('data-k0'))throw new Error('tocca le Impostazioni')`],
  ['con la tastiera non cambia niente',`${NUOVA}${H}const s='I tasti utili: I zaino, R per interagire, Spazio colpo ad area. Tasto V.';const t=await scritta(s);if(t!==s)throw new Error(t)`]];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()');
      // un tasto vero (dal browser, non dal gioco) deve riportare le scritte alla tastiera
      if(await p.evaluate('window.__kd')){await p.keyboard.press('F9');await p.waitForTimeout(80);
        const r=await p.evaluate(`(()=>{if(document.body.classList.contains('pad'))return 'resta in modalità controller';const b=[...document.querySelectorAll('#bar kbd')].find(k=>k.getAttribute('data-k0')==='␣');return b&&b.textContent!=='␣'?'la barra mostra ancora '+b.textContent:''})()`);if(r)err.push(r)}}
    catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
