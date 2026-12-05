/* ================= 10.0: ATTO III · ALDORIA DOPO LA GUERRA =================
   Abbiamo vinto. Ma a che prezzo. Dopo la fine dell'atto (P.a3.fin):
   - in tutte le zone di Aldoria (città, quartieri, interni, castello) il cielo è triste e la città perde colore: un filtro
     grigio sopra il disegno (uFx), fuori da Aldoria i colori tornano;
   - il danno cresce verso il centro (a3Danno, secondo la distanza dalla fontana): al centro case in rovina, fuochi, terreno
     bruciato, macerie; lontano (i bordi, i Campi, il Porto) danni lievi ma visibili: fumo, case annerite, qualche bruciatura;
   - al posto della fontana il memoriale con i nomi dei caduti; Mamma Rosa e la gente di Aldoria parlano della guerra;
   - la bottega di Ugo resta aperta: la tiene Nina, la sua apprendista (vende le stesse cose);
   - il Viandante non c'è più in piazza (anche durante la guerra: è alla crepa, con un'altra forma).
   La città continua a funzionare: porte, negozi e missioni restano dove sono. */
const A3NOALD=new Set(['in_pal48','in_tem48','in_sir48','in_mar48','in_capanna','in_tenda','in_rifugio']);
const a3Ald=k=>typeof k==='string'&&(k==='town'||k==='nord'||k==='campi'||k==='porto'||((k.startsWith('in_')||k.startsWith('cas_'))&&!A3NOALD.has(k)));
const a3Grigio=()=>!!(started&&P&&((a3Fin()&&a3Ald(Zk))||Zk==='a3rovine'));
// quanto è grave il danno a una certa distanza dalla fontana (1 al centro, poco ma mai zero ai bordi)
const a3Danno=d=>Math.max(.1,Math.min(1,1-(d-8)/30));
// la distanza «da guerra» di una casella: in città dalla fontana, nei quartieri fuori città è sempre lontana
const a3Dist=(x,y)=>Zk==='town'?Math.hypot(x+.5-36,y+.5-36):34+((x*7+y*3)%5);
const a3Fuori=()=>a3Fin()&&(Zk==='town'||Zk==='nord'||Zk==='campi'||Zk==='porto');
/* ---- il cielo triste e i colori spenti ---- */
{const u0=uFx;uFx=function(){u0();try{if(a3Grigio()){const f=(cv.style.filter||'')+' saturate(.38) brightness(.9) sepia(.12) contrast(1.05)';cv.style.filter=f.trim();if(typeof D3!=='undefined'&&D3.cv)D3.cv.style.filter=f.trim()}}catch(_){}}}
/* ---- il terreno bruciato ---- */
{const f0=floor;floor=function(x,y,c,h){f0(x,y,c,h);try{const rv=Zk==='a3rovine';if((c!==0&&!(rv&&c===4))||!(a3Fuori()||rv)||(typeof A3RUB!=='undefined'&&A3RUB.has(y*N+x)))return;const d=rv?(c===4?.5:1.6):a3Danno(a3Dist(x,y)),r=a3H(x,y,11);
  // macchie di bruciato di grandezze diverse (non caselle intere tutte uguali)
  if(r<d*.55){const q=a3H(x,y,12),o=a3H(x,y,14)*.3;if(r<d*.18)box(x,y,-.02,1,1,.05,'#2e261e');else if(r<d*.38)box(x+o,y+q*.3,-.02,.7,.7,.05,'#3a3026');else box(x+.2+o,y+.2+q*.4,-.02,.4,.4,.05,'#433628');
    if(r<d*.1)box(x+.3,y+.4,0,.3,.2,.2,'#5a4a3a')}}catch(_){}}}
/* ---- le case: in rovina al centro, annerite più in là ---- */
const A3BD=new Map();
function a3Case(){A3BD.clear();if(!a3Fuori()||!TB)return;TB.forEach((b,i)=>{if(!b||b.w==null)return;const d=a3Danno(a3Dist(b.x+b.w/2-.5,b.y+b.h/2-.5)),r=a3H(b.x,b.y,13);
  if(Zk==='town'&&d>.55&&r<d*.62)A3BD.set(i,2);else if(r<d*.9)A3BD.set(i,1)})}
{const b0=bld;bld=function(x,y,h){try{const rv=Zk==='a3rovine';if((A3BD.size&&a3Fuori())||rv){const i=BM[y][x],k=rv?2:A3BD.get(i);if(k&&TB[i]){const b=TB[i],a=a3H(x,y,21);
  if(k===2){const e=Math.min(x-b.x,b.x+b.w-1-x,y-b.y,b.y+b.h-1-y);
    if(e===0){const hh=(b.ht||20)*(.2+a*.4)*(rv?.55:1);box(x,y,0,1,1,hh,b.wall||'#8a8a8a',.6+h*.1);if(a>.4)box(x+.2,y+.1,hh,.5,.6,2+a*4,b.wall||'#8a8a8a',.55)}else box(x,y,0,1,1,1.5,'#3a3028',.8);
    box(x+.1,y+.15,0,.7,.6,3+a*3,'#5a5048',.7);box(x+.05,y+.5,2+a*3,.9,.08,.8,'#2a1a10');if(a>.5)box(x+.3,y+.3,4,.08,.6,.8,'#2a1a10');if(a>.7)box(x+.15,y+.6,5,.5,.3,1.2,shx(b.roof||'#8a3a2a',.5));return}
  b0(x,y,h);const a0=g.globalAlpha;g.globalAlpha=a0*.38;box(x,y,0,1,1,(b.ht||20)*(.6+a*.5),'#000000');g.globalAlpha=a0;return}}}catch(_){}return b0(x,y,h)}}
/* ---- fuochi, macerie, fumo ---- */
function a3Rovine(){if(!a3Fuori())return;let nf=0,nm=0,ns=0;const MF=Zk==='town'?36:6,MM=Zk==='town'?50:10,MS=Zk==='town'?14:6;
  for(let y=1;y<N-1;y+=2)for(let x=1;x<N-1;x+=2){if(!WK(M[y][x])||(DEC[y]&&DEC[y][x])||(typeof A3RUB!=='undefined'&&A3RUB.has(y*N+x)))continue;const d=a3Danno(a3Dist(x,y)),r=a3H(x,y,17);
    if(ents.some(q=>(q.k==='po'||q.k==='npc')&&Math.abs(q.px-(x+.5))<1&&Math.abs(q.py-(y+.5))<1))continue;
    let kind=null;if(r<d*d*.1&&nf<MF){kind='fuoco';nf++}else if(r<d*.16&&nm<MM){kind='maceria';nm++}else if(r>.97&&ns<MS){kind='fumo';ns++}
    if(kind)ents.push({k:'a3d',a3x:1,kind,px:x+.5,py:y+.5})}
  // il fumo sopra le case annerite
  if(Zk!=='town'||1)for(const[i,k]of A3BD){if(ns>=MS+6)break;const b=TB[i];if(k===1&&a3H(b.x,b.y,19)<.4){ents.push({k:'a3d',a3x:1,kind:'fumo',px:b.x+b.w/2,py:b.y+b.h/2,hz:(b.ht||20)});ns++}}}
{const e0=ent;ent=function(e){if(!e||e.k!=='a3d'||e.kind!=='fumo')return e0(e);const L=[],z0=e.hz||2;for(let i=0;i<5;i++){const k=(t*.25+i*.2)%1;L.push([-.2-k*.3+Math.sin(t+i)*.1,-.2-k*.2,z0+k*40,.4+k*.6,.4+k*.6,3+k*3,k<.5?'#3a3634':'#55504c',.5])}drawL(L,e.px,e.py,0)}}
/* ---- il memoriale ---- */
const A3CADUTI=[[T88('Ugo','Ugo'),T88('il mercante. C\'era dal primo giorno, e fino all\'ultimo.','the merchant. He was there from the first day to the last.')],[T88('Aldric','Aldric'),T88('fratello del Re. Morì da fratello, non da re.','brother of the King. He died as a brother, not as a king.')],[T88('Tommaso','Tommaso'),T88('che voleva essere un eroe. Lo è stato.','who wanted to be a hero. He was one.')]];
function a3Memoriale(e){const tx=T88('Sulla pietra, incisi a mano:','On the stone, carved by hand:')+'\n\n'+A3CADUTI.map(([n,d])=>n+', '+d).join('\n\n')+'\n\n'+T88('E tutti quelli che qui non hanno un nome, ma che Aldoria non dimenticherà.','And all those who have no name here, but whom Aldoria will not forget.');
  PA={ti:T88('Il memoriale dei caduti','The memorial to the fallen'),sub:T88('Dove c\'era la fontana','Where the fountain was'),tx};pn('txt');tone(330,.2,'sine',.04)}
ITK.add('a3mem');
{const a0=act;act=function(e){if(e&&e.k==='a3mem'){a3Memoriale(e);return}return a0(e)}}
{const e0=ent;ent=function(e){if(!e||e.k!=='a3mem')return e0(e);const f=Math.sin(t*3)*.5+.5;
  const L=[[-.7,-.7,0,1.4,1.4,1.2,'#6a6458'],[-.55,-.55,1.2,1.1,1.1,1,'#7a7468'],[-.3,-.25,2.2,.6,.5,22,'#8a8478'],[-.34,-.29,24.2,.68,.58,1.6,'#6a6458'],
    [-.2,.26,8,.4,.02,.4,'#d4af37',1.2],[-.2,.26,11,.4,.02,.4,'#d4af37',1.2],[-.2,.26,14,.4,.02,.4,'#d4af37',1.2]];
  for(const[x,y]of[[-.6,.5],[.45,.5],[-.6,-.5],[.45,-.5]])L.push([x,y,1.2,.12,.12,1.6,'#f4f0e0'],[x+.03,y+.03,2.8,.06,.06,.6+f*.5,'#ffd060',1.9]);
  drawL(isoOrder(L,0),e.px,e.py,0)}}
/* ---- la bottega di Ugo, tenuta da Nina ---- */
Object.assign(NPCS,{ugo_app:{n:T88('Nina · La bottega di Ugo','Nina · Ugo\'s shop'),role:'shop',c:'#a8632f',hat:'#ffcc33',
  ln:[T88('Ugo mi ha insegnato tutto. Anche a fare credito a chi entra senza una moneta.','Ugo taught me everything. Even to give credit to anyone who walks in without a coin.'),T88('La bottega resta aperta. L\'ha chiesto lui.','The shop stays open. He asked for it.')]}});
Object.assign(NPS,{ugo_app:'b|bun:#5a3a1a|none|beret|vest:#a8632f,pouch|coinbag|shout|f'});
/* ---- chi c'è e chi non c'è più ---- */
{const s0=a3Setup;a3Setup=function(){let up=null;try{const u=ents.find(e=>e.k==='npc'&&e.nid==='ugo');if(u)up=[u.px,u.py]}catch(_){}
  s0.apply(this,arguments);try{if(!a3On())return;ents=ents.filter(e=>!(e.k==='dil48'&&(a3War()||a3Fin())));
    if(Zk==='town'&&a3Dead('ugo')&&!ents.some(e=>e.k==='npc'&&e.nid==='ugo_app')){const p=up||[48.5,31.5];const e=mkNpc('ugo_app',p[0]-.5,p[1]-.5);try{const m=npcModel('ugo_app',{},e);if(m)e.m=m}catch(_){}ents.push(e)}
    if(a3Fuori()){a3Case();a3Rovine();if(Zk==='town'&&!ents.some(e=>e.k==='a3mem'))ents.push({k:'a3mem',a3x:1,n:T88('Il memoriale dei caduti','The memorial to the fallen'),px:36.5,py:36.5})}else A3BD.clear()}catch(x){console.warn('Atto III',x)}}}
{const p0=stPlace;stPlace=function(){if(a3On()&&(a3War()||a3Fin())){ents=ents.filter(e=>e.k!=='dil48');return}return p0.apply(this,arguments)}}
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{if(!a3Fuori())A3BD.clear();uFx()}catch(_){}return r}}
/* ---- le parole dopo la guerra ---- */
const A3ROSA=[T88('Avevo detto a Tommaso di restare al castello. Gli eroi non restano mai a casa, mi ha risposto. L\'aveva sentito dire da te.','I told Tommaso to stay at the castle. Heroes never stay at home, he answered. He had heard you say it.'),
  T88('Tengo la spada di legno di Tommaso sul tavolo. Ogni tanto la sposto, perché sembri che qualcuno ci giochi ancora.','I keep Tommaso\'s wooden sword on the table. Every now and then I move it, so it looks as if someone still plays with it.')];
const A3VOCI=[T88('Abbiamo vinto. Allora perché nessuno festeggia?','We won. So why is nobody celebrating?'),T88('Mia sorella ha perso la casa. Dorme da noi. Dice che va bene così: almeno ha un posto dove dormire.','My sister lost her house. She sleeps at ours. She says it\'s fine: at least she has somewhere to sleep.'),
  T88('Ricostruiremo. Aldoria si è sempre rialzata. Ma stavolta ci vorrà tempo.','We will rebuild. Aldoria has always got back up. But this time it will take time.'),T88('Il cielo è diventato grigio il giorno della crepa, e non è più tornato azzurro.','The sky turned grey on the day of the crack, and it has never turned blue again.'),
  T88('Il vecchio Ugo mi dava sempre una mela in più. Adesso la bottega la tiene la ragazza. Brava, eh. Ma non è la stessa cosa.','Old Ugo always gave me an extra apple. Now the girl runs the shop. She\'s good, mind you. But it\'s not the same.'),T88('Hai visto il memoriale? Ci vado ogni mattina. Non so bene perché.','Have you seen the memorial? I go there every morning. I don\'t really know why.')];
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e||!a3On())return h;
  if(e.nid==='rosa'&&a3Dead('tommaso'))return a1Line(h,A3ROSA[(hs('rosa'+dayKey())%A3ROSA.length+A3ROSA.length)%A3ROSA.length]);
  if(a3Fin()&&a3Ald(Zk)&&!(NPCS[e.nid]&&NPCS[e.nid].qs)&&!['malakar_re','elara','lia','ugo_app','re','guardia','guardia2'].includes(e.nid)&&!e.a3c)h=a1Line(h,A3VOCI[(hs((e.nid||e.n||'')+dayKey())%A3VOCI.length+A3VOCI.length)%A3VOCI.length])}catch(x){console.warn('Atto III',x)}return h}}
// l'obiettivo, dopo la fine
{const s0=storyObj;storyObj=function(sh){try{if(a3On()&&a3Fin())return T88('Atto III concluso · Aldoria si rialza. Continua...','Act III complete · Aldoria gets back up. To be continued...')}catch(_){}return s0(sh)}}
