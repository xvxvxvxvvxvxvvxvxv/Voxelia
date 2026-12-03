/* ================= 8.20.0: IL KILLER DRAGON =================
   La missione dell'Ispettore Carlo. Il Macellaio di Montalbo lascia in ogni sacco una toppa rotonda rossa con un drago
   nero: è il Killer Dragon. Si parte dal Porto di Aldoria (il sacco nelle reti, la toppa, il registro dentro la capitaneria),
   si prende la nave per Andorra e si indaga nel quartiere di Montalbo (il molo, i fiori, il mercato del pesce), fino alla
   casa blu di Teo Lanza, l'analista della scientifica che lavora con Carlo, e alla stanza nascosta sotto la casa.
   Lì Teo ti scopre e tocca a te scegliere: arrestarlo, lasciarlo andare o provare a ucciderlo. Se provi a ucciderlo,
   ti fa svenire e ti risvegli legato al suo tavolo: ti legge i tuoi crimini, uno per uno, e poi il buio. Ti svegli ad
   Aldoria, ed è l'unica volta in tutto il gioco in cui l'eroe parla: racconta lui cosa è successo.
   Stato: P.kd = {s: passo 0..7, i: indizi trovati, f: finale ('arresto' | 'libero' | 'morto'), m: pagina del racconto}. */
XSV.add('kd');
const kdO=()=>{if(!P.kd||typeof P.kd!=='object')P.kd={s:0,i:{},f:''};if(!P.kd.i)P.kd.i={};return P.kd};
const KDI={
  sacco:{z:'porto',x:24,y:44,look:'box',ti:T88('Il sacco nelle reti','The sack in the nets'),tx:T88('Un sacco di tela grezza, ancora gonfio d\'acqua, tirato su dalle reti dei pescatori. È legato con una cima da nave, stretta con un nodo che i marinai di Aldoria non usano. Dentro c\'erano i resti di un uomo: le guardie li hanno già portati via. Era Gaspare, il cambiavalute del porto, quello che prestava soldi a strozzo.','A sack of rough canvas, still swollen with water, pulled up by the fishermen\'s nets. It\'s tied with ship\'s rope, pulled tight in a knot Aldoria\'s sailors don\'t use. Inside were a man\'s remains: the guards have already taken them away. It was Gaspare, the harbour money-changer, the one who lent money at crushing interest.')},
  toppa:{z:'porto',x:23,y:40,look:'note',ti:T88('La toppa del drago','The dragon patch'),tx:T88('Impigliata nella corda c\'è una toppa rotonda, rossa, cucita a mano: un drago nero che si arrotola su se stesso. Ad Andorra ne trovavano una in ogni sacco. È la sua firma: per questo Carlo lo chiama il Killer Dragon.','Caught in the rope there\'s a round red patch, hand-sewn: a black dragon coiled around itself. In Andorra they found one in every sack. It\'s his signature: that\'s why Carlo calls him the Killer Dragon.')},
  registro:{z:'in_capitaneria',x:9,y:4,look:'registro',ti:T88('Il registro della capitaneria','The harbour master\'s log'),tx:T88('«Notte del sacco: attracca la Sirena di Montalbo, da Andorra. Carico: ghiaccio e pesce. Riparte all\'alba.» Accanto, a matita: «Un passeggero. Giaccone chiaro, toppa rossa sul petto. Non ha voluto dire il nome.»','"Night of the sack: the Siren of Montalbo docks, from Andorra. Cargo: ice and fish. Leaves at dawn." Next to it, in pencil: "One passenger. Light-coloured padded jacket, red patch on the chest. Wouldn\'t give his name."')},
  corda:{z:'montalbo',x:23,y:41,look:'box',ti:T88('Le cime del molo','The mooring ropes'),tx:T88('Sul molo di Montalbo le cime delle barche sono uguali a quella del sacco: stessa canapa, stesso nodo da marinaio. I pescatori dicono che qualcuno le compra a rotoli interi, e non ha nemmeno una barca.','On the Montalbo pier the boats\' ropes are the same as the sack\'s: same hemp, same sailor\'s knot. The fishermen say someone buys it by the whole coil, and he doesn\'t even own a boat.')},
  fiori:{z:'montalbo',x:20,y:35,look:'note',ti:T88('I fiori sul molo','The flowers on the pier'),tx:T88('Un mazzo di fiori tropicali legato a un palo, con un biglietto: «Grazie, Drago. Adesso dormiamo tranquilli.» Sotto ce ne sono altri, appassiti. Undici biglietti in tutto, uno per ogni sacco.','A bunch of tropical flowers tied to a post, with a note: "Thank you, Dragon. Now we sleep easy." Underneath there are more, withered. Eleven notes in all, one for every sack.')},
  scatola:{z:'in_teo',x:9,y:2,look:'box',ti:T88('La scatola di latta','The tin box'),tx:T88('Sotto il letto, una scatola di latta. Dentro ci sono undici toppe rosse con il drago nero, in fila, e un posto vuoto. Su ognuna, a penna, un nome. L\'ultimo è Gaspare, il cambiavalute del Porto di Aldoria.','Under the bed, a tin box. Inside are eleven red patches with the black dragon, in a row, and an empty space. On each one, in pen, a name. The last is Gaspare, the money-changer from the Port of Aldoria.')},
  giacca:{z:'in_teo',x:3,y:6,look:'note',ti:T88('Il giaccone chiaro','The light padded jacket'),tx:T88('Appeso dietro la porta, un giaccone imbottito beige. Sul petto, il segno scolorito di una toppa tonda che non c\'è più. In tasca, un rotolo di nastro e un biglietto: «la libreria».','Hanging behind the door, a beige padded jacket. On the chest, the faded mark of a round patch that isn\'t there any more. In the pocket, a roll of tape and a note: "the bookcase".')},
  parete:{z:'in_stanza',x:6,y:2,look:'note',ti:T88('La parete delle foto','The wall of photographs'),tx:T88('Teli di plastica dappertutto, sul pavimento e sulle pareti. Un tavolo con le cinghie, un vassoio di strumenti in fila, una lampada bassa. Sulla parete, undici ritratti: l\'usuraio, il trafficante, il giudice... Sotto ognuno, la lista dei suoi crimini. Il dodicesimo riquadro è vuoto.','Plastic sheeting everywhere, on the floor and on the walls. A table with straps, a tray of instruments in a row, a low lamp. On the wall, eleven portraits: the moneylender, the smuggler, the judge... Under each one, the list of his crimes. The twelfth frame is empty.')}};
const KDP={porto:['sacco','toppa','registro'],montalbo:['corda','fiori','marisol','teo'],in_teo:['scatola','giacca']};
const kdHas=(...k)=>k.every(x=>kdO().i[x]);
function kdObj(){const o=kdO(),n=L=>L.filter(k=>o.i[k]).length;switch(o.s){
  case 1:return T88('Il Killer Dragon: cerca indizi al Porto di Aldoria ({0}/3)','The Killer Dragon: look for clues at the Port of Aldoria ({0}/3)').replace('{0}',n(KDP.porto));
  case 2:return T88('Il Killer Dragon: torna dall\'Ispettore Carlo, alla Gazzetta','The Killer Dragon: go back to Inspector Carlo, at the Gazette');
  case 3:return T88('Il Killer Dragon: prendi la nave per Andorra al Porto e indaga a Montalbo ({0}/4)','The Killer Dragon: take the ship to Andorra at the Port and investigate in Montalbo ({0}/4)').replace('{0}',n(KDP.montalbo));
  case 4:return T88('Il Killer Dragon: entra di nascosto nella casa blu di Teo ({0}/2)','The Killer Dragon: sneak into Teo\'s blue house ({0}/2)').replace('{0}',n(KDP.in_teo));
  case 5:return T88('Il Killer Dragon: scendi nella stanza nascosta','The Killer Dragon: go down into the hidden room');
  case 6:return T88('Il Killer Dragon: Teo ti ha scoperto. Decidi','The Killer Dragon: Teo has found you. Decide');
  default:return''}}

/* ---------- i personaggi: Teo (l'uomo della toppa rossa) e Marisol ---------- */
function teoL(){const JK='#c8c4a8',JD='#a8a48a',SK='#e8b896',HR='#2a201c',BD='#b8683a',TR='#3a3a44',SH='#2a2a30';const L=[
 [-.2,-.1,0,.15,.2,9,TR],[.05,-.1,0,.15,.2,9,TR],[-.21,.04,0,.17,.1,1.2,SH],[.04,.04,0,.17,.1,1.2,SH],
 [-.245,-.165,8.4,.49,.33,12.6,JK],[-.25,-.17,8.4,.5,.34,.8,JD],[-.25,-.17,12.6,.5,.34,.5,JD],[-.25,-.17,16.6,.5,.34,.5,JD],
 [-.006,.165,9,.012,.01,11.4,'#3a3a40'],[-.2,-.15,20.6,.4,.24,2.6,JK],[-.2,.09,20.6,.07,.07,2.2,JD],[.13,.09,20.6,.07,.07,2.2,JD],[.1,.155,20.8,.03,.012,1.6,'#2a2a30'],
 [-.17,.168,14.4,.12,.012,2.6,'#c0282a'],[-.15,.172,14.9,.08,.006,1.6,'#141414'],[-.17,.17,16.8,.12,.008,.25,'#e8e4dc'],
 [-.36,-.09,10,.14,.18,10.4,JK],[.22,-.09,10,.14,.18,10.4,JK],[-.365,-.095,10,.15,.19,.6,JD],[.215,-.095,10,.15,.19,.6,JD],[-.34,-.06,8.8,.1,.12,1.2,SK],[.24,-.06,8.8,.1,.12,1.2,SK],
 [-.15,-.12,21,.3,.24,10,SK],[-.165,-.03,24,.02,.07,2,SK],[.145,-.03,24,.02,.07,2,SK],
 [-.17,-.15,29.6,.34,.25,2,HR],[-.16,-.14,31.4,.32,.2,.8,HR],[-.175,-.15,19.5,.35,.06,11,HR],[-.175,-.14,21.5,.04,.2,8.5,HR],[.135,-.14,21.5,.04,.2,8.5,HR],[-.175,.0,20,.04,.08,2,HR],[.135,.0,20,.04,.08,2,HR],
 [-.14,.11,28.2,.12,.02,1.8,HR],[.03,.11,28.6,.1,.02,1.4,HR],
 [-.135,.12,21,.27,.025,2.6,BD],[-.15,.02,21,.02,.11,4,BD],[.13,.02,21,.02,.11,4,BD],[-.08,.124,23.4,.16,.014,.7,BD],
 [-.09,.12,25.6,.06,.01,1.1,'#2a1810'],[.03,.12,25.6,.06,.01,1.1,'#2a1810'],[-.1,.122,27,.08,.01,.4,'#5a3020'],[.02,.122,27,.08,.01,.4,'#5a3020'],[-.025,.12,23.9,.05,.03,1.6,'#d8a080']];L.cf=1;return L}
Object.assign(NPCS,{
  teo:{n:T88('Teo Lanza, della scientifica','Teo Lanza, forensics'),c:'#c8c4a8',hat:'#2a201c',ln:[T88('Il mare restituisce sempre tutto. Basta saper aspettare.','The sea always gives everything back. You just have to know how to wait.'),T88('Carlo è un brav\'uomo. Troppo bravo, per questo lavoro.','Carlo is a good man. Too good, for this job.')]},
  kd_marisol:{n:T88('Marisol, la pescivendola','Marisol, the fishmonger'),c:'#e87a5a',hat:'#f2d35a',ln:[T88('Pesce fresco! Tirato su stamattina, come i sacchi... no, scusi, non dovevo dirlo.','Fresh fish! Pulled up this morning, like the sacks... no, sorry, I shouldn\'t have said that.')]},
  kd_pescatore:{n:T88('Nando, il pescatore','Nando, the fisherman'),c:'#3a6a8a',hat:'#d8c8a0',ln:[T88('Undici sacchi in tre anni. Adesso quando le reti pesano, nessuno vuole tirarle su.','Eleven sacks in three years. Now when the nets are heavy, nobody wants to pull them up.')]},
  kd_eroe:{n:'',c:'#2a5a8a',hat:'#5a3a1e',ln:['']}});
{const m0=mkNpc;mkNpc=function(id,x,y,o){const e=m0(id,x,y,o);if(id==='teo')e.m=teoL();return e}}
const KDTEO={marisol:T88('Il giaccone chiaro con la toppa rossa? È Teo, quello della scientifica. Un bravo ragazzo, gentile con tutti. Compra il ghiaccio ogni settimana, e i rotoli di plastica grandi, quelli da imballaggio. Dice che gli servono per il lavoro.','The light jacket with the red patch? That\'s Teo, from forensics. A good lad, kind to everyone. He buys ice every week, and the big rolls of plastic, the packing kind. Says he needs them for work.'),
  teo:T88('Teo Lanza, della scientifica di Andorra. Lavoro con l\'Ispettore Carlo: lui cerca il Macellaio, io guardo i sacchi, le corde, i nodi. Sei qui per il caso? Allora ci rivedremo. Abito nella casa blu, in fondo alla via, se ti serve qualcosa.','Teo Lanza, Andorra forensics. I work with Inspector Carlo: he hunts the Butcher, I look at the sacks, the ropes, the knots. Here for the case? Then we\'ll meet again. I live in the blue house at the end of the street, if you need anything.')};

/* ---------- Montalbo, il quartiere di Andorra: il molo, il mercato del pesce, le case colorate, la casa blu ---------- */
function genMontalbo({R4,D,F,H,gate,N2,scat,fence,n}){
  for(let y=38;y<n-1;y++)for(let x=1;x<n-1;x++){M[y][x]=2;DEC[y][x]=''}
  const pier=(x0,y0,w,h)=>{for(let y=y0;y<y0+h;y++)for(let x=x0;x<x0+w;x++)if(x>0&&y>0&&x<n-1&&y<n-1){M[y][x]=4;DEC[y][x]='~'}};
  R4(1,33,n-2,5,4);pier(21,36,4,10);pier(17,44,12,2);pier(36,36,3,6);
  R4(22,1,3,32,4);R4(1,18,n-2,2,4);R4(8,8,2,25,4);R4(38,8,2,25,4);
  // il mercato del pesce: bancarelle, casse di ghiaccio, il pesce appeso
  R4(27,24,15,8,4);for(const[x,y]of[[28,25],[29,25],[33,25],[34,25],[38,25],[39,25],[28,29],[29,29],[38,29],[39,29]]){M[y][x]=6;DEC[y][x]='ʍ'}for(const[x,y]of[[31,30],[36,30],[41,26]])D(x,y,'k');
  // le case colorate, con i tetti di coppi
  const C=[['#f2a65a','#c8583a'],['#7ad0c8','#b84a32'],['#f2d35a','#c8583a'],['#e87a9a','#a8402a'],['#9ad06a','#c8583a'],['#f0e4d0','#b85a3a'],['#d89ae8','#c8583a']];let k=0;
  for(const[x,y]of[[2,2],[11,2],[26,2],[33,2],[41,2],[2,10],[12,10],[26,10],[32,10],[41,10],[2,21],[12,21]]){const c=C[k++%C.length];H({x,y,w:5,h:5,wall:c[0],roof:c[1],ht:22+(k%3)*4})}
  // la casa blu di Teo, in fondo alla via
  H({x:12,y:26,w:7,h:5,wall:'#5a8ad8',roof:'#2a4a8a',ht:26,to:'in_teo',dx:15});
  gate(23,n-3,'porto');for(const e of ents)if(e.k==='po'&&e.to==='porto')e.n=T88('Nave per Aldoria','Ship to Aldoria');
  N2('kd_marisol',31,27);N2('teo',36,28);N2('kd_pescatore',24,40);
  return[23,34]}
Z.montalbo={n:T88('Andorra · Il quartiere di Montalbo','Andorra · The Montalbo quarter'),lv:6,N:48,a:'#e2cf96',b:'#dbc78e',bg:'#7fd0f0',mus:'town',pt:'mote',gen:genMontalbo,rd:['#d8c8a8','#cfbf9f'],wl:'#e8dcc4',wh:22,dist:1};
const KDPALM=[[6,34],[13,34],[19,33],[29,34],[33,34],[43,34],[5,17],[16,17],[30,17],[45,17],[27,32],[42,32]];
Z.in_teo={lv:0,N:12,bg:'#101418',mus:'b_biblioteca',int:1,out:'montalbo',n:T88('La casa blu di Teo','Teo\'s blue house'),fl:'#9a8a72',fl2:'#92826a',wall:'#c8d4e4',np:[],lay:[
  '############','#SS....bb..#','#.......k..#','#.T.......S#','#.TT......S#','#..........#','#..........#','#ʘ........k#','#..........#','#..........#','#..........#','#####D######']};
Z.in_stanza={lv:0,N:12,bg:'#06080a',mus:'b_biblioteca',int:1,out:'in_teo',n:T88('La stanza nascosta','The hidden room'),fl:'#c8d0d4',fl2:'#c0c8cc',wall:'#dce4e8',np:[],lay:[
  '############','#..........#','#..........#','#..........#','#..........#','#..........#','#..........#','#..........#','#..........#','#..........#','#..........#','#####D######']};
// l'arredo della stanza: il tavolo con le cinghie, il vassoio degli strumenti, la lampada, le foto, i teli di plastica
const KDR={
  tavolo:[[-.28,-.6,0,.06,.06,8,'#5a5e66'],[.22,-.6,0,.06,.06,8,'#5a5e66'],[-.28,.54,0,.06,.06,8,'#5a5e66'],[.22,.54,0,.06,.06,8,'#5a5e66'],[-.3,-.62,8,.6,1.24,1.2,'#d8dce0'],
    [-.31,-.3,9.2,.62,.06,.4,'#3a2a20'],[-.31,.1,9.2,.62,.06,.4,'#3a2a20'],[-.31,.42,9.2,.62,.06,.4,'#3a2a20']],
  vassoio:[[-.06,-.06,0,.12,.12,9,'#5a5e66'],[-.22,-.3,9,.44,.6,.6,'#c8ccd6'],[-.16,-.24,9.6,.03,.5,.3,'#eef0f4'],[-.08,-.24,9.6,.03,.42,.3,'#eef0f4'],[0,-.24,9.6,.03,.46,.3,'#eef0f4'],[.08,-.24,9.6,.04,.3,.4,'#9aa0aa'],[.15,-.2,9.6,.03,.36,.3,'#eef0f4']],
  lampada:[[-.02,-.02,30,.04,.04,22,'#2a2a2e'],[-.18,-.18,26,.36,.36,4,'#3a3a40'],[-.14,-.14,25.6,.28,.28,.4,'#fff6c0',1.5]],
  foto:[[-1.5,-.04,10,3,.06,9,'#2a2a2e'],...[0,1,2,3,4,5].flatMap(i=>[[-1.42+i*.48,.03,14.6,.38,.02,3.8,i===5?'#1a1a1e':'#e8e4d8'],[-1.42+i*.48,.03,10.6,.38,.02,3.6,i===5?'#1a1a1e':'#d8d4c8']]),[-1.4,.05,18.6,2.8,.02,.3,'#c0282a']],
  telo:[[-.04,-.5,0,.04,1,26,'#e8f0f4']]};
const KDRP=[['tavolo',6,6],['vassoio',8.3,6],['lampada',6,6],['foto',6,1.25],['telo',1.15,3],['telo',1.15,6],['telo',1.15,9],['telo',10.85,3],['telo',10.85,6],['telo',10.85,9]];
ITK.add('kdi');
// il registro della capitaneria: un librone aperto su un leggio, con il nastro, il calamaio e la penna
const KDLOOK={registro:[[-.14,-.12,0,.28,.24,.6,'#4a2e16'],[-.04,-.04,.6,.08,.08,6.4,'#5a3a1e'],[-.21,-.16,7,.42,.32,.6,'#6a4422'],
  [-.2,-.15,7.6,.4,.3,.35,'#3a1a14'],[-.18,-.13,7.95,.17,.26,.35,'#f0e8d0'],[.01,-.13,7.95,.17,.26,.35,'#f4ecd8'],[-.012,-.14,7.9,.024,.28,.5,'#2a1008'],
  ...[0,1,2,3].flatMap(i=>[[-.16,-.1+i*.05,8.3,.13,.018,.02,'#5a4a3a'],[.03,-.1+i*.05,8.3,.13,.018,.02,'#5a4a3a']]),[.03,.13,6.2,.025,.01,1.8,'#c0282a'],
  [.13,.08,7.6,.06,.06,.8,'#1a1a24'],[.15,.1,8.4,.012,.012,2,'#f0ece0'],[.14,.09,10,.03,.02,.8,'#e8e4dc']]};
KDLOOK.registro=KDLOOK.registro.map(q=>[q[0]*1.4,q[1]*1.4,q[2]*1.7,q[3]*1.4,q[4]*1.4,q[5]*1.7,q[6]]);
{const e0=ent;ent=function(e){if(e&&e.k==='kdi'){const L=(KDLOOK[e.look]||SECL[e.look]||SECL.note).slice();if(!kdO().i[e.id]&&dist(e,P)<3.6){const u=Math.sin(t*4+e.px)*2;L.push([-.03,-.03,(KDLOOK[e.look]?19:7)+u,.06,.06,.06,'#ffb0a0',1.6])}drawL(KDLOOK[e.look]?isoOrder(L,0):L,e.px,e.py,0,0);return}
  if(e&&e.k==='kdp'){drawL(isoOrder(KDPL,0),e.px,e.py,0,0);return}
  if(e&&e.k==='kdr'){const L=KDR[e.t];if(e.t==='telo'){g.globalAlpha=.42;drawL(L,e.px,e.py,0,0);g.globalAlpha=1}else drawL(isoOrder(L,0),e.px,e.py,0,0);return}return e0(e)}}
// la palma: tronco un po' piegato, foglie a stella, le noci di cocco
const KDPL=[[-.05,-.05,0,.11,.11,8,'#8a6a3a'],[-.03,-.03,8,.11,.11,8,'#7a5a32'],[0,0,16,.11,.11,7,'#8a6a3a'],[-.01,-.01,23,.13,.13,1.6,'#5a8a2a'],
  [-.52,-.02,23.4,.5,.15,1,'#4a9a3a'],[.12,-.02,23.4,.5,.15,1,'#3a8a2a'],[-.01,-.52,23.4,.15,.5,1,'#4a9a3a'],[-.01,.12,23.4,.15,.5,1,'#3a8a2a'],
  [-.62,0,21.6,.14,.12,1.8,'#3a8a2a'],[.6,0,21.6,.14,.12,1.8,'#4a9a3a'],[0,-.62,21.6,.12,.14,1.8,'#3a8a2a'],[0,.6,21.6,.12,.14,1.8,'#4a9a3a'],[.02,.12,21.6,.08,.08,1.4,'#6a4a22'],[.12,.02,21.6,.08,.08,1.4,'#6a4a22']];
function kdRead(e){const q=KDI[e.id];if(!q)return;PA={ti:q.ti,sub:T88('Il Killer Dragon · indizio','The Killer Dragon · clue'),tx:q.tx};pn('txt');tone(420,.12,'sine');const o=kdO();if(o.i[e.id])return;o.i[e.id]=1;gainXP(60);kdCheck();hud();save()}
function kdCheck(){const o=kdO();let b='';
  if(o.s===1&&kdHas(...KDP.porto)){o.s=2;b=T88('Torna dall\'Ispettore Carlo, alla Gazzetta','Go back to Inspector Carlo, at the Gazette')}
  else if(o.s===3&&kdHas(...KDP.montalbo)){o.s=4;b=T88('La casa blu di Teo, in fondo alla via','Teo\'s blue house, at the end of the street')}
  else if(o.s===4&&kdHas(...KDP.in_teo)){o.s=5;b=T88('Dietro la libreria c\'è una porta','There\'s a door behind the bookcase');if(Zk==='in_teo')kdPlace('in_teo')}
  if(b)setTimeout(()=>banner(T88('Il Killer Dragon','The Killer Dragon'),b,'pergamena'),1800);save()}
{const a0=act;act=function(e){
  if(e&&e.k==='kdi'){kdRead(e);return}
  if(e&&e.k==='po'&&e.to==='in_teo'&&kdO().s<4){msg(T88('La porta della casa blu è chiusa. Non hai ancora un motivo per entrare.','The door of the blue house is locked. You have no reason to go in yet.'));return}
  if(e&&e.k==='npc'){KDQ=null;if(e.nid==='kd_marisol'||e.nid==='teo'){const o=kdO();if(o.s===3&&!o.i[e.nid==='teo'?'teo':'marisol']){o.i[e.nid==='teo'?'teo':'marisol']=1;gainXP(60);kdCheck();hud();save()}}}
  return a0(e)}}
// cosa mettere in ogni zona, a seconda di quanto è avanti la missione
function kdPlace(k){const o=kdO();
  for(const id in KDI){const q=KDI[id];if(q.z!==k||ents.some(e=>e.k==='kdi'&&e.id===id))continue;const on=(KDP.porto.includes(id)&&o.s>=1)||(k==='montalbo'&&o.s>=3)||(k==='in_teo'&&o.s>=4)||(k==='in_stanza'&&o.s>=5);if(on)ents.push({k:'kdi',id,look:q.look,n:'',px:q.x+.5,py:q.y+.5})}
  if(k==='porto'&&o.s>=3&&o.s<7&&!ents.some(e=>e.k==='po'&&e.to==='montalbo'))ents.push(po(24,49,'montalbo',{n:T88('Nave per Andorra','Ship to Andorra')}));
  if(k==='montalbo'){for(const[x,y]of KDPALM)if(M[y]&&M[y][x]!==2&&!ents.some(e=>e.k==='kdp'&&(e.px|0)===x&&(e.py|0)===y))ents.push({k:'kdp',n:'',px:x+.5,py:y+.5});if(o.s>=6)ents=ents.filter(e=>e.nid!=='teo')}
  if(k==='in_teo'&&o.s>=5&&!ents.some(e=>e.k==='po'&&e.to==='in_stanza'))ents.push(po(10,1,'in_stanza',{st:'door',n:T88('Dietro la libreria','Behind the bookcase')}));
  if(k==='in_stanza'){for(const[t2,x,y]of KDRP)if(!ents.some(e=>e.k==='kdr'&&e.t===t2&&e.px===x&&e.py===y))ents.push({k:'kdr',t:t2,n:'',px:x,py:y});if(o.s===6&&!ents.some(e=>e.nid==='teo')){const e=mkNpc('teo',7,9);e.fc0=4;ents.push(e)}}}
{const l0=loadPost;loadPost=function(k){l0(k);try{kdPlace(k);if(k==='porto'&&LFROM==='montalbo'){P.px=24.5;P.py=47.5}}catch(x){console.warn('Killer Dragon',x)}}}
// la parete delle foto fa partire la scoperta
{const r0=kdRead;kdRead=function(e){const first=!kdO().i[e.id];r0(e);if(e.id==='parete'&&first&&kdO().s===5){setTimeout(()=>{cl();kdScoperto()},900)}}}

/* ---------- i filmati ---------- */
const kdTeoA=(o)=>fA('teo',Object.assign({L:()=>{const L=teoL();L.rg=1;return L},rig:1},o));
const kdRoomA=()=>KDRP.filter(q=>q[0]!=='telo').map(([t2,x,y],i)=>fA('kdr'+i,{L:()=>isoOrder(KDR[t2],0),p:[x,y],noshadow:1}));
FILMS.kd_scoperto={n:T88('Il Killer Dragon · La stanza','The Killer Dragon · The room'),mus:'b_biblioteca',L:[
  {d:5.5,st:'in_stanza',cam:[[6,4,1.3],[6,3.6,1.55]],tx:T88('Dietro di te, la porta si chiude piano. Qualcuno è sceso le scale senza fare rumore.','Behind you, the door closes softly. Someone has come down the stairs without a sound.'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,3.4],f:[0,-1]})]},
  {d:6,st:'in_stanza',cam:[[6.5,7,1.25],[6.8,8,1.5]],who:'Teo',tx:T88('«Non dovresti essere qui.»','"You shouldn\'t be here."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,3.4],f:[0,1]}),kdTeoA({p:[6.5,10],f:'hero'})]},
  {d:7.5,st:'in_stanza',cam:[[6.3,7,1.4],[6.3,6.6,1.55]],who:'Teo',tx:T88('«Carlo cerca il Macellaio da tre anni. Tu ci hai messo una settimana. Complimenti, davvero.»','"Carlo has been hunting the Butcher for three years. It took you a week. Congratulations, really."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,3.4],f:[0,1]}),kdTeoA({go:[[6.5,10],[6.5,8.2]],v:.5,t0:.5,f:'hero'})]},
  {d:8,st:'in_stanza',cam:[[6.3,6,1.5],[6.3,6,1.7]],who:'Teo',tx:T88('«Undici persone che nessuno piangeva. Un usuraio, un trafficante, un giudice che si faceva pagare. Ho solo finito il lavoro che la legge non faceva.»','"Eleven people nobody mourned. A moneylender, a smuggler, a judge who took bribes. I only finished the work the law wasn\'t doing."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,3.4],f:[0,1]}),kdTeoA({p:[6.5,8.2],f:'hero'})]},
  {d:6,st:'in_stanza',cam:[[6.3,6,1.7],[6.3,6.2,1.9]],who:'Teo',tx:T88('«E adesso? Cosa vuoi fare, eroe?»','"So now what? What are you going to do, hero?"'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,3.4],f:[0,1]}),kdTeoA({p:[6.5,8.2],f:'hero'})]}]};
FILMS.kd_arresto={n:T88('Il Killer Dragon · L\'arresto','The Killer Dragon · The arrest'),mus:'b_biblioteca',L:[
  {d:7,st:'in_stanza',cam:[[6.3,6,1.5],[6.3,6.5,1.7]],who:'Teo',tx:T88('«Va bene. Prima o poi qualcuno doveva entrare in questa stanza. Sono contento che sia stato tu.»','"All right. Sooner or later someone had to walk into this room. I\'m glad it was you."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,5],f:[0,1]}),kdTeoA({p:[6.5,8.2],f:'hero'})]},
  {d:7,st:'in_stanza',cam:[[6.5,8,1.3],[6.5,8.6,1.45]],who:T88('Ispettore Carlo','Inspector Carlo'),tx:T88('«Teo... Per tre anni ti ho chiesto di aiutarmi a trovarlo. E tu eri qui, sotto casa tua.»','"Teo... For three years I asked you to help me find him. And you were here, under your own house."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,5],f:[0,1]}),kdTeoA({p:[6.5,8.2],f:[0,1]}),fA('carlo',{L:()=>{const L=carloL();L.rg=1;return L},rig:1,go:[[6.5,10.6],[6.5,9.4]],v:.6,t0:.3,f:[0,-1]})]},
  {d:7,st:'in_stanza',cam:[[6.5,8,1.45],[6.5,8,1.6]],who:T88('Ispettore Carlo','Inspector Carlo'),tx:T88('«Teo Lanza, sei in arresto per undici omicidi. Il mare ha finito di restituire.»','"Teo Lanza, you\'re under arrest for eleven murders. The sea is done giving back."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,5],f:[0,1]}),kdTeoA({p:[6.5,8.6],f:[0,1]}),fA('carlo',{L:()=>{const L=carloL();L.rg=1;return L},rig:1,p:[6.5,9.4],f:[0,-1]})]}]};
FILMS.kd_libero={n:T88('Il Killer Dragon · La porta aperta','The Killer Dragon · The open door'),mus:'b_biblioteca',L:[
  {d:7.5,st:'in_stanza',cam:[[6.3,6,1.5],[6.3,6.4,1.7]],who:'Teo',tx:T88('«Lo sapevo. Tu capisci. Anche tu hai una lista: solo che la chiami missioni.»','"I knew it. You understand. You have a list too: you just call it quests."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,5],f:[0,1]}),kdTeoA({p:[6.5,8.2],f:'hero'})]},
  {d:7,st:'in_stanza',cam:[[6.3,7,1.5],[6.5,8.4,1.4]],who:'Teo',tx:T88('«Me ne vado da Andorra. Se un giorno ti servirà un favore, cerca una toppa rossa.»','"I\'m leaving Andorra. If one day you need a favour, look for a red patch."'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,5],f:[0,1]}),kdTeoA({go:[[6.5,8.2],[6.5,10.8]],v:.5,t0:2,f:[0,1]})]},
  {d:5.5,st:'in_stanza',cam:[[6,6,1.6],[6,6,1.8]],tx:T88('Quando ti volti, la stanza è vuota. Sul tavolo è rimasta una toppa rotonda, rossa, con il drago.','When you turn round, the room is empty. On the table lies a round red patch, with the dragon.'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6,5],f:[0,1]})]}]};
FILMS.kd_ko={n:T88('Il Killer Dragon · Il buio','The Killer Dragon · The dark'),mus:'b_biblioteca',L:[
  {d:5,st:'in_stanza',cam:[[6.3,6.4,1.6],[6.3,6.6,1.9]],tx:T88('Stringi l\'arma e fai un passo verso di lui. Teo non si muove.','You grip your weapon and take a step towards him. Teo doesn\'t move.'),act:[...kdRoomA(),fA('hero',{hero:1,go:[[6,5],[6.3,7.2]],v:.6,t0:.4,f:[0,1]}),kdTeoA({p:[6.5,8.2],f:'hero'})]},
  {d:6,st:'in_stanza',cam:[[6.4,7.6,1.9],[6.4,7.6,2.2]],who:'Teo',tx:T88('«Ci speravo, sai?» È più veloce di te. Una puntura al collo, la stanza che gira, i teli di plastica che diventano bianchi...','"I was hoping you would, you know." He\'s faster than you. A sting in the neck, the room spinning, the plastic sheets turning white...'),act:[...kdRoomA(),fA('hero',{hero:1,p:[6.3,7.2],f:[0,1]}),kdTeoA({p:[6.5,7.9],f:'hero'})]},
  {d:3,st:'in_stanza',dusk:1,cam:[[6.4,7.6,2.2],[6.4,7.6,2.3]],title:T88('BUIO','DARKNESS'),tt:2.2,tx:'',act:[]}]};
function kdHeroName(){return(typeof NET!=='undefined'&&NET.name)||T88('Eroe','Hero')}
// i tuoi crimini, presi da quello che hai fatto davvero in questa partita
function kdCrimini(){const o=[],k=P.kills|0,dn=Object.values(P.done||{}).reduce((a,b)=>a+(b|0),0),sh=(P.sh||[]).length,gold=P.g|0;
  o.push(k?T88('«Hai ucciso {0} creature. Alcune dormivano nelle loro tane, altre difendevano i loro piccoli.»','"You\'ve killed {0} creatures. Some were asleep in their dens, others were defending their young."').replace('{0}',k):T88('«Non hai ancora ucciso nessuno? Peccato. Ho controllato meglio di te.»','"You haven\'t killed anyone yet? Pity. I checked more carefully than you."'));
  o.push(dn?T88('«Sei sceso {0} volte nei dungeon e ne sei uscito sempre con le tasche piene. Porti addosso {1} monete d\'oro: dimmi, quante erano tue?»','"You\'ve gone down into the dungeons {0} times and always come out with full pockets. You\'re carrying {1} gold coins: tell me, how many were yours?"').replace('{0}',dn).replace('{1}',gold):T88('«Porti addosso {0} monete d\'oro. Le hai trovate addosso ai morti, vero?»','"You\'re carrying {0} gold coins. You found them on the dead, didn\'t you?"').replace('{0}',gold));
  o.push(T88('«Sei entrato nelle case della gente come se fossero tue. Hai aperto forzieri, frugato nei cassetti, preso quello che volevi. Anche qui, stanotte.»','"You\'ve walked into people\'s houses as if they were yours. Opened chests, rummaged through drawers, taken whatever you wanted. Here too, tonight."'));
  if(sh)o.push(T88('«Hai strappato {0} frammenti della Corona a chi li custodiva. Li chiamano eroi, quelli come te. Io li chiamo per quello che sono.»','"You\'ve torn {0} shards of the Crown from those who guarded them. They call people like you heroes. I call them what they are."').replace('{0}',sh));
  o.push(T88('«E stanotte sei venuto qui per uccidermi. Ecco: questo è il tuo ultimo crimine.»','"And tonight you came here to kill me. There: that\'s your last crime."'));return o}
function kdTavoloFilm(){const tav=fA('tv',{L:()=>isoOrder(KDR.tavolo,0),p:[6,6],noshadow:1}),room=kdRoomA().filter(a=>a.id!=='kdr0'),hero=()=>fA('hero',{hero:1,lie:1,p:[6,6],z:9.4,noshadow:1}),teo=()=>kdTeoA({p:[7.1,6.3],f:[-1,0]});
  const L=[{d:6,st:'in_stanza',dusk:.6,cam:[[6,6,2.1],[6,6,1.8]],tx:T88('Ti svegli. Non riesci a muoverti: sei legato a un tavolo, avvolto nella plastica. Sopra di te, una lampada bassa.','You wake up. You can\'t move: you\'re strapped to a table, wrapped in plastic. Above you, a low lamp.'),act:[tav,...room,hero()]},
    {d:6.5,st:'in_stanza',dusk:.6,cam:[[6.4,6.2,1.8],[6.5,6.2,1.95]],who:'Teo',tx:T88('«Ben svegliato. Sai perché sei qui? Perché anche tu hai una lista. Solo che non l\'hai mai letta.»','"Welcome back. Do you know why you\'re here? Because you have a list too. You\'ve just never read it."'),act:[tav,...room,hero(),teo()]}];
  for(const c of kdCrimini())L.push({d:7,st:'in_stanza',dusk:.6,cam:[[6.5,6.2,1.95],[6.5,6.2,2.05]],who:'Teo',tx:c,act:[tav,...room,hero(),teo()]});
  L.push({d:6,st:'in_stanza',dusk:.75,cam:[[6.3,6.1,2.1],[6.1,6,2.4]],who:'Teo',tx:T88('«Non ti preoccupare. Non fa male, se non ti muovi.» Una lama riflette la luce della lampada. Poi, il buio.','"Don\'t worry. It doesn\'t hurt, if you keep still." A blade catches the light of the lamp. Then, darkness.'),act:[tav,...room,hero(),teo()]});
  L.push({d:3.5,st:'in_stanza',dusk:1,cam:[[6,6,2.4],[6,6,2.5]],title:T88('BUIO','DARKNESS'),tt:2.8,tx:'',act:[]});
  FILMS.kd_tavolo={n:T88('Il Killer Dragon · Il tavolo','The Killer Dragon · The table'),mus:'b_biblioteca',L};return'kd_tavolo'}

/* ---------- la scoperta, le tre scelte, i tre finali ---------- */
function kdScoperto(){const o=kdO();o.s=6;save();filmPlay('kd_scoperto',()=>{if(Zk!=='in_stanza')load('in_stanza','in_teo');else kdPlace('in_stanza');const e=ents.find(q=>q.nid==='teo');if(e){P.px=e.px;P.py=e.py-2.2;PA=e;pn('npc')}hud()})}
function kdFine(f){const o=kdO();o.s=7;o.f=f;ents=ents.filter(e=>e.nid!=='teo');save();hud()}
function kdArresta(){cl();filmPlay('kd_arresto',()=>{kdFine('arresto');P.g+=1500;goldFly(1500);gainXP(900);
  newsRender({titolo:T88('PRESO IL KILLER DRAGON','THE KILLER DRAGON CAUGHT'),img:'cella',didasc:T88('Teo Lanza nella cella della Guardia di Andorra','Teo Lanza in the Andorra Guard\'s cell'),
    occhiello:T88('Ad Andorra arrestato Teo Lanza, della scientifica: era lui il Macellaio di Montalbo. A trovarlo, un eroe venuto da Aldoria','In Andorra, Teo Lanza of forensics arrested: he was the Montalbo Butcher. The one who found him: a hero from Aldoria'),
    accuse:[T88('Undici omicidi in tre anni, ad Andorra e ad Aldoria','Eleven murders in three years, in Andorra and in Aldoria'),T88('Aver gettato in mare i resti delle vittime, chiusi in sacchi di tela','Throwing the victims\' remains into the sea, shut in canvas sacks'),T88('Aver lasciato su ogni scena la sua firma: una toppa rossa con un drago nero','Leaving his signature at every scene: a red patch with a black dragon'),T88('Aver lavorato tre anni al fianco dell\'ispettore che gli dava la caccia','Working for three years beside the inspector who was hunting him')],
    pezzi:[[T88('L\'Ispettore Carlo: «Non me lo perdonerò mai»','Inspector Carlo: "I\'ll never forgive myself"'),T88('«Lavoravamo nella stessa stanza. Gli portavo il caffè.» L\'ispettore ringrazia l\'eroe di Aldoria e torna a casa, ad Andorra, per la prima volta in tre anni.','"We worked in the same room. I used to bring him coffee." The inspector thanks the hero of Aldoria and goes home to Andorra, for the first time in three years.')],
      [T88('Montalbo non ci crede','Montalbo can\'t believe it'),T88('Al mercato del pesce Marisol scuote la testa: «Così gentile. Comprava il ghiaccio da me ogni settimana».','At the fish market Marisol shakes her head: "So kind. He bought ice from me every week."')],
      [T88('Via i fiori dal molo','The flowers are gone from the pier'),T88('Qualcuno, stanotte, ha tolto i biglietti di ringraziamento legati al palo. Qualcun altro ne ha legato uno nuovo: «Perché?».','Last night someone took down the thank-you notes tied to the post. Someone else tied up a new one: "Why?".')]],
    trafiletto:[T88('La caccia è finita','The hunt is over'),T88('Ricompensa all\'eroe: 1500 monete d\'oro dalla città di Andorra.','Reward for the hero: 1500 gold coins from the city of Andorra.')]},0,()=>banner(T88('Il Killer Dragon','The Killer Dragon'),T88('Arrestato · +1500 oro','Arrested · +1500 gold'),'corona'))})}
function kdLibera(){cl();filmPlay('kd_libero',()=>{kdFine('libero');gainXP(600);banner(T88('Il Killer Dragon','The Killer Dragon'),T88('L\'hai lasciato andare','You let him go'),'pergamena')})}
function kdUccidi(){cl();filmPlay('kd_ko',()=>filmPlay(kdTavoloFilm(),()=>kdSveglia()))}
function kdSveglia(){kdFine('morto');P.hp=P.mx;load('town','in_teo');hud();save();KDV=0;kdVoce()}
// l'unica volta che l'eroe parla: il racconto, una pagina alla volta, nello stesso riquadro dei dialoghi
const KDVOCE=[T88('Sono vivo. Non so come, ma sono vivo.','I\'m alive. I don\'t know how, but I\'m alive.'),
  T88('Ad Andorra, a Montalbo, ho seguito le tracce del Killer Dragon fino alla casa blu. Era Teo, l\'uomo della scientifica. Quello con la toppa rossa sul giaccone.','In Andorra, in Montalbo, I followed the Killer Dragon\'s trail to the blue house. It was Teo, the forensics man. The one with the red patch on his jacket.'),
  T88('Ho provato a ucciderlo. Mi ha fatto svenire prima che potessi alzare la mia arma.','I tried to kill him. He knocked me out before I could raise my weapon.'),
  T88('Mi sono svegliato legato al suo tavolo, avvolto nella plastica. Mi ha letto i miei crimini, uno per uno, come una sentenza. Poi la lama, e il buio.','I woke up strapped to his table, wrapped in plastic. He read me my crimes, one by one, like a sentence. Then the blade, and darkness.'),
  T88('E adesso sono qui, ad Aldoria, come se non fosse successo niente. Ma nella mia tasca c\'è una toppa rotonda, rossa, con il drago. Lui sa dove trovarmi.','And now I\'m here, in Aldoria, as if nothing had happened. But in my pocket there\'s a round red patch, with the dragon. He knows where to find me.'),
  T88('Devo dirlo a Carlo. Ma chi mi crederà?','I have to tell Carlo. But who will believe me?')];
let KDV=0,KDQ=null;
function kdVoce(){const L=heroL(P.ap,P.eq.c?P.eq.c.r:-1,P.eq.h?P.eq.h.r:-1,P.eq.w?P.eq.w.r:0,P.eq.w?iv(P.eq.w):3,P.eq.s?P.eq.s.r:-1,P.sw,eqTy(P.eq));L.cf=1;
  NPCS.kd_eroe.n=kdHeroName();PA={k:'npc',nid:'kd_eroe',n:kdHeroName(),m:L,px:P.px,py:P.py,role:'',fl:0};pn('npc')}
function kdVoceNext(){KDV++;if(KDV>=KDVOCE.length){KDV=0;cl();banner(T88('Il Killer Dragon','The Killer Dragon'),T88('Teo è ancora libero','Teo is still free'),'pergamena');return}pn('npc')}
const kdBtn=(L)=>`<div class="qa">${L.map(([f,tx])=>`<button onclick="${f}">${esc(tx)}</button>`).join('')}</div>`;
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e)return h;const o=kdO(),put=(x)=>{const c='<button onclick="cl()">',j=h.lastIndexOf(c);h=j>=0?h.slice(0,j)+x+h.slice(j):h+x};
    if(e.nid==='kd_eroe'){h=a1Line(h,KDVOCE[KDV],T88('Il tuo racconto · {0}/{1}','Your story · {0}/{1}').replace('{0}',KDV+1).replace('{1}',KDVOCE.length));const last=KDV>=KDVOCE.length-1;
      h=h.replace(/<button onclick="cl\(\)">[^<]*<\/button>/,'');put(kdBtn([['kdVoceNext()',last?T88('Fine','The end'):T88('Continua','Continue')]]));return h}
    if(e.nid==='teo'&&Zk==='in_stanza'&&o.s===6){h=a1Line(h,T88('«Allora? Decidi. Io ho tutto il tempo del mondo.»','"Well? Decide. I have all the time in the world."'),T88('Il Killer Dragon','The Killer Dragon'));
      put(`<h4>${esc(T88('Cosa fai?','What do you do?'))}</h4>`+kdBtn([['kdUccidi()','⚔ '+T88('Uccidilo','Kill him')],['kdArresta()','⛓ '+T88('Arrestalo','Arrest him')],['kdLibera()','🚪 '+T88('Lascialo andare','Let him go')]]));return h}
    if((e.nid==='teo'&&Zk==='montalbo')||e.nid==='kd_marisol'){if(o.s>=3&&o.s<6)h=a1Line(h,KDTEO[e.nid==='teo'?'teo':'marisol'],T88('Il Killer Dragon','The Killer Dragon'));return h}
    if(e.nid==='carlo'){const tx={0:null,1:T88('Il porto. Il sacco nelle reti, la toppa, il registro della capitaneria. Torni quando ha tutto.','The port. The sack in the nets, the patch, the harbour master\'s log. Come back when you have it all.'),
        2:T88('Una nave da Andorra, la notte del sacco. Un passeggero con una toppa rossa. È lui. Ho fatto preparare un passaggio: al molo grande del porto c\'è la nave per Andorra. Montalbo è il suo quartiere.','A ship from Andorra, the night of the sack. A passenger with a red patch. It\'s him. I\'ve arranged a passage: the ship to Andorra is at the big pier in the port. Montalbo is his quarter.'),
        3:T88('Montalbo: il molo, il mercato del pesce. Chieda in giro, e stia attento. Se trova qualcosa, la mia squadra è là: Teo, della scientifica, sa tutto dei nodi.','Montalbo: the pier, the fish market. Ask around, and be careful. If you find something, my team is there: Teo, from forensics, knows all about knots.'),
        4:T88('La casa blu? Ma è la casa di Teo... No. Non può essere. Vada a vedere. E non mi dica niente finché non è sicuro.','The blue house? But that\'s Teo\'s house... No. It can\'t be. Go and look. And don\'t tell me anything until you\'re sure.'),
        5:T88('Allora? Cosa c\'era in quella casa?','Well? What was in that house?'),6:T88('Allora? Cosa c\'era in quella casa?','Well? What was in that house?'),
        7:{arresto:T88('Teo Lanza. Lavoravamo nella stessa stanza, gli portavo il caffè. Non me lo perdonerò mai. Grazie: senza di lei sarebbe ancora là fuori.','Teo Lanza. We worked in the same room, I used to bring him coffee. I\'ll never forgive myself. Thank you: without you he\'d still be out there.'),
          libero:T88('Teo è sparito. La casa blu è vuota, i teli bruciati nel cortile. Lei non sa niente, vero? ...Già. Nemmeno io.','Teo has vanished. The blue house is empty, the sheets burned in the yard. You don\'t know anything, do you? ...Right. Neither do I.'),
          morto:T88('Lei è pallido come un sacco tirato su dalle reti. Cos\'è successo ad Andorra? No, non me lo dica qui. Non qui.','You\'re as pale as a sack pulled up from the nets. What happened in Andorra? No, don\'t tell me here. Not here.')}[o.f]}[o.s];
      if(tx&&!(QAS.id==='carlo'&&QA.carlo[QAS.i]))h=a1Line(h,tx,T88('Il Killer Dragon','The Killer Dragon'));
      if(o.s===0)put(`<h4>${esc(T88('Il caso','The case'))}</h4>`+kdBtn([['kdInizia()',T88('Posso aiutarla a trovarlo?','Can I help you find him?')]]));
      if(o.s===2)put(`<h4>${esc(T88('Il caso','The case'))}</h4>`+kdBtn([['kdParti()',T88('Parto per Andorra','I\'m leaving for Andorra')]]))}}catch(x){console.warn('Killer Dragon',x)}return h}}
function kdInizia(){const o=kdO();if(o.s)return;o.s=1;save();QAS={id:'',i:-1};banner(T88('Missione · Il Killer Dragon','Quest · The Killer Dragon'),T88('Cerca indizi al Porto di Aldoria','Look for clues at the Port of Aldoria'),'pergamena');jingle([60,64,67],.14,'triangle');hud();if(PA&&PA.nid==='carlo')pn('npc')}
function kdParti(){const o=kdO();if(o.s!==2)return;o.s=3;save();QAS={id:'',i:-1};banner(T88('Il Killer Dragon','The Killer Dragon'),T88('La nave per Andorra ti aspetta al molo grande del Porto','The ship to Andorra is waiting for you at the big pier in the Port'),'pergamena');hud();if(PA&&PA.nid==='carlo')pn('npc')}
// il punto esclamativo sopra Carlo quando ha qualcosa per te
{const m0=npcMarks;npcMarks=function(){m0();try{const o=kdO();for(const e of ents)if(e.k==='npc'&&e.nid==='carlo')e.qm=o.s===0?'!':o.s===2?'?':e.qm}catch(_){}}}
// l'obiettivo nel riquadro delle missioni in alto a destra e nel pannello delle missioni
{const h0=hud;hud=function(){h0.apply(this,arguments);try{const el=$('qt');if(!el||!P)return;const tx=kdObj(),old=el.querySelector('.kdq');if(old&&old.dataset.t===tx)return;if(old)old.remove();
  if(tx){const s=document.createElement('span');s.className='kdq';s.dataset.t=tx;s.innerHTML=`🐉 <b>${esc(tx)}</b><br>`;el.appendChild(s)}}catch(_){}}}
{const p0=pn;pn=function(m){p0.apply(this,arguments);try{if(m==='q'){const tx=kdObj();if(!tx)return;const b=$('pn').querySelector('.qb');if(b)b.insertAdjacentHTML('afterend',`<div class="qb"><b>🐉 ${esc(T88('Il Killer Dragon','The Killer Dragon'))}</b> <span class="mu">${esc(T88('da Ispettore Carlo','from Inspector Carlo'))}</span><br><b>${esc(tx)}</b></div>`)}}catch(_){}}}
