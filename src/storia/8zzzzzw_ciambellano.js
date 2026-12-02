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

/* ================= la Gazzetta di Aldoria =================
   Nel vero finale, subito dopo l'arresto di Aldric, la prima pagina del giornale della città: si legge a schermo, poi
   il finale continua. Si rilegge dal Diario (K): newsShow(true) non tocca la partita. */
const NEWS1={testata:T88('LA GAZZETTA DI ALDORIA','THE ALDORIA GAZETTE'),motto:T88('Dal 312 della Corona · un soldo','Since the year 312 of the Crown · one penny'),
  titolo:T88('ARRESTATO IL RE ALDRIC','KING ALDRIC ARRESTED'),
  occhiello:T88('All\'alba le guardie lo portano via dalla sala del trono. Il popolo in piazza: «Vogliamo la verità»','At dawn the guards take him from the throne room. The people in the square: "We want the truth"'),
  accuse:[T88('Aver fatto chiudere i cancelli di Aldoria Vecchia la notte della nebbia, con la gente ancora dentro','Having the gates of Old Aldoria shut on the night of the fog, with people still inside'),
    T88('La scomparsa di più di mille cittadini, segnati per vent\'anni come «non ritrovati»','The disappearance of more than a thousand citizens, listed for twenty years as "not found"'),
    T88('Aver nascosto al popolo ciò che dormiva sotto la città','Hiding from the people what slept beneath the city'),
    T88('Aver comprato il silenzio delle guardie e rinchiuso chi voleva parlare','Buying the guards\' silence and locking up those who wanted to speak'),
    T88('Aver incolpato il proprio fratello, il principe Malakar, per il suo stesso errore','Blaming his own brother, Prince Malakar, for his own mistake')],
  pezzi:[[T88('Il Ciambellano Orsino è sparito','Chamberlain Orsino has vanished'),T88('Nessuno lo vede dalla notte scorsa. Nei suoi appartamenti le guardie hanno trovato solo candele nere spente e un armadio vuoto. Chi ha notizie si presenti alla Caserma.','No one has seen him since last night. In his apartments the guards found only snuffed black candles and an empty wardrobe. Anyone with news should report to the Barracks.')],
    [T88('La Cripta di nuovo tranquilla','The Crypt is quiet again'),T88('Per la prima volta da anni la campana del cimitero non ha suonato a mezzanotte. La Sacerdotessa Lia invita tutti alla benedizione delle tombe, domenica.','For the first time in years the cemetery bell did not ring at midnight. Priestess Lia invites everyone to the blessing of the graves, on Sunday.')],
    [T88('Mercato: il pane cala, il pesce sale','Market: bread down, fish up'),T88('Con la strada di Elmwood di nuovo sicura il grano arriva ogni giorno: il pane cala di un soldo. Al porto il pesce è caro, ma la Pescivendola Nella giura che è il più fresco del regno.','With the Elmwood road safe again grain arrives every day: bread is down a penny. At the harbour fish is dear, but Fishmonger Nella swears it\'s the freshest in the kingdom.')],
    [T88('Il faro non si spegne più','The lighthouse no longer goes dark'),T88('Il Guardiano Anselmo ringrazia «l\'eroe senza paura del buio». Da una settimana la lanterna resta accesa tutta la notte.','Keeper Anselmo thanks "the hero who isn\'t afraid of the dark". For a week now the lantern has stayed lit all night.')],
    [T88('Livio è tornato a dormire','Livio sleeps again'),T88('Il figlio del Veterano Bruno, tornato dai Picchi, ha dormito per la prima volta dopo un mese. Il padre offre da bere a tutta la caserma.','Veteran Bruno\'s son, back from the Peaks, has slept for the first time in a month. His father is buying drinks for the whole barracks.')]],
  trafiletto:[T88('Candele nere nel Borgo','Black candles in the Borough'),T88('Stanotte, nel Borgo delle Ceneri, qualcuno ha acceso candele nere davanti a ogni porta. Nessuno ha visto chi. La Guardia invita a non toccarle.','Last night, in the Ash Borough, someone lit black candles in front of every door. No one saw who. The Guard advises not to touch them.')]};
function newsShow(rivedi,then){let el=$('a1news');if(!el){el=document.createElement('div');el.id='a1news';document.body.appendChild(el)}const N0=NEWS1,day=P?Math.floor(gNow()/DAYM)+1:1;
  el.innerHTML=`<div class="a1np"><header><h1>${esc(N0.testata)}</h1><small>${esc(N0.motto)} · ${esc(T88('Giorno {0}','Day {0}').replace('{0}',day))}</small></header>
    <article class="a1np-big"><h2>${esc(N0.titolo)}</h2><p><i>${esc(N0.occhiello)}</i></p><h4>${esc(T88('Le accuse','The charges'))}</h4><ul>${N0.accuse.map(a=>`<li>${esc(a)}</li>`).join('')}</ul></article>
    <div class="a1np-col">${N0.pezzi.map(([t2,x])=>`<article><h3>${esc(t2)}</h3><p>${esc(x)}</p></article>`).join('')}<article class="a1np-tr"><h3>${esc(N0.trafiletto[0])}</h3><p>${esc(N0.trafiletto[1])}</p></article></div>
    <button>${esc(rivedi?T88('Chiudi','Close'):T88('Continua','Continue'))}</button></div>`;
  el.hidden=false;if(P&&!rivedi){a1Fix().np=1;try{save()}catch(_){}}tone(330,.15,'triangle');
  el.querySelector('button').onclick=()=>{el.hidden=true;if(then)then()}}
// nel vero finale: la prima parte del filmato, la Gazzetta, poi il resto
FILMS.verofinale_a={n:FILMS.verofinale.n,mus:FILMS.verofinale.mus,L:FILMS.verofinale.L.slice(0,3)};
FILMS.verofinale_b={n:FILMS.verofinale.n,mus:FILMS.verofinale.mus,L:FILMS.verofinale.L.slice(3)};
{const c0=playCine;playCine=function(L,mus,cb){if(typeof ENDC!=='undefined'&&L===ENDC&&a1On()){filmPlay('verofinale_a',()=>newsShow(false,()=>filmPlay('verofinale_b',cb)));return}return c0(L,mus,cb)}}
// nel Diario (K): la Gazzetta, da rileggere
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{if(a1Fix().np)h+=`<h4>📰 ${esc(T88('La Gazzetta di Aldoria','The Aldoria Gazette'))}</h4><button onclick="newsShow(true)">${esc(T88('Leggi la prima pagina','Read the front page'))}</button>`}catch(_){}return h}}
(function(){const st=document.createElement('style');st.textContent=`#a1news{position:fixed;inset:0;z-index:70;display:flex;align-items:center;justify-content:center;background:#000c}#a1news[hidden]{display:none}
.a1np{width:min(860px,94vw);max-height:92vh;overflow:auto;background:#efe6cf;color:#1e1a14;font-family:Georgia,serif;padding:18px 26px;box-shadow:0 10px 50px #000}
.a1np header{text-align:center;border-bottom:3px double #1e1a14;margin-bottom:10px}.a1np h1{margin:0;font-size:38px;letter-spacing:3px}.a1np header small{font-style:italic}
.a1np-big h2{font-size:34px;text-align:center;margin:8px 0;letter-spacing:1px}.a1np-big ul{margin:4px 0 12px 20px}.a1np-big{border-bottom:1px solid #1e1a1466;margin-bottom:10px}
.a1np-col{columns:2 260px;column-gap:24px}.a1np-col article{break-inside:avoid;margin-bottom:10px}.a1np h3{margin:2px 0;font-size:17px}.a1np p{margin:2px 0;font-size:14px;line-height:1.45}
.a1np-tr{border:1px dashed #1e1a14;padding:4px 8px}.a1np button{display:block;margin:12px auto 0;background:#1e1a14;color:#efe6cf;border:0;padding:8px 22px;font:bold 15px Georgia,serif;cursor:pointer}`;document.head.appendChild(st)})();
// nella fase segreta il mostro resta con la testa abbassata (senza, si disegnerebbe con le braccia della fase 1)
{const o0=OCCph;OCCph=function(){return OCC&&OCC.ph===6?3:o0()}}
