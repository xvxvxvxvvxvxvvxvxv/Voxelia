/* ================= 9.0 · Aldoria che cambia con la storia =================
   La città ha cinque fasi, una per ogni tappa della trama principale (alF):
   0 inizio · 1 Corona riforgiata (P.st>=3) · 2 Campione (P.st>=5) · 3 vero finale (P.te>=2) · 4 dopo l'Atto II (P.a88.s>=7).
   Aldoria si rigenera a ogni ingresso: qui si cambia quello che serve dopo la città normale.
   Il fiume a sud (righe 64–70, il molo nelle colonne 53–56) cala a tappe fino a seccarsi; dove nasce, nel muro ovest,
   c'è uno scarico fognario chiuso da una grata. */
function alF(){try{if(typeof MODE!=='undefined'&&MODE!=='story')return 0;if(!P)return 0;if(typeof OW!=='undefined'&&OW&&OW.on)return 0;
  if(P.a88&&P.a88.s>=7)return 4;if(P.te>=2)return 3;if(P.st>=5)return 2;if(P.st>=3)return 1}catch(_){}return 0}
function alO(){if(!P.alc||typeof P.alc!=='object')P.alc={lib:0};return P.alc}
XSV.add('alc');
const ALRV=new Map();
// un numero fisso per casella, così il fiume è uguale ogni volta che si entra
const alH=(x,y,s=0)=>{const v=Math.sin(x*127.1+y*311.7+s*74.7)*43758.5453;return v-Math.floor(v)};
const alMolo=x=>x>=53&&x<=56;
function alFiume(f){ALRV.clear();const out=[],E=(t,x,y,o)=>out.push(Object.assign({k:'alv',t,n:'',px:x,py:y},o||{}));
  E('scarico',1.05,66,f>0?{k:'alg',look:'scarico',n:T88('Lo scarico fognario','The sewer outlet')}:{});
  if(f===0)return out;
  for(let y=64;y<71;y++)for(let x=1;x<71;x++){if(alMolo(x))continue;
    if(f<=2){if(y<=65){M[y][x]=0;DEC[y][x]='';ALRV.set(y*N+x,'sab')}}
    else if(f===3){const pozza=y>=66&&alH(x>>1,y>>1,3)>.72;if(pozza){M[y][x]=2;DEC[y][x]=''}else{M[y][x]=0;DEC[y][x]='';ALRV.set(y*N+x,'fan')}}
    else{M[y][x]=0;DEC[y][x]='';ALRV.set(y*N+x,'sec')}}
  if(f<=2)for(const x of[7,21,39,63])E('barca',x+.5,64.7,{c:['#c0402a','#3a6ad8','#e8c040','#3a9a6a'][x%4],r:x%2});
  if(f===3){for(const x of[7,39,63])E('barca',x+.5,66.4,{c:['#c0402a','#e8c040','#3a9a6a'][x%3],r:1});
    let n=0;for(let y=64;y<71;y++)for(let x=2;x<70;x++)if(ALRV.get(y*N+x)==='fan'&&alH(x,y,5)>.93&&n<9){E('pesce',x+.5,y+.5,{r:alH(x,y,6)>.5});n++}}
  if(f===4){E('barca',39.5,66.6,{c:'#8a7a5a',r:2});
    for(let y=64;y<71;y++)for(let x=2;x<70;x++){if(alMolo(x)||alMolo(x-1)||alMolo(x+1))continue;const h=alH(x,y,9);
      if(h>.93)E('sasso',x+.3+alH(x,y,1)*.4,y+.3+alH(x,y,2)*.4,{v:alH(x,y,4)});
      else if(h>.88)E('rifiuto',x+.5,y+.5,{v:Math.floor(alH(x,y,7)*5)});
      else if(h>.8)E('erba',x+.5,y+.5,{v:alH(x,y,8)})}}
  return out}
{const g0=genTown;genTown=function(){const sp=g0();try{if(typeof OW!=='undefined'&&OW&&OW.on)return sp;const f=alF();for(const e of alFiume(f))ents.push(e);alDeco(f)}catch(e){console.warn('Aldoria fasi',e)}return sp}}
// il letto del fiume: sabbia bagnata, fango, fango secco crepato
{const f0=floor;floor=function(x,y,c,h){if(c===0&&Zk==='town'&&ALRV.size){const k=ALRV.get(y*N+x);if(k){
  if(k==='sab')box(x,y,-6,1,1,5.4,(x+y)&1?'#c8b48a':'#bfab82',.92+h*.1);
  else if(k==='fan'){box(x,y,-6,1,1,5,(x+y)&1?'#6a5236':'#634c32',.9+h*.12);if(h>.86)box(x+.25,y+.3,-1,.35,.3,.12,'#6e8088',1.05)}
  else{box(x,y,-6,1,1,5.2,(x+y)&1?'#9a8462':'#927c5c',.92+h*.12);const a=alH(x,y,11);
    if(a>.45)box(x+.1+a*.3,y+.2+a*.3,-.8,.45,.03,.1,'#6e5c42');if(a<.3)box(x+.3+a,y+.15,-.8,.03,.5,.1,'#6e5c42');if(a>.8)box(x+.15,y+.65,-.8,.3,.03,.1,'#6e5c42')}
  return}}f0(x,y,c,h)}}
// i pezzi del fiume
const ALRIF=[ // bottiglia, barile rotto, stivale, ruota, cassa sfondata
  [[-.05,-.05,0,.1,.1,1.6,'#3a7a4a'],[-.025,-.025,1.6,.05,.05,.8,'#3a7a4a']],
  [[-.2,-.2,0,.4,.4,2.4,'#6a4a2a'],[-.21,-.21,.6,.42,.42,.3,'#4a4a4a'],[-.21,-.21,1.8,.42,.42,.3,'#4a4a4a'],[-.12,-.22,1.4,.2,.05,1,'#3a2a1a']],
  [[-.08,-.12,0,.16,.3,.6,'#4a3020'],[-.08,-.12,.6,.16,.14,1.4,'#4a3020']],
  [[-.3,-.04,0,.6,.08,.15,'#5a4028'],[-.04,-.3,0,.08,.6,.15,'#5a4028'],[-.35,-.35,.15,.7,.7,.12,'#6a4a2a'],[-.06,-.06,.25,.12,.12,.2,'#3a3a3a']],
  [[-.22,-.18,0,.44,.36,1.2,'#9a7a4a'],[-.22,-.18,1.2,.2,.36,.2,'#8a6a3a']]];
{const e0=ent;ent=function(e){if(!e||(e.k!=='alv'&&e.k!=='alg'))return e0(e);const tp=e.t;let L=null;
  if(tp==='scarico'){L=[[-.05,-1.2,0,.55,2.4,16,'#6b6f79'],[-.05,-1.25,16,.6,2.5,2.4,'#5b5f69'],[.02,-.9,1.5,.5,1.8,11,'#24242a'],
      ...[0,1,2,3,4,5].map(i=>[.5,-.88+i*.33,1.5,.06,.07,11,'#8a4a2a']),[.5,-.9,1.5,.06,1.8,.6,'#7a3a1a'],[.5,-.9,6.6,.06,1.8,.6,'#7a3a1a'],[.5,-.9,11.9,.06,1.8,.6,'#7a3a1a'],
      [.48,-.3,4,.1,.6,.8,'#3a3a3a'],[.5,-.05,3.4,.05,.1,1.6,'#2a2a2a']];
    if(alF()===0)for(let i=0;i<3;i++){const u=(t*1.2+i/3)%1;L.push([.56+u*.6,-.6+i*.4,1.6-u*4,.2,.3,.6,'#5aa0e6',1.1])}
    else L.push([.56,-.6,-.6,.5,1.2,.1,alF()>=4?'#5a4a34':'#3a4a3a'])}
  else if(tp==='barca'){const r=e.r||0,dz=r===2?-1.5:0;L=[[-.28,-.75,dz,.56,1.5,1.4,'#e8e0d0'],[-.31,-.77,1.4+dz,.62,1.54,.5,e.c],[-.2,-.65,1.9+dz,.4,1.3,.3,'#8a6a42'],[-.24,.7,.2+dz,.48,.24,1.6,e.c]];
    if(r!==2)L.push([-.04,-.04,1.4,.08,.08,6,'#6a4a2a']);else L.push([-.2,-.3,0,.4,.5,.6,'#5a4a34'])}
  else if(tp==='pesce'){const r=e.r?.2:-.2;L=[[-.18,-.05,0,.3,.1,.25,'#a8b4bc'],[.12,-.08+r*.1,0,.1,.16,.2,'#8a96a0'],[-.16,-.02,.25,.04,.04,.02,'#1a1a1a']]}
  else if(tp==='sasso'){const s=.6+e.v*.6;L=[[-.18*s,-.15*s,0,.36*s,.3*s,.9*s,'#8a8a8a'],[-.1*s,-.09*s,.9*s,.22*s,.18*s,.4*s,'#9a9a9a']]}
  else if(tp==='rifiuto')L=ALRIF[e.v%ALRIF.length];
  else if(tp==='erba'){const c=e.v>.5?'#6a8a3a':'#5a7a32';L=[[-.12,-.05,0,.05,.05,2.2,c],[0,.02,0,.05,.05,3,c],[.1,-.08,0,.05,.05,1.8,c],[-.05,.1,0,.05,.05,2.6,c]];if(e.v>.7)L.push([-.02,.0,3,.07,.07,.8,'#7a5a2a'])}
  else if(ALMOD[tp])L=ALMOD[tp](e);
  if(L&&tp!=='scarico'&&!ALMOD[tp]){const k=tp==='barca'?1:1.5;L=L.map(q=>{const r=[q[0]*k,q[1]*k,q[2]*4,q[3]*k,q[4]*k,q[5]*4,q[6]];if(q[7])r.push(q[7]);return r})}
  if(L)drawL(L.length>4?isoOrder(L,0):L,e.px,e.py,0,0)}}

/* ---------- le decorazioni e gli oggetti da guardare (fasi 0–4) ---------- */
// la casella libera più vicina (prato, niente decorazioni, niente persone, porte o fiume)
function alSpot(x,y){for(let r=0;r<5;r++)for(let a=-r;a<=r;a++)for(let b=-r;b<=r;b++){if(Math.max(Math.abs(a),Math.abs(b))!==r)continue;const u=x+a,v=y+b;
  if(u<1||v<1||u>=N-1||v>=N-1||M[v][u]!==0||DEC[v][u]||ALRV.has(v*N+u))continue;
  if(ents.some(q=>Math.hypot(q.px-(u+.5),q.py-(v+.5))<1.1&&(q.k==='npc'||q.k==='po'||q.k==='alv'||q.k==='alg')))continue;return[u+.5,v+.5]}return null}
const ALSTEND=[[33,10],[38,13],[33,25],[38,27],[33,45],[38,47],[33,58],[38,60],[15,33],[19,38],[52,33],[57,38]];
const ALMANIF=[[31,28],[43,29],[20,51],[58,18]],ALORO=[[29,29],[42,29],[29,42],[42,42]],ALNOMI=[[22,1],[26,1],[30,1],[42,1],[47,1],[51,1]];
function alDeco(f){const E=(t,p,o)=>{if(p)ents.push(Object.assign({k:'alv',t,n:'',px:p[0],py:p[1]},o||{}))},G=(t,look,p,n,o)=>E(t,p,Object.assign({k:'alg',look,n},o||{}));
  ALSTEND.forEach(([x,y],i)=>{const p=alSpot(x,y);if(f<=2)E('stA',p);else if(f===3)E(i%2?'stS':'stM',p);else E('stM',p)});
  for(const[x,y]of ALMANIF)G('manifesto','manifesto',alSpot(x,y),T88('Manifesto','Poster'));
  G('fiori','fiori',alSpot(2,50),T88('Fiori al muro','Flowers by the wall'),{tanti:f>=3});
  if(f>=1&&f<=2){for(const[x,y]of ALORO)E('oro',alSpot(x,y));E('palco',[46.5,32.5]);G('candele','candele',alSpot(20,25),T88('Candele nere','Black candles'))}
  if(f>=1)G('occhio','occhio',[9.5,26.12],T88('Un occhio sul muro','An eye on the wall'),{sbiadito:f>=3});
  if(f>=2)G('statua','statua',alSpot(42,44),T88('La statua del Campione','The Champion\'s statue'),{cantiere:f===2});
  if(f>=3)G('memoriale','memoriale',alSpot(8,49),T88('Il memoriale','The memorial'));
  if(f>=4)ALNOMI.forEach(([x,y],i)=>{if(i%2===0)G('nomi','nomi',[x+.5,y+.1],T88('Le mura dei nomi','The wall of names'));else E('nomi',[x+.5,y+.1])})}
// i modelli: blocchi, nello stile del gioco
const alStend=(c,em)=>[[-.05,-.05,0,.1,.1,36,'#5a4a3a'],[-.07,-.07,36,.14,.14,1.6,'#d4af37'],[-.02,-.4,16,.04,.8,19,c],[-.03,-.14,25,.05,.28,6,em],[-.03,-.06,22,.05,.12,2,em],[-.02,-.4,35,.04,.8,1,'#3a3a3a']];
const ALMOD={
  stA:e=>alStend('#2a5ab8','#d4af37'),stM:e=>alStend('#5a2a8a','#c8ccd8'),
  stS:e=>[[-.05,-.05,0,.1,.1,36,'#5a4a3a'],[-.02,-.4,29,.04,.8,6,'#2a5ab8'],[-.02,-.4,26,.04,.3,3,'#2a5ab8'],[-.02,.05,24,.04,.2,5,'#2a5ab8'],[-.4,.3,0,.5,.3,.4,'#2a5ab8'],[-.2,.1,.4,.25,.2,.3,'#d4af37']],
  manifesto:e=>{const L=[[-.34,-.04,0,.07,.08,18,'#6a4a2a'],[.27,-.04,0,.07,.08,18,'#6a4a2a'],[-.38,-.06,9,.76,.1,11,'#7a5a3a'],[-.4,-.08,20,.8,.14,1.2,'#5a3a1a']];
    if(alF()<=2){L.push([-.24,-.09,10.6,.48,.04,8.4,'#efe4c8'],[-.08,-.1,14,.16,.02,3.6,'#3a2a4a'],[-.05,-.105,15.6,.03,.02,.6,'#e83a2a'],[.02,-.105,15.6,.03,.02,.6,'#e83a2a'],[-.18,-.1,11.4,.36,.02,.8,'#9a2a1a'],[-.18,-.1,17.6,.36,.02,1.4,'#1a1a1a']);if(alF()===2)L.push([-.22,-.11,12.6,.44,.02,1,'#2a2a2a'])}
    else L.push([-.24,-.09,10.6,.48,.04,8.4,'#f4ecdc'],[-.06,-.1,15,.12,.02,2.4,'#5a2a8a'],[-.18,-.1,12,.36,.02,.5,'#4a4a4a'],[-.18,-.1,13,.3,.02,.5,'#4a4a4a'],[-.18,-.1,18,.36,.02,.6,'#5a2a8a']);return L},
  fiori:e=>{const L=[],n=e.tanti?9:4,C=['#e83a5a','#f0d040','#f4f0e8','#a05ad8','#e8803a'];for(let i=0;i<n;i++){const a=(i*.37)%1,b=(i*.61)%1;L.push([-.35+a*.6,-.35+b*.6,0,.06,.06,2.6,'#3a7a2a'],[-.38+a*.6,-.38+b*.6,2.6,.12,.12,1.2,C[i%5]])}L.push([-.1,-.1,0,.2,.08,.6,'#c0282a']);return L},
  oro:e=>[[-.05,-.05,0,.1,.1,40,'#8a6a3a'],[-.08,-.08,40,.16,.16,2,'#f0d040'],[-.02,-.5,24,.04,1,15,'#e8b830'],[-.02,-.5,28,.04,1,2,'#c0282a'],[-.03,-.15,30,.05,.3,6,'#f4f0e0'],
    ...[0,1,2,3,4].map(i=>[-.02,.35+i*.12,38-i*1.2,.04,.12,.6,['#c0282a','#f0d040','#3a6ad8','#f0d040','#c0282a'][i]])],
  palco:e=>[[-1.3,-.5,0,2.6,1,5,'#8a6a42'],[-1.32,-.52,5,2.64,1.04,.6,'#6a4a2a'],[-1.3,.5,0,2.6,.06,5,'#c0282a'],[-.4,.5,0,.8,.3,1.6,'#7a5a3a'],[-.4,.5,1.6,.8,.15,1.6,'#7a5a3a'],
    [-1.25,-.45,5.6,.1,.1,18,'#5a4a3a'],[1.15,-.45,5.6,.1,.1,18,'#5a4a3a'],[-1.25,-.47,22,2.5,.06,3,'#e8b830'],[-.8,-.47,19,1.6,.04,3,'#2a5ab8'],[-.12,-.48,19.6,.24,.03,1.8,'#d4af37'],[-.6,-.2,5.6,.4,.3,3,'#d4af37'],[-.5,-.15,8.6,.2,.2,1.2,'#c0282a']],
  candele:e=>{const L=[[-.4,-.4,0,.8,.8,.08,'#2a1a2a']];[[-.25,-.2],[0,-.3],[.22,-.15],[.2,.15],[-.05,.25],[-.28,.12],[0,0]].forEach(([a,b],i)=>{const h=2+i%3*.8;L.push([a-.04,b-.04,.08,.08,.08,h,'#1a1a1e'],[a-.02,b-.02,.08+h,.04,.04,.6,'#ffb040',1.6])});L.push([-.08,-.08,.08,.16,.16,.05,'#b0201a']);return L},
  occhio:e=>{const c=e.sbiadito?'#c89a90':'#b0201a',k=e.sbiadito?'#b8a89a':'#1a0a0a';return[[-.55,-.02,14,1.1,.03,.9,c],[-.7,-.02,15,1.4,.03,1,c],[-.75,-.02,16,1.5,.03,3,c],[-.7,-.02,19,1.4,.03,1,c],[-.55,-.02,20,1.1,.03,.9,c],
    [-.45,-.03,15.6,.9,.03,4.2,e.sbiadito?'#d8ccc0':'#efe4c8'],[-.22,-.04,16,.44,.03,3.4,c],[-.1,-.05,16.6,.2,.03,2.2,k],[-.65,-.02,8,.06,.03,6,c],[.3,-.02,10,.06,.03,4,c]]},
  statua:e=>{const S='#b8b4aa',S2='#a8a49a',L=[[-.5,-.5,0,1,1,6,'#c8c4b8'],[-.55,-.55,6,1.1,1.1,1.2,'#d8d4c8'],[-.45,-.45,-0.01,.9,.9,.01,'#888']];
    L.push([-.2,-.12,7.2,.16,.24,9,S],[.04,-.12,7.2,.16,.24,9,S2],[-.26,-.16,16.2,.52,.32,9,S]);
    if(!e.cantiere)L.push([-.38,-.1,17,.12,.2,8,S2],[.26,-.1,22,.12,.2,6,S2],[.28,-.06,28,.08,.08,12,'#c8ccd0'],[.2,-.12,27.4,.24,.2,.8,'#a89a7a'],[-.16,-.14,25.2,.32,.28,6,S],[-.18,-.16,30.6,.36,.32,1.4,S2],[-.22,-.52,6,.44,.04,2,'#d4af37']);
    else{L.push([-.16,-.12,25.2,.3,.26,3,S2]);for(const[a,b]of[[-.7,-.7],[.62,-.7],[-.7,.62],[.62,.62]])L.push([a,b,0,.08,.08,30,'#8a6a42']);L.push([-.7,-.7,14,1.4,.08,.4,'#8a6a42'],[-.7,.62,14,1.4,.08,.4,'#8a6a42'],[-.7,-.7,26,1.4,1.4,.3,'#8a6a42'],[.75,.2,0,.4,.4,3,'#c8c4b8'],[.8,-.4,0,.3,.5,2,'#b8b4aa'])}
    if(alF()>=2)L.push([-.4,-.62,0,.12,.1,1.6,'#e83a5a'],[-.2,-.66,0,.24,.14,.8,'#c8a060'],[.2,-.64,0,.12,.1,1.8,'#f0d040'],[.3,-.6,0,.04,.04,2.2,'#1a1a1e'],[.3,-.6,2.2,.04,.04,.5,'#ffb040',1.5]);return L},
  memoriale:e=>{const L=[[-.7,-.25,0,1.4,.5,1.4,'#b8b4aa'],[-.6,-.12,1.4,1.2,.24,16,'#ecead8'],[-.64,-.15,17.4,1.28,.3,1.2,'#d8d4c8'],[-.16,-.14,13,.32,.02,2.4,'#5a2a8a']];
    for(let i=0;i<7;i++)L.push([-.5,-.13,2.6+i*1.4,i%2?.8:1,.02,.35,'#6a6a6a']);for(let i=0;i<6;i++){const a=-.6+i*.24;L.push([a,-.45,0,.06,.06,1.6+i%2,'#f0ece0'],[a+.01,-.44,1.6+i%2,.04,.04,.5,'#ffb040',1.6])}L.push([.3,-.5,0,.2,.12,1.2,'#e83a5a'],[-.4,-.5,0,.18,.12,1,'#f4f0e8']);return L},
  nomi:e=>{const L=[[-.48,-.02,4,.96,.08,24,'#d8d4c4'],[-.5,-.04,28,1,.1,1.2,'#b8b4a4']];for(let i=0;i<10;i++)L.push([-.4+(i%3)*.05,-.05,6+i*2.1,.5+((i*7)%3)*.12,.02,.7,'#3a3a42']);if(e.k==='alg')L.push([.3,-.12,0,.06,.06,6,'#6a6a6a'],[.28,-.14,6,.1,.1,1,'#8a8a8a']);return L}};
// i testi degli oggetti, secondo la fase
function alTesto(e){const f=alF();const T={
  scarico:[T88('Lo scarico fognario','The sewer outlet'),f===0?T88('Un grosso tubo di pietra nel muro, chiuso da una grata arrugginita. L\'acqua del fiume esce da qui: viene dalle fogne sotto il castello.','A big stone pipe in the wall, closed by a rusty grate. The river\'s water comes out of here: it flows from the sewers under the castle.')
    :f<=2?T88('Dalla grata esce solo un filo d\'acqua. Qualcuno, dall\'altra parte, deve aver chiuso le chiuse.','Only a trickle of water comes out of the grate. Someone, on the other side, must have closed the sluices.')
    :f===3?T88('La grata gocciola appena. Dietro, nel buio, si sente un\'eco lunga, come di corridoi che scendono sempre più giù.','The grate barely drips. Behind it, in the dark, there is a long echo, like corridors going down and down.')
    :T88('Asciutto. La grata è chiusa con un lucchetto nuovo, dall\'interno. Le fogne del castello sono state chiuse: ma da chi? E perché delle prigioni con un piano solo avrebbero bisogno di uno scarico così grande?','Dry. The grate is locked with a new padlock, from the inside. The castle sewers have been closed: but by whom? And why would a prison with a single floor need such a big outlet?')],
  manifesto:f<=2?[T88('Manifesto: RICERCATO','Poster: WANTED'),T88('RICERCATO · MALAKAR, detto il Re Lich. Ha tradito il fratello, il Re. Ha spezzato la Corona di Voxel per avidità e ha dato fuoco ad Aldoria Vecchia. Chi lo vede avvisi la Guardia. Per ordine di Sua Maestà Aldric.','WANTED · MALAKAR, called the Lich King. He betrayed his brother, the King. He broke the Voxel Crown out of greed and set Old Aldoria on fire. Anyone who sees him must warn the Guard. By order of His Majesty Aldric.')+(f===2?'\n\n'+T88('Sopra, col carbone, qualcuno ha scritto: «CADUTO! Viva il Campione!»','Over it, in charcoal, someone has written: "FALLEN! Long live the Champion!"'):'')]
    :[T88('Manifesto: per ordine del Re','Poster: by order of the King'),T88('Per ordine di Re Malakar. Aldric, già re di Aldoria, è deposto e in cella: le accuse si leggono sulla Gazzetta. Aldoria Vecchia non è bruciata in un incendio. Chi ha perso qualcuno quella notte cerchi il suo nome sul memoriale.','By order of King Malakar. Aldric, once king of Aldoria, is deposed and in a cell: the charges are in the Gazette. Old Aldoria did not burn in a fire. Anyone who lost someone that night should look for their name on the memorial.')],
  fiori:[T88('Fiori al muro','Flowers by the wall'),f<3?T88('Mazzi secchi e mazzi freschi, legati con un nastro rosso. Nessuno li firma. Una guardia li butta via ogni mattina, e ogni sera qualcuno li rimette. Dietro il muro c\'è Aldoria Vecchia.','Dry bunches and fresh bunches, tied with a red ribbon. Nobody signs them. A guard throws them away every morning, and every evening someone puts them back. Behind the wall lies Old Aldoria.')
    :T88('Adesso i fiori sono tanti, e nessuno li butta più via. Qualcuno ha appeso un nastro per ogni casa di Aldoria Vecchia.','Now there are many flowers, and nobody throws them away any more. Someone has hung a ribbon for every house of Old Aldoria.')],
  candele:[T88('Candele nere','Black candles'),T88('Sette candele di cera nera, ancora calde. Intorno, sul selciato, è disegnato col gesso un cerchio con un occhio al centro. Il culto è stato qui stanotte, a due passi dalla Guardia.','Seven black wax candles, still warm. Around them, on the paving, a circle with an eye in the middle is drawn in chalk. The cult was here last night, a few steps from the Guard.')],
  occhio:[T88('Un occhio sul muro','An eye on the wall'),f<=2?T88('Qualcuno ha dipinto un occhio rosso sul muro, grande come una porta. La vernice cola ancora. Sotto, in piccolo: «Si è già aperto una volta.»','Someone has painted a red eye on the wall, as big as a door. The paint is still dripping. Underneath, in small letters: "It has opened once already."')
    :T88('L\'occhio rosso è stato coperto di calce, ma sotto si vede ancora. Qualcuno ci ha scritto accanto: «Chiuso. Per ora.»','The red eye has been covered with whitewash, but it still shows through. Someone has written next to it: "Closed. For now."')],
  statua:e.cantiere?[T88('La statua del Campione (in costruzione)','The Champion\'s statue (being built)'),T88('Gli scalpellini lavorano giorno e notte. La faccia non c\'è ancora: «la scolpiamo quando il Campione avrà tempo di posare», dice la targa di legno. Ai piedi, fiori, pane e la lettera di un bambino.','The stonemasons work day and night. The face isn\'t there yet: "we will carve it when the Champion has time to pose", says the wooden sign. At its feet: flowers, bread and a letter from a child.')]
    :[T88('La statua del Campione','The Champion\'s statue'),T88('La targa d\'oro dice: «Al Campione di Aldoria, che ha riportato la Corona». Qualcuno ha cancellato le ultime parole con lo scalpello e sotto ha inciso: «che ha detto la verità».','The golden plaque says: "To the Champion of Aldoria, who brought back the Crown". Someone has chiselled away the last words and carved underneath: "who told the truth".')],
  memoriale:[T88('Il memoriale','The memorial'),T88('Una lastra di pietra bianca. In alto: «ELARA, REGINA DI ALDORIA, che scese nella nebbia per i bambini». Sotto, trecentododici nomi, e lo spazio per quelli che ancora mancano. Le candele non si spengono mai.','A slab of white stone. At the top: "ELARA, QUEEN OF ALDORIA, who went down into the fog for the children". Below, three hundred and twelve names, and room for those still missing. The candles never go out.')],
  nomi:[T88('Le mura dei nomi','The wall of names'),T88('Nomi incisi nella pietra, uno sotto l\'altro: Brunilde, Ysolde, Orsolo, Vael... e migliaia di nomi di Eldora che nessuno pronunciava da mille anni. Il primo l\'ha inciso Aldric il deposto. Gli scalpelli sono ancora appoggiati al muro.','Names carved into the stone, one under another: Brunilde, Ysolde, Orsolo, Vael... and thousands of names of Eldora that no one had spoken for a thousand years. Aldric the deposed carved the first one. The chisels are still leaning against the wall.')]};
  return T[e.look]||null}
function alLook(e){const q=alTesto(e);if(!q)return;PA={ti:q[0],sub:T88('Aldoria','Aldoria'),tx:q[1]};pn('txt');tone(380,.1,'sine')}
ITK.add('alg');
{const a0=act;act=function(e){if(e&&e.k==='alg'){alLook(e);return}return a0(e)}}
