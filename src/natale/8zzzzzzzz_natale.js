/* ================= 10.1: NATALE A VOXELIA =================
   Per tutto il mese di dicembre (secondo la data del computer o del telefono di chi gioca) il gioco è in festa, da solo:
   · nelle zone all'aperto (Aldoria, Bosco, Picchi, Nord, Campi, Porto, Montalbo, Aldoria Vecchia) nevica e il terreno è innevato;
   · sui tetti c'è la neve e lungo le grondaie corrono le luci di Natale (di notte illuminano la strada);
   · in piazza ad Aldoria c'è l'albero con la stella, le renne e i regali (uno al giorno per eroe), nelle altre zone i pupazzi di neve;
   · gli abitanti hanno il cappellino di Natale (non chi ha già un cappello, una corona o è un animale);
   · ogni tanto la slitta attraversa il cielo;
   · la musica diventa natalizia: canzoni di Natale vere con sonagli e campanelli nel menu (Deck the Halls, We Wish You a Merry
     Christmas), ad Aldoria (Jingle Bells), nelle altre zone innevate (Joy to the World), sui Picchi (God Rest Ye Merry, Gentlemen)
     e di notte (Astro del ciel); sono melodie tradizionali di pubblico dominio;
   · menu e interfaccia in stile voxel: ghirlanda di lampadine a cubetto, neve a cubetti, cappello e alberi di cubetti sul titolo.
   Il primo gennaio tutto torna come prima, senza toccare niente; il dicembre dopo ricomincia.
   In dicembre, Impostazioni → Generale → Natale lo spegne (SET.xmas=0). Per provarlo in un altro mese: ?natale=1 nell'indirizzo.
   Il cappellino dell'eroe si sceglie nell'Aspetto (78_aspetto.js, voce «xh»): il pulsante c'è solo in dicembre e
   anche se resta salvato, fuori da dicembre non si vede.
   I TITOLI (Cronaca, Diario K): «Eroe dal 2026», «Veterano · N anni» per gli anni da quando questo browser gioca a Voxelia,
   e quelli delle feste: Natale dell'anno, Vigilia, Natale, Santo Stefano, San Silvestro, Capodanno, Befana, Veterano del Natale
   (due dicembri o più), Elfo di Natale (10 regali aperti in un dicembre), Amico delle renne. Si guadagnano con il profilo
   (questo browser) e li ricevono tutti i suoi eroi. */
const XL=(it,en)=>SET.lang==='en'?en:it;
const XFORZA=/[?&]natale=1\b/.test(location.search);
function xmDec(){return XFORZA||new Date().getMonth()===11}
function xmasOn(){return xmDec()&&SET.xmas!==0}
const XSNOWZ=new Set(['town','forest','peaks','nord','campi','porto','montalbo','vecchia_viva']);
const xmSnowZ=()=>xmasOn()&&!!Zk&&XSNOWZ.has(Zk)&&ZZ&&!ZZ.int;
const xmDay=d=>{d=d||new Date();return d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0')};
const xmMix=(a,b,k)=>{const p=s=>[1,3,5].map(i=>parseInt(s.slice(i,i+2),16));if(!/^#[0-9a-f]{6}$/i.test(a||''))return a;const A=p(a),B=p(b);return'#'+A.map((v,i)=>Math.round(v+(B[i]-v)*k).toString(16).padStart(2,'0')).join('')};

/* ---------------- interfaccia e menu ---------------- */
// 10.1.0: tutto in stile voxel, come il gioco. Il cappello sul titolo, gli alberi ai lati e le lampadine della ghirlanda sono
// modelli a cubetti disegnati dallo stesso pennello del mondo (box); la neve del menu sono cubetti che cadono; cornici squadrate.
document.head.insertAdjacentHTML('beforeend',`<style>
html.xmas{--ac:#f2c14e}
html.xmas button{border-color:#e0606088}html.xmas button:hover,html.xmas button:focus-visible{background:#2a5a40}
html.xmas .mpan,html.xmas #pn,html.xmas #set,html.xmas #look,html.xmas #chg{border-radius:0;border:3px solid #c0392b;box-shadow:0 0 0 3px #1f6b3a,6px 6px 0 3px #0009}
html.xmas .mpan{background:rgba(12,30,24,.84)}html.xmas .mpan h3{color:#ffd36a}
html.xmas .mbtn,html.xmas .mfoot button,html.xmas .mode{border-radius:0}
html.xmas .mbtn.cont{background:#7a1c24;border-color:#ffd36a}
html.xmas .mhead h1{position:relative;display:inline-block;text-shadow:4px 4px 0 #a01225,8px 8px 0 #1f6b3a}
html.xmas .mhead h1 sup{color:#7fe0a0}
.xhat{position:absolute;left:-30px;top:-22px;width:58px;transform:rotate(-18deg);height:auto;image-rendering:pixelated;pointer-events:none;filter:drop-shadow(3px 3px 0 #0008)}
.xside{position:absolute;bottom:2px;width:76px;height:auto;image-rendering:pixelated;pointer-events:none;filter:drop-shadow(3px 3px 0 #0008)}.xside.l{left:-118px}.xside.r{right:-128px}
@media(max-width:820px){.xside{display:none}}
.xgreet{margin:10px auto 0!important;padding:8px 16px;display:inline-block;background:#7a1c24;border:3px solid #ffd36a;box-shadow:0 0 0 3px #1f6b3a,6px 6px 0 3px #0009;font-size:13.5px;border-radius:0}
#xgar{position:fixed;left:0;top:0;width:100%;height:44px;pointer-events:none;z-index:2;image-rendering:pixelated}
#xsnow{position:fixed;inset:0;width:100%;height:100%;pointer-events:none;z-index:3;opacity:.9}
html.xmas #hud{box-shadow:inset 0 4px 0 #f4f8ff}
</style>`);
// un modello di cubetti in un'immagine: lo stesso box() del mondo, su una tela a parte
function xmSprite(L,k){const c=document.createElement('canvas'),og=g;let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9;
  for(const q of L){for(const[x,y,z]of[[q[0],q[1],q[2]+q[5]],[q[0]+q[3],q[1],q[2]],[q[0],q[1]+q[4],q[2]],[q[0]+q[3],q[1]+q[4],q[2]],[q[0],q[1],q[2]],[q[0]+q[3],q[1]+q[4],q[2]+q[5]]]){const sx=(x-y)*32,sy=(x+y)*16-z;x0=Math.min(x0,sx);x1=Math.max(x1,sx);y0=Math.min(y0,sy);y1=Math.max(y1,sy)}}
  c.width=Math.ceil((x1-x0)*k)+4;c.height=Math.ceil((y1-y0)*k)+4;try{g=c.getContext('2d');g.setTransform(k,0,0,k,-x0*k+2,-y0*k+2);drawL(L,0,0,0,0)}catch(e){console.error(e)}finally{g=og}return c.toDataURL()}
const XHATL=[[-.3,-.3,0,.6,.6,5,'#f2f2f2'],[-.24,-.24,5,.48,.48,6,'#c8202e'],[-.16,-.2,11,.36,.36,6,'#c8202e'],[-.06,-.16,17,.26,.26,5,'#b81a28'],[.06,-.1,22,.16,.16,4,'#c8202e'],[.18,-.06,24,.14,.14,5,'#ffffff']];
let XIMG=null;
function xmImgs(){if(XIMG)return XIMG;XIMG={hat:xmSprite(XHATL,2.6),tree:xmSprite(XTREE,1.3)};return XIMG}
function xmUI(){const on=xmasOn();document.documentElement.classList.toggle('xmas',on);
  const h1=document.querySelector('.mhead h1');if(h1){for(const el of h1.querySelectorAll('.xhat,.xside'))if(!on)el.remove();
    if(on&&!h1.querySelector('.xhat')){const I=xmImgs();h1.insertAdjacentHTML('afterbegin',`<img class="xhat" alt="" src="${I.hat}"><img class="xside l" alt="" src="${I.tree}"><img class="xside r" alt="" src="${I.tree}">`)}}
  const hd=document.querySelector('.mhead');let gr=hd&&hd.querySelector('.xgreet');
  if(hd&&on){const tx=XL('🎄 Buone Feste! Fino al 31 dicembre Voxelia è in festa: neve, luci, renne, regali sotto l\'albero di Aldoria, musiche di Natale, titoli delle feste e il cappellino di Natale nell\'Aspetto dell\'eroe.',
      '🎄 Happy Holidays! Until December 31 Voxelia is celebrating: snow, lights, reindeer, gifts under the Aldoria tree, Christmas music, holiday titles and a Santa hat in the hero\'s Appearance.');
    if(!gr){gr=document.createElement('p');gr.className='xgreet';hd.appendChild(gr)}if(gr.textContent!==tx)gr.textContent=tx}else if(gr)gr.remove();
  const mn=$('menu');for(const id of['xgar','xsnow']){let c=$(id);if(mn&&on&&!c){c=document.createElement('canvas');c.id=id;mn.prepend(c)}if(c&&!on)c.remove()}
  if(on&&!XSN){XSN=requestAnimationFrame(xmSnowMenu)}}
// la ghirlanda: un filo di cubetti verdi che fa le onde, con le lampadine a cubetto che si accendono a turno
const XGC=['#ff3b3b','#ffd84a','#3bdc5a','#3b9cff','#ff7ad8'];
function xmGarland(c,tt){const w=innerWidth;if(c.width!==w){c.width=w;c.height=44}const q=c.getContext('2d');q.clearRect(0,0,w,44);const P=5,n=Math.ceil(w/P);
  q.fillStyle='#1d4a2c';for(let i=0;i<n;i++){const x=i*P,y=6+Math.round(Math.abs(Math.sin(x/90*Math.PI))*14/P)*P;q.fillRect(x,y,P,P)}
  for(let x=45,i=0;x<w;x+=90,i++){const y=6+Math.round(14/P)*P+P,on=((i+Math.floor(tt*1.6))%3)!==0,col=XGC[i%5];
    // un cubetto visto di tre quarti: sopra chiaro, i due lati più scuri
    q.fillStyle='#2a2a2a';q.fillRect(x-3,y-1,6,4);const s=on?1:.45,sh=(h,k)=>{const v=parseInt(h.slice(1),16),r=v>>16,g2=v>>8&255,b=v&255,f=x=>Math.max(0,Math.min(255,Math.round(x*k*s)));return`rgb(${f(r)},${f(g2)},${f(b)})`};
    q.fillStyle=sh(col,1.15);q.beginPath();q.moveTo(x,y+3);q.lineTo(x+7,y+6.5);q.lineTo(x,y+10);q.lineTo(x-7,y+6.5);q.fill();
    q.fillStyle=sh(col,.8);q.beginPath();q.moveTo(x-7,y+6.5);q.lineTo(x,y+10);q.lineTo(x,y+19);q.lineTo(x-7,y+15.5);q.fill();
    q.fillStyle=sh(col,.6);q.beginPath();q.moveTo(x+7,y+6.5);q.lineTo(x,y+10);q.lineTo(x,y+19);q.lineTo(x+7,y+15.5);q.fill();
    if(on){q.fillStyle=col+'33';q.fillRect(x-14,y,28,26)}}}
// la neve del menu: cubetti che cadono, si muove solo quando il menu si vede
const XFL=[];let XSL0=0,XSN=null;
function xmSnowMenu(n){XSN=null;const c=$('xsnow');if(!c||!xmasOn())return;XSN=requestAnimationFrame(xmSnowMenu);
  const mn=$('menu');if(!mn||getComputedStyle(mn).display==='none')return;const ga=$('xgar');if(ga)xmGarland(ga,n/1000);
  const w=innerWidth,h=innerHeight;if(c.width!==w||c.height!==h){c.width=w;c.height=h}
  const dt=XSL0?Math.min(.05,(n-XSL0)/1000):0;XSL0=n;while(XFL.length<Math.min(150,w*h/9000))XFL.push({x:Math.random()*w,y:Math.random()*h,r:2+Math.floor(Math.random()*3)*2,v:18+Math.random()*30,s:Math.random()*6});
  const q=c.getContext('2d');q.clearRect(0,0,w,h);
  for(const f of XFL){f.y+=f.v*dt;f.s+=dt;f.x+=Math.sin(f.s)*12*dt;if(f.y>h+6){f.y=-6;f.x=Math.random()*w}const x=Math.round(f.x),y=Math.round(f.y),r=f.r;
    q.fillStyle='#ffffff';q.fillRect(x,y,r,r);if(r>3){q.fillStyle='#c8d8ec';q.fillRect(x+r,y+1,1,r);q.fillRect(x+1,y+r,r,1)}}}

/* ---------------- impostazione (si vede solo in dicembre) ---------------- */
if(SET.xmas==null)SET.xmas=1;
{const b0=setBody;setBody=function(k){let h=b0(k);if(k==='gen'&&xmDec()){
    h+=sGrp(XL('Natale','Christmas'),`<div class="row"><label for="s_xmas">${XL('🎄 Tema natalizio (neve, luci, renne, musiche, menu)','🎄 Christmas theme (snow, lights, reindeer, music, menu)')}</label><input type="checkbox" id="s_xmas" ${SET.xmas!==0?'checked':''} onchange="setv('xmas',this.checked?1:0);xmRefresh()"></div>
<p class="mu">${XL('Resta acceso fino al 31 dicembre e poi si spegne da solo. Il cappellino di Natale si sceglie nell\'Aspetto dell\'eroe.','It stays on until December 31, then switches off by itself. The Santa hat is chosen in the hero\'s Appearance.')}</p>`)}return h}}
let xmApplied=xmasOn();
function xmRefresh(){xmApplied=xmasOn();xmUI();
  if(started&&Zk){xmSyncZone(true);FC=null;if(typeof fastFlush==='function')fastFlush();if(typeof D3!=='undefined'&&D3.on)d3Reset()}
  const w=AU.want,base=w==='xm_feste'?(ZZ&&ZZ.mus||'town'):(XMBASE[w]||w);
  if(w&&xmTrack(base)!==w)music(base)}

/* ---------------- la neve nelle zone, sui tetti e le luci ---------------- */
function xmZone(){const z=ZZ;if(!z)return;if(z.__xa==null&&!XSNOWZ.has(Zk))return;
  if(xmSnowZ()){if(!z.__xa)z.__xa=[z.a,z.b];z.a=xmMix(z.__xa[0],'#eef3f8',.62);z.b=xmMix(z.__xa[1],'#e4ebf2',.62)}
  else if(z.__xa){z.a=z.__xa[0];z.b=z.__xa[1];z.__xa=null}}
{const l0=load0;load0=function(k,from){const r=l0.apply(this,arguments);try{xmSyncZone()}catch(e){console.error(e)}return r}}
{const p0=partUpd;partUpd=function(dt){if(xmSnowZ()&&ZZ.pt!=='snow'){const o=ZZ.pt;ZZ.pt='snow';try{p0(dt)}finally{ZZ.pt=o}return}return p0(dt)}}
const XLC=['#ff3b3b','#ffd84a','#3bdc5a','#3b9cff','#ff7ad8'];
{const b0=bld;bld=function(x,y,h){b0(x,y,h);if(!xmSnowZ())return;const b=TB[BM[y][x]];if(!b||b.st==='lh'||b.st==='col')return;
  const e=Math.min(x-b.x,b.x+b.w-1-x,y-b.y,b.y+b.h-1-y),fy=y===b.y+b.h-1,fx=x===b.x+b.w-1,corner=(x===b.x||fx)&&(y===b.y||fy);let ht=b.ht;if(b.st==='cas'&&corner)ht+=18;
  // la neve sul tetto: un velo bianco su ogni gradino
  if(b.st==='cas'){if(e===0&&(x+y)%2===0)box(x+.2,y+.2,ht+8,.6,.6,1.4,'#f6f9ff')}
  else{const rz=ht+e*7+6;box(x+.04,y+.04,rz,.92,.92,1.5,'#f6f9ff')}
  // le luci lungo la grondaia, sulle facce che si vedono
  const z=(b.st==='cas'?ht-4:ht-2.2),k=(x*3+y*7)%5;
  if(fy){box(x,y+1.02,z+1.1,1,.02,.35,'#1d3a24');for(let i=0;i<3;i++)box(x+.14+i*.3,y+1.02,z,.09,.06,1.1,XLC[(k+i)%5],1.6);if(NK>.05&&x%2===0)nlight(x+.5,y+1.2,z,46,'255,210,150',.3,1)}
  if(fx&&!fy){box(x+1.02,y,z+1.1,.02,1,.35,'#1d3a24');for(let i=0;i<3;i++)box(x+1.02,y+.14+i*.3,z,.06,.09,1.1,XLC[(k+i+2)%5],1.6)}}}

/* ---------------- albero, regali, renne, pupazzi di neve ---------------- */
const XTREE=(()=>{const L=[[-.12,-.12,0,.24,.24,8,'#6a4a2a']],G=['#1f6b3a','#24783f'],R=[.56,.46,.35,.24,.13],Z=[8,18,28,38,48];
  R.forEach((r,i)=>L.push([-r,-r,Z[i],2*r,2*r,i===4?8:10,G[i%2]]));
  const O=['#e03a3a','#ffd84a','#4aa8ff','#e8e8f0','#ff7ad8'];
  // palline e lucine sulle due facce che si vedono (est e sud) e sugli spigoli dei gradini
  R.slice(0,4).forEach((r,i)=>{for(let j=0;j<3;j++){const p=-r+.18+j*(2*r-.36)/2;L.push([r,p-.04,Z[i]+3+((i+j)%2)*3,.05,.08,2.2,O[(i+j)%5],1.35]);L.push([p-.04,r,Z[i]+3+((i+j+1)%2)*3,.08,.05,2.2,O[(i+j+2)%5],1.35])}});
  L.push([-.07,-.07,56,.14,.14,6,'#ffd84a',1.7],[-.15,-.03,57.5,.3,.06,2.5,'#ffe98a',1.7],[-.03,-.15,57.5,.06,.3,2.5,'#ffe98a',1.7]);return L})();
const XGIFT=(()=>{const L=[],P2=[[-.34,-.1,'#c0392b',8],[.02,-.28,'#2a7a4a',6],[-.06,.12,'#3a6ad8',7]];
  for(const[x,y,c,h]of P2){const s=.28;L.push([x,y,0,s,s,h,c],[x+s/2-.03,y+s,0,.06,.02,h,'#ffd84a'],[x+s,y+s/2-.03,0,.02,.06,h,'#ffd84a'],[x+s/2-.03,y,h,.06,s,.5,'#ffd84a'],[x,y+s/2-.03,h+.5,s,.06,.5,'#ffd84a'],[x+s/2-.07,y+s/2-.06,h+1,.14,.12,1.4,'#ffe27a'])}return L})();
const XRENNA=(()=>{const B='#8a5a32',D='#5a3a22',A='#c8b08a',L=[[-.32,-.14,0,.08,.08,10,D],[-.32,.06,0,.08,.08,10,D],[.18,-.14,0,.08,.08,10,D],[.18,.06,0,.08,.08,10,D],
  [-.38,-.16,10,.7,.32,10,B],[.32,-.1,12,.02,.2,6,'#e8dcc0'],[-.44,-.04,16,.06,.08,3,'#e8dcc0'],[.18,-.08,20,.14,.16,8,B],[.32,-.04,21,.03,.08,2.4,'#ffd84a',1.3],[.32,-.08,23.6,.02,.16,1.1,'#c0392b']];
  // dalla testa in su (si muove quando la renna bruca)
  L.HEAD=L.length;L.push([.22,-.1,28,.28,.2,7,B],[.5,-.06,28,.08,.12,4,'#6a4022'],[.58,-.03,30,.03,.06,2,'#2a1a10'],[.4,.1,32,.05,.02,1.5,'#111'],
  [.24,-.16,33,.06,.06,2,B],[.24,.1,33,.06,.06,2,B],[.28,-.12,35,.04,.04,8,A],[.28,.08,35,.04,.04,8,A],[.28,-.2,40,.04,.08,1.5,A],[.28,.12,40,.04,.08,1.5,A],[.32,-.12,39,.08,.04,1.5,A],[.32,.08,39,.08,.04,1.5,A]);return L})();
const XPUPAZZO=[[-.3,-.3,0,.6,.6,12,'#f4f8ff'],[-.22,-.22,12,.44,.44,10,'#f8fbff'],[-.17,-.17,22,.34,.34,1.8,'#c0392b'],[-.16,-.16,23.8,.32,.32,8.4,'#ffffff'],
  [-.2,-.2,32.2,.4,.4,1.2,'#1a1a22'],[-.12,-.12,33.4,.24,.24,6,'#1a1a22'],[-.025,.16,26,.05,.12,1.6,'#ff8a2a'],[-.09,.16,28.6,.04,.02,1.4,'#111'],[.05,.16,28.6,.04,.02,1.4,'#111'],
  [-.03,.22,15,.06,.02,1.6,'#222'],[-.03,.22,18.4,.06,.02,1.6,'#222'],[.08,.22,15.6,.07,.02,5,'#c0392b'],[.22,-.02,16,.18,.04,1.2,'#5a3a22'],[-.4,-.02,16,.18,.04,1.2,'#5a3a22']];
const XMPROPS=new Set(['xmt','xmg','xmr','xms']);
for(const k of XMPROPS)ITK.add(k);
function xmFree(x,y,r){if(x<2||y<2||x>N-3||y>N-3)return false;for(let j=-r;j<=r;j++)for(let i=-r;i<=r;i++)if(!WK(M[y+j][x+i])||DEC[y+j][x+i])return false;
  if((P.px|0)===x&&(P.py|0)===y)return false;
  return!ents.some(e=>Math.abs(e.px-(x+.5))<1.6&&Math.abs(e.py-(y+.5))<1.6)}
function xmNear(cx,cy,r,rmin,rmax){for(let d=rmin;d<=rmax;d++)for(let j=-d;j<=d;j++)for(let i=-d;i<=d;i++){if(Math.max(Math.abs(i),Math.abs(j))!==d)continue;const x=cx+i,y=cy+j;if(xmFree(x,y,r))return[x,y]}return null}
function xmTreeTile(x,y,tile,live){M[y][x]=tile;
  if(live&&TOWNMAP&&Zk==='town'){TOWNMAP.M[y][x]=tile;MAPBM=null;mapDirty()}}
function xmSyncZone(live){xmZone();if(xmSnowZ()){xmPlace(live);return}
  // Togli solo gli oggetti stagionali: posizione, missioni e regalo dell’eroe non cambiano.
  for(let i=ents.length-1;i>=0;i--){const e=ents[i];if(!XMPROPS.has(e.k))continue;
    if(e.k==='xmt'){const x=e.px|0,y=e.py|0;if(M[y][x]===6&&!DEC[y][x])xmTreeTile(x,y,e.prevTile,live)}
    if(IT===e)IT=null;if(P&&P.tg===e){P.tg=null;P.rp=0;P.path=[]}ents.splice(i,1)}}
function xmPlace(live){if(ents.some(e=>XMPROPS.has(e.k)))return;
  if(Zk==='town'){const t=xmNear(36,40,1,3,12);if(t){const[x,y]=t;
      ents.push({k:'xmt',n:XL('Albero di Natale','Christmas tree'),px:x+.5,py:y+.5,prevTile:M[y][x]});
      xmTreeTile(x,y,6,live);
      ents.push({k:'xmg',n:XL('Regali','Gifts'),px:x+.5,py:y+1.55});
      const r1=xmNear(x,y,0,2,5);if(r1)ents.push({k:'xmr',n:XL('Renna','Reindeer'),px:r1[0]+.5,py:r1[1]+.5,rot:0,ph:1.3});
      const r2=xmNear(x,y,0,2,6);if(r2)ents.push({k:'xmr',n:XL('Renna','Reindeer'),px:r2[0]+.5,py:r2[1]+.5,rot:1,ph:3.7})}}
  // i pupazzi di neve: sempre negli stessi posti di ogni zona (dipendono dal nome della zona)
  let sd=[...Zk].reduce((a,c)=>(a*31+c.charCodeAt(0))>>>0,7);const rnd=()=>(sd=(sd*1103515245+12345)>>>0)/4294967296;
  for(let n=0,tr=0;n<3&&tr<400;tr++){const x=2+Math.floor(rnd()*(N-4)),y=2+Math.floor(rnd()*(N-4));if(!xmFree(x,y,0)||Math.abs(x-P.px)+Math.abs(y-P.py)<4)continue;ents.push({k:'xms',n:XL('Pupazzo di neve','Snowman'),px:x+.5,py:y+.5});n++}}
{const e0=ent;ent=function(e){const k=e&&e.k;
  if(k==='xmt'){drawL(XTREE,e.px,e.py,0,0);nlight(e.px,e.py,58,90,'255,220,120',.7);if(SET.ultra)GLOW.push([e.px,e.py,58,40,'255,220,120',.35]);return}
  if(k==='xmg'){const L=XGIFT.slice();if(xmGiftOk()){const u=Math.sin(t*4)*2;L.push([-.03,-.03,15+u,.06,.06,.06,'#fff2a0',1.6])}drawL(L,e.px,e.py,0,0);return}
  if(k==='xmr'){const d=Math.max(0,Math.sin(t*.7+e.ph)-.6)*9,L=XRENNA.map((q,i)=>i>=XRENNA.HEAD?[q[0]+d*.006,q[1],q[2]-d,q[3],q[4],q[5],q[6],q[7]]:q);drawL(e.rot?rotL(L,e.rot):L,e.px,e.py,0,0);return}
  if(k==='xms'){drawL(XPUPAZZO,e.px,e.py,0,0);return}
  XCUR=e;try{return e0(e)}finally{XCUR=null}}}
{const a0=act;act=function(e){const k=e&&e.k;
  if(k==='xmg'){xmGift();return}
  if(k==='xmr'){PA={ti:XL('Renna','Reindeer'),sub:XL('Natale ad Aldoria','Christmas in Aldoria'),tx:XL('La renna ti annusa la mano, scuote le corna e il campanello tintinna. Sembra contenta di vederti.','The reindeer sniffs your hand, shakes its antlers and the little bell jingles. It seems happy to see you.')};pn('txt');jingle([84,88,91],.09,'sine');xmTitle('renne',['Amico delle renne','Reindeer friend']);return}
  if(k==='xms'){PA={ti:XL('Pupazzo di neve','Snowman'),sub:'',tx:XL('Ha una carota per naso e la sciarpa rossa. Qualcuno giura che sia la sciarpa del Re.','A carrot for a nose and a red scarf. Someone swears it is the King\'s scarf.')};pn('txt');return}
  if(k==='xmt'){PA={ti:XL('L\'albero di Natale di Aldoria','The Aldoria Christmas tree'),sub:'',tx:XL('Abete dei Picchi Gelidi, palline del mercato e una stella d\'oro in cima. Sotto ci sono i regali: uno al giorno per ogni eroe.','A fir from the Frozen Peaks, baubles from the market and a golden star on top. The gifts underneath: one a day for every hero.')};pn('txt');return}
  return a0(e)}}

/* ---------------- i regali: uno al giorno ---------------- */
const xmF=()=>{const f=LS.get('voxelia_feste',{});f.y=f.y||[];f.g=f.g||{};f.d=f.d||{};return f};
const xmGiftKey=()=>'xmgift_'+xmDay();
function xmGiftOk(){return!!(P&&!(P.xmg===xmDay()))}
function xmGift(){if(!P)return;if(!xmGiftOk()){PA={ti:XL('Regali','Gifts'),sub:'',tx:XL('Il tuo regalo di oggi l\'hai già aperto. Domani sotto l\'albero ce ne sarà un altro.','You already opened today\'s gift. Tomorrow there will be another one under the tree.')};pn('txt');return}
  P.xmg=xmDay();const g=40+(P.lv|0)*12,x=25+(P.lv|0)*6;P.g+=g;gainXP(x);jingle([76,79,84,88,91,96],.08,'sine');
  const f=xmF(),y=String(new Date().getFullYear());f.g[y]=(f.g[y]|0)+1;LS.set('voxelia_feste',f);
  banner(XL('Un regalo per te!','A gift for you!'),XL(`+${g} oro e +${x} esperienza · regali aperti in questo dicembre: ${f.g[y]}`,`+${g} gold and +${x} experience · gifts opened this December: ${f.g[y]}`),'stella');
  if(f.g[y]>=10)xmTitle('elfo'+y,['Elfo di Natale '+y,'Christmas Elf '+y]);try{hud();save()}catch(e){}}

/* ---------------- il cappellino ---------------- */
let XCUR=null;
// le pieghe del cappello sopra la testa del modello (la testa = i pezzi più in alto al centro)
function xmHat(L){let top=-1e9;for(const q of L){if(!q||q[6]==='#xh')continue;const cx=q[0]+q[3]/2,cy=q[1]+q[4]/2;if(Math.abs(cx)<.2&&Math.abs(cy)<.22&&q[3]<.6&&q[4]<.6)top=Math.max(top,q[2]+q[5])}
  if(top<10)return L;let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9;for(const q of L){if(!q||q[6]==='#xh')continue;const cx=q[0]+q[3]/2,cy=q[1]+q[4]/2;if(Math.abs(cx)<.2&&Math.abs(cy)<.22&&q[3]<.6&&q[4]<.6&&q[2]+q[5]>=top-.6){x0=Math.min(x0,q[0]);x1=Math.max(x1,q[0]+q[3]);y0=Math.min(y0,q[1]);y1=Math.max(y1,q[1]+q[4])}}
  const w=Math.max(.2,Math.min(.44,Math.min(x1-x0,y1-y0))),cx=(x0+x1)/2,cy=(y0+y1)/2,a=w*.42,R='#c8202e',out=L.filter(q=>!(q&&q[6]==='#xh'));
  for(const k of Object.keys(L))if(isNaN(k))out[k]=L[k];
  out.push([x0-.02,y0-.02,top,x1-x0+.04,y1-y0+.04,2.2,'#f2f2f2'],[cx-a,cy-a,top+2.2,2*a,2*a,3.2,R],[cx-a*.72+.03,cy-a*.72,top+5.4,a*1.44,a*1.44,3,R],[cx-a*.46+.07,cy-a*.46,top+8.4,a*.92,a*.92,2.8,R],
    [cx-a*.26+.12,cy-a*.26,top+11.2,a*.52,a*.52,2.2,R],[cx+.13,cy-.05,top+12.2,.1,.1,2.6,'#ffffff']);return out}
// l'eroe lo porta se l'ha scelto nell'Aspetto (e solo in dicembre): heroL lascia un segnaposto che drawHero sostituisce
{const h0=heroL;heroL=function(ap){const L=h0.apply(this,arguments);let a;try{a=ap&&ap.sk!=null?ap:apFix(ap)}catch(e){return L}
  if(!(a&&a.xh&&xmDec()))return L;const R=L.slice();for(const k of Object.keys(L))if(isNaN(k))R[k]=L[k];R.push([0,0,0,0,0,0,'#xh']);return R}}
const XNOHAT=new Set(['re','regina','principessa']);
{const d0=drawHero;drawHero=function(L,x,y,zo,white,fc){try{if(L&&L.length){const mk=L.some(q=>q&&q[6]==='#xh');let want=mk;
    if(!want&&XCUR&&XCUR.k==='npc'&&xmasOn()&&!XCUR.ghost&&!XNOHAT.has(XCUR.nid)&&!(typeof ANIMN!=='undefined'&&ANIMN.has(XCUR.nid))){const sp=(typeof NPS!=='undefined'&&NPS[XCUR.nid])||(typeof NPCS!=='undefined'&&NPCS[XCUR.nid]);
      // chi ha già qualcosa in testa (cappello, elmo, corona, cappuccio) se lo tiene
      const hf=typeof sp==='string'?(sp.split('|')[3]||'').split(':')[0]:'';if(!(sp&&typeof sp==='object'&&sp.hat)&&(hf===''||hf==='none'))want=true}
    if(want)L=xmHat(L);else if(mk){const o=L.filter(q=>!(q&&q[6]==='#xh'));for(const k of Object.keys(L))if(isNaN(k))o[k]=L[k];L=o}}}catch(e){console.error(e)}
  return d0.call(this,L,x,y,zo,white,fc)}}

/* ---------------- la slitta nel cielo ---------------- */
const XSLT={at:0,t0:-1,y:.16,dir:1};
{const d0=draw;draw=function(){d0.apply(this,arguments);try{xmSleigh()}catch(e){}}}
function xmSleigh(){if(!xmSnowZ()||OCC&&OCC.intro)return;const now=performance.now()/1000;if(!XSLT.at)XSLT.at=now+25;
  if(XSLT.t0<0){if(now<XSLT.at)return;XSLT.t0=now;XSLT.y=.08+Math.random()*.14;XSLT.dir=Math.random()<.5?1:-1}
  const k=(now-XSLT.t0)/11;if(k>1){XSLT.t0=-1;XSLT.at=now+70+Math.random()*80;return}
  const Wc=g.canvas.width/DPR,x=XSLT.dir>0?-160+k*(Wc+320):Wc+160-k*(Wc+320),y=H*XSLT.y+Math.sin(k*9)*8,s=XSLT.dir;
  g.save();g.setTransform(DPR,0,0,DPR,0,0);g.globalAlpha=.85;const c=NK>.3?'#1a1a28':'#3a2a2a';g.fillStyle=c;
  const K=Math.max(1.4,Math.min(2.2,Wc/800)),R=(a,b,w,h)=>g.fillRect(x+s*a*K-(s<0?w*K:0),y+b*K,w*K,h*K);
  // la slitta con Babbo Natale, poi quattro renne davanti, legate da una corda
  R(0,0,26,7);R(-2,7,30,2);R(4,-8,9,8);g.fillStyle='#c8202e';R(5,-12,7,5);g.fillStyle=c;R(14,-5,10,5);
  g.fillRect(Math.min(x+s*26*K,x+s*104*K),y+2*K,78*K,1);
  for(let i=0;i<4;i++){const ox=40+i*20,b=Math.sin(k*40+i)*1.5;R(ox,b,13,5);R(ox+11,-4+b,3,5);R(ox+12,-7+b,4,3);R(ox+1,5+b,2,4);R(ox+10,5+b,2,4);R(ox+12,-10+b,1,3);R(ox+14,-10+b,1,3)}
  g.fillStyle='#ffd84a';g.globalAlpha=.6+Math.sin(now*12)*.3;for(let i=0;i<4;i++)R(-8-i*9,4+Math.sin(now*6+i)*3,2,2);g.restore()}

/* ---------------- la musica di Natale ---------------- */
// 10.1.0: in dicembre i brani delle zone innevate, il menu e la notte diventano canzoni di Natale vere, arrangiate «da Natale»:
// sonagli sugli ottavi, campanelli e celesta, archi pizzicati, ottoni nei ritornelli. Sono melodie tradizionali di pubblico dominio
// (Jingle Bells di J. L. Pierpont, 1857; Deck the Halls, gallese; We Wish You a Merry Christmas, inglese; Joy to the World,
// L. Mason, 1839; God Rest Ye Merry, Gentlemen, inglese; Astro del ciel di F. X. Gruber, 1818), riscritte nella notazione dei brani
// di Voxelia (grado della scala : durata in sedicesimi). Gli altri brani del gioco restano com'erano.
const XM=o=>Object.assign({sng:1,dyn:1,xm:1,root:60,sc:'maj',echo:1,lv:.05},o);
// il menu: Deck the Halls e We Wish You a Merry Christmas (in 3/4 qui si allunga l'ultima nota: il brano è tutto in 4/4)
TRK.xm_menu=XM({bpm:138,ld:'bell',bs:'walk',bv:.08,cp:'strum',dr:'soft',dv:.7,form:'ICCEFWW',ld2:'str',lv2:.02,parts:{
  I:{ch:[0,3,4,0],lv:.07,cp:'pad',bs:'long',dr:'none',m:'7:2 9:2 11:2 9:2 7:4 4:4  10:2 12:2 14:2 12:2 10:8  11:2 13:2 15:2 13:2 11:4 8:4  7:8 r:8'},
  C:{ch:[0,0,4,0],ld:'flute',cp:'strum bell',m:'4:6 3:2 2:4 1:4  0:4 1:4 2:4 0:4  1:2 2:2 3:2 1:2 2:6 1:2  0:4 -1:4 0:8'},
  E:{ch:[4,0,4,4],ld:'fiddle',lv:.045,cp:'ens arp',m:'1:6 2:2 3:4 1:4  2:6 3:2 4:4 1:4  2:2 3#:2 4:4 5:2 6:2 7:4  6:4 5:4 4:8'},
  F:{ch:[0,0,3,0],ld:'flute',cp:'strum ens bell',dr:'folk',m:'4:6 3:2 2:4 1:4  0:4 1:4 2:4 0:4  5:2 5:2 5:2 5:2 4:6 3:2  2:4 1:4 0:8'},
  W:{ch:[0,3,1,4,2,5,4,0],ld:'bell',lv:.06,cp:'stab bell',dr:'folk',fill:1,m:'7:4 7:2 8:2 7:2 6:2 r:4  5:4 5:4 5:8  8:4 8:2 9:2 8:2 7:2 r:4  6:4 4:4 4:8  9:4 9:2 10:2 9:2 8:2 r:4  7:4 5:4 4:4 4:4  5:4 8:4 6:8  7:12 4:4'}}});
// Aldoria di giorno: Jingle Bells intera, strofa e ritornello
TRK.xm_town=XM({bpm:150,ld:'flute',bs:'walk',bv:.085,cp:'strum',dr:'soft',dv:.75,form:'SJSK',ld2:'str',lv2:.022,parts:{
  S:{ch:[0,0,0,3,1,4,4,0,0,0,0,3,1,4,4,4],cp:'strum arp',m:'4:4 9:4 8:4 7:4  4:12 4:2 4:2  4:4 9:4 8:4 7:4  5:16  5:4 10:4 9:4 8:4  6:16  11:4 11:4 10:4 8:4  9:16  4:4 9:4 8:4 7:4  4:12 4:2 4:2  4:4 9:4 8:4 7:4  5:12 5:4  5:4 10:4 9:4 8:4  11:4 11:4 11:4 11:4  12:4 11:4 10:4 8:4  7:8 11:8'},
  J:{ch:[0,0,0,0,3,0,1,4],ld:'bell',lv:.065,cp:'stab bell',dr:'folk',m:'9:4 9:4 9:8  9:4 9:4 9:8  9:4 11:4 7:6 8:2  9:16  10:4 10:4 10:6 10:2  10:4 9:4 9:4 9:2 9:2  9:4 8:4 8:4 9:4  8:8 11:8'},
  K:{ch:[0,0,0,0,3,0,4,0],ld:'bell',lv:.065,cp:'stab bell ens',dr:'folk',fill:1,m:'9:4 9:4 9:8  9:4 9:4 9:8  9:4 11:4 7:6 8:2  9:16  10:4 10:4 10:6 10:2  10:4 9:4 9:4 9:2 9:2  11:4 11:4 10:4 8:4  7:16'}}});
// le altre zone innevate: Joy to the World e We Wish You a Merry Christmas
TRK.xm_feste=XM({bpm:124,ld:'brass',lv:.04,bs:'pulse',bv:.075,cp:'ens',dr:'light',dv:.7,form:'GGWW',ld2:'bell',lv2:.03,parts:{
  G:{ch:[0,0,4,0,0,0,4,0],cp:'ens bell',m:'7:4 6:3 5:1 4:6 3:2  2:4 1:4 0:8  4:2 5:6 5:2 6:6  6:2 7:14  7:4 6:3 5:1 4:6 3:2  2:4 1:4 0:8  5:4 4:4 3:4 2:4  1:4 1:4 0:8'},
  W:{ch:[0,3,1,4,2,5,4,0],ld:'bell',lv:.06,cp:'strum bell',dr:'folk',m:'7:4 7:2 8:2 7:2 6:2 r:4  5:4 5:4 5:8  8:4 8:2 9:2 8:2 7:2 r:4  6:4 4:4 4:8  9:4 9:2 10:2 9:2 8:2 r:4  7:4 5:4 4:4 4:4  5:4 8:4 6:8  7:12 4:4'}}});
// i Picchi Gelidi: God Rest Ye Merry, Gentlemen, in minore, con i campanelli lenti
TRK.xm_gelo=XM({bpm:112,root:57,sc:'min',ld:'str',lv:.045,bs:'long',bv:.07,cp:'pad bell',dr:'none',form:'AAB',ld2:'bell',lv2:.025,parts:{
  A:{ch:[0,0,6,4],m:'0:4 0:4 4:4 4:4  3:4 2:4 1:4 0:4  -1:4 0:4 1:4 2:4  3:4 4:12'},
  B:{ch:[0,0,6,0],ld:'bell',lv:.06,m:'0:4 0:4 4:4 4:4  3:4 2:4 1:4 0:4  4:4 3:4 2:4 1:4  0:16'}}});
// la notte in città: Astro del ciel, con il coro e la celesta
TRK.xm_notte=XM({spb:12,bpm:62,ld:'choir',bs:'long',bv:.06,cp:'pad',dr:'none',form:'ABC',parts:{
  A:{ch:[0,0,4,0],m:'4:3 5:1 4:2 2:6  4:3 5:1 4:2 2:6  8:4 8:2 6:6  7:4 7:2 4:6'},
  B:{ch:[3,0,3,0],cp:'pad bell',m:'5:4 5:2 7:3 6:1 5:2  4:3 5:1 4:2 2:6  5:4 5:2 7:3 6:1 5:2  4:3 5:1 4:2 2:6'},
  C:{ch:[4,0,4,0],ld:'bell',lv:.07,cp:'pad ens',m:'8:4 8:2 10:3 8:1 6:2  7:6 9:6  7:3 4:1 2:2 4:3 3:1 1:2  0:12'}}});
const XMBASE={xm_menu:'menu',xm_notte:'notte',xm_town:'town',xm_feste:'',xm_gelo:'peaks'};
function xmTrack(n){if(!xmasOn())return n;if(n==='menu')return'xm_menu';if(n==='notte')return'xm_notte';
  // le musiche delle zone innevate (non quelle dei filmati o delle battaglie)
  if(Zk&&XSNOWZ.has(Zk)&&ZZ&&!ZZ.int&&n===(ZZ.mus||'town'))return n==='town'?'xm_town':n==='peaks'?'xm_gelo':'xm_feste';return n}
{const m0=music;music=function(n){return m0.call(this,xmTrack(n))}}
// i sonagli: solo nelle canzoni di Natale, sugli ottavi, più forti sui tempi; un colpo di campanello a metà battuta ogni due
{const s0=mstep;mstep=function(T,s,b,t0,dt,spb){s0(T,s,b,t0,dt,spb);if(!T.xm||!AU.ac)return;
  try{const v=T.sc==='min'?.5:1;if(s%2===0)nz(t0,.06,(s%4===0?.05:.026)*v,7600,'highpass');if(s%4===2)nz(t0+dt*.5,.04,.014*v,9000,'highpass');
    if(s===(spb===12?6:8)&&b%2===1)nz(t0,.25,.03*v,5000,'highpass')}catch(e){}}}

/* ---------------- i titoli: veterani e feste ---------------- */
// da quando questo browser gioca: la prima volta che si vede questo codice, o la data della versione più vecchia che ha visto
function xmSince(){let s=LS.get('voxelia_dal','');if(s)return s;let best=xmDay();
  try{const v=LS.get('voxelia_seen','');if(v){const MS=['January','February','March','April','May','June','July','August','September','October','November','December'];
      const m=new RegExp('^## '+v.replace(/\./g,'\\.')+' — .*\\((\\w+) (\\d+), (\\d{4})\\)','m').exec(CHANGELOG_MD);if(m){const d=xmDay(new Date(+m[3],MS.indexOf(m[1]),+m[2]));if(d<best)best=d}}}catch(e){}
  LS.set('voxelia_dal',best);return best}
function xmTitle(id,[it,en],quiet){const T=LS.get('voxelia_titoli',{});const nw=!T[id];if(nw){T[id]=[it,en];LS.set('voxelia_titoli',T)}
  if(!P||typeof titFix!=='function')return;const n=XL(it,en),own=titFix().own;if(own[id])return;
  if(quiet||!nw){own[id]=n;try{save()}catch(e){}}else titAdd(id,n)}
function xmTitles(){if(!started||!P||typeof titFix!=='function')return;
  // quelli già guadagnati con questo browser arrivano a ogni eroe, senza annunci
  const T=LS.get('voxelia_titoli',{});for(const id in T)xmTitle(id,T[id],1);
  // la prima 10.1.0 indossava da sola il primo titolo guadagnato: se il giocatore non ha mai scelto, si toglie
  {const C=titFix();if(!C.pk&&C.on&&T[C.on]){C.on='';try{save()}catch(e){}}}
  const now=new Date(),y=now.getFullYear(),mo=now.getMonth()+1,d=now.getDate(),since=xmSince(),y0=+since.slice(0,4);
  xmTitle('dal'+y0,['Eroe dal '+y0,'Hero since '+y0]);
  // Confronto locale MM-GG: per chi ha iniziato il 29 febbraio, negli anni comuni si festeggia il 1° marzo.
  const yrs=y-y0-(xmDay(now).slice(5)<since.slice(5)?1:0);
  for(let i=1;i<=yrs;i++)xmTitle('vet'+i,i===1?['Veterano · 1 anno','Veteran · 1 year']:['Veterano · '+i+' anni','Veteran · '+i+' years']);
  const f=xmF();
  if(mo===12){if(!f.y.includes(y)){f.y.push(y);LS.set('voxelia_feste',f)}xmTitle('xm'+y,['Natale '+y,'Christmas '+y]);
    if(d===24)xmTitle('vig'+y,['Vigilia di Natale '+y,'Christmas Eve '+y]);if(d===25)xmTitle('nat'+y,['Giorno di Natale '+y,'Christmas Day '+y]);
    if(d===26)xmTitle('ste'+y,['Santo Stefano '+y,'Boxing Day '+y]);if(d===31)xmTitle('sil'+y,['Notte di San Silvestro '+y,'New Year\'s Eve '+y])}
  if(mo===1&&d===1)xmTitle('cap'+y,['Capodanno '+y,'New Year\'s Day '+y]);
  if(mo===1&&d===6)xmTitle('bef'+y,['La Befana '+y,'Epiphany '+y]);
  if(f.y.length>=2)xmTitle('xmvet',['Veterano del Natale','Christmas veteran']);
  if(f.y.length>=5)xmTitle('xmvet5',['Leggenda del Natale','Christmas legend'])}
{const b0=begin;begin=function(){const r=b0.apply(this,arguments);setTimeout(()=>{try{xmTitles()}catch(e){console.error(e)}},2500);return r}}
setInterval(()=>{try{if(xmApplied!==xmasOn())xmRefresh();xmTitles()}catch(e){}},60000);
xmSince();
setTimeout(xmUI,0);document.addEventListener('DOMContentLoaded',xmUI);
