/* ================= 8.19.3: L'UOMO SENZA FORMA (in attesa) =================
   L'uomo che il diario di Tolomino racconta (Palazzo di Tolomino, pagina «L'uomo senza nome»): è uscito dal portale spento,
   ha camminato nel multiverso e il Culto dell'Occhio lo segue. Non ha una forma sua: un corpo di vuoto con le stelle dentro e
   una crepa di luce sul petto, che si increspa e si sfalda in cubi; addosso porta pezzi di altri mondi (un braccio di
   cavaliere, una manica di giaccone moderno, un brandello di mantello da mago) e un volto che cambia (maschera d'oro, mezzo
   teschio, colletto alzato). Intorno gli gira l'anello dei mondi: otto cubi di otto colori. È più alto dell'eroe.
   Il modello ha 12 fasi, calcolate una volta e mostrate a giro mentre lo si disegna.
   È pronto ma non è ancora in nessuna zona: entrerà nella storia più avanti.
   Per metterlo in una zona: N2('senzaforma',x,y) nel generatore, oppure ents.push(mkNpc('senzaforma',x,y)). */
Object.assign(NPCS,{senzaforma:{n:'L\'uomo senza forma',c:'#120c1e',hat:'#c8a8ff',ln:['Ho camminato in mille Aldorie. In nessuna finiva bene.','Una forma? Ne ho avute troppe per tenerne una.','Il Culto mi ha seguito. Io gli ho solo mostrato la porta.']}});
const SFORMA=(()=>{const V='#120c1e',V2='#1c1430',V3='#2a1e44',GL='#c8a8ff',EY='#f4eeff',WL=['#c0282a','#d4af37','#2a8aff','#5ad87a','#f0e8ff','#ff7ad8','#ffb04a','#8a7aff'];
 const ST=[[-.14,13],[.08,15.6],[-.05,18.4],[.12,11.2],[-.16,16.8],[.02,10.4],[.15,19],[-.09,20.2],[.05,13.4],[-.11,23.6],[.06,29],[-.03,27.6],[.1,24.4]];
 const F=[];for(let ph=0;ph<12;ph++){const a0=ph/12*Math.PI*2,bob=Math.sin(a0)*.6,z=v=>v+1.2+bob,L=[],P=(x,y,zz,w,d,h,c)=>L.push([x,y,z(zz),w,d,h,c]),g=Math.floor(ph/4);
  // il corpo: vuoto con le stelle, una crepa di luce sul petto, niente collo
  for(let i=0;i<6;i++){const dx=Math.sin(a0*2+i*1.7)*.03,w=.36+((i*7+ph)%3)*.025,dy=Math.cos(a0*2+i)*.015;P(-w/2+dx,-.13+dy,10+i*1.85,w,.26,1.85,i%2?V:V2)}
  P(-.02,.131,12,.04,.008,3.4,GL);P(.0,.131,15,.04,.008,2.6,GL);P(-.04,.131,17.2,.04,.008,2.8,GL);
  for(const[x,zz]of ST)if(zz<21)P(x,.131,zz,.022,.006,.32,(x*100+ph)%3<1?'#ffffff':'#a8c8ff');
  // la parte di sotto si sfalda in cubi che cadono e tornano
  P(-.18,-.12,6.6,.36,.24,3.4,V);P(-.14,-.09,4.2,.28,.18,2.4,V2);P(-.09,-.06,2.4,.18,.12,1.8,V2);
  for(let i=0;i<5;i++){const k=(ph+i*2.4)%12/12,x=[-.12,.08,-.03,.1,-.08][i];P(x,-.03+i*.015,2-k*2.6,.05,.05,1,i%2?V3:V2)}
  // la testa staccata dal corpo, con gli occhi di luce e un volto preso da un altro mondo (cambia ogni quattro fasi)
  for(let i=0;i<4;i++){const dx=Math.sin(a0*2+i*2.3+1)*.025,w=.27+((i*5+ph)%3)*.02;P(-w/2+dx,-.11,22+i*2.25,w,.22,2.25,i%2?V2:V)}
  if(g===0){P(-.145,.112,23.2,.14,.012,5.6,'#d4af37');P(-.145,.112,28.4,.14,.012,.6,'#f0d878')}
  else if(g===1){P(.005,.112,22.6,.14,.012,6.6,'#e8e0c8');P(.03,.118,23.2,.09,.008,.6,'#1d1d24');P(.04,.118,24.4,.02,.008,1,'#1d1d24')}
  else{P(-.15,.1,22,.3,.04,1.8,'#c8c4a8');P(-.15,.1,23.6,.3,.04,.4,'#a8a48a')}
  P(-.085,.114,26.2,.055,.01,.9,EY);P(.03,.114,26.2,.055,.01,.9,EY);P(-.07,.12,26.4,.025,.006,.5,'#ffffff');P(.045,.12,26.4,.025,.006,.5,'#ffffff');
  // i pezzi di altri mondi: un braccio di cavaliere, una manica di giaccone, un brandello di mantello da mago
  P(.22,-.08,15,.13,.17,6,'#a8b0bc');P(.215,-.085,14.4,.14,.18,.9,'#7a808c');P(.22,-.085,10.2,.14,.18,4.2,'#c8ccd6');P(.22,-.085,13.8,.142,.182,.5,'#d4af37');
  P(-.35,-.09,10.6,.14,.18,9.8,'#c8c4a8');for(const zz of[12.6,15.4,18.2])P(-.355,-.095,zz,.15,.19,.4,'#a8a48a');P(-.34,-.06,9.4,.1,.12,1.2,V);
  P(-.19,-.165,8.4,.38,.03,12,'#3a1a5a');for(let i=0;i<4;i++)P(-.19+i*.095,-.165,7.2-((i+ph)%3)*.5,.08,.03,1.2,'#3a1a5a');P(-.12,-.172,15,.07,.008,1.4,'#c8a8ff');
  // l'anello dei mondi: otto cubi che gli girano intorno, ognuno di un colore diverso
  for(let i=0;i<8;i++){const a=a0+i*Math.PI/4,x=Math.cos(a)*.46,y=Math.sin(a)*.34;P(x-.03,y-.03,15.6+Math.sin(a*2)*1.2,.06,.06,1.4,WL[i])}
  // la cima della testa si disfa verso l'alto
  for(let i=0;i<4;i++){const k=((ph+i*3)%12)/12;P([-.08,.05,-.02,.09][i],[-.04,.02,.05,-.06][i],31+k*5,.05-k*.03,.05-k*.03,1-k*.6,i%2?V3:GL)}
  // il riflesso sfasato: per un attimo si vedono due contorni
  if(ph===3||ph===8){P(-.2+.07,-.13,10,.03,.26,11,'#5a3a8a');P(-.14+.07,-.11,22,.03,.22,9,'#5a3a8a')}
  F.push(L.map(q=>[q[0]*1.08,q[1]*1.08,Math.max(0,q[2])*1.15,q[3]*1.08,q[4]*1.08,Math.max(.05,q[5])*1.15,q[6]]))}
 for(const L of F)L.cf=1;return F})();
function senzaformaL(ph){return SFORMA[((ph|0)%12+12)%12]}
{const m0=mkNpc;mkNpc=function(id,x,y,o){const e=m0(id,x,y,o);if(id==='senzaforma'){e.m=senzaformaL(0);e.sfo=1}return e}}
// mentre lo si disegna cambia fase: cinque fasi al secondo, il giro intero in 2,4 secondi
{const e0=ent;ent=function(e){if(e&&e.sfo)e.m=senzaformaL(Math.floor(performance.now()/200));return e0.apply(this,arguments)}}
// Nei filmati si usa lo stesso ciclo, ma scandito dal tempo dell’inquadratura.
function fSenzaforma(o){return fA('c_senzaforma',Object.assign({n:'senzaforma',L:lt=>senzaformaL(Math.floor(lt*5)),rig:true},o))}
