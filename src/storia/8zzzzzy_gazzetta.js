/* ================= 8.18.2: LA SEDE DELLA GAZZETTA DI ALDORIA =================
   L'edificio vuoto in basso a sinistra della città (4,55: una facciata senza porta) diventa la sede della Gazzetta di
   Aldoria, con l'insegna sopra la porta. Dentro: la redazione, la stamperia, gli archivi e Tito, il direttore. Sparsi tra
   scrivanie, scaffali e pile di carta ci sono i numeri vecchi del giornale (GZ): raccontano come è cresciuta Aldoria,
   i suoi miti e i suoi misteri, ognuno con un'immagine in stile giornale (gzImg: una piccola scena voxel disegnata a
   parte e stampata a retino, in inchiostro e carta). Letti tutti: un premio. Si rileggono dal Diario (K).
   La Gazzetta del vero finale (8zzzzzw_ciambellano.js) ha anche lei la sua immagine: Aldric in cella.
   Stato in P.a1x.gz (i numeri letti) e P.a1x.gzR (il premio). */

/* ---- le immagini in stile giornale ----
   Ogni scena: cam [x,y,zoom], fl = pavimento [x0,y0,w,h,colore], B = blocchi [x,y,z,w,d,h,colore], A = personaggi
   [id,x,y,direzione], sky = cielo (giorno o notte), fx = un disegno in più sopra la scena. */
const GZS={
  cella:{cam:[2.9,3.4,2.1],sky:'n',fl:[0,0,6,6,'#6a6a70'],B:[[0,0,0,6,.3,34,'#5a5a62'],[0,0,0,.3,6,34,'#55555c'],[1,.4,0,1.6,.9,4,'#6a5040'],[4.2,.5,0,.9,.6,2,'#4a4a50'],
      ...[...Array(11)].map((_,i)=>[.3+i*.55,5.3,0,.1,.1,30,'#2a2a30']),[.3,5.3,28,5.6,.12,2.4,'#2a2a30'],[.3,5.3,12,5.6,.12,1.6,'#2a2a30'],[2.2,.32,20,1.2,.1,6,'#8a8a90']],A:[['aldric_p',2.8,2.8,2]]},
  piazza:{cam:[4,4,1.2],sky:'d',fl:[0,0,9,9,'#9a9488'],B:[[3.2,3.2,0,2.6,2.6,4,'#8a8a90'],[3.9,3.9,4,1.2,1.2,10,'#7a7a82'],[0,0,0,3,2,24,'#c8b8a0'],[0,0,24,3,2,6,'#7a4a3a'],[6,0,0,3,2,20,'#d0c0a8'],[6,0,20,3,2,6,'#6a3a2a'],[0,6.5,0,2,2.5,18,'#b8a890']],A:[['araldo',5.8,5,1],['mercante',2.5,5.5,0]]},
  mulino:{cam:[3,3,1.25],sky:'d',fl:[0,0,7,7,'#7a8a5a'],B:[[2,2,0,3,3,48,'#d8d0c0'],[1.9,1.9,48,3.2,3.2,8,'#7a4a2a']],fx:(cx)=>{for(let k=0;k<4;k++){const a=.6+k*1.5708;for(let q=1;q<=6;q++)box(3.5+Math.cos(a)*q*.36,5.05,36+Math.sin(a)*q*8,.18,.06,6,'#e8e0d0')}}},
  faro:{cam:[3,3,1.15],sky:'n',fl:[0,0,7,7,'#5a5a50'],B:[...[...Array(7)].map((_,i)=>[2.3,2.3,i*8,2.4,2.4,8,i%2?'#d8d0c8':'#7a3a3a']),[2.1,2.1,56,2.8,2.8,4,'#3a3a40'],[2.6,2.6,60,1.8,1.8,8,'#f0e090'],[2.4,2.4,68,2.2,2.2,4,'#5a2a2a']],
    fx:()=>{g.fillStyle='rgba(255,250,210,.5)';g.beginPath();g.moveTo(PX(3.5,3.5),PY(3.5,3.5,64));g.lineTo(PX(9,1),PY(9,1,70));g.lineTo(PX(9,3),PY(9,3,56));g.fill()}},
  libri:{cam:[3,3,1.6],sky:'i',fl:[0,0,6,6,'#7a6248'],B:[[0,0,0,6,.6,30,'#5a3a24'],...[...Array(5)].flatMap((_,r)=>[...Array(10)].map((_,i)=>[.2+i*.56,.55,2+r*5.6,.42,.08,4.4,['#7a2a2a','#2a4a6a','#4a6a3a','#8a6a2a'][(i+r)%4]])),[1.8,2.6,0,2.4,1.4,8,'#6a4a30'],[2.4,2.9,8,.8,.6,1.2,'#e8dcc0'],[.2,0,24,.6,.6,8,'#3a2a1a']],A:[['saggio',4.3,3.6,3]]},
  stelle:{cam:[4,4,1],sky:'s',fl:[0,0,9,9,'#3a3a3a'],B:[],A:[['astronomo',4,5,0]],
    fx:()=>{g.save();g.setTransform(1,0,0,1,0,0);const W2=g.canvas.width,H2=g.canvas.height;g.fillStyle='#fff';for(let i=0;i<70;i++)g.fillRect((i*97.3)%W2,(i*53.7)%(H2*.55),2,2);
      g.strokeStyle='#fff';g.lineWidth=2;g.beginPath();g.ellipse(W2*.5,H2*.22,W2*.16,H2*.09,0,0,6.283);g.stroke();g.beginPath();g.arc(W2*.5,H2*.22,H2*.055,0,6.283);g.fill();g.restore()}},
  macchina:{cam:[3,3,1.45],sky:'d',fl:[0,0,7,7,'#8a8478'],B:[[1.8,1.8,0,3.4,3.4,10,'#6a6a70'],[2.3,2.3,10,2.4,2.4,12,'#7a7a82'],[3,3,22,1,1,14,'#5a4a3a'],[1.4,3,0,.3,.3,26,'#5a4a3a'],[1.4,3,26,2,.3,.3*10,'#5a4a3a']],A:[['ettore',5.6,4.6,1]],
    fx:()=>{for(const[cx,cz,r]of[[3.5,30,.9],[2.4,16,.6],[4.6,14,.5]])for(let k=0;k<10;k++){const a=k/10*6.283;box(cx+Math.cos(a)*r-.07,5.25,cz+Math.sin(a)*r*9-1,.14,.06,2.5,'#4a3a2a')}}},
  palazzo:{cam:[4,4,1.05],sky:'n',fl:[0,0,10,10,'#6a6a60'],B:[[1,1,0,8,6,40,'#7a767e'],[.9,.9,40,8.2,3,4,'#3a3640'],[1,4.2,30,8,2.8,2,'#4a4650'],[7,1.6,40,1.5,1.5,10,'#6a6670'],[2,7,0,1,1,5,'#5a5860'],[6,7.4,0,1.3,.9,4,'#5a5860']],fx:()=>{for(let i=0;i<4;i++)box(1.6+i*1.8,6.97,14,.6,.06,9,'#111')}},
  corona:{cam:[2,2,2.2],sky:'d',fl:[0,0,4,4,'#8a6a4a'],B:[[1,1,0,2,2,10,'#6a4a30'],[1.2,1.2,10,1.6,1.6,1.5,'#7a2a3a']],fx:()=>{const c=['#ffffff','#bbbbbb','#888888'];for(let k=0;k<6;k++){const a=k/6*6.283;box(2+Math.cos(a)*.5-.08,2+Math.sin(a)*.5-.08,12,.16,.16,4+(k%2)*2,c[k%3])}box(1.45,1.45,11.5,1.1,1.1,1.6,'#c8a040')}},
  castello:{cam:[4,4,1],sky:'d',fl:[0,0,10,10,'#8a8a80'],B:[[1,1,0,8,5,34,'#d8d0c0'],[1,1,34,8,5,4,'#c8c0b0'],...[0,1,2,3].map(i=>[i<2?.6:7.6,i%2?.6:4.6,0,1.8,1.8,52,'#c8c0b0']),[4.2,5.95,0,1.6,.1,14,'#3a2a1a'],[4.8,1,38,.1,.1,16,'#3a3a3a'],[4.9,1,48,1.2,.08,5,'#8a2a2a']],A:[['re',5,7.2,0],['guardia',3.6,7,0],['guardia2',6.4,7,0]]},
  mago:{cam:[3,3,1.7],sky:'n',fl:[0,0,6,6,'#5a5468'],B:[[0,0,0,6,.5,30,'#4a4458'],[1.6,1.2,0,2.8,1.4,9,'#5a3a2a'],[2,1.4,9,.7,.5,1,'#e8dcc0'],[3.4,1.5,9,.3,.3,3,'#f0d080']],A:[['malakar_p',3,3.4,0]]},
  fiamme:{cam:[4,4,1.05],sky:'n',fl:[0,0,10,10,'#4a4640'],B:[[0,0,0,3,3,20,'#8a7a6a'],[0,0,20,3,3,5,'#4a2a2a'],[4,.5,0,2.5,3,24,'#7a6a5a'],[7,0,0,3,2.5,16,'#8a7a6a'],[0,7,0,10,.6,26,'#6a6a70']],
    fx:()=>{for(const[x,y,z]of[[1.5,1.5,25],[5.2,2,24],[8.4,1.2,16]])for(let k=0;k<5;k++)box(x-.4+k*.2,y,z+((k*7)%5)*3,.18,.18,10+((k*13)%7)*2,k%2?'#ffffff':'#cccccc',1.6)}},
  cubi:{cam:[4,4,1],sky:'s',fl:[2,2,5,5,'#5a5a5a'],B:[[3,3,0,3,3,18,'#7a7a7a']],fx:()=>{for(let i=0;i<26;i++){const x=1+((i*37)%70)/10,y=1+((i*53)%70)/10,z=24+((i*29)%60);box(x,y,z,.5,.5,5,i%3?'#9a9a9a':'#cfcfcf')}}},
  candele:{cam:[2.5,2.5,2],sky:'n',fl:[0,0,5,5,'#5a4a3a'],B:[[0,0,0,5,.3,24,'#6a5a4a'],[1,.31,0,1.6,.05,18,'#3a2a1a'],...[[1.2,2],[2.3,1.6],[3.4,2.4],[1.8,3.2],[3,3.4]].flatMap(([x,y])=>[[x,y,0,.22,.22,4,'#1a1a1a'],[x+.06,y+.06,4,.1,.1,1.6,'#ffffff',1.7]])]},
  campana:{cam:[3,3,1.3],sky:'n',fl:[0,0,7,7,'#5a5a4a'],B:[[2.4,2.4,0,2.2,2.2,30,'#8a8478'],[2.2,2.2,30,2.6,2.6,3,'#5a5048'],[3,3,33,1,1,6,'#6a6050'],...[[1,5],[2,5.6],[5,5],[5.8,4]].map(([x,y])=>[x,y,0,.5,.25,5,'#7a7a7a'])],A:[['lia',3.5,5.8,0]]},
  carri:{cam:[4,4,1.1],sky:'d',fl:[0,0,9,9,'#6a7a4a'],B:[[2,3,2,3,1.6,6,'#7a5a3a'],[2,3,8,3,1.6,1,'#6a4a2a'],[2.2,2.9,0,.6,.15,3,'#3a2a1a'],[4.2,2.9,0,.6,.15,3,'#3a2a1a'],[2.2,4.55,0,.6,.15,3,'#3a2a1a'],[4.2,4.55,0,.6,.15,3,'#3a2a1a'],...[[7,1],[8,3],[7.5,6],[1,7]].map(([x,y])=>[x,y,0,1,1,22,'#3a5a2a'])],A:[['marcus',5.6,6,1]]}};
const GZI={};
function gzImg(k){if(GZI[k])return GZI[k];const S=GZS[k];if(!S)return'';const Wc=360,Hc=210,c=document.createElement('canvas');c.width=Wc;c.height=Hc;const x=c.getContext('2d');
  const sky=S.sky==='n'?['#2a2a3a','#4a4a5a']:S.sky==='s'?['#24242e','#4a4a58']:S.sky==='i'?['#3a3030','#5a4a40']:['#c8d0d8','#e8e0d0'];const gr=x.createLinearGradient(0,0,0,Hc);gr.addColorStop(0,sky[0]);gr.addColorStop(1,sky[1]);x.fillStyle=gr;x.fillRect(0,0,Wc,Hc);
  const g0=g,t0=t,pa=PA,pm=PM;g=x;t=4;try{const[cx,cy,z]=S.cam,k2=z*.8;x.setTransform(k2,0,0,k2,Wc/2-PX(cx,cy)*k2,Hc*.6-PY(cx,cy,12)*k2);
    if(S.fl){const[x0,y0,w,h,col]=S.fl;for(let yy=y0;yy<y0+h;yy++)for(let xx=x0;xx<x0+w;xx++)box(xx,yy,-2,1,1,2,col,(xx+yy)%2?.94:1)}
    for(const b of S.B.slice().sort((a,b2)=>(a[0]+a[1])-(b2[0]+b2[1])))box(...b);
    PA=null;PM=0;for(const[id,ax,ay,fc]of(S.A||[])){try{const e=mkNpc(id,ax|0,ay|0);let L=e.m;if(!L)continue;if(L.rg&&L.g)L=npcPose(L,e);if(L.rg||L.hm)drawHero(L,ax,ay,0,0,fc||0);else drawL(L,ax,ay,0)}catch(_){}}
    if(S.fx)S.fx(c)}catch(err){console.warn('gazzetta, immagine',k,err)}finally{g=g0;t=t0;PA=pa;PM=pm;x.setTransform(1,0,0,1,0,0)}
  // la stampa: grigio, contrasto, retino 4×4 in due inchiostri (nero di stampa e carta)
  const im=x.getImageData(0,0,Wc,Hc),d=im.data,BY=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
  for(let yy=0;yy<Hc;yy++)for(let xx=0;xx<Wc;xx++){const i=(yy*Wc+xx)*4;let l=(d[i]*.3+d[i+1]*.59+d[i+2]*.11)/255;l=Math.min(1,Math.max(0,(l-.5)*1.35+.55));
    const ink=l<(BY[(yy&3)*4+(xx&3)]+.5)/16;d[i]=ink?40:233;d[i+1]=ink?32:221;d[i+2]=ink?24:194}
  x.putImageData(im,0,0);x.strokeStyle='#2a2018';x.lineWidth=3;x.strokeRect(1.5,1.5,Wc-3,Hc-3);return GZI[k]=c.toDataURL('image/png')}

/* ---- la pagina di giornale (anche quella del vero finale) ---- */
function newsRender(N0,rivedi,then,sub){let el=$('a1news');if(!el){el=document.createElement('div');el.id='a1news';document.body.appendChild(el)}
  const img=N0.img?`<figure><img src="${gzImg(N0.img)}" alt=""><figcaption>${esc(N0.didasc||'')}</figcaption></figure>`:'';
  el.innerHTML=`<div class="a1np"><header><h1>${esc(N0.testata||NEWS1.testata)}</h1><small>${esc(sub||NEWS1.motto)}</small></header>
    <article class="a1np-big"><h2>${esc(N0.titolo)}</h2>${img}<p><i>${esc(N0.occhiello||'')}</i></p>${N0.accuse?`<h4>${esc(T88('Le accuse','The charges'))}</h4><ul>${N0.accuse.map(a=>`<li>${esc(a)}</li>`).join('')}</ul>`:''}${N0.corpo?`<p>${esc(N0.corpo)}</p>`:''}</article>
    <div class="a1np-col">${(N0.pezzi||[]).map(([t2,x2])=>`<article><h3>${esc(t2)}</h3><p>${esc(x2)}</p></article>`).join('')}${N0.trafiletto?`<article class="a1np-tr"><h3>${esc(N0.trafiletto[0])}</h3><p>${esc(N0.trafiletto[1])}</p></article>`:''}</div>
    <button>${esc(rivedi?T88('Chiudi','Close'):T88('Continua','Continue'))}</button></div>`;
  el.hidden=false;tone(330,.15,'triangle');el.querySelector('button').onclick=()=>{el.hidden=true;if(then)then()}}
NEWS1.img='cella';NEWS1.didasc=T88('Il Re deposto nella sua cella, sotto il castello. Foto della Gazzetta.','The deposed King in his cell, beneath the castle. Gazette photo.');
newsShow=function(rivedi,then){const day=P?Math.floor(gNow()/DAYM)+1:1;newsRender(NEWS1,rivedi,then,NEWS1.motto+' · '+T88('Giorno {0}','Day {0}').replace('{0}',day));if(P&&!rivedi){a1Fix().np=1;try{save()}catch(_){}}};
(function(){const st=document.createElement('style');st.textContent=`.a1np figure{margin:8px auto 6px;text-align:center}.a1np figure img{width:min(100%,520px);image-rendering:pixelated;border:1px solid #1e1a14}.a1np figcaption{font-size:12px;font-style:italic;margin-top:2px}
.a1np-col figure img{width:100%}`;document.head.appendChild(st)})();

/* ---- i numeri vecchi della Gazzetta ---- */
const GZA=n=>T88('Anno {0} della Corona','Year {0} of the Crown').replace('{0}',n);
const GZ=[
  {id:'g312',anno:312,img:'piazza',titolo:T88('NASCE LA GAZZETTA DI ALDORIA','THE ALDORIA GAZETTE IS BORN'),occhiello:T88('Un soldo per sapere tutto quello che succede in città, dal mercato al castello','One penny to know everything that happens in town, from the market to the castle'),
    pezzi:[[T88('Il mercato coperto','The covered market'),T88('Finiti i lavori in piazza: sotto le tende ora si vende anche con la pioggia. I fornai protestano: «Il pane si bagna lo stesso».','Work in the square is finished: under the awnings people can now sell even in the rain. The bakers protest: "The bread still gets wet".')],[T88('Nota della redazione','A note from the editors'),T88('Scriveremo solo la verità. Se il Re non sarà d\'accordo, scriveremo anche questo.','We will write only the truth. If the King disagrees, we will write that too.')]]},
  {id:'g418',anno:418,img:'mulino',titolo:T88('IL GRANDE MULINO DEI CAMPI','THE GREAT MILL OF THE FIELDS'),occhiello:T88('Sessanta braccia di pietra e quattro pale: il più alto mulino del regno macina da oggi per tutta Aldoria','Sixty arms of stone and four sails: the tallest mill in the kingdom grinds for all of Aldoria from today'),
    pezzi:[[T88('Il prezzo del pane','The price of bread'),T88('Il Consiglio promette pane a metà prezzo per tutto l\'inverno. La Gazzetta controllerà.','The Council promises half-price bread all winter. The Gazette will check.')],[T88('Un mugnaio giura','A miller swears'),T88('Scavando le fondamenta abbiamo trovato una scala che scendeva. L\'abbiamo murata.','Digging the foundations we found a staircase going down. We walled it up.')]]},
  {id:'g503',anno:503,img:'faro',titolo:T88('ACCESO IL FARO DEL PORTO','THE HARBOUR LIGHTHOUSE IS LIT'),occhiello:T88('Centoventi gradini e una lanterna che si vede da tre leghe: le navi non si perderanno più sugli scogli','A hundred and twenty steps and a lantern seen from three leagues: ships will no longer be lost on the rocks'),
    pezzi:[[T88('Il primo guardiano','The first keeper'),T88('Si chiama Anselmo, come suo padre. Dice che il mare di notte parla, e che lui risponde.','His name is Anselmo, like his father. He says the sea speaks at night, and that he answers.')],[T88('Navi da Thalassa','Ships from Thalassa'),T88('Per la prima volta attracca una nave con le vele verdi. Portano giada e storie su un serpente piumato.','For the first time a ship with green sails docks. They bring jade and stories of a feathered serpent.')]]},
  {id:'g611',anno:611,img:'libri',titolo:T88('APRE LA BIBLIOTECA ARCANA','THE ARCANE LIBRARY OPENS'),occhiello:T88('Diecimila volumi per chiunque sappia leggere. Una sola stanza resterà chiusa a chiave','Ten thousand volumes for anyone who can read. Only one room will stay locked'),
    pezzi:[[T88('La stanza chiusa','The locked room'),T88('Il bibliotecario non dice cosa contiene. «Libri che leggono chi li legge», si limita a rispondere.','The librarian won\'t say what it holds. "Books that read whoever reads them," is all he answers.')],[T88('Furto di candele','Candle theft'),T88('Dalla bottega del fabbricante di candele sparisce tutta la cera nera. Nessuno sapeva che ne facesse.','All the black wax has vanished from the candlemaker\'s shop. No one knew he made any.')]]},
  {id:'g777',anno:777,img:'stelle',titolo:T88('UN OCCHIO NEL CIELO','AN EYE IN THE SKY'),occhiello:T88('Gli astronomi vedono sorgere una costellazione mai vista: ha la forma di un occhio aperto','Astronomers see a constellation never seen before rise: it has the shape of an open eye'),
    pezzi:[[T88('Tornerà?','Will it return?'),T88('All\'Osservatorio dicono che è già successo, cent\'anni fa e cent\'anni prima ancora. Nessuno se lo ricordava.','At the Observatory they say it has happened before, a hundred years ago and a hundred years before that. No one remembered.')],[T88('Notte insonne','A sleepless night'),T88('Ad Aldoria Vecchia i cani hanno abbaiato verso le cantine fino all\'alba.','In Old Aldoria the dogs barked at the cellars until dawn.')]]},
  {id:'g820',anno:820,img:'macchina',titolo:T88('LA MACCHINA CHE PENSA','THE THINKING MACHINE'),occhiello:T88('Tolomino, l\'inventore di Aldoria Vecchia, mostra in piazza un ingranaggio che gira da solo e ricorda le ultime tre ore','Tolomino, the inventor of Old Aldoria, shows in the square a gear that turns by itself and remembers the last three hours'),
    pezzi:[[T88('Magia o scienza?','Magic or science?'),T88('«Tutte e due» risponde lui. «Si chiama tecnologia eldoriana.» Eldoriana di dove? Non lo dice.','"Both," he answers. "It\'s called Eldorian technology." Eldorian from where? He won\'t say.')],[T88('I preti preoccupati','Worried priests'),T88('Il Tempio della Luce chiede al Consiglio di vietare «le macchine che pensano». Il Consiglio rimanda.','The Temple of the Light asks the Council to ban "machines that think". The Council postpones.')]]},
  {id:'g836',anno:836,img:'palazzo',titolo:T88('SCOMPARSO TOLOMINO','TOLOMINO HAS VANISHED'),occhiello:T88('Il suo palazzo è chiuso da una settimana. Dentro, dicono i vicini, le macchine girano ancora','His palace has been shut for a week. Inside, the neighbours say, the machines are still turning'),
    pezzi:[[T88('Visite di notte','Night visits'),T88('Una lavandaia giura di aver visto uomini incappucciati entrare dal portone, con candele nere in mano.','A washerwoman swears she saw hooded men enter through the gate, black candles in hand.')],[T88('Un ultimo biglietto','A last note'),T88('Sul portone qualcuno ha inchiodato un foglio: «Non entrate nel portale». Il foglio è sparito il giorno dopo.','Someone nailed a sheet to the gate: "Do not enter the portal". The sheet was gone the next day.')]]},
  {id:'g877',anno:877,img:'corona',titolo:T88('LA LEGGENDA DEI FONDATORI','THE LEGEND OF THE FOUNDERS'),occhiello:T88('Un mercante trova tra le sabbie di Khem una moneta con sei gemme incise: la stessa corona del nostro Re','A merchant finds among the sands of Khem a coin engraved with six gems: the very crown of our King'),
    pezzi:[[T88('Chi erano?','Who were they?'),T88('I vecchi dicono che i Fondatori fecero la Corona e poi si fecero la guerra. Le città dei vinti sono sotto la sabbia. Quelle dei vincitori... nessuno lo sa.','The elders say the Founders made the Crown and then made war on each other. The cities of the defeated lie beneath the sand. Those of the victors... no one knows.')],[T88('La settima','The seventh'),T88('Sulla moneta c\'è un settimo foro, vuoto. Il mercante l\'ha venduta il giorno stesso: «Mi guardava».','The coin has a seventh hole, empty. The merchant sold it the same day: "It was looking at me".')]]},
  {id:'g968',anno:968,img:'campana',titolo:T88('LA CAMPANA SENZA CAMPANARO','THE BELL WITHOUT A BELL-RINGER'),occhiello:T88('Per tre notti la campana del cimitero suona da sola a mezzanotte. Il campanaro è morto da un anno','For three nights the cemetery bell rings by itself at midnight. The bell-ringer died a year ago'),
    pezzi:[[T88('La Sacerdotessa','The Priestess'),T88('«Le campane chiamano i nomi di chi è sepolto» dice. «Qualcuno, laggiù, non vuole essere dimenticato.»','"The bells call the names of those buried," she says. "Someone, down there, doesn\'t want to be forgotten."')],[T88('Smentita','Denial'),T88('Il Consiglio: «È il vento». Il vento, quelle notti, non soffiava.','The Council: "It\'s the wind". The wind, on those nights, was not blowing.')]]},
  {id:'g984',anno:984,img:'castello',titolo:T88('INCORONATO IL RE ALDRIC','KING ALDRIC IS CROWNED'),occhiello:T88('La Corona di Voxel sul capo del giovane Re: «Proteggerò Aldoria come hanno fatto i miei padri»','The Voxel Crown upon the young King\'s head: "I will protect Aldoria as my fathers did"'),
    pezzi:[[T88('Il fratello','The brother'),T88('Accanto al trono il principe Malakar, nominato mago di corte. Non ha applaudito: guardava la Corona.','Beside the throne Prince Malakar, named court mage. He didn\'t applaud: he was looking at the Crown.')],[T88('Un nuovo Ciambellano','A new Chamberlain'),T88('Al servizio della casa reale entra un certo Orsino. Viene da fuori città, nessuno sa da dove.','A certain Orsino enters the service of the royal house. He comes from outside the city, no one knows where from.')]]},
  {id:'g1000',anno:1000,img:'fiamme',titolo:T88('NOTTE DI FUOCO AD ALDORIA VECCHIA','NIGHT OF FIRE IN OLD ALDORIA'),occhiello:T88('Il Re: «Un incendio appiccato da mio fratello». Il quartiere sarà murato per la sicurezza di tutti','The King: "A fire set by my brother". The quarter will be walled up for everyone\'s safety'),
    pezzi:[[T88('Il principe in fuga','The fugitive prince'),T88('Di Malakar nessuna traccia. Le guardie lo cercano nei boschi; il Re offre una taglia.','No trace of Malakar. The guards search the woods for him; the King offers a bounty.')],[T88('Domande senza risposta','Unanswered questions'),T88('Perché i cancelli erano chiusi? Quanti erano dentro? La Gazzetta ha chiesto al castello. Il castello non risponde.','Why were the gates shut? How many were inside? The Gazette asked the castle. The castle does not answer.')]]},
  {id:'g1001',anno:1001,img:'mago',titolo:T88('IL RE LICH','THE LICH KING'),occhiello:T88('Il principe Malakar sarebbe diventato un mostro: una figura scheletrica è stata vista nel Vuoto, oltre le montagne','Prince Malakar has supposedly become a monster: a skeletal figure has been seen in the Void, beyond the mountains'),
    pezzi:[[T88('Lord Vexmoor accusato','Lord Vexmoor accused'),T88('In città gira un\'altra voce: l\'incendio l\'avrebbe appiccato Lord Vexmoor. Il nobile si chiude nella sua villa.','Another rumour runs through town: Lord Vexmoor set the fire. The nobleman shuts himself in his villa.')],[T88('Dalla redazione','From the editors'),T88('Il castello ci chiede di non scrivere più di Aldoria Vecchia. Da questo numero, per ordine del Ciambellano, la Gazzetta sarà «riletta» prima di uscire.','The castle asks us to write no more about Old Aldoria. From this issue, by order of the Chamberlain, the Gazette will be "reread" before it comes out.')]]},
  {id:'g1012',anno:1012,img:'cubi',titolo:T88('CHI TORNA DAL VUOTO','THOSE WHO RETURN FROM THE VOID'),occhiello:T88('Un pastore dei Picchi, scomparso per un mese, racconta di aver visto il mondo staccarsi cubo dopo cubo','A shepherd from the Peaks, missing for a month, says he saw the world come loose cube after cube'),
    pezzi:[[T88('L\'intervista','The interview'),T88('«Non c\'era tempo, laggiù. C\'era solo un uomo, che mi guardava come si guarda un errore.» Il pastore non ha voluto dire il suo nome.','"There was no time down there. There was only a man, who looked at me the way you look at a mistake." The shepherd would not give his name.')],[T88('Il castello','The castle'),T88('«Sciocchezze di montagna» dice il Ciambellano. L\'articolo è uscito lo stesso, in ritardo di tre settimane.','"Mountain nonsense," says the Chamberlain. The article came out anyway, three weeks late.')]]},
  {id:'g1018',anno:1018,img:'candele',titolo:T88('CANDELE NERE NEL BORGO','BLACK CANDLES IN THE BOROUGH'),occhiello:T88('Ogni notte di luna nuova qualcuno le accende davanti alle porte del Borgo delle Ceneri. Nessuno le spegne','Every new moon night someone lights them in front of the doors of the Ash Borough. No one puts them out'),
    pezzi:[[T88('Scherzo o minaccia?','A joke or a threat?'),T88('La Vecchia Ada: «Non toccatele. Chi le spegne, la notte dopo, trova la sua porta aperta».','Old Ada: "Don\'t touch them. Whoever puts them out finds their door open the next night".')],[T88('Le voci sul Ciambellano','The rumours about the Chamberlain'),T88('Qualcuno lo chiama «il Ciambellano dell\'Occhio». Il castello smentisce: «Calunnie contro un uomo che è ormai di famiglia».','Some call him "the Chamberlain of the Eye". The castle denies it: "Slander against a man who is family by now".')]]},
  {id:'g1020',anno:1020,img:'carri',titolo:T88('CARRI SCOMPARSI SULLA STRADA DEL SUD','CARTS VANISH ON THE SOUTHERN ROAD'),occhiello:T88('Tre carri di Elmwood in una settimana: niente sangue, niente ruote rotte. Il Capitano Marcus indaga','Three carts from Elmwood in one week: no blood, no broken wheels. Captain Marcus investigates'),
    pezzi:[[T88('Un eroe in città','A hero in town'),T88('Dalla strada del sud è arrivato uno straniero armato. Il Re lo ha ricevuto subito. La Gazzetta lo seguirà.','An armed stranger has arrived from the southern road. The King received him at once. The Gazette will follow him.')],[T88('Annunci','Notices'),T88('Cercasi campanaro. Cercasi guardiano del faro per le notti. Cercasi chi ha visto Livio, figlio del Veterano Bruno.','Bell-ringer wanted. Night lighthouse keeper wanted. Seeking anyone who has seen Livio, son of Veteran Bruno.')]]}];
// il direttore
Object.assign(NPCS,{a1_redattore:{n:T88('Tito, il direttore della Gazzetta','Tito, editor of the Gazette'),c:'#3a3a48',hat:'#2a2a30',
  ln:[T88('Ogni numero della Gazzetta è un pezzo di Aldoria. Sono sparsi ovunque: leggili, se hai tempo. Io non ho mai tempo.','Every issue of the Gazette is a piece of Aldoria. They are scattered everywhere: read them, if you have time. I never have time.'),
    T88('Vent\'anni fa ci hanno detto cosa non scrivere. Abbiamo obbedito. Me ne vergogno ancora.','Twenty years ago they told us what not to write. We obeyed. I am still ashamed of it.'),
    T88('Se scopri qualcosa che il castello non vuole far sapere, la mia porta è aperta.','If you find out something the castle doesn\'t want known, my door is open.')]}});
// la sede, dentro: la redazione, la stamperia (Ɋ), le pile di giornali (Ƚ), gli archivi
Z.in_gazzetta={lv:0,N:14,bg:'#141016',mus:'b_biblioteca',int:1,n:T88('La Gazzetta di Aldoria','The Aldoria Gazette'),fl:'#8a7a62',fl2:'#82725c',wall:'#c8bca4',np:[['a1_redattore',6,8]],lay:[
  '##############',
  '#SS.SS..SS.SS#',
  '#............#',
  '#.TT..TT..TT.#',
  '#............#',
  '#ȽȽ.......ɊɊ.#',
  '#.........ɊɊ.#',
  '#.T.T.....ȽȽ.#',
  '#............#',
  '#ʘ..........b#',
  '#............#',
  '#k....ȽȽ....k#',
  '#............#',
  '######D#######']};
const GZP=[[3,2],[6,2],[9,2],[12,2],[1,4],[4,4],[8,4],[12,4],[3,8],[9,8],[12,8],[6,10],[2,12],[10,12],[4,6]];
const GZD={'Ɋ':'stampa','Ƚ':'pila'};
const GZL={stampa:()=>[[-.45,-.45,0,.9,.9,12,'#4a4a50'],[-.35,-.35,12,.7,.7,4,'#3a3a40'],[-.05,-.4,16,.1,.8,10,'#5a4a3a'],[-.4,-.05,18,.8,.1,2,'#7a6a5a'],[-.3,.45,6,.6,.04,3,'#e8dcc0']],
  pila:()=>[[-.35,-.3,0,.7,.6,3,'#e0d4b8'],[-.32,-.28,3,.66,.58,3,'#d4c8ac'],[-.36,-.31,6,.7,.62,3,'#e8dcc0'],[-.2,-.2,9,.5,.45,2,'#cfc3a7']],
  giornale:()=>[[-.2,-.14,0,.4,.28,.5,'#e8dcc0'],[-.17,-.1,.5,.16,.08,.1,'#2a2018'],[-.17,.02,.5,.3,.03,.1,'#6a6050'],[.0,-.1,.5,.14,.08,.1,'#6a6050']]};
function gzLoad(){for(let i=ents.length-1;i>=0;i--)if(ents[i].k==='a1gz'||ents[i].k==='a1dec')ents.splice(i,1);
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){const t2=GZD[DEC[y]&&DEC[y][x]];if(t2)ents.push({k:'a1dec',t:'gz_'+t2,n:'',px:x+.5,py:y+.5})}
  GZ.forEach((q,i)=>{const p=GZP[i%GZP.length];ents.push({k:'a1gz',id:q.id,n:'',px:p[0]+.5,py:p[1]+.5})})}
Object.assign(TOLD,{gz_stampa:GZL.stampa,gz_pila:GZL.pila});
ITK.add('a1gz');
function gzShow(id,rivedi){const q=GZ.find(c=>c.id===id);if(!q)return;newsRender(q,true,null,NEWS1.motto+' · '+GZA(q.anno));if(rivedi)return;
  const o=a1Fix();o.gz=o.gz||{};if(o.gz[id])return;o.gz[id]=1;gainXP(30);const n=Object.keys(o.gz).length;banner('📰 '+q.titolo,T88('Numeri della Gazzetta: {0}','Gazette issues: {0}').replace('{0}',n+'/'+GZ.length),'pergamena');
  if(n>=GZ.length&&!o.gzR){o.gzR=1;P.g+=1000;goldFly(1000);setTimeout(()=>banner(T88('L\'archivio della Gazzetta','The Gazette archive'),T88('Hai letto tutti i numeri · +1000 oro','You have read every issue · +1000 gold'),'corona'),2200)}hud();save()}
{const a0=act;act=function(e){if(e&&e.k==='a1gz'){gzShow(e.id);return}return a0(e)}}
{const e0=ent;ent=function(e){if(e&&e.k==='a1gz'){const L=GZL.giornale();const o=a1Fix();if(!(o.gz&&o.gz[e.id])&&dist(e,P)<3.6){const u=Math.sin(t*4+e.px)*2;L.push([-.03,-.03,5+u,.06,.06,.06,'#fff2c0',1.6])}drawL(L,e.px,e.py,0,0);return}return e0(e)}}
// la città: la facciata vuota (4,55) diventa la sede, con la porta e l'insegna
{const l0=loadPost;loadPost=function(k){l0(k);try{
    if(k==='in_gazzetta')gzLoad();
    if(k==='town'){const b=TB.find(q=>q.x===4&&q.y===55&&q.w===6&&q.h===4);if(b){b.to='in_gazzetta';b.dx=7;b.wall='#c8bca4';b.roof='#3a3a44';const y=b.y+b.h;M[y][b.dx]=4;DEC[y][b.dx]='';
      if(!ents.some(e=>e.k==='po'&&e.to==='in_gazzetta'))ents.push(po(b.dx,y,'in_gazzetta',{st:'door',n:T88('La Gazzetta di Aldoria','The Aldoria Gazette')}));if(!ents.some(e=>e.k==='a1sign'))ents.push({k:'a1sign',b,n:'',px:b.x+b.w-.5,py:y+.02})}}
  }catch(x){console.warn('Gazzetta',x)}}}
// l'insegna: una tavola color carta sul bordo del tetto, sopra la porta, retta da due pali (come quelle del Motel e del
// Casinò). L'entità sta all'angolo destro della facciata, così si disegna dopo tutte le caselle dell'edificio.
Object.assign(INSF,{G:['111','100','101','101','111'],Z:['111','001','010','100','111']});
const GZSIGN={z0:0};
function gzSign(e){const b=e.b,cx=b.dx+.5,y=b.y+b.h-.3,z0=b.ht;GZSIGN.z0=z0;const p=.085,W2=insW('GAZZETTA')*p+.5;
  for(const dx of[-W2/2+.2,W2/2-.28])box(cx+dx,y-.06,z0,.08,.08,6,'#3a2a1a');
  box(cx-W2/2,y,z0+5,W2,.1,11,'#3a2a1a');box(cx-W2/2+.06,y+.02,z0+5.6,W2-.12,.1,9.8,'#e8dcc0');
  let x=cx-insW('GAZZETTA')*p/2;for(const ch of 'GAZZETTA'){const G2=INSF[ch];if(!G2){x+=4*p;continue}for(let r=0;r<5;r++)for(let c=0;c<G2[r].length;c++)if(G2[r][c]==='1')box(x+c*p,y+.12,z0+7.2+(4-r)*1.4,p*.92,.03,1.3,'#2a2018');x+=(G2[0].length+1)*p}}
{const e0=ent;ent=function(e){if(e&&e.k==='a1sign'){gzSign(e);return}return e0(e)}}
// nel Diario (K): l'archivio dei numeri letti
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{const o=a1Fix(),L=GZ.filter(q=>o.gz&&o.gz[q.id]);if(L.length)h+=`<h4>📰 ${esc(T88('L\'archivio della Gazzetta','The Gazette archive'))} (${L.length}/${GZ.length})</h4>`+L.map(q=>`<button onclick="gzShow('${q.id}',1)">${esc(GZA(q.anno))} · ${esc(q.titolo)}</button>`).join(' ')}catch(_){}return h}}
