/* ================= 10.0: ATTO III · LA GUERRA DELLE REALTÀ — lo stato e il motore dei passi =================
   Dopo il finale del Voxeliaverse (P.vv.fin), la prima volta in città la piazza della fontana si spacca: si apre una crepa
   con un portale, e dal portale entrano le realtà assimilate dall'ombra. L'uomo senza forma chiede di radunare tutti.
   La guerra si combatte in città, nell'Aldoria perduta (un'Aldoria già presa dall'ombra: solo macerie), sui ponti fra
   le realtà e nel vuoto. In città e nell'Aldoria perduta i nemici escono tutti dalla fontana. Cadono il piccolo Tommaso, Aldric
   e Ugo. L'ombra, vinta, è il Viandante (l'uomo senza forma): lo infilza Malakar. Le sette gemme diventano il cristallo
   Phobes; poi i titoli di coda, i funerali e il trono nel vuoto. «Continua».
   Il motore è quello del Voxeliaverse (9.2), ma ogni passo dice in che zona si fa (z):
     t: 'film' (parte da solo entrando nella zona; dead: chi cade; end: l'ultimo), 'talk' (who), 'kill' (e: tipi,
     n: quanti in tutto, w: quanti insieme, sp: da dove escono), 'boss' (e).
   Le battaglie: uscendo dalla zona o morendo ripartono da capo (il conto torna a zero), senza perdere niente.
   Stato: P.a3 = {s: passo, kc: contati, got, dead: {tommaso, aldric, ugo}, fin, bp}. */
XSV.add('a3');
function a3O(){if(!P)return{s:0,kc:0,got:[],dead:{}};let o=P.a3;if(!o||typeof o!=='object')o=P.a3={s:0,kc:0,got:[],dead:{}};
  o.s=o.s|0;o.kc=o.kc|0;o.got=Array.isArray(o.got)?o.got:[];o.dead=o.dead&&typeof o.dead==='object'?o.dead:{};return o}
const a3On=()=>!!(P&&started&&th86Mode()&&!(typeof OW!=='undefined'&&OW.on)&&P.vv&&P.vv.fin);
const a3Fin=()=>!!(P&&P.a3&&P.a3.fin);
const a3Dead=id=>!!(P&&P.a3&&P.a3.dead&&P.a3.dead[id]);
// le zone della guerra (oltre alla città, al castello e al tempio, dove si parla)
const A3Z=['a3rovine','a3ponti','a3vuoto'];
const a3In=()=>a3On()&&!a3Fin()&&typeof Zk==='string'&&A3Z.includes(Zk);
// in guerra: dopo la crepa e prima della fine
const a3War=()=>a3On()&&!a3Fin()&&a3O().s>=1;
// i nemici delle ondate: realtà diverse a ogni battaglia (i modelli e l'ombra stanno in 8zzzzzzz_a3c_nemici.js)
const A3W1=['a3_cav','a3_sold','a3_spet'],A3W2=['a3_cav','a3_sold','a3_mago','a3_spet'],A3W3=['a3_mago','a3_spet','a3_corr','a3_cav'],A3W4=['a3_corr','a3_mago','a3_spet','a3_sold','a3_cav'];
const A3PORTA=[36,36];       // la crepa, al posto della fontana
/* ---- i passi ---- */
const A3S=[
 {t:'film',z:'town',film:'a3_crepa',ob:T88('Torna in piazza, ad Aldoria','Go back to the square, in Aldoria')},
 {t:'talk',z:'town',who:'senzaforma',at:[36,40],ob:T88('Parla con l\'uomo senza forma, alla crepa','Talk to the formless man, at the crack'),ti:T88('Raduna tutti','Gather everyone'),
  tx:T88('«L\'hai visto anche tu, nel prologo. Le isole che si spengono. L\'ombra che si allunga. Adesso è qui.\n\nQuesta crepa è una porta. Di là ci sono le realtà che l\'ombra ha già preso: non hanno più un nome, solo fame. Entreranno tutte da qui, dalla fontana.\n\nTi avevo detto che per te era presto. Non lo è più. Raduna tutti: il Re, suo fratello, la Regina, la guaritrice, il mercante. Chiunque sappia tenere un\'arma.\n\nPrima, però, tieni la piazza. Stanno già arrivando.»',
   '"You saw it too, in the prologue. The islands going out. The shadow stretching. Now it is here.\n\nThis crack is a door. On the other side are the realities the shadow has already taken: they no longer have a name, only hunger. They will all come in through here, through the fountain.\n\nI told you it was too early for you. It isn\'t any more. Gather everyone: the King, his brother, the Queen, the healer, the merchant. Anyone who can hold a weapon.\n\nFirst, though, hold the square. They are already coming."')},
 {t:'kill',z:'town',e:A3W1,n:12,w:5,sp:[A3PORTA],ob:T88('Tieni la piazza: le prime realtà escono dalla crepa','Hold the square: the first realities come out of the crack')},
 {t:'talk',z:'in_castle',who:'malakar_re',ob:T88('Parla con Re Malakar, al castello','Talk to King Malakar, at the castle'),ti:T88('Il Re','The King'),
  tx:T88('«Ho sentito la fontana cadere dalla sala del trono. Mille anni di pietra, giù in un respiro.\n\nHo passato vent\'anni a chiudere una bocca sola. Adesso me ne parli di centinaia.\n\nVa bene. Aldoria combatterà. Ma non con un re soltanto: scendi alle prigioni e porta su mio fratello. Gli darò io la sua spada.»',
   '"I heard the fountain fall from the throne room. A thousand years of stone, down in a single breath.\n\nI spent twenty years closing a single mouth. Now you tell me of hundreds.\n\nVery well. Aldoria will fight. But not with one king alone: go down to the prisons and bring my brother up. I will give him his sword myself."')},
 {t:'talk',z:'cas_prigioni',who:'aldric_p',ob:T88('Libera Aldric, nelle prigioni del castello','Free Aldric, in the castle prisons'),ti:T88('Il fratello','The brother'),
  tx:T88('«Mio fratello mi manda una spada? Dopo tutto quello che gli ho fatto?\n\nAlla fine della cella, la porta si apre. Malakar è lì, con la spada di Aldric in mano. Non dice niente: gliela porge dall\'impugnatura.\n\n«Combatti con me, fratello.»\n\nAldric la prende. Per un momento sembra di nuovo un re. «Una volta ho riso di te davanti a tutti. Non riderò più.»',
   '"My brother sends me a sword? After everything I did to him?\n\nAt the end of the cell, the door opens. Malakar is there, with Aldric\'s sword in his hand. He says nothing: he holds it out to him hilt first.\n\n"Fight with me, brother."\n\nAldric takes it. For a moment he looks like a king again. "Once I laughed at you in front of everyone. I will not laugh again."')},
 {t:'talk',z:'in_castle',who:'elara',at:[10,4],ob:T88('Parla con la Regina Elara, al castello','Talk to Queen Elara, at the castle'),ti:T88('La Regina','The Queen'),
  tx:T88('«L\'Abominio mi ha tenuta al buio per vent\'anni. So che cosa vuol dire essere presi da una cosa che ha fame.\n\nNon so tenere una spada. So tenere la gente insieme. Porterò le famiglie al castello, dietro le mura alte, e terrò le porte aperte per i feriti.\n\nE quando sarà finita, voglio esserci per contare chi torna.»',
   '"The Abomination kept me in the dark for twenty years. I know what it means to be taken by something that is hungry.\n\nI can\'t hold a sword. I can hold people together. I will bring the families to the castle, behind the high walls, and keep the gates open for the wounded.\n\nAnd when it is over, I want to be there to count who comes back."')},
 {t:'talk',z:'in_temple',who:'lia',ob:T88('Parla con la guaritrice Lia, al Tempio della Luce','Talk to Lia the healer, at the Temple of Light'),ti:T88('La guaritrice','The healer'),
  tx:T88('«Il primo giorno sei entrato qui con un graffio sul braccio e una spada di legno. Ti ho detto: torna quando vuoi.\n\nOggi torno io da te. Porto le bende, le pozioni e le mani.\n\nResto dietro di te. Se cadi, ti rialzo. È l\'unica magia che ho, ed è sempre bastata.»',
   '"On the first day you walked in here with a scratch on your arm and a wooden sword. I told you: come back whenever you like.\n\nToday I come to you. I\'m bringing bandages, potions and my hands.\n\nI\'ll stay behind you. If you fall, I\'ll pick you up. It\'s the only magic I have, and it has always been enough."')},
 {t:'talk',z:'town',who:'ugo',ob:T88('Parla con il mercante Ugo, alla sua bottega','Talk to Ugo the merchant, at his shop'),ti:T88('Il mercante','The merchant'),
  tx:T88('«Ah, eccoti. Sai che cosa ho pensato, quando è crollata la fontana? Ho pensato: chissà se il ragazzo ha comprato abbastanza pozioni.\n\nTi ho venduto la prima spada. Te la ricordi? Era storta, e tu eri contento lo stesso.\n\nTi vendo anche l\'ultima. Anzi no: questa te la regalo. E io vengo con te. Non ho mai lasciato un cliente da solo, figurati un amico.»',
   '"Ah, there you are. Do you know what I thought, when the fountain fell? I thought: I wonder if the lad bought enough potions.\n\nI sold you your first sword. Do you remember? It was crooked, and you were happy all the same.\n\nI\'ll sell you the last one too. No, wait: this one is a gift. And I\'m coming with you. I\'ve never left a customer alone, let alone a friend."')},
 {t:'talk',z:'town',who:'tommaso',ob:T88('Parla con il piccolo Tommaso','Talk to little Tommaso'),ti:T88('Il bambino','The boy'),
  tx:T88('«Vengo anch\'io! Ho la spada di legno, guarda. Ho fatto pratica tutti i giorni contro il pagliaio!\n\nL\'eroe si inginocchia e gli mette una mano sulla spalla: «No, Tommaso. Tu resti con la tua mamma, al castello. È un ordine del Campione di Aldoria.»\n\n«Ma gli eroi non restano mai a casa...»\n\nTommaso abbassa la spada. Annuisce. Non ti guarda negli occhi.',
   '"I\'m coming too! I\'ve got my wooden sword, look. I practised every day against the haystack!\n\nThe hero kneels and puts a hand on his shoulder: "No, Tommaso. You stay with your mum, at the castle. That\'s an order from the Champion of Aldoria."\n\n"But heroes never stay at home..."\n\nTommaso lowers the sword. He nods. He doesn\'t look you in the eye.')},
 {t:'film',z:'town',film:'a3_raduno',ob:T88('Il raduno: torna in piazza, davanti alla crepa','The gathering: go back to the square, in front of the crack')},
 {t:'kill',z:'town',e:A3W2,n:20,w:6,sp:[A3PORTA],ob:T88('Le mura di Aldoria: difendi la città','The walls of Aldoria: defend the city')},
 {t:'film',z:'town',film:'a3_tommaso',dead:'tommaso',ob:T88('Torna in piazza','Go back to the square')},
 {t:'kill',z:'a3rovine',e:A3W3,n:18,w:6,sp:[A3PORTA],ob:T88('L\'Aldoria perduta: entra nella crepa e respingi le realtà','The lost Aldoria: go into the crack and push back the realities')},
 {t:'film',z:'a3rovine',film:'a3_aldric',dead:'aldric',ob:T88('Torna nell\'Aldoria perduta','Go back to the lost Aldoria')},
 {t:'film',z:'a3ponti',film:'a3_ponti',ob:T88('I ponti fra le realtà: passa dalla crepa dell\'Aldoria perduta','The bridges between realities: go through the crack in the lost Aldoria')},
 {t:'kill',z:'a3ponti',e:A3W4,n:24,w:7,sp:[[6,6],[38,8],[8,36],[36,36]],ob:T88('Attraversa i ponti fra le realtà','Cross the bridges between realities')},
 {t:'film',z:'a3ponti',film:'a3_ugo',dead:'ugo',ob:T88('Torna sui ponti','Go back to the bridges'),
  tx:T88('«Ehi... non fare quella faccia. Avevi detto che ero troppo vecchio per le avventure, ricordi?\n\nIl primo giorno sei entrato nella mia bottega senza una moneta. Ti ho fatto credito. È stato il miglior affare della mia vita.\n\nNon ti ho mai detto che ero orgoglioso di te. Lo sono. Lo sono stato ogni giorno.\n\nAdesso vai. Chiudi la bottega per me... no, lasciala aperta. Che qualcuno abbia sempre un posto dove comprare la prima spada.»\n\nUgo sorride. Poi non sorride più.',
   '"Hey... don\'t make that face. You said I was too old for adventures, remember?\n\nOn the first day you walked into my shop without a single coin. I gave you credit. It was the best deal of my life.\n\nI never told you I was proud of you. I am. I was, every single day.\n\nNow go. Close the shop for me... no, leave it open. Let someone always have a place to buy their first sword."\n\nUgo smiles. Then he doesn\'t smile any more.')},
 {t:'film',z:'a3vuoto',film:'a3_vuoto',ob:T88('Il vuoto: in fondo ai ponti c\'è l\'ultima crepa','The void: at the end of the bridges is the last crack')},
 {t:'boss',z:'a3vuoto',e:'a3_ombra',at:[16,9],ob:T88('Sconfiggi l\'ombra','Defeat the shadow')},
 {t:'film',z:'a3vuoto',film:'a3_rivela',ob:T88('La rivelazione','The revelation')},
 {t:'film',z:'a3vuoto',film:'a3_malakar',ob:T88('Il colpo di Malakar','Malakar\'s strike')},
 {t:'film',z:'a3vuoto',film:'a3_giuramento',ob:T88('Il giuramento','The oath')},
 {t:'film',z:'a3vuoto',film:'a3_phobes',end:1,ob:T88('Le sette gemme','The seven gems')}];
const a3T=()=>a3On()&&!a3Fin()?A3S[a3O().s]||null:null;
const A3ZN={town:T88('Aldoria','Aldoria'),in_castle:T88('il castello','the castle'),cas_prigioni:T88('le prigioni','the prisons'),in_temple:T88('il Tempio della Luce','the Temple of Light'),a3rovine:T88('l\'Aldoria perduta','the lost Aldoria'),a3ponti:T88('i ponti fra le realtà','the bridges between realities'),a3vuoto:T88('il vuoto','the void')};
/* ---- le persone ---- */
// le persone dei dialoghi che non stanno già nella zona (l'uomo senza forma alla crepa, Elara al castello)
function a3Spot(x,y){x=Math.round(x);y=Math.round(y);for(let r=0;r<10;r++)for(let a=-r;a<=r;a++)for(let b=-r;b<=r;b++){if(Math.max(Math.abs(a),Math.abs(b))!==r)continue;const u=x+a,v=y+b;
  if(u<1||v<1||u>=N-1||v>=N-1||!WK(M[v][u])||M[v][u]===2||(DEC[v]&&DEC[v][u]))continue;
  if(ents.some(q=>Math.hypot(q.px-(u+.5),q.py-(v+.5))<.9&&(q.k==='npc'||q.k==='po'||q.a3x)))continue;return[u+.5,v+.5]}return null}
// chi è caduto non c'è più; Aldric, liberato, non è più in cella; l'uomo senza forma non sta sulla Riva in guerra
function a3Tidy(){if(!a3On())return;const o=a3O();
  ents=ents.filter(e=>{if(e.k!=='npc')return true;if(e.nid==='ugo'&&o.dead.ugo)return false;if(e.nid==='tommaso'&&o.dead.tommaso)return false;
    if(e.nid==='aldric_p'&&(o.dead.aldric||(o.s>4&&!a3Fin())))return false;if(e.nid==='senzaforma'&&(Zk==='vvriva'&&(a3War()||a3Fin())))return false;
    if(e.nid==='senzaforma'&&Zk==='town'&&!a3War())return false;return true})}
function a3Setup(){if(!a3On())return;ents=ents.filter(e=>!e.a3x);a3Tidy();const T=a3T();if(!T)return;
  try{a3Portali()}catch(x){console.warn('Atto III',x)}
  if(Zk!==T.z)return;
  if(T.t==='talk'&&!ents.some(e=>e.k==='npc'&&e.nid===T.who)){const a=T.at||[N>>1,N>>1],p=a3Spot(a[0],a[1]);if(p){const e=mkNpc(T.who,p[0]-.5,p[1]-.5);e.a3x=1;try{const m=npcModel(T.who,{},e);if(m)e.m=m}catch(_){}ents.push(e)}}
  if(T.t==='kill')a3Ondata();
  if(T.t==='boss'){const a=T.at||[N>>1,N>>1],p=a3Spot(a[0],a[1])||[a[0]+.5,a[1]+.5];const e=a3Mk(T.e,p[0]-.5,p[1]-.5);e.a3b=1;e.a3x=1;ents.push(e)}
  if(T.t==='film')a3FilmPresto()}
// un nemico con la forza che segue il livello dell'eroe
function a3Mk(t,x,y){const lv=ZZ.lv;ZZ.lv=Math.max(ZZ.lv|0,Math.min(60,(P.lv|0)));try{return mk(t,x,y)}finally{ZZ.lv=lv}}
// le ondate: al massimo w insieme, finché non sono usciti tutti gli n
// le caselle appena fuori dalla vasca della fontana (in città e nell'Aldoria perduta i nemici escono tutti da lì)
function a3Bordo(){if(typeof A3RUB==='undefined'||!A3RUB.size)return[];const L=[];for(const k of A3RUB){const x=k%N,y=(k/N)|0;for(const[a,b]of[[0,-1],[1,0],[0,1],[-1,0],[1,1],[-1,-1],[1,-1],[-1,1]]){const u=x+a,v=y+b,j=v*N+u;
  if(A3RUB.has(j)||L.includes(j)||u<1||v<1||u>=N-1||v>=N-1||!WK(M[v][u])||(DEC[v]&&DEC[v][u]))continue;L.push(j)}}return L}
function a3SpotFonte(i){const B=a3Bordo();for(let t2=0;t2<B.length;t2++){const j=B[(i*7+t2*3)%B.length],u=j%N,v=(j/N)|0;
  if(ents.some(q=>Math.hypot(q.px-(u+.5),q.py-(v+.5))<.8&&(q.k==='en'||q.k==='npc'||q.k==='a3po')))continue;return[u+.5,v+.5]}return null}
function a3Ondata(){const T=a3T(),o=a3O();if(!T||T.t!=='kill'||Zk!==T.z)return;const vivi=ents.filter(e=>e.k==='en'&&e.a3k&&e.hp>0).length;const fonte=(Zk==='town'||Zk==='a3rovine')&&a3Bordo().length;
  let fuori=o.kc+vivi,k=0;while(vivi+k<T.w&&fuori<T.n){const s=T.sp[(fuori+k)%T.sp.length],p=fonte?a3SpotFonte(fuori+k):a3Spot(s[0]+(k%3)-1,s[1]+((k>>1)%3)-1);if(!p)break;
    try{if(fonte)fx.push({k:'ring',x:p[0],y:p[1],r:.8,t:.5})}catch(_){}
    const e=a3Mk(T.e[(fuori+k)%T.e.length],p[0]-.5,p[1]-.5);e.a3k=1;e.a3x=1;e.al=1;ents.push(e);k++;if(fuori+k>=T.n)break}}
/* ---- avanzare ---- */
function a3Adv(){const o=a3O();o.s++;o.kc=0;o.got=[];save();tone(660,.1,'triangle');a3Setup();try{npcMarks();hud()}catch(_){}}
let A3FP=0;
function a3FilmPresto(){if(A3FP)return;A3FP=1;setTimeout(()=>{A3FP=0;a3FilmOra()},350)}
function a3FilmOra(){const T=a3T();if(!T||T.t!=='film'||Zk!==T.z||!started)return;const s=a3O().s;
  const dopo=()=>{if(a3O().s!==s)return;const o=a3O();if(T.dead){o.dead[T.dead]=1}
    if(T.end){a3Fine();return}
    const go=()=>{a3Adv()};if(T.tx){go();PA={ti:A3S[s].ob,sub:T88('Atto III','Act III'),tx:T.tx};pn('txt')}else go()};
  if(typeof FILMS!=='undefined'&&FILMS[T.film])filmPlay(T.film,dopo);else dopo()}
// l'ultimo filmato: il cristallo Phobes, i titoli, il dopo (8zzzzzzz_a3g_phobes.js e 8zzzzzzz_a3f_filmati.js lo completano)
function a3Fine(){const o=a3O();if(o.fin)return;o.fin=1;o.s=A3S.length;save();try{if(typeof a3Phobes==='function')a3Phobes()}catch(x){console.warn('Atto III',x)}
  const casa=()=>{try{irisGo(()=>load('town'))}catch(_){load('town')}};
  if(typeof a3Titoli==='function')a3Titoli(()=>{if(FILMS.a3_dopo)filmPlay('a3_dopo',()=>{if(typeof a3Continua==='function')a3Continua(casa);else casa()});else casa()});else casa()}
/* ---- i portali della guerra: la crepa in piazza, e sulla Riva / sui ponti quello per andare avanti e quello per tornare ---- */
function a3Portali(){if(!a3War())return;const T=a3T(),dove=T?T.z:'town',i=A3Z.indexOf(dove);
  const put=(x,y,to,n)=>{const p=a3Spot(x,y)||[x+.5,y+.5];ents.push({k:'a3po',a3x:1,to,n,px:p[0],py:p[1]})};
  if(Zk==='town')put(A3PORTA[0],A3PORTA[1]+2.5,i>=0?dove:'',T88('La crepa','The crack'));
  else if(A3Z.includes(Zk)){const j=A3Z.indexOf(Zk),rv=Zk==='a3rovine';put(rv?36:3,rv?41:3,'town',T88('La crepa per Aldoria','The crack to Aldoria'));if(i>j)put(rv?36:N-4,rv?30:N-4,A3Z[j+1],T88('La crepa più avanti','The crack further on'))}}
function a3Varca(e){if(!e.to){msg(T88('Dalla crepa arriva un vento freddo. Non è ancora il momento di entrare.','A cold wind comes from the crack. It isn\'t time to go in yet.'));return}
  const to=e.to;try{irisGo(()=>load(to))}catch(_){load(to)}}
ITK.add('a3po');
{const a0=act;act=function(e){if(e&&e.k==='a3po'){a3Varca(e);return}if(e&&e.k==='npc')A3SAY=null;return a0(e)}}
/* ---- le battaglie ---- */
{const k0=kill;kill=function(e){const rk=e&&e.a3k,rb=e&&e.a3b;k0(e);try{if(!a3On())return;const T=a3T();
  if(rk&&T&&T.t==='kill'){const o=a3O();o.kc++;if(o.kc%4===0||o.kc>=T.n)msg(T.ob+': '+o.kc+'/'+T.n);if(o.kc>=T.n){save();a3Adv();return}a3Ondata()}
  if(rb&&T&&T.t==='boss'){a3O().bp=[e.px,e.py];a3Adv()}}catch(x){console.warn('Atto III',x)}}}
// morire in una battaglia dell'atto: si riparte dall'inizio della battaglia, senza perdere niente
{const d0=die;die=function(){try{const T=a3T();if(started&&P&&T&&(T.t==='kill'||T.t==='boss')&&Zk===T.z){P.hp=P.mx;try{sceneDeath()}catch(_){}const z=Zk;a3O().kc=0;
  setTimeout(()=>{const go=()=>{load(z);msg(T88('Lia ti rialza: «Non ancora. Non qui.» La battaglia ricomincia.','Lia helps you up: "Not yet. Not here." The battle starts again.'))};try{irisGo(go)}catch(_){go()}},600);return}}catch(x){console.warn('Atto III',x)}return d0()}}
// entrando in una zona: la battaglia riparte da capo, le persone al loro posto, i filmati partono
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{if(!a3On())return r;const T=a3T();if(T&&T.t==='kill'&&T.z===k)a3O().kc=0;a3Setup();
  if(T&&T.z===k&&A3Z.includes(k))setTimeout(()=>{try{banner(T88('Atto III · La guerra delle realtà','Act III · The War of Realities'),A3ZN[k]||'','corona')}catch(_){}},400)}catch(x){console.warn('Atto III',x)}return r}}
// nelle zone della guerra niente missioni secondarie
{const q0=qAvail;qAvail=function(nid){if(a3In())return null;return q0(nid)}}
/* ---- l'obiettivo, il «!», i dialoghi ---- */
{const s0=storyObj;storyObj=function(sh){try{if(a3On()&&!a3Fin()){const T=a3T();if(T){const o=a3O();return T88('Atto III · {0}','Act III · {0}').replace('{0}',T.ob+(T.t==='kill'?' ('+o.kc+'/'+T.n+')':''))}}}catch(_){}return s0(sh)}}
{const m0=npcMarks;npcMarks=function(){m0();try{if(!a3On()||a3Fin())return;const T=a3T();for(const e of ents)if(e.k==='npc'&&T&&T.t==='talk'&&e.nid===T.who&&Zk===T.z)e.qm='!'}catch(_){}}}
let A3SAY=null;
function a3Talk(){const T=a3T();if(!T||T.t!=='talk'||Zk!==T.z)return;A3SAY={nid:T.who,s:a3O().s,pg:T.tx.split(/\n\n+/),i:0,ti:T.ti};if(PA&&PA.k==='npc')pn('npc')}
function a3Page(){const A=A3SAY;if(!A)return;if(A.i<A.pg.length-1){A.i++;if(PA&&PA.k==='npc')pn('npc');return}A3SAY=null;if(a3O().s===A.s)a3Adv();if(PA&&PA.k==='npc')pn('npc')}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e||!a3On()||a3Fin())return h;const T=a3T(),A=A3SAY;
  if(A&&e.nid===A.nid){h=a1Line(h,A.pg[A.i],'⚔ '+T88('Atto III','Act III')+' · '+A.ti);const last=A.i>=A.pg.length-1,lab=last?T88('Fine','Done'):T88('Continua','Continue')+' ▸';
    return h.replace(/<div class="dlgo">[\s\S]*$/,`<div class="dlgo"><button onclick="a3Page()">${esc(lab)}</button><span class="mu"> ${A.i+1}/${A.pg.length}</span></div>`)}
  if(T&&T.t==='talk'&&e.nid===T.who&&Zk===T.z)h=a2Ins(h,`<div class="qb a1qb"><b>⚔ ${esc(T88('Atto III','Act III'))}</b><p><i>${esc(T.ti)}</i></p><button onclick="a3Talk()">${esc(T88('Ascolta','Listen'))}</button></div>`)}catch(x){console.warn('Atto III',x)}return h}}
// il Diario: a che punto è la guerra
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{if(a3On()){const o=a3O(),n=Math.min(o.s,A3S.length);h+=`<h4>⚔ ${esc(T88('Atto III · La guerra delle realtà','Act III · The War of Realities'))}</h4><p class="mu">${a3Fin()?esc(T88('La guerra è finita. Abbiamo vinto. Ma a che prezzo.','The war is over. We won. But at what price.')):esc(T88('Passo {0} di {1}','Step {0} of {1}').replace('{0}',n+1).replace('{1}',A3S.length))}</p>`;
  const c=[['tommaso',T88('il piccolo Tommaso','little Tommaso')],['aldric',T88('Aldric','Aldric')],['ugo',T88('il mercante Ugo','Ugo the merchant')]].filter(([k])=>o.dead[k]).map(q=>q[1]);if(c.length)h+=`<p class="mu">🕯 ${esc(T88('Caduti','Fallen'))}: ${esc(c.join(', '))}</p>`}}catch(_){}return h}}
// l'oggetto dei portali
{const e0=ent;ent=function(e){if(!e||e.k!=='a3po')return e0(e);const f=Math.sin(t*3)*.5+.5,L=[[-.5,-.12,0,1,.24,.3,'#1a0a2a'],[-.42,-.06,.3,.84,.12,30+f*2,'#2a0a3a',1.2],[-.3,-.02,4,.6,.06,22,'#c8a8ff',1.5+f*.4],[-.12,.02,8,.24,.04,14,'#ffffff',1.9]];drawL(L,e.px,e.py,0)}}
[['Fine','Done'],['Continua','Continue'],['Ascolta','Listen'],['Atto III','Act III']].forEach(([a,b])=>T88(a,b));
