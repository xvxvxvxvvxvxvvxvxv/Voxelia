/* ================= 8.18: IL PALAZZO DI TOLOMINO, AD ALDORIA VECCHIA =================
   Il palazzo in rovina di Tolomino, l'inventore della tecnologia eldoriana (magia e scienza insieme). Quattro stanze:
   il laboratorio, la biblioteca, l'osservatorio crollato e, al centro, la sala del portale spento.
   Sei segreti (TOL1) raccontano Tolomino, le sue macchine, il portale e il Culto dell'Occhio che ha trovato il modo di
   cambiare la storia viaggiando nel portale, con un uomo senza nome. Sono un elenco a parte: non contano per la verità
   su Aldoria Vecchia (truthDone resta legato ai 27 segreti). Stato in P.a1x.tol. */
/* 8.18.1: dentro è un palazzo abbandonato da decenni: colori spenti, macchine distrutte, stanze vuote, polvere.
   ǀ macchina rotta · Ƕ macerie · Ʌ l'anello del portale spento · ɤ il telescopio caduto (celle bloccate, disegnate da TOLD) */
Z.tolomino=Object.assign({lv:0,N:18,bg:'#0b0b0e',int:1,out:'vecchia'},RM8(T88('Il Palazzo di Tolomino','The Palace of Tolomino'),[
  '##################',
  '#ǀ.ǀ.A.T#S.ǶǶ.Ƕ.S#',
  '#.......#........#',
  '#T..ǀ...#..T..Ƕ..#',
  '#.......#........#',
  '#Ƕ.....ǀ#Ƕ......S#',
  '####.#######.#####',
  '#................#',
  '#..........Ƕ.....#',
  '#..Ƕ....ɅɅ.......#',
  '#.............ǀ..#',
  '#................#',
  '####.########.####',
  '#ǶǶ.....#b..ɤ...b#',
  '#.......#........#',
  '#b..ǀ...#..ʘ.....#',
  '#.......#........#',
  '#########D########'],{c:['#4c4a50','#46444a','#5c5a60'],mus:'vecchia'}));
const TOL1=[
  {id:'t1',x:2,y:2,look:'book',ti:T88('Il quaderno di Tolomino','Tolomino\'s notebook'),tx:T88('«Gli scribi di Eldora scrivevano i nomi per tenere le cose al loro posto. Io scrivo ingranaggi. Un ingranaggio è un nome che si muove: magia per volere, scienza per sapere come. Li chiamano "tecnologia eldoriana". Io la chiamo pazienza.»\n\n— Tolomino',
    '"The scribes of Eldora wrote names to keep things in their place. I write gears. A gear is a name that moves: magic to want, science to know how. They call it "Eldorian technology". I call it patience."\n\n— Tolomino')},
  {id:'t2',x:6,y:4,look:'box',ti:T88('La macchina che pensa','The thinking machine'),tx:T88('Una cassa piena di ingranaggi dello stesso metallo di quello di Ettore. Girano tutti, piano, nello stesso verso. Sul coperchio: «Prototipo XII. Ricorda le ultime tre ore. Non chiedetegli cosa ha visto.»',
    'A chest full of gears of the same metal as Ettore\'s. They all turn, slowly, in the same direction. On the lid: "Prototype XII. Remembers the last three hours. Don\'t ask it what it saw."')},
  {id:'t3',x:12,y:2,look:'book',ti:T88('Appunti sul portale','Notes on the portal'),tx:T88('«Il portale non porta in un luogo. Porta in un momento. Ho visto la piazza com\'era cento anni fa, e per un istante il fornaio mi ha salutato. Poi il portale si è chiuso, e il fornaio non c\'era più nemmeno nei registri.\n\nNon si passa senza cambiare qualcosa. Non si torna senza perdere qualcosa.»',
    '"The portal doesn\'t lead to a place. It leads to a moment. I saw the square as it was a hundred years ago, and for an instant the baker greeted me. Then the portal closed, and the baker wasn\'t even in the registers anymore.\n\nYou can\'t pass without changing something. You can\'t come back without losing something."')},
  {id:'t4',x:14,y:4,look:'note',ti:T88('Una lettera mai spedita','A letter never sent'),tx:T88('«Sono venuti di notte, con le candele nere. Non volevano le mie macchine: volevano il portale. Hanno detto che l\'Occhio "ricorda tutte le storie", e che chi sa entrare nel portale può scegliere quale storia sarà quella vera.\n\nHo detto di no. Sono tornati il giorno dopo. E il giorno dopo ancora.»',
    '"They came at night, with black candles. They didn\'t want my machines: they wanted the portal. They said the Eye "remembers every story", and that whoever knows how to enter the portal can choose which story will be the true one.\n\nI said no. They came back the next day. And the day after that."')},
  {id:'t5',x:7,y:10,look:'note',ti:T88('Il registro del portale','The portal register'),tx:T88('Una lista di date, scritta da mani diverse. Accanto a ogni data, una sola parola: «cambiato». L\'ultima riga è più recente delle altre, con l\'inchiostro ancora lucido:\n\n«Il culto ha trovato la strada. Ce l\'ha mostrata lui.»',
    'A list of dates, written by different hands. Beside each date, a single word: "changed". The last line is more recent than the others, the ink still glossy:\n\n"The cult has found the way. He showed it to us."')},
  {id:'t6',x:3,y:14,look:'note',ti:T88('L\'uomo senza nome','The man with no name'),tx:T88('L\'ultima pagina del quaderno di Tolomino, strappata a metà.\n\n«È arrivato dal portale, ma il portale era spento. Non ha detto il suo nome: credo che non ne abbia uno. Sapeva cose che non sono ancora successe. Ha guardato le mie macchine e ha sorriso, come si sorride a un bambino che gioca.\n\nIl culto lo segue. Io me ne vado stanotte. Se qualcuno trova queste righe: non entrate nel portale. Lui vi aspetta dall\'altra parte di ogni storia.»',
    'The last page of Tolomino\'s notebook, torn in half.\n\n"He came through the portal, but the portal was off. He didn\'t say his name: I don\'t think he has one. He knew things that haven\'t happened yet. He looked at my machines and smiled, the way you smile at a child playing.\n\nThe cult follows him. I am leaving tonight. If anyone finds these lines: don\'t enter the portal. He waits for you on the other side of every story."')}];
ITK.add('a1tol');
const tolN=()=>TOL1.filter(q=>a1Fix().tol[q.id]).length;
function tolRead(e){const q=TOL1.find(c=>c.id===e.id);if(!q)return;PA={ti:q.ti,sub:T88('Il Palazzo di Tolomino','The Palace of Tolomino')+' · '+(TOL1.indexOf(q)+1)+'/'+TOL1.length,tx:q.tx};pn('txt');tone(480,.12,'sine');
  const o=a1Fix();if(o.tol[q.id])return;o.tol[q.id]=1;gainXP(40);const n=tolN();banner('🜂 '+q.ti,T88('Segreti di Tolomino: {0}','Secrets of Tolomino: {0}').replace('{0}',n+'/'+TOL1.length),'pergamena');
  if(n===TOL1.length&&!o.tolR){o.tolR=1;P.g+=800;goldFly(800);setTimeout(()=>banner(T88('I segreti di Tolomino','The secrets of Tolomino'),T88('Il culto ha trovato il modo di cambiare la storia · +800 oro','The cult has found a way to change history · +800 gold'),'corona'),2400)}hud();save()}
{const a0=act;act=function(e){if(e&&e.k==='a1tol'){tolRead(e);return}return a0(e)}}
{const e0=ent;ent=function(e){if(e&&e.k==='a1tol'){const L=(SECL[e.look]||SECL.note).slice();if(!a1Fix().tol[e.id]&&dist(e,P)<3.6){const u=Math.sin(t*4+e.px)*2;L.push([-.03,-.03,7+u,.06,.06,.06,'#d8c8ff',1.6])}drawL(L,e.px,e.py,0,0);return}return e0(e)}}
// i segreti nel palazzo, l'ingresso ad Aldoria Vecchia
{const l0=loadPost;loadPost=function(k){l0(k);try{
    if(k==='tolomino')for(const q of TOL1)if(!ents.some(e=>e.k==='a1tol'&&e.id===q.id))ents.push({k:'a1tol',id:q.id,look:q.look,n:'',px:q.x+.5,py:q.y+.5});
    if(k==='tolomino')tolDecor();
  }catch(x){console.warn('Tolomino',x)}}}
// nel Diario (K), accanto ai segreti di Aldoria
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{const f=TOL1.filter(q=>a1Fix().tol[q.id]);if(f.length)h+=`<h4>🜂 ${esc(T88('Il Palazzo di Tolomino','The Palace of Tolomino'))} (${f.length}/${TOL1.length})</h4>`+f.map(q=>`<div class="qb"><b>${esc(q.ti)}</b><br><small>${esc(q.tx).replace(/\n/g,'<br>')}</small></div>`).join('')}catch(_){}return h}}

/* ================= 8.18.1: il palazzo da fuori, ad Aldoria Vecchia =================
   Un edificio vero (TB, come le case della città) nell'isolato a nord-est: tre piani di pietra grigia, il tetto sfondato,
   le finestre accecate dalle assi, la cupola dell'osservatorio spaccata, tubi e ingranaggi arrugginiti sulla facciata.
   La porta dà su un sentiero fino alla strada. */
const TOLB={x:59,y:7,w:11,h:8,dx:64};
{const g0=Z.vecchia.gen;Z.vecchia.gen=function(o){const sp=g0(o);try{const{x,y,w,h,dx}=TOLB,n=o.n;
    for(let yy=y-2;yy<=y+h+4;yy++)for(let xx=x-2;xx<=x+w+1;xx++){if(xx<2||yy<2||xx>n-3||yy>n-3)continue;if(M[yy][xx]!==4){M[yy][xx]=0;DEC[yy][xx]=''}}
    for(let i=ents.length-1;i>=0;i--){const e=ents[i];if(e.px>=x-2&&e.px<=x+w+2&&e.py>=y-2&&e.py<=y+h+5&&e.k!=='po')ents.splice(i,1)}
    o.H({x,y,w,h,st:'tol',wall:'#6e6a72',roof:'#38343c',ht:52,to:'tolomino',dx});
    for(let yy=y+h+1;yy<=20;yy++){M[yy][dx]=4;DEC[yy][dx]=''}
    const R2=(a,b)=>{let q=(a*73856093^b*19349663)>>>0;return(q%1000)/1000};
    for(let yy=y-2;yy<=y+h+3;yy++)for(let xx=x-2;xx<=x+w+1;xx++){if(M[yy][xx]!==0||xx===dx)continue;const r=R2(xx,yy);if(r<.16)o.D(xx,yy,'u');else if(r<.22)o.W(xx,yy,'ŵ')}
  }catch(x){console.warn('Tolomino fuori',x)}return sp}}
// il disegno del palazzo: un muro alla volta, come bld() per le case
{const b0=bld;bld=function(x,y,h){const b=TB[BM[y]&&BM[y][x]];if(b&&b.st==='tol'){tolBld(x,y,h,b);return}return b0(x,y,h)}}
function tolBld(x,y,h,b){const hs=(a,c)=>(((x*7349+y*1931+a*911)>>>0)%(c||100))/(c||100),fy=y===b.y+b.h-1,fx=x===b.x+b.w-1,lx=x===b.x,ty=y===b.y,edge=fy||fx||lx||ty;
  // il muro: più basso dove è crollato, con la pietra sbrecciata in cima
  const broke=(x===b.x+2&&ty)||(x===b.x+b.w-3&&fy)||(fx&&y===b.y+2)?22:0,ht=b.ht-broke-(edge?hs(1,4)*6:0);
  box(x,y,0,1,1,ht,b.wall,.82+h*.12);box(x,y,0,1,1,6,'#55525a',.8);
  if(edge)box(x+.1+hs(2)*.5,y+.1+hs(3)*.5,ht,.35,.35,3+hs(4)*4,'#5e5a62',.85);
  // le finestre su tre piani: buie, alcune chiuse da assi, i vetri rotti
  const win=(px,py,pw,pd)=>{for(let k=0;k<3;k++){const z=10+k*14;if(z+9>ht)break;box(px,py,z,pw,pd,9,'#0c0c10',1);if(hs(10+k,3)===0){box(px,py,z+2,pw,pd,1.4,'#5a4a36');box(px,py,z+6,pw,pd,1.4,'#5a4a36')}else if(hs(20+k,4)===1)box(px,py,z+5,pw*.5,pd,3,'#6a7a84',.6)}};
  if(fy&&x!==b.dx&&(x-b.x)%2===1)win(x+.3,y+.97,.4,.06);if(fx&&!fy&&(y-b.y)%2===1)win(x+.97,y+.3,.06,.4);
  // la porta grande, scardinata
  if(fy&&x===b.dx){box(x+.15,y+.96,0,.7,.08,20,'#2a2420');box(x+.1,y+.95,20,.8,.1,4,'#4a463e');box(x+.55,y+.99,0,.35,.06,17,'#4a3a2a',.8)}
  // il tetto: sfondato in più punti (si vedono le travi)
  const roofOk=!(hs(30,5)===0||(x>=b.x+3&&x<=b.x+5&&y>=b.y+2&&y<=b.y+4));
  if(roofOk)box(x-.03,y-.03,ht,1.06,1.06,4,b.roof,.9);else{box(x+.45,y,ht-2,.1,1,2,'#3a2e22');box(x,y+.45,ht-2,1,.1,2,'#3a2e22')}
  // la cupola dell'osservatorio, spaccata a metà
  if(x===b.x+b.w-3&&y===b.y+2){const z=ht+4;box(x-.4,y-.4,z,1.8,1.8,4,'#5a5660');for(let k=0;k<4;k++)box(x-.3+k*.12,y-.3+k*.12,z+4+k*4,1.6-k*.24,(1.6-k*.24)*.55,4,k%2?'#6a6e78':'#5e626c');box(x+.2,y+.3,z+4,.2,.2,22,'#3a3a40');box(x+.25,y+.35,z+24,.1,.6,2,'#3a3a40')}
  // i tubi e gli ingranaggi di Tolomino sulla facciata, arrugginiti
  if(fy&&x===b.x+1){box(x+.2,y+1,0,.12,.12,ht+8,'#5a4a3a');box(x+.2,y+1,ht+8,.5,.12,.12*20,'#5a4a3a')}
  if(fy&&x===b.x+b.w-2){const z=26;for(let k=0;k<8;k++){const a=k/8*6.283+t*.15;box(x+.5+Math.cos(a)*.36-.05,y+1.02,z+Math.sin(a)*8-1,.1,.05,2,'#7a5a3a')}box(x+.42,y+1.01,z-2,.16,.06,4,'#5a4030')}
  if(fx&&y===b.y+b.h-3){const z=34;for(let k=0;k<6;k++){const a=k/6*6.283;box(x+1.02,y+.5+Math.cos(a)*.3-.05,z+Math.sin(a)*6-1,.05,.1,2,'#6a5038')}}
  // l'edera, spenta
  if(edge&&hs(40,7)===0)box(x+(fx?.96:.1),y+(fy?.96:.1),2,fx?.06:.5,fy?.06:.5,ht*.6,'#4a5644',.8)}

/* ---- dentro: macchine distrutte, macerie, ragnatele, carte, il portale spento ---- */
const TOLD={
  macchina:()=>[[-.4,-.35,0,.8,.7,8,'#4a4a50'],[-.35,-.3,8,.7,.6,6,'#3e3e44'],[-.1,-.1,14,.3,.3,10,'#5a4a3a'],[.12,-.3,8,.08,.5,12,'#6a5038'],[-.3,.35,4,.5,.06,2,'#7a6a5a'],[-.25,-.05,14,.12,.12,3,'#8a7a5a']],
  ingranaggi:()=>[[-.3,-.1,0,.25,.25,1.5,'#6a5038'],[.05,.05,0,.3,.3,1.6,'#5a4a3a'],[-.1,-.35,0,.18,.18,1.4,'#7a6040'],[.2,-.25,0,.12,.12,1.2,'#6a5038']],
  macerie:()=>[[-.45,-.4,0,.6,.5,5,'#5a5860'],[-.05,-.1,0,.5,.55,8,'#625e66'],[-.35,.1,0,.35,.3,3,'#4e4c54'],[.1,-.4,5,.3,.3,4,'#6a6870'],[-.2,-.2,8,.25,.2,3,'#57555c']],
  portale:()=>{const L=[[-.9,-.25,0,1.8,.5,4,'#3a3840']];for(let k=0;k<9;k++){const a=Math.PI*k/8;if(k===5)continue;L.push([Math.cos(a)*-.75-.1,-.12,4+Math.sin(a)*34,.2,.24,6,k%2?'#4a4852':'#55535c'])}L.push([-.06,-.06,8,.12,.12,1,'#6a4a9a',1.2]);return L},
  telescopio:()=>[[-.4,-.1,0,.9,.2,2,'#4a4a50'],[-.45,-.12,2,.5,.24,4,'#5a4a3a'],[.1,-.3,0,.12,.6,3,'#3a3a40'],[.3,.1,0,.2,.2,1,'#8a9aa8',.7]],
  ragnatela:()=>[[-.45,-.45,26,.5,.02,.5,'#a8a8b0',.5],[-.45,-.45,26,.02,.5,.5,'#a8a8b0',.5],[-.45,-.45,20,.35,.35,.4,'#9a9aa2',.35]],
  carte:()=>[[-.3,-.2,0,.22,.16,.3,'#b8b0a0'],[.05,.05,0,.2,.15,.3,'#a8a090'],[-.1,.2,0,.18,.14,.3,'#c0b8a8'],[.2,-.25,0,.16,.12,.3,'#9a9284']],
  polvere:()=>[[-.4,-.3,0,.8,.6,.2,'#55535a',.6]]};
const TOLC={'ǀ':'macchina','Ƕ':'macerie','Ʌ':'portale','ɤ':'telescopio'};
function tolDecor(){for(let i=ents.length-1;i>=0;i--)if(ents[i].k==='a1dec')ents.splice(i,1);let done=0;
  for(let y=0;y<N;y++)for(let x=0;x<N;x++){const c=DEC[y]&&DEC[y][x],t2=TOLC[c];if(!t2)continue;if(t2==='portale'){if(done)continue;done=1;ents.push({k:'a1dec',t:t2,n:'',px:x+1,py:y+.5});continue}ents.push({k:'a1dec',t:t2,n:'',px:x+.5,py:y+.5})}
  const fl=(x,y)=>M[y]&&M[y][x]===0&&!TOL1.some(q=>q.x===x&&q.y===y),add=(t2,x,y)=>{if(fl(x,y))ents.push({k:'a1dec',t:t2,n:'',px:x+.5,py:y+.5})};
  for(const[x,y]of[[1,1],[16,1],[1,16],[16,16],[1,7],[16,11],[9,13]])add('ragnatela',x,y);
  for(const[x,y]of[[3,2],[13,2],[11,4],[5,14],[14,15],[6,10],[11,7]])add('carte',x,y);
  for(const[x,y]of[[2,4],[5,3],[3,15],[12,14],[10,2]])add('ingranaggi',x,y);
  for(const[x,y]of[[6,7],[12,11],[14,13],[4,9]])add('polvere',x,y)}
{const e0=ent;ent=function(e){if(e&&e.k==='a1dec'){const f=TOLD[e.t];if(f)drawL(f(),e.px,e.py,0,0);return}return e0(e)}}
// nessuno ci vive più: niente lampade accese, solo la luce grigia dalle finestre
