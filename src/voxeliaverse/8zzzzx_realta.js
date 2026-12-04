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
  Z['vv_'+r]={n:VVPORTE[r].n,lv:20,N:m.N,a:m.col.a,b:m.col.b,o:m.col.o||'#8b8f99',bg:VVTINTA[r].bg,wl:m.col.o||'#8b8f99',wh:30,rd:['#a89a84','#9e917c'],gen:vvGen(r),dist:1,nolamp:1,mus:r==='occhi'?'notte':'citta',vvz:1,vvr:r}}
// la «zona» dietro le porte murate: non ci si entra mai (le porte hanno un lucchetto che non si apre)
Z.vvmuro={n:T88('Una porta murata','A walled door'),lv:0,N:9,int:1,bg:'#07050c',fl:'#3a2a3a',fl2:'#342634',wall:'#2a1e3a',lay:['#########','#.......#','#.......#','#.......#','####.####'],np:[],out:'vvriva'};
const vvIn=()=>typeof Zk==='string'&&Zk.startsWith('vv');
// nelle realtà nessuno offre missioni secondarie
{const q0=qAvail;qAvail=function(nid){if(vvIn())return null;return q0(nid)}}
// morire nel Voxeliaverse: ci si risveglia alla Riva secca, senza perdere niente
{const d0=die;die=function(){if(started&&P&&vvIn()){P.hp=P.mx;try{sceneDeath()}catch(_){}const da=Zk;setTimeout(()=>{irisGo(()=>load('vvriva',da));msg(T88('Ti risvegli sulla Riva secca. L\'uomo senza forma ti guarda: «Le Aldorie degli altri non perdonano.»','You wake up on the Dry Bank. The formless man is watching you: "Other people\'s Aldorias don\'t forgive."'))},600);return}return d0()}}

/* ---------- i capitoli: persone che conosci, indizi, il boss, la pagina ---------- */
// lo stato del capitolo, sull'eroe: P.vv.c[r] = {t:[chi hai ascoltato], i:[indizi guardati], b:boss sconfitto}
function vvC(r){const o=vvO();if(!o.c||typeof o.c!=='object')o.c={};let c=o.c[r];if(!c||typeof c!=='object')c=o.c[r]={};c.t=Array.isArray(c.t)?c.t:[];c.i=Array.isArray(c.i)?c.i:[];c.b=c.b|0;return c}
Object.assign(E,{
  vv_ciamb:{n:T88('Il Ciambellano dell\'Occhio','The Chamberlain of the Eye'),hp:1500,at:32,xp:1600,sp:1.6,r:4.5,cd:1.5,ag:14,boss:1,rng:'#d4af37',sum:'ombra',m:hum('#2a1a2a','#e0c8a8',1.8,[7,'#b0201a'])},
  vv_abom:{n:T88('L\'Abominio, mai fermato','The Abomination, never stopped'),hp:1900,at:34,xp:1800,sp:1.4,r:2.4,cd:1.6,ag:14,boss:1,slam:1,sum:'ombra',m:kraken('#4a2a5a',1.7)},
  vv_bocca:{n:T88('La bocca dell\'Occhio','The mouth of the Eye'),hp:1900,at:34,xp:1800,sp:1.3,r:2.4,cd:1.5,ag:14,boss:1,slam:1,sum:'uomo_pesce',m:kraken('#1a5a5a',1.8)},
  vv_aldric:{n:T88('Aldric, con l\'Occhio aperto','Aldric, with the Eye open'),hp:2200,at:38,xp:2200,sp:1.8,r:4.5,cd:1.4,ag:14,boss:1,slam:1,rng:'#c0282a',sum:'ombra',m:hum('#7a1a2a','#e8c8a0',1.9,[7,'#d4af37'])}});
// i capitoli: chi ascoltare (t), gli indizi (i: dove, titolo, testo), il boss (dove), cosa dicono gli altri (g)
const VVC={
 ciamb:{intro:T88('Un villaggio: quattro case e una fontana. È Aldoria prima che tu arrivassi, e in questa realtà non sei arrivato mai.','A village: four houses and a fountain. It is Aldoria before you arrived, and in this reality you never did.'),
  t:{ugo:[T88('Un forestiero? Qui non ne passano da anni. Da quando il Ciambellano siede sul trono, la strada del sud è chiusa.','A stranger? None have come through here for years. Since the Chamberlain took the throne, the south road has been closed.'),T88('La Corona? Spezzata in sei, e nessuno è mai andato a cercarla. Il vecchio Re è morto aspettando un eroe che non è venuto.','The Crown? Broken in six, and no one ever went to look for it. The old King died waiting for a hero who never came.')],
     lia:[T88('La Luce non risponde più. Il tempio adesso è suo: candele nere, giorno e notte.','The Light no longer answers. The temple is his now: black candles, day and night.'),T88('Se vuoi fermarlo, aspettalo alla fontana. Di notte ci parla, come si parla a un pozzo.','If you want to stop him, wait for him at the fountain. At night he talks to it, the way you talk into a well.')]},
  i:[[11,10,T88('Il trono nero','The black throne'),T88('Un trono di legno nero, davanti alla fontana. Sullo schienale è inciso un occhio, e sotto: «Al Re che è venuto dopo il Re».','A throne of black wood, in front of the fountain. An eye is carved on the backrest, and below it: "To the King who came after the King".')],
     [5,9,T88('Il proclama','The proclamation'),T88('«Per ordine di Re Orsino, Primo dell\'Occhio: chi pronuncia il nome del vecchio Re perde la lingua. Chi aspetta un eroe perde gli occhi.»','"By order of King Orsino, First of the Eye: whoever speaks the old King\'s name loses their tongue. Whoever waits for a hero loses their eyes."')],
     [18,15,T88('La lapide','The gravestone'),T88('Una lapide semplice: ALDRIC, ULTIMO RE DI ALDORIA. Qualcuno ci ha lasciato una corona di paglia, e un biglietto: «Non è venuto nessuno».','A simple gravestone: ALDRIC, LAST KING OF ALDORIA. Someone has left a straw crown on it, and a note: "Nobody came".')]],
  b:['vv_ciamb',12,14],pre:T88('Il Ciambellano esce dal tempio. «Un forestiero, proprio stanotte. Peccato: in questa Aldoria gli eroi non arrivano.»','The Chamberlain comes out of the temple. "A stranger, tonight of all nights. Pity: in this Aldoria, heroes don\'t arrive."'),
  g:T88('In questa realtà nessuno ti conosce. Ti guardano come si guarda la pioggia.','In this reality nobody knows you. They look at you the way you look at rain.')},
 pietra:{intro:T88('Aldoria, ma più grigia. Ogni pozzo è murato. Elara non è mai scesa nella nebbia: regna da sola, la Regina di Pietra.','Aldoria, but greyer. Every well is walled up. Elara never went down into the fog: she rules alone, the Stone Queen.'),
  t:{marcus:[T88('Agli ordini della Regina. Niente pozzi, niente cantine, niente domande.','At the Queen\'s orders. No wells, no cellars, no questions.'),T88('I due fratelli? In esilio, tutti e due. Lei non perdona chi le ha lasciato prendere i bambini.','The two brothers? In exile, both of them. She doesn\'t forgive those who let the children be taken.')],
     nino:[T88('Il fiume è basso, e la notte sotto l\'acqua qualcosa respira. Nessuno l\'ha mai fermato: la Regina ha solo chiuso i pozzi.','The river is low, and at night something breathes under the water. No one ever stopped it: the Queen just closed the wells.')],
     tommaso:[T88('Nella? Non conosco nessuna Nella. Qui non c\'è nessuna Nella.','Nella? I don\'t know any Nella. There\'s no Nella here.')]},
  i:[[22,22,T88('Il pozzo murato','The walled well'),T88('Un pozzo chiuso con pietre e calce. Sulla calce, da dentro, qualcuno ha graffiato una parola sola: AIUTO.','A well closed with stones and mortar. On the mortar, from the inside, someone has scratched a single word: HELP.')],
     [14,16,T88('Il decreto','The decree'),T88('«Decreto della Regina Elara: ogni pozzo sia murato, ogni cantina chiusa, e nessuno pronunci più i nomi dei fratelli che hanno lasciato morire Aldoria Vecchia.»','"Decree of Queen Elara: let every well be walled, every cellar closed, and let no one ever again speak the names of the brothers who let Old Aldoria die."')],
     [30,14,T88('La statua della Regina','The Queen\'s statue'),T88('Una statua di Elara, di pietra grigia. Ha gli occhi chiusi, come chi non vuole vedere quello che ha fatto. Ai piedi, nessun fiore.','A statue of Elara, in grey stone. Her eyes are closed, like someone who doesn\'t want to see what she has done. At her feet, no flowers.')]],
  b:['vv_abom',24,30],pre:T88('La calce dei pozzi si crepa tutta insieme. Da sotto la città sale l\'Abominio: in questa Aldoria nessuno l\'ha mai fermato.','The mortar of the wells cracks all at once. From beneath the city the Abomination rises: in this Aldoria no one ever stopped it.'),
  g:T88('Parla piano. La Regina ha orecchie di pietra in ogni muro.','Speak softly. The Queen has stone ears in every wall.')},
 thal:{intro:T88('Aldoria è in festa: due re sul balcone, Aldric e Malakar. Ma il mare porta a riva legno dipinto di verde giada.','Aldoria is celebrating: two kings on the balcony, Aldric and Malakar. But the sea washes up wood painted jade green.'),
  t:{moreau:[T88('Qui nessuno mi chiama «il Moreau». Ho ancora il mio nome, e una casa: Malakar ci ha svegliati in tempo.','Here no one calls me "the Moreau". I still have my name, and a house: Malakar woke us in time.')],
     nino:[T88('Le reti tirano su relitti con la giada dipinta. Thalassa è affondata in una notte sola, e Quetzal non risponde più.','The nets pull up wrecks with painted jade. Thalassa sank in a single night, and Quetzal no longer answers.')],
     araldo:[T88('Udite! I due Re proclamano trent\'anni di pace! E si prega di non parlare di Thalassa.','Hear ye! The two Kings proclaim thirty years of peace! And you are kindly asked not to speak of Thalassa.')]},
  i:[[22,38,T88('Il relitto','The wreck'),T88('Un pezzo di scafo verde giada, con il segno del serpente piumato. È ancora bagnato, anche se il sole picchia da ore.','A piece of jade-green hull, with the sign of the feathered serpent. It\'s still wet, even though the sun has been beating down for hours.')],
     [10,12,T88('La lettera dei due Re','The two Kings\' letter'),T88('Una lettera di Malakar ad Aldric, mai spedita: «Abbiamo salvato Aldoria e condannato Thalassa. L\'Occhio non dorme: ha solo cambiato porta.»','A letter from Malakar to Aldric, never sent: "We saved Aldoria and doomed Thalassa. The Eye doesn\'t sleep: it has only changed doors."')],
     [32,40,T88('La campana di giada','The jade bell'),T88('Una campana del Tempio di Giada, arrivata a riva da sola. Se la tocchi suona, e dal mare qualcosa risponde.','A bell from the Jade Temple, washed ashore by itself. If you touch it, it rings, and something answers from the sea.')]],
  b:['vv_bocca',18,40],pre:T88('L\'acqua del fiume si gonfia. Dal mare risale la bocca dell\'Occhio, quella che ha inghiottito Thalassa: adesso ha fame di Aldoria.','The river water swells. From the sea rises the mouth of the Eye, the one that swallowed Thalassa: now it hungers for Aldoria.'),
  g:T88('Che bella giornata, vero? Non guardare il mare.','Lovely day, isn\'t it? Don\'t look at the sea.')},
 occhi:{intro:T88('La gente cammina con le palpebre cucite. Nessuno ti guarda: nessuno può. Il Re, sul balcone, sorride sempre.','People walk with their eyelids sewn shut. No one looks at you: no one can. The King, on the balcony, always smiles.'),
  t:{marcus:[T88('Non guardare in alto. Se lo guardi, lui guarda te. Il Re ce l\'ha insegnato, con l\'ago.','Don\'t look up. If you look at it, it looks at you. The King taught us that, with the needle.')],
     moreau:[T88('Un nome? Qui nessuno ha un nome. L\'Occhio li ha mangiati tutti, la notte della nebbia, e nessuno ha spezzato la Corona.','A name? Nobody here has a name. The Eye ate them all, the night of the fog, and nobody broke the Crown.')],
     malakar_p:[T88('Non ho avuto il coraggio. Avevo la Corona in mano e non l\'ho spezzata. Adesso spezzala tu: è sulla sua testa.','I didn\'t have the courage. I had the Crown in my hands and I didn\'t break it. Now you break it: it\'s on his head.')]},
  i:[[30,30,T88('Ago e filo','Needle and thread'),T88('Un cesto pieno di aghi e di filo nero, davanti a ogni porta. Il cartello dice: «Per i nuovi nati».','A basket full of needles and black thread, in front of every door. The sign says: "For the newborn".')],
     [44,36,T88('La Corona intera','The whole Crown'),T88('Un ritratto del Re con la Corona di Voxel intera, sei gemme accese. Sopra la Corona, dipinto in rosso, un settimo occhio.','A portrait of the King with the Voxel Crown whole, six gems alight. Above the Crown, painted in red, a seventh eye.')],
     [20,44,T88('La cella di Malakar','Malakar\'s cell'),T88('Sulle sbarre, graffiato con le unghie: «Bastava un colpo. Uno solo.» Sotto, mille tacche, una per notte.','On the bars, scratched with fingernails: "One blow would have done it. Just one." Below, a thousand marks, one for each night.')]],
  b:['vv_aldric',36,22],pre:T88('Il Re scende dal balcone, sorridendo. Sopra la sua Corona l\'Occhio è aperto, e per la prima volta ti guarda.','The King comes down from the balcony, smiling. Above his Crown the Eye is open, and for the first time it looks at you.'),
  g:T88('Chi c\'è? Non ti vedo. Nessuno vede più niente, qui.','Who\'s there? I can\'t see you. No one sees anything here any more.')}};
// i personaggi che servono e non c'erano nella mappa vecchia (Malakar, in cella)
const VVPIU={occhi:[['malakar_p',20,43]]};
function vvCapitolo(r){const C=VVC[r],c=vvC(r);if(!C)return;
  for(const[id,x,y]of VVPIU[r]||[])if(!ents.some(e=>e.nid===id)){const p=alSpot(x,y);if(p)ents.push(mkNpc(id,p[0]-.5,p[1]-.5))}
  // i testimoni che la mappa vecchia non ha (es. Tommaso nella 2.0) si mettono vicino al punto di partenza
  const sp=VVMAP[VVRM[r]].sp;for(const id of Object.keys(C.t))if(!ents.some(e=>e.nid===id)){const p=alSpot(sp[0]+2,sp[1]+2);if(p)ents.push(mkNpc(id,p[0]-.5,p[1]-.5))}
  C.i.forEach(([x,y,ti],k)=>{const p=alSpot(x,y);if(p)ents.push({k:'vvi',r,i:k,n:ti,px:p[0],py:p[1]})});
  if(c.b&&!vvO().p[r]){const p=alSpot(C.b[1],C.b[2]);if(p)ents.push({k:'vvpag',r,n:T88('La pagina','The page'),px:p[0],py:p[1]})}}
ITK.add('vvi');ITK.add('vvpag');
// tutti ascoltati e tutti gli indizi guardati: arriva il boss
function vvForse(r){const C=VVC[r],c=vvC(r);if(c.b||ents.some(e=>e.vvb===r))return;if(!Object.keys(C.t).every(id=>c.t.includes(id))||c.i.length<C.i.length)return;
  const p=alSpot(C.b[1],C.b[2])||[C.b[1]+.5,C.b[2]+.5];const e=mk(C.b[0],p[0]-.5,p[1]-.5);e.vvb=r;ents.push(e);
  try{banner(E[C.b[0]].n,VVPORTE[r].n,'teschio')}catch(_){}msg(C.pre);tone(110,.5,'sawtooth')}
function vvIndizio(e){const C=VVC[e.r],c=vvC(e.r),q=C.i[e.i];PA={ti:q[2],sub:VVPORTE[e.r].n,tx:q[3]};pn('txt');tone(380,.1,'sine');if(!c.i.includes(e.i)){c.i.push(e.i);save()}vvForse(e.r)}
function vvPagina(e){const r=e.r;vvO().p[r]=1;ents=ents.filter(q=>q!==e);try{gainXP(800)}catch(_){}P.g+=1500;save();
  try{banner(T88('Una pagina del libro A502','A page of the book A502'),VVPORTE[r].ti,'pergamena')}catch(_){}msg(T88('La pagina è tiepida, come una mano. Torna alla porta viola: sulla Riva secca, la porta di questa Aldoria si accenderà.','The page is warm, like a hand. Go back to the purple door: on the Dry Bank, this Aldoria\'s door will light up.'))}
{const a0=act;act=function(e){if(e&&e.k==='vvi'){vvIndizio(e);return}if(e&&e.k==='vvpag'){vvPagina(e);return}return a0(e)}}
// il boss sconfitto lascia la pagina
{const k0=kill;kill=function(e){const r=e&&e.vvb;k0(e);try{if(r){vvC(r).b=1;save();const p=[e.px,e.py];ents.push({k:'vvpag',r,n:T88('La pagina','The page'),px:p[0],py:p[1]})}}catch(x){console.warn('Voxeliaverse',x)}}}
// le persone delle realtà: le battute del «e se...»; ascoltare un testimone conta per il capitolo
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e||!vvIn()||Zk==='vvriva')return h;const r=ZZ&&ZZ.vvr,C=VVC[r];if(!C)return h;const L=C.t[e.nid];
  h=a1Line(h,L?L[Math.floor(Math.random()*L.length)]:C.g);if(L){const c=vvC(r);if(!c.t.includes(e.nid)){c.t.push(e.nid);save()}setTimeout(()=>vvForse(r),50)}}catch(x){console.warn('Voxeliaverse',x)}return h}}
// all'arrivo in una realtà, due righe su cosa è cambiato
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{const z=Z[k];if(z&&z.vvr&&VVC[z.vvr]){const C=VVC[z.vvr];setTimeout(()=>{try{banner(VVPORTE[z.vvr].n,VVPORTE[z.vvr].ti,'corona');msg(C.intro)}catch(_){}},400)}}catch(_){}return r}}
// gli indizi (un leggio con un foglio, davanti verso +y) e la pagina che galleggia
{const e0=ent;ent=function(e){if(!e||(e.k!=='vvi'&&e.k!=='vvpag'))return e0(e);
  if(e.k==='vvpag'){const z=8+Math.sin(t*2)*1.5;drawL([[-.18,-.02,z,.36,.04,4,'#f4ecd8',1.4],[-.14,.02,z+.6,.28,.02,.3,'#4a2a5a'],[-.14,.02,z+1.6,.24,.02,.3,'#4a2a5a'],[-.14,.02,z+2.6,.26,.02,.3,'#4a2a5a'],[-.04,-.04,0,.08,.08,.6,'#d8c8ff',1.6]],e.px,e.py,0);return}
  const fatto=vvC(e.r).i.includes(e.i);drawL(isoOrder([[-.06,-.06,0,.12,.12,10,'#5a3a1e'],[-.3,-.2,10,.6,.4,1,'#6a4a2a'],[-.26,.02,10.6,.52,.16,1.6,'#efe4c8'],[-.2,.18,11.4,.4,.02,.3,'#3a2a1a'],[-.2,.18,12.2,.3,.02,.3,'#3a2a1a'],
    [-.05,.1,13,.1,.1,fatto?.1:1.4,fatto?'#8a8a8a':'#ffd060',fatto?1:1.7]],0),e.px,e.py,0)}}
