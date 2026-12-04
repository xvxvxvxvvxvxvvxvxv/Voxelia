/* ================= 9.1 · IL VOXELIAVERSE: LE ALDORIE DEL «E SE...» =================
   Quattro realtà, una per pagina del libro della dimensione A502, ognuna costruita con la mappa di Aldoria di una
   versione vecchia del gioco (VVMAP, in 8zzzzv_mappe.js), ridisegnata con la grafica di oggi:
   - vv_ciamb  · «Il trono del Ciambellano» (e se l'eroe non fosse mai arrivato?)  · il villaggio della 2.0
   - vv_pietra · «La Regina di Pietra» (e se Elara non fosse scesa nella nebbia?)  · la città della 4.0
   - vv_thal   · «Thalassa sommersa» (e se Aldric avesse ascoltato il fratello?)   · la città con il fiume della 5.1
   - vv_occhi  · «La città degli occhi chiusi» (e se Malakar non avesse spezzato la Corona?) · la prima città grande della 6.0
   Le porte delle case e i cancelli portano in posti di un'altra epoca: sono murati. Una porta viola riporta alla Riva
   secca. Chi muore in una realtà si risveglia alla Riva secca, senza perdere niente. I capitoli sono più sotto. */
const VVRM={ciamb:'v20',pietra:'v40',thal:'v51',occhi:'v60'};
// i colori di ogni realtà: il cielo e una tinta sul terreno
const VVTINTA={ciamb:{bg:'#3a2a3a'},pietra:{bg:'#6a6e78'},thal:{bg:'#5a8ab8'},occhi:{bg:'#2a1a3a'}};
const VVTETTI=['#8a3a2a','#3a5a8a','#5a3a6a','#2a6a4a','#6a4a2a','#4a4a54','#a8402f','#2f6a4a'];
// i personaggi della 2.0 avevano solo un nome: si usano quelli di oggi
const VVOLDNPC={Mercante:'ugo',Guaritore:'lia'};
const VVMURO=T88('In questa realtà la porta è murata. Dall\'altra parte non c\'è niente: solo il rumore del fiume che non c\'è.','In this reality the door is walled up. On the other side there is nothing: only the sound of a river that isn\'t there.');
const VVOLTRE=T88('Oltre le mura c\'è solo il vuoto viola. Questa Aldoria finisce qui.','Beyond the walls there is only the purple void. This Aldoria ends here.');
function vvGen(r){return({H,gate,n})=>{const m=VVMAP[VVRM[r]];
  for(let y=0;y<n;y++)for(let x=0;x<n;x++){const c=+m.M[y][x];M[y][x]=c===3?0:c;const d=m.D[y][x];DEC[y][x]=d&&d!==' '?d:''}
  m.TB.forEach((b,i)=>H({x:b.x,y:b.y,w:b.w,h:b.h,st:b.st||undefined,wall:b.wall||['#c8b89a','#d8c8a0','#b8a890','#e0d0b0'][i%4],roof:b.roof||VVTETTI[i%VVTETTI.length],ht:b.ht||26,to:b.to?'vvmuro':undefined,dx:b.dx}));
  for(const[x,y]of m.gt){if(ents.some(e=>e.k==='po'&&(e.px|0)===x&&(e.py|0)===y))continue;const bordo=x<=1||y<=1||x>=n-2||y>=n-2;
    if(bordo)gate(x,y,'vvmuro',{lock:'vvmai',lockMsg:VVOLTRE});else ents.push(po(x,y,'vvmuro',{lock:'vvmai',lockMsg:VVMURO}))}
  for(const e of ents)if(e.k==='po'&&e.to==='vvmuro'){e.lock='vvmai';if(!e.lockMsg)e.lockMsg=VVMURO;e.n=''}
  // la porta viola di ritorno, accanto al punto di partenza
  const[sx,sy]=m.sp;let rx=sx,ry=sy;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1],[1,1],[-1,1],[2,0],[-2,0]]){const u=sx+a,v=sy+b;if(u>0&&v>0&&u<n-1&&v<n-1&&WK(M[v][u])&&!ents.some(e=>(e.px|0)===u&&(e.py|0)===v)){rx=u;ry=v;break}}
  ents.push(po(rx,ry,'vvriva',{st:'door',n:T88('La porta viola','The purple door')}));
  for(const[id0,x,y]of m.np){const id=VVOLDNPC[id0]||id0;if(NPCS[id]&&!ents.some(e=>e.nid===id))ents.push(mkNpc(id,x,y))}
  try{vvCapitolo(r)}catch(e){console.warn('Voxeliaverse',r,e)}
  return[sx,sy]}}
for(const r of VVR){const m=VVMAP[VVRM[r]];
  Z['vv_'+r]={n:VVPORTE[r].n,lv:20,N:m.N,a:m.col.a,b:m.col.b,o:m.col.o||'#8b8f99',bg:VVTINTA[r].bg,wl:m.col.o||'#8b8f99',wh:30,rd:['#a89a84','#9e917c'],gen:vvGen(r),dist:1,nolamp:1,mus:'vv_'+r,vvz:1,vvr:r}}
// la «zona» dietro le porte murate: non ci si entra mai (le porte hanno un lucchetto che non si apre)
Z.vvmuro={n:T88('Una porta murata','A walled door'),lv:0,N:9,int:1,bg:'#07050c',fl:'#3a2a3a',fl2:'#342634',wall:'#2a1e3a',lay:['#########','#.......#','#.......#','#.......#','####.####'],np:[],out:'vvriva'};
const vvIn=()=>typeof Zk==='string'&&Zk.startsWith('vv');
// nelle realtà nessuno offre missioni secondarie
{const q0=qAvail;qAvail=function(nid){if(vvIn())return null;return q0(nid)}}
// morire nel Voxeliaverse: ci si risveglia alla Riva secca, senza perdere niente
{const d0=die;die=function(){if(started&&P&&vvIn()){P.hp=P.mx;try{sceneDeath()}catch(_){}const da=Zk;setTimeout(()=>{irisGo(()=>load('vvriva',da));msg(T88('Ti risvegli sulla Riva secca. L\'uomo senza forma ti guarda: «Le Aldorie degli altri non perdonano.»','You wake up on the Dry Bank. The formless man is watching you: "Other people\'s Aldorias don\'t forgive."'))},600);return}return d0()}}

/* ---------- i capitoli (9.2): passi, obiettivi, dialoghi a pagine ---------- */
Object.assign(E,{
  vv_ciamb:{n:T88('Il Ciambellano dell\'Occhio','The Chamberlain of the Eye'),hp:1500,at:32,xp:1600,sp:1.6,r:4.5,cd:1.5,ag:14,boss:1,rng:'#d4af37',sum:'ombra',m:hum('#2a1a2a','#e0c8a8',1.8,[7,'#b0201a'])},
  vv_abom:{n:T88('L\'Abominio, mai fermato','The Abomination, never stopped'),hp:1900,at:34,xp:1800,sp:1.4,r:2.4,cd:1.6,ag:14,boss:1,slam:1,sum:'ombra',m:kraken('#4a2a5a',1.7)},
  vv_bocca:{n:T88('La bocca dell\'Occhio','The mouth of the Eye'),hp:1900,at:34,xp:1800,sp:1.3,r:2.4,cd:1.5,ag:14,boss:1,slam:1,sum:'uomo_pesce',m:kraken('#1a5a5a',1.8)},
  vv_aldric:{n:T88('Aldric, con l\'Occhio aperto','Aldric, with the Eye open'),hp:2200,at:38,xp:2200,sp:1.8,r:4.5,cd:1.4,ag:14,boss:1,slam:1,rng:'#c0282a',sum:'ombra',m:hum('#7a1a2a','#e8c8a0',1.9,[7,'#d4af37'])}});
E.vv_cieco={n:T88('Guardia cieca','Blind guard'),hp:260,at:18,xp:140,sp:1.9,r:1.3,cd:1.1,ag:12};
{const set=(k,f)=>{try{const m=f();if(m)E[k].m=m}catch(x){console.warn('modello',k,x)}};
  set('vv_cieco',()=>mHum({s:1.05,sk:'#c8a888',tp:'#5a1a2a',lg:'#2a1a1a',ey:'#3a1a1a',x:[['hd',-.1,.13,25,.2,.02,.6,'#1a1a1a'],...WP.spear('#8a8a92')]}));
  set('vv_ciamb',()=>npcModel('ciambellano',{},{px:1,py:1}));
  set('vv_aldric',()=>{const m=npcModel('re',{},{px:1,py:1});if(m&&Array.isArray(m)){m.push([-.05,.12,40,.1,.04,3,'#ff2a2a',1.8])}return m})}
// lo stato di un capitolo: P.vv.c[r]={s:passo,kc:contati,got:[raccolti],v:2}; quello della 9.1 (senza v:2) si azzera
function vvC(r){const o=vvO();if(!o.c||typeof o.c!=='object')o.c={};let c=o.c[r];if(!c||typeof c!=='object'||c.v!==2)c=o.c[r]={s:0,kc:0,got:[],v:2};
  c.s=c.s|0;c.kc=c.kc|0;c.got=Array.isArray(c.got)?c.got:[];return c}
const vvR=()=>ZZ&&ZZ.vvr;
function vvT(r){r=r||vvR();if(!r||!VVS[r])return null;return VVS[r][vvC(r).s]||null}
// i passi di ogni realtà. t: talk (chi), go (dove), col (oggetti da prendere), kill (ondata), look (da leggere), boss, page
const VVS={
 ciamb:[
  {t:'talk',who:'ugo',ob:T88('Parla con il mercante Ugo','Talk to Ugo the merchant'),ti:T88('Un pellegrino','A pilgrim'),
   tx:T88('«Un pellegrino? Non ne passano da anni. Mettiti al riparo prima del tramonto: di notte qui si cammina solo con una candela nera in mano.\n\nIl vecchio Re è morto aspettando un eroe. Ogni mattina mandava un ragazzo sulla strada del sud a guardare. Non è mai venuto nessuno.\n\nAdesso comanda il Ciambellano, e il tempio è suo. Se cerchi qualcuno che parli ancora della Luce, prova con la guaritrice. Sta zitta, ma ricorda.»',
     '"A pilgrim? None have come through for years. Get under cover before sunset: at night here you only walk with a black candle in your hand.\n\nThe old King died waiting for a hero. Every morning he sent a boy out onto the south road to look. No one ever came.\n\nNow the Chamberlain rules, and the temple is his. If you want someone who still speaks of the Light, try the healer. She keeps quiet, but she remembers."')},
  {t:'talk',who:'lia',ob:T88('Parla con la guaritrice Lia','Talk to Lia the healer'),ti:T88('Le candele bianche','The white candles'),
   tx:T88('«Tu non porti una candela nera. Allora non sei dei loro.\n\nQuando il Ciambellano ha preso il tempio, ho nascosto le ultime tre candele bianche della Luce, nel villaggio. Se si accendono tutte e tre davanti al tempio, il culto non può restare dentro.\n\nTrovale. Una vicino a una casa, una nell\'erba alta, una dove nessuno guarda mai: in basso.»',
     '"You aren\'t carrying a black candle. So you aren\'t one of them.\n\nWhen the Chamberlain took the temple, I hid the last three white candles of the Light, here in the village. If all three are lit in front of the temple, the cult can\'t stay inside.\n\nFind them. One near a house, one in the tall grass, one where nobody ever looks: down low."')},
  {t:'col',n:3,it:T88('Candela bianca','White candle'),ob:T88('Trova le 3 candele bianche della Luce','Find the 3 white candles of the Light'),at:[[4,8],[20,14],[9,20]],
   tx:T88('Le tre candele bianche si accendono da sole, una dopo l\'altra. Dalla porta del tempio esce un urlo, poi il rumore di molti passi.','The three white candles light by themselves, one after another. A scream comes from the temple door, then the sound of many footsteps.')},
  {t:'kill',e:'cult_adepto',n:8,at:[19,8],ob:T88('Sconfiggi i guardiani del culto davanti al tempio','Defeat the cult guardians in front of the temple'),
   tx:T88('L\'ultimo guardiano cade sui gradini. La porta del tempio è aperta, e dentro, su un leggio, c\'è un libro rilegato in nero.','The last guardian falls on the steps. The temple door is open, and inside, on a lectern, there is a book bound in black.')},
  {t:'look',at:[19,7],ob:T88('Leggi il registro del culto, nel tempio','Read the cult\'s register, in the temple'),ti:T88('Il registro del culto','The cult\'s register'),
   tx:T88('Pagine e pagine di nomi, e accanto a ogni nome una data. In fondo, con un inchiostro più scuro: «Re Aldric. Il veleno nel vino della sera, una goccia al giorno, perché sembri l\'attesa a ucciderlo. Stanotte alla fontana, per chiudere il conto con l\'Occhio.»',
     'Pages and pages of names, and next to each name a date. At the end, in darker ink: "King Aldric. Poison in his evening wine, one drop a day, so that it looks as if the waiting killed him. Tonight at the fountain, to settle the account with the Eye."')},
  {t:'go',at:[12,13],ob:T88('Vai alla fontana e aspetta','Go to the fountain and wait'),film:'vv_ciamb_m',
   tx:T88('Il Ciambellano è alla fontana, e parla con l\'acqua come si parla a qualcuno: «Nessun eroe, come ti avevo promesso. La Corona resta in sei pezzi, e il regno è tuo.» Poi alza gli occhi. E ti vede.','The Chamberlain is at the fountain, talking to the water the way you talk to someone: "No hero, as I promised you. The Crown stays in six pieces, and the kingdom is yours." Then he looks up. And he sees you.')},
  {t:'boss',e:'vv_ciamb',at:[12,14],ob:T88('Sconfiggi il Ciambellano dell\'Occhio','Defeat the Chamberlain of the Eye')},
  {t:'page',ob:T88('Prendi la pagina del libro A502','Take the page of the book A502')}],
 pietra:[
  {t:'talk',who:'marcus',ob:T88('Parla con il Capitano Marcus','Talk to Captain Marcus'),ti:T88('In nome della Regina','In the name of the Queen'),film:'vv_pietra_m',
   tx:T88('«Fermo. Uno straniero che guarda i pozzi è uno straniero che vuole aprirli.\n\nLa Regina è stata chiara: niente pozzi, niente cantine, niente domande. Sei in arresto.\n\nNon guardarmi così. Anch\'io avevo un figlio, ad Aldoria Vecchia.»',
     '"Halt. A stranger who looks at the wells is a stranger who wants to open them.\n\nThe Queen was clear: no wells, no cellars, no questions. You are under arrest.\n\nDon\'t look at me like that. I had a son too, in Old Aldoria."')},
  {t:'talk',who:'tommaso',ob:T88('Parla con Tommaso, fuori dalla cella','Talk to Tommaso, outside the cell'),ti:T88('Il bambino con la chiave','The boy with the key'),
   tx:T88('«Ssst. Ho preso la chiave dalla cintura del Capitano mentre dormiva. Non lo dire a nessuno.\n\nTu sei quello che parlava dei pozzi, vero? Io li sento, la notte. Chiamano. Chiamano un nome, Nella, Nella. Ma qui non c\'è nessuna Nella.\n\nVai ad ascoltarli anche tu. Così non sono l\'unico.»',
     '"Shh. I took the key off the Captain\'s belt while he was sleeping. Don\'t tell anyone.\n\nYou\'re the one who was talking about the wells, right? I hear them, at night. They call. They call a name, Nella, Nella. But there\'s no Nella here.\n\nGo and listen to them too. Then I won\'t be the only one."')},
  {t:'col',n:3,it:T88('Pozzo ascoltato','Well listened to'),ob:T88('Ascolta le voci nei 3 pozzi murati','Listen to the voices in the 3 walled wells'),at:[[14,16],[30,14],[38,30]],kind:'pozzo',
   tx:T88('Dal terzo pozzo la voce è più chiara: sono bambini. Contano, come si conta a nascondino. Sono arrivati a ventimila.','From the third well the voice is clearer: they are children. They are counting, the way you count at hide-and-seek. They have reached twenty thousand.')},
  {t:'talk',who:'elara',ob:T88('Vai dalla Regina Elara, davanti al castello','Go to Queen Elara, in front of the castle'),ti:T88('La Regina di Pietra','The Stone Queen'),
   tx:T88('«Li hai sentiti. Lo so. Tutti li sentono, prima o poi.\n\nLa notte della nebbia avevo la mano sulla porta delle cantine. Non sono scesa. Ho scelto la città, e i bambini sono rimasti sotto. Da allora non apro più niente.\n\nTi proibisco di aprire quei pozzi. Ti proibisco di farmi sentire di nuovo quanto avevo torto.»',
     '"You heard them. I know. Everyone hears them, sooner or later.\n\nOn the night of the fog I had my hand on the cellar door. I didn\'t go down. I chose the city, and the children stayed below. Since then I open nothing.\n\nI forbid you to open those wells. I forbid you to make me hear again how wrong I was."')},
  {t:'talk',who:'nino',ob:T88('Parla con il Pescatore Nino','Talk to Nino the fisherman'),ti:T88('Il piccone','The pickaxe'),
   tx:T88('«La Regina ha detto di no, eh? Lo dice a tutti.\n\nTieni. È il piccone di mio padre: ha murato lui il pozzo grande, in piazza, e non ha più dormito una notte intera.\n\nSe lo apri, quello che c\'è sotto uscirà. Ma almeno smetterà di contare.»',
     '"The Queen said no, eh? She says it to everyone.\n\nHere. It\'s my father\'s pickaxe: he walled up the big well, in the square, and never slept a whole night again.\n\nIf you open it, whatever is down there will come out. But at least it will stop counting."')},
  {t:'kill',e:'sepolto88',n:8,at:[24,24],ob:T88('Apri il pozzo grande e affronta ciò che esce','Open the big well and face what comes out'),
   tx:T88('Le ombre si sciolgono nella luce del giorno. Dal fondo del pozzo, però, sale un respiro enorme, e la piazza trema.','The shadows melt in the daylight. From the bottom of the well, though, rises an enormous breath, and the square shakes.')},
  {t:'boss',e:'vv_abom',at:[24,25],ob:T88('Sconfiggi l\'Abominio','Defeat the Abomination')},
  {t:'page',ob:T88('Prendi la pagina del libro A502','Take the page of the book A502')}],
 thal:[
  {t:'talk',who:'araldo',ob:T88('Parla con l\'Araldo della Piazza','Talk to the Herald of the Square'),ti:T88('Il balcone dei due Re','The balcony of the two Kings'),
   tx:T88('«Udite, udite! Oggi Aldoria festeggia trent\'anni di pace sotto i suoi due Re!\n\nUno straniero? Ancora meglio: i Re vogliono conoscere tutti quelli che arrivano. Davanti al castello, al balcone. Su, su!\n\nE mi raccomando: non parlare di Thalassa. Porta male.»',
     '"Hear ye, hear ye! Today Aldoria celebrates thirty years of peace under its two Kings!\n\nA stranger? Even better: the Kings want to meet everyone who arrives. In front of the castle, at the balcony. Come on, come on!\n\nAnd please: don\'t talk about Thalassa. It\'s bad luck."')},
  {t:'go',at:[5,11],ob:T88('Vai al balcone dei due Re, davanti al castello','Go to the balcony of the two Kings, in front of the castle'),film:'vv_thal_m',
   tx:T88('Aldric e Malakar sorridono alla folla, fianco a fianco. Ma quando la festa si sposta, Malakar guarda il mare, e il sorriso gli scivola via.','Aldric and Malakar smile at the crowd, side by side. But when the celebration moves on, Malakar looks at the sea, and the smile slides off his face.')},
  {t:'col',n:5,it:T88('Relitto di Thalassa','Wreck of Thalassa'),ob:T88('Raccogli 5 relitti sulla riva del fiume','Collect 5 wrecks on the river bank'),riva:1,kind:'relitto',
   tx:T88('Cinque pezzi di legno verde giada, con il segno del serpente piumato. Sono tutti caldi, come se fossero appena usciti da un incendio sott\'acqua.','Five pieces of jade-green wood, with the sign of the feathered serpent. They are all warm, as if they had just come out of a fire under water.')},
  {t:'talk',who:'moreau',ob:T88('Porta i relitti al Moreau','Take the wrecks to the Moreau'),ti:T88('La lettera mai spedita','The letter never sent'),
   tx:T88('«Qui nessuno mi chiama "il Moreau": ho ancora il mio nome, e una casa. Malakar ci ha svegliati in tempo, la notte della nebbia.\n\nQuesti li ho visti anch\'io, la mattina dopo. E ho trovato questa, nel cestino della biblioteca. Una lettera di Malakar al fratello: «Abbiamo salvato Aldoria e condannato Thalassa. L\'Occhio non dorme: ha solo cambiato porta.»\n\nNon l\'ha mai spedita. Forse perché il fratello lo sapeva già.»',
     '"Here nobody calls me "the Moreau": I still have my name, and a house. Malakar woke us in time, the night of the fog.\n\nI saw these too, the morning after. And I found this, in the library\'s wastebasket. A letter from Malakar to his brother: "We saved Aldoria and doomed Thalassa. The Eye doesn\'t sleep: it has only changed doors."\n\nHe never sent it. Maybe because his brother already knew."')},
  {t:'kill',e:'uomo_pesce',n:10,riva:1,ob:T88('Difendi la riva dagli uomini-pesce','Defend the bank from the fish-men'),
   tx:T88('L\'ultimo uomo-pesce torna nell\'acqua senza un rumore. Sulla riva, ad aspettarti, c\'è Malakar.','The last fish-man slips back into the water without a sound. On the bank, waiting for you, is Malakar.')},
  {t:'talk',who:'malakar_p',ob:T88('Parla con Malakar, sulla riva','Talk to Malakar, on the bank'),ti:T88('La campana di giada','The jade bell'),
   tx:T88('«Mio fratello mi ha ascoltato. È stato l\'unico giorno della sua vita in cui l\'ha fatto, e ci ha salvati tutti. Tutti tranne loro.\n\nQuesta campana viene dal Tempio di Giada. È arrivata a riva da sola. Se la suoni dove l\'acqua è più profonda, quello che ha mangiato Thalassa salirà a sentire.\n\nIo non ho il coraggio. Tu sì.»',
     '"My brother listened to me. It was the only day of his life that he did, and it saved us all. All except them.\n\nThis bell comes from the Jade Temple. It washed up on the bank by itself. If you ring it where the water is deepest, what ate Thalassa will rise to listen.\n\nI don\'t have the courage. You do."')},
  {t:'go',riva:1,ob:T88('Suona la campana di giada dove l\'acqua è più profonda','Ring the jade bell where the water is deepest'),
   tx:T88('La campana suona una nota sola, lunghissima. Il fiume smette di scorrere. Poi l\'acqua si apre.','The bell rings a single, very long note. The river stops flowing. Then the water opens.')},
  {t:'boss',e:'vv_bocca',riva:1,ob:T88('Sconfiggi la bocca dell\'Occhio','Defeat the mouth of the Eye')},
  {t:'page',ob:T88('Prendi la pagina del libro A502','Take the page of the book A502')}],
 occhi:[
  {t:'talk',who:'marcus',ob:T88('Parla con il Capitano Marcus','Talk to Captain Marcus'),ti:T88('Un fantasma','A ghost'),film:'vv_occhi_m',
   tx:T88('«Chi c\'è? Hai una voce che non conosco. Un fantasma, forse. Qui ne passano tanti.\n\nNon guardare in alto. Il Re dice che se guardi l\'Occhio, l\'Occhio guarda te. Per questo ci ha dato l\'ago e il filo, a tutti, da bambini.\n\nIo non vedo niente da vent\'anni. E dormo benissimo.»',
     '"Who\'s there? You have a voice I don\'t know. A ghost, maybe. Plenty pass through here.\n\nDon\'t look up. The King says that if you look at the Eye, the Eye looks at you. That\'s why he gave us the needle and thread, all of us, as children.\n\nI haven\'t seen anything for twenty years. And I sleep beautifully."')},
  {t:'talk',who:'moreau',ob:T88('Parla con il Moreau, a ovest','Talk to the Moreau, in the west'),ti:T88('Uno che ci vede','Someone who can see'),
   tx:T88('«Un nome? Qui nessuno ha un nome. L\'Occhio li ha mangiati tutti, la notte della nebbia.\n\nMa c\'è uno che ci vede ancora. Lo tengono in cella sotto il castello, e le guardie cieche hanno la chiave. Dicono che fosse il fratello del Re.\n\nDicono che la notte della nebbia avesse la Corona in mano. E che l\'abbia rimessa giù.»',
     '"A name? Nobody here has a name. The Eye ate them all, the night of the fog.\n\nBut there is one who can still see. They keep him in a cell under the castle, and the blind guards have the key. They say he was the King\'s brother.\n\nThey say that on the night of the fog he had the Crown in his hands. And that he put it down."')},
  {t:'kill',e:'vv_cieco',n:6,at:[12,30],ob:T88('Prendi la chiave della cella alle guardie cieche','Take the cell key from the blind guards'),
   tx:T88('L\'ultima guardia cieca lascia cadere una chiave di ferro. Non ti ha mai visto: ti ha sentito respirare.','The last blind guard drops an iron key. It never saw you: it heard you breathe.')},
  {t:'go',at:[8,14],ob:T88('Apri la cella sotto il castello','Open the cell under the castle'),
   tx:T88('La chiave gira. Dentro, un uomo con la barba lunga e gli occhi aperti, gli unici occhi aperti di tutta Aldoria. Sulle sbarre ha graffiato mille tacche, una per notte.','The key turns. Inside, a man with a long beard and open eyes, the only open eyes in all of Aldoria. On the bars he has scratched a thousand marks, one for each night.')},
  {t:'talk',who:'malakar_p',ob:T88('Parla con Malakar','Talk to Malakar'),ti:T88('Il coraggio che non ho avuto','The courage I didn\'t have'),
   tx:T88('«Non ho avuto il coraggio. Avevo la Corona in mano, la notte della nebbia, e non l\'ho spezzata. Ho pensato: forse si può tenere chiuso in un altro modo.\n\nNon c\'era un altro modo. L\'Occhio si è aperto, e mio fratello gli ha sorriso.\n\nIn città ci sono quattro lumi rossi: sono i suoi occhi sulla strada. Spegnili, e il Re dovrà scendere a cercarti di persona.»',
     '"I didn\'t have the courage. I had the Crown in my hands, the night of the fog, and I didn\'t break it. I thought: maybe it can be kept shut some other way.\n\nThere was no other way. The Eye opened, and my brother smiled at it.\n\nIn the city there are four red lamps: they are its eyes on the street. Put them out, and the King will have to come down and look for you himself."')},
  {t:'col',n:4,it:T88('Lume dell\'Occhio spento','Eye lamp put out'),ob:T88('Spegni i 4 lumi dell\'Occhio','Put out the 4 lamps of the Eye'),at:[[20,20],[52,20],[20,52],[52,52]],kind:'lume',
   tx:T88('L\'ultimo lume si spegne. In tutta la città, per un momento, c\'è buio vero. Poi dal castello scende qualcuno, sorridendo.','The last lamp goes out. In the whole city, for a moment, there is true darkness. Then someone comes down from the castle, smiling.')},
  {t:'boss',e:'vv_aldric',at:[12,16],ob:T88('Sconfiggi Aldric con l\'Occhio aperto','Defeat Aldric with the Eye open')},
  {t:'page',ob:T88('Prendi la pagina del libro A502','Take the page of the book A502')}]};
// i personaggi che servono a un passo e non c'erano nella mappa vecchia, o che stanno altrove
const VVPOSTO={pietra:{tommaso:[6,12],elara:[5,11]},thal:{malakar_p:'riva'},occhi:{malakar_p:[9,14]}};
// le caselle di riva (accanto all'acqua), sempre le stesse
function vvRiva(n){const out=[];for(let y=2;y<N-2;y++)for(let x=2;x<N-2;x++){if(!WK(M[y][x])||M[y][x]===2)continue;if([[1,0],[-1,0],[0,1],[0,-1]].some(([a,b])=>M[y+b][x+a]===2))out.push([x,y])}
  const step=Math.max(1,Math.floor(out.length/(n+1)));return Array.from({length:n},(_,i)=>out[Math.min(out.length-1,step*(i+1))]||[N>>1,N>>1])}
function vvAt(T,i){if(T.riva)return vvRiva(T.n||1)[i||0];return T.at&&Array.isArray(T.at[0])?T.at[i||0]:T.at}
// una casella camminabile libera vicino a (x,y): prato o strada, niente persone, porte o cose dei passi
function vvSpot(x,y){x=Math.round(x);y=Math.round(y);for(let r=0;r<9;r++)for(let a=-r;a<=r;a++)for(let b=-r;b<=r;b++){if(Math.max(Math.abs(a),Math.abs(b))!==r)continue;const u=x+a,v=y+b;
  if(u<1||v<1||u>=N-1||v>=N-1||!WK(M[v][u])||M[v][u]===2||DEC[v][u])continue;
  if(ents.some(q=>Math.hypot(q.px-(u+.5),q.py-(v+.5))<.9&&(q.k==='npc'||q.k==='po'||q.vvx||q.k==='alv'||q.k==='alg')))continue;return[u+.5,v+.5]}return null}
// mette nella zona le cose del passo in corso (all'ingresso e a ogni passo nuovo)
function vvSetup(r){ents=ents.filter(e=>!e.vvx);const c=vvC(r),T=vvT(r),fatto=!T;
  const put=(id,pos)=>{let e=ents.find(q=>q.k==='npc'&&q.nid===id);const at=pos==='riva'?vvRiva(1)[0]:pos;
    if(!e){const p=vvSpot(at?at[0]:N>>1,at?at[1]:N>>1);if(!p)return;e=mkNpc(id,p[0]-.5,p[1]-.5);ents.push(e)}else if(at){const p=vvSpot(at[0],at[1]);if(p){e.px=p[0];e.py=p[1]}}};
  for(const id in (VVPOSTO[r]||{}))if(VVS[r].some(q=>q.who===id))put(id,VVPOSTO[r][id]);
  for(const q of VVS[r])if(q.who&&!ents.some(e=>e.k==='npc'&&e.nid===q.who)){const sp=VVMAP[VVRM[r]].sp;put(q.who,[sp[0]+2,sp[1]+2])}
  if(fatto)return;
  if(T.t==='go'||T.t==='look'){const a=vvAt(T),p=vvSpot(a[0],a[1])||[a[0]+.5,a[1]+.5];ents.push({k:T.t==='go'?'vvm':'vvi',vvx:1,r,px:p[0],py:p[1],n:T.t==='look'?T.ti:''})}
  if(T.t==='col')for(let i=0;i<T.n;i++){if(c.got.includes(i))continue;const a=vvAt(T,i),p=vvSpot(a[0],a[1]);if(p)ents.push({k:'vvo',vvx:1,r,i,kind:T.kind||'candela',n:T.it,px:p[0],py:p[1]})}
  if(T.t==='kill'){const a=vvAt(T);for(let i=c.kc;i<T.n;i++){const p=vvSpot(a[0]+(i%4)-1,a[1]+((i>>2)%3)-1)||vvSpot(a[0],a[1]);if(!p)continue;const e=mk(T.e,p[0]-.5,p[1]-.5);e.vvk=r;e.vvx=1;e.al=1;ents.push(e)}}
  if(T.t==='boss'){const a=vvAt(T),p=vvSpot(a[0],a[1])||[a[0]+.5,a[1]+.5];const e=mk(T.e,p[0]-.5,p[1]-.5);e.vvb=r;e.vvx=1;ents.push(e)}
  if(T.t==='page'){const a=c.bp||vvAt(VVS[r].find(q=>q.t==='boss')),p=c.bp?c.bp:(vvSpot(a[0],a[1])||[a[0]+.5,a[1]+.5]);ents.push({k:'vvpag',vvx:1,r,n:T88('La pagina','The page'),px:p[0],py:p[1]})}}
function vvCapitolo(r){vvSetup(r)}
// il racconto di un passo (per i passi che non sono un dialogo)
function vvSay(T){if(!T.tx)return;PA={ti:VVPORTE[vvR()].n,sub:T.ob,tx:T.tx};pn('txt')}
function vvAdv(r){const c=vvC(r),T=vvT(r);c.s++;c.kc=0;c.got=[];save();const N2=vvT(r);
  const dopo=()=>{if(started&&ZZ&&ZZ.vvr===r){vvSetup(r);try{npcMarks();hud()}catch(_){}}};
  if(N2&&N2.film&&FILMS[N2.film]&&N2.t!=='talk'){dopo();return}
  tone(660,.1,'triangle');dopo()}
// i passi «vai»: quando arrivi al segno
{const u0=upd;upd=function(dt){u0(dt);try{if(!started||!P||!vvIn()||Zk==='vvriva')return;const r=vvR(),T=vvT(r);if(!T||T.t!=='go')return;const m=ents.find(e=>e.k==='vvm');if(!m||Math.hypot(P.px-m.px,P.py-m.py)>1.4)return;
  m.vvx=2;ents=ents.filter(e=>e!==m);const fine=()=>{vvSay(T);vvAdv(r)};if(T.film&&FILMS[T.film])filmPlay(T.film,fine);else fine()}catch(x){console.warn('Voxeliaverse',x)}}}
// raccogliere, leggere, prendere la pagina
function vvOggetto(e){const r=e.r,T=vvT(r),c=vvC(r);if(!T||T.t!=='col')return;c.got.push(e.i);c.kc=c.got.length;ents=ents.filter(q=>q!==e);tone(520,.08,'triangle');
  msg(T.it+': '+c.kc+'/'+T.n);try{flt(P,'+'+T.it,'#d8c8ff')}catch(_){}save();if(c.kc>=T.n){vvSay(T);vvAdv(r)}}
function vvLeggi(e){const r=e.r,T=vvT(r);if(!T||T.t!=='look')return;PA={ti:T.ti,sub:VVPORTE[r].n,tx:T.tx};pn('txt');tone(380,.1,'sine');vvAdv(r)}
function vvPagina(e){const r=e.r,c=vvC(r),prima=!vvO().p[r];vvO().p[r]=1;ents=ents.filter(q=>q!==e);if(prima){try{gainXP(800)}catch(_){}P.g+=1500}c.s=VVS[r].length;save();
  const fine=()=>{try{banner(T88('Una pagina del libro A502','A page of the book A502'),VVPORTE[r].ti,'pergamena')}catch(_){}msg(T88('La pagina è tiepida, come una mano. Torna alla porta viola: sulla Riva secca, la porta di questa Aldoria si accenderà.','The page is warm, like a hand. Go back to the purple door: on the Dry Bank, this Aldoria\'s door will light up.'));try{npcMarks();hud()}catch(_){}};
  const F='vv_'+r+'_b';if(FILMS[F])filmPlay(F,fine);else fine()}
ITK.add('vvo');ITK.add('vvi');ITK.add('vvpag');ITK.add('vvm');
{const a0=act;act=function(e){if(e&&e.k==='vvo'){vvOggetto(e);return}if(e&&e.k==='vvi'){vvLeggi(e);return}if(e&&e.k==='vvpag'){vvPagina(e);return}if(e&&e.k==='vvm')return;return a0(e)}}
// le ondate e il boss
{const k0=kill;kill=function(e){const rk=e&&e.vvk,rb=e&&e.vvb;k0(e);try{if(rk&&vvT(rk)&&vvT(rk).t==='kill'){const T=vvT(rk),c=vvC(rk);c.kc++;msg(T.ob+': '+c.kc+'/'+T.n);save();if(c.kc>=T.n){vvSay(T);vvAdv(rk)}}
  if(rb&&vvT(rb)&&vvT(rb).t==='boss'){const c=vvC(rb);c.bp=[e.px,e.py];vvAdv(rb)}}catch(x){console.warn('Voxeliaverse',x)}}}
// l'obiettivo in alto
{const s0=storyObj;storyObj=function(sh){try{if(P&&vvIn()&&Zk!=='vvriva'){const r=vvR(),T=vvT(r);if(T){const c=vvC(r);return T88('Voxeliaverse · {0}','Voxeliaverse · {0}').replace('{0}',T.ob+(T.t==='kill'||T.t==='col'?' ('+c.kc+'/'+T.n+')':''))}return T88('Voxeliaverse · Torna alla porta viola','Voxeliaverse · Go back to the purple door')}}catch(_){}return s0(sh)}}
// il «!» sopra chi devi ascoltare
{const m0=npcMarks;npcMarks=function(){m0();try{if(!vvIn())return;const T=vvT();for(const e of ents)if(e.k==='npc')e.qm=T&&T.t==='talk'&&e.nid===T.who?'!':''}catch(_){}}}
// i dialoghi a pagine (come nell'Atto I)
let VVSAY=null;
function vvTalk(){const r=vvR(),T=vvT(r);if(!T||T.t!=='talk')return;const go=()=>{VVSAY={nid:T.who,r,s:vvC(r).s,pg:T.tx.split(/\n\n+/),i:0,ti:T.ti};if(PA&&PA.k==='npc')pn('npc')};if(T.film&&FILMS[T.film]){const pa=PA;filmPlay(T.film,()=>{PA=pa;go()})}else go()}
function vvPage(){const A=VVSAY;if(!A)return;if(A.i<A.pg.length-1){A.i++;pn('npc');return}VVSAY=null;if(vvC(A.r).s===A.s)vvAdv(A.r);if(PA&&PA.k==='npc')pn('npc')}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e||!vvIn()||Zk==='vvriva')return h;const r=vvR(),T=vvT(r),A=VVSAY;
  if(A&&e.nid===A.nid){h=a1Line(h,A.pg[A.i],'🌌 '+VVPORTE[r].n+' · '+A.ti);const last=A.i>=A.pg.length-1,lab=last?T88('Fine','Done'):T88('Continua','Continue')+' ▸';
    return h.replace(/<div class="dlgo">[\s\S]*$/,`<div class="dlgo"><button onclick="vvPage()">${esc(lab)}</button><span class="mu"> ${A.i+1}/${A.pg.length}</span></div>`)}
  h=a1Line(h,VVGEN[r]||'...');
  if(T&&T.t==='talk'&&e.nid===T.who)h=a2Ins(h,`<div class="qb a1qb"><b>🌌 ${esc(VVPORTE[r].n)}</b><p><i>${esc(T.ti)}</i></p><button onclick="vvTalk()">${esc(T88('Ascolta','Listen'))}</button></div>`)}catch(x){console.warn('Voxeliaverse',x)}return h}}
{const a0=act;act=function(e){if(e&&e.k==='npc')VVSAY=null;return a0(e)}}
// cosa dicono gli altri, in ogni realtà
const VVGEN={ciamb:T88('In questa realtà nessuno ti conosce. Ti guardano come si guarda la pioggia.','In this reality nobody knows you. They look at you the way you look at rain.'),
  pietra:T88('Parla piano. La Regina ha orecchie di pietra in ogni muro.','Speak softly. The Queen has stone ears in every wall.'),
  thal:T88('Che bella giornata, vero? Non guardare il mare.','Lovely day, isn\'t it? Don\'t look at the sea.'),
  occhi:T88('Chi c\'è? Non ti vedo. Nessuno vede più niente, qui.','Who\'s there? I can\'t see you. No one sees anything here any more.')};
// all'arrivo in una realtà: titolo e prima riga
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{const z=Z[k];if(z&&z.vvr){const rr=z.vvr,T=vvT(rr);setTimeout(()=>{try{banner(VVPORTE[rr].n,VVPORTE[rr].ti,'corona');npcMarks();hud()}catch(_){}},400)}}catch(_){}return r}}
// gli oggetti dei passi: il segno dove andare, il leggio, le candele, i pozzi, i relitti, i lumi, la pagina
{const e0=ent;ent=function(e){if(!e||!['vvm','vvi','vvo','vvpag'].includes(e.k))return e0(e);let L;const f=Math.sin(t*3)*.5+.5;
  if(e.k==='vvpag'){const z=8+Math.sin(t*2)*1.5;L=[[-.18,-.02,z,.36,.04,4,'#f4ecd8',1.4],[-.14,.02,z+.6,.28,.02,.3,'#4a2a5a'],[-.14,.02,z+1.6,.24,.02,.3,'#4a2a5a'],[-.14,.02,z+2.6,.26,.02,.3,'#4a2a5a'],[-.04,-.04,0,.08,.08,.6,'#d8c8ff',1.6]]}
  else if(e.k==='vvm')L=[[-.3,-.3,0,.6,.6,.2,'#c8a8ff',1.3+f*.4],[-.05,-.05,.2,.1,.1,26+f*4,'#d8c8ff',1.4],[-.15,-.15,30+f*4,.3,.3,.3,'#ffffff',1.8]];
  else if(e.k==='vvi')L=[[-.06,-.06,0,.12,.12,10,'#5a3a1e'],[-.3,-.2,10,.6,.4,1,'#6a4a2a'],[-.26,.02,10.6,.52,.16,1.6,'#efe4c8'],[-.2,.18,11.4,.4,.02,.3,'#3a2a1a'],[-.2,.18,12.2,.3,.02,.3,'#3a2a1a'],[-.05,.1,13,.1,.1,1.4,'#ffd060',1.7]];
  else if(e.kind==='pozzo')L=[[-.45,-.45,0,.9,.9,5,'#8a8a94'],[-.4,-.4,5,.8,.8,.6,'#c8c4b8'],[-.06,.42,2,.12,.04,2,'#3a2a2a'],[-.05,-.05,5.6,.1,.1,2+f*2,'#c8a8ff',1.5]];
  else if(e.kind==='relitto')L=[[-.35,-.12,0,.7,.24,1.6,'#2a8a6a'],[-.25,-.1,1.6,.5,.2,.6,'#3aa07a'],[-.1,.13,.6,.2,.02,.6,'#d4af37'],[-.03,-.03,2.2,.06,.06,1+f,'#9affd8',1.5]];
  else if(e.kind==='lume')L=[[-.06,-.06,0,.12,.12,22,'#2a1a1a'],[-.2,-.2,22,.4,.4,4,'#3a1a1a'],[-.14,.0,23,.28,.22,2.4,'#ff2a2a',1.8],[-.05,.21,23.6,.1,.02,1.2,'#1a0a0a']];
  else L=[[-.08,-.08,0,.16,.16,9,'#f4f0e0'],[-.05,-.05,9,.1,.1,1.6+f,'#fff6d8',1.9],[-.2,-.2,0,.4,.4,.3,'#c8b898']];
  // sopra ogni cosa da prendere, una scintilla che si vede da lontano
  if(e.k==='vvo')L=L.concat([[-.07,-.07,26+Math.sin(t*3+e.i)*2,.14,.14,.6,'#d8c8ff',2],[-.03,-.03,24+Math.sin(t*3+e.i)*2,.06,.06,4,'#c8a8ff',1.6]]);
  drawL(L.length>4?isoOrder(L,0):L,e.px,e.py,0)}}
[['Fine','Done'],['Continua','Continue'],['Ascolta','Listen']].forEach(([a,b])=>T88(a,b));
