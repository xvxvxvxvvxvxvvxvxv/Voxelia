/* ================= 8.18: IL PALAZZO DI TOLOMINO, AD ALDORIA VECCHIA =================
   Il palazzo in rovina di Tolomino, l'inventore della tecnologia eldoriana (magia e scienza insieme). Quattro stanze:
   il laboratorio, la biblioteca, l'osservatorio crollato e, al centro, la sala del portale spento.
   Sei segreti (TOL1) raccontano Tolomino, le sue macchine, il portale e il Culto dell'Occhio che ha trovato il modo di
   cambiare la storia viaggiando nel portale, con un uomo senza nome. Sono un elenco a parte: non contano per la verità
   su Aldoria Vecchia (truthDone resta legato ai 27 segreti). Stato in P.a1x.tol. */
Z.tolomino=Object.assign({lv:0,N:18,bg:'#0e1018',int:1},RM8(T88('Il Palazzo di Tolomino','The Palace of Tolomino'),[
  '##################',
  '#P..A..T#SSSSS.SS#',
  '#.......#........#',
  '#T..T...#..T..T..#',
  '#.......#........#',
  '#k......#S......S#',
  '####.#######.#####',
  '#................#',
  '#..====....====..#',
  '#..====.XX.====..#',
  '#..====....====..#',
  '#................#',
  '####.########.####',
  '#kk.....#b..k...b#',
  '#.......#........#',
  '#b..T...#..ʘ.....#',
  '#.......#........#',
  '#########D########'],{c:['#5a5266','#544c60','#7a7088'],mus:'vecchia',po:[[9,16,'vecchia',T88('Aldoria Vecchia','Old Aldoria'),{st:'up'}]]}));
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
    if(k==='vecchia'&&!ents.some(e=>e.k==='po'&&e.to==='tolomino')){const[x,y]=freeNear(64,30);ents.push(Object.assign(po(x,y,'tolomino',{st:'gate',n:T88('Il Palazzo di Tolomino','The Palace of Tolomino')}),{col:'#b8a8ff'}));if(typeof reach==='function')reach(x,y)}
  }catch(x){console.warn('Tolomino',x)}}}
// nel Diario (K), accanto ai segreti di Aldoria
{const s0=secretsHTML;secretsHTML=function(){let h=s0();try{const f=TOL1.filter(q=>a1Fix().tol[q.id]);if(f.length)h+=`<h4>🜂 ${esc(T88('Il Palazzo di Tolomino','The Palace of Tolomino'))} (${f.length}/${TOL1.length})</h4>`+f.map(q=>`<div class="qb"><b>${esc(q.ti)}</b><br><small>${esc(q.tx).replace(/\n/g,'<br>')}</small></div>`).join('')}catch(_){}return h}}
