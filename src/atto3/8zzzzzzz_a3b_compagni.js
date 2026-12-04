/* ================= 10.0: ATTO III · I COMPAGNI IN BATTAGLIA =================
   Nelle battaglie dell'atto (passi 'kill' e 'boss') chi è stato radunato combatte accanto all'eroe:
   Re Malakar (con il bastone: colpisce da lontano), Aldric (dopo la cella), Lia (dopo il tempio), Ugo (dopo la bottega)
   e fino a tre alleati, i boss risparmiati (con il loro aspetto). Se non ce ne sono, due soldati di Aldoria.
   Elara non combatte: tiene il castello per le famiglie (lo dice lei).
   I compagni seguono l'eroe, vanno contro il nemico più vicino e lo colpiscono; non hanno vita da perdere: cadono solo nei
   filmati scritti (Tommaso, Aldric, Ugo), e chi è caduto non torna. */
const A3COMP=[{id:'malakar_re',da:4,rng:4.2,c:'#c46bff'},{id:'aldric_p',da:5,rng:1.5},{id:'lia',da:7,rng:1.4},{id:'ugo',da:8,rng:1.4}];
function a3Squad(){if(!a3On())return[];const o=a3O(),L=[];
  for(const c of A3COMP){const dk=c.id==='malakar_re'?'':c.id==='aldric_p'?'aldric':c.id;if(o.s>c.da&&!(dk&&o.dead[dk]))L.push({id:c.id,rng:c.rng,c:c.c})}
  let al=[];try{al=stAllies().slice(0,3)}catch(_){}
  if(al.length)for(const d of al)L.push({id:'al:'+d,dg:d,rng:1.6});else{L.push({id:'guardia',rng:1.4});L.push({id:'guardia2',rng:1.4})}
  return L}
// mettere i compagni accanto all'eroe all'inizio di una battaglia
function a3Compagni(){ents=ents.filter(e=>!e.a3c);const T=a3T();if(!T||(T.t!=='kill'&&T.t!=='boss')||Zk!==T.z)return;
  a3Squad().forEach((c,i)=>{const p=a3Spot(P.px-1.5+(i%3)*1.5,P.py+1+(i/3|0))||a3Spot(P.px,P.py);if(!p)return;
    let e;if(c.dg){const b=E[DG[c.dg].boss];e={k:'npc',nid:'al48_'+c.dg,n:b.n,px:p[0],py:p[1],fl:0,m:b.m}}
    else{e=mkNpc(c.id,p[0]-.5,p[1]-.5,c.id.startsWith('guardia')?{n:T88('Soldato di Aldoria','Soldier of Aldoria')}:{});try{const m=npcModel(c.id,{},e);if(m)e.m=m}catch(_){}}
    Object.assign(e,{a3c:1,a3x:1,rng:c.rng,col:c.c,cdt:Math.random()*.6,path:[],slot:i});ents.push(e)})}
// passo dopo passo: inseguire, colpire, seguire l'eroe
const A3SP=2.7;
function a3Muovi(e,tx,ty,dt){const dx=tx-e.px,dy=ty-e.py,d=Math.hypot(dx,dy);if(d<.05)return false;const s=Math.min(d,A3SP*dt),nx=e.px+dx/d*s,ny=e.py+dy/d*s;
  const ok=(x,y)=>x>0&&y>0&&x<N&&y<N&&WK(M[y|0][x|0]);
  if(ok(nx,ny)){e.px=nx;e.py=ny}else if(ok(nx,e.py))e.px=nx;else if(ok(e.px,ny))e.py=ny;else return false;
  e.dx=dx;e.dy=dy;e.path=[1];e.nmv=t;return true}
function a3Colpo(e,q){const d=Math.round((26+(P.lv|0)*4)*(e.nid==='malakar_re'?1.3:1));q.hp-=d;try{flt(q,'-'+d,e.col||'#ffe0a0')}catch(_){}
  if(e.rng>2){try{fx.push({k:'ring',x:q.px,y:q.py,r:.7,t:.5})}catch(_){}}
  try{tone(e.rng>2?520:220,.05,e.rng>2?'sine':'square',.03)}catch(_){}
  if(q.hp<=0){q.hp=0;kill(q)}}
{const u0=upd;upd=function(dt){u0(dt);try{if(!started||!P||!a3On())return;const C=ents.filter(e=>e.a3c);if(!C.length)return;const EN=ents.filter(e=>e.k==='en'&&e.hp>0);
  for(const e of C){e.cdt=(e.cdt||0)-dt;let q=null,qd=9;for(const n of EN){const d=Math.hypot(n.px-e.px,n.py-e.py);if(d<qd){qd=d;q=n}}
    if(q){if(qd>e.rng){if(!a3Muovi(e,q.px,q.py,dt))e.path=[]}else{e.path=[];e.dx=q.px-e.px;e.dy=q.py-e.py;if(e.cdt<=0){e.cdt=e.rng>2?1.3:.9;a3Colpo(e,q)}}}
    else{const a=(e.slot||0)*1.1,tx=P.px+Math.cos(a)*1.8,ty=P.py+Math.sin(a)*1.8;if(Math.hypot(tx-e.px,ty-e.py)>1.2){if(!a3Muovi(e,tx,ty,dt))e.path=[]}else e.path=[]}}}catch(x){console.warn('Atto III',x)}}}
// ogni volta che il passo si prepara, i compagni entrano in campo
{const s0=a3Setup;a3Setup=function(){s0.apply(this,arguments);try{a3Compagni()}catch(x){console.warn('Atto III',x)}}}
// in battaglia non si apre il dialogo dei compagni: dicono una frase
const A3GRIDO={malakar_re:T88('«Resta vicino, Campione!»','"Stay close, Champion!"'),aldric_p:T88('«Per Aldoria! Per mio fratello!»','"For Aldoria! For my brother!"'),lia:T88('«Sono qui dietro di te!»','"I\'m right behind you!"'),ugo:T88('«Questi non pagano mai, eh?»','"This lot never pay, eh?"')};
{const a0=act;act=function(e){if(e&&e.a3c){msg(A3GRIDO[e.nid]||T88('«Avanti!»','"Forward!"'));return}return a0(e)}}
// i compagni in battaglia non mostrano il «!» delle domande
{const m0=npcMarks;npcMarks=function(){m0();try{for(const e of ents)if(e.a3c)e.qm=''}catch(_){}}}
