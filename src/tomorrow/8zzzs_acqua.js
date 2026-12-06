/* L'acqua del villaggio di partenza. La pianta resta nella cache procedurale,
   la scelta e il giorno della consegna viaggiano con l'eroe di Tomorrow. */
const ACQUA_BORGO='tw:0,0';
const ACQUA_CAP=24, ACQUA_CONSUMO=6;
const ACQUA_RETE={ws:null,stato:undefined,pendente:null};
const acquaConnessa=()=>NET.ok&&NET.ws===ACQUA_RETE.ws&&ACQUA_RETE.stato!==undefined;
const acquaInPiazza=()=>twOn()&&Zk===ACQUA_BORGO&&(!NET.code||acquaConnessa());
const acquaStato=()=>NET.code?(acquaConnessa()?ACQUA_RETE.stato:null):P.tw.acquaCivica;

function acquaInvia(azione){
  if(!acquaConnessa()||ACQUA_RETE.pendente)return;
  const richiesta={azione,rev:acquaStato()?.rev||0,id:uid()};
  ACQUA_RETE.pendente=richiesta;
  VXP.send('acqua','azione',richiesta);
}

VXP.on('acqua','stato',d=>{
  if(!twOn()||!NET.ok||d.room!==NET.code||ACQUA_RETE.ws!==NET.ws)return;
  const cambiato=JSON.stringify(ACQUA_RETE.stato)!==JSON.stringify(d.stato);
  ACQUA_RETE.stato=d.stato;
  if(d.id===ACQUA_RETE.pendente?.id)ACQUA_RETE.pendente=null;
  if(d.errore)msg(d.errore);
  if(cambiato){
    acquaMettiInPiazza();acquaAggiornaVasca();hud();
    if(acquaInPiazza()&&(PM==='owb'||PM==='cisterna'))pn(PM);
    else if(PM==='twrapido')twRapidoAcquaAggiorna();
  }
});

setInterval(()=>{
  if(!started||!twOn()||STAGIONE.partita||!NET.code||!NET.ok)return;
  if(ACQUA_RETE.ws!==NET.ws){
    ACQUA_RETE.ws=NET.ws;
    ACQUA_RETE.stato=undefined;
    ACQUA_RETE.pendente=null;
  }
  VXP.send('acqua','stato');
  if(ACQUA_RETE.pendente)VXP.send('acqua','azione',ACQUA_RETE.pendente);
},1500);

function acquaObiettivo(){
  if(!twOn())return '';
  const stato=acquaStato();
  if(!stato)return '';
  const nome=twName(0,0);
  if(stato.esito==='chiusa')return 'Riapri la chiusa a nord della piazza di '+nome+'.';
  if(stato.esito==='carovana')return 'Una carovana sta portando acqua a '+nome+'.';
  return '';
}

// Con la chiusa aperta entrano 12 misure al giorno e il borgo ne beve 6.
// Il carro dà invece una scorta una tantum. Leggere il registro è senza effetti.
function acquaRiserva(stato){
  if(!stato||stato.giorno==null)return 0;
  const giorni=Math.max(0,gDay()-stato.giorno);
  if(stato.esito==='aperta')return Math.min(ACQUA_CAP,6+giorni*(12-ACQUA_CONSUMO));
  if(stato.esito==='consegnata')return Math.max(0,stato.carico-giorni*ACQUA_CONSUMO);
  return 0;
}

function acquaRegistro(){
  const stato=acquaStato(),riserva=acquaRiserva(stato);
  let testo,azioni='';
  if(!stato){
    testo='La cisterna è a secco. Riapri la chiusa a nord della piazza per avere acqua ogni giorno, oppure incarica il mercante di portare due giorni di scorte. Il borgo paga il viaggio.';
    azioni='<button onclick="acquaScegli(\'chiusa\')">Ripara l’acquedotto</button> <button onclick="acquaScegli(\'carovana\')">Manda la carovana</button>';
  }else if(stato.esito==='chiusa'){
    testo='Hai preso in carico l’acquedotto. Segui la strada che sale dalla piazza e aziona la chiusa accanto ai campi.';
  }else if(stato.esito==='carovana'){
    const viaggio=NET.code?null:carList().find(c=>c.id===stato.viaggio);
    const arrivo=stato.arrivo||(viaggio?viaggio.t0+viaggio.dur:0);
    const secondi=Math.max(0,Math.ceil((arrivo-Date.now())/1000));
    testo='Il mercante è in viaggio. '+(secondi?'Arrivo previsto fra '+secondi+' s.':'Il carro è in arrivo.')+' La cisterna è ancora vuota.';
  }else if(stato.esito==='aperta'){
    testo='La chiusa è aperta dal giorno '+stato.giorno+'. L’acquedotto porta 12 misure al giorno. Il borgo ne consuma 6. Riserva: '+riserva+'/'+ACQUA_CAP+'.';
  }else{
    testo='Il giorno '+stato.giorno+' il mercante ha scaricato le botti. La condotta è ancora lesionata. '+(riserva?'Restano '+riserva+' misure, sufficienti per '+(riserva/ACQUA_CONSUMO)+' giorni.':'Le scorte sono esaurite.');
  }
  return '<article class="twk"><div class="twkr" style="--fc:#498999">💧</div><div class="twkb"><h4>L’acqua di '+esc(ZZ.n)+'</h4><p>'+testo+'</p>'+azioni+'</div></article>';
}

function acquaScegli(scelta){
  if(!acquaInPiazza()||acquaStato()||!['chiusa','carovana'].includes(scelta))return;
  if(NET.code){acquaInvia(scelta);return}
  const stato={esito:scelta};
  if(scelta==='carovana'){
    const origine=twK(...twCity1()),meteo=WXT[wxAt(origine)];
    stato.viaggio='acqua:'+ACQUA_BORGO;
    carList().push({id:stato.viaggio,civica:'acqua',fk:origine,tk:ACQUA_BORGO,
      fn:carName(origine),r:'acqua',n:2*ACQUA_CONSUMO,t0:Date.now(),
      dur:Math.round(Math.max(90,carDist(origine,ACQUA_BORGO)*75)*(meteo.car||1)*1000)});
  }
  P.tw.acquaCivica=stato;
  save();cl();
  msg(scelta==='chiusa'?'La chiusa si trova sulla strada a nord della piazza.':'La carovana è partita. Torna alla cisterna dopo il suo arrivo.');
}

function acquaConsegna(carovana){
  const stato=acquaStato();
  if(!stato||stato.esito!=='carovana'||stato.viaggio!==carovana.id)return false;
  stato.esito='consegnata';stato.giorno=gDay();stato.carico=carovana.n;
  carovana.done=1;
  acquaAggiornaVasca();
  msg('Il mercante ha scaricato le botti al villaggio di partenza.');
  if(acquaInPiazza()&&(PM==='owb'||PM==='cisterna'))pn(PM);
  return true;
}

// Applichiamo la vasca solo alla griglia in uso. Sia il fondo asciutto
// sia l'acqua restano invalicabili, come nel villaggio originario.
function acquaAggiornaVasca(){
  if(!acquaInPiazza())return;
  const cisterna=ents.find(e=>e.k==='cisterna');
  if(!cisterna)return;
  const tipo=acquaRiserva(acquaStato())>0?2:6,x=Math.floor(cisterna.px)+1,y=Math.floor(cisterna.py)-2;
  if(M[y][x]===tipo)return;
  for(let j=y;j<=y+1;j++)for(let i=x;i<=x+1;i++)M[j][i]=tipo;
  FC=null;
}

function acquaMettiInPiazza(){
  if(!acquaInPiazza()||ents.some(e=>e.k==='cisterna'))return;
  const [x,y]=twHub(0,0);
  ents.push({k:'cisterna',n:'Cisterna del borgo',px:x-.5,py:y+.5},
    {k:'chiusa',n:'Chiusa dell’acquedotto',px:x+1.5,py:y-13.5});
  acquaAggiornaVasca();
}
const acquaLoadPost=loadPost;
loadPost=function(k){acquaLoadPost(k);acquaMettiInPiazza()};

ITK.add('cisterna');ITK.add('chiusa');
X43P.cisterna=()=>acquaRegistro()+'<button onclick="cl()">Chiudi</button>';
const acquaAct=act;
act=function(e){
  if(!acquaInPiazza()||!e)return acquaAct(e);
  if(e.k==='cisterna'){pn('cisterna');return}
  if(e.k!=='chiusa')return acquaAct(e);
  const stato=acquaStato();
  if(stato&&stato.esito==='chiusa'){
    if(NET.code){acquaInvia('apri');return}
    stato.esito='aperta';stato.giorno=gDay();
    acquaAggiornaVasca();save();msg('Hai riaperto la chiusa. L’acqua scorre fino alla piazza!');
  }else msg(stato&&stato.esito==='aperta'?'L’acqua scorre verso la cisterna.':'La chiusa è bloccata. Consulta il registro in piazza.');
};

const acquaEnt=ent;
ent=function(e){
  if(e.k!=='cisterna'&&e.k!=='chiusa')return acquaEnt(e);
  const stato=acquaStato(),aperta=stato&&stato.esito==='aperta';
  const x=e.px,y=e.py;
  if(e.k==='chiusa'){
    box(x-.45,y-.2,0,.18,.4,24,'#836545');box(x+.28,y-.2,0,.18,.4,24,'#836545');
    box(x-.3,y-.12,aperta?13:0,.6,.24,15,'#97683b');box(x-.1,y-.2,22,.2,.4,5,'#c79854');
    return;
  }
  box(x-.25,y-.25,0,.45,.45,20,'#897e69');box(x-.15,y-.55,15,.8,.25,5,'#9b7955');
  if(aperta)box(x+.55,y-.55,0,.13,.23,16,'#70d6e5');
  if(stato&&stato.esito==='consegnata'){
    for(const dx of [1.7,2.2]){
      box(x+dx,y-.8,0,.44,.44,13,'#996637');box(x+dx-.02,y-.82,7,.48,.48,2,'#514c49');
    }
  }
};
