#!/usr/bin/env node
/* Prove del Voxeliaverse rifatto (9.1): le mappe vecchie, la Riva secca, le quattro Aldorie del «e se...», il finale.
   Uso, dalla cartella del progetto:  sh build.sh && node tools/prova_voxeliaverse.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
const H=`const f7=()=>{const o=cr80();o.cu9=Object.assign(o.cu9||{},{f7:1});LS.set(CRK80,o)};const arriva=e=>{const x=e.px|0,y=e.py|0;for(let a=-1;a<2;a++)for(let b=-1;b<2;b++){const u=x+a,v=y+b;if(u>=0&&v>=0&&u<N&&v<N&&WK(M[v][u])&&path(P.px|0,P.py|0,u,v).length)return true}return false};`;
const PROVE=[
  ['ordine e rotazione delle gemme del menu',`${H}
    const buttons=()=>Array.from(document.querySelectorAll('#crchips button'),b=>CRGEM[+b.dataset.i].k);
    for(const unlocked of [false,true]){
      if(unlocked){f7();cr7Sync();cr7Sync()}
      const expected=['story',...(unlocked?['settima']:[]),'ow','rotta','parco','mondi','film'];
      if(String(buttons())!==String(expected))throw new Error('ordine dei pulsanti: '+buttons());
      crPick(0);
      if(unlocked){crPick(6);const xs=[0,6,1].map(i=>crGemW(i,CRW.target)[0]);if(!(xs[0]<xs[1]&&xs[1]<xs[2]))throw new Error('ordine visivo Storia, Voxeliaverse, Tomorrow');crPick(0)}
      for(const dir of [1,-1])for(let n=1;n<=expected.length;n++){
        const before=CRW.target;crStep(dir);
        const k=expected[(expected.length+dir*n)%expected.length];
        if(CRGEM[CRW.sel].k!==k||(CRW.target-before)*dir>=0)throw new Error('freccia '+dir+' verso '+k)
      }
    }`],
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
  ['morire in una realtà riporta alla Riva',`${NUOVA}${H}f7();P.alc={lib:1};vvO().pr=1;vvC('occhi').a=1;load('vv_occhi','vvriva');try{cl()}catch(_){}const g=P.g,x=P.xp;P.hp=0;die();await new Promise(z=>setTimeout(z,1500));try{cl()}catch(_){}if(Zk!=='vvriva')throw new Error('si risveglia in '+Zk);if(P.hp<=0||P.g!==g||P.xp!==x)throw new Error('ha perso qualcosa');if(!started)throw new Error('la partita è finita')`],
  ['il finale solo con quattro pagine',`${NUOVA}${H}f7();P.alc={lib:1};vvO().p={ciamb:1,pietra:1,thal:1};load('vvriva','town');const sf=ents.find(e=>e.nid==='senzaforma');PA=sf;act(sf);pn('npc');if(/L.ultima pagina/.test($('pn').innerText))throw new Error('il finale si apre con tre pagine');cl();
      vvO().p.occhi=1;PA=sf;act(sf);pn('npc');if(!/L.ultima pagina/.test($('pn').innerText))throw new Error('manca il pulsante del finale');const g=P.g;vvFinale();const w=$('vvfin');if(!w||w.style.display==='none')throw new Error('il finale non si apre');
      for(let i=0;i<VVFIN.length;i++){vvFinShow(i);if(!w.innerText.includes(VVFIN[i].slice(0,20)))throw new Error('pagina '+i+' non si vede')}if(!/aspettarmi/.test(VVFIN.join(' ')))throw new Error('manca «Ora sai dove aspettarmi»');vvFinClose();
      if(!vvO().fin)throw new Error('il finale non si segna');if(P.g<=g)throw new Error('niente ricompensa');const g2=P.g;vvFinale();vvFinClose();if(P.g!==g2)throw new Error('la ricompensa si prende due volte');if(!/vvFinale/.test(secretsHTML()))throw new Error('manca nel Diario')`],
  ['il finale si salva',`${NUOVA}${H}f7();P.alc={lib:1};vvO().p={ciamb:1,pietra:1,thal:1,occhi:1};vvFinale();vvFinClose();save();const s=LS.get(SAVEK,null);if(!s.p.vv||!s.p.vv.fin)throw new Error('non si salva');for(const r of VVR)if(!s.p.vv.p[r])throw new Error('pagina non salvata '+r)`],
  ['i salvataggi del Voxeliaverse di prima',`${NUOVA}${H}const o=cr80();o.vxv={b:[{s:4242,sv:1,n:'Zorkla'}],n:3,k:1};LS.set(CRK80,o);f7();load('vvriva','town');for(let i=0;i<3;i++)upd(1/30);draw();cr7Sync()`],
  ['il finale è tradotto',`${NUOVA}for(const k of[...VVFIN,...Object.values(VVSF).flat()])if(i18En(k)===k)throw new Error('non tradotto: '+k.slice(0,40))`],
  ['i capitoli si fanno passo dopo passo fino alla pagina',`${NUOVA}${H}filmPlay=(id,cb)=>{if(!FILMS[id])throw new Error('manca il filmato '+id);if(cb)cb()};f7();P.alc={lib:1};P.lv=30;recalc();DEV.god=1;SET.film=0;const W=ms=>new Promise(z=>setTimeout(z,ms));
    for(const r of VVR){load('vv_'+r,'vvriva');try{cl()}catch(_){}let giri=0;
      while(vvT(r)&&giri++<30){const T=vvT(r),s0=vvC(r).s;if(!storyObj().includes(T.ob.slice(0,15)))throw new Error(r+' passo '+s0+': obiettivo in alto sbagliato: '+storyObj());
        if(T.t==='talk'){npcMarks();const e=ents.find(q=>q.k==='npc'&&q.nid===T.who);if(!e)throw new Error(r+': manca '+T.who);if(e.qm!=='!')throw new Error(r+': manca il «!» su '+T.who);if(!arriva(e))throw new Error(r+': '+T.who+' non si raggiunge');
          PA=e;act(e);pn('npc');if(!/vvTalk/.test($('pn').innerHTML))throw new Error(r+': manca «Ascolta» su '+T.who);vvTalk();await W(60);for(let i=0;i<9&&VVSAY;i++)vvPage();cl()}
        else if(T.t==='go'){const m=ents.find(q=>q.k==='vvm');if(!m)throw new Error(r+': manca il segno del passo «vai»');if(!arriva(m))throw new Error(r+': il segno non si raggiunge');P.px=m.px;P.py=m.py;upd(1/30);await W(60);try{cl()}catch(_){}}
        else if(T.t==='col'){const L=ents.filter(q=>q.k==='vvo');if(L.length!==T.n)throw new Error(r+': oggetti '+L.length+'/'+T.n);for(const q of L){if(!arriva(q))throw new Error(r+': un oggetto non si raggiunge');act(q)}try{cl()}catch(_){}}
        else if(T.t==='kill'){const L=ents.filter(q=>q.vvk===r);if(L.length!==T.n)throw new Error(r+': nemici '+L.length+'/'+T.n);for(const q of L)kill(q);try{cl()}catch(_){}}
        else if(T.t==='look'){const q=ents.find(q=>q.k==='vvi');if(!q||!arriva(q))throw new Error(r+': manca il leggio');act(q);if(!PA||!PA.tx)throw new Error(r+': il leggio non ha testo');cl()}
        else if(T.t==='boss'){const b=ents.find(q=>q.vvb===r);if(!b||!b.boss)throw new Error(r+': manca il boss');if(!arriva(b))throw new Error(r+': il boss non si raggiunge');kill(b)}
        else if(T.t==='page'){const q=ents.find(q=>q.k==='vvpag');if(!q)throw new Error(r+': manca la pagina');act(q);await W(60);try{cl()}catch(_){}}
        if(vvC(r).s===s0)throw new Error(r+': il passo '+s0+' ('+T.t+') non va avanti')}
      if(!vvO().p[r])throw new Error(r+': nessuna pagina');load('vv_'+r,'vvriva');try{cl()}catch(_){}if(ents.some(e=>e.vvb||e.vvk||e.k==='vvpag'))throw new Error(r+': rientrando ci sono boss, nemici o pagina')}`],
  ['un capitolo si riprende dal passo giusto',`${NUOVA}${H}f7();P.alc={lib:1};const c=vvC('ciamb');c.s=3;c.kc=3;save();load('vv_ciamb','vvriva');try{cl()}catch(_){}if(ents.filter(q=>q.vvk==='ciamb').length!==5)throw new Error('ondata: '+ents.filter(q=>q.vvk==='ciamb').length);
    load('vvriva','vv_ciamb');load('vv_ciamb','vvriva');if(ents.filter(q=>q.vvk==='ciamb').length!==5)throw new Error('ondata doppia o persa')`],
  ['i capitoli della 9.1 si azzerano tenendo la pagina',`${NUOVA}${H}f7();P.vv={p:{ciamb:1},c:{ciamb:{t:['ugo'],i:[0,1,2],b:1}}};const c=vvC('ciamb');if(c.s!==0||c.v!==2)throw new Error('non si azzera');if(!vvO().p.ciamb)throw new Error('ha perso la pagina')`],
  ['i capitoli sono tradotti',`${NUOVA}for(const r of VVR){for(const T of VVS[r])for(const k of[T.ob,T.ti,T.tx,T.it].filter(Boolean))if(i18En(k)===k)throw new Error(r+': non tradotto: '+k.slice(0,40));if(i18En(VVGEN[r])===VVGEN[r])throw new Error(r+': battuta generica non tradotta')}`],
  ['i filmati ci sono tutti',`${NUOVA}const ids=['vv_prologo',...VVR.flatMap(r=>['vv_'+r+'_a','vv_'+r+'_m','vv_'+r+'_b'])];for(const id of ids)if(!FILMS[id]||!FILMS[id].L.length)throw new Error('manca '+id);
    for(const r of VVR)for(const T of VVS[r])if(T.film&&!FILMS[T.film])throw new Error(r+': il passo vuole '+T.film)`],
  ['i filmati si vedono senza errori',`${NUOVA}${H}f7();SET.film=1;const ids=['vv_prologo',...VVR.flatMap(r=>['vv_'+r+'_a','vv_'+r+'_m','vv_'+r+'_b'])];
    for(const id of ids){let fine=0;filmPlay(id,()=>{fine=1});await new Promise(z=>setTimeout(z,1800));cineSkip();for(let i=0;i<40&&!fine;i++){await new Promise(z=>setTimeout(z,100));cineSkip()}if(!fine)throw new Error(id+' non finisce')}`],
  ['il prologo parte la prima volta alla Riva',`${NUOVA}${H}f7();const visti=[];filmPlay=(id,cb)=>{visti.push(id);if(cb)cb()};load('vvriva','town');await new Promise(z=>setTimeout(z,500));if(!visti.includes('vv_prologo'))throw new Error('il prologo non parte');
    load('vv_ciamb','vvriva');await new Promise(z=>setTimeout(z,500));if(!visti.includes('vv_ciamb_a'))throw new Error('manca l\\u2019arrivo nella realtà');visti.length=0;load('vvriva','vv_ciamb');load('vv_ciamb','vvriva');await new Promise(z=>setTimeout(z,500));if(visti.length)throw new Error('ripartono: '+visti.join(','))`],
  ['i filmati si rivedono dal menu',`${NUOVA}${H}f7();filmPlay=(id,cb)=>{fMark(id);if(cb)cb()};load('vvriva','town');await new Promise(z=>setTimeout(z,500));filmMenu();const t=$('fmenu').innerText;if(!/Voxeliaverse/.test(t)||!t.includes(FILMS.vv_prologo.n))throw new Error('nel menu dei filmati manca il Voxeliaverse')`],
  ['i filmati sono tradotti',`${NUOVA}const ids=['vv_prologo',...VVR.flatMap(r=>['vv_'+r+'_a','vv_'+r+'_m','vv_'+r+'_b'])];for(const id of ids){const F=FILMS[id];for(const k of[F.n,...F.L.flatMap(s=>[s.tx,s.who].filter(Boolean))])if(i18En(k)===k&&ENX[k]==null)throw new Error(id+': non tradotto: '+k.slice(0,40))}`],
  ['la guerra: il dialogo con l\\u2019uomo senza forma',`${NUOVA}${H}f7();P.alc={lib:1};vvO().pr=1;load('vvriva','town');try{cl()}catch(_){}const sf=ents.find(e=>e.nid==='senzaforma');PA=sf;act(sf);pn('npc');if(!/vvGuerra/.test($('pn').innerHTML))throw new Error('manca il pulsante della guerra');
    vvGuerra();let n=0;while(VVWAR&&VVWAR.i<VVWAR.pg.length-1&&n++<10){if(!$('pn').innerText.trim())throw new Error('pagina vuota');vvWarPage()}if(!/Prima devo mostrarti alcune cose/.test($('pn').innerText))throw new Error('manca «Prima devo mostrarti alcune cose»');
    vvWarPage();if(!/Sconfiggere chi\\?/.test($('pn').innerText))throw new Error('manca la domanda «Sconfiggere chi?»');vvChi();if(!/Non ancora/.test($('pn').innerText)||!/rivelazione pesante/.test($('pn').innerText))throw new Error('manca la risposta');if(!vvO().q)throw new Error('non si segna')`],
  ['la guerra: battute nuove dopo ogni pagina',`${NUOVA}${H}f7();P.alc={lib:1};const v=[];for(const p of[{},{ciamb:1},{ciamb:1,pietra:1},{ciamb:1,pietra:1,thal:1}]){vvO().p=p;v.push(vvSfLine())}if(new Set(v).size!==4)throw new Error('le battute non cambiano: '+v.join(' | '))`],
  ['la guerra è tradotta',`${NUOVA}for(const k of[...VVGUERRA,VVCHI[0],VVCHI[1],...VVSFN])if(i18En(k)===k)throw new Error('non tradotto: '+k.slice(0,40))`],
  ['l\\u2019obiettivo alla Riva secca',`${NUOVA}${H}f7();vvO().pr=1;load('vvriva','town');P.alc={lib:0};if(!/libro/i.test(storyObj()))throw new Error('senza libro: '+storyObj());P.alc={lib:1};if(!/0\\/4/.test(storyObj()))throw new Error('con il libro: '+storyObj());
    vvO().p={ciamb:1,pietra:1,thal:1,occhi:1};if(!/uomo senza forma/i.test(storyObj()))throw new Error('con 4 pagine: '+storyObj())`],
  ['le musiche nuove',`${NUOVA}const K=['vv_riva','vv_guerra','vv_ciamb','vv_pietra','vv_thal','vv_occhi'];for(const k of K){const T=TRK[k];if(!T||!T.sng||!T.parts)throw new Error('manca il brano '+k);
      for(const p in T.parts){const q=T.parts[p];const tot=q.m.trim().split(/\\s+/).reduce((a,x)=>a+(+x.split(':')[1]),0);if(tot!==16*q.ch.length)throw new Error(k+' '+p+': battute sbagliate '+tot)}music(k)}
    if(Z.vvriva.mus!=='vv_riva')throw new Error('la Riva non usa il suo brano');for(const r of VVR)if(Z['vv_'+r].mus!=='vv_'+r)throw new Error(r+' non usa il suo brano');if(FILMS.vv_prologo.mus!=='vv_guerra')throw new Error('il prologo non usa la guerra')`],
  ['pannello sviluppatore: il Voxeliaverse si sblocca subito',`${NUOVA}${H}const o=cr80();if(o.cu9)delete o.cu9.f7;LS.set(CRK80,o);DEV.on=true;DEV.tab='eroe';
    if(!/Voxeliaverse/.test(devBody()))throw new Error('niente riga nel pannello');if(vvLibro()||cr7Has())throw new Error('già sbloccato prima');dv_vvSblocca();
    if(!vvLibro())throw new Error('niente libro A502');if(!cr7Has())throw new Error('niente settima gemma');dv_vvVai();await new Promise(r=>setTimeout(r,1500));if(Zk!=='vvriva')throw new Error('zona '+Zk);
    const d=ents.find(e=>e.k==='vvp'&&e.r==='ciamb');if(!d)throw new Error('niente porta');act(d);await new Promise(r=>setTimeout(r,1500));if(Zk!=='vv_ciamb')throw new Error('la porta non si apre: '+Zk)`],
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
