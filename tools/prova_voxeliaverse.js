#!/usr/bin/env node
/* Prove del Voxeliaverse rifatto (9.1): le mappe vecchie, la Riva secca, le quattro Aldorie del «e se...», il finale.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_voxeliaverse.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
const H=`const f7=()=>{const o=cr80();o.cu9=Object.assign(o.cu9||{},{f7:1});LS.set(CRK80,o)};const arriva=e=>{const x=e.px|0,y=e.py|0;for(let a=-1;a<2;a++)for(let b=-1;b<2;b++){const u=x+a,v=y+b;if(u>=0&&v>=0&&u<N&&v<N&&WK(M[v][u])&&path(P.px|0,P.py|0,u,v).length)return true}return false};`;
const PROVE=[
  ['mappe vecchie',`for(const[k,N,nb]of[['v20',24,4],['v40',48,11],['v51',48,12],['v60',72,25]]){const m=VVMAP[k];if(!m)throw new Error('manca '+k);if(m.N!==N)throw new Error(k+': N '+m.N);
      if(m.M.length!==N||m.M.some(r=>r.length!==N)||m.D.length!==N||m.D.some(r=>r.length!==N))throw new Error(k+': righe sbagliate');if(m.TB.length!==nb)throw new Error(k+': edifici '+m.TB.length);
      if(!m.np.length)throw new Error(k+': nessun personaggio');const c=m.M[m.sp[1]][m.sp[0]];if(c!=='0'&&c!=='4')throw new Error(k+': partenza su '+c);if(!m.col||!m.col.a)throw new Error(k+': colori')}`],
  ['il Voxeliaverse di prima non c\\u2019è più',`${NUOVA}if(Z.vx2stanza)throw new Error('c\\u2019è ancora la stanza dietro la Corona');for(const f of['vx2Room','vxv','vx2Leave'])if(typeof window[f]!=='undefined'||(()=>{try{return eval('typeof '+f)!=='undefined'}catch(_){return false}})())throw new Error('c\\u2019è ancora '+f)`],
  ['dalla settima gemma alla Riva secca',`${NUOVA}${H}f7();cr7Sync();const g=CRGEM.find(q=>q.k==='settima');if(!g)throw new Error('manca la settima gemma');if(!/e se/i.test(g.d))throw new Error('la gemma parla ancora della stanza: '+g.d);g.go();await new Promise(r=>setTimeout(r,900));if(Zk!=='vvriva')throw new Error('si arriva in '+Zk)`],
  ['dopo il filmato alla Riva secca',`${NUOVA}${H}f7();f9After(false);await new Promise(r=>setTimeout(r,1200));if(Zk!=='vvriva')throw new Error('si arriva in '+Zk)`],
  ['la Riva secca',`${NUOVA}${H}f7();load('vvriva','town');const sf=ents.filter(e=>e.nid==='senzaforma');if(sf.length!==1)throw new Error('uomo senza forma: '+sf.length);const P5=ents.filter(e=>e.k==='vvp');if(P5.length!==5)throw new Error('porte: '+P5.length);
      for(const r of['ciamb','pietra','thal','occhi','menu'])if(!P5.some(e=>e.r===r))throw new Error('manca la porta '+r);for(const e of[...P5,sf[0]])if(!arriva(e))throw new Error('non si raggiunge '+(e.r||e.nid));P.px=7.5;P.py=7.5;for(let i=0;i<3;i++)upd(1/30);draw()`],
  ['senza libro le porte sono chiuse',`${NUOVA}${H}f7();P.alc={lib:0};load('vvriva','town');const e=ents.find(q=>q.k==='vvp'&&q.r==='ciamb');const detti=[],m0=msg;msg=x=>{detti.push(x);m0(x)};act(e);await new Promise(r=>setTimeout(r,500));if(Zk!=='vvriva')throw new Error('si entra senza libro');if(!detti.some(x=>/libro/i.test(x)))throw new Error('manca il messaggio del libro')`],
  ['la porta del menu',`${NUOVA}${H}f7();load('vvriva','town');act(ents.find(q=>q.k==='vvp'&&q.r==='menu'));await new Promise(r=>setTimeout(r,500));if(started)throw new Error('non torna al menu')`],
  ['le realtà si caricano e si disegnano',`${NUOVA}${H}f7();P.alc={lib:1};for(const r of VVR){load('vvriva','town');const e=ents.find(q=>q.k==='vvp'&&q.r===r);vvPorta(e);await new Promise(z=>setTimeout(z,700));try{cl()}catch(_){}
      if(Zk!=='vv_'+r)throw new Error(r+': si arriva in '+Zk);const m=VVMAP[VVRM[r]];if(N!==m.N)throw new Error(r+': misura '+N);for(const[x,y]of[[P.px,P.py],[m.N/2,m.N/2],[3,3],[m.N-3,m.N-3]]){P.px=x;P.py=y;for(let i=0;i<2;i++)upd(1/30);draw()}}`],
  ['le caselle sono quelle della versione vecchia',`${NUOVA}${H}f7();for(const r of VVR){load('vv_'+r,'vvriva');const m=VVMAP[VVRM[r]];let diff=0;for(let y=0;y<N;y++)for(let x=0;x<N;x++){const a=+m.M[y][x],b=M[y][x];if(a!==b&&!ents.some(e=>e.k==='po'&&(e.px|0)===x&&(e.py|0)===y))diff++}
      if(diff>2)throw new Error(r+': '+diff+' caselle diverse dalla '+m.v)}`],
  ['porte e cancelli delle realtà sono chiusi',`${NUOVA}${H}f7();for(const r of VVR){load('vv_'+r,'vvriva');try{cl()}catch(_){}const P0=ents.filter(e=>e.k==='po');const rit=P0.filter(e=>e.to==='vvriva');if(rit.length!==1)throw new Error(r+': porte di ritorno '+rit.length);
      for(const e of P0)if(e.to!=='vvriva'&&!(e.lock&&!(P.unl&&P.unl[e.lock])))throw new Error(r+': porta aperta verso '+e.to);const z0=Zk;for(const e of P0.filter(e=>e.to!=='vvriva').slice(0,3)){act(e);await new Promise(z=>setTimeout(z,200));if(Zk!==z0)throw new Error(r+': si esce verso '+Zk)}
      if(!arriva(rit[0]))throw new Error(r+': la porta di ritorno non si raggiunge')}`],
  ['i personaggi delle realtà si raggiungono',`${NUOVA}${H}f7();for(const r of VVR){load('vv_'+r,'vvriva');try{cl()}catch(_){}const L=ents.filter(e=>e.k==='npc');if(!L.length)throw new Error(r+': nessun personaggio');for(const e of L)if(!arriva(e))throw new Error(r+': '+e.nid+' non si raggiunge')}`],
  ['niente missioni secondarie nelle realtà',`${NUOVA}${H}f7();P.lv=30;for(const r of VVR){load('vv_'+r,'vvriva');for(const e of ents.filter(q=>q.k==='npc'))if(qAvail(e.nid))throw new Error(r+': '+e.nid+' offre '+qAvail(e.nid))}`],
  ['morire in una realtà riporta alla Riva',`${NUOVA}${H}f7();P.alc={lib:1};load('vv_occhi','vvriva');try{cl()}catch(_){}const g=P.g,x=P.xp;P.hp=0;die();await new Promise(z=>setTimeout(z,1500));try{cl()}catch(_){}if(Zk!=='vvriva')throw new Error('si risveglia in '+Zk);if(P.hp<=0||P.g!==g||P.xp!==x)throw new Error('ha perso qualcosa');if(!started)throw new Error('la partita è finita')`],
  ['i capitoli si fanno fino alla pagina',`${NUOVA}${H}f7();P.alc={lib:1};P.lv=30;recalc();DEV.god=1;for(const r of VVR){load('vv_'+r,'vvriva');try{cl()}catch(_){}const C=VVC[r],boss=()=>ents.find(e=>e.vvb===r);
      if(boss())throw new Error(r+': il boss c\\u2019è da subito');const ids=Object.keys(C.t);for(const id of ids){const e=ents.find(q=>q.nid===id);if(!e)throw new Error(r+': manca '+id);if(!arriva(e))throw new Error(r+': '+id+' non si raggiunge');PA=e;act(e);pn('npc');cl()}
      await new Promise(z=>setTimeout(z,120));if(boss())throw new Error(r+': il boss arriva prima degli indizi');const I=ents.filter(e=>e.k==='vvi');if(I.length!==C.i.length)throw new Error(r+': indizi '+I.length);
      for(const e of I){if(!arriva(e))throw new Error(r+': indizio non raggiungibile');act(e);if(!PA||!PA.tx)throw new Error(r+': indizio senza testo');cl()}const b=boss();if(!b||!b.boss)throw new Error(r+': il boss non arriva');if(!arriva(b))throw new Error(r+': il boss non si raggiunge');
      kill(b);const pg=ents.find(e=>e.k==='vvpag'&&e.r===r);if(!pg)throw new Error(r+': il boss non lascia la pagina');act(pg);if(!vvO().p[r])throw new Error(r+': la pagina non si prende');
      load('vv_'+r,'vvriva');try{cl()}catch(_){}if(boss()||ents.some(e=>e.k==='vvpag'))throw new Error(r+': rientrando boss o pagina doppi')}
    load('vvriva','vv_occhi');for(const r of VVR)if(!vvO().p[r])throw new Error('manca la pagina '+r)`],
  ['un capitolo a metà si salva',`${NUOVA}${H}f7();P.alc={lib:1};load('vv_ciamb','vvriva');try{cl()}catch(_){}const e=ents.find(q=>q.nid==='ugo');PA=e;act(e);pn('npc');cl();save();const s=LS.get(SAVEK,null);if(!s.p.vv||!s.p.vv.c||!s.p.vv.c.ciamb||!s.p.vv.c.ciamb.t.includes('ugo'))throw new Error('non si salva')`],
  ['i capitoli sono tradotti',`${NUOVA}for(const r of VVR){const C=VVC[r];const L=[C.intro,C.pre,C.g,...Object.values(C.t).flat(),...C.i.flatMap(q=>[q[2],q[3]]),E[C.b[0]].n,VVPORTE[r].n,VVPORTE[r].ti];for(const k of L)if(i18En(k)===k)throw new Error(r+': non tradotto: '+k.slice(0,40))}`],
  ['il finale solo con quattro pagine',`${NUOVA}${H}f7();P.alc={lib:1};vvO().p={ciamb:1,pietra:1,thal:1};load('vvriva','town');const sf=ents.find(e=>e.nid==='senzaforma');PA=sf;act(sf);pn('npc');if(/L.ultima pagina/.test($('pn').innerText))throw new Error('il finale si apre con tre pagine');cl();
      vvO().p.occhi=1;PA=sf;act(sf);pn('npc');if(!/L.ultima pagina/.test($('pn').innerText))throw new Error('manca il pulsante del finale');const g=P.g;vvFinale();const w=$('vvfin');if(!w||w.style.display==='none')throw new Error('il finale non si apre');
      for(let i=0;i<VVFIN.length;i++){vvFinShow(i);if(!w.innerText.includes(VVFIN[i].slice(0,20)))throw new Error('pagina '+i+' non si vede')}if(!/aspettarmi/.test(VVFIN.join(' ')))throw new Error('manca «Ora sai dove aspettarmi»');vvFinClose();
      if(!vvO().fin)throw new Error('il finale non si segna');if(P.g<=g)throw new Error('niente ricompensa');const g2=P.g;vvFinale();vvFinClose();if(P.g!==g2)throw new Error('la ricompensa si prende due volte');if(!/vvFinale/.test(secretsHTML()))throw new Error('manca nel Diario')`],
  ['il finale si salva',`${NUOVA}${H}f7();P.alc={lib:1};vvO().p={ciamb:1,pietra:1,thal:1,occhi:1};vvFinale();vvFinClose();save();const s=LS.get(SAVEK,null);if(!s.p.vv||!s.p.vv.fin)throw new Error('non si salva');for(const r of VVR)if(!s.p.vv.p[r])throw new Error('pagina non salvata '+r)`],
  ['i salvataggi del Voxeliaverse di prima',`${NUOVA}${H}const o=cr80();o.vxv={b:[{s:4242,sv:1,n:'Zorkla'}],n:3,k:1};LS.set(CRK80,o);f7();load('vvriva','town');for(let i=0;i<3;i++)upd(1/30);draw();cr7Sync()`],
  ['il finale è tradotto',`${NUOVA}for(const k of[...VVFIN,...Object.values(VVSF).flat()])if(i18En(k)===k)throw new Error('non tradotto: '+k.slice(0,40))`],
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
