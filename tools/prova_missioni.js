#!/usr/bin/env node
/* Prove delle missioni secondarie allineate alla Storia nuova (9.0.4): il cancello del Borgo lo apre la storia,
   le missioni nei dungeon chiusi dall'Atto I aspettano che la storia li apra, i testi del Moreau dopo la verità.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_missioni.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
// offerte(n): tutte le missioni che il personaggio n offrirebbe una dopo l'altra (accettate e finite a vuoto)
const H=`const offerte=n=>{const out=[],q0=P.q.slice(),qd0=Object.assign({},P.qd);for(let i=0;i<20;i++){const id=qAvail(n);if(!id||out.includes(id))break;out.push(id);P.qd[id]=1;if(!QT[id].once){QT[id].__o=1;QT[id].once=1}}
    for(const k in QT)if(QT[k].__o){delete QT[k].once;delete QT[k].__o}P.q=q0;P.qd=qd0;return out};P.lv=30;`;
const PROVE=[
  ['il Moreau non offre più il cancello',`${NUOVA}${H}if(!a1On())throw new Error('la Storia nuova non è attiva');const o=offerte('moreau');if(o.includes('mo1'))throw new Error('il Moreau offre ancora «Il cancello sbarrato»')`],
  ['il cancello lo apre la storia',`${NUOVA}${H}if(P.unl&&P.unl.rovine)throw new Error('il Borgo è aperto da subito');P.unl=P.unl||{};P.unl.rovine=1;const o=offerte('moreau');for(const id of['mo2','mo3','mo4'])if(!o.includes(id))throw new Error('dopo il cancello manca '+id+': '+o.join(','))`],
  ['una «Il cancello sbarrato» già presa sparisce',`${NUOVA}${H}P.q.push({id:'mo1',npc:'moreau',c:0});load('town','town');if(P.q.some(q=>q.id==='mo1'))throw new Error('resta nel diario')`],
  ['le missioni nei dungeon chiusi aspettano',`${NUOVA}${H}for(const[n,ids,dg]of[['lia',['l1','l2'],'cripta'],['nino',['n1','n2','n3'],'abisso'],['borin',['b3'],'cristallo'],['gerald',['ge2'],'piramide']]){
      const C=A1C.find(c=>c.dg===dg);delete a1Fix().ch[C.id];let o=offerte(n);for(const id of ids)if(o.includes(id))throw new Error(n+' offre '+id+' con '+dg+' ancora chiuso');
      a1Fix().ch[C.id]=1;o=offerte(n);for(const id of ids)if(!o.includes(id))throw new Error(n+' non offre '+id+' con '+dg+' aperto: '+o.join(','))}`],
  ['fuori dalla Storia nuova non cambia niente',`${NUOVA}${H}MODE='dim';const o=offerte('lia');if(!o.includes('l1'))throw new Error('fuori dalla Storia mancano le missioni di Lia: '+o.join(','))`],
  ['il Moreau con il cancello già aperto',`${NUOVA}${H}const S=A1C.find(c=>c.id==='c2').passi.find(p=>p.who==='moreau');P.unl=P.unl||{};delete P.unl.rovine;if(!/Ti apro il cancello/.test(S.tx))throw new Error('testo normale cambiato');
    P.unl.rovine=1;if(/Ti apro il cancello/.test(S.tx))throw new Error('apre un cancello già aperto');if(i18En(S.tx)===S.tx)throw new Error('non tradotto')`],
  ['Vexmoor dopo la verità',`${NUOVA}${H}const a=QT.mo4.tx;P.te=2;const b=QT.mo4.tx;if(a===b)throw new Error('il testo non cambia dopo il vero finale');if(/appiccare l.incendio/.test(b))throw new Error('parla ancora dell\\u2019incendio');if(i18En(b)===b)throw new Error('non tradotto')`],
  ['il Moreau dopo la verità',`${NUOVA}${H}P.st=5;P.te=2;load('town','town');try{cl()}catch(_){}const e=ents.find(q=>q.nid==='moreau');const v=new Set();for(let i=0;i<15;i++){PA=e;act(e);pn('npc');v.add(document.body.innerText)}
    if([...v].some(t=>/Nessuno sa cosa sia successo/.test(t)))throw new Error('dice ancora che nessuno sa cosa sia successo')`]];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
