/* ================= 10.0: ATTO III · IL CRISTALLO PHOBES =================
   Alla fine dell'atto il potere del Viandante cerca l'eroe, e le sette gemme (le sei della Corona e la settima del
   Voxeliaverse) si fondono nel cristallo Phobes. Le gemme che il giocatore non ha (alcune si trovano in Tomorrow, nello
   Studio o nei Mondi della community) le completa il potere del Viandante: il finale non si blocca mai.
   Cosa dà, per sempre (P.a3.ph = {g: gemme tue, v: completate dal Viandante}):
   - l'abilità «Phobes» (tasto 5, o il pulsante 💠 nella barra e nella ruota): annienta i nemici vicini, ai boss toglie un
     pezzo di vita; si ricarica in 30 secondi;
   - +20% di vita e di danno;
   - il titolo «Portatore di Phobes».
   «Creare» è per il seguito: «Continua...». */
const A3PHR=6,A3PHCD=30;
function a3Gemme(){let n=0;try{n=cr80n()}catch(_){}try{if(cr7Has())n++}catch(_){}return Math.min(7,n)}
function a3Phobes(){const o=a3O();if(o.ph)return o.ph;const g=a3Gemme();o.ph={g,v:7-g,t:Date.now()};P.skl=P.skl||{};P.skl.phobes=1;
  try{titAdd('phobes',T88('Portatore di Phobes','Bearer of Phobes'))}catch(_){}try{recalc();P.hp=P.mx}catch(_){}save();return o.ph}
const a3Ph=()=>!!(P&&P.a3&&P.a3.ph);
// la vita e il danno
{const r0=recalc;recalc=function(){r0.apply(this,arguments);try{if(a3Ph()){P.mx=Math.round(P.mx*1.2);P.hp=Math.min(P.hp,P.mx)}}catch(_){}}}
{const r0=roll;roll=function(){const r=r0.apply(this,arguments);try{if(a3Ph()&&r&&r.d)r.d=Math.round(r.d*1.2)}catch(_){}return r}}
// l'abilità
function a3PhobesUsa(){if(!started||!P||P.hp<=0||!a3Ph())return;P.skc=P.skc||{};if((P.skc.phobes||0)>t){msg(T88('Phobes: pronto tra {0}s','Phobes: ready in {0}s').replace('{0}',Math.ceil(P.skc.phobes-t)));return}
  P.skc.phobes=t+A3PHCD;let n=0;for(const e of ents.slice()){if(e.k!=='en'||e.hp<=0)continue;if(Math.hypot(e.px-P.px,e.py-P.py)>A3PHR)continue;n++;
    try{if(e.boss)hurtE(e,Math.round(e.mx*.15),0,true);else hurtE(e,e.hp+9999,0,true)}catch(_){e.hp=0;kill(e)}}
  try{fx.push({k:'ring',x:P.px,y:P.py,r:A3PHR,t:.5});fx.push({k:'boom',x:P.px,y:P.py,r:A3PHR*.7,t:.4});shake(.8)}catch(_){}
  try{tone(70,.5,'sawtooth',.08);tone(880,.3,'sine',.04)}catch(_){}msg(n?T88('Phobes: il vuoto si chiude intorno a te.','Phobes: the void closes in around you.'):T88('Phobes: intorno a te non c\'è nessuno.','Phobes: there is nobody around you.'));try{hud()}catch(_){}}
addEventListener('keydown',e=>{try{if(e.key!=='5'||e.ctrlKey||e.metaKey||e.altKey||!started||!a3Ph())return;const tg=e.target;if(tg&&(tg.tagName==='INPUT'||tg.tagName==='TEXTAREA'))return;
  if(typeof PA!=='undefined'&&PA&&$('pn')&&$('pn').style.display!=='none')return;a3PhobesUsa()}catch(_){}});
// il pulsante nella barra (e quindi nella ruota)
{const s0=skBar;skBar=function(){s0.apply(this,arguments);try{let el=$('a3ph');if(!a3Ph()){if(el)el.remove();return}const bar=$('bar');if(!bar)return;
  if(!el){el=document.createElement('span');el.id='a3ph';bar.appendChild(el)}P.skc=P.skc||{};const r=Math.max(0,Math.ceil((P.skc.phobes||0)-t));
  const h=`<button onclick="a3PhobesUsa()" title="Phobes">💠<span> Phobes${r?' '+r+'s':''}</span> <kbd>5</kbd></button>`;if(el.__h!==h){el.__h=h;el.innerHTML=h}}catch(_){}}}
// tornati ad Aldoria dopo i titoli: l'annuncio, una volta
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{const o=P&&P.a3;if(o&&o.ph&&!o.ph.sh&&k==='town'&&a3Fin()){o.ph.sh=1;save();
  setTimeout(()=>{try{banner(T88('💠 Il cristallo Phobes','💠 The Phobes crystal'),o.ph.v?T88('Le gemme che mancavano le ha completate il potere del Viandante. Tasto 5: Phobes.','The missing gems were completed by the Wanderer\'s power. Key 5: Phobes.'):T88('Le sette gemme sono una sola. Tasto 5: Phobes.','The seven gems are one. Key 5: Phobes.'),'corona')}catch(_){}},1800)}}catch(_){}return r}}
// nel Diario
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{if(a3Ph()){const o=P.a3.ph;h+=`<p class="mu">💠 ${esc(T88('Il cristallo Phobes: {0} gemme tue, {1} completate dal potere del Viandante.','The Phobes crystal: {0} gems of yours, {1} completed by the Wanderer\'s power.').replace('{0}',o.g).replace('{1}',o.v))}</p>`}}catch(_){}return h}}
