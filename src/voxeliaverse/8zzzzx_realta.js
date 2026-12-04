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
  for(const e of ents)if(e.k==='po'&&e.to==='vvmuro'){e.lock='vvmai';if(!e.lockMsg)e.lockMsg=VVMURO}
  // la porta viola di ritorno, accanto al punto di partenza
  const[sx,sy]=m.sp;let rx=sx,ry=sy;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1],[1,1],[-1,1],[2,0],[-2,0]]){const u=sx+a,v=sy+b;if(u>0&&v>0&&u<n-1&&v<n-1&&WK(M[v][u])&&!ents.some(e=>(e.px|0)===u&&(e.py|0)===v)){rx=u;ry=v;break}}
  ents.push(po(rx,ry,'vvriva',{st:'door',n:T88('La porta viola','The purple door')}));
  for(const[id0,x,y]of m.np){const id=VVOLDNPC[id0]||id0;if(NPCS[id]&&!ents.some(e=>e.nid===id))ents.push(mkNpc(id,x,y))}
  try{vvCapitolo(r)}catch(e){console.warn('Voxeliaverse',r,e)}
  return[sx,sy]}}
for(const r of VVR){const m=VVMAP[VVRM[r]];
  Z['vv_'+r]={n:VVPORTE[r].n,lv:20,N:m.N,a:m.col.a,b:m.col.b,o:m.col.o||'#8b8f99',bg:VVTINTA[r].bg,wl:m.col.o||'#8b8f99',wh:30,rd:['#a89a84','#9e917c'],gen:vvGen(r),dist:1,nolamp:1,mus:r==='occhi'?'notte':'citta',vvz:1,vvr:r}}
// la «zona» dietro le porte murate: non ci si entra mai (le porte hanno un lucchetto che non si apre)
Z.vvmuro={n:T88('Una porta murata','A walled door'),lv:0,N:9,int:1,bg:'#07050c',fl:'#3a2a3a',fl2:'#342634',wall:'#2a1e3a',lay:['#########','#.......#','#.......#','#.......#','####.####'],out:'vvriva'};
const vvIn=()=>typeof Zk==='string'&&Zk.startsWith('vv');
// nelle realtà nessuno offre missioni secondarie
{const q0=qAvail;qAvail=function(nid){if(vvIn())return null;return q0(nid)}}
// morire nel Voxeliaverse: ci si risveglia alla Riva secca, senza perdere niente
{const d0=die;die=function(){if(started&&P&&vvIn()){P.hp=P.mx;try{sceneDeath()}catch(_){}const da=Zk;setTimeout(()=>{irisGo(()=>load('vvriva',da));msg(T88('Ti risvegli sulla Riva secca. L\'uomo senza forma ti guarda: «Le Aldorie degli altri non perdonano.»','You wake up on the Dry Bank. The formless man is watching you: "Other people\'s Aldorias don\'t forgive."'))},600);return}return d0()}}
// i capitoli (più sotto) si agganciano qui
function vvCapitolo(r){}
