/* ================= 8.18: IL CIAMBELLANO DELL'OCCHIO — LA FASE SEGRETA, IL VERO FINALE E LA GAZZETTA =================
   Nella battaglia contro l'Abominio, all'inizio della fase 4, entrano il Ciambellano Orsino e cinque membri del Culto
   dell'Occhio. Quando i membri del culto cadono, Orsino si getta verso l'Abominio, che lo divora vivo. Dopo il cuore
   (fase 5) la battaglia non finisce: parte la FASE 6, segreta, contro il Ciambellano dell'Occhio (l'Abominio con
   l'aspetto di Orsino). Quando cade, del Ciambellano resta solo la veste.
   Lo stato della battaglia sta in OCC, come prima, e non si salva: morendo si ricomincia dalla fase 1. */
Object.assign(E,{
  cult_adepto:{n:T88('Adepto del culto','Cult Adept'),hp:240,at:16,xp:120,sp:2.2,r:1.2,cd:1.1,ag:40,np:1},
  cult_veggente:{n:T88('Veggente del culto','Cult Seer'),hp:200,at:15,xp:140,sp:1.4,r:5,cd:2,ag:40,np:1,rng:'#8a1020'},
  ciamb_occ:{n:T88('Orsino, il Ciambellano','Orsino, the Chamberlain'),hp:900,at:14,xp:400,sp:1.6,r:4.5,cd:1.8,ag:40,np:1,rng:'#d4af37'},
  abo_orsino:{n:T88('Il Ciambellano dell\'Occhio','The Chamberlain of the Eye'),hp:3600,at:28,xp:3000,sp:1.5,r:2.2,cd:1.6,ag:40,np:1,boss:1}});
{const set=(k,f)=>{try{const m=f();if(m)E[k].m=m}catch(x){console.warn('modello',k,x)}};
  set('cult_adepto',()=>mHum({s:1.05,sk:'#8a7a6a',tp:'#141014',lg:'#100c10',robe:'#141014',ey:'#ff3a3a',x:[...HT.hood('#1a1418'),...WP.sword('#5a5058')]}));
  set('cult_veggente',()=>mHum({s:1,sk:'#8a7a6a',tp:'#1a1014',lg:'#140c10',robe:'#1a1014',ey:'#ff3a3a',x:[...HT.hood('#2a1418'),...WP.staff('#8a1020')]}));
  set('ciamb_occ',()=>npcModel('ciambellano',{},{px:1,py:1}));
  set('abo_orsino',()=>ghostL(mHum({s:1.9,sk:'#6a2a3a',tp:'#3a0a2a',robe:'#2a0820',ey:'#ff2a2a',x:[...HT.hood('#4a1030'),...WP.staff('#ff3a3a')]}),.92,'#ff4a5a'))}
const ciN=()=>ents.filter(e=>e.k==='en'&&(e.t==='cult_adepto'||e.t==='cult_veggente')).length;
// fase 4: entrano il Ciambellano e il culto
{const p0=abPhase;abPhase=function(n){p0(n);try{const O=OCC;if(!O)return;
    if(n===4&&!O.ci){O.ci=1;const pos=[[6,18],[22,18],[9,21],[19,21],[14,22]];pos.forEach(([x,y],i)=>{const[u,v]=freeNear(x,y);abPart(i%2?'cult_veggente':'cult_adepto',u+.5,v+.5)});
      const[u,v]=freeNear(14,20);const c=abPart('ciamb_occ',u+.5,v+.5);c.shd=t+3;
      banner(T88('Il Culto dell\'Occhio','The Cult of the Eye'),T88('Il Ciambellano Orsino e i suoi incappucciati scendono nella stanza','Chamberlain Orsino and his hooded ones descend into the chamber'),'teschio');
      abSay(T88('Orsino: «Vent\'anni ad aspettare questa notte. Inginocchiati davanti all\'Occhio, eroe: lui ricorda tutto, anche te.»','Orsino: "Twenty years waiting for this night. Kneel before the Eye, hero: it remembers everything, you too."'),1800);if(cineOK())cineOn(c,1.2,2.2)}
    if(n===6){const[u,v]=freeNear(14,14);const b=abPart('abo_orsino',u+.5,v+.5);b.shd=t+2.5;O.o6={v:4,c:6,s:9};O.R=14;
      banner(T88('Il Ciambellano dell\'Occhio','The Chamberlain of the Eye'),T88('L\'Abominio si rialza con il volto di Orsino','The Abomination rises again with Orsino\'s face'),'teschio');
      abSay(T88('«Credevi di avermi vinto? Io sono tutti quelli che ho mangiato. E adesso sono anche lui.»','"Did you think you had beaten me? I am everyone I have devoured. And now I am him too."'),1600);if(cineOK())cineOn(b,1.15,2.4)}}catch(x){console.warn('Ciambellano',x)}}}
// il Ciambellano divorato: una scena nella battaglia (il filmato con lo stesso nome si rivede dal menu)
function ciambDevour(){const O=OCC,c=partAt('ciamb_occ')[0];if(!O||O.dev)return;O.dev=1;if(!c)return;slowmo(.3,1.8);growl();
  abSay(T88('Orsino: «No... no! Ti ho servito! Ti ho portato i nomi, le candele, i...»','Orsino: "No... no! I served you! I brought you the names, the candles, the..."'),200);
  abLater(1.6,()=>{const e=partAt('ciamb_occ')[0];if(e){if(cineOK()){sparks(e.px,e.py,40,['#5a0000','#1a0a0a','#d4af37'],90);pillar(e.px,e.py,'120,0,0',1.6,50)}ents.splice(ents.indexOf(e),1)}
    flash('#3a0000',.7,900);shake(1.4);scream();banner(T88('L\'Occhio ha fame','The Eye is hungry'),T88('L\'Abominio ha divorato il Ciambellano','The Abomination has devoured the Chamberlain'),'teschio');
    abSay(T88('Malakar: «L\'ha mangiato vivo... Attento, eroe: adesso ha anche la sua voce.»','Malakar: "It ate him alive... Careful, hero: now it has his voice too."'),1400)})}
// gli attacchi del Ciambellano dell'Occhio (fase 6): la voce (cerchi), le catene (linee), le anime del culto
function o6Tick(dt){const O=OCC,b=partAt('abo_orsino')[0];if(!b){if(O.t>1&&!O.win){O.win=2.4;O.shk=2;flash('#ffffff',.8,1500);growl();for(const e of ents.filter(x=>x.k==='en'))kill(e);ents=ents.filter(x=>x.k!=='mkghost');
      const[x,y]=freeNear(14,15);ents.push({k:'a1veste',n:T88('La veste del Ciambellano','The Chamberlain\'s robe'),px:x+.5,py:y+.5});a1Fix().veste=1}return}
  const A=abAt(),S=O.o6;
  if((S.v-=dt)<=0){S.v=3.4;for(let i=0;i<3;i++)abWarn(P.px+ri(-2,2),P.py+ri(-2,2),1.4,.9+i*.25,AB_D.slam*A);flt(b,T88('«Inginocchiati!»','"Kneel!"'),'#ff5a5a')}
  if((S.c-=dt)<=0){S.c=6.5;const a0=Math.atan2(P.py-b.py,P.px-b.px);for(let k=-1;k<=1;k++)abRay(b.px,b.py,a0+k*.5,10,1.1,.6,AB_D.gaze*A,.7,.04);flt(P,T88('Le catene!','The chains!'),'#d4af37')}
  if((S.s-=dt)<=0){S.s=10;if(ciN()<4)for(let i=0;i<2;i++){const[x,y]=freeNear((b.px|0)+ri(-3,3),(b.py|0)+ri(-3,3));const m=mk('cult_adepto',x,y);m.al=1;ents.push(m)}}}
{const o0=occTick;occTick=function(dt){try{const O=OCC;if(Zk==='occhio'&&O&&P&&!O.intro&&!O.win){
      if(O.ci&&!O.dev&&!ciN()&&O.ph>=4)ciambDevour();
      // dopo il cuore la battaglia non finisce: parte la fase segreta
      if(O.ph===5&&!partAt('abo_cuore').length&&O.t+dt>1&&!O.p6){O.p6=1;if(!O.dev){O.dev=1;const c=partAt('ciamb_occ')[0];if(c)ents.splice(ents.indexOf(c),1)}abPhase(6);return}
      if(O.ph===6){O.t+=dt;if(O.q&&O.q.length){const L=O.q;O.q=[];for(const j of L){j.t-=dt;if(j.t<=0){try{j.f()}catch(_){}}else O.q.push(j)}}o6Tick(dt);if(!O.win)return}}}catch(x){console.warn('Ciambellano',x)}return o0(dt)}}
// la veste: si legge
ITK.add('a1veste');
{const a0=act;act=function(e){if(e&&e.k==='a1veste'){PA={ti:T88('La veste del Ciambellano','The Chamberlain\'s robe'),tx:T88('Una veste viola, intera, senza un graffio. Dentro non c\'è niente: niente ossa, niente sangue. Sul colletto, ricamato in filo nero, un occhio aperto.\n\nNessuno saprà mai se Orsino è morto qui sotto, o se è stato lui a lasciarla.','A purple robe, whole, without a scratch. There is nothing inside: no bones, no blood. On the collar, embroidered in black thread, an open eye.\n\nNo one will ever know whether Orsino died down here, or whether he left it behind himself.')};pn('txt');return}return a0(e)}}
{const e0=ent;ent=function(e){if(e&&e.k==='a1veste'){drawL([[-.3,-.2,0,.6,.4,2,'#5a2a6a'],[-.2,-.12,2,.4,.24,1.5,'#6a3a7a'],[-.05,-.02,3.5,.1,.04,.6,'#1a0a0a',1.2]],e.px,e.py,0,0);return}return e0(e)}}
FILMS.ciamb_divorato={n:T88('Il Ciambellano dell\'Occhio','The Chamberlain of the Eye'),mus:'abominio',L:[
  {d:7,st:'culto',night:.9,tint:'rgba(60,0,0,.3)',cam:[[11,15,1.2],[11,13,1.5]],who:T88('Orsino, il Ciambellano','Orsino, the Chamberlain'),
    tx:T88('«Vent\'anni ad aspettare questa notte. Ti ho portato i nomi, le candele, i silenzi comprati. Adesso dammi quello che mi hai promesso.»','"Twenty years waiting for this night. I brought you the names, the candles, the bought silences. Now give me what you promised."'),
    act:[fA('ci',{n:'ciambellano',p:[11,12.5],f:'N'})]},
  {d:6,st:'culto',night:.95,tint:'rgba(90,0,0,.4)',cam:[[11,14,1.5],[11,12.5,1.9]],shake:lt=>lt>1.5&&lt<4?.3:0,
    tx:T88('L\'Occhio glielo dà. Lo prende tutto: il corpo, la voce, la faccia. Quando la nebbia si dirada, a guardarti c\'è il Ciambellano dell\'Occhio.','The Eye gives it to him. It takes all of him: the body, the voice, the face. When the fog clears, the Chamberlain of the Eye is looking at you.'),act:[]}]};
