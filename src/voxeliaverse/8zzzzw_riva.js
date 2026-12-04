/* ================= 9.1 · IL VOXELIAVERSE: LA RIVA SECCA =================
   Dal settimo frammento (subito dopo il filmato, oppure girando la Corona del menu fino alla settima gemma) si arriva
   alla Riva secca: il letto asciutto del fiume di Aldoria che continua nel vuoto. Lì aspetta l'uomo senza forma, e ci
   sono quattro porte di fango, una per ogni pagina del libro della dimensione A502: dietro ognuna c'è un'Aldoria del
   «e se...» (8zzzzx_realta.js), costruita con la mappa di una versione vecchia del gioco (8zzzzv_mappe.js).
   Senza il libro A502 (trovato nel fiume di Aldoria, dopo l'Atto II) le porte restano chiuse.
   La quinta porta, al fondo, riporta al menu. Salvataggio sull'eroe: P.vv = {p:{ciamb,pietra,thal,occhi}, fin}. */
function vvO(){if(!P)return{p:{},fin:0};let o=P.vv;if(!o||typeof o!=='object')o=P.vv={};if(!o.p||typeof o.p!=='object')o.p={};o.fin=o.fin|0;return o}
XSV.add('vv');
const VVR=['ciamb','pietra','thal','occhi'];
// le quattro porte: la realtà, il titolo della pagina, il colore
const VVPORTE={
  ciamb:{ti:T88('E se l\'eroe non fosse mai arrivato?','What if the hero had never come?'),n:T88('Il trono del Ciambellano','The Chamberlain\'s throne'),c:'#7a2a2a'},
  pietra:{ti:T88('E se Elara non fosse scesa nella nebbia?','What if Elara had not gone down into the fog?'),n:T88('La Regina di Pietra','The Stone Queen'),c:'#8a8a94'},
  thal:{ti:T88('E se Aldric avesse ascoltato il fratello?','What if Aldric had listened to his brother?'),n:T88('Thalassa sommersa','Thalassa sunken'),c:'#2a6a9a'},
  occhi:{ti:T88('E se Malakar non avesse spezzato la Corona?','What if Malakar had not broken the Crown?'),n:T88('La città degli occhi chiusi','The city of closed eyes'),c:'#6a2a8a'},
  menu:{ti:T88('Torna alla Corona','Back to the Crown'),n:T88('La porta della Corona','The Crown\'s door'),c:'#d4af37'}};
const VVPOS={ciamb:[3,4],pietra:[6,2],thal:[10,2],occhi:[13,4],menu:[8,14]};
Z.vvriva={n:T88('La Riva secca','The Dry Bank'),lv:20,N:17,bg:'#07050c',a:'#9a8462',b:'#927c5c',o:'#2a1e3a',wl:'#0d0a14',wh:1,rd:['#8a7a5a','#82724f'],gen:vvRivaGen,dist:1,nolamp:1,mus:'vv_riva',vvz:1};
function vvRivaGen({n}){for(let y=0;y<n;y++)for(let x=0;x<n;x++){const bordo=!x||!y||x===n-1||y===n-1;M[y][x]=bordo?1:0;DEC[y][x]=''}
  // le porte stanno sul letto del fiume; il vuoto viola tutto intorno (i bordi)
  for(const r in VVPOS){const[x,y]=VVPOS[r];ents.push({k:'vvp',r,n:VVPORTE[r].n,px:x+.5,py:y+.5})}
  ents.push(mkNpc('senzaforma',8,8));
  // sassi, canne e immondizia come nel fiume asciutto di Aldoria; qualche cubo che galleggia nel vuoto
  const h=(x,y,s)=>{const v=Math.sin(x*127.1+y*311.7+s*74.7)*43758.5453;return v-Math.floor(v)};
  for(let y=1;y<n-1;y++)for(let x=1;x<n-1;x++){if(Object.values(VVPOS).some(([a,b])=>Math.abs(a-x)<2&&Math.abs(b-y)<2)||(Math.abs(x-8)<2&&Math.abs(y-8)<2))continue;const v=h(x,y,3);
    if(v>.9)ents.push({k:'alv',t:'sasso',n:'',px:x+.3+h(x,y,1)*.4,py:y+.3+h(x,y,2)*.4,v:h(x,y,4)});else if(v>.84)ents.push({k:'alv',t:'erba',n:'',px:x+.5,py:y+.5,v:h(x,y,8)});
    else if(v>.81)ents.push({k:'alv',t:'rifiuto',n:'',px:x+.5,py:y+.5,v:Math.floor(h(x,y,7)*5)})}
  for(let i=0;i<10;i++)ents.push({k:'vvc',px:i%2?(i<5?.4:n-.4):1+((i*37)%(n-2)),py:i%2?2+((i*53)%(n-4)):(i<5?.4:n-.4),v:i});
  return LFROM&&VVPOS[LFROM.replace('vv_','')]?(()=>{const[x,y]=VVPOS[LFROM.replace('vv_','')];return[x,y+1]})():[8,11]}
ITK.add('vvp');
function vvLibro(){return!!(P&&P.alc&&P.alc.lib)}
function vvPorta(e){const r=e.r;if(r==='menu'){cl();toMenu();return}
  if(!vvLibro()){msg(T88('La porta è di fango secco, e non si apre. «Prima trova il libro», dice l\'uomo senza forma. «È sepolto nel fiume di Aldoria.»','The door is made of dry mud, and it won\'t open. "Find the book first," says the formless man. "It is buried in the river of Aldoria."'));tone(150,.2);return}
  const k='vv_'+r;if(!Z[k]){msg(T88('Dietro la porta c\'è solo nebbia.','Behind the door there is only fog.'));return}
  tone(220,.3,'sine');irisGo(()=>load(k,'vvriva'))}
{const a0=act;act=function(e){if(e&&e.k==='vvp'){vvPorta(e);return}return a0(e)}}
// le porte di fango (davanti verso +y, il lato che si vede) e i cubi nel vuoto
{const e0=ent;ent=function(e){if(!e||(e.k!=='vvp'&&e.k!=='vvc'))return e0(e);
  if(e.k==='vvc'){const z=-8+Math.sin(t*.8+e.v)*3;drawL([[-.2,-.2,z,.4,.4,4,e.v%3?'#3a2a5a':'#5a3a8a'],[-.12,-.12,z+4,.24,.24,2,'#2a1e44']],e.px,e.py,0);return}
  const P0=VVPORTE[e.r],fatta=e.r!=='menu'&&vvO().p[e.r],c=P0.c,g=fatta||e.r==='menu'?1.5:1;
  const L=[[-.6,-.2,0,.25,.4,24,'#6a5236'],[.35,-.2,0,.25,.4,24,'#6a5236'],[-.6,-.2,24,1.2,.4,5,'#5a4630'],[-.45,-.15,0,.9,.3,23,'#1a1220'],[-.38,.16,2,.76,.04,20,c,g],
    [-.62,.15,24,1.24,.06,4,'#7a6244'],[-.3,.2,26,.6,.03,1.6,'#e8dcc0',1.2],[-.7,-.25,0,.15,.5,3,'#5a4630'],[.55,-.25,0,.15,.5,3,'#5a4630']];
  if(fatta)L.push([-.1,.22,12,.2,.03,6,'#fff6d8',1.8]);if(!vvLibro()&&e.r!=='menu')L.push([-.4,.2,8,.8,.05,1,'#3a2a1a'],[-.4,.2,14,.8,.05,1,'#3a2a1a']);
  drawL(isoOrder(L,0),e.px,e.py,0)}}
// l'uomo senza forma alla Riva secca
const VVSF={
  nolib:[T88('Sei arrivato prima del libro. Succede. Il libro è sepolto nel fiume di Aldoria: quando il fiume sarà asciutto, scava.','You came before the book. It happens. The book is buried in the river of Aldoria: when the river is dry, dig.')],
  zero:[T88('Quattro porte, quattro pagine, quattro Aldorie. Le conosci tutte, anche se non ci sei mai stato.','Four doors, four pages, four Aldorias. You know them all, even though you\'ve never been there.'),T88('Dietro ogni porta c\'è una tua città, com\'era una volta. Più piccola, più vecchia. E con un\'altra storia.','Behind each door there is a city of yours, as it once was. Smaller, older. And with another story.')],
  alcune:[T88('Hai visto cosa succede quando qualcuno sceglie in un altro modo. Continua: mancano {0} pagine.','You\'ve seen what happens when someone chooses differently. Go on: {0} pages are missing.')],
  tutte:[T88('Le quattro pagine. Siediti, adesso ti dico perché il tuo fiume si è seccato.','The four pages. Sit down, now I\'ll tell you why your river dried up.')]};
function vvSfLine(){if(!vvLibro())return VVSF.nolib[0];const n=VVR.filter(r=>vvO().p[r]).length;if(!n)return VVSF.zero[Math.random()*2|0];if(n<4)return VVSF.alcune[0].replace('{0}',4-n);return VVSF.tutte[0]}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(e&&e.nid==='senzaforma'&&Zk==='vvriva')h=a1Line(h,vvSfLine())}catch(_){}return h}}
// entrare: dal menu (con l'eroe della Storia) o subito dopo il filmato del settimo frammento
function vvEnter(){if(!cr7Has())return;if(started){irisGo(()=>load('vvriva',Zk));return}const s=LS.get(SAVEK,null);
  if(!s||!s.p){if(typeof menuNote==='function')menuNote(T88('Serve un eroe della Storia: è lui che attraversa le Aldorie del «e se...».','You need a Story hero: they are the one who crosses the Aldorias of "what if...".'));return}
  try{albumClose()}catch(_){}begin(s.df|0,s);setTimeout(()=>{if(!started)return;load('vvriva','town');P.hp=P.mx;banner(T88('La Riva secca','The Dry Bank'),T88('Il fiume continua anche dove la città finisce','The river goes on even where the city ends'),'corona')},600)}
f9After=first=>{setTimeout(()=>{try{cr7Sync()}catch(_){}if(started)irisGo(()=>load('vvriva','cuore80'))},first?2600:300)};
/* ---- la settima gemma sulla Corona del menu (dalla 8.9, testi nuovi nella 9.1) ---- */
function cr7Has(){try{const o=cr80();return!!(o.cu9&&o.cu9.f7)}catch(_){return false}}
function cr7Sync(){if(typeof CRGEM==='undefined'||!cr7Has()||CRGEM.some(g=>g.k==='settima'))return;
  CRGEM.push({k:'settima',g:T88('Senza colore','Colorless'),c:[236,244,255],m:T88('Il Voxeliaverse','The Voxeliaverse'),s:T88('Le Aldorie del «e se...»','The Aldorias of "what if..."'),
    d:T88('La settima gemma, il frammento dei Fondatori. Porta alla Riva secca, dove l\'uomo senza forma ti aspetta: dietro le sue porte ci sono le Aldorie in cui la storia è andata in un altro modo, e se...','The seventh gem, the Founders\' fragment. It leads to the Dry Bank, where the formless man is waiting: behind his doors are the Aldorias where the story went another way, what if...'),go:()=>vvEnter()});
  const ch=document.getElementById('crchips');if(ch&&!ch.querySelector('[data-i="6"]')){const b=document.createElement('button');b.dataset.i='6';b.style.setProperty('--gc','rgb(236,244,255)');b.title=T88('Senza colore','Colorless')+': '+T88('Il Voxeliaverse','The Voxeliaverse');b.onclick=()=>crPick(6);b.innerHTML='<i></i><span>'+esc(T88('Il Voxeliaverse','The Voxeliaverse'))+'</span>';ch.appendChild(b)}
  try{if(CRW.gl&&typeof crMeshUp==='function')CRW.mesh=crMeshUp(CRW.gl)}catch(e){console.warn('Corona',e)}}
// la gemma sulla Corona: sulla punta piccola fra il Diamante e il Rubino (a 330 gradi), a cristallo trasparente
const CR7A=11/12*Math.PI*2;
{const b0=crBuild;crBuild=function(){const M=b0();if(!cr7Has())return M;try{const V=M.crown.V,I=M.crown.I,a=CR7A,ca=Math.cos(a),sa=Math.sin(a),T=[-sa,0,ca],U=[0,1,0],Rr=[ca,0,sa];
    const box=(cx,cy,cz,hw,hh,hd,col,mat,gid)=>{const F=[[Rr,T,U,hd,hw,hh],[[-Rr[0],0,-Rr[2]],T,U,hd,hw,hh],[T,Rr,U,hw,hd,hh],[[-T[0],0,-T[2]],Rr,U,hw,hd,hh],[U,T,Rr,hh,hw,hd],[[0,-1,0],T,Rr,hh,hw,hd]];
      for(const[n,p,q,dn,dp,dq]of F){const b=V.length/9;for(const[s,t2]of[[-1,-1],[1,-1],[1,1],[-1,1]])V.push(cx+n[0]*dn+p[0]*dp*s+q[0]*dq*t2,cy+n[1]*dn+p[1]*dp*s+q[1]*dq*t2,cz+n[2]*dn+p[2]*dp*s+q[2]*dq*t2,n[0],n[1],n[2],(col[0]|0)+(col[1]|0)*256+(col[2]|0)*65536,mat+gid*16,(s>0?255:0)+(t2>0?255:0)*256);I.push(b,b+1,b+2,b,b+2,b+3)}};
    const at=(rad,y,hw,hh,hd,col,mat,gid)=>box(ca*rad,y,sa*rad,hw,hh,hd,col,mat,gid);
    at(22.3,CRGY,2.4,2.6,.55,[190,132,40],0,0);at(22.75,CRGY,1.7,1.7,.5,[200,214,236],2,7);at(22.8,CRGY+1.95,.95,.6,.45,[236,244,255],2,7);at(22.8,CRGY-1.95,.95,.6,.45,[180,196,220],2,7);
    at(22.8,CRGY,.6,.95,.45,[236,244,255],2,7);at(23.3,CRGY,1.1,1.1,.35,[246,250,255],2,7);at(23.6,CRGY+.25,.55,.55,.3,[255,255,255],2,7);
    for(let L=0;L<4;L++)at(20.5,12.2+L*1.8+.9,2.2-L*.5,.9,1,[236,244,255].map(v=>v*(L%2?.9:1)),2,7);at(20.5,20.6,.85,.85,.85,[255,255,255],2,7)}catch(e){console.warn('settima gemma',e)}return M}}
{const g0=crGemW;crGemW=function(i,th){if(i!==6)return g0(i,th);const a=CR7A-th,r=23.5;return[Math.cos(a)*r,CRGY,Math.sin(a)*r]}}
{const h0=crHit;crHit=function(x,y){let b=h0(x,y);if(CRGEM.length<7)return b;const p=crGemW(6,CRW.th);if(p[2]>=4){const s=crProj(p);if(s){const R=Math.max(26,40*150/Math.max(30,CRW.cam.d));if(Math.hypot(s[0]-x,s[1]-y)<R)b=6}}return b}}
crStep=function(d){const n=CRGEM.length;crPick(CRW.sel<0?(d>0?0:n-1):(CRW.sel+d+n)%n)};
setTimeout(()=>{try{cr7Sync()}catch(_){}},700);

/* ---------- il finale: «L'ultima pagina» (con le quattro pagine, alla Riva secca) ---------- */
const VVFIN=[
  T88('«Le quattro pagine. In ognuna c\'era un\'Aldoria, e in ognuna il fiume scorreva. L\'hai notato? In tutte.»','"The four pages. In each one there was an Aldoria, and in each one the river was flowing. Did you notice? In all of them."'),
  T88('«Il fiume non è un fiume. È il confine. Le Aldorie stanno una accanto all\'altra come le pagine di un libro, e l\'acqua le tiene separate: una pagina non tocca mai l\'altra.»','"The river is not a river. It is the border. The Aldorias lie side by side like the pages of a book, and the water keeps them apart: one page never touches another."'),
  T88('«In mille Aldorie il sigillo di Eldora non si è mai slegato. Nella tua sì. La terra ha tremato, il fiume si è seccato, e il confine si è aperto. Il libro è uscito dal fango perché il fango non era più acqua.»','"In a thousand Aldorias the seal of Eldora never came undone. In yours it did. The earth shook, the river dried up, and the border opened. The book came out of the mud because the mud was no longer water."'),
  T88('«Io cammino lungo i confini da prima dei Fondatori. Non ho una forma perché ne ho avute troppe. Non ho una città perché le ho viste tutte. E adesso, per la prima volta, ho una strada: il letto del tuo fiume.»','"I have walked along the borders since before the Founders. I have no shape because I have had too many. I have no city because I have seen them all. And now, for the first time, I have a road: the bed of your river."'),
  T88('«Ora sai dove aspettarmi.» L\'uomo senza forma si scioglie in mille colori. Sulla Riva secca restano le impronte di qualcuno che non ha piedi, e vanno tutte verso Aldoria.','"Now you know where to wait for me." The formless man melts into a thousand colours. On the Dry Bank remain the footprints of someone who has no feet, and they all lead towards Aldoria.')];
function vvFinale(){const o=vvO();if(!VVR.every(r=>o.p[r]))return;if(!o.fin){o.fin=1;P.g+=5000;try{gainXP(3000)}catch(_){}save();
    setTimeout(()=>{try{banner(T88('L\'ultima pagina','The last page'),T88('Il Voxeliaverse · continua nell\'Atto III','The Voxeliaverse · continues in Act III'),'corona')}catch(_){}},300)}
  vvFinShow(0)}
function vvFinShow(i){i=Math.max(0,Math.min(VVFIN.length-1,i|0));let el=$('vvfin');if(!el){el=document.createElement('div');el.id='vvfin';document.body.appendChild(el)}
  el.style.cssText='position:fixed;inset:0;z-index:60;display:flex;align-items:center;justify-content:center;background:rgba(6,4,14,.8)';
  el.innerHTML=`<div style="width:min(760px,94vw);background:#120c1e;border:2px solid #c8a8ff;border-radius:10px;padding:26px 30px;color:#efe8ff;font-family:Georgia,serif;box-shadow:0 10px 40px #000">
    <div style="font-size:13px;letter-spacing:3px;color:#c8a8ff">${esc(T88('L\'ULTIMA PAGINA','THE LAST PAGE'))} · ${i+1} / ${VVFIN.length}</div>
    <p style="font-size:18px;line-height:1.6;margin:16px 0 20px">${esc(VVFIN[i])}</p>
    <div style="display:flex;justify-content:space-between"><button onclick="vvFinShow(${i-1})" ${i?'':'disabled'}>‹</button><button onclick="vvFinClose()">${esc(T88('Chiudi','Close'))}</button><button onclick="vvFinShow(${i+1})" ${i<VVFIN.length-1?'':'disabled'}>›</button></div></div>`}
function vvFinClose(){const el=$('vvfin');if(el)el.style.display='none'}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(e&&e.nid==='senzaforma'&&Zk==='vvriva'&&VVR.every(r=>vvO().p[r]))h=a2Ins(h,`<div class="qb"><b>📜 ${esc(T88('L\'ultima pagina','The last page'))}</b><br><button onclick="cl();vvFinale()">${esc(vvO().fin?T88('Riascolta','Listen again'):T88('Ascolta','Listen'))}</button></div>`)}catch(_){}return h}}
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{if(P&&P.vv&&P.vv.fin)h+=`<h4>🌌 ${esc(T88('Il Voxeliaverse: l\'ultima pagina','The Voxeliaverse: the last page'))}</h4><p class="mu">${esc(T88('Il fiume è il confine fra le Aldorie. Il letto asciutto è la strada dell\'uomo senza forma.','The river is the border between the Aldorias. The dry bed is the formless man\'s road.'))}</p><button onclick="vvFinale()">${esc(T88('Rileggi','Read again'))}</button>`}catch(_){}return h}}
[['L\'ULTIMA PAGINA','THE LAST PAGE'],['Riascolta','Listen again'],['Ascolta','Listen'],['Rileggi','Read again']].forEach(([a,b])=>T88(a,b));

/* ---------- 9.2 · la guerra fra le realtà, nelle parole dell'uomo senza forma ---------- */
const VVGUERRA=[
  T88('Mentre tu dormivi nella tua Aldoria, in altre cento Aldorie si combatteva. Non contro i goblin, non contro i lich: contro la stessa cosa, ovunque.','While you slept in your Aldoria, in a hundred other Aldorias there was fighting. Not against goblins, not against liches: against the same thing, everywhere.'),
  T88('Ho visto un\'Aldoria dove Brunilde guida un esercito di scribi armati di campane. Un\'altra dove il Leviatano combatte dalla nostra parte. Un\'altra ancora che è caduta in una notte sola, e di cui non resta neanche il fiume.','I have seen an Aldoria where Brunilde leads an army of scribes armed with bells. Another where the Leviathan fights on our side. Yet another that fell in a single night, and of which not even the river remains.'),
  T88('Le realtà che resistono si sono unite. Passano da un confine all\'altro lungo i fiumi asciutti, come quello su cui stai camminando adesso. Sono tante. Non abbastanza.','The realities that hold out have joined together. They pass from one border to the next along the dried rivers, like the one you are walking on now. There are many of them. Not enough.'),
  T88('Per te è ancora presto. Prima devo mostrarti alcune cose. Poi ci uniremo agli altri per sconfiggerlo.','It\'s still too early for you. First I must show you some things. Then we will join the others to defeat it.')];
const VVCHI=[T88('Sconfiggere chi?','Defeat whom?'),T88('Non ancora. Scoprire chi è sarà una rivelazione pesante, e non so se tu sarai pronto a riceverla.','Not yet. Finding out who it is will be a heavy revelation, and I don\'t know if you will be ready to receive it.')];
// dopo ogni pagina l'uomo senza forma dice un pezzo in più, di sé e della guerra
const VVSFN=[
  T88('Quattro porte, quattro Aldorie che conosci senza esserci mai stato. Ognuna ti insegnerà una cosa che ti servirà in guerra.','Four doors, four Aldorias you know without ever having been there. Each one will teach you something you will need in the war.'),
  T88('Una pagina. Hai visto cosa succede quando qualcuno sceglie diversamente. Il nemico vive di queste scelte: di ogni porta lasciata chiusa.','One page. You\'ve seen what happens when someone chooses differently. The enemy lives on these choices: on every door left shut.'),
  T88('Due pagine. Una volta anch\'io avevo una forma sola, e un\'Aldoria sola. Il nemico me l\'ha presa. Da allora le guardo tutte, per non perderne un\'altra.','Two pages. Once I too had a single shape, and a single Aldoria. The enemy took it from me. Since then I watch them all, so as not to lose another.'),
  T88('Tre pagine. Nelle realtà vicine si combatte già sui ponti. Ho promesso agli altri che non sarei tornato da solo.','Three pages. In the nearby realities they are already fighting on the bridges. I promised the others I wouldn\'t come back alone.')];
{const f0=vvSfLine;vvSfLine=function(){if(!vvLibro())return f0();const n=VVR.filter(r=>vvO().p[r]).length;return n<4?VVSFN[n]:f0()}}
let VVWAR=null;
function vvGuerra(){VVWAR={pg:VVGUERRA,i:0,chi:0};pn('npc')}
function vvWarPage(){const A=VVWAR;if(!A)return;if(A.i<A.pg.length-1){A.i++;pn('npc');return}A.chi=1;pn('npc')}
function vvChi(){if(!VVWAR)VVWAR={pg:VVGUERRA,i:VVGUERRA.length-1};VVWAR.chi=2;vvO().q=1;save();pn('npc')}
{const a0=act;act=function(e){if(e&&e.k==='npc')VVWAR=null;return a0(e)}}
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(!e||e.nid!=='senzaforma'||Zk!=='vvriva')return h;const A=VVWAR,tit='🌌 '+T88('La guerra fra le realtà','The war between realities');
  if(A){if(A.chi===2){h=a1Line(h,VVCHI[1],tit+' · '+VVCHI[0]);return h.replace(/<div class="dlgo">[\s\S]*$/,`<div class="dlgo"><button onclick="VVWAR=null;pn('npc')">${esc(T88('Fine','Done'))}</button></div>`)}
    if(A.chi===1){h=a1Line(h,A.pg[A.pg.length-1],tit);return h.replace(/<div class="dlgo">[\s\S]*$/,`<div class="dlgo"><button onclick="vvChi()">«${esc(VVCHI[0])}»</button> <button onclick="VVWAR=null;pn('npc')">${esc(T88('Fine','Done'))}</button></div>`)}
    h=a1Line(h,A.pg[A.i],tit);return h.replace(/<div class="dlgo">[\s\S]*$/,`<div class="dlgo"><button onclick="vvWarPage()">${esc(T88('Continua','Continue'))} ▸</button><span class="mu"> ${A.i+1}/${A.pg.length}</span></div>`)}
  if(vvLibro())h=a2Ins(h,`<div class="qb"><b>${esc(tit)}</b><br><button onclick="vvGuerra()">${esc(vvO().q?T88('Riascolta','Listen again'):T88('Ascolta','Listen'))}</button></div>`)}catch(x){console.warn('Voxeliaverse',x)}return h}}
T88('La guerra fra le realtà','The war between realities');
// il finale parla anche della guerra
VVFIN.push(T88('Nel vuoto, lontano, una realtà si spegne. Poi un\'altra si accende, come se qualcuno avesse risposto a un segnale. La guerra ti aspetta. Ma non ancora.','In the void, far away, a reality goes out. Then another lights up, as if someone had answered a signal. The war is waiting for you. But not yet.'));
// l'obiettivo in alto, alla Riva secca
{const s0=storyObj;storyObj=function(sh){try{if(P&&Zk==='vvriva'){const n=VVR.filter(r=>vvO().p[r]).length,V=T88('Voxeliaverse · {0}','Voxeliaverse · {0}');
  if(!vvLibro())return V.replace('{0}',T88('Trova il libro A502, sepolto nel fiume di Aldoria','Find the book A502, buried in the river of Aldoria'));
  if(n<4)return V.replace('{0}',T88('Apri una porta di fango: pagine {0}/4','Open a mud door: pages {0}/4').replace('{0}',n));
  if(!vvO().fin)return V.replace('{0}',T88('Parla con l\'uomo senza forma: l\'ultima pagina','Talk to the formless man: the last page'));
  return V.replace('{0}',T88('Continua nell\'Atto III','Continues in Act III'))}}catch(_){}return s0(sh)}}
