/* ================= 9.2 · IL VOXELIAVERSE: I FILMATI =================
   - vv_prologo: la prima volta alla Riva secca. Oltre la nostra realtà ce ne sono centinaia, forse di più, sospese nel
     vuoto come isole, e combattono una guerra contro un nemico comune: un'ombra enorme che non si vede mai bene.
     Il palco della guerra è Z.vvguerra (caselle vuote): le isole, i ponti, gli eserciti e l'ombra li disegna vvWarFx.
   - vv_<realtà>_a (l'arrivo, la prima volta), vv_<realtà>_m (a metà capitolo), vv_<realtà>_b (dopo la pagina). */
Z.vvguerra={n:T88('Il confine','The border'),lv:20,N:44,bg:'#05030a',a:'#05030a',b:'#05030a',o:'#05030a',wl:'#05030a',wh:0,dist:1,nolamp:1,mus:'vv_guerra',
  gen:({n})=>{for(let y=0;y<n;y++)for(let x=0;x<n;x++){M[y][x]=9;DEC[y][x]=''}M[22][22]=0;return[22,22]}};
// le isole-realtà: posto, quota, colore della terra, del tetto, se combatte, quando si spegne (secondi), quanto è grande
const VVISOLE=[[6,6,-6,'#5a8a3a','#8a3a2a',1,0,3],[16,4,4,'#9a8a5a','#3a5a8a',1,0,3],[28,6,-2,'#6a7a8a','#5a3a6a',1,4.2,2],[38,8,6,'#7a6a5a','#2a6a4a',0,0,3],
  [8,18,8,'#5a7a4a','#a8402f',1,0,2],[20,16,-8,'#8a7a6a','#4a4a54',1,0,4],[32,18,2,'#6a8a6a','#2f6a4a',1,3,3],[42,20,-4,'#5a5a6a','#6a4a2a',0,0,2],
  [4,30,0,'#7a8a5a','#3a5a8a',1,2.4,3],[16,28,6,'#5a6a7a','#8a3a2a',1,0,3],[28,30,-6,'#8a8a5a','#5a3a6a',1,0,2],[38,32,4,'#6a5a5a','#4a4a54',1,5,3],
  [10,40,-2,'#5a8a5a','#a8402f',0,0,2],[22,40,8,'#7a7a6a','#2a6a4a',1,0,3],[34,42,0,'#6a6a7a','#6a4a2a',1,0,2]];
const VVPONTI=[[0,1],[1,2],[4,5],[5,6],[8,9],[9,10],[0,4],[5,9],[6,10],[10,14],[9,13],[2,6],[6,11],[11,14]];
function vvWarFx(lt,o){o=o||{};const D=(x,y,z,w,d,h,c,l)=>box(x,y,z,w,d,h,c,l);const fl=k=>Math.max(0,Math.sin(lt*7+k*1.7));
  const L=VVISOLE.map((q,i)=>Object.assign({i},{x:q[0],y:q[1],z:q[2]+Math.sin(lt*.6+i)*1.2,c:q[3],r:q[4],war:q[5],off:q[6],s:q[7]})).sort((a,b)=>(a.x+a.y)-(b.x+b.y));
  // i ponti di luce fra le isole, con gli eserciti in marcia
  for(const[a,b]of VVPONTI){const A=VVISOLE[a],B=VVISOLE[b];const n=12;for(let k=0;k<=n;k++){const u=k/n,x=A[0]+(B[0]-A[0])*u,y=A[1]+(B[1]-A[1])*u,z=A[2]+(B[2]-A[2])*u;D(x-.2,y-.2,z,.4,.4,.6,'#4a3a7a',1.3);
      if(o.armi&&k>1&&k<n-1){const s=k<n/2,c=s?'#c0282a':'#3a6ad8',sw=Math.sin(lt*9+k)*.15;D(x-.16,y-.16,z+.6,.32,.32,9,c);D(x-.13,y-.13,z+9.6,.26,.26,3,'#e8c8a0');D(x+.16,y-.04+sw,z+5,.06,.06,10,'#c8ccd8');D(x-.28,y-.12,z+3,.08,.36,5,s?'#8a1a1a':'#2a4a9a');if(fl(k+a)>.9)D(x-.6,y-.6,z+5,1.2,1.2,.4,'#fff6d8',2.2)}}}
  for(const I of L){const spenta=o.spegni&&I.off&&lt>I.off,k=spenta?Math.max(0,1-(lt-I.off)*.8):1,s=I.s,c=spenta?'#1a1420':I.c,dk=spenta?'#1a1220':'#5a4646';
    // la roccia sotto l'isola, che si stringe verso il basso
    D(I.x-s,I.y-s,I.z-6,s*2,s*2,6,dk);D(I.x-s*.7,I.y-s*.7,I.z-14,s*1.4,s*1.4,8,dk);D(I.x-s*.35,I.y-s*.35,I.z-22,s*.7,s*.7,8,dk);D(I.x-s,I.y-s,I.z,s*2,s*2,1.2,c,k>.5?1:.6);
    // le case di ogni Aldoria (sempre la stessa forma: è sempre Aldoria), la torre del castello e il fiume
    const W=spenta?'#2a2028':'#d8c8a0',R=spenta?'#201820':I.r;
    D(I.x-s+.3,I.y-s+.3,I.z+1.2,1.4,1.2,22,W);D(I.x-s+.2,I.y-s+.2,I.z+23.2,1.6,1.4,5,R);
    D(I.x+.1,I.y-.9,I.z+1.2,1,1,34,spenta?'#2a2028':'#c8b89a');D(I.x,I.y-1,I.z+35.2,1.2,1.2,5,R);
    D(I.x-s+.4,I.y+s-1.4,I.z+1.2,1.2,1,16,W);D(I.x-s+.3,I.y+s-1.5,I.z+17.2,1.4,1.2,4,R);
    D(I.x-s,I.y+.2,I.z+1.2,s*2,.4,.3,spenta?'#1a1a2a':'#3a7ad8',spenta?1:1.2);
    if(I.war&&!spenta){for(let j=0;j<3;j++)if(fl(I.i*3+j)>.82)D(I.x-s+.4+j*.7,I.y-.3+j*.4,I.z+3+j*4,.9,.9,.9,'#ffb04a',2.2);D(I.x-.06,I.y+.8,I.z+1.2,.12,.12,14,'#5a4a3a');D(I.x-.04,I.y+.84,I.z+10,.06,.9,4,'#c0282a')}
    if(spenta&&k>0)D(I.x-s,I.y-s,I.z+1.2,s*2,s*2,.4,'#6a2a8a',1+k)}
  // l'ombra: enorme, ai margini, non si vede mai bene; solo un occhio che si apre
  if(o.ombra){const a=Math.min(1,lt/3),x=46,y=-4;for(let i=0;i<14;i++){const h=(50+((i*37)%30))*a;D(x-i*.5,y+i*1.3,-30+Math.sin(lt*.7+i)*3,4,4,h,'#060309',.5);D(x-i*.5-.05,y+i*1.3-.05,-30+h,4.1,4.1,.3,'#1a0a2a',1)}if(lt>2.5){D(x-4,y+7,30,2.4,.3,1.4,'#ff2a2a',2.4);D(x-3.4,y+7.2,30.3,1,.25,.8,'#ffd0d0',2.6)}}}
const vvSF=(o)=>fA('c_senzaforma',Object.assign({n:'senzaforma'},o));
FILMS.vv_prologo={n:T88('Il Voxeliaverse · La guerra fra le realtà','The Voxeliaverse · The war between realities'),mus:'vv_guerra',L:[
  {d:6,st:'vvriva',cam:[[8,9,1.1],[8,8.4,1.35]],who:T88('L\'uomo senza forma','The formless man'),tx:T88('«Hai sempre creduto che la tua Aldoria fosse l\'unica. Tutti lo credono, all\'inizio.»','"You always believed your Aldoria was the only one. Everyone believes that, at first."'),
   act:[fA('hero',{hero:1,p:[8,10.5],f:[0,-1]}),vvSF({p:[8,8],f:[0,1]})],drop:['senzaforma']},
  {d:7,st:'vvguerra',cam:[[10,10,.55],[26,26,.6]],tx:T88('Oltre il confine ce ne sono centinaia. Forse di più. Ognuna con la sua Aldoria, il suo fiume, i suoi re, le sue scelte.','Beyond the border there are hundreds of them. Perhaps more. Each with its own Aldoria, its own river, its own kings, its own choices.'),fx:lt=>vvWarFx(lt,{})},
  {d:7,st:'vvguerra',cam:[[18,14,.85],[22,24,.95]],tx:T88('E tutte, adesso, combattono. Sui ponti fra una realtà e l\'altra marciano eserciti che non si sono mai visti, sotto bandiere che non si somigliano.','And all of them, now, are fighting. On the bridges between one reality and another march armies that have never met, under banners that look nothing alike.'),fx:lt=>vvWarFx(lt,{armi:1})},
  {d:8,st:'vvguerra',cam:[[24,20,.6],[30,14,.5]],tx:T88('Combattono lo stesso nemico. Le realtà si spengono una dopo l\'altra, e ogni volta la sua ombra si allunga un poco di più.','They fight the same enemy. The realities go out one after another, and each time its shadow stretches a little further.'),fx:lt=>vvWarFx(lt,{armi:1,spegni:1,ombra:1})},
  {d:7,st:'vvriva',cam:[[8,9.2,1.5],[8,9.4,1.7]],who:T88('L\'uomo senza forma','The formless man'),tx:T88('«Per te è ancora presto. Prima devo mostrarti alcune cose. Poi ci uniremo agli altri.»','"It\'s still too early for you. First I must show you some things. Then we will join the others."'),
   act:[fA('hero',{hero:1,p:[8,10.5],f:[0,-1]}),vvSF({p:[8,8.6],f:[0,1]})],drop:['senzaforma']}]};
// i filmati delle realtà: l'arrivo, il momento a metà, la fine
const vvC_=(id,p,f,o)=>fA('c_'+id,Object.assign({n:id,p,f:f||[0,1]},o||{}));
Object.assign(FILMS,{
 vv_ciamb_a:{n:T88('Il trono del Ciambellano · L\'arrivo','The Chamberlain\'s throne · Arrival'),mus:'vv_ciamb',L:[
  {d:6,st:'vv_ciamb',cam:[[11,11,.9],[11,13,1.1]],tx:T88('Un villaggio: quattro case, una fontana, un muro. È Aldoria come era prima di tutto. Prima di te.','A village: four houses, a fountain, a wall. It is Aldoria as it was before everything. Before you.'),act:[fA('hero',{hero:1,p:[11.5,15.5],f:[0,-1]})]},
  {d:6,st:'vv_ciamb',cam:[[9,10,1.3],[9,9.5,1.45]],who:T88('Il mercante Ugo','Ugo the merchant'),tx:T88('«Lo dicono tutte le mattine, da vent\'anni: arriva l\'eroe dalla strada del sud. Non arriva mai nessuno.»','"They\'ve said it every morning, for twenty years: the hero is coming along the south road. Nobody ever comes."'),act:[fA('hero',{hero:1,p:[11.5,14],f:[-1,-1]}),vvC_('ugo',[8.5,9.5])]}]},
 vv_ciamb_m:{n:T88('Il trono del Ciambellano · La fontana','The Chamberlain\'s throne · The fountain'),mus:'vv_ciamb',L:[
  {d:7,st:'vv_ciamb',cam:[[11.5,12,1.4],[11.5,12.4,1.6]],night:.8,who:T88('Il Ciambellano','The Chamberlain'),tx:T88('«Nessun eroe, come ti avevo promesso. La Corona resta in sei pezzi, e il regno è tuo.»','"No hero, as I promised you. The Crown stays in six pieces, and the kingdom is yours."'),act:[vvC_('ciambellano',[12,13.5],[0,-1])]},
  {d:5,st:'vv_ciamb',cam:[[12,13.5,1.6],[12,14,1.8]],night:.8,tx:T88('Poi il Ciambellano alza gli occhi dall\'acqua. E ti vede.','Then the Chamberlain looks up from the water. And he sees you.'),act:[vvC_('ciambellano',[12,13.5],[0,1]),fA('hero',{hero:1,p:[12,15.5],f:[0,-1]})]}]},
 vv_ciamb_b:{n:T88('Il trono del Ciambellano · Un eroe','The Chamberlain\'s throne · A hero'),mus:'vv_ciamb',L:[
  {d:7,st:'vv_ciamb',cam:[[11.5,13,1.2],[11.5,13.5,1.4]],who:T88('Il mercante Ugo','Ugo the merchant'),tx:T88('«Allora esistono. Gli eroi esistono davvero.» Uno dopo l\'altro, gli abitanti escono dalle case e spengono le candele nere.','"So they do exist. Heroes really exist." One after another, the people come out of their houses and put out the black candles.'),
   act:[fA('hero',{hero:1,p:[12,14.5],f:[0,-1]}),vvC_('ugo',[10.5,13.5],[1,0]),vvC_('lia',[13.5,13.5],[-1,0])]},
  {d:6,st:'vv_ciamb',cam:[[11.5,14,1.3],[11.5,14,1.1]],tx:T88('Qui, la strada del sud porterà finalmente qualcuno. Sulla fontana galleggia una pagina asciutta.','Here, the south road will finally bring someone. A dry page floats on the fountain.'),act:[fA('hero',{hero:1,p:[12,14.5],f:[0,-1]})]}]},
 vv_pietra_a:{n:T88('La Regina di Pietra · L\'arrivo','The Stone Queen · Arrival'),mus:'vv_pietra',L:[
  {d:6,st:'vv_pietra',cam:[[24,24,.7],[22,26,.9]],tx:T88('Aldoria, ma grigia. Ogni pozzo è murato, e ogni muro ha l\'orecchio di una guardia.','Aldoria, but grey. Every well is walled up, and every wall has a guard\'s ear.'),act:[fA('hero',{hero:1,p:[22.5,26.5],f:[0,-1]})]},
  {d:6,st:'vv_pietra',cam:[[6,11,1.3],[6,11.4,1.5]],who:T88('La Regina Elara','Queen Elara'),tx:T88('«Niente pozzi. Niente cantine. Niente domande. È così che si protegge una città.»','"No wells. No cellars. No questions. That is how you protect a city."'),act:[vvC_('elara',[5.5,11],[0,1])]}]},
 vv_pietra_m:{n:T88('La Regina di Pietra · L\'arresto','The Stone Queen · The arrest'),mus:'vv_pietra',L:[
  {d:6,st:'vv_pietra',cam:[[23,8,1.3],[23,9,1.5]],who:T88('Il Capitano Marcus','Captain Marcus'),tx:T88('«In nome della Regina: fermo dove sei.»','"In the name of the Queen: stay where you are."'),act:[fA('hero',{hero:1,p:[23.5,9.5],f:[0,-1]}),vvC_('marcus',[23.5,7],[0,1]),vvC_('guardia',[22,8],[1,1])]},
  {d:5,st:'vv_pietra',cam:[[6,12,1.4],[6,12,1.6]],tx:T88('La cella è sotto il castello. Dal muro, da lontano, arriva il rumore di qualcuno che conta.','The cell is under the castle. From the wall, from far away, comes the sound of someone counting.'),act:[fA('hero',{hero:1,p:[6.5,12.5],f:[0,-1]})]}]},
 vv_pietra_b:{n:T88('La Regina di Pietra · Gli occhi aperti','The Stone Queen · Open eyes'),mus:'vv_pietra',L:[
  {d:7,st:'vv_pietra',cam:[[24,24,1],[24,23,1.2]],tx:T88('Dal pozzo grande escono luci piccole, una dopo l\'altra: i bambini della notte della nebbia. Salgono e non tornano più giù.','From the big well come small lights, one after another: the children of the night of the fog. They rise and never go back down.'),act:[fA('hero',{hero:1,p:[24,26],f:[0,-1]})]},
  {d:7,st:'vv_pietra',cam:[[6,11,1.3],[6,11,1.5]],who:T88('La Regina Elara','Queen Elara'),tx:T88('«Li ho lasciati sotto per vent\'anni. Tu li hai fatti uscire in un giorno.» Sulla piazza, la statua della Regina apre gli occhi.','"I left them below for twenty years. You let them out in a day." In the square, the Queen\'s statue opens its eyes.'),act:[vvC_('elara',[5.5,11],[0,1]),fA('hero',{hero:1,p:[6,13],f:[0,-1]})]}]},
 vv_thal_a:{n:T88('Thalassa sommersa · L\'arrivo','Thalassa sunken · Arrival'),mus:'vv_thal',L:[
  {d:6,st:'vv_thal',cam:[[24,24,.7],[22,26,.9]],tx:T88('Aldoria è in festa: bandiere, musica, trent\'anni di pace. Ma sulla riva del fiume l\'acqua porta legno verde giada.','Aldoria is celebrating: flags, music, thirty years of peace. But on the river bank the water carries jade-green wood.'),act:[fA('hero',{hero:1,p:[22.5,26.5],f:[0,-1]})]}]},
 vv_thal_m:{n:T88('Thalassa sommersa · I due Re','Thalassa sunken · The two Kings'),mus:'vv_thal',L:[
  {d:7,st:'vv_thal',cam:[[5.5,10,1.4],[5.5,10.5,1.6]],who:T88('Re Aldric','King Aldric'),tx:T88('«Mio fratello aveva ragione, e io l\'ho ascoltato. Non succederà mai più che un Re di Aldoria non ascolti.»','"My brother was right, and I listened to him. Never again will a King of Aldoria fail to listen."'),act:[vvC_('re',[5,10],[0,1]),vvC_('malakar_p',[6.2,10],[0,1]),fA('hero',{hero:1,p:[5.5,12.5],f:[0,-1]})]},
  {d:6,st:'vv_thal',cam:[[6.2,10,1.6],[6.2,10,1.8]],tx:T88('Mentre la folla applaude, Malakar guarda il mare. Il sorriso gli scivola via dalla faccia.','While the crowd applauds, Malakar looks at the sea. The smile slides off his face.'),act:[vvC_('malakar_p',[6.2,10],[1,1])]}]},
 vv_thal_b:{n:T88('Thalassa sommersa · Due Re in mare','Thalassa sunken · Two Kings at sea'),mus:'vv_thal',L:[
  {d:7,st:'vv_thal',cam:[[24,24,.9],[24,26,1.1]],tx:T88('Il fiume torna a scorrere. Sulla riva, i due fratelli preparano una barca sola.','The river flows again. On the bank, the two brothers prepare a single boat.'),act:[vvC_('re',[23,26],[0,1]),vvC_('malakar_p',[25,26],[0,1])]},
  {d:7,st:'vv_thal',cam:[[24,26,1.2],[24,27,1.4]],who:T88('Malakar','Malakar'),tx:T88('«Thalassa ha pagato per noi. Andiamo a vedere se c\'è ancora qualcuno da salvare. Tutti e due, stavolta.»','"Thalassa paid for us. Let\'s go and see if there is still someone to save. Both of us, this time."'),act:[vvC_('malakar_p',[25,26],[-1,0]),vvC_('re',[23,26],[1,0]),fA('hero',{hero:1,p:[24,28],f:[0,-1]})]}]},
 vv_occhi_a:{n:T88('La città degli occhi chiusi · L\'arrivo','The city of closed eyes · Arrival'),mus:'vv_occhi',L:[
  {d:7,st:'vv_occhi',cam:[[36,36,.6],[35,42,.85]],tx:T88('La gente cammina con le palpebre cucite. Nessuno ti guarda: nessuno può. Sul balcone del castello, il Re sorride.','People walk with their eyelids sewn shut. No one looks at you: no one can. On the castle balcony, the King smiles.'),act:[fA('hero',{hero:1,p:[35.5,43.5],f:[0,-1]})]}]},
 vv_occhi_m:{n:T88('La città degli occhi chiusi · Il fantasma','The city of closed eyes · The ghost'),mus:'vv_occhi',L:[
  {d:6,st:'vv_occhi',cam:[[37,5,1.4],[37,5.5,1.6]],who:T88('Il Capitano Marcus','Captain Marcus'),tx:T88('«Chi c\'è? Hai una voce che non conosco. Un fantasma, forse.»','"Who\'s there? You have a voice I don\'t know. A ghost, maybe."'),act:[vvC_('marcus',[37.5,4],[0,1]),fA('hero',{hero:1,p:[37.5,6.5],f:[0,-1]})]}]},
 vv_occhi_b:{n:T88('La città degli occhi chiusi · La Corona spezzata','The city of closed eyes · The Crown broken'),mus:'vv_occhi',L:[
  {d:7,st:'vv_occhi',cam:[[12,16,1.2],[12,15,1.4]],who:T88('Malakar','Malakar'),tx:T88('«Vent\'anni fa non ho avuto il coraggio. Stavolta sì.» Malakar alza la Corona e la spezza sul ginocchio. Sei schegge volano nel cielo.','"Twenty years ago I didn\'t have the courage. This time I do." Malakar raises the Crown and breaks it over his knee. Six splinters fly into the sky.'),act:[vvC_('malakar_p',[12,15],[0,1]),fA('hero',{hero:1,p:[12,17],f:[0,-1]})]},
  {d:7,st:'vv_occhi',cam:[[36,36,.8],[36,38,1]],tx:T88('In tutta la città si sentono fili che si spezzano. La gente apre gli occhi, per la prima volta in vent\'anni, e il primo che vede sei tu.','Throughout the city you hear threads snapping. People open their eyes, for the first time in twenty years, and the first person they see is you.'),act:[fA('hero',{hero:1,p:[36,38],f:[0,1]})]}]}});
// quando partono: il prologo la prima volta alla Riva secca; l'arrivo la prima volta in ogni realtà
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{if(!started||!P)return r;const o=vvO();
  if(k==='vvriva'&&!o.pr){o.pr=1;save();setTimeout(()=>filmPlay('vv_prologo'),300)}
  const z=Z[k];if(z&&z.vvr){const c=vvC(z.vvr);if(!c.a){c.a=1;save();setTimeout(()=>filmPlay('vv_'+z.vvr+'_a'),300)}}}catch(x){console.warn('Voxeliaverse',x)}return r}}
// si rivedono da «Prologo e filmati», nella lista delle scene
const VVFILM=['vv_prologo',...VVR.flatMap(r=>['vv_'+r+'_a','vv_'+r+'_m','vv_'+r+'_b'])];
{const f0=filmMenu;filmMenu=function(){f0();try{const el=$('fmenu'),box=el&&el.querySelector('.fmb');if(!box)return;const seen=fSeen(),all=typeof DEV!=='undefined'&&DEV.on;let h=`<h4>🌌 ${esc(T88('Il Voxeliaverse','The Voxeliaverse'))}</h4>`;
  for(const id of VVFILM){const F=FILMS[id],ok=all||seen[id];h+=`<div class="it"><span>${ok?'🎬 '+esc(F.n):'🔒 <span class="mu">'+esc(T88('Ancora da scoprire','Still to discover'))+'</span>'}</span><span>${ok?`<button onclick="filmMenuClose();filmPlay('${id}',()=>{$('menu').style.display='';music('menu')})">▶ ${esc(T88('Guarda','Watch'))}</button>`:''}</span></div>`}
  const b=box.lastElementChild;const d=document.createElement('div');d.innerHTML=h;box.insertBefore(d,b)}catch(x){console.warn('Voxeliaverse',x)}}}
[['Ancora da scoprire','Still to discover'],['Guarda','Watch'],['Il Voxeliaverse','The Voxeliaverse']].forEach(([a,b])=>T88(a,b));
// nei filmati delle realtà i personaggi in scena sono attori: quelli fermi nella mappa con lo stesso nome non si disegnano
for(const id of VVFILM)for(const s of FILMS[id].L){const d=(s.act||[]).map(a=>a.n).filter(Boolean);if(d.length)s.drop=[...new Set([...(s.drop||[]),...d])]}
