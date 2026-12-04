/* ================= 10.0: ATTO III · LE REALTÀ ASSIMILATE E L'OMBRA =================
   Chi entra dalla crepa viene da realtà che l'ombra ha già preso: pezzi di mondi diversi, senza più un nome.
   Su ognuno c'è una crepa di luce viola, come sull'uomo senza forma (è la sua firma: lo si capirà alla fine).
   - a3_cav: il cavaliere di un'altra realtà (armatura nera, spadone, scudo con la crepa);
   - a3_sold: il soldato di una realtà moderna (elmetto, giaccone, il fucile spento usato come mazza);
   - a3_mago: il mago spezzato (veste che si sfalda, metà di un bastone);
   - a3_spet: lo spettro del vuoto (veloce, scuro, con gli occhi bianchi);
   - a3_corr, a3_corr_a, a3_corr_r: i re corrotti delle Aldorie del «e se...» (il Ciambellano, l'Abominio, Aldric con
     l'Occhio aperto), più piccoli, uno alla volta;
   - a3_ombra: l'ombra con l'occhio rosso, il boss dell'atto. Tre fasi (a3Fase): 1. chiama le realtà (spettri ogni pochi
     secondi); 2. sotto i 2/3 della vita l'occhio si apre e colpisce lontano, chiama i maghi; 3. sotto 1/3 si sfalda e corre.
   La forza di tutti segue il livello dell'eroe (a3Mk, nel file dello stato). */
const A3CR='#c8a8ff';
Object.assign(E,{
  a3_cav:{n:T88('Cavaliere di un\'altra realtà','Knight from another reality'),hp:300,at:20,xp:160,sp:1.7,r:1.4,cd:1.2,ag:12},
  a3_sold:{n:T88('Soldato di una realtà moderna','Soldier from a modern reality'),hp:240,at:18,xp:140,sp:2,r:1.3,cd:1,ag:12},
  a3_mago:{n:T88('Mago spezzato','Broken mage'),hp:220,at:24,xp:170,sp:1.6,r:4,cd:1.6,ag:13,rng:A3CR},
  a3_spet:{n:T88('Spettro del vuoto','Void wraith'),hp:160,at:16,xp:120,sp:2.6,r:1.2,cd:.9,ag:14},
  a3_corr:{n:T88('Il Ciambellano di un\'Aldoria perduta','The Chamberlain of a lost Aldoria'),hp:900,at:30,xp:700,sp:1.5,r:4,cd:1.4,ag:14,rng:'#d4af37'},
  a3_corr_a:{n:T88('L\'Abominio di un\'Aldoria perduta','The Abomination of a lost Aldoria'),hp:1000,at:32,xp:750,sp:1.3,r:2,cd:1.5,ag:14,slam:1},
  a3_corr_r:{n:T88('Aldric di un\'Aldoria perduta','Aldric of a lost Aldoria'),hp:950,at:34,xp:750,sp:1.7,r:1.8,cd:1.3,ag:14,slam:1},
  a3_ombra:{n:T88('L\'ombra','The shadow'),hp:9000,at:44,xp:12000,sp:1.5,r:3,cd:1.3,ag:20,boss:1,slam:1,rng:'#ff2a2a'}});
// la crepa di luce viola sul petto (la firma di chi li ha presi)
const a3Crepa=()=>[['bd',-.03,.13,13,.04,.01,5,A3CR,1.5],['bd',.01,.13,16,.04,.01,3,A3CR,1.5]];
{const set=(k,f)=>{try{const m=f();if(m&&m.length)E[k].m=m}catch(x){console.warn('modello',k,x);E[k].m=hum('#2a1a3a',SKIN,1,[4,'#120a1a'])}};
  set('a3_cav',()=>mHum({s:1.1,sk:'#3a3046',tp:'#1a1420',lg:'#120e18',ar:'#241c2e',ey:A3CR,x:[...HT.helmet('#2a2234','#6a2a8a'),...WP.big('#5a4a6a'),...WP.shield('#1a1420','#8a3aaa'),...a3Crepa()]}));
  set('a3_sold',()=>mHum({tp:'#4a5a3a',lg:'#33382a',ar:'#4a5a3a',ey:'#ff3a3a',x:[...HT.helmet('#4a5a3a'),...WP.rifle(),['bd',-.22,.12,10,.44,.01,1,'#2a2a1a'],...a3Crepa()]}));
  set('a3_mago',()=>mHum({robe:'#2a1a4a',tp:'#3a1a5a',sk:'#b8a8c8',ey:A3CR,x:[...HT.hood('#1a0a2a'),['ar',.27,.03,0,.05,.05,18,'#5a3a2a'],['ar',.23,-.01,18,.13,.13,3,'#8a2aff',1.6],
    ['bd',-.3,-.05,2,.08,.08,.8,'#3a1a5a'],['bd',.22,.04,1,.07,.07,.7,'#2a1a4a'],...a3Crepa()]}));
  set('a3_spet',()=>mHum({s:.95,robe:'#140c1e',tp:'#1e1428',sk:'#5a4a7a',eyes:0,x:[...HT.hood('#0a0610'),['hd',-.1,.13,24,.06,.012,2,'#ffffff',1.8],['hd',.04,.13,24,.06,.012,2,'#ffffff',1.8],...a3Crepa()]}));
  set('a3_corr',()=>{const m=npcModel('ciambellano',{},{px:1,py:1});return m&&m.length?m.concat([[-.03,.13,13,.04,.01,6,A3CR,1.5]]):null});
  set('a3_corr_a',()=>kraken('#3a1a4a',1.2));
  set('a3_corr_r',()=>{const m=npcModel('re',{},{px:1,py:1});return m&&m.length?m.concat([[-.05,.12,40,.1,.04,3,'#ff2a2a',1.8],[-.03,.13,13,.04,.01,6,A3CR,1.5]]):null});
  // l'ombra: una figura altissima di nebbia scura, spalle larghe, tentacoli alla base, la crepa viola sul petto (l'occhio lo
  // disegna il gioco sopra, a parte, perché cambia con le fasi)
  set('a3_ombra',()=>{const D='#0a0610',D2='#100a1a',D3='#160e22',L=[[-1.1,-1.1,0,2.2,2.2,3,D,.8]];
    for(let i=0;i<8;i++){const a=i/8*6.283,x=Math.cos(a)*.95,y=Math.sin(a)*.95;L.push([x-.12,y-.12,0,.24,.24,10+(i%3)*5,i%2?D:D2]);L.push([x*.8-.09,y*.8-.09,10+(i%3)*5,.18,.18,6,D3])}
    L.push([-.75,-.6,3,1.5,1.2,20,D2],[-.65,-.52,23,1.3,1.04,14,D],[-1.05,-.5,35,2.1,1,6,D2],[-1.15,-.42,30,.35,.84,10,D],[.8,-.42,30,.35,.84,10,D],
      [-.5,-.42,41,1,.84,13,'#08050e'],[-.42,-.35,54,.2,.2,6,D3],[-.08,-.3,54,.16,.16,9,D3],[.24,-.35,54,.2,.2,5,D3],
      [-.06,.61,8,.12,.02,26,A3CR,1.5],[.04,.61,20,.1,.02,10,A3CR,1.6],[-1.06,.49,35.2,2.12,.02,.5,'#3a2a5a',1.3],[-.52,.43,53.6,1.04,.02,.5,'#3a2a5a',1.3]);
    // grande: quasi tre volte l'eroe
    const k=1.45,kz=1.9;return L.map(q=>{const r=[q[0]*k,q[1]*k,q[2]*kz,q[3]*k,q[4]*k,q[5]*kz,q[6]];if(q[7])r.push(q[7]);return r})})}
// le ondate usano anche i re corrotti
A3W3.push('a3_corr','a3_corr_a');A3W4.push('a3_corr_r','a3_corr_a');
/* ---- l'ombra: le tre fasi ---- */
const a3Fase=e=>!e||e.hp>e.mx*2/3?1:e.hp>e.mx/3?2:3;
const A3FASI={2:[T88('L\'occhio si apre','The eye opens'),T88('Dall\'ombra, uno sguardo rosso: vede tutto quello che hai fatto.','From the shadow, a red gaze: it sees everything you have done.')],
  3:[T88('L\'ombra si sfalda','The shadow crumbles'),T88('Pezzi di realtà le cadono di dosso. Adesso corre.','Pieces of reality fall off it. Now it runs.')]};
{const u0=upd;upd=function(dt){u0(dt);try{if(!started||!P)return;for(const e of ents){if(e.k!=='en'||e.t!=='a3_ombra'||e.hp<=0)continue;const f=a3Fase(e);
  if((e.ph|0)!==f){const prima=!e.ph;e.ph=f;if(f===2){e.r=5.5;e.cd=1.1}if(f===3){e.sp=E.a3_ombra.sp*1.8;e.cd=.8;e.r=3}
    if(!prima&&A3FASI[f]){try{banner(A3FASI[f][0],A3FASI[f][1],'corona')}catch(_){}try{shake(.6)}catch(_){}tone(90,.4,'sawtooth',.06)}}
  // chiama le realtà: spettri nella fase 1, maghi nella 2 (al massimo otto nemici insieme)
  e.sumT=(e.sumT==null?2:e.sumT)-dt;if(e.sumT<=0&&f<3){e.sumT=f===1?6:8;const n=ents.filter(q=>q.k==='en'&&q!==e&&q.hp>0).length;
    if(n<8)for(let i=0;i<(f===1?2:1);i++){const p=a3Spot(e.px+(i?2:-2),e.py+1.5);if(p){const q=a3Mk(f===1?'a3_spet':'a3_mago',p[0]-.5,p[1]-.5);q.a3x=1;q.al=1;ents.push(q)}}}}}catch(x){console.warn('Atto III',x)}}}
// l'occhio rosso sopra l'ombra (chiuso, poi aperto, poi a pezzi), e la crepa viola che pulsa
{const e0=ent;ent=function(e){e0(e);try{if(!e||e.k!=='en'||e.t!=='a3_ombra')return;const f=e.ph||1,p=Math.sin(t*4)*.5+.5,z=89+Math.sin(t*1.3)*1;
  const L=f===1?[[-.45,.63,z,.9,.04,.8,'#ff2a2a',1.6+p*.4]]:[[-.55,.63,z-2.6,1.1,.05,5.5,'#ff2a2a',2.2],[-.22,.68,z-1.2,.44,.04,2.6,'#ffd0d0',2.5+p*.3],[-.08,.71,z-.4,.16,.03,1,'#1a0000']];
  if(f===3)for(let i=0;i<5;i++){const k=(t*.8+i*.2)%1;L.push([-1.6+i*.7,.3,80-k*80,.4,.4,.4,'#1a0a2a'])}
  drawL(L,e.px,e.py,0)}catch(_){}}}
