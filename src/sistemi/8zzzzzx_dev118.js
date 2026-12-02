/* ================= 8.18: PANNELLO SVILUPPATORE — LA SCHEDA «📖 Atto I» =================
   Per provare tutto l'Atto I · Le voci di Aldoria: scegliere il passo, finirlo, aprire o chiudere i dungeon, far partire
   le apparizioni del culto, andare al Palazzo di Tolomino, cominciare la battaglia finale dalla fase segreta e leggere
   la Gazzetta. Vale come il resto del pannello: sul server serve la password admin. */
function dv_a1Steps(){const L=[];A1C.forEach((C,c)=>C.passi.forEach((T,p)=>L.push([L.length,C.id+' · '+(p+1)+' · '+(T.ob||T.ti)])));return L}
function dv_a1Set(s){const o=a1Fix();o.s=Math.max(0,s|0);o.kc=0;o.ch={};let n=0;for(const C of A1C){if(n+C.passi.length<=o.s)o.ch[C.id]=1;n+=C.passi.length}if(P.st<1)P.st=1;
  const c=a1Cur();if(c)for(let i=0;i<c.c;i++){const d=A1C[i].dg;if(SHARDS.includes(d)&&!P.sh.includes(d))P.sh.push(d)}if(P.sh.length>=6&&P.st===1)P.st=2;try{npcMarks();hud()}catch(_){}dvSay(T88('Atto I: passo {0}','Act I: step {0}').replace('{0}',o.s))}
function dv_a1Do(){const T=a1T();if(!T){dvSay(T88('Nessun passo in corso','No step in progress'));return}if(T.req&&!T.req()){const c=a1Cur(),d=c.c>0?A1C[c.c-1].dg:null;if(d&&SHARDS.includes(d)&&!P.sh.includes(d))P.sh.push(d);if(c.c===6)P.sh=SHARDS.slice();if(P.sh.length>=6&&P.st===1)P.st=2}
  a1Adv();try{cl()}catch(_){}devRender()}
function dv_a1Dg(on){const o=a1Fix();for(const C of A1C){if(on)o.ch[C.id]=1;else delete o.ch[C.id]}dvSay(on?T88('Tutti i dungeon aperti','All dungeons open'):T88('Tutti i dungeon chiusi','All dungeons closed'));devRender()}
function dv_a1Cu(id){const q=A1CU.find(c=>c.id===id);if(!q)return;delete a1Fix().cu[id];let n=0;for(const C of A1C){if(C.id===q.cap)break;n+=C.passi.length}const o=a1Fix();if(a1Cur()&&A1C[a1Cur().c].id!==q.cap)dv_a1Set(n);
  if(Zk.split('@')[0]!==q.z)load(q.z,Zk);if(!a1CuTime(q.quando)){const h=q.quando==='sera'?19:q.quando==='notte'?23:12;P.gt=Math.floor(gNow()/DAYM)*DAYM+h*60}a1CuSpawn();devRender()}
function dv_a1Tol(){devClose();P.vdug=1;irisGo(()=>load('tolomino','vecchia'))}
function dv_a1Fin(){devClose();P.te=1;P.key=1;DEV.god=1;load('occhio','culto');try{cl()}catch(_){}if(!OCC)return;OCC.intro=null;OCC.ci=1;OCC.dev=1;OCC.p6=1;for(const e of ents.filter(q=>q.k==='en'))ents.splice(ents.indexOf(e),1);abPhase(6)}
function dv_a1Body(){if(!started||!P)return dv3Need();const o=a1Fix(),c=a1Cur();
  let h=`<h4>📖 ${esc(T88('Atto I · Le voci di Aldoria','Act I · The Voices of Aldoria'))}</h4><p class="mu">${esc(c?A1C[c.c].ti+' · '+a1Obj():T88('Nessun passo in corso (serve la fase della storia 1 o più)','No step in progress (story phase 1 or more needed)'))}</p>
  <div class="dvr"><span>${esc(T88('Passo','Step'))}</span><select onchange="dv_a1Set(+this.value);devRender()">${dv_a1Steps().map(([i,n])=>`<option value="${i}"${o.s===i?' selected':''}>${esc(n)}</option>`).join('')}</select></div>
  <div class="dvr"><span>${esc(T88('Il passo in corso','The current step'))}</span><button onclick="dv_a1Do()">${esc(T88('Finisci il passo','Finish the step'))}</button></div>
  <div class="dvr"><span>${esc(T88('Dungeon','Dungeons'))}: ${A1C.map(C=>(o.ch[C.id]?'🔓':'🔒')+' '+esc((DG[C.dg]||{}).n||C.dg)).join(' · ')}</span><span><button onclick="dv_a1Dg(1)">${esc(T88('Apri tutti','Open all'))}</button><button onclick="dv_a1Dg(0)">${esc(T88('Chiudi tutti','Close all'))}</button></span></div>
  <h4>👁 ${esc(T88('Il Culto dell\'Occhio','The Cult of the Eye'))}</h4><div class="dvr"><span>${esc(T88('Apparizioni','Apparitions'))}</span><span>${A1CU.map(q=>`<button onclick="dv_a1Cu('${q.id}')">${o.cu[q.id]?'✔ ':''}${q.id} · ${esc(q.z)}</button>`).join('')}</span></div>
  <h4>🜂 ${esc(T88('Luoghi e finale','Places and ending'))}</h4>
  <div class="dvr"><span>${esc(T88('Il Palazzo di Tolomino','The Palace of Tolomino'))} (${tolN()}/${TOL1.length})</span><button onclick="dv_a1Tol()">${esc(T88('Vai','Go'))}</button></div>
  <div class="dvr"><span>${esc(T88('La battaglia finale','The final battle'))}</span><button onclick="dv_a1Fin()">${esc(T88('Dalla fase 6 (il Ciambellano dell\'Occhio)','From phase 6 (the Chamberlain of the Eye)'))}</button></div>
  <div class="dvr"><span>${esc(T88('La Gazzetta di Aldoria','The Aldoria Gazette'))}</span><button onclick="devClose();newsShow(true)">${esc(T88('Mostra','Show'))}</button></div>
  <div class="dvr"><span>${esc(T88('La sede della Gazzetta','The Gazette office'))} (${typeof GZ!=='undefined'?Object.keys(o.gz||{}).length+'/'+GZ.length:''})</span><button onclick="devClose();irisGo(()=>load('in_gazzetta','town'))">${esc(T88('Vai','Go'))}</button></div>`;
  return h}
{const b0=devBody;devBody=function(){if(DEV.tab==='a1')return dv_a1Body();return b0()}}
{const r0=devRender;devRender=function(){r0();const el=$('devp'),bar=el&&el.querySelector('.dvt');if(!bar||bar.querySelector('[data-dva1]'))return;const b=document.createElement('button');b.dataset.dva1='a1';b.textContent='📖 '+T88('Atto I','Act I');b.className=DEV.tab==='a1'?'on':'';b.onclick=()=>{DEV.tab='a1';devRender()};bar.appendChild(b)}}
