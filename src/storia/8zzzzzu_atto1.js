/* ================= 8.18: ATTO I — LE VOCI DI ALDORIA =================
   La Storia prima del Re Lich diventa un capitolo a passi, come l'Atto II: sette capitoli con i personaggi della città,
   ognuno apre il dungeon dopo. Dentro: le tre leggende (il culto dell'Occhio, il Vuoto, la guerra dei Fondatori), le
   apparizioni del Culto dell'Occhio che segue l'eroe, il Palazzo di Tolomino (8zzzzzv_tolomino.js) e la fase segreta
   del Ciambellano con la Gazzetta di Aldoria (8zzzzzw_ciambellano.js). P.st resta com'era.
   Lo stato sta in P.a1x: s (il passo, contato su tutti i capitoli), ch (capitoli finiti), cu (apparizioni viste),
   leg (leggende ascoltate), tol (segreti di Tolomino), np (la Gazzetta letta).
   Vale solo nella Storia giocata da soli: nel mondo condiviso i dungeon restano aperti e il capitolo non c'è.
   Le partite della Storia di prima della 8.18 (senza a1x) non si aprono più: si ricomincia da zero.
   TRADUZIONE: ogni testo passa da T88(italiano, inglese) (storia/8zzzzs_atto2.js). */
XSV.add('a1x');
const a1On=()=>!!(th86Mode()&&!NET.tm);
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
function a1Open(dg){if(!a1On())return true;const C=A1C.find(c=>c.dg===dg);return!C||!!a1Fix().ch[C.id]}
function a1Adv(){const c=a1Cur();if(!c)return;const C=A1C[c.c],T=C.passi[c.p],o=a1Fix();o.s++;o.kc=0;
  try{if(T.fine)T.fine()}catch(x){console.warn('atto I',x)}
  if(c.p===C.passi.length-1){o.ch[C.id]=1;const d=DG[C.dg];setTimeout(()=>banner(T88('Atto I · {0}','Act I · {0}').replace('{0}',C.ti),(d?T88('Si apre: {0}','Now open: {0}').replace('{0}',d.n):''),'pergamena'),400);jingle([67,72,76,79],.14,'triangle')}
  else tone(660,.1,'triangle');try{npcMarks();hud()}catch(_){}save()}
// il racconto del passo, poi si va avanti
function a1Say(T,then){PA={ti:T.ti,tx:T.tx};pn('txt');if(then)then()}
function a1Talk(){const T=a1T();if(!T||T.t!=='talk'||!a1Ready())return;cl();a1Say(T);a1Adv()}
/* ---- dove si aggancia al gioco ---- */
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{const T=a1T();if(e&&!e.slp&&T&&T.t==='talk'&&e.nid===T.who&&a1Ready()){const C=A1C[a1Cur().c];
    h=a2Ins(h,`<div class="qb a1qb"><b>📖 ${esc(T88('Atto I','Act I'))} · ${esc(C.ti)}</b><p><i>${esc(T.ti)}</i></p><button onclick="a1Talk()">${esc(T88('Ascolta','Listen'))}</button></div>`)}}catch(x){console.warn('atto I',x)}return h}}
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
