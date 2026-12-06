/* ================= 10.0: ATTO III · LE ZONE DELLA GUERRA =================
   - Aldoria: dalla crepa in poi la fontana non c'è più. La vasca diventa macerie su cui si cammina (a3Rotta), al centro
     la crepa viola (il portale è l'entità a3po, nel file dello stato); intorno alla piazza fuochi, macerie e carri rovesciati.
   - L'Aldoria perduta (a3rovine): dalla crepa si arriva in un'Aldoria di un'altra realtà, già presa dall'ombra. È la
     stessa città, ma non è rimasto nulla: case crollate, fuochi, cenere, nessuno. I nemici escono dalla sua fontana.
   - I ponti fra le realtà (a3ponti): le isole del prologo, giocabili. Ogni isola è un'Aldoria (case, torre, fiume);
     i ponti di luce le uniscono, e sui ponti ci sono gli eserciti delle altre realtà che combattono con noi.
   - Il vuoto (a3vuoto): una piattaforma tonda nel nero, con i cubi che galleggiano. Qui c'è l'ombra. */
// la piazza in pezzi: le caselle della vasca diventano macerie camminabili
const A3RUB=new Set();
const a3Rotta=()=>Zk==='town'&&A3RUB.size>0;
// I segni della fontana spariscono al primo passaggio: conserva le caselle per ogni mappa, non per zona.
const A3RUBMAP=new WeakMap();
function a3RipristinaMacerie(){A3RUB.clear();const celle=A3RUBMAP.get(DEC);if(celle)for(const k of celle)A3RUB.add(k)}
function a3Rompi(){if(!A3RUBMAP.has(DEC)){const celle=new Set();
  for(let y=0;y<N;y++)for(let x=0;x<N;x++)if(DEC[y][x]==='ɷ'||DEC[y][x]==='ɸ'){M[y][x]=0;DEC[y][x]='';celle.add(y*N+x)}
  A3RUBMAP.set(DEC,celle)}a3RipristinaMacerie()}
const a3H=(x,y,s)=>{const v=Math.sin(x*127.1+y*311.7+(s||0)*74.7)*43758.5453;return v-Math.floor(v)};
{const f0=floor;floor=function(x,y,c,h){if((Zk==='town'||Zk==='a3rovine')&&A3RUB.size&&A3RUB.has(y*N+x)){
  box(x,y,-.2,1,1,.2,(x+y)&1?'#3a3430':'#33302c');const r=a3H(x,y,1),q=a3H(x,y,2);
  // pezzi della vasca e della statua, sparsi
  if(r<.55)box(x+.1+q*.4,y+.15+r*.4,0,.35+q*.2,.3,1.2+r*2,r<.2?'#cfc8b8':'#a8a090');if(q>.6)box(x+.5,y+.2,0,.25,.4,.8,'#ddd6c6');
  if(x===36&&y===35&&!a3Fin())box(x+.1,y+.2,0,.5,.3,3,'#f0ece2');
  // la crepa: una spaccatura viola che passa sotto la piazza (in guerra; dopo, solo una cicatrice scura)
  const cx=Math.abs((x+.5)-36-Math.sin(y*.9)*.6);if(cx<.7&&Math.abs(y+.5-36)<4){box(x+.3,y,-.1,.4,1,.15,a3Fin()?'#120c14':'#1a0a2a');if(!a3Fin())box(x+.4,y,-.05,.2,1,.2,'#c8a8ff',1.4+Math.sin(t*3+y)*.3)}
  return}return f0(x,y,c,h)}}
// fuochi e macerie intorno alla piazza (il dopo, nel file del dopo, ne mette in tutta la città)
function a3Fuochi(cx,cy,R,n,seed){const L=[];for(let i=0;i<n*4&&L.length<n;i++){const a=a3H(i,seed,3)*6.283,r=3+a3H(i,seed,4)*R,x=Math.round(cx+Math.cos(a)*r),y=Math.round(cy+Math.sin(a)*r);
  if(x<1||y<1||x>=N-1||y>=N-1||!WK(M[y][x])||A3RUB.has(y*N+x))continue;if(L.some(q=>Math.abs(q[0]-x)+Math.abs(q[1]-y)<2))continue;L.push([x,y,a3H(i,seed,5)])}return L}
{const s0=a3Setup;a3Setup=function(){try{if(Zk==='a3rovine'||(Zk==='town'&&(a3War()||a3Fin())))a3Rompi();else A3RUB.clear()}catch(x){console.warn('Atto III',x)}s0.apply(this,arguments);
  try{if(Zk==='town'&&a3War()){for(const[x,y,k]of a3Fuochi(36,36,9,14,1))ents.push({k:'a3d',a3x:1,kind:k<.55?'fuoco':k<.8?'maceria':'carro',px:x+.5,py:y+.5})}
    if(Zk==='a3ponti')a3Eserciti()}catch(x){console.warn('Atto III',x)}}}
// le cose della guerra: fuoco, macerie, carro rovesciato, gli eserciti sui ponti, le case delle isole, i cubi del vuoto
{const e0=ent;ent=function(e){if(!e||e.k!=='a3d')return e0(e);let L;const f=Math.sin(t*9+e.px*3)*.5+.5,f2=Math.sin(t*7+e.py*5)*.5+.5;
  if(e.kind==='fuoco'){L=[[-.45,-.45,0,.9,.9,.4,'#1a120c'],[-.4,-.15,0,.8,.16,2,'#4a3020'],[-.15,-.4,0,.16,.8,1.6,'#3a2414'],[-.35,-.35,.4,.7,.7,5+f*3,'#ff5a14',1.6],[-.22,-.24,3,.44,.44,6+f2*4,'#ff9a2a',1.8],
      [-.1,-.12,6,.2,.2,4+f*4,'#fff0a0',2],[-.2,-.2,13+f2*5,.4,.4,3,'#2a2424',.5],[-.12,-.12,19+f*6,.24,.24,4,'#3a3434',.35]];
    try{if(NK>.05)nlight(e.px,e.py,8,90,'255,140,60',.7)}catch(_){}}
  else if(e.kind==='maceria')L=[[-.4,-.3,0,.5,.4,1.2,'#8a8478'],[0,-.1,0,.4,.35,.8,'#a8a090'],[-.2,.1,1.2,.35,.25,.6,'#6a6458'],[-.3,-.35,0,.12,.7,.3,'#5a3a20']];
  else if(e.kind==='carro')L=[[-.4,-.2,0,.8,.4,1.2,'#6a4a2a'],[-.45,-.25,0,.1,.5,1.6,'#3a2a1a'],[.3,-.3,0,.12,.12,1.4,'#2a1a10'],[-.1,.25,0,.6,.06,.6,'#8a6a3a']];
  else if(e.kind==='soldato'){const c=e.c||'#3a6ad8',sw=Math.sin(t*8+e.px)*.12;L=[[-.12,-.08,0,.1,.12,8,'#2a2a30'],[.02,-.08,0,.1,.12,8,'#2a2a30'],[-.16,-.12,8,.32,.24,9,c],[-.12,-.1,17,.24,.2,6,'#e0c0a0'],[-.14,-.12,22,.28,.24,2,shx(c,.6)],[.16,-.04+sw,9,.05,.05,14,'#c8ccd8'],[-.26,-.14,9,.06,.3,6,shx(c,.7)]]}
  else if(e.kind==='casa'){const c=e.c||'#8a3a2a';L=[[-.45,-.4,0,.9,.8,10,'#d8c8a0'],[-.5,-.45,10,1,.9,3,c],[-.4,-.35,13,.8,.7,2,shx(c,.85)],[-.1,.4,0,.25,.02,5,'#5a3a20'],[.2,.4,5,.15,.02,2,'#ffd060',1.3]]}
  else if(e.kind==='torre'){const c=e.c||'#8a3a2a';L=[[-.35,-.35,0,.7,.7,26,'#c8b89a'],[-.4,-.4,26,.8,.8,5,c],[-.06,-.06,31,.12,.12,6,'#5a4a3a'],[-.04,.0,34,.06,.5,3,'#c0282a']]}
  else if(e.kind==='tronco'){const a=a3H(e.px,e.py,3);L=[[-.12,-.12,0,.24,.24,10+a*6,'#2a2018'],[-.05,-.4,8+a*4,.1,.4,.1,'#2a2018'],[-.3,-.05,11+a*3,.35,.1,.1,'#241a14'],[-.3,-.3,0,.6,.6,.2,'#1a1410']]}
  else if(e.kind==='cubo'){const z=10+Math.sin(t*.8+e.px)*6;L=[[-.2,-.2,z,.4,.4,2,e.c||'#2a1e44',1.2],[-.1,-.1,z+.5,.2,.2,1,'#c8a8ff',1.5]]}
  else L=[[-.2,-.2,0,.4,.4,1,'#555']];
  drawL(L.length>4?isoOrder(L,0):L,e.px,e.py,0)}}
/* ---- i ponti fra le realtà ---- */
Z.a3ponti={n:T88('I ponti fra le realtà','The bridges between realities'),lv:24,N:44,bg:'#05030a',a:'#4a5a3a',b:'#44543a',o:'#2a3a24',wl:'#05030a',wh:0,rd:['#4a3a7a','#43357a'],dist:1,nolamp:1,mus:'a3_guerra',a3z:1,
  gen:({n})=>{for(let y=0;y<n;y++)for(let x=0;x<n;x++){M[y][x]=9;DEC[y][x]=''}
    // le isole (le stesse del prologo) e i ponti di luce
    const isl=VVISOLE.map(q=>[q[0],q[1],Math.max(2,q[7])]);for(const[x,y,s]of isl)for(let v=y-s;v<=y+s;v++)for(let u=x-s;u<=x+s;u++)if(u>0&&v>0&&u<n-1&&v<n-1)M[v][u]=0;
    // (in più dei ponti del prologo, tre ponti per le isole che lì non combattevano: qui tutte sono raggiungibili)
    for(const[a,b]of[...VVPONTI,[2,3],[6,7],[8,12]]){const A=isl[a],B=isl[b];let x=A[0],y=A[1];while(x!==B[0]||y!==B[1]){if(M[y][x]===9)M[y][x]=4;if(Math.abs(B[0]-x)>=Math.abs(B[1]-y))x+=Math.sign(B[0]-x);else y+=Math.sign(B[1]-y)}}
    return[isl[0][0],isl[0][1]+1]}};
// le case e le torri delle isole, gli eserciti sui ponti (rossi e blu: realtà diverse, dalla stessa parte)
function a3Eserciti(){const COL=['#c0282a','#3a6ad8','#2a8a4a','#d4af37'];
  VVISOLE.forEach((q,i)=>{const s=Math.max(2,q[7]);ents.push({k:'a3d',a3x:1,kind:'casa',c:q[4],px:q[0]-s+.8,py:q[1]-s+.8});ents.push({k:'a3d',a3x:1,kind:'torre',c:q[4],px:q[0]+s-.6,py:q[1]-s+.6})});
  let n=0;for(let y=0;y<N&&n<26;y+=2)for(let x=0;x<N&&n<26;x+=3)if(M[y][x]===4&&a3H(x,y,7)<.3){ents.push({k:'a3d',a3x:1,kind:'soldato',c:COL[n%4],px:x+.5,py:y+.5});n++}}
/* ---- il vuoto ---- */
Z.a3vuoto={n:T88('Il vuoto','The void'),lv:26,N:32,bg:'#020104',a:'#1a1424',b:'#161020',o:'#0a0610',wl:'#020104',wh:0,rd:['#2a1e44','#241a3a'],dist:1,nolamp:1,mus:'a3_ombra',a3z:1,
  gen:({n})=>{for(let y=0;y<n;y++)for(let x=0;x<n;x++){const d=Math.hypot(x+.5-16,y+.5-16);M[y][x]=d<11.5?(d<3?4:0):9;DEC[y][x]=''}return[16,26]}};
{const s0=a3Setup;a3Setup=function(){s0.apply(this,arguments);try{if(Zk==='a3vuoto')for(let i=0;i<12;i++){const a=i/12*6.283,r=12.5+a3H(i,9,1)*2;ents.push({k:'a3d',a3x:1,kind:'cubo',c:['#c0282a','#d4af37','#2a8aff','#5ad87a','#f0e8ff','#ff7ad8','#ffb04a','#8a7aff'][i%8],px:16+Math.cos(a)*r,py:16+Math.sin(a)*r})}}catch(_){}}}
// le zone nuove contano come zone dell'atto anche per le altre parti del gioco (niente missioni, banner, morte)
T88('Il vuoto','The void');T88('I ponti fra le realtà','The bridges between realities');
// cambiando zona (o salvataggio) le macerie della piazza si ricalcolano da capo
{const l0=loadPost;loadPost=function(k){A3RUB.clear();return l0.apply(this,arguments)}}
// in guerra la gente che passeggia per la città è al castello con Elara: restano chi ha da fare (negozi, missioni, la storia)
{const s0=a3Setup;a3Setup=function(){s0.apply(this,arguments);try{if(Zk!=='town'||!a3War())return;const tieni=new Set(A3S.map(q=>q.who).filter(Boolean));
  ents=ents.filter(e=>!(e.k==='npc'&&e.wd&&!e.a3c&&!e.a3x&&!tieni.has(e.nid)&&!(NPCS[e.nid]&&(NPCS[e.nid].qs||NPCS[e.nid].role))))}catch(_){}}}
/* ---- l'Aldoria perduta: la città di un'altra realtà, già presa dall'ombra ---- */
Z.a3rovine={n:T88('L\'Aldoria perduta','The lost Aldoria'),lv:24,N:72,bg:'#2a2226',a:'#4a463a',b:'#433f35',o:'#2a2620',wl:'#3a3430',wh:1,rd:['#5a5248','#544c42'],dist:1,nolamp:1,mus:'a3_guerra',a3z:1,
  // la stessa pianta di Aldoria, ma senza nessuno: via abitanti, porte, bancarelle, fiume (anche nel palco dei filmati)
  gen:()=>{const sp=genTown();ents=ents.filter(e=>e.k==='en');
    // non è rimasto nulla: lampioni, bancarelle, panchine, alberi diventano terra bruciata (la fontana resta: diventa macerie)
    for(let y=0;y<N;y++)for(let x=0;x<N;x++)if(M[y][x]===6&&DEC[y][x]!=='ɸ'){M[y][x]=0;DEC[y][x]=''}
    return[36,43]}};
const a3Rovina=()=>Zk==='a3rovine';
// nessuno è rimasto: niente abitanti, niente porte, niente bancarelle; restano macerie e fuochi
{const s0=a3Setup;a3Setup=function(){s0.apply(this,arguments);try{if(Zk!=='a3rovine')return;
  ents=ents.filter(e=>e.k==='en'||e.a3x||e.a3c||e.k==='a3po'||e.k==='a3d');
  for(const[x,y]of a3Fuochi(36,36,30,44,4))ents.push({k:'a3d',a3x:1,kind:'fuoco',px:x+.5,py:y+.5});
  for(const[x,y]of a3Fuochi(36,36,30,24,8))if(!ents.some(q=>q.k==='a3d'&&Math.abs(q.px-x-.5)+Math.abs(q.py-y-.5)<1.5))ents.push({k:'a3d',a3x:1,kind:'tronco',px:x+.5,py:y+.5});
  for(const[x,y,k]of a3Fuochi(36,36,30,60,6))if(!ents.some(q=>q.k==='a3d'&&Math.abs(q.px-x-.5)+Math.abs(q.py-y-.5)<1.5))ents.push({k:'a3d',a3x:1,kind:k<.8?'maceria':'carro',px:x+.5,py:y+.5})}catch(x){console.warn('Atto III',x)}}}
