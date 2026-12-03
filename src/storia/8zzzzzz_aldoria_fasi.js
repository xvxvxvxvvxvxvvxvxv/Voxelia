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
const ALMANIF=[[31,28],[43,29],[20,51],[58,18]],ALORO=[[29,29],[42,29],[29,42],[42,42]],ALNOMI=[[28,1],[29,1],[31,1],[32,1],[57,1],[58,1]];// tratti di muro senza edifici davanti
function alDeco(f){const E=(t,p,o)=>{if(p)ents.push(Object.assign({k:'alv',t,n:'',px:p[0],py:p[1]},o||{}))},G=(t,look,p,n,o)=>E(t,p,Object.assign({k:'alg',look,n},o||{}));
  ALSTEND.forEach(([x,y],i)=>{const p=alSpot(x,y);if(f<=2)E('stA',p);else if(f===3)E(i%2?'stS':'stM',p);else E('stM',p)});
  for(const[x,y]of ALMANIF)G('manifesto','manifesto',alSpot(x,y),T88('Manifesto','Poster'));
  G('fiori','fiori',alSpot(2,50),T88('Fiori al muro','Flowers by the wall'),{tanti:f>=3});
  if(f>=1&&f<=2){for(const[x,y]of ALORO)E('oro',alSpot(x,y));E('palco',[46.5,32.5]);G('candele','candele',alSpot(20,25),T88('Candele nere','Black candles'))}
  if(f>=1)G('occhio','occhio',[9.5,26.01],T88('Un occhio sul muro','An eye on the wall'),{sbiadito:f>=3});
  if(f>=2)G('statua','statua',alSpot(42,44),T88('La statua del Campione','The Champion\'s statue'),{cantiere:f===2});
  if(f>=3)G('memoriale','memoriale',alSpot(8,49),T88('Il memoriale','The memorial'));
  if(f>=4)ALNOMI.forEach(([x,y],i)=>{if(i%2===0)G('nomi','nomi',[x+.5,y+.06],T88('Le mura dei nomi','The wall of names'));else E('nomi',[x+.5,y+.06])})}
// i modelli: blocchi, nello stile del gioco
const alStend=(c,em)=>[[-.05,-.05,0,.1,.1,36,'#5a4a3a'],[-.07,-.07,36,.14,.14,1.6,'#d4af37'],[-.02,-.4,16,.04,.8,19,c],[-.03,-.14,25,.05,.28,6,em],[-.03,-.06,22,.05,.12,2,em],[-.02,-.4,35,.04,.8,1,'#3a3a3a']];
// specchia un modello sull'asse y: il davanti passa da -y a +y
const alMirY=L=>L.map(q=>{const r=[q[0],-(q[1]+q[4]),q[2],q[3],q[4],q[5],q[6]];if(q.length>7)r.push(q[7]);return r});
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
    if(!e.cantiere)L.push([-.38,-.1,17,.12,.2,8,S2],[.26,-.1,22,.12,.2,6,S2],[.28,-.06,28,.08,.08,12,'#c8ccd0'],[.2,-.12,27.4,.24,.2,.8,'#a89a7a'],[-.16,-.14,25.2,.32,.28,6,S],[-.18,-.16,30.6,.36,.32,1.4,S2],[-.22,.5,2.4,.44,.04,2.4,'#d4af37']);
    else{L.push([-.16,-.12,25.2,.3,.26,3,S2]);for(const[a,b]of[[-.7,-.7],[.62,-.7],[-.7,.62],[.62,.62]])L.push([a,b,0,.08,.08,30,'#8a6a42']);L.push([-.7,-.7,14,1.4,.08,.4,'#8a6a42'],[-.7,.62,14,1.4,.08,.4,'#8a6a42'],[-.7,-.7,26,1.4,.08,.4,'#8a6a42'],[-.7,.62,26,1.4,.08,.4,'#8a6a42'],[-.62,-.3,26.4,1.2,.5,.3,'#a8845a'],[.75,.2,0,.4,.4,3,'#c8c4b8'],[.8,-.4,0,.3,.5,2,'#b8b4aa'])}
    if(alF()>=2)L.push([-.4,.54,0,.12,.1,1.6,'#e83a5a'],[-.2,.52,0,.24,.14,.8,'#c8a060'],[.2,.54,0,.12,.1,1.8,'#f0d040'],[.3,.58,0,.04,.04,2.2,'#1a1a1e'],[.3,.58,2.2,.04,.04,.5,'#ffb040',1.5]);return L},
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

/* ---------- i personaggi e le storie (fasi 0–4) ---------- */
Object.assign(NPCS,{
remo:{n:T88('Nonno Remo, il cantastorie','Grandpa Remo, the storyteller'),c:'#7a5a3a',hat:'#d8d0c0',ln:['...']},
banditore:{n:T88('Il Banditore','The Town Crier'),c:'#b8302a',hat:'#d4af37',ln:['...']},
al_sop1:{n:T88('Marta di Aldoria Vecchia','Marta of Old Aldoria'),c:'#6a5a7a',hat:'#4a3a4a',ln:['...']},
al_sop2:{n:T88('Il vecchio Tullio','Old Tullio'),c:'#5a5a4a',hat:'#8a8a7a',ln:['...']},
al_sop3:{n:T88('Nella, la bambina della nebbia','Nella, the girl from the fog'),c:'#8a6aa8',hat:'#e8d8a0',ln:['...']},
al_scriba1:{n:T88('Ilde, scriba di Eldora','Ilde, scribe of Eldora'),c:'#3a6a8a',hat:'#c8b888',ln:['...']},
al_scriba2:{n:T88('Benno, scriba di Eldora','Benno, scribe of Eldora'),c:'#2a5a6a',hat:'#a89868',ln:['...']},
capomastro:{n:T88('Capomastro Gualdo','Master Builder Gualdo'),c:'#8a6a3a',hat:'#e8c040',ln:['...']},
muratore:{n:T88('Muratore','Bricklayer'),c:'#9a8a6a',hat:'#e8c040',ln:['...']}});
const ALNPC=['remo','banditore','al_sop1','al_sop2','al_sop3','al_scriba1','al_scriba2','capomastro','muratore','nino'];
// le battute, fase per fase (una fase senza voce usa la più vicina prima)
const ALLN={
remo:{0:[T88('Siediti, ragazzo. Le storie si ascoltano da seduti.','Sit down, lad. Stories are for listening to sitting down.'),T88('Ne ho viste tante, da questa panchina. Vuoi sentirne una?','I\'ve seen a lot from this bench. Do you want to hear one?')],
  3:[T88('Ho raccontato bugie per vent\'anni, e ci credevo. Lascia che te ne racconti una vera.','I told lies for twenty years, and I believed them. Let me tell you a true one.')],
  4:[T88('Il fiume se n\'è andato e mi ha lasciato una storia nuova. Le storie, a volte, vengono a galla da sole.','The river has gone and left me a new story. Stories sometimes surface on their own.')]},
banditore:{1:[T88('Udite, udite! La Corona di Voxel è di nuovo intera! Sua Maestà Aldric regnerà per mille anni!','Hear ye, hear ye! The Voxel Crown is whole again! His Majesty Aldric shall reign a thousand years!'),T88('Per ordine del Re: coprifuoco al tramonto, e chi parla di Aldoria Vecchia va in cella!','By order of the King: curfew at sunset, and anyone who speaks of Old Aldoria goes to a cell!')],
  2:[T88('Udite, udite! Il Re Lich è caduto! Gloria al Campione di Aldoria!','Hear ye, hear ye! The Lich King has fallen! Glory to the Champion of Aldoria!'),T88('Una statua per il Campione! Chi sa scolpire si presenti in piazza!','A statue for the Champion! Anyone who can carve, come to the square!')],
  3:[T88('Udite, udite! Aldric è deposto! Re Malakar siede sul trono!','Hear ye, hear ye! Aldric is deposed! King Malakar sits on the throne!'),T88('Per ordine del Re: le cantine di Aldoria Vecchia si riaprono. Chi ha perso qualcuno, venga al memoriale.','By order of the King: the cellars of Old Aldoria reopen. Anyone who lost someone, come to the memorial.')],
  4:[T88('Udite, udite! Cercasi muratori, carpentieri e scalpellini! Paga doppia per chi ricostruisce!','Hear ye, hear ye! Bricklayers, carpenters and stonemasons wanted! Double pay for rebuilding!'),T88('Per ordine del Re: i nomi di Eldora si incidono sulle mura. Nessun nome andrà perso, mai più.','By order of the King: the names of Eldora are carved on the walls. No name will ever be lost again.')]},
al_sop1:{3:[T88('Malakar bussava alle porte e gridava di correre. Io ho corso. Mia sorella no.','Malakar knocked on the doors and shouted at us to run. I ran. My sister didn\'t.'),T88('Vent\'anni a sentirmi dire che era stato un incendio. Ora il mio nome è sul memoriale, accanto al suo.','Twenty years of being told it was a fire. Now my name is on the memorial, next to hers.')],
  4:[T88('Sono tornata a vivere nella mia vecchia via. Le case sono crepate, ma sono nostre.','I\'ve gone back to live in my old street. The houses are cracked, but they are ours.')]},
al_sop2:{3:[T88('Ero una guardia, quella notte. Quaranta lance. Ne siamo tornati dodici. Ho chiuso io il cancello.','I was a guard that night. Forty spears. Twelve of us came back. I was the one who closed the gate.'),T88('Il Ciambellano ci pagava per stare zitti. Duecento monete al mese. Le ho date tutte al memoriale.','The Chamberlain paid us to keep quiet. Two hundred coins a month. I\'ve given them all to the memorial.')],
  4:[T88('Adesso porto pietre per i muratori. È il lavoro più onesto che abbia mai fatto.','Now I carry stones for the bricklayers. It\'s the most honest work I\'ve ever done.')]},
al_sop3:{3:[T88('La Regina mi ha preso per mano nella nebbia e mi ha detto: «Corri verso le campane». Poi è tornata indietro per gli altri.','The Queen took my hand in the fog and said: "Run towards the bells". Then she went back for the others.'),T88('Avevo sei anni. Per tutti questi anni ho creduto di essermela sognata.','I was six. All these years I believed I had dreamed her.')],
  4:[T88('Ho portato una candela al memoriale ogni sera. Stasera ne porto una anche per Eldora.','I\'ve brought a candle to the memorial every evening. Tonight I\'m bringing one for Eldora too.')]},
al_scriba1:{4:[T88('Mille anni sotto terra, e la prima cosa che vedo di Aldoria è un fiume senza acqua.','A thousand years underground, and the first thing I see of Aldoria is a river with no water.'),T88('Ogni nome inciso su queste mura è una persona che torna. Vael piange ogni volta che ne legge uno.','Every name carved on these walls is a person coming back. Vael cries every time he reads one.')]},
al_scriba2:{4:[T88('Da voi le case hanno le serrature. Strano. Da noi non servivano.','Your houses have locks. Strange. We never needed them.'),T88('Il terremoto? Era il sigillo che si slegava. Le vostre case hanno pagato il prezzo della nostra libertà. Per questo aiutiamo a ricostruire.','The earthquake? That was the seal coming undone. Your houses paid the price of our freedom. That\'s why we help rebuild.')]},
capomastro:{4:[T88('Quattro case mezze crollate, la torre delle mura rotta, crepe ovunque. Ma Aldoria si è rialzata da cose peggiori.','Four houses half collapsed, the wall tower broken, cracks everywhere. But Aldoria has risen from worse.'),T88('Calce, pietra e pazienza. In un mese questa via sarà più bella di prima.','Lime, stone and patience. In a month this street will be finer than before.')]},
muratore:{4:[T88('Pietra su pietra. Non distrarmi, che la calce si asciuga.','Stone on stone. Don\'t distract me, the mortar is drying.'),T88('Il Capomastro dice che finiamo prima della festa. Il Capomastro dice tante cose.','The Master Builder says we\'ll finish before the festival. The Master Builder says a lot of things.'),T88('Sotto le macerie ho trovato un cucchiaio d\'argento di Eldora. L\'ho dato agli scribi.','Under the rubble I found a silver spoon from Eldora. I gave it to the scribes.')]},
nino:{0:[T88('Il fiume è pieno di pesci, oggi. Ma da quando la Corona è rotta l\'acqua sa di ferro.','The river is full of fish today. But since the Crown broke, the water tastes of iron.')],
  1:[T88('L\'acqua cala ogni giorno. Le barche toccano il fondo. Dicono che al castello abbiano chiuso le chiuse.','The water drops every day. The boats touch the bottom. They say the castle has closed the sluices.')],
  3:[T88('Fango e pesci morti. Trent\'anni di pesca, e adesso pesco stivali.','Mud and dead fish. Thirty years of fishing, and now I fish boots.')],
  4:[T88('Il fiume è asciutto. Adesso cerco cose nel fango: monete, cocci, e una volta un libro che nessuno sapeva leggere.','The river is dry. Now I look for things in the mud: coins, shards, and once a book nobody could read.'),T88('Non sono più un pescatore. Sono un cercatore. Suona meglio, no?','I\'m not a fisherman any more. I\'m a finder. Sounds better, doesn\'t it?')]}};
const ALCAMP=[T88('Campione! È un onore vederti per strada!','Champion! It\'s an honour to see you in the street!'),T88('Guarda, mamma, è il Campione!','Look, mum, it\'s the Champion!'),T88('Grazie, Campione. Stanotte si dorme tranquilli.','Thank you, Champion. Tonight we sleep in peace.'),T88('Il Campione di Aldoria! Posso offrirti qualcosa?','The Champion of Aldoria! Can I offer you something?')];
function alLine(nid,f){const L=ALLN[nid];if(!L)return null;for(let k=f;k>=0;k--)if(L[k])return L[k][Math.floor(Math.random()*L[k].length)];return null}
// le storie di Nonno Remo
const ALST=[
 {ti:T88('La notte dell\'incendio','The night of the fire'),tx:T88('Vent\'anni fa il mago Malakar, il fratello del Re, si fece prendere dalla sete di potere. Una notte spezzò la Corona di Voxel per tenerne le gemme, e per coprire il suo delitto diede fuoco ad Aldoria Vecchia.\n\nIl nostro buon Re fece chiudere i cancelli perché il fuoco non arrivasse da noi. Da allora quel quartiere è murato, e il mago è diventato il Re Lich. Così mi hanno raccontato, e così ti racconto.','Twenty years ago the wizard Malakar, the King\'s brother, was seized by a thirst for power. One night he broke the Voxel Crown to keep its gems, and to hide his crime he set Old Aldoria on fire.\n\nOur good King had the gates closed so the fire would not reach us. Since then that quarter has been walled up, and the wizard has become the Lich King. That\'s how they told it to me, and that\'s how I tell it to you.')},
 {ti:T88('La Corona di Voxel','The Voxel Crown'),tx:T88('Mille anni fa Aldric il Primo arrivò da oltre le montagne e fondò la nostra città. Fece una corona con sei gemme, una per ogni terra del regno, e la Corona tenne insieme tutto quanto per mille anni.\n\nOra è di nuovo intera, e il Re non se la toglie più, nemmeno per dormire. Dicono che gli occhi gli brillino, la notte. Io dico che è la luce delle gemme. Dev\'essere la luce delle gemme.','A thousand years ago Aldric the First came from beyond the mountains and founded our city. He made a crown with six gems, one for each land of the kingdom, and the Crown held everything together for a thousand years.\n\nNow it is whole again, and the King never takes it off, not even to sleep. They say his eyes glow at night. I say it\'s the light of the gems. It must be the light of the gems.')},
 {ti:T88('La caduta del Re Lich','The fall of the Lich King'),tx:T88('Il Campione salì alla Cittadella sospesa sul Vuoto e affrontò il Re Lich. Il mago traditore cadde, e il regno fu salvo.\n\nStrano, però. Mia nipote, che fa la lavandaia al castello, dice che il Re non sorride da quel giorno. E che nelle cantine murate qualcosa continua a respirare. Ma la gente parla, parla sempre.','The Champion climbed to the Citadel hanging over the Void and faced the Lich King. The traitor wizard fell, and the kingdom was saved.\n\nStrange, though. My niece, who is a washerwoman at the castle, says the King hasn\'t smiled since that day. And that in the walled cellars something is still breathing. But people talk, they always talk.')},
 {ti:T88('La verità su Aldoria Vecchia','The truth about Old Aldoria'),tx:T88('Ti devo delle scuse. Per vent\'anni ho raccontato la storia sbagliata.\n\nNon ci fu nessun incendio. Sotto Aldoria Vecchia dormiva l\'Occhio, e la Corona lo teneva chiuso. Malakar lo scoprì, supplicò il fratello di svuotare il quartiere, e fu deriso. La notte della nebbia corse di porta in porta a svegliarci. La Regina Elara scese per i bambini e non tornò. Aldric chiuse i cancelli con la gente dentro.\n\nMalakar spezzò la Corona per chiudere la bocca all\'Occhio, e se ne prese la maledizione. Il mostro della storia era l\'eroe. E il buon Re era il mostro.','I owe you an apology. For twenty years I told the wrong story.\n\nThere was no fire. Under Old Aldoria the Eye was sleeping, and the Crown kept it shut. Malakar found out, begged his brother to empty the quarter, and was laughed at. On the night of the fog he ran from door to door to wake us. Queen Elara went down for the children and never came back. Aldric closed the gates with the people still inside.\n\nMalakar broke the Crown to shut the Eye\'s mouth, and took its curse upon himself. The monster of the story was the hero. And the good King was the monster.')},
 {ti:T88('Il fiume che restituisce','The river that gives back'),tx:T88('Sotto di noi, per mille anni, c\'era un\'altra città: Eldora, dove ogni bambino aveva un nome e ogni nome una campana. Il Prefetto la seppellì per nasconderla all\'Occhio, e noi le abbiamo camminato sopra senza saperlo.\n\nQuando il sigillo si è slegato la terra ha tremato, e mezza Aldoria si è crepata. E il fiume se n\'è andato. Nino giura che nel fango c\'è sepolto un libro che non viene da qui. Né da Eldora, né da nessun posto che conosciamo. Io, se fossi giovane, andrei a scavare. Con un piccone, s\'intende.','Beneath us, for a thousand years, there was another city: Eldora, where every child had a name and every name a bell. The Prefect buried it to hide it from the Eye, and we walked over it without knowing.\n\nWhen the seal came undone the earth shook, and half of Aldoria cracked. And the river went away. Nino swears there\'s a book buried in the mud that doesn\'t come from here. Not from Eldora, not from anywhere we know. If I were young, I\'d go and dig. With a pickaxe, of course.')}];
function alStoria(){const q=ALST[alF()];PA={ti:q.ti,sub:T88('Nonno Remo racconta','Grandpa Remo tells a story'),tx:q.tx};pn('txt');tone(330,.12,'sine')}
// dove stanno (la casella libera più vicina)
function alGente(f){const put=(id,x,y,o)=>{const p=alSpot(x,y);if(!p)return null;const e=mkNpc(id,p[0]-.5,p[1]-.5,o);e.px=p[0];e.py=p[1];ents.push(e);return e};
  put('remo',28,38);
  if(f>=1)put('banditore',43,31);
  if(f===1||f===2)for(const[x,y]of[[33,20],[38,22],[33,50],[38,48]]){const e=put('guardia',x,y,{n:T88('Guardia del Re','King\'s Guard')});if(e)e.alg=1}
  if(f>=3){put('al_sop1',6,47);put('al_sop2',11,50);put('al_sop3',4,49)}
  if(f>=4){ALDAN=alDanno();put('al_scriba1',24,3);put('al_scriba2',46,2);put('capomastro',30,44);for(const[x,y]of alMurPos())put('muratore',x,y)}}
function alMurPos(){return[[26,44],[34,44],[40,46]]}
{const g0=genTown;genTown=function(){const sp=g0();try{if(typeof OW!=='undefined'&&OW&&OW.on)return sp;alGente(alF())}catch(e){console.warn('Aldoria gente',e)}return sp}}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e||e.slp||Zk!=='town')return h;const f=alF(),id=e.nid;
  const busy=typeof A1SAY!=='undefined'&&A1SAY&&A1SAY.nid===id;// una pagina dell'Atto I in corso ha la precedenza
  const l=busy?null:alLine(id,f);if(l)h=a1Line(h,l);
  else if(!busy&&f===2&&!ALNPC.includes(id)&&!(NPCS[id]&&NPCS[id].qs)&&!['re','moreau','malakar_g','aldric_p','malakar_re'].includes(id))h=a1Line(h,ALCAMP[Math.floor(Math.random()*ALCAMP.length)]);
  if(id==='remo')h=a2Ins(h,`<div class="qb"><b>📖 ${esc(ALST[f].ti)}</b><br><button onclick="alStoria()">${esc(T88('Ascolta una storia','Listen to a story'))}</button></div>`)}catch(x){console.warn('Aldoria npc',x)}return h}}

/* ---------- i terremoti e la ricostruzione (fase 4; le prime crepe durante l'Atto II) ---------- */
let ALDAN=[];const ALDANSET=new Map();
const ALDANXY=[[25,26],[20,55],[40,55],[46,55]];
// gli edifici danneggiati e le caselle crollate (l'angolo davanti, dal lato senza porta)
function alDanno(){const out=[];if(alF()<4)return out;
  for(const[x0,y0]of ALDANXY){const i=TB.findIndex(b=>b&&b.x===x0&&b.y===y0);if(i<0)continue;const b=TB[i],cw=Math.ceil(b.w/2),ch=Math.ceil(b.h/2);
    const dx=b.dx!=null?b.dx:-1,dx0=dx>=b.x+b.w-cw?b.x:b.x+b.w-cw,cx=[];
    for(let y=b.y+b.h-ch;y<b.y+b.h;y++)for(let x=dx0;x<dx0+cw;x++)if(x!==dx)cx.push([x,y]);out.push({i,cx,left:dx0===b.x})}
  return out}
{const b0=bld;bld=function(x,y,h){if(Zk==='town'&&ALDANSET.size){const k=ALDANSET.get(y*N+x);if(k){const b=TB[BM[y][x]],e=Math.min(x-b.x,b.x+b.w-1-x,y-b.y,b.y+b.h-1-y),a=alH(x,y,21);
  if(e===0){const hh=b.ht*(.25+a*.35);box(x,y,0,1,1,hh,b.wall,.82+h*.1);box(x+.2,y+.1,hh,.5,.6,3+a*5,b.wall,.75)}
  else box(x,y,0,1,1,2,'#7a6a5a',.9);
  box(x+.1,y+.15,0,.7,.6,4+a*4,'#8a7a6a',.85);box(x+.4,y+.05,2,.45,.4,3,'#9a8a7a',.9);box(x+.05,y+.5,3+a*3,.9,.08,.8,'#5a3a1a');if(a>.5)box(x+.3,y+.3,5,.08,.6,.8,'#5a3a1a');
  if(a>.6)box(x+.15,y+.6,6,.5,.3,1.2,b.roof||'#8a3a2a');return}}return b0(x,y,h)}}
// la torre delle mura rotta, a est
{const w0=wall;wall=function(x,y,h){if(Zk==='town'&&alF()>=4&&x===N-1&&y===33){box(x-.1,y-.1,0,1.2,1.2,22,'#7b7f89');box(x-.1,y-.1,22,.6,1.2,6,'#7b7f89');box(x+.5,y-.1,22,.6,.5,3,'#6b6f79');return}return w0(x,y,h)}}
function alCantieri(){ALDAN=alDanno();ALDANSET.clear();const E=(t,p,o)=>{if(p)ents.push(Object.assign({k:'alv',t,n:'',px:p[0],py:p[1]},o||{}))};
  const f=alF();
  if(f>=4){for(const d of ALDAN){const b=TB[d.i];for(const[x,y]of d.cx)ALDANSET.set(y*N+x,1);
      const xs=d.cx.map(c=>c[0]),ys=d.cx.map(c=>c[1]),x1=Math.max(...xs),y1=Math.max(...ys),x0=Math.min(...xs),y0=Math.min(...ys);
      E('impalcatura',[x1+.5,y1+.5],{w:x1-x0+1,h:y1-y0+1});
      for(const[x,y]of[[x0,y1+1],[x1+1,y1],[x1,y1+2]]){const p=alSpot(x,y);if(p&&Math.hypot(p[0]-x,p[1]-y)<3)E('maceria',p,{v:alH(x,y,3)})}}
    E('carro',alSpot(31,52));E('torre_rotta',[70.5,33.5]);}
  const crepe=f>=4?[[27,31],[22,34],[36,52],[42,53],[48,62],[23,62],[30,17],[35,36],[44,35]]:(f===3&&P.a88)?[[35,36],[22,34],[44,35]]:[];
  for(const[x,y]of crepe)E('crepa',[x+.5,y+.5],{r:alH(x,y,2)})}
function alMurPos(){const out=[];for(const d of ALDAN){const xs=d.cx.map(c=>c[0]),ys=d.cx.map(c=>c[1]);out.push([Math.max(...xs)+(d.left?-1:1),Math.max(...ys)+1])}return out}
Object.assign(ALMOD,{
  impalcatura:e=>{const L=[],w=e.w,h=e.h,P0='#8a6a42',T='#a8845a';for(const[a,b]of[[-w+.4,.45],[.45,.45],[.45,-h+.4],[-w+.4,-h+.4]])L.push([a,b,0,.08,.08,34,P0]);
    for(const z of[10,20,30]){L.push([-w+.4,.42,z,w+.1,.14,.6,T]);L.push([.42,-h+.4,z,.14,h+.1,.6,T])}L.push([-w+.6,.4,0,.06,.06,30,P0]);L.push([.45,.2,0,.06,.06,30,P0]);
    for(let i=0;i<3;i++)L.push([-w+.8+i*.3,.38,1+i*9.6,.24,.06,.4,'#6a5034']);L.push([-.3,.3,30.6,.3,.2,1.6,'#c8c4b8']);return L},
  maceria:e=>{const c=['#8a7a6a','#9a8a7a','#7a6a5a'],L=[];for(let i=0;i<6;i++){const a=(i*.37+e.v)%1,b=(i*.53+e.v)%1;L.push([-.4+a*.6,-.4+b*.6,0,.2+a*.15,.18+b*.15,1.4+((i*3)%4),c[i%3]])}L.push([-.45,-.1,1.5,.9,.1,.6,'#5a3a1a']);L.push([-.2,.2,0,.3,.2,.6,'#a83a2a']);return L},
  carro:e=>[[-.45,-.6,3,.9,1.2,4,'#7a5a3a'],[-.48,-.62,7,.96,1.24,.6,'#5a3a1a'],[-.5,-.4,0,.08,.6,.6,'#3a2a1a'],[.42,-.4,0,.08,.6,.6,'#3a2a1a'],[-.52,-.4,0,.06,.06,0,'#000'],
    [-.53,-.35,0,.06,.5,5,'#4a3a2a'],[.47,-.35,0,.06,.5,5,'#4a3a2a'],[-.35,-.45,7.6,.35,.4,3,'#a8a49a'],[.0,-.4,7.6,.38,.45,2.6,'#b8b4aa'],[-.2,.05,7.6,.4,.4,3.4,'#9a968c'],[-.05,.6,3,.1,.9,.6,'#5a3a1a']],
  torre_rotta:e=>[[-.4,-.4,0,.5,.4,3,'#7b7f89'],[0,-.2,0,.4,.5,2,'#6b6f79'],[-.3,.1,0,.3,.3,4,'#8b8f99'],[.1,.1,0,.3,.25,1.4,'#7b7f89']],
  crepa:e=>{const L=[],r=e.r;for(let i=0;i<5;i++){const a=(i*.2)-.4,b=Math.sin(i*1.7+r*6)*.2;L.push([a,b,.02,.22,.05,.1,'#3a3430'])}if(r>.5)L.push([-.05,-.35,.02,.05,.4,.1,'#3a3430']);return L}});
{const g0=genTown;genTown=function(){const sp=g0();try{if(typeof OW!=='undefined'&&OW&&OW.on)return sp;alCantieri();for(const e of ents)if(e.nid==='muratore'){const m=alMurPos()[ents.filter(q=>q.nid==='muratore').indexOf(e)];if(m){const p=alSpot(m[0],m[1]);if(p){e.px=p[0];e.py=p[1]}}}}catch(e){console.warn('Aldoria cantieri',e)}return sp}}
// i muratori martellano
{const m0=mkNpc;mkNpc=function(id,x,y,o){const e=m0(id,x,y,o);if(id==='muratore'&&Array.isArray(e.m)){const mk=ex=>{const A=e.m.concat(ex);for(const k of Object.keys(e.m))if(isNaN(+k))A[k]=e.m[k];return A};
  e.mA=mk([[.32,-.04,13,.05,.05,7,'#6a4a2a'],[.26,-.1,19.5,.18,.16,1.6,'#5a5a62']]);e.mB=mk([[.32,-.3,10,.05,.32,.6,'#6a4a2a'],[.28,-.42,9,.14,.12,2.4,'#5a5a62']])}return e}}
{const e0=ent;ent=function(e){if(e&&e.nid==='muratore'&&e.mA)e.m=Math.floor(t*3.2)%2?e.mA:e.mB;return e0(e)}}

/* ---------- il libro della dimensione A502 (fase 4, sepolto nel letto del fiume) ---------- */
const A502=[
 {ti:T88('Dimensione A502','Dimension A502'),tx:T88('Questo libro non viene da qui. Le pagine sono asciutte, anche se è rimasto nel fango per chissà quanto. Sulla prima c\'è scritto: «Dimensione A502. In questa dimensione la storia di Aldoria è andata in un altro modo. Chi legge ricordi: ogni pagina è vera, da qualche parte.»','This book does not come from here. The pages are dry, even though it lay in the mud for who knows how long. On the first one is written: "Dimension A502. In this dimension the story of Aldoria went another way. Whoever reads, remember: every page is true, somewhere."')},
 {ti:T88('E se Malakar non avesse spezzato la Corona?','What if Malakar had not broken the Crown?'),tx:T88('Nella A502 Malakar esitò. La notte della nebbia guardò la Corona e non ebbe il coraggio. L\'Occhio si aprì del tutto, e al mattino nessuno ad Aldoria ricordava più il proprio nome. Oggi la chiamano la città degli occhi chiusi: la gente cammina con le palpebre cucite, per non vederlo guardare. Re Aldric siede ancora sul trono, e sorride. Sempre.','In A502 Malakar hesitated. On the night of the fog he looked at the Crown and lost his nerve. The Eye opened fully, and by morning no one in Aldoria remembered their own name. Today they call it the city of closed eyes: people walk with their eyelids sewn shut, so as not to see it watching. King Aldric still sits on the throne, and smiles. Always.')},
 {ti:T88('E se Aldric avesse ascoltato il fratello?','What if Aldric had listened to his brother?'),tx:T88('Nella A502 il Re credette a Malakar. Aldoria Vecchia fu svuotata in una notte, e nessuno morì. Ma l\'Occhio, trovando le case vuote, cercò un\'altra porta, e la trovò oltre il mare, sotto il Tempio di Giada. Thalassa affondò in una sola notte e Quetzal non si svegliò più. I due fratelli regnarono insieme per trent\'anni, senza mai parlarne.','In A502 the King believed Malakar. Old Aldoria was emptied in one night, and no one died. But the Eye, finding the houses empty, looked for another door, and found it beyond the sea, under the Jade Temple. Thalassa sank in a single night and Quetzal never woke again. The two brothers reigned together for thirty years, and never spoke of it.')},
 {ti:T88('E se Elara non fosse scesa nella nebbia?','What if Elara had not gone down into the fog?'),tx:T88('Nella A502 la Regina restò al castello. I bambini di Aldoria Vecchia non tornarono, e Nella non è mai esistita. Elara non perdonò né il marito né il cognato: li mandò in esilio tutti e due e governò da sola. La chiamano la Regina di Pietra. Ha fatto murare ogni pozzo del regno.','In A502 the Queen stayed in the castle. The children of Old Aldoria did not come back, and Nella never existed. Elara forgave neither her husband nor his brother: she sent them both into exile and ruled alone. They call her the Stone Queen. She had every well in the kingdom walled up.')},
 {ti:T88('E se l\'eroe non fosse mai arrivato?','What if the hero had never come?'),tx:T88('Nella A502 nessuno arrivò dalla strada del sud. Le schegge restarono ai sei mostri e la Corona non fu mai riforgiata. Il Ciambellano Orsino aspettò, paziente, finché il Re non si ammalò. Il giorno dell\'incoronazione indossava una veste nera e, sotto il cappuccio, aveva un occhio solo. Il culto non si nasconde più: ha il suo tempio nella piazza della fontana.','In A502 no one came along the south road. The shards stayed with the six monsters and the Crown was never reforged. Chamberlain Orsino waited, patiently, until the King fell ill. On the day of his coronation he wore a black robe and, under the hood, had a single eye. The cult no longer hides: it has its temple in the fountain square.')},
 {ti:T88('Futuri sconosciuti','Unknown futures'),tx:T88('Le ultime pagine non raccontano il passato. Raccontano cose che non sono ancora successe, in nessuna dimensione: una settima luce senza colore, portata in mano da qualcuno che non dovrebbe; una Tomorrow che non comincia, perché i cubi non ricadono; un eroe che parla, e con una parola sola chiude una porta. Accanto a ognuna, a margine, la stessa domanda: «Anche qui?»','The last pages do not tell the past. They tell of things that have not happened yet, in any dimension: a seventh light with no colour, carried in the hand of someone who should not; a Tomorrow that never begins, because the cubes do not fall back; a hero who speaks, and with a single word closes a door. Next to each, in the margin, the same question: "Here too?"')},
 {ti:T88('L\'ultima pagina','The last page'),tx:T88('La scrittura cambia: è storta, come se chi scriveva non avesse sempre la stessa mano. «Ho visto mille Aldorie. In alcune il fiume era di sangue, in altre di vetro, in una non c\'era mai stato. Questa è l\'unica in cui si è seccato. Vuol dire che sto arrivando.» Firmato: un viandante senza forma.','The handwriting changes: it is crooked, as if the writer did not always have the same hand. "I have seen a thousand Aldorias. In some the river was of blood, in others of glass, in one it had never existed. This is the only one where it has dried up. It means I am coming." Signed: a formless wanderer.')}];
const ALLIB=[30,68];
function alLibro(){if(alF()>=4&&!alO().lib)ents.push({k:'alg',t:'libro',look:'libro',n:T88('Qualcosa nel fango','Something in the mud'),px:ALLIB[0]+.5,py:ALLIB[1]+.5})}
{const g0=genTown;genTown=function(){const sp=g0();try{if(!(typeof OW!=='undefined'&&OW&&OW.on))alLibro()}catch(e){console.warn('A502',e)}return sp}}
ALMOD.libro=e=>{const u=Math.sin(t*3)*.6;return[[-.25,-.18,0,.5,.36,.5,'#3a1a3a'],[-.22,-.15,.5,.44,.3,.3,'#e8e0c8'],[-.25,-.18,.8,.5,.36,.4,'#4a2a5a'],[-.05,-.12,1.2,.1,.24,.06,'#c8ccd8'],
  [-.4,-.3,-.2,.8,.6,.25,'#5a4630'],[-.02,-.02,6+u,.04,.04,.04,'#d8c8ff',1.6]]};
function alScava(e){if(!P.pick){msg(T88('Dal fango spunta l\'angolo di una copertina. Ti serve un piccone per tirarla fuori: lo vende il Fabbro Borin.','The corner of a cover sticks out of the mud. You need a pickaxe to dig it out: Borin the Smith sells one.'));return}
  alO().lib=1;ents=ents.filter(q=>q!==e);tone(260,.15,'square');try{gainXP(150)}catch(_){}try{banner(T88('Il libro della dimensione A502','The book of dimension A502'),T88('Trovato nel letto del fiume','Found in the riverbed'),'pergamena')}catch(_){}save();a502Show(0)}
function a502Show(i){i=Math.max(0,Math.min(A502.length-1,i|0));let el=$('a502');if(!el){el=document.createElement('div');el.id='a502';document.body.appendChild(el)}
  const q=A502[i];el.style.cssText='position:fixed;inset:0;z-index:60;display:flex;align-items:center;justify-content:center;background:rgba(8,6,16,.72)';
  el.innerHTML=`<div style="display:flex;width:min(820px,94vw);min-height:420px;background:#2a1a3a;padding:14px;border-radius:10px;box-shadow:0 10px 40px #000;font-family:Georgia,serif">
   <div style="flex:1;background:#efe4c8;padding:26px 26px 18px;border-radius:6px 0 0 6px;color:#3a2a1a;display:flex;flex-direction:column;justify-content:center;align-items:center;text-align:center;border-right:2px solid #c8b890">
    <div style="font-size:13px;letter-spacing:3px;color:#7a5a8a">${esc(T88('DIMENSIONE','DIMENSION'))}</div><div style="font-size:54px;font-weight:bold;color:#4a2a5a;margin:6px 0">A502</div><div style="font-size:13px;color:#7a6a5a">${i+1} / ${A502.length}</div></div>
   <div style="flex:1.6;background:#f4ecd8;padding:26px 28px 18px;border-radius:0 6px 6px 0;color:#2a1a10;display:flex;flex-direction:column">
    <h3 style="margin:0 0 12px;color:#4a2a5a;font-size:20px">${esc(q.ti)}</h3><p style="flex:1;font-size:16px;line-height:1.55;margin:0">${esc(q.tx)}</p>
    <div style="display:flex;gap:8px;justify-content:space-between;margin-top:14px"><button onclick="a502Show(${i-1})" ${i?'':'disabled'}>‹</button><button onclick="a502Close()">${esc(T88('Chiudi','Close'))}</button><button onclick="a502Show(${i+1})" ${i<A502.length-1?'':'disabled'}>›</button></div></div></div>`}
function a502Close(){const el=$('a502');if(el)el.style.display='none'}
{const a0=act;act=function(e){if(e&&e.k==='alg'&&e.look==='libro'){alScava(e);return}return a0(e)}}
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{if(P&&P.alc&&P.alc.lib)h+=`<h4>📕 ${esc(T88('Il libro della dimensione A502','The book of dimension A502'))}</h4><button onclick="a502Show(0)">${esc(T88('Leggi il libro','Read the book'))}</button>`}catch(_){}return h}}
// i testi che compaiono solo durante il gioco: registrati subito, così la traduzione c'è sempre
[['Nonno Remo racconta','Grandpa Remo tells a story'],['Ascolta una storia','Listen to a story'],['Il libro della dimensione A502','The book of dimension A502'],['Leggi il libro','Read the book'],
 ['Trovato nel letto del fiume','Found in the riverbed'],['DIMENSIONE','DIMENSION'],['Guardia del Re','King\'s Guard'],['Qualcosa nel fango','Something in the mud'],['Lo scarico fognario','The sewer outlet'],['Manifesto','Poster'],
 ['Fiori al muro','Flowers by the wall'],['Candele nere','Black candles'],['Un occhio sul muro','An eye on the wall'],['La statua del Campione','The Champion\'s statue'],['Il memoriale','The memorial'],['Le mura dei nomi','The wall of names']].forEach(([a,b])=>T88(a,b));
// 9.0.1: manifesti, occhio, memoriale e mura dei nomi erano stati disegnati col davanti verso il muro
for(const t of['manifesto','occhio','memoriale','nomi']){const m0=ALMOD[t];ALMOD[t]=e=>alMirY(m0(e))}
// 9.0.1: alcuni pezzi erano troppo bassi per vedersi (fiori, candele, macerie, carro, torre rotta): si alzano
{const alZ=(t,k)=>{const m0=ALMOD[t];ALMOD[t]=e=>m0(e).map(q=>{const r=q.slice();r[2]=q[2]*k;r[5]=q[5]*k;return r})};alZ('fiori',3);alZ('candele',2.2);alZ('maceria',2.2);alZ('carro',2.4);alZ('torre_rotta',3)}
