#!/usr/bin/env node
/* Prove della nuova armeria (8.19): 12 armi, 8 armature e 8 elmi delle fazioni, 6 scudi. Apre voxelia.html in un browser
   senza finestra, una pagina nuova per ogni prova; la prova fallisce se lancia un errore o se la pagina ne lancia uno.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_armeria.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;begin(1,null);try{cl()}catch(e){}`;
// i nomi degli oggetti nuovi e il tipo di modello che devono avere
const NOMI=`const NOMI={w:{'Katana':'kat','Scimitarra':'sci','Mazza chiodata':'mzc','Flagello':'fla','Alabarda':'hal','Spadone':'gsw','Stocco':'stc','Ascia bipenne':'bip','Martello da guerra':'wrh','Bastone runico':'run','Lancia draconica':'drl','Falcione':'gla'},
  c:{'Tabarro della Guardia':'cgua','Giubba della Gilda':'cgil','Toga del Collegio':'ccol','Sopravveste del Tempio':'ctem','Gilet dei Campi':'ccam','Giacca del Porto':'cpor',"Saio dell'Occhio":'cocc','Usbergo della Legione':'cleg'},
  h:{'Barbuta della Guardia':'hgua','Cappello della Gilda':'hgil','Cappello a punta del Collegio':'hcol','Elmo del Tempio':'htem','Cappello di paglia':'hcam','Tricorno del Porto':'hpor',"Cappuccio dell'Occhio":'hocc','Elmo cornuto della Legione':'hleg'},
  s:{'Scudo torre':'tor','Scudo rotondo':'rot','Scudo chiodato':'chi','Scudo araldico':'ara','Scudo draconico':'dra','Scudo di cristallo':'cri'}};`;
const PROVE=[
  ['tipi nuovi',`${NOMI}for(const s in NOMI)for(const n in NOMI[s])if(!EQT[s].includes(NOMI[s][n]))throw new Error('EQT.'+s+' non ha '+NOMI[s][n]);
    if(EQT.w.length!==20||EQT.h.length!==12||EQT.c.length!==11||EQT.s.length!==9)throw new Error('tipi: '+[EQT.w.length,EQT.h.length,EQT.c.length,EQT.s.length])`],
  ['nome → modello',`${NOMI}for(const s in NOMI)for(const n in NOMI[s])for(const suf of['',' d\\'Acciaio',' +2']){const ty=itype({s,n:n+suf});if(ty!==NOMI[s][n])throw new Error(n+suf+' → '+ty+' invece di '+NOMI[s][n])}
    const vecchi=[['s','Scudo del Drago','kite'],['w','Lancia del Drago','spr'],['w','Spada','swd'],['w','Pugnale','dag'],['h','Elmo','helm'],['h','Cappuccio','hood'],['c','Corazza','plate'],['c','Tunica','robe'],['s','Brocchiere','buck'],['w','Mazza','ham']];
    for(const[s,n,ty]of vecchi)if(itype({s,n})!==ty)throw new Error(n+' è cambiato: '+itype({s,n}))`],
  ['pezzi al braccio giusto',`${NOMI}for(const ty of Object.values(NOMI.w))for(const q of wpnL(ty,'#cccccc'))if(!(q[0]+q[3]/2>.18&&q[2]>8.6))throw new Error(ty+': pezzo fuori dal braccio destro '+q.slice(0,6));
    for(const ty of Object.values(NOMI.s))for(const q of shdL(ty,'#cccccc'))if(!(q[0]+q[3]/2<-.25&&q[2]>=8.6&&q[2]<22))throw new Error(ty+': pezzo fuori dal braccio sinistro '+q.slice(0,6));
    for(const ty of Object.values(NOMI.c))for(const q of armL(ty,'#cccccc'))if(q[0]+q[3]/2>.18&&q[2]>5&&q[0]+q[3]/2<.21)throw new Error(ty+': pezzo del busto che si muove col braccio '+q.slice(0,6))`],
  ['eroe con ogni equipaggiamento',`${NOMI}const W=Object.values(NOMI.w),H=Object.values(NOMI.h),C=Object.values(NOMI.c),S=Object.values(NOMI.s);
    for(let i=0;i<12;i++){const ty=[W[i],H[i%8],C[i%8],S[i%6]].join('.');const L=heroL(apFix(APD),2,2,2,0,2,0,ty);if(!L.length||L.some(q=>q.length!==7||q.slice(0,6).some(v=>!Number.isFinite(v))||!/^#[0-9a-f]{6}$/i.test(q[6])))throw new Error('modello rotto: '+ty)}
    for(const c of C){const L=heroL(apFix(APD),2,-1,-1,0,-1,0,'-.-.'+c+'.-'),tu=L.find(q=>q[2]===9&&q[5]===12);if(!tu||tu[6]!==EQTU[c])throw new Error(c+': il busto non ha il colore della fazione')}
    const a=apFix(APD);a.hs=1;a.hc=APO.hc.c.findIndex(c=>!['#5a3a1e','#1a1020','#d4af37'].includes(c));for(const h of['hgil','hcol','hcam','hpor']){const L=heroL(a,-1,2,-1,0,-1,0,'-.'+h+'.-.-');if(!L.some(q=>q[6]===APO.hc.c[a.hc]))throw new Error(h+': sotto il cappello spariscono i capelli')}
    const L=heroL(a,-1,2,-1,0,-1,0,'-.hleg.-.-');if(L.some(q=>q[6]===APO.hc.c[a.hc]))throw new Error('sotto l\\u2019elmo cornuto si vedono i capelli')`],
  ['icone e modellini',`${NOMI}for(const s in NOMI)for(const n in NOMI[s])for(const r of[0,3]){const u=icon({s,n,r});if(!/^data:image\\/png/.test(u))throw new Error('niente icona per '+n);const L=dropL({s,n,r});if(!L.length)throw new Error('niente modellino per '+n)}`],
  ['mosse',`${NOMI}for(const ty of Object.values(NOMI.w)){const W=CBW[ty];if(!W||W.c3.length!==3||!W.hv||!W.hv.n||!CBN[ty]||!STW[ty])throw new Error('mancano le mosse di '+ty);
    if(new Set(W.c3.map(m=>m.n)).size<2)throw new Error(ty+': le tre mosse hanno lo stesso nome');for(const m of W.c3)if(!['arc','line','circ','proj','chain'].includes(m.sh))throw new Error(ty+': forma '+m.sh)}
    const firme=Object.values(NOMI.w).map(ty=>JSON.stringify(CBW[ty]));if(new Set(firme).size!==12)throw new Error('due armi hanno lo stesso moveset')`],
  ['colpi in partita',`${NUOVA}${NOMI}P.lv=20;recalc();DEV.god=1;for(const n in NOMI.w){const ty=NOMI.w[n];P.eq.w={u:uid(),s:'w',r:2,v:40,n,p:1};recalc();if(cbCls()!==ty)throw new Error(n+': classe '+cbCls());
      for(const e of ents.filter(q=>q.k==='en'))ents.splice(ents.indexOf(e),1);const e=mk(ty==='run'?'goblin':'goblin',P.px+1,P.py);e.hp=e.mx=99999;ents.push(e);P.tg=e;
      for(let st=0;st<3;st++){cbDo(st,{first:1});for(let i=0;i<30;i++)upd(1/30)}cbHeavy(1);for(let i=0;i<60;i++)upd(1/30);
      if(!(e.hp<99999)||!ents.includes(e)&&false)throw new Error(n+': il nemico non è stato colpito')}`],
  ['bottino',`${NOMI}const visti=new Set();for(let i=0;i<6000;i++){const it=item(10,0);visti.add(it.n.replace(/ d'Acciaio| delle Rune| del Drago$/,''));const f=NOMI[it.s]&&Object.keys(NOMI[it.s]).find(n=>it.n.startsWith(n));
      if(f&&(it.s==='c'||it.s==='h')&&it.n!==f)throw new Error('il pezzo di fazione ha il suffisso: '+it.n);if(/draconic.* del Drago/.test(it.n))throw new Error('nome doppio: '+it.n)}
    for(const s in NOMI)for(const n in NOMI[s])if(!visti.has(n))throw new Error(n+' non esce mai nel bottino')`],
  ['nomi in inglese',`${NOMI}for(const s in NOMI)for(const n in NOMI[s]){const e=i18En(n);if(!e||ENX[n]==null)throw new Error(n+' non è tradotto');if(s==='w'||s==='s'){const e2=i18En(n+' delle Rune');if(e2===n+' delle Rune')throw new Error(n+' delle Rune non è tradotto')}}
    for(const ty of Object.values(NOMI.w)){for(const k of[...CBW[ty].c3.map(m=>m.n),CBW[ty].hv.n,CBN[ty]])if(ENX[k]==null)throw new Error('non tradotto: '+k)}`],
  ['niente pezzi che si compenetrano',`${NOMI}const W=Object.values(NOMI.w),H=Object.values(NOMI.h),C=Object.values(NOMI.c),S=Object.values(NOMI.s),tys=[];for(let i=0;i<12;i++)tys.push([W[i],H[i%8],C[i%8],S[i%6]].join('.'));tys.push('swd.helm.plate.kite','axe.hood.robe.buck','spr.crn.mail.pav');
    // 9.0.3: due pezzi possono toccarsi se quello disegnato dopo arriva almeno dove arriva l'altro (est, sud, alto; nella vista di lato basta est e alto): non si vede nessuna compenetrazione
    const dentro=(a,c)=>Math.min(a[0]+a[3],c[0]+c[3])-Math.max(a[0],c[0])>.005&&Math.min(a[1]+a[4],c[1]+c[4])-Math.max(a[1],c[1])>.005&&Math.min(a[2]+a[5],c[2]+c[5])-Math.max(a[2],c[2])>.1;
    for(const ty of tys)for(const sw of[0,.12]){let L=heroL(apFix(APD),2,2,2,0,2,0,ty);if(sw){const k=1-sw/.25,up=k<.45?k/.45:1-(k-.45)/.55;L=L.map(q=>q[0]+q[3]/2>.18&&q[2]>7?[q[0],q[1]+k*.22,q[2]+up*8,q[3],q[4],q[5],q[6]]:q)}
      for(const fc of[0,1]){const O=isoOrder(rotL(L,0),fc);for(let i=0;i<O.length;i++)for(let j=i+1;j<O.length;j++)if(dentro(O[i],O[j])&&!(O[j][0]+O[j][3]>=O[i][0]+O[i][3]-.004&&(fc||O[j][1]+O[j][4]>=O[i][1]+O[i][4]-.004)&&O[j][2]+O[j][5]>=O[i][2]+O[i][5]-.08))throw new Error(ty+': due pezzi si compenetrano ancora '+O[i].slice(0,6).map(v=>+v.toFixed(3))+' / '+O[j].slice(0,6).map(v=>+v.toFixed(3)))}}`],
  ['le braccia si muovono camminando',`${NOMI}const dx=q=>q[0]+q[3]/2,dest=q=>dx(q)>.18&&q[2]>5,sin=q=>dx(q)<-.25&&q[2]>=5&&q[2]<=22,my=(L,f)=>{const v=L.filter(f);return v.reduce((a,q)=>a+q[1]+q[4]/2,0)/v.length};
    for(const ty of['kat.hgua.cgua.tor','swd.-.-.kite','-.-.-.-']){const L=heroL(apFix(APD),2,2,2,0,2,0,ty),A=walkLegs(L,Math.PI/2),B=walkLegs(L,-Math.PI/2);
      const r=my(A,dest)-my(B,dest),l=my(A,sin)-my(B,sin);if(Math.abs(r)<.08||Math.abs(l)<.08)throw new Error(ty+': le braccia non si muovono ('+r.toFixed(2)+', '+l.toFixed(2)+')');if(r*l>=0)throw new Error(ty+': le braccia vanno nello stesso verso');
      for(let k=0;k<L.length;k++){const q=L[k];if(Math.abs(dx(q))<.15&&q[2]>5&&(A[k][1]!==q[1]||A[k][2]!==q[2]))throw new Error(ty+': si muove anche il busto')}
      if(!A.some((q,k)=>q[2]!==L[k][2]&&L[k][2]<.5))throw new Error(ty+': le gambe non si alzano più')}`],
  ['velocità del disegno',`${NOMI}const L0=heroL(apFix(APD),2,2,2,0,2,0,'kat.hgua.cgua.tor');ISOC.clear();let t0=performance.now();for(let f=0;f<240;f++){const L=walkLegs(L0,f/30*10);isoOrder(L,0)}const ms=(performance.now()-t0)/240;
    if(ISOC.size>200)throw new Error('il passo non si ripete in cache: '+ISOC.size+' pose');t0=performance.now();for(let f=0;f<240;f++)isoOrder(walkLegs(L0,f/30*10),0);const ms2=(performance.now()-t0)/240;if(ms2>.15)throw new Error('disegnare l\u2019eroe costa '+ms2.toFixed(2)+' ms');
    for(let i=0;i<6000;i++)isoOrder([[i*.01,0,0,.1,.1,1,'#ffffff'],[0,0,0,.05,.05,.5,'#000000']],0);if(ISOC.size>4500)throw new Error('la cache cresce senza limite')`],
  ['Ispettore Carlo',`${NUOVA}if(!NPCS.carlo||NPCS.carlo.n!=='Ispettore Carlo')throw new Error('manca l\u2019Ispettore Carlo tra i personaggi');const e=mkNpc('carlo',5,5);
    if(!Array.isArray(e.m)||e.m.length<40||e.m.some(q=>q.length!==7||q.slice(0,6).some(v=>!Number.isFinite(v))))throw new Error('il modello di Carlo non è il suo');if(!e.m.some(q=>q[6]==='#b89a78'))throw new Error('manca l\u2019impermeabile');
    for(const z of['town','nord','campi','porto','vecchia','in_castle']){load(z,'town');try{cl()}catch(_){}if(ents.some(q=>q.nid==='carlo'))throw new Error('Carlo è in '+z+': deve stare solo alla Gazzetta')}
    if(ENX['Ispettore Carlo']==null)throw new Error('il nome non è tradotto');for(const l of NPCS.carlo.ln)if(ENX[l]==null)throw new Error('frase non tradotta: '+l)`],
  ['Carlo alla Gazzetta: il caso del Montalbo Butcher',`${NUOVA}load('in_gazzetta','town');try{cl()}catch(_){}const e=ents.find(q=>q.nid==='carlo');if(!e)throw new Error('Carlo non è alla Gazzetta');if(M[e.py|0][e.px|0]!==0)throw new Error('Carlo è dentro un mobile');
    {let ok=0;const d0=drawHero;drawHero=function(L){if(L===e.m||L&&L.length===e.m.length&&L[0]&&L[0][6]===e.m[0][6])ok=1;return d0.apply(this,arguments)};P.px=e.px-1;P.py=e.py;upd(1/30);draw();drawHero=d0;if(!ok)throw new Error('Carlo si disegna senza ordine (drawL invece di drawHero)')}
    PA=e;pn('npc');const pan=document.querySelector('#panel')||document.body;let h=pan.innerHTML;const L=QA.carlo;if(!L||L.length<6)throw new Error('mancano le domande sul caso');
    const tx=L.map(q=>q[1]).join(' ');for(const w of['Andorra','Montalbo','tropical','crimini','mare','sacc'])if(!tx.includes(w)&&!L.map(q=>q[0]).join(' ').includes(w)&&!(w==='tropical'&&/tropicale/.test(tx)))throw new Error('il caso non parla di '+w);
    const b=[...document.querySelectorAll('.qa button')].find(x=>/Montalbo/.test(x.textContent));if(!b)throw new Error('nel dialogo manca la domanda sul Montalbo Butcher');b.click();h=document.body.innerHTML;if(!/Macellaio di Montalbo|Montalbo Butcher/.test(h.replace(/<[^>]+>/g,'')))throw new Error('la risposta non compare');
    for(const q of L)for(const k of q)if(ENX[k]==null)throw new Error('non tradotto: '+k.slice(0,40))`],
  ['uomo senza forma in attesa',`${NUOVA}const d=NPCS.senzaforma;if(!d||d.n!=="L'uomo senza forma")throw new Error('manca l\u2019uomo senza forma');if(NPCS.senzanome)throw new Error('è rimasto il vecchio uomo senza nome');
    const e=mkNpc('senzaforma',5,5);if(!Array.isArray(e.m)||e.m.length<60||!e.m.some(q=>q[6]==='#120c1e'))throw new Error('il modello non è il suo');
    const F=[...Array(12)].map((_,i)=>JSON.stringify(senzaformaL(i)));if(new Set(F).size!==12)throw new Error('le fasi non cambiano');
    if(Math.max(...e.m.map(q=>q[2]+q[5]))<36)throw new Error('deve essere più alto dell\u2019eroe');ents.push(e);e.px=P.px+1;e.py=P.py;upd(1/30);{let ok=0;const d0=drawHero;drawHero=function(L){if(L&&L.cf&&L.some(q=>q[6]==='#120c1e'))ok=1;return d0.apply(this,arguments)};draw();drawHero=d0;if(!ok)throw new Error('si disegna senza ordine (drawL invece di drawHero)')}const m1=e.m;const t0=performance.now();while(performance.now()-t0<450);upd(1/30);draw();if(e.m===m1)throw new Error('mentre lo si disegna non cambia fase');ents.splice(ents.indexOf(e),1);
    for(const z of['town','vecchia','tolomino','nord','rovine','in_castle']){load(z,'town');try{cl()}catch(_){}if(ents.some(q=>q.nid==='senzaforma'))throw new Error('è già in '+z+': deve restare in attesa')}
    for(const k of[d.n,...d.ln])if(ENX[k]==null)throw new Error('non tradotto: '+k)`],
  ['chimere senza tipi nuovi',`if(MX55T.w.length!==8||MX55T.s.length!==3)throw new Error('le chimere vedono i tipi nuovi')`],
];
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
