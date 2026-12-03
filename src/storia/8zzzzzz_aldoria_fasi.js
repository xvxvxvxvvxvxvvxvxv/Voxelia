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
  E('scarico',1.05,67.5);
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
{const g0=genTown;genTown=function(){const sp=g0();try{if(typeof OW!=='undefined'&&OW&&OW.on)return sp;const f=alF();for(const e of alFiume(f))ents.push(e)}catch(e){console.warn('Aldoria fasi',e)}return sp}}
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
{const e0=ent;ent=function(e){if(!e||e.k!=='alv')return e0(e);const tp=e.t;let L=null;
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
  if(L&&tp!=='scarico'){const k=tp==='barca'?1:1.5;L=L.map(q=>{const r=[q[0]*k,q[1]*k,q[2]*4,q[3]*k,q[4]*k,q[5]*4,q[6]];if(q[7])r.push(q[7]);return r})}
  if(L)drawL(L.length>4?isoOrder(L,0):L,e.px,e.py,0,0)}}
