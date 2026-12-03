/* ================= 8.18: ATTO I — LE VOCI DI ALDORIA =================
   La Storia prima del Re Lich diventa un capitolo a passi, come l'Atto II: sette capitoli con i personaggi della città,
   ognuno apre il dungeon dopo. Dentro: le tre leggende (il culto dell'Occhio, il Vuoto, la guerra dei Fondatori), le
   apparizioni del Culto dell'Occhio che segue l'eroe, il Palazzo di Tolomino (8zzzzzv_tolomino.js) e la fase segreta
   del Ciambellano con la Gazzetta di Aldoria (8zzzzzw_ciambellano.js). P.st resta com'era.
   Lo stato sta in P.a1x: s (il passo, contato su tutti i capitoli), ch (capitoli finiti), cu (apparizioni viste),
   leg (leggende ascoltate), tol (segreti di Tolomino), np (la Gazzetta letta).
   9.0.2: vale anche collegati al server con un codice stanza (prima lì si spegneva e tornavano dialoghi, missioni e
   filmati della Storia vecchia). Nel mondo condiviso i dungeon restano aperti a tutti, per giocarci insieme.
   Le partite della Storia di prima della 8.18 (senza a1x) non si aprono più: si ricomincia da zero.
   TRADUZIONE: ogni testo passa da T88(italiano, inglese) (storia/8zzzzs_atto2.js). */
XSV.add('a1x');
const a1On=()=>!!th86Mode();
const a1Shared=()=>!!(typeof NET!=='undefined'&&NET.ok&&NET.code);
function a1Fix(){if(!P)return{s:0,ch:{},cu:{},leg:{},tol:{},np:0};let o=P.a1x;if(!o||typeof o!=='object')o=P.a1x={s:0,ch:{},cu:{},leg:{},tol:{},np:0};
  o.s=o.s|0;for(const k of['ch','cu','leg','tol'])if(!o[k]||typeof o[k]!=='object')o[k]={};o.np=o.np|0;return o}
{const n0=newP;newP=function(){const p=n0();p.a1x={s:0,ch:{},cu:{},leg:{},tol:{},np:0};return p}}
/* ---- le partite di prima della 8.18 ---- */
const A1OLD=T88('Voxelia 8.18 ha una Storia nuova dall\'inizio: le partite della Storia di prima non si possono continuare. Le schegge della Corona, Tomorrow e i tuoi mondi restano.',
  'Voxelia 8.18 has a brand new Story from the start: Story games from before can\'t be continued. The Crown splinters, Tomorrow and your worlds are kept.');
function a1OldShow(){let el=$('a1old');if(!el){el=document.createElement('div');el.id='a1old';document.body.appendChild(el)}
  el.innerHTML=`<div class="a1ob"><h3>📜 ${esc(T88('Una Storia nuova','A new Story'))}</h3><p>${esc(A1OLD)}</p><button onclick="$('a1old').hidden=true">${esc(T88('Comincia','Start'))}</button></div>`;el.hidden=false}
{const b0=begin;begin=function(d,s){if(s&&s.p&&!s.p.a1x){b0(d,null);a1OldShow();return}b0(d,s)}}
(function(){const st=document.createElement('style');st.textContent=`#a1old{position:fixed;inset:0;z-index:60;display:flex;align-items:center;justify-content:center;background:#000b}#a1old[hidden]{display:none}
.a1ob{width:min(480px,92vw);background:var(--pn,#1b2030);color:var(--fg,#e8ecf4);border:2px solid var(--ac,#f5b942);padding:14px 20px;text-align:center;box-shadow:0 10px 40px #0009}`;document.head.appendChild(st)})();

/* ================= i capitoli =================
   Ogni passo: who (chi parla) e z (dove sta) · t: 'talk' parlare · 'go' arrivare nella zona z · 'kill' sconfiggere n
   nemici e (in z o ovunque) · 'col' raccogliere n it dai nemici e · 'notte' essere in z di notte.
   ob: l'obiettivo sotto l'orologio · ti: il titolo del dialogo · tx: il racconto · req/rq: la condizione per cominciare
   il passo e cosa dire mentre si aspetta · fine: quello che succede alla fine del passo. */
const A1DG=['tana','cripta','piramide','cristallo','fucina','abisso','cittadella'];
const A1C=[
  {id:'c1',ti:T88('La strada del sud','The Southern Road'),dg:'tana',passi:[
    {t:'talk',who:'ciambellano',z:'in_castle',ob:T88('Il Ciambellano Orsino vuole parlarti, nella sala del trono','Chamberlain Orsino wants to speak with you, in the throne room'),ti:T88('Il benvenuto del Ciambellano','The Chamberlain\'s welcome'),
      tx:T88('«Benvenuto, benvenuto! Che onore. Sono Orsino, il Ciambellano: servo questa casa da così tanto tempo che ormai il Re mi chiama "di famiglia".\n\nPermettetemi un consiglio: in città gira gente che racconta storie. Sul Re, su di me, su cose che non esistono. Non date retta alle voci, eroe. Le voci sono come la nebbia: entrano dappertutto e non lasciano niente.\n\nIl Capitano Marcus, alla porta nord, ha un lavoro per voi. Io... vi terrò d\'occhio. Per proteggervi, s\'intende.»',
        '"Welcome, welcome! What an honour. I am Orsino, the Chamberlain: I have served this house for so long that the King now calls me "family".\n\nAllow me a word of advice: there are people in town who tell stories. About the King, about me, about things that don\'t exist. Don\'t listen to rumours, hero. Rumours are like fog: they get in everywhere and leave nothing behind.\n\nCaptain Marcus, at the north gate, has a job for you. I... will keep an eye on you. To protect you, of course."')},
    {t:'talk',who:'marcus',z:'town',ob:T88('Parla con il Capitano Marcus, alla porta nord','Talk to Captain Marcus, at the north gate'),ti:T88('I carri che non arrivano','The carts that never arrive'),
      tx:T88('«Tre carri in una settimana. Partono da Elmwood con la legna e il grano, e non arrivano. Niente sangue, niente ruote rotte: spariscono, carrettieri compresi.\n\nIo dico goblin. Il Consiglio dice lupi. Il Ciambellano dice di non far rumore. Va\' nella foresta, cerca le tracce dei carri e dimmi chi ha ragione.»',
        '"Three carts in one week. They leave Elmwood with timber and grain, and they never arrive. No blood, no broken wheels: they vanish, carters and all.\n\nI say goblins. The Council says wolves. The Chamberlain says not to make a fuss. Go into the forest, look for the cart tracks and tell me who\'s right."')},
    {t:'go',z:'forest',ob:T88('Cerca le tracce dei carri nella Foresta di Elmwood','Look for the cart tracks in the Elmwood Forest'),ti:T88('Le tracce nel fango','Tracks in the mud'),
      tx:T88('Sulla strada, nel fango, i solchi delle ruote piegano di colpo verso il folto. Intorno, impronte piccole e tante: piedi nudi con tre dita. Goblin. E in mezzo, ben chiara, l\'impronta di uno stivale da città.',
        'On the road, in the mud, the wheel ruts suddenly turn into the thicket. All around, many small footprints: bare feet with three toes. Goblins. And among them, very clear, the print of a city boot.')},
    {t:'kill',e:['goblin','arciere'],n:6,z:'forest',ob:T88('Sconfiggi i goblin che razziano la strada','Defeat the goblins raiding the road'),ti:T88('Predoni sulla strada','Raiders on the road'),
      tx:T88('L\'ultimo goblin lascia cadere un sacchetto: dentro ci sono monete d\'argento di Aldoria, nuove di zecca. Qualcuno, in città, li paga.','The last goblin drops a pouch: inside are silver coins from Aldoria, freshly minted. Someone, in town, is paying them.')},
    {t:'talk',who:'marcus',z:'town',ob:T88('Torna dal Capitano Marcus con quello che hai scoperto','Return to Captain Marcus with what you found'),ti:T88('Monete d\'argento','Silver coins'),
      tx:T88('«Monete della zecca reale, in mano ai goblin?» Marcus le fa girare tra le dita, e abbassa la voce. «Questo non lo dico al Consiglio. I carri li portano nella loro Tana, nel cuore della foresta: lì c\'è anche il primo frammento. La strada ora è aperta. E guardati le spalle, eroe: chi paga i goblin sa già come ti chiami.»',
        '"Royal mint coins, in goblin hands?" Marcus turns them between his fingers and lowers his voice. "I won\'t tell the Council this. They take the carts to their Den, in the heart of the forest: the first splinter is there too. The road is open now. And watch your back, hero: whoever pays the goblins already knows your name."')}]}];
const A1LOCK={tana:T88('Un\'ombra ti sbarra la strada: non sai ancora dove portano i carri. Parla con il Capitano Marcus, alla porta nord.','A shadow bars your way: you don\'t know yet where the carts are taken. Talk to Captain Marcus, at the north gate.'),
  cripta:T88('Il cancello del cimitero è chiuso con le catene. La Sacerdotessa Lia, al Tempio, sa perché.','The cemetery gate is chained shut. Priestess Lia, at the Temple, knows why.'),
  piramide:T88('Le sabbie coprono l\'ingresso della Piramide: senza la rotta giusta non lo troverai. Chiedi all\'Astronomo Tolomeo.','The sands cover the Pyramid entrance: without the right course you won\'t find it. Ask Astronomer Tolomeo.'),
  cristallo:T88('Le Caverne sono sepolte dalla neve. Al rifugio degli esploratori sanno da dove passare.','The Caverns are buried in snow. At the explorers\' refuge they know the way through.'),
  fucina:T88('Il calore della Fucina ti respinge: senza protezione non si entra. Il Fabbro Borin può forgiarla.','The heat of the Forge drives you back: without protection you can\'t get in. Smith Borin can forge it.'),
  abisso:T88('Il pozzo delle alghe è buio come la notte: senza il faro non si scende. Chiedi al Guardiano Anselmo.','The seaweed well is dark as night: without the lighthouse you can\'t go down. Ask Keeper Anselmo.'),
  cittadella:T88('Il portale non si è ancora aperto.','The portal hasn\'t opened yet.')};
/* ---- il passo attuale ---- */
function a1Cur(){if(!a1On()||!P||(P.st|0)<1)return null;let s=a1Fix().s;for(let c=0;c<A1C.length;c++){const L=A1C[c].passi;if(s<L.length)return{c,p:s};s-=L.length}return null}
const a1T=()=>{const c=a1Cur();return c?A1C[c.c].passi[c.p]:null};
const a1Ready=()=>{const T=a1T();return!!T&&(!T.req||T.req())};
function a1Obj(){const T=a1T();if(!T)return'';if(T.req&&!T.req())return T.rq||'';const o=a1Fix();return T.ob+(T.t==='kill'||T.t==='col'?' ('+(o.kc|0)+'/'+T.n+')':'')}
function a1Open(dg){if(!a1On()||a1Shared())return true;const C=A1C.find(c=>c.dg===dg);return!C||!!a1Fix().ch[C.id]}
function a1Adv(){const c=a1Cur();if(!c)return;const C=A1C[c.c],T=C.passi[c.p],o=a1Fix();o.s++;o.kc=0;
  try{if(T.fine)T.fine()}catch(x){console.warn('atto I',x)}
  if(c.p===C.passi.length-1){o.ch[C.id]=1;const d=DG[C.dg];setTimeout(()=>banner(T88('Atto I · {0}','Act I · {0}').replace('{0}',C.ti),(d?T88('Si apre: {0}','Now open: {0}').replace('{0}',d.n):''),'pergamena'),400);jingle([67,72,76,79],.14,'triangle')}
  else tone(660,.1,'triangle');try{npcMarks();hud()}catch(_){}save()}
// il racconto del passo, poi si va avanti
function a1Say(T,then){PA={ti:T.ti,tx:T.tx};pn('txt');if(then)then()}
/* 8.18.1: il racconto di un personaggio si legge nella sua finestra di dialogo, come le altre battute del gioco (ritratto,
   nome, macchina da scrivere), una pagina alla volta; il passo finisce con l'ultima pagina */
let A1SAY=null;
// la finestra di dialogo mette già le virgolette intorno alla battuta: si tolgono quelle del racconto che restano spaiate
// sulla pagina (un discorso lungo comincia su una pagina e finisce su un'altra) o che la chiudono tutta
function a1Unq(x){const n=(r)=>(x.match(r)||[]).length;
  const o=n(/«/g),c=n(/»/g);if(x.startsWith('«')&&(o>c||(o===1&&c===1&&x.endsWith('»'))))x=x.slice(1);if(/»$/.test(x)&&n(/»/g)>n(/«/g))x=x.slice(0,-1);
  const q=n(/["“”]/g);if(/^["“]/.test(x)&&(q%2===1||(q===2&&/["”]$/.test(x))))x=x.slice(1);if(/["”]$/.test(x)&&n(/["“”]/g)%2===1)x=x.slice(0,-1);return x.trim()}
function a1Talk(){const T=a1T();if(!T||T.t!=='talk'||!a1Ready()||!PA)return;A1SAY={nid:T.who,s:a1Fix().s,pg:T.tx.split(/\n\n+/),i:0,ti:T.ti,ch:A1C[a1Cur().c].ti};pn('npc')}
function a1Page(){const A=A1SAY;if(!A)return;if(A.i<A.pg.length-1){A.i++;pn('npc');return}A1SAY=null;if(a1Fix().s===A.s)a1Adv();if(PA&&PA.k==='npc')pn('npc')}
const a1Line=(h,say,ask)=>{let x=say;try{if(SET.lang!=='it')x=trText(say)}catch(_){}x=a1Unq(x.trim());// la finestra mette già le virgolette
  const q=ask?`<p class="dlgask">${esc(ask)}</p>`:'';
  return h.replace(/(<p class="dlgask">[\s\S]*?<\/p>)?<p class="dlgl nol" id="dlgl" data-t="[^"]*">[\s\S]*?<\/p>/,q+`<p class="dlgl nol" id="dlgl" data-t="${esc(x)}">${esc(x)}</p>`)};
/* ---- dove si aggancia al gioco ---- */
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{const T=a1T();if(e&&!e.slp&&T&&T.t==='talk'&&e.nid===T.who&&a1Ready()){const C=A1C[a1Cur().c];
    h=a2Ins(h,`<div class="qb a1qb"><b>📖 ${esc(T88('Atto I','Act I'))} · ${esc(C.ti)}</b><p><i>${esc(T.ti)}</i></p><button onclick="a1Talk()">${esc(T88('Ascolta','Listen'))}</button></div>`)}}catch(x){console.warn('atto I',x)}return h}}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{const A=A1SAY;if(A&&e&&e.nid===A.nid){h=a1Line(h,A.pg[A.i],'📖 '+T88('Atto I','Act I')+' · '+A.ch+' · '+A.ti);
      const last=A.i>=A.pg.length-1,lab=last?T88('Fine','Done'):T88('Continua','Continue')+' ▸';h=h.replace(/<div class="dlgo">[\s\S]*$/,`<div class="dlgo"><button onclick="a1Page()">${esc(lab)}</button><span class="mu"> ${A.i+1}/${A.pg.length}</span></div>`)}}catch(x){console.warn('atto I',x)}return h}}
{const m0=npcMarks;npcMarks=function(){m0();try{const T=a1T();if(T&&T.t==='talk'&&a1Ready())for(const e of ents)if(e.k==='npc'&&e.nid===T.who)e.qm='!'}catch(_){}}}
{const s0=storyObj;storyObj=function(sh){try{if(a1T())return T88('Atto I · {0}','Act I · {0}').replace('{0}',a1Obj())}catch(_){}return s0(sh)}}
{const l0=loadPost;loadPost=function(k){l0(k);try{const T=a1T();if(T&&T.t==='go'&&k===T.z&&a1Ready()){a1Say(T);a1Adv()}}catch(x){console.warn('atto I',x)}}}
{const q0=questKill;questKill=function(e){q0(e);try{const T=a1T();if(!T||(T.t!=='kill'&&T.t!=='col')||!a1Ready()||!e||!T.e.includes(e.t))return;if(T.z&&Zk.split('@')[0]!==T.z)return;
    if(T.t==='col'&&Math.random()>(T.ch||.6))return;const o=a1Fix();o.kc=(o.kc|0)+1;msg((T.it||T.ob)+': '+o.kc+'/'+T.n);if(T.t==='col')flt(e,'+'+T.it,'#7aff7a');if(o.kc>=T.n){a1Say(T);a1Adv()}}catch(x){console.warn('atto I',x)}}}
{const u0=upd;upd=function(dt){u0(dt);try{if(!started||!P)return;const T=a1T();if(T&&T.t==='notte'&&Zk===T.z&&nightK()>.5&&a1Ready()){a1Say(T);a1Adv()}}catch(_){}}}
// i dungeon chiusi: si entra solo con il capitolo finito
{const a0=act;act=function(e){try{if(e&&e.k==='po'&&a1On()){const dg=String(e.to).split('@')[0];if(A1DG.includes(dg)&&!a1Open(dg)){msg(A1LOCK[dg]);tone(150,.2);return}}}catch(_){}return a0(e)}}
// la Corona si riforgia solo alla fine del capitolo 7
{const s0=story;story=function(s){if(s===3&&a1On()&&P&&P.st===2&&!a1Fix().ch.c7){msg(T88('Il Re ha bisogno di tempo: prima c\'è ancora qualcosa da fare in città.','The King needs time: there is still something to do in town first.'));return}return s0(s)}}
// il capitolo nella Cronaca (K)
{const c0=X43P.cro48;if(c0)X43P.cro48=()=>{let h=c0();try{if(a1On()){const o=a1Fix(),L=A1C.map(C=>(o.ch[C.id]?'✔ ':'○ ')+C.ti).join(' · ');
    h=h.replace('<h4>Titoli</h4>',`<h4>${esc(T88('Atto I · Le voci di Aldoria','Act I · The Voices of Aldoria'))}</h4><p class="x43t">${esc(L)}${a1T()?'<br><b>'+esc(a1Obj())+'</b>':''}</p><h4>Titoli</h4>`)}}catch(_){}return h}}

/* ================= i capitoli 2–7 ================= */
const a1Has=dg=>()=>P.sh.includes(dg);
const a1RQ=dg=>T88('Recupera il frammento: {0}','Recover the splinter: {0}').replace('{0}',DG[dg]?DG[dg].n:dg);
A1C.push(
  {id:'c2',ti:T88('Le campane della notte','The Bells of the Night'),dg:'cripta',passi:[
    {t:'talk',who:'lia',z:'in_temple',req:a1Has('tana'),rq:a1RQ('tana'),ob:T88('La Sacerdotessa Lia ti cerca, al Tempio della Luce','Priestess Lia is looking for you, at the Temple of Light'),ti:T88('Campane senza campanaro','Bells without a bell-ringer'),
      tx:T88('«Da tre notti la campana del cimitero suona da sola, a mezzanotte. Il campanaro è morto vent\'anni fa. E ogni volta, al mattino, troviamo le tombe smosse.\n\nNon chiedo che tu combatta. Chiedo che tu guardi. Stanotte, al cimitero: dimmi cosa vedi.»',
        '"For three nights the cemetery bell has rung by itself, at midnight. The bell-ringer died twenty years ago. And every time, in the morning, we find the graves disturbed.\n\nI don\'t ask you to fight. I ask you to watch. Tonight, at the cemetery: tell me what you see."')},
    {t:'notte',z:'town',ob:T88('Veglia di notte vicino al cimitero, a sud-est della città','Keep watch at night near the cemetery, south-east of town'),ti:T88('La processione','The procession'),
      tx:T88('A mezzanotte la campana suona. Tra le lapidi passa una fila di figure incappucciate, ognuna con una candela nera. Non fanno rumore. Entrano nella cappella del cimitero una dopo l\'altra.\n\nQuando arrivi alla porta, dentro non c\'è nessuno. Solo cera nera sul pavimento, ancora calda.',
        'At midnight the bell rings. A line of hooded figures passes among the gravestones, each holding a black candle. They make no sound. They enter the cemetery chapel one after another.\n\nWhen you reach the door, there is no one inside. Only black wax on the floor, still warm.')},
    {t:'talk',who:'moreau',z:'town',ob:T88('Racconta al Moreau quello che hai visto','Tell the Moreau what you saw'),ti:T88('Candele nere','Black candles'),
      tx:T88('Il Moreau impallidisce. «Candele nere. Le ho già viste, da bambino, la sera prima della nebbia: alla casa del fabbricante di candele, ad Aldoria Vecchia.\n\nIn città lo chiamano il culto dell\'Occhio. Dicono che lo guidi il Ciambellano in persona. Il Re dice che sono chiacchiere da taverna. Io dico che chi ha visto quelle candele non ne parla più.\n\nNel Borgo delle Ceneri vive la Vecchia Ada: non se n\'è mai andata. Lei sa più di me. Ti apro il cancello ovest.»',
        'The Moreau goes pale. "Black candles. I\'ve seen them before, as a child, the evening before the fog: at the candlemaker\'s house, in Old Aldoria.\n\nIn town they call it the cult of the Eye. They say the Chamberlain himself leads it. The King says it\'s tavern gossip. I say that those who have seen those candles don\'t talk about them anymore.\n\nOld Ada lives in the Ash Borough: she never left. She knows more than I do. I\'ll open the west gate for you."'),
      fine:()=>{P.unl=P.unl||{};P.unl.rovine=1}},
    {t:'talk',who:'ada',z:'rovine',ob:T88('Trova la Vecchia Ada nel Borgo delle Ceneri (ovest)','Find Old Ada in the Ash Borough (west)'),ti:T88('Quelli che guardano','The ones who watch'),
      tx:T88('«Loro? Sono sempre stati qui. Prima della nebbia, dopo la nebbia. Non adorano il Re e non adorano la Luce: adorano quello che sta sotto.\n\nTi hanno già visto, sai. Ti hanno visto quando sei entrato in città. Non guardano mai chi non conta.\n\nVuoi la chiave del cimitero? Ce l\'ha la Sacerdotessa. Dille che la Vecchia Ada dice che è ora di aprire.»',
        '"Them? They\'ve always been here. Before the fog, after the fog. They don\'t worship the King and they don\'t worship the Light: they worship what lies below.\n\nThey\'ve already seen you, you know. They saw you when you entered the city. They never watch those who don\'t matter.\n\nYou want the cemetery key? The Priestess has it. Tell her Old Ada says it\'s time to open up."')},
    {t:'talk',who:'lia',z:'in_temple',ob:T88('Torna dalla Sacerdotessa Lia','Return to Priestess Lia'),ti:T88('La chiave del cimitero','The cemetery key'),
      tx:T88('«La Vecchia Ada... allora è vero.» Lia ti mette in mano una chiave arrugginita. «Sotto il cimitero c\'è la Cripta Dimenticata. Velka, la necromante, ha uno dei frammenti. Ma se sotto la città c\'è davvero qualcuno che prega al buio, eroe, non è Velka che devi temere.»',
        '"Old Ada... so it\'s true." Lia puts a rusty key in your hand. "Beneath the cemetery lies the Forgotten Crypt. Velka, the necromancer, holds one of the splinters. But if there really is someone praying in the dark beneath the city, hero, Velka is not the one you should fear."')}]},
  {id:'c3',ti:T88('Le stelle di Khem','The Stars of Khem'),dg:'piramide',passi:[
    {t:'talk',who:'astronomo',z:'in_osservatorio',req:a1Has('cripta'),rq:a1RQ('cripta'),ob:T88('L\'Astronomo Tolomeo ti aspetta all\'Osservatorio','Astronomer Tolomeo is waiting for you at the Observatory'),ti:T88('La rotta delle stelle','The course of the stars'),
      tx:T88('«La Piramide di Khem non si trova con le mappe: le sabbie la coprono e la scoprono come vogliono. Si trova con le stelle.\n\nAvevo un astrolabio di Khem, antichissimo. L\'ho prestato a una carovana, e la carovana non è mai tornata. Le bestie del deserto l\'avranno sparpagliata. Ma prima di partire, passa dall\'Archivio del castello: chiedi all\'Archivista Oreste delle carte del cielo di Khem.»',
        '"The Pyramid of Khem can\'t be found with maps: the sands cover and uncover it as they please. It\'s found with the stars.\n\nI had an astrolabe from Khem, very ancient. I lent it to a caravan, and the caravan never came back. The desert beasts must have scattered it. But before you leave, stop by the castle Archive: ask Archivist Oreste about the sky charts of Khem."')},
    {t:'talk',who:'archivista',z:'cas_archivio',ob:T88('Parla con l\'Archivista Oreste, nell\'Archivio del castello','Talk to Archivist Oreste, in the castle Archive'),ti:T88('I registri riordinati','The reordered registers'),
      tx:T88('«Le carte di Khem? Dovrebbero essere qui... e invece no. Come metà dei registri più vecchi: "riordinati", per ordine del Ciambellano.\n\nUna cosa però l\'ho salvata, nascosta in un libro di conti. Racconta dei Fondatori: quelli che fecero le gemme della Corona, più di mille anni fa. Si fecero la guerra tra loro. Alcune città finirono in rovina, altre crebbero sulle loro macerie. Perché fecero la Corona, nessuno l\'ha mai scritto. O qualcuno l\'ha cancellato.»',
        '"The Khem charts? They should be here... and they aren\'t. Like half the oldest registers: "reordered", by order of the Chamberlain.\n\nOne thing I did save, though, hidden inside an account book. It tells of the Founders: the ones who made the gems of the Crown, more than a thousand years ago. They waged war on each other. Some cities fell into ruin, others grew on their rubble. Why they made the Crown, no one ever wrote down. Or someone erased it."')},
    {t:'col',e:['scorpione','sciacallo'],it:T88('Pezzo dell\'astrolabio','Astrolabe piece'),n:3,z:'desert',ob:T88('Ritrova i pezzi dell\'astrolabio tra le bestie del Deserto di Khem','Recover the astrolabe pieces from the beasts of the Khem Desert'),ti:T88('L\'astrolabio di Khem','The Khem astrolabe'),
      tx:T88('Rimetti insieme i tre pezzi: l\'astrolabio scatta, e i suoi anelli si allineano da soli verso una stella che non conosci.','You put the three pieces back together: the astrolabe clicks, and its rings align by themselves towards a star you don\'t recognise.')},
    {t:'talk',who:'astronomo',z:'in_osservatorio',ob:T88('Riporta l\'astrolabio all\'Astronomo Tolomeo','Bring the astrolabe back to Astronomer Tolomeo'),ti:T88('La stella senza nome','The nameless star'),
      tx:T88('«Integro! E guarda dove punta...» Tolomeo resta in silenzio. «Questa stella non c\'è sulle mie carte. Sorge solo sopra Khem, e indica la Piramide. Vai, eroe: la strada ora è segnata.\n\nE se un giorno scoprissi chi ha strappato le carte di Oreste... dimmelo. Le stelle non si cancellano, ma chi le racconta sì.»',
        '"Intact! And look where it points..." Tolomeo falls silent. "This star isn\'t on my charts. It rises only above Khem, and it points to the Pyramid. Go, hero: the road is marked now.\n\nAnd if one day you find out who tore Oreste\'s charts... tell me. Stars can\'t be erased, but those who tell of them can."')}]},
  {id:'c4',ti:T88('Chi torna dal Vuoto','Those Who Return from the Void'),dg:'cristallo',passi:[
    {t:'talk',who:'veterano',z:'bar_dorm',req:a1Has('piramide'),rq:a1RQ('piramide'),ob:T88('Il Veterano Bruno chiede aiuto, nel dormitorio della caserma','Veteran Bruno asks for help, in the barracks dormitory'),ti:T88('Mio figlio Livio','My son Livio'),
      tx:T88('«Mio figlio Livio è sparito un mese fa, di guardia sui Picchi. Tre giorni fa è tornato. Stessa faccia, stessa voce. Ma non è lui.\n\nNon dorme. Dice di essere stato "nel Vuoto", e di aver visto il mondo crollare su se stesso, tutto, come un castello di carte. Ieri notte è scappato di nuovo verso i Picchi. Riportamelo, ti prego.»',
        '"My son Livio disappeared a month ago, on guard duty in the Peaks. Three days ago he came back. Same face, same voice. But it isn\'t him.\n\nHe doesn\'t sleep. He says he\'s been "in the Void", and that he saw the world collapse in on itself, all of it, like a house of cards. Last night he ran off towards the Peaks again. Bring him back to me, please."')},
    {t:'talk',who:'ilva',z:'in_rifugio',ob:T88('Chiedi di Livio al rifugio degli esploratori, sui Picchi Gelidi','Ask about Livio at the explorers\' refuge, in the Frozen Peaks'),ti:T88('Orme nella neve','Footprints in the snow'),
      tx:T88('«Un ragazzo con la divisa della Guardia? È passato stanotte, senza mantello, con questo freddo. Non tremava. Ha guardato la montagna e ha detto: "Da qui si vede tutto cadere."\n\nL\'ho visto salire verso il passo, fuori dal rifugio. Se lo trovi, portalo via di lì. Quel passo porta alle Caverne di Cristallo, e io so da dove si entra.»',
        '"A boy in a Guard uniform? He passed by last night, without a cloak, in this cold. He wasn\'t shivering. He looked at the mountain and said: "From here you can see everything fall."\n\nI saw him climb towards the pass, outside the refuge. If you find him, take him away from there. That pass leads to the Crystal Caverns, and I know where the way in is."')},
    {t:'talk',who:'a1_figlio',z:'peaks',ob:T88('Trova Livio sul passo dei Picchi Gelidi','Find Livio on the pass of the Frozen Peaks'),ti:T88('Quello che ha visto','What he saw'),
      tx:T88('Livio non si gira. «Lo sai che il mondo è fatto di cubi? Io li ho visti staccarsi. Uno dopo l\'altro, verso il cielo. Le torri, il porto, il castello. Poi il buio. Poi... tutto di nuovo, ma diverso.\n\nNel Vuoto non c\'è tempo. C\'era un uomo, però. Mi ha guardato come si guarda un errore. Ha detto che non dovevo vedere.»\n\nPoi si volta, e per un attimo è di nuovo un ragazzo spaventato. «Riportami da mio padre.»',
        'Livio doesn\'t turn around. "Did you know the world is made of cubes? I saw them come loose. One after another, towards the sky. The towers, the harbour, the castle. Then darkness. Then... everything again, but different.\n\nIn the Void there is no time. There was a man, though. He looked at me the way you look at a mistake. He said I wasn\'t supposed to see."\n\nThen he turns, and for a moment he\'s a frightened boy again. "Take me back to my father."'),
      fine:()=>{const e=ents.find(q=>q.nid==='a1_figlio');if(e)ents.splice(ents.indexOf(e),1)}},
    {t:'talk',who:'veterano',z:'bar_dorm',ob:T88('Riporta Livio dal Veterano Bruno','Bring Livio back to Veteran Bruno'),ti:T88('Sciocchezze, giusto?','Nonsense, right?'),
      tx:T88('Bruno stringe il figlio e non dice niente per molto tempo. «Il Re dice che le storie del Vuoto sono sciocchezze. Gente che si perde in montagna e torna con la testa fuori posto.\n\nSarà così. Dev\'essere così.» Ti guarda. «Ilva sa come si entra nelle Caverne. Te lo devo, eroe. Vai.»',
        'Bruno holds his son and says nothing for a long time. "The King says stories about the Void are nonsense. People who get lost in the mountains and come back with their heads out of place.\n\nIt must be so. It has to be so." He looks at you. "Ilva knows the way into the Caverns. I owe you, hero. Go."')}]},
  {id:'c5',ti:T88('Il metallo che pensa','The Thinking Metal'),dg:'fucina',passi:[
    {t:'talk',who:'ettore',z:'in_segheria',req:a1Has('cristallo'),rq:a1RQ('cristallo'),ob:T88('Il Capomastro Ettore ha trovato qualcosa, alla Segheria (Campi, est)','Master Builder Ettore found something, at the Sawmill (Fields, east)'),ti:T88('L\'ingranaggio','The cogwheel'),
      tx:T88('«L\'abbiamo trovato scavando le fondamenta del nuovo mulino, tre braccia sotto terra. Guarda: un ingranaggio di un metallo che non conosco. E si muove. Da solo. Gira piano, come se pensasse.\n\nSopra c\'è inciso un nome, in eldoriano: TOLOMINO. Il Fabbro Borin forse sa cos\'è. Portaglielo tu: io non lo tengo più in casa.»',
        '"We found it digging the foundations of the new mill, three arms\' lengths underground. Look: a cogwheel made of a metal I don\'t know. And it moves. By itself. It turns slowly, as if it were thinking.\n\nThere\'s a name engraved on it, in Eldorian: TOLOMINO. Smith Borin might know what it is. You take it to him: I won\'t keep it in my house any longer."')},
    {t:'talk',who:'borin',z:'in_smith',ob:T88('Porta l\'ingranaggio al Fabbro Borin','Bring the cogwheel to Smith Borin'),ti:T88('Magia e scienza','Magic and science'),
      tx:T88('Borin lo rigira tra le dita enormi. «Tolomino... mio nonno ne parlava. Un inventore di Aldoria Vecchia, tanti anni fa. Faceva macchine che andavano con la magia e con gli ingranaggi insieme: "tecnologia eldoriana", la chiamava. Viveva in un palazzo laggiù, oltre le mura.\n\nCon questo metallo posso forgiarti una protezione dal fuoco della Fucina. Ma mi serve pelliccia di yeti per foderarla: portamene tre, dai Picchi.»',
        'Borin turns it over in his huge fingers. "Tolomino... my grandfather spoke of him. An inventor from Old Aldoria, many years ago. He made machines that ran on magic and gears together: "Eldorian technology", he called it. He lived in a palace down there, beyond the walls.\n\nWith this metal I can forge you protection from the Forge\'s fire. But I need yeti fur to line it: bring me three, from the Peaks."')},
    {t:'col',e:['yeti','lupo_gelo'],it:T88('Pelliccia di yeti','Yeti fur'),n:3,z:'peaks',ob:T88('Raccogli pelliccia di yeti sui Picchi Gelidi','Gather yeti fur in the Frozen Peaks'),ti:T88('Pellicce','Furs'),
      tx:T88('Tre pellicce bianche, spesse come coperte. Borin ne sarà contento.','Three white furs, thick as blankets. Borin will be pleased.')},
    {t:'talk',who:'borin',z:'in_smith',ob:T88('Torna dal Fabbro Borin','Return to Smith Borin'),ti:T88('Il Manto di Brace','The Ember Mantle'),
      tx:T88('«Ecco fatto: il Manto di Brace. Con questo il calore della Fucina ti accarezza, invece di cuocerti.\n\nE senti questa: stanotte qualcuno ha provato a entrare in bottega. Non ha toccato l\'oro. Cercava l\'ingranaggio. Per fortuna dormo sopra l\'incudine.»',
        '"There you go: the Ember Mantle. With this the Forge\'s heat will caress you instead of cooking you.\n\nAnd listen to this: last night someone tried to get into the workshop. They didn\'t touch the gold. They were looking for the cogwheel. Luckily I sleep on top of the anvil."')}]},
  {id:'c6',ti:T88('La ballata dei Fondatori','The Ballad of the Founders'),dg:'abisso',passi:[
    {t:'talk',who:'cantastorie',z:'in_locanda',req:a1Has('fucina'),rq:a1RQ('fucina'),ob:T88('La Cantastorie Viola vuole cantarti una ballata, alla Locanda del porto','Storyteller Viola wants to sing you a ballad, at the harbour Inn'),ti:T88('La ballata','The ballad'),
      tx:T88('«Questa non la canto mai. Ma tu hai la faccia di chi deve sentirla.»\n\nViola canta piano: di sei signori che vennero dal mare e dalle stelle, che fecero sei luci e le misero in una corona; di come la corona li fece litigare, e il litigio diventò guerra, e la guerra bruciò le loro città. «E la settima luce non la volle nessuno, perché chi la guardava non tornava più lo stesso.»\n\n«Il guardiano del faro la conosceva tutta. Da quando il faro si spegne di notte, però, non scende più in paese.»',
        '"I never sing this one. But you have the face of someone who needs to hear it."\n\nViola sings softly: of six lords who came from the sea and the stars, who made six lights and set them in a crown; of how the crown made them quarrel, and the quarrel became war, and the war burned their cities. "And no one wanted the seventh light, because whoever looked at it never came back the same."\n\n"The lighthouse keeper knew it all. But since the lighthouse started going dark at night, he doesn\'t come down to the village anymore."')},
    {t:'talk',who:'anselmo',z:'in_faro',ob:T88('Sali al faro dal Guardiano Anselmo','Climb the lighthouse to Keeper Anselmo'),ti:T88('Il faro spento','The darkened lighthouse'),
      tx:T88('«Centoventi gradini e la lanterna spenta, ogni notte da una settimana. Qualcuno sale mentre dormo e la soffoca con la cera. Cera nera.\n\nSenza la luce del faro il pozzo delle alghe è un buco nel buio: nessuno può scendere nell\'Abisso. Resta di guardia stanotte, al porto. Io tengo accesa la lanterna.»',
        '"A hundred and twenty steps and the lantern out, every night for a week. Someone climbs up while I sleep and smothers it with wax. Black wax.\n\nWithout the lighthouse beam the seaweed well is a hole in the dark: no one can go down into the Abyss. Keep watch tonight, at the harbour. I\'ll keep the lantern lit."')},
    {t:'notte',z:'porto',ob:T88('Fai la guardia al porto di notte','Keep watch at the harbour at night'),ti:T88('Chi spegne la luce','Who puts out the light'),
      tx:T88('A notte fonda una figura con il cappuccio sale gli scogli verso il faro. Le corri dietro: si ferma, si gira, e sotto il cappuccio non vedi un volto. Solo il riflesso della lanterna.\n\nPoi salta in mare, e il mare non fa schizzi. La lanterna, sopra di te, resta accesa.',
        'In the dead of night a hooded figure climbs the rocks towards the lighthouse. You run after it: it stops, turns, and beneath the hood you see no face. Only the reflection of the lantern.\n\nThen it jumps into the sea, and the sea makes no splash. The lantern above you stays lit.')},
    {t:'talk',who:'ammiraglio',z:'porto',ob:T88('Racconta tutto all\'Ammiraglio Corvo, al porto','Tell everything to Admiral Corvo, at the harbour'),ti:T88('Il pozzo delle alghe','The seaweed well'),
      tx:T88('«Una figura senza faccia che salta in mare? Se lo dicesse un marinaio, gli toglierei il rum.» L\'Ammiraglio guarda il faro acceso. «Ma la luce è tornata, e questo conta. Il pozzo delle alghe è aperto: in fondo c\'è l\'Abisso, e il Leviatano.\n\nUn\'ultima cosa. Il Ciambellano ha chiesto di te, stamattina. Voleva sapere quanti frammenti hai. Io non gliel\'ho detto.»',
        '"A faceless figure that jumps into the sea? If a sailor told me that, I\'d take away his rum." The Admiral looks at the lit lighthouse. "But the light is back, and that\'s what matters. The seaweed well is open: at the bottom lies the Abyss, and the Leviathan.\n\nOne last thing. The Chamberlain asked about you this morning. He wanted to know how many splinters you have. I didn\'t tell him."')}]},
  {id:'c7',ti:T88('La Corona riforgiata','The Reforged Crown'),dg:'cittadella',passi:[
    {t:'talk',who:'ciambellano',z:'in_castle',req:()=>P.sh.length>=6,rq:T88('Recupera tutti e sei i frammenti della Corona','Recover all six splinters of the Crown'),ob:T88('Il Ciambellano Orsino ti aspetta nella sala del trono','Chamberlain Orsino is waiting for you in the throne room'),ti:T88('Datemi i frammenti','Give me the splinters'),
      tx:T88('«Sei. Tutti e sei.» Gli occhi di Orsino brillano. «Il Re riposa, eroe: è stanco, e queste cose... pesano. Date a me i frammenti. Li porterò io sull\'altare, con la dovuta cura.»\n\nTieni stretto il sacchetto. Il Ciambellano sorride, e il sorriso non arriva agli occhi. «Come volete. Ricordate solo che ogni corona ha bisogno di qualcuno che la tenga d\'occhio.»',
        '"Six. All six." Orsino\'s eyes shine. "The King is resting, hero: he is tired, and these things... weigh heavily. Give the splinters to me. I will carry them to the altar myself, with due care."\n\nYou hold the pouch tight. The Chamberlain smiles, and the smile doesn\'t reach his eyes. "As you wish. Just remember that every crown needs someone to keep an eye on it."')},
    {t:'talk',who:'re',z:'in_castle',ob:T88('Porta i sei frammenti al Re Aldric','Bring the six splinters to King Aldric'),ti:T88('Quello che dicono i vecchi libri','What the old books say'),
      tx:T88('Aldric guarda i frammenti a lungo, senza toccarli. «Ogni re di Aldoria ha portato questa Corona per proteggere la città. Mio padre, suo padre, fino al Primo.\n\nNei libri più vecchi della Biblioteca c\'è scritto che la Corona nasconde qualcosa di peggiore. Qualcosa che nessuno è mai riuscito a capire.» Ride, ma piano. «Favole per spaventare i principi. Ora, eroe, riforgiamola.»',
        'Aldric looks at the splinters for a long time, without touching them. "Every king of Aldoria has worn this Crown to protect the city. My father, his father, all the way back to the First.\n\nIn the oldest books of the Library it is written that the Crown hides something worse. Something no one has ever been able to understand." He laughs, but softly. "Fairy tales to frighten princes. Now, hero, let us reforge it."')}]});
/* ---- Livio, il figlio del veterano, sul passo dei Picchi ---- */
Object.assign(NPCS,{a1_figlio:{n:T88('Livio, il figlio del veterano','Livio, the veteran\'s son'),c:'#5a6a8a',hat:'#9aa4b8',ln:[T88('Da qui si vede tutto cadere.','From here you can see everything fall.')]}});
{const l0=loadPost;loadPost=function(k){l0(k);try{const T=a1T();if(k==='peaks'&&T&&T.who==='a1_figlio'&&!ents.some(e=>e.nid==='a1_figlio')){const g=ents.find(e=>e.k==='po'&&e.to==='town')||P;const[x,y]=nearFree((g.px|0)+3,(g.py|0)+2);ents.push(mkNpc('a1_figlio',x,y))}}catch(x){console.warn('atto I',x)}}}

/* ================= le tre leggende =================
   Domande nuove per i personaggi: si aprono quando il capitolo «dopo» è finito. Aldric le chiama voci di strada. */
const A1LEG=[
  {k:'culto',dopo:'c1',who:{
    re:[T88('Cos\'è il culto dell\'Occhio?','What is the cult of the Eye?'),T88('Voci di strada. C\'è chi vuole rovinare la reputazione di Orsino: è il mio Ciambellano da vent\'anni, ormai fa parte della famiglia reale. Candele nere, riti al buio... sono miti e leggende da taverna, eroe.','Street rumours. Some people want to ruin Orsino\'s reputation: he has been my Chamberlain for twenty years, he\'s part of the royal family by now. Black candles, rites in the dark... they are tavern myths and legends, hero.')],
    moreau:[T88('Cosa sai del culto dell\'Occhio?','What do you know about the cult of the Eye?'),T88('Che c\'era prima della nebbia, e c\'è ancora. Che nessuno sa chi ne fa parte: il fornaio, la guardia, il vicino. Che quando li vedi, loro ti hanno già visto da un pezzo.','That it was there before the fog, and it\'s still here. That nobody knows who belongs to it: the baker, the guard, the neighbour. That when you see them, they\'ve already seen you long before.')],
    ada:[T88('Chi sono quelli delle candele nere?','Who are the people with black candles?'),T88('Gente che sa aspettare. Mille anni, se serve. Non chiedermi cosa vogliono: chi l\'ha chiesto a loro non ha avuto il tempo di raccontarlo.','People who know how to wait. A thousand years, if need be. Don\'t ask me what they want: those who asked them didn\'t have time to tell.')]}},
  {k:'fondatori',dopo:'c2',who:{
    re:[T88('Chi erano i Fondatori?','Who were the Founders?'),T88('Quelli che costruirono la Corona, più di mille anni fa. Finirono per farsi la guerra a vicenda: alcune civiltà caddero in rovina, altre crebbero su se stesse. Perché crearono la Corona non lo sa nessuno, almeno fino a oggi. Ogni re l\'ha usata per proteggere Aldoria, e questo mi basta.','The ones who built the Crown, more than a thousand years ago. They ended up waging war on each other: some civilisations fell into ruin, others grew upon themselves. Why they created the Crown no one knows, at least not to this day. Every king has used it to protect Aldoria, and that\'s enough for me.')],
    archivista:[T88('Cosa dicono i registri dei Fondatori?','What do the registers say about the Founders?'),T88('Poco, e sempre meno. Un passo dice che fecero le sei gemme; un altro, più recente, che mille anni fa una fonditrice di Eldora le fuse nei sette cuori di un sigillo. Ma quale sigillo? Quelle pagine sono state "riordinate".','Little, and less and less. One passage says they made the six gems; another, more recent, that a thousand years ago a founder from Eldora fused them into the seven hearts of a seal. But which seal? Those pages have been "reordered".')],
    astronomo:[T88('I Fondatori conoscevano le stelle?','Did the Founders know the stars?'),T88('Le conoscevano tanto da camminarci in mezzo, dicono. Le loro mappe del cielo hanno stelle che io non trovo. O che non ci sono più.','They knew them well enough to walk among them, they say. Their sky maps have stars I can\'t find. Or that aren\'t there anymore.')]}},
  {k:'vuoto',dopo:'c3',who:{
    re:[T88('Cos\'è il Vuoto?','What is the Void?'),T88('Una storia che raccontano in pochi: dicono di esserci finiti dentro e di essere tornati persone completamente diverse. Dicono di aver visto futuri in cui il mondo crollava su se stesso. Sciocchezze, giusto?','A story few people tell: they say they fell into it and came back completely different people. They say they saw futures where the world collapsed in on itself. Nonsense, right?')],
    veterano:[T88('Cosa sai di chi torna dal Vuoto?','What do you know about those who return from the Void?'),T88('Che tornano in pochi. E che quei pochi non sognano più. Mio figlio dice che nel Vuoto c\'era un uomo che lo guardava come si guarda un errore.','That few come back. And that those few don\'t dream anymore. My son says that in the Void there was a man who looked at him the way you look at a mistake.')]}}];
let A1QS={id:'',k:'',q0:''};
const a1QasK=()=>{try{return JSON.stringify(QAS)}catch(_){return''}};
function a1Leg(id,i){const L=a1LegFor(id),q=L[i];if(!q)return;A1QS={id,k:q.k,q0:a1QasK()};a1Fix().leg[q.k]=1;save();if(PA&&PA.nid===id)pn('npc')}
function a1LegFor(id){const o=a1Fix();return A1LEG.filter(L=>L.who[id]&&(L.dopo?o.ch[L.dopo]:P&&P.st>=1))}
// le domande nuove entrano nell'elenco «Domande» del personaggio (o ne aprono uno), la risposta la dice lui, in alto
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!a1On()||!e||e.slp||A1SAY)return h;const L=a1LegFor(e.nid);if(!L.length)return h;
    if(A1QS.id&&A1QS.q0!==a1QasK())A1QS={id:'',k:'',q0:''};
    const bt=L.map((q,i)=>`<button onclick="a1Leg('${e.nid}',${i})"${A1QS.id===e.nid&&A1QS.k===q.k?' class="on"':''}>${esc(q.who[e.nid][0])}</button>`).join('');
    const k='<div class="qa">',i=h.indexOf(k);if(i>=0){const j=h.indexOf('</div>',i);h=h.slice(0,j)+bt+h.slice(j)}
    else{const x=`<h4><i class="vi" data-v="help"></i> ${esc(T88('Domande','Questions'))}</h4><div class="qa">${bt}</div>`,c='<button onclick="cl()">',j=h.lastIndexOf(c);h=j>=0?h.slice(0,j)+x+h.slice(j):h+x}
    const a=L.find(q=>A1QS.id===e.nid&&A1QS.k===q.k);if(a)h=a1Line(h,a.who[e.nid][1],T88('Hai chiesto: «{0}»','You asked: “{0}”').replace('{0}',a.who[e.nid][0]))}catch(x){console.warn('atto I',x)}return h}}
{const a0=act;act=function(e){if(e&&e.k==='npc'){A1QS={id:'',k:'',q0:''};A1SAY=null}return a0(e)}}

/* ================= il filmato dell'arrivo ================= */
FILMS.a1_arrivo={n:T88('Atto I · Le voci di Aldoria','Act I · The Voices of Aldoria'),mus:'town',L:[
  {d:7,st:'town',dusk:.25,cam:[[36.5,50,1.05],[38,42,1.3]],title:T88('ATTO I','ACT I'),sub:T88('Le voci di Aldoria','The Voices of Aldoria'),tt:3.4,
    tx:T88('Hai giurato davanti al Re. In piazza la gente ti guarda passare: c\'è chi sorride, chi abbassa la voce, chi si allontana in fretta.','You have sworn before the King. In the square people watch you go by: some smile, some lower their voices, some hurry away.'),
    act:[fA('hero',{hero:1,go:[[36.5,48],[38.5,42]],v:1,t0:.3}),fA('ar',{n:'araldo',p:[39.5,39.5],f:'hero'})]},
  {d:7,st:'in_castle',drop:['ciambellano'],cam:[[12.5,15,1.25],[12.5,13.6,1.55]],who:T88('Il Ciambellano Orsino','Chamberlain Orsino'),
    tx:T88('Dall\'alto del castello, qualcuno segue ogni tuo passo. «Un eroe nuovo» sussurra il Ciambellano. «Teniamolo d\'occhio.»','From high in the castle, someone follows your every step. "A new hero," whispers the Chamberlain. "Let us keep an eye on him."'),
    act:[fA('ci',{n:'ciambellano',p:[12.5,13.2],f:'S'})]}]};
/* 9.0.3: nella Storia nuova il giuramento e l'arrivo dell'Atto I sono UN filmato solo, «Il giuramento – Atto I»: alla fine del
   giuramento non si torna più al gioco per un attimo prima dell'Atto I. Il pezzo dell'Atto I riparte con la sua musica e il
   suo cartello «ATTO I». Chi lo vede lo segna come visti tutti e due (anche nell'elenco delle scene è uno solo). */
let A1GJ=null;
{const fg=filmGet;filmGet=function(id){if(id==='giuramento'&&a1On()&&FILMS.giuramento&&FILMS.a1_arrivo){const G=FILMS.giuramento,A=FILMS.a1_arrivo,k=G.L.length+'|'+A.L.length;
    if(!A1GJ||A1GJ.k!==k)A1GJ={k,n:T88('Il giuramento – Atto I','The Oath – Act I'),mus:G.mus,L:[...G.L,...A.L.map((q,i)=>i||q.mus?q:Object.assign({},q,{mus:A.mus}))]};return A1GJ}return fg(id)}}
{const m0=fMark;fMark=function(id){m0(id);if(id==='giuramento'&&a1On())m0('a1_arrivo')}}

/* ================= il Culto dell'Occhio ti osserva =================
   Una o due apparizioni per capitolo, solo mentre il capitolo è in corso. 'figura': un incappucciato che ti guarda da
   lontano e sparisce quando ti avvicini; 'oggetto': qualcosa che il culto ha lasciato, da leggere. Si vedono una volta
   sola e non bloccano mai un passo. quando: 'sera' (17–21), 'notte', 'giorno' o 'sempre'. */
const A1CU=[
  {id:'cu1',cap:'c1',z:'town',quando:'sera',tipo:'figura',tx:T88('Dalla fontana, una figura incappucciata ti guarda. Quando fai un passo verso di lei, non c\'è più.','From the fountain, a hooded figure is watching you. When you take a step towards it, it\'s gone.')},
  {id:'cu2',cap:'c2',z:'in_temple',quando:'sempre',tipo:'oggetto',ti:T88('Una candela nera','A black candle'),tx:T88('Sull\'altare della Luce qualcuno ha acceso una candela nera. Sotto c\'è un biglietto, scritto con cura: «Ti vediamo.»','On the altar of the Light someone has lit a black candle. Beneath it there\'s a note, written carefully: "We see you."')},
  {id:'cu3',cap:'c3',z:'cas_archivio',quando:'sempre',tipo:'oggetto',ti:T88('Pagine strappate','Torn pages'),tx:T88('Il libro di conti dove Oreste nascondeva la storia dei Fondatori è aperto sul tavolo. Le pagine sono state strappate, una per una. Al loro posto, una goccia di cera nera.','The account book where Oreste hid the story of the Founders lies open on the table. The pages have been torn out, one by one. In their place, a drop of black wax.')},
  {id:'cu4',cap:'c4',z:'peaks',quando:'sempre',tipo:'figura',tx:T88('Nella neve, lontano, una figura scura non lascia orme. Ti fissa. Poi il vento solleva la neve, e quando si posa non c\'è nessuno.','In the snow, far away, a dark figure leaves no footprints. It stares at you. Then the wind lifts the snow, and when it settles there is no one there.')},
  {id:'cu5',cap:'c5',z:'town',quando:'notte',tipo:'figura',tx:T88('Un incappucciato esce dalla bottega di Borin con qualcosa sotto il mantello. Lo insegui tra i vicoli: svolta un angolo e sparisce in una nube di fumo nero.','A hooded figure leaves Borin\'s workshop with something under its cloak. You chase it through the alleys: it turns a corner and vanishes in a cloud of black smoke.')},
  {id:'cu6',cap:'c6',z:'in_faro',quando:'sempre',tipo:'oggetto',ti:T88('Cera nera','Black wax'),tx:T88('Sul vetro della lanterna colano gocce di cera nera. Qualcuno ci ha inciso dentro, con un\'unghia, un occhio aperto.','Drops of black wax run down the lantern glass. Someone has scratched into it, with a fingernail, an open eye.')},
  {id:'cu7',cap:'c7',z:'in_castle',quando:'sempre',tipo:'figura',tx:T88('Tra le guardie della sala del trono ce n\'è una con il cappuccio al posto dell\'elmo. Nessun altro sembra notarla. Ti avvicini, e trovi solo un mantello vuoto per terra.','Among the throne room guards there\'s one with a hood instead of a helmet. No one else seems to notice. You get closer, and find only an empty cloak on the floor.')}];
const a1CuTime=q=>{const h=gHour();return q==='sempre'||(q==='sera'&&h>=17&&h<21)||(q==='notte'&&(h>=21||h<5))||(q==='giorno'&&h>=7&&h<18)};
function a1CuSpawn(){if(!a1On()||!started||!P)return;const c=a1Cur();if(!c)return;const cap=A1C[c.c].id,o=a1Fix(),k=Zk.split('@')[0];
  for(const q of A1CU){if(q.cap!==cap||q.z!==k||o.cu[q.id]||!a1CuTime(q.quando)||ents.some(e=>e.k==='a1cu'&&e.id===q.id))continue;
    const a=Math.random()*6.283,r=q.tipo==='figura'?6.5:3.5;const[x,y]=nearFree(Math.round(P.px+Math.cos(a)*r),Math.round(P.py+Math.sin(a)*r));
    ents.push({k:'a1cu',id:q.id,tipo:q.tipo,n:'',px:x+.5,py:y+.5,t0:t})}}
let A1CUT=0;
function a1CuTick(dt){if((A1CUT-=dt)<=0){A1CUT=1;a1CuSpawn()}
  for(const e of ents.filter(q=>q.k==='a1cu'&&q.tipo==='figura')){if(dist(e,P)<4){const q=A1CU.find(c=>c.id===e.id);ents.splice(ents.indexOf(e),1);
      if(cineOK())sparks(e.px,e.py,26,['#1a0a0a','#3a2a2a'],80);flash('#000000',.25,300);a1Fix().cu[e.id]=1;if(q)msg(q.tx);tone(110,.4,'sawtooth',.04);save()}}}
function a1CuRead(e){const q=A1CU.find(c=>c.id===e.id);if(!q)return;PA={ti:q.ti||'',tx:q.tx};pn('txt');ents.splice(ents.indexOf(e),1);a1Fix().cu[q.id]=1;tone(140,.5,'sawtooth',.04);save()}
{const u0=upd;upd=function(dt){u0(dt);try{if(started&&P&&a1On())a1CuTick(dt)}catch(x){console.warn('atto I, culto',x)}}}
{const l0=loadPost;loadPost=function(k){l0(k);A1CUT=.3}}
ITK.add('a1cu');
{const a0=act;act=function(e){if(e&&e.k==='a1cu'){if(e.tipo==='oggetto')a1CuRead(e);return}return a0(e)}}
// la figura: un mantello scuro senza volto; l'oggetto: una candela nera
const A1CUF=()=>{const w=Math.sin(t*2)*.03;return[[-.26,-.24,0,.52,.48,16,'#0e0a0c'],[-.22,-.2+w,16,.44,.4,10,'#141014'],[-.17,-.15,26,.34,.3,9,'#1a1418'],[-.1,.12,29,.2,.04,4,'#050305']]};
const A1CUO=()=>{const f=1+Math.sin(t*9)*.15;return[[-.05,-.05,0,.1,.1,4,'#141014'],[-.02,-.02,4,.04,.04,1.6*f,'#ffb04a',1.5]]};
{const e0=ent;ent=function(e){if(e&&e.k==='a1cu'){const al=Math.min(1,(t-(e.t0||0))/1.2);g.globalAlpha=al;drawL(e.tipo==='figura'?A1CUF():A1CUO(),e.px,e.py,0,0);g.globalAlpha=1;return}return e0(e)}}

/* ---- 8.18.1: i filmati della Storia si vedono in ogni partita ----
   Prima un filmato visto una volta non ripartiva più, in nessuna partita (l'elenco «già visto» era di tutto il gioco):
   ricominciando la Storia da zero i ricordi di Aldric e Malakar dei frammenti non si vedevano più. Ora nella Storia
   l'elenco è della partita (P.fsn); quello di tutto il gioco resta, e serve al menu per rivederli. */
XSV.add('fsn');
{const f0=filmOnce;filmOnce=function(id,after){if(MODE==='story'&&P&&started&&th86Mode()){P.fsn=P.fsn||{};if(SET.film===0||P.fsn[id]){if(after)after();return}P.fsn[id]=1;filmPlay(id,after);return}return f0(id,after)}}

/* ---- 8.18.1: Malakar avverte l'eroe ----
   Alla fine dei capitoli 2, 4 e 6 il Re Lich appare all'eroe, come un'ombra: non lo minaccia, lo avverte. L'eroe non
   sa ancora se fidarsi (la verità arriva solo con i 27 segreti). Aldric, intanto, è convinto che il fratello abbia
   ceduto al lato oscuro e abbia spezzato la Corona per prenderne il potere. */
const A1MK={c2:'a1_mk1',c4:'a1_mk2',c6:'a1_mk3'};
const a1Lich=(p,o)=>fA('lich',Object.assign({boss:'lich',p,f:'hero',s:1.05,free:1,in:[.4,1.6]},o||{}));
FILMS.a1_mk1={n:T88('Una voce nella nebbia','A voice in the fog'),mus:'notte',L:[
  {d:6,st:'town',night:.92,tint:'rgba(30,20,60,.35)',cam:[[50,30.5,1.3],[50,29.5,1.6]],
    tx:T88('Torni dal cimitero a notte fonda. La nebbia sale dalle pietre, e le lanterne del Tempio si spengono una dopo l\'altra.','You come back from the cemetery in the dead of night. Fog rises from the stones, and the Temple lanterns go out one after another.'),
    act:[fA('hero',{hero:1,go:[[50.5,33],[50.5,29.5]],v:.8,t0:.2})],fx:lt=>fMotes(50.5,29,lt,10,'#9a8acc',1.6,70)},
  {d:9,st:'town',night:.96,tint:'rgba(40,10,70,.45)',cam:[[50,28.5,1.6],[50,28,1.95]],who:'Malakar',
    tx:T88('«Mio fratello ti ha mandato a darmi la caccia. Ti ha detto che ho voluto il potere. Non ti ha detto cosa dorme sotto la sua città. Hai visto le candele nere, eroe: non sono mie. Guardati da chi prega al buio.»','"My brother sent you to hunt me down. He told you I wanted power. He didn\'t tell you what sleeps beneath his city. You saw the black candles, hero: they are not mine. Beware of those who pray in the dark."'),
    act:[fA('hero',{hero:1,p:[50.5,29.5],f:'lich'}),a1Lich([50.5,26.6],{out:[7.4,1.4]})],fx:lt=>fMotes(50.5,26.6,lt,18,'#c46bff',2,90)}]};
FILMS.a1_mk2={n:T88('Quello che ha visto Livio','What Livio saw'),mus:'peaks',L:[
  {d:6,st:'peaks',night:.8,tint:'rgba(20,30,70,.3)',cam:[[48,29,1.25],[48,28,1.5]],
    tx:T88('Livio dorme, finalmente. Tu no. Fuori dal rifugio la neve smette di cadere tutta insieme, come se il cielo trattenesse il fiato.','Livio sleeps, at last. You don\'t. Outside the refuge the snow stops falling all at once, as if the sky were holding its breath.'),
    act:[fA('hero',{hero:1,go:[[48.5,27],[48.5,29]],v:.7,t0:.3})]},
  {d:9.5,st:'peaks',night:.9,tint:'rgba(40,20,80,.42)',cam:[[48,30,1.55],[48,30.5,1.9]],who:'Malakar',
    tx:T88('«Il ragazzo ha visto la fine: il mondo che si stacca, cubo dopo cubo. Io l\'ho vista mille volte. Ogni frammento che porti ad Aldric la avvicina. Non mi crederai, non ancora. Ma quando dovrai scegliere, ricordati di questa notte.»','"The boy saw the end: the world coming loose, cube after cube. I have seen it a thousand times. Every splinter you bring to Aldric brings it closer. You won\'t believe me, not yet. But when you have to choose, remember this night."'),
    act:[fA('hero',{hero:1,p:[48.5,29],f:'lich'}),a1Lich([48.5,32],{out:[8,1.4]})],fx:lt=>fMotes(48.5,32,lt,18,'#9fd0ff',2,90)}]};
FILMS.a1_mk3={n:T88('Prima di colpire','Before you strike'),mus:'notte',L:[
  {d:6,st:'porto',night:.9,tint:'rgba(20,20,60,.3)',cam:[[47,41,1.2],[47,42,1.45]],
    tx:T88('Il faro è acceso. Sul molo non c\'è nessuno, ma il mare, per un momento, smette di fare rumore.','The lighthouse is lit. There is no one on the pier, but for a moment the sea stops making any sound.'),
    act:[fA('hero',{hero:1,go:[[45.5,40.5],[47,42]],v:.7,t0:.3})]},
  {d:10,st:'porto',night:.95,tint:'rgba(40,10,70,.45)',cam:[[47,42,1.55],[47.5,42.5,1.9]],who:'Malakar',
    tx:T88('«Cinque frammenti. Presto sei. Quando la Corona sarà intera, qualcosa sotto Aldoria aprirà gli occhi, e chi accende le candele nere lo sa: ti seguono da quando sei arrivato. Vieni nella Cittadella, se devi. Ma prima di colpire, ascolta.»','"Five splinters. Soon six. When the Crown is whole, something beneath Aldoria will open its eyes, and those who light the black candles know it: they have followed you since you arrived. Come to the Citadel, if you must. But before you strike, listen."'),
    act:[fA('hero',{hero:1,p:[47,42],f:'lich'}),a1Lich([48.5,44.5],{out:[8.5,1.4]})],fx:lt=>fMotes(48.5,44.5,lt,18,'#c46bff',2,90)}]};
{const a0=a1Adv;a1Adv=function(){const c=a1Cur(),C=c?A1C[c.c]:null,last=C&&c.p===C.passi.length-1;a0();try{const id=C&&last&&A1MK[C.id];if(id)setTimeout(()=>{if(started&&P)filmOnce(id,()=>{if(PA&&PA.tx)pn('txt')})},1800)}catch(_){}}}
A1LEG.unshift({k:'malakar',dopo:null,who:{
  re:[T88('Perché Malakar ha spezzato la Corona?','Why did Malakar shatter the Crown?'),T88('Per il potere. Da ragazzo voleva capire tutto; poi ha smesso di voler capire e ha cominciato a volere. Diceva che la Corona «tiene chiuso qualcosa»: scuse di chi aveva già scelto il buio. Quella notte l\'ho visto io, uscire dalla nebbia con i frammenti che gli volavano via dalle mani.','For power. As a boy he wanted to understand everything; then he stopped wanting to understand and started wanting. He said the Crown "keeps something shut": excuses of someone who had already chosen the dark. That night I saw him myself, coming out of the fog with the splinters flying from his hands.')],
  moreau:[T88('È stato davvero Malakar?','Was it really Malakar?'),T88('Il Re dice di sì. Io quella notte ero un bambino, e ricordo solo una cosa: un uomo con la veste da mago che bussava alle porte e gridava di scappare. Chi brucia una città non bussa prima.','The King says so. That night I was a child, and I remember only one thing: a man in a mage\'s robe knocking on doors and shouting at us to run. Those who burn a city don\'t knock first.')]}});
