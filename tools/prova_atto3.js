#!/usr/bin/env node
/* Prove dell'Atto III · La guerra delle realtà (10.0). Uso, dalla cartella del progetto:
   sh build.sh && node tools/prova_atto3.js [parte del nome]   */
const path=require('path');
let chromium;try{({chromium}=require('playwright'))}catch(e){console.error('✗ manca Playwright: npm i -D playwright && npx playwright install chromium');process.exit(2)}
const FILE='file://'+path.join(path.resolve(__dirname,'..'),'voxelia.html'),FILTRO=process.argv[2]||'';
const NUOVA=`localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');SET.film=0;SET.cine=0;SET.lang='it';begin(1,null);try{cl()}catch(e){}`;
// H: dorme; FILM: i filmati partono e finiscono subito (si segna quali); atto(s): Storia finita, Voxeliaverse finito, Atto III al passo s;
// va(z): entra nella zona z e aspetta; uccidi(): fa morire i nemici dell'atto presenti; dici(): ascolta il dialogo del passo fino in fondo
const H=`const dorme=(ms)=>new Promise(r=>setTimeout(r,ms||80));window.__film=[];window.__fp0=window.__fp0||filmPlay;window.__err=window.__err||[];
  filmPlay=function(id,cb){window.__film.push(id);if(cb)setTimeout(cb,0)};
  const atto=(s,o)=>{P.te=2;P.st=6;P.a88=Object.assign(P.a88||{},{s:8});P.vv={fin:1,p:{ciamb:1,pietra:1,thal:1,occhi:1},pr:1,c:{}};P.a3=Object.assign({s:s|0,kc:0,got:[],dead:{}},o||{})};
  const va=async(z)=>{load(z);await dorme(250)};
  const nemici=()=>ents.filter(e=>e.k==='en'&&e.a3k);
  const uccidi=()=>{for(const e of nemici()){e.hp=0;kill(e)}};
  const dici=async()=>{a3Talk();await dorme(30);for(let i=0;i<40&&A3SAY;i++){a3Page();await dorme(5)}await dorme(30)};
  const npc=id=>ents.find(e=>e.k==='npc'&&e.nid===id);`;
// Il proiettore vero conclude la scena e richiama il gioco; si accorcia solo l'attesa.
const FILM_REALE=`filmPlay=window.__fp0;
  const fineFilm=async(id)=>{
    for(let k=0;k<500&&(!CN||CN.film!==id||CN.t===0);k++)await dorme(20);
    if(!CN||CN.film!==id||CN.t===0)throw new Error('il filmato non parte: '+id);
    CN.t=CN.L.reduce((tot,s)=>tot+s.d,0)-.1;filmDraw(.2);
    if(CN&&CN.film===id)throw new Error('il filmato non finisce: '+id)};`;
const PROVE=[
  ['non parte prima del finale del Voxeliaverse',`${NUOVA}${H}P.te=2;P.vv={fin:0,p:{},pr:1};delete P.a3;await va('town');if(a3On())throw new Error('a3On vero senza il Voxeliaverse');if(window.__film.some(f=>f.startsWith('a3_')))throw new Error('è partito '+window.__film)`],
  ['dopo il finale parte con la crepa in città',`${NUOVA}${H}atto(0);await va('town');await dorme(400);if(a3O().s<1)throw new Error('passo '+a3O().s);if(FILMS.a3_crepa&&!window.__film.includes('a3_crepa'))throw new Error('niente filmato: '+window.__film)`],
  ['il dialogo avanza solo con la persona giusta',`${NUOVA}${H}atto(1);await va('town');const sf=npc('senzaforma');if(!sf)throw new Error('l\\'uomo senza forma non è alla crepa');
    if(Math.hypot(sf.px-36.5,sf.py-36.5)>5)throw new Error('lontano dalla crepa: '+sf.px+','+sf.py);const u=npc('ugo');if(u&&/a3Talk/.test(npcHTML(u)))throw new Error('Ugo offre il dialogo del passo');
    if(!/a3Talk/.test(npcHTML(sf)))throw new Error('niente «Ascolta»');await dici();if(a3O().s!==2)throw new Error('passo '+a3O().s)`],
  ['una battaglia conta i nemici e avanza',`${NUOVA}${H}atto(2);await va('town');const T=a3T();if(T.t!=='kill')throw new Error('il passo 2 non è una battaglia');if(!nemici().length)throw new Error('nessun nemico');
    for(let i=0;i<60&&a3O().s===2;i++){uccidi();await dorme(20)}if(a3O().s!==3)throw new Error('passo '+a3O().s+', contati '+a3O().kc+'/'+T.n);if(a3O().kc)throw new Error('il conto non riparte')`],
  ['uscire e rientrare fa ripartire la battaglia',`${NUOVA}${H}atto(2);await va('town');uccidi();await dorme(30);if(!a3O().kc)throw new Error('non ha contato');await va('in_tavern');await va('town');
    if(a3O().kc!==0)throw new Error('conto rimasto a '+a3O().kc);if(!nemici().length)throw new Error('nessun nemico al ritorno')`],
  ['morire in battaglia: si riparte senza perdere niente',`${NUOVA}${H}atto(2);await va('town');uccidi();await dorme(30);const g=P.g;P.hp=0;die();await dorme(1500);
    if(P.hp<P.mx)throw new Error('vita '+P.hp);if(a3O().s!==2||a3O().kc!==0)throw new Error('passo/conto '+a3O().s+'/'+a3O().kc);if(P.g<g)throw new Error('monete perse');if(Zk!=='town')throw new Error('zona '+Zk)`],
  ['obiettivo in alto e il «!»',`${NUOVA}${H}atto(3);await va('town');const o=storyObj();if(!/Atto III/.test(o)||!/Malakar/.test(o))throw new Error(o);await va('in_castle');npcMarks();const m=npc('malakar_re');if(!m||m.qm!=='!')throw new Error('niente «!» su Malakar')`],
  ['Elara è al castello quando serve',`${NUOVA}${H}atto(5);await va('in_castle');if(!npc('elara'))throw new Error('manca Elara');await dici();if(a3O().s!==6)throw new Error('passo '+a3O().s)`],
  ['i filmati dei caduti segnano chi muore',`${NUOVA}${H}const i=A3S.findIndex(q=>q.dead==='tommaso');atto(i);await va('town');await dorme(400);if(!a3O().dead.tommaso)throw new Error('Tommaso non risulta caduto');if(a3O().s!==i+1)throw new Error('passo '+a3O().s)`],
  ['chi è caduto non torna',`${NUOVA}${H}atto(A3S.length-3,{dead:{ugo:1,tommaso:1,aldric:1}});await va('town');if(npc('ugo')||npc('tommaso'))throw new Error('ancora in città');await va('cas_prigioni');if(npc('aldric_p'))throw new Error('Aldric ancora in cella')`],
  ['la crepa porta alla battaglia nell\'Aldoria perduta',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='kill'&&q.z==='a3rovine');atto(i,{dead:{tommaso:1}});await va('town');const po=ents.find(e=>e.k==='a3po');if(!po)throw new Error('nessun portale nella piazza');
    act(po);await dorme(900);if(Zk!=='a3rovine')throw new Error('zona '+Zk);if(!nemici().length)throw new Error('nessun nemico')`]];
// 10.0 · i compagni (Task 2)
PROVE.push(
  ['compagni: nella prima battaglia due soldati',`${NUOVA}${H}stFix().b={};atto(2);await va('town');const C=ents.filter(e=>e.a3c);if(C.length!==2||!C.every(e=>/^guardia/.test(e.nid)))throw new Error('compagni: '+C.map(e=>e.nid))`],
  ['compagni: alle mura ci sono tutti i radunati',`${NUOVA}${H}stFix().b={};const i=A3S.findIndex((q,j)=>q.t==='kill'&&j>5);atto(i);await va('town');const C=ents.filter(e=>e.a3c).map(e=>e.nid);
    for(const id of['malakar_re','aldric_p','lia','ugo'])if(!C.includes(id))throw new Error('manca '+id+': '+C);if(C.includes('elara'))throw new Error('Elara combatte')`],
  ['compagni: seguono l\'eroe',`${NUOVA}${H}const i=A3S.findIndex((q,j)=>q.t==='kill'&&j>5);atto(i);await va('town');ents=ents.filter(e=>!(e.k==='en'));const c=ents.find(e=>e.nid==='malakar_re');
    const sp=a3Spot(P.px+7,P.py)||a3Spot(P.px-7,P.py);P.px=sp[0];P.py=sp[1];P.path=[];const d0=Math.hypot(c.px-P.px,c.py-P.py);await dorme(2500);const d1=Math.hypot(c.px-P.px,c.py-P.py);if(!(d1<d0-1.5))throw new Error('distanza '+d0.toFixed(1)+' → '+d1.toFixed(1))`],
  ['compagni: colpiscono e abbattono un nemico',`${NUOVA}${H}const i=A3S.findIndex((q,j)=>q.t==='kill'&&j>5);atto(i);await va('town');P.hp=P.mx=1e9;const kc=a3O().kc;for(const e of nemici()){e.hp=Math.min(e.hp,40)}await dorme(4000);
    if(a3O().kc<=kc)throw new Error('nessun nemico abbattuto dai compagni ('+kc+'→'+a3O().kc+')')`],
  ['compagni: i caduti non combattono',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='kill'&&q.z==='a3ponti');atto(i,{dead:{tommaso:1,aldric:1}});await va('town');a3O().kc=0;const C=a3Squad().map(c=>c.id);if(C.includes('aldric_p'))throw new Error('Aldric caduto combatte');if(!C.includes('ugo'))throw new Error('manca Ugo')`],
  ['compagni: gli alleati risparmiati combattono col loro aspetto',`${NUOVA}${H}const d=Object.keys(DG).find(k=>DG[k].boss&&E[DG[k].boss]);stFix().b={[d]:1};const i=A3S.findIndex((q,j)=>q.t==='kill'&&j>5);atto(i);await va('town');
    const a=ents.find(e=>e.a3c&&e.nid==='al48_'+d);if(!a)throw new Error('alleato assente');if(a.m!==E[DG[d].boss].m)throw new Error('aspetto diverso');if(ents.some(e=>e.a3c&&/^guardia/.test(e.nid)))throw new Error('ci sono anche i soldati')`],
  ['compagni: fuori dalle battaglie non ci sono',`${NUOVA}${H}atto(3);await va('town');if(ents.some(e=>e.a3c))throw new Error('compagni fuori battaglia')`]);
// 10.0 · i nemici e l'ombra (Task 3)
PROVE.push(
  ['nemici: hanno tutti un modello e si disegnano',`${NUOVA}${H}atto(3);await va('town');const T=Object.keys(E).filter(k=>k.startsWith('a3_'));if(T.length<8)throw new Error('pochi tipi: '+T);
    for(const k of T){if(!E[k].m||!E[k].m.length)throw new Error('senza modello: '+k);const e=a3Mk(k,P.px|0,(P.py|0)+2);ents.push(e)}await dorme(400)`],
  ['nemici: la forza segue il livello dell\'eroe',`${NUOVA}${H}atto(3);await va('town');P.lv=5;const a=a3Mk('a3_cav',30,30);P.lv=40;const b=a3Mk('a3_cav',30,30);if(!(b.mx>a.mx*2))throw new Error(a.mx+' → '+b.mx)`],
  ['ombra: tre fasi',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='boss');atto(i,{dead:{tommaso:1,aldric:1,ugo:1}});await va('a3vuoto');const o=ents.find(e=>e.a3b);if(!o)throw new Error('niente ombra');if(o.t!=='a3_ombra')throw new Error(o.t);
    if(a3Fase(o)!==1)throw new Error('fase iniziale '+a3Fase(o));o.hp=o.mx*.6;await dorme(300);if(a3Fase(o)!==2)throw new Error('fase a 60%: '+a3Fase(o));o.hp=o.mx*.3;await dorme(300);if(a3Fase(o)!==3)throw new Error('fase a 30%: '+a3Fase(o));
    if(/Viandante|Wanderer/.test(o.n))throw new Error('il nome svela il Viandante')`],
  ['ombra: in fase 1 chiama altre realtà',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='boss');atto(i,{dead:{tommaso:1,aldric:1,ugo:1}});await va('a3vuoto');P.hp=P.mx=1e9;const n0=ents.filter(e=>e.k==='en').length;await dorme(7500);if(!(ents.filter(e=>e.k==='en').length>n0))throw new Error('nessuna evocazione')`]);
// 10.0 · le zone della guerra (Task 4)
PROVE.push(
  ['zone: la piazza si spacca solo con la guerra',`${NUOVA}${H}P.te=2;P.vv={fin:0,p:{},pr:1};delete P.a3;await va('town');if(a3Rotta())throw new Error('fontana rotta senza guerra');if(ents.some(e=>e.k==='a3po'||e.k==='a3d'))throw new Error('crepa senza guerra');
    atto(3);await va('town');if(!a3Rotta())throw new Error('la fontana è intera in guerra');if(!ents.some(e=>e.k==='a3po'))throw new Error('niente crepa');if(!ents.some(e=>e.k==='a3d'&&e.kind==='fuoco'))throw new Error('niente fuochi');await dorme(300)`],
  ['zone: le ondate escono tutte dalla fontana, fuori dalla vasca',`${NUOVA}${H}const chk=()=>{const L=nemici();if(!L.length)throw new Error('nessuno');for(const e of L){if(e.__ok)continue;const d=Math.hypot(e.px-36,e.py-36);
      if(d>5.2)throw new Error('nemico lontano dalla fontana: '+e.px.toFixed(1)+','+e.py.toFixed(1));if(A3RUB.has((e.py|0)*N+(e.px|0)))throw new Error('nemico dentro la vasca: '+e.px.toFixed(1)+','+e.py.toFixed(1));e.__ok=1}};
    for(const s of[2,A3S.findIndex((q,j)=>q.t==='kill'&&j>5)]){atto(s);await va('town');chk();for(let k=0;k<3;k++){const e=nemici()[0];e.hp=0;kill(e);await dorme(30);chk()}}`],
  ['zone: dopo il raduno la seconda battaglia esce dalla fontana',`${NUOVA}${H}${FILM_REALE}
    const i=A3S.findIndex(q=>q.film==='a3_raduno');atto(i);
    let uscita;const onda=a3Ondata;
    a3Ondata=function(){const n=fx.length;onda();if(!uscita&&a3O().s===i+1)uscita={nemici:nemici().map(e=>[e.px,e.py]),anelli:fx.slice(n).filter(f=>f.k==='ring')}};
    load('town');const mappa=DEC;await fineFilm('a3_raduno');
    if(Zk!=='town'||DEC!==mappa||!uscita)throw new Error('la battaglia non parte sulla stessa mappa');
    const {nemici:L,anelli:A}=uscita;
    if(L.length!==A3S[i+1].w)throw new Error('nemici della prima ondata: '+L.length);
    const dentro=L.filter(([x,y])=>x>=33&&x<39&&y>=33&&y<39);
    if(dentro.length||A.length!==L.length||!L.every(([x,y])=>A.some(f=>f.x===x&&f.y===y)))
      throw new Error(dentro.length+' nemici nella vasca, '+A.length+' anelli per '+L.length+' nemici');
    if(L.some(([x,y])=>x<32||x>=40||y<32||y>=40))throw new Error('un nemico è lontano dal bordo della fontana');
    if(!a3Rotta())throw new Error('le macerie della fontana sono sparite')`],
  ['zone: dopo Aldric la fontana resta in macerie nell’Aldoria perduta',`${NUOVA}${H}${FILM_REALE}
    const i=A3S.findIndex(q=>q.film==='a3_aldric');atto(i,{dead:{tommaso:1}});
    load('a3rovine');const mappa=DEC,prima=[...A3RUB];await fineFilm('a3_aldric');
    if(Zk!=='a3rovine'||DEC!==mappa||a3O().s!==i+1)throw new Error('il filmato non torna alla stessa mappa');
    if(!prima.length||A3RUB.size!==prima.length||!prima.every(k=>A3RUB.has(k)))throw new Error('le macerie della fontana sono sparite');
    if(!ents.some(e=>e.k==='a3po'&&e.to==='a3ponti'))throw new Error('manca la crepa per i ponti')`],
  ['zone: i ponti fra le realtà si caricano e si giocano',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='kill'&&q.z==='a3ponti');atto(i,{dead:{tommaso:1,aldric:1}});await va('a3ponti');if(Zk!=='a3ponti')throw new Error(Zk);
    if(!WK(M[P.py|0][P.px|0]))throw new Error('eroe nel vuoto');if(!nemici().length)throw new Error('nessun nemico');if(!ents.some(e=>e.k==='a3po'&&e.to==='town'))throw new Error('niente ritorno');
    const ok=nemici().every(e=>{const d=bfs(P.px|0,P.py|0);return d[(e.py|0)*N+(e.px|0)]>=0});if(!ok)throw new Error('un nemico non è raggiungibile');await dorme(300)`],
  ['zone: il vuoto si carica, con l\'ombra',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='boss');atto(i,{dead:{tommaso:1,aldric:1,ugo:1}});await va('a3vuoto');if(Zk!=='a3vuoto')throw new Error(Zk);if(!ents.some(e=>e.a3b))throw new Error('niente ombra');
    const o=ents.find(e=>e.a3b),d=bfs(P.px|0,P.py|0);if(d[(o.py|0)*N+(o.px|0)]<0)throw new Error('ombra irraggiungibile');await dorme(300)`],
  ['zone: le crepe portano avanti solo al momento giusto',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='kill'&&q.z==='a3rovine');atto(i,{dead:{tommaso:1}});await va('a3rovine');if(ents.some(e=>e.k==='a3po'&&e.to==='a3ponti'))throw new Error('crepa per i ponti troppo presto');
    const j=A3S.findIndex(q=>q.z==='a3ponti');atto(j,{dead:{tommaso:1,aldric:1}});await va('a3rovine');if(!ents.some(e=>e.k==='a3po'&&e.to==='a3ponti'))throw new Error('manca la crepa per i ponti');
    const k=A3S.findIndex(q=>q.z==='a3vuoto');atto(k,{dead:{tommaso:1,aldric:1,ugo:1}});await va('a3ponti');if(!ents.some(e=>e.k==='a3po'&&e.to==='a3vuoto'))throw new Error('manca la crepa per il vuoto')`]);
// 10.0 · Aldoria dopo la guerra (Task 5)
const FINE=`atto(A3S.length,{fin:1,dead:{tommaso:1,aldric:1,ugo:1}});`;
PROVE.push(
  ['dopo: prima della fine niente cambia',`${NUOVA}${H}atto(3);await va('town');if($('c').style.filter)throw new Error('filtro in guerra: '+$('c').style.filter);if(ents.some(e=>e.k==='a3mem'))throw new Error('memoriale prima della fine')`],
  ['dopo: grigio nelle zone di Aldoria, non fuori',`${NUOVA}${H}${FINE}await va('town');await dorme(700);if(!/saturate/.test($('c').style.filter))throw new Error('città non grigia');
    await va('in_tavern');await dorme(700);if(!/saturate/.test($('c').style.filter))throw new Error('taverna non grigia');await va('campi');await dorme(700);if(!/saturate/.test($('c').style.filter))throw new Error('Campi non grigi');
    await va('vvriva');await dorme(700);if($('c').style.filter)throw new Error('grigio fuori da Aldoria')`],
  ['dopo: più danni al centro che lontano',`${NUOVA}${H}${FINE}await va('town');if(!(a3Danno(5)>a3Danno(20)&&a3Danno(20)>a3Danno(34)&&a3Danno(34)>0))throw new Error('danno: '+[5,20,34].map(a3Danno));
    const F=ents.filter(e=>e.k==='a3d'&&(e.kind==='fuoco'||e.kind==='maceria'));const d=e=>Math.hypot(e.px-36.5,e.py-36.5);const c=F.filter(e=>d(e)<14).length/(Math.PI*14*14),f=F.filter(e=>d(e)>24).length/(72*72-Math.PI*24*24);
    if(!(c>f*2))throw new Error('densità centro '+c.toFixed(4)+' fuori '+f.toFixed(4));if(!F.some(e=>d(e)>24))throw new Error('nessun danno lontano');
    await va('campi');if(!ents.some(e=>e.k==='a3d'))throw new Error('nessun segno nei Campi')`],
  ['dopo: la bottega di Ugo resta aperta',`${NUOVA}${H}${FINE}await va('town');const a=npc('ugo_app');if(!a)throw new Error('manca la apprendista');if((NPCS.ugo_app||{}).role!=='shop')throw new Error('non vende');if(!/Ugo/.test(a.n))throw new Error('nome: '+a.n)`],
  ['dopo: i caduti e il Viandante non ci sono',`${NUOVA}${H}${FINE}await va('town');await dorme(400);try{stPlace()}catch(_){}for(const id of['ugo','tommaso'])if(npc(id))throw new Error(id+' in città');if(ents.some(e=>e.k==='dil48'))throw new Error('il Viandante è in piazza')`],
  ['dopo: il memoriale con i nomi',`${NUOVA}${H}${FINE}await va('town');const m=ents.find(e=>e.k==='a3mem');if(!m)throw new Error('niente memoriale');act(m);await dorme(100);const t=(PA&&PA.tx)||'';for(const n of['Ugo','Aldric','Tommaso'])if(!t.includes(n))throw new Error('manca '+n+': '+t.slice(0,80))`],
  ['dopo: le porte della città funzionano',`${NUOVA}${H}P.te=2;P.vv={fin:0,p:{},pr:1};delete P.a3;await va('town');const n0=ents.filter(e=>e.k==='po').length;${FINE}await va('town');const n1=ents.filter(e=>e.k==='po').length;if(n1<n0)throw new Error('porte '+n0+' → '+n1)`],
  ['dopo: Mamma Rosa ricorda Tommaso',`${NUOVA}${H}${FINE}await va('in_house1');const r=npc('rosa');if(!r)throw new Error('manca Rosa');const h=npcHTML(r);if(/non sta mai fermo/.test(h)||!/Tommaso/.test(h))throw new Error('non ricorda Tommaso')`]);
// 10.0 · le musiche (Task 6)
PROVE.push(
  ['musiche: i sette brani esistono e si generano',`${NUOVA}${H}const K=['a3_crepa','a3_guerra','a3_ugo','a3_ombra','a3_viandante','a3_funerale','a3_trono'];for(const k of K){const T=TRK[k];if(!T)throw new Error('manca '+k);songPrep(T);if(!T.bars||!T.bars.length)throw new Error('vuoto '+k)}`],
  ['musiche: ogni zona della guerra ha il suo brano',`${NUOVA}${H}if(!/^a3_/.test(Z.a3ponti.mus)||!/^a3_/.test(Z.a3vuoto.mus))throw new Error(Z.a3ponti.mus+' '+Z.a3vuoto.mus);atto(2);await va('town');if(!/^a3_/.test(a3Mus()||''))throw new Error('in città in guerra: '+a3Mus())`]);
// 10.0 · i filmati e i titoli (Task 7)
PROVE.push(
  ['filmati: ogni inquadratura si disegna e il filmato finisce',`${NUOVA}${H}atto(3);await va('town');const F0=window.__fp0;for(const id of A3FILM){if(!FILMS[id])throw new Error('manca '+id);let ok=0;F0(id,()=>ok=1);await dorme(150);
      let a=0;for(const s of FILMS[id].L){if(!CN)break;CN.t=a+Math.min(s.d-.2,2.2);await dorme(160);CN&&(CN.t=a+s.d-.15);await dorme(120);a+=s.d}if(CN)cineSkip();await dorme(400);if(!ok)throw new Error(id+' non finisce');
      if(window.__err.length)throw new Error(id+': '+window.__err[0])}`],
  ['filmati: nessun attore doppio',`${NUOVA}${H}for(const id of A3FILM)FILMS[id].L.forEach((s,i)=>{const ids=(s.act||[]).map(a=>a.id);if(new Set(ids).size!==ids.length)throw new Error(id+'#'+i+' attori doppi: '+ids);for(const a of s.act||[])if(a.n&&!(s.drop||[]).includes(a.n))throw new Error(id+'#'+i+' '+a.n+' non è tolto dal palco')})`],
  ['filmati: il Viandante si svela solo alla fine',`${NUOVA}${H}const re=/Viandante|Wanderer/;const k=A3FILM.indexOf('a3_rivela');for(const id of A3FILM.slice(0,k))for(const s of FILMS[id].L)if(re.test((s.tx||'')+(s.who||'')))throw new Error(id+': '+s.tx);
    for(const T of A3S)if(re.test((T.tx||'')+(T.ob||'')+(T.ti||'')))throw new Error('passo: '+T.ob);for(const k2 of Object.keys(E).filter(q=>q.startsWith('a3_')))if(re.test(E[k2].n))throw new Error('nemico '+k2);if(!FILMS.a3_rivela.L.some(s=>re.test(s.who||'')))throw new Error('la rivelazione non lo nomina')`],
  ['filmati: il discorso del Viandante è intero',`${NUOVA}${H}const t=FILMS.a3_rivela.L.map(s=>s.tx).join(' ');for(const f of['Non sono io il cattivo','VOI CREDETE CHE SIA IO IL MOSTRO','con le vostre stesse mani','per secoli','tutto il male che avete causato','soltanto il giudice','MORIRETE TUTTI PER QUELLO CHE AVETE FATTO','1.934.328','estinzione','il reset di tutte le realtà fino alla seguente','porre fine al loop','ormai è tardi','NULLA','siete nati per uccidere'])if(!t.includes(f))throw new Error('manca: '+f)`],
  ['filmati: titoli, funerali, trono e «Continua», poi Aldoria',`${NUOVA}${H}const i=A3S.findIndex(q=>q.end);atto(i,{dead:{tommaso:1,aldric:1,ugo:1}});await va('a3vuoto');await dorme(500);if(!a3O().fin)throw new Error('non finito');
    if(!$('a3tit')||$('a3tit').style.display==='none')throw new Error('niente titoli');if(!$('a3tit').textContent.includes('Tommaso'))throw new Error('i titoli non ricordano i caduti');a3TitoliSalta();await dorme(200);
    if(!window.__film.includes('a3_dopo')||!window.__film.includes('a3_trono'))throw new Error('filmati: '+window.__film);if(!$('a3cont')||$('a3cont').style.display==='none')throw new Error('niente «Continua»');a3ContinuaFine();await dorme(1500);if(Zk!=='town')throw new Error('zona '+Zk)`],
  ['filmati: rivisti in città, la piazza resta spaccata',`${NUOVA}${H}atto(A3S.length,{fin:1,dead:{tommaso:1,aldric:1,ugo:1}});await va('town');const n0=A3RUB.size;if(!n0)throw new Error('niente macerie');let ok=0;window.__fp0('a3_crepa',()=>ok=1);await dorme(300);cineSkip();await dorme(300);
    if(!ok)throw new Error('il filmato non finisce');if(A3RUB.size!==n0)throw new Error('macerie '+n0+' → '+A3RUB.size)`],
  ['filmati: si rivedono dal menu',`${NUOVA}${H}for(const id of A3FILM)fMark(id);filmMenu();const t=$('fmenu').textContent;if(!/Atto III/.test(t))throw new Error('niente sezione');filmMenuClose()`]);
// 10.0 · il cristallo Phobes (Task 8)
const GEMME=n=>'{const o=LS.get(CRK80,{})||{};o.g={};const K=GEM80.map(q=>q.k);for(let i=0;i<Math.min(6,'+n+');i++)o.g[K[i]]=1;o.cu9=Object.assign(o.cu9||{},{f7:'+n+'>=7?1:0});LS.set(CRK80,o)}';
PROVE.push(
  ['phobes: il finale si chiude con 0, 3 o 7 gemme',`${NUOVA}${H}for(const n of[0,3,7]){atto(A3S.length,{fin:1,dead:{tommaso:1,aldric:1,ugo:1}});delete P.a3.ph;if(P.skl)delete P.skl.phobes;${GEMME('n')};a3Phobes();
    const ph=P.a3.ph;if(!ph)throw new Error('niente cristallo con '+n+' gemme');if(ph.g!==n||ph.v!==7-n)throw new Error('gemme '+JSON.stringify(ph)+' con '+n);if(!P.skl||!P.skl.phobes)throw new Error('niente abilità con '+n+' gemme')}`],
  ['phobes: l\'abilità colpisce i vicini e poi si ricarica',`${NUOVA}${H}atto(A3S.length,{fin:1,dead:{tommaso:1,aldric:1,ugo:1}});await va('campi');a3Phobes();P.hp=P.mx=1e9;const near=[],far=[];for(let i=0;i<3;i++){const p=a3Spot(P.px+1+i,P.py);const e=mk('a3_cav',p[0]-.5,p[1]-.5);ents.push(e);near.push(e)}
    {const p=a3Spot(P.px+12,P.py+12)||a3Spot(P.px-12,P.py-12);const e=mk('a3_cav',p[0]-.5,p[1]-.5);ents.push(e);far.push(e)}if(!$('a3ph'))skBar();if(!$('a3ph'))throw new Error('niente pulsante Phobes');a3PhobesUsa();await dorme(100);
    if(near.some(e=>ents.includes(e)&&e.hp>0))throw new Error('i vicini restano in piedi');if(far.some(e=>e.hp<e.mx))throw new Error('colpito anche il lontano');const p2=a3Spot(P.px+1,P.py);const e2=mk('a3_cav',p2[0]-.5,p2[1]-.5);ents.push(e2);a3PhobesUsa();await dorme(100);if(e2.hp<e2.mx)throw new Error('nessuna ricarica')`],
  ['phobes: titolo e bonus restano',`${NUOVA}${H}atto(A3S.length,{fin:1,dead:{tommaso:1,aldric:1,ugo:1}});delete P.a3.ph;recalc();const m0=P.mx;a3Phobes();recalc();if(!(P.mx>=Math.round(m0*1.19)))throw new Error('vita '+m0+' → '+P.mx);
    if(!titFix().own.phobes)throw new Error('niente titolo');if(!XSV.has('a3'))throw new Error('P.a3 non si salva')`]);
// 10.0 · il giro completo (Task 9)
PROVE.push(
  ['giro completo: dalla crepa ai titoli, a Aldoria dopo',`${NUOVA}${H}stFix().b={};atto(0);delete P.a3;P.a3=undefined;P.hp=P.mx=1e9;const visti=[];{const a0=a3Adv;a3Adv=function(){visti.push(a3O().s);return a0.apply(this,arguments)}}await va('town');
    for(let k=0;k<200;k++){const T=a3T();if(!T)break;P.hp=1e9;
      if(Zk!==T.z){const po=ents.find(e=>e.k==='a3po'&&e.to===T.z);if(po){act(po);await dorme(900)}else{await va(T.z)}await dorme(400);continue}
      if(T.t==='talk'){await dici();continue}if(T.t==='kill'){uccidi();await dorme(60);continue}if(T.t==='boss'){const b=ents.find(e=>e.a3b);if(b){b.hp=0;kill(b)}await dorme(200);continue}
      await dorme(500)}
    if(!a3O().fin)throw new Error('fermo al passo '+a3O().s+' ('+(a3T()&&a3T().ob)+') in '+Zk);a3TitoliSalta();await dorme(300);a3ContinuaFine();await dorme(1600);
    const o=a3O();if(!(o.dead.ugo&&o.dead.aldric&&o.dead.tommaso))throw new Error('caduti '+JSON.stringify(o.dead));if(!o.ph)throw new Error('niente Phobes');if(Zk!=='town')throw new Error('zona '+Zk);
    if(!ents.some(e=>e.k==='a3mem'))throw new Error('niente memoriale');visti.push(A3S.length-1);const vs=new Set(visti);if(vs.size!==A3S.length)throw new Error('passi fatti '+[...vs].sort((a,b)=>a-b))`]);
// 10.0.2 · le correzioni dopo la prima partita
PROVE.push(
  ['rovine: l\'Aldoria perduta è distrutta, senza nessuno',`${NUOVA}${H}const i=A3S.findIndex(q=>q.t==='kill'&&q.z==='a3rovine');atto(i,{dead:{tommaso:1}});P.hp=P.mx=1e9;await va('a3rovine');await dorme(800);
    if(ents.some(e=>e.k==='npc'&&!e.a3c))throw new Error('ci sono abitanti: '+ents.filter(e=>e.k==='npc'&&!e.a3c).map(e=>e.nid).slice(0,5));if(ents.some(e=>e.k==='po'))throw new Error('ci sono porte');
    if(!a3Rovina())throw new Error('le case non sono in rovina');if(ents.filter(e=>e.k==='a3d'&&e.kind==='fuoco').length<30)throw new Error('pochi fuochi');if(!/saturate/.test($('c').style.filter))throw new Error('non è grigia');
    if(!ents.some(e=>e.k==='a3po'&&e.to==='town'))throw new Error('niente crepa per tornare');if(Z.a3rovine.mus!=='a3_guerra')throw new Error('musica')`],
  ['rovine: niente più Riva secca nell\'atto',`${NUOVA}${H}if(A3S.some(q=>q.z==='vvriva'))throw new Error('un passo è ancora sulla Riva');if(A3Z.includes('vvriva'))throw new Error('la Riva è ancora una zona della guerra');
    for(const id of A3FILM)for(const s of FILMS[id].L){if(s.st==='vvriva')throw new Error(id+' girato sulla Riva');if(/Riva secca|Dry Bank/.test(s.tx||''))throw new Error(id+': '+s.tx)}for(const q of A3S)if(/Riva|Bank/.test(q.ob||''))throw new Error('passo: '+q.ob)`],
  ['filmati: nessun lampo disegnato come un cubo',`${NUOVA}${H}for(const id of A3FILM)FILMS[id].L.forEach((s,i)=>{if(s.fx&&/#ffffff'?,2\.|'#ffffff',2/.test(String(s.fx)))throw new Error(id+'#'+i+' ha un lampo-cubo')})`],
  ['filmati: gli attori non si sovrappongono',`${NUOVA}${H}const fin=a=>a.go&&a.go.length?a.go[a.go.length-1]:a.p;for(const id of A3FILM)FILMS[id].L.forEach((s,i)=>{const A=(s.act||[]).filter(a=>fin(a)&&!a.L);
    for(let x=0;x<A.length;x++)for(let y=x+1;y<A.length;y++){const p=fin(A[x]),q=fin(A[y]);if(Math.hypot(p[0]-q[0],p[1]-q[1])<.55&&!(A[x].out||A[y].out||A[x].in||A[y].in))throw new Error(id+'#'+i+': '+A[x].id+' e '+A[y].id+' sovrapposti')}})`],
  ['malakar: il filmato del colpo, con il Viandante già a terra',`${NUOVA}${H}const F=FILMS.a3_malakar;if(!F)throw new Error('manca il filmato');if(!A3FILM.includes('a3_malakar'))throw new Error('non è fra i filmati');
    const i=A3S.findIndex(q=>q.film==='a3_rivela'),k=A3S.findIndex(q=>q.film==='a3_malakar');if(k!==i+1)throw new Error('non viene subito dopo la rivelazione');
    const t=F.L.map(s=>s.tx).join(' ');if(!t.includes('Questo è per mio fratello. E per tutte le persone morte.'))throw new Error('manca la frase di Malakar');
    const c=F.L.filter(s=>(s.act||[]).some(a=>a.n==='malakar_re')&&(s.act||[]).some(a=>a.n==='senzaforma'));if(c.length<3)throw new Error('poche inquadrature con tutti e due');
    for(const s of c){const v=s.act.find(a=>a.n==='senzaforma'),m=s.act.find(a=>a.n==='malakar_re');if(!v.lie)throw new Error('il Viandante non è a terra');const mp=m.go?m.go[m.go.length-1]:m.p;
      if(Math.abs((mp[0]-mp[1])-(v.p[0]-v.p[1]))<1.1)throw new Error('sullo schermo Malakar copre il Viandante')}
    if(!F.L.some(s=>/stringe|grips/i.test(s.tx)))throw new Error('non si vede Malakar che stringe il bastone');if(/trapassa|runs him through/.test(FILMS.a3_rivela.L.map(s=>s.tx).join(' ')))throw new Error('il vecchio colpo è ancora nella rivelazione')`],
  ['malakar: il discorso ai sopravvissuti',`${NUOVA}${H}const F=FILMS.a3_giuramento;if(!F)throw new Error('manca il filmato del discorso');const t=F.L.map(s=>s.tx).join(' ');
    for(const f of['Abbiamo vinto questa battaglia','la guerra è dietro l’angolo','Non so cosa ci prospetta il futuro','sono sicuro di una cosa','Insieme arriveremo in fondo a questa storia','scopriremo colui che ci ha fatto tutto questo'])if(!t.includes(f))throw new Error('manca: '+f);
    if(!F.L.every(s=>(s.act||[]).some(a=>a.hero)))throw new Error('il Campione non è in ogni inquadratura');if(!F.L.some(s=>(s.act||[]).filter(a=>a.n&&a.n!=='malakar_re').length>=3))throw new Error('pochi sopravvissuti');
    const k=A3S.findIndex(q=>q.film==='a3_giuramento');if(k<0||k!==A3S.findIndex(q=>q.film==='a3_malakar')+1||A3S[k+1].film!=='a3_phobes')throw new Error('ordine dei passi');if(!TRK[F.mus])throw new Error('musica '+F.mus)`]);
PROVE.push(
  ['filmati: l’Uomo senza forma usa il modello animato prima della rivelazione',`${NUOVA}
    let modello;const disegna=drawHero;drawHero=function(L){modello=L;return disegna.apply(this,arguments)};
    const prova=(a,lt,atteso,scena)=>{modello=null;fActPrep(a,null);fActDraw(a,fActAt(a,lt,null),lt);
      if(!atteso(modello))throw new Error('modello sbagliato: '+scena+' a '+lt+' s')};
    try{
      for(const id of ['vv_prologo','a3_crepa','a3_ponti']){
        const scene=FILMS[id].L.filter(s=>(s.act||[]).some(a=>a.n==='senzaforma'));
        if(!scene.length)throw new Error('nessun attore: '+id);
        for(const s of scene){
          if(!s.drop.includes('senzaforma'))throw new Error('comparsa duplicata: '+id);
          const a=s.act.find(a=>a.n==='senzaforma');
          for(const lt of [1.25,1.45])prova(a,lt,L=>L===senzaformaL(Math.floor(lt*5)),id)}}
      const r=FILMS.a3_rivela.L,umano=r[1].act.find(a=>a.n==='viandante'),trasformato=r[2].act.find(a=>a.n==='senzaforma');
      prova(umano,2,L=>L&&!SFORMA.includes(L),'rivelazione: Viandante');
      prova(trasformato,4,L=>L&&!SFORMA.includes(L),'rivelazione: dopo la trasformazione');
    }finally{drawHero=disegna}`]);
PROVE.push(
  ['phobes: il pulsante touch appare solo dopo lo sblocco e mostra la ricarica',`${NUOVA}${H}
    SET.tch=1;touchApply();atto(A3S.length,{fin:1});P.skl={[SKL[0].id]:1};await va('town');touchTick();
    const tasto=()=>document.querySelector('#tsk button[aria-label="Phobes"]');
    if(tasto())throw new Error('Phobes presente prima dello sblocco');
    const prima=$('tsk').querySelectorAll('button').length;if(prima!==1)throw new Error('manca la tecnica normale');
    a3Phobes();touchTick();const b=tasto();
    if(!b||!b.getClientRects().length)throw new Error('Phobes non compare nei comandi touch');
    if($('tsk').querySelectorAll('button').length!==prima+1)throw new Error('elenco delle tecniche touch errato');
    const tocca=()=>b.dispatchEvent(new PointerEvent('pointerdown',{bubbles:true,cancelable:true,pointerType:'touch'}));tocca();touchTick();
    const scade=P.skc.phobes;if(!(scade>t)||!b.classList.contains('cool')||!/^\\d+$/.test(b.querySelector('.tcd').textContent))throw new Error('Phobes non si attiva o non mostra la ricarica');
    tocca();if(P.skc.phobes!==scade)throw new Error('il secondo tocco ignora la ricarica');
    P.skc.phobes=t;touchTick();if(b.classList.contains('cool')||b.querySelector('.tcd').textContent)throw new Error('la ricarica non scompare')`]);
const sel=PROVE.filter(([n])=>n.includes(FILTRO));
if(!sel.length){console.error('✗ nessuna prova con «'+FILTRO+'»');process.exit(1)}
(async()=>{const b=await chromium.launch();let ko=0;
  for(const[n,code]of sel){const p=await b.newPage({viewport:{width:1280,height:800}});const err=[];p.on('pageerror',e=>err.push(e.message));p.on('console',m=>{if(m.type()==='warning'&&/Atto III/.test(m.text()))err.push(m.text().slice(0,160))});
    await p.goto(FILE);await p.waitForTimeout(1200);
    try{await p.evaluate('(async()=>{'+code+'})()')}catch(e){err.push(e.message.split('\n')[0])}
    if(err.length){ko=1;console.log('✗ '+n+' — '+err.join(' | '))}else console.log('✓ '+n);await p.close()}
  await b.close();if(ko){console.log('Qualcosa non va.');process.exit(1)}console.log('Tutto a posto ('+sel.length+' prove).')})();
