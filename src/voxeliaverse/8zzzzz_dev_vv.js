/* ================= 10.0.1: PANNELLO SVILUPPATORE — IL VOXELIAVERSE SUBITO =================
   Nella scheda «⚔ Eroe e storia», la riga 🌌 Il Voxeliaverse:
   - «Sblocca subito»: la settima gemma (nel menu, sulla Corona) e il libro A502 (le porte di fango della Riva si aprono),
     come dopo il vero finale; il vero finale stesso (P.te = 2) se non c'era;
   - «Vai alla Riva secca»: ci porta subito l'eroe.
   Senza toccare il resto della storia (Atto I, Atto II, gemme della Corona). */
function dv_vvSblocca(){if(!started||!P)return;if((P.te|0)<2)P.te=2;alO().lib=1;
  try{const o=cr80();o.cu9=Object.assign(o.cu9||{},{f7:1});LS.set(CRK80,o);cr7Sync()}catch(_){}
  try{save()}catch(_){}try{npcMarks();hud()}catch(_){}dvSay(T88('Voxeliaverse sbloccato: settima gemma sulla Corona e libro A502 trovato','Voxeliaverse unlocked: seventh gem on the Crown and book A502 found'));try{devRender()}catch(_){}}
function dv_vvVai(){if(!started||!P)return;if(!vvLibro()||!cr7Has())dv_vvSblocca();try{devClose()}catch(_){}const da=Zk;try{irisGo(()=>load('vvriva',da))}catch(_){load('vvriva',da)}}
{const b0=devBody;devBody=function(){const h=b0();try{if(DEV.tab!=='eroe'||!started||!P)return h;const ok=vvLibro()&&cr7Has();
  return h+`<h4>🌌 ${esc(T88('Il Voxeliaverse','The Voxeliaverse'))}</h4><div class="dvr"><span>${ok?'✔ '+esc(T88('Sbloccato','Unlocked')):esc(T88('Bloccato (servono la settima gemma e il libro A502)','Locked (needs the seventh gem and book A502)'))}</span><span><button onclick="dv_vvSblocca()"${ok?' disabled':''}>${esc(T88('Sblocca subito','Unlock now'))}</button><button onclick="dv_vvVai()">${esc(T88('Vai alla Riva secca','Go to the Dry Bank'))}</button></span></div>`}catch(_){return h}}}
