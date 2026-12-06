function twBilancioScorte(borgo){
  return csWith(borgo,()=>{
    const giorno=gDay()+1, st=setStats(borgo,giorno);
    const scorte=[
      {nome:'Acqua',saldo:st.wp-st.wc,quantita:borgo.acqua|0},
      {nome:'Cibo',saldo:st.fp-st.fc,quantita:borgo.cibo|0}
    ].map(s=>({...s,giorni:s.saldo<0?Math.floor(s.quantita/-s.saldo):Infinity}));
    return {scorte,meteo:WXT[st.wx].n};
  });
}

function twScorteHTML(borgo){
  const {scorte,meteo}=twBilancioScorte(borgo);
  const acqua=scorte[0],cibo=scorte[1],livello=borgo.b?.pozzo||0;
  const costruisci=acqua.saldo<0&&livello<TWSB.pozzo.max&&fzCan('costruire',borgo)
    ? ' Puoi ampliare la cisterna dal registro.' : '';
  const rifornisci=cibo.saldo<0?' Porta del cibo o invia rifornimenti da un’altra tua città.':'';
  return '<div class="stips"><p><b>Domani · '+esc(meteo)+'</b></p>'+
    scorte.map(s=>'<p>'+s.nome+' · '+(s.saldo>=0?'+':'')+s.saldo+' al giorno'+
      (Number.isFinite(s.giorni)?' · '+(s.giorni===0?'scorta insufficiente per domani':s.giorni+' giorni di scorta al ritmo previsto'):'')+'</p>').join('')+
    ((costruisci||rifornisci)?'<p>'+costruisci+rifornisci+'</p>':'')+'</div>';
}

function twSegnalazioni(){
  const note=new Map();
  const aggiungi=(k,tipo,testo)=>{
    if(!note.has(k))note.set(k,[]);
    note.get(k).push({tipo,testo});
  };
  for(const borgo of csSets()){
    if(!twP(borgo.k))continue;
    const {scorte}=twBilancioScorte(borgo);
    for(const s of scorte)if(s.giorni<=2)aggiungi(borgo.k,'scorta',s.nome+' · '+s.giorni+' giorni di scorta');
  }
  if(!STAGIONE.partita&&(!NET.code||acquaConnessa())){
    const stato=acquaStato(),riserva=acquaRiserva(stato);
    if(P.tw.vis[ACQUA_BORGO]&&(!stato||stato.esito==='chiusa'))aggiungi(ACQUA_BORGO,'contratto','L’acqua del borgo');
    if(!riserva)aggiungi(ACQUA_BORGO,'scorta','Cisterna asciutta');
    else if(stato.esito==='consegnata')aggiungi(ACQUA_BORGO,'scorta','Acqua · '+riserva/ACQUA_CONSUMO+' giorni di scorta');
    if(NET.code&&stato?.esito==='carovana')aggiungi(ACQUA_BORGO,'carovana','Carovana d’acqua in arrivo');
  }
  if(STAGIONE.stato?.inViaggio)aggiungi('tw:0,0','carovana',STAGIONE.stato.inViaggio+' carovane stagionali in arrivo');
  const ora=Date.now();
  for(const c of carList()){
    if(c.done||(c.civica&&NET.code))continue;
    const da=twP(c.fk),a=twP(c.tk);
    if(!da||!a)continue;
    const progresso=clamp((ora-c.t0)/c.dur,0,1);
    const k=c.atk?.st==='live'?c.atk.k:twK(...da.map((v,i)=>Math.round(v+(a[i]-v)*progresso)));
    aggiungi(k,'carovana','Carovana per '+carName(c.tk)+(c.atk?.st==='live'?' · assalita':' · posizione stimata'));
  }
  return note;
}

function twRapidoAcquaHTML(){
  if(acquaInPiazza())return acquaRegistro();
  const obiettivo=acquaObiettivo();
  return obiettivo?'<p>'+esc(obiettivo)+'</p>':'';
}

// Aggiorna solo lo stato dell'acqua, senza cambiare la scheda selezionata.
function twRapidoAcquaAggiorna(){
  const el=$('twrapido-acqua');
  if(!el)return;
  const fuoco=el.contains(document.activeElement);
  el.innerHTML=twRapidoAcquaHTML();
  if(fuoco)$('pn').querySelector('[aria-pressed="true"]')?.focus({preventScroll:true});
}

function twRapido(scheda='registro'){
  if(!twOn())return;
  const borgo=P.tw.set;
  let corpo='';
  if(scheda==='contratti'){
    corpo=P.ow.act.map(c=>'<p><b>'+esc(c.ti)+'</b> · '+esc(owStepTxt(c))+'</p>').join('')||'<p>Nessun contratto ordinario in corso.</p>';
    if(ents.some(e=>e.k==='owb'))corpo+='<button onclick="OW.tab=\'off\';pn(\'owb\')">Bacheca locale</button>';
  }else if(scheda==='carovane'){
    for(const [k,note] of twSegnalazioni())for(const n of note)if(n.tipo==='carovana')
      corpo+='<p><button onclick="twMapOpen(\''+k+'\')">'+esc(n.testo)+'</button></p>';
    if(!corpo)corpo='<p>Nessuna carovana in viaggio.</p>';
    if(borgo)corpo+='<button onclick="pn(\'car44\')">Nuova carovana</button>';
  }else{
    const k=twP(Zk)?Zk:P.tw.at;
    corpo='<p>Domani · '+esc(WXT[wxAt(k,gDay()+1)].n)+'</p>';
    corpo+='<div id="twrapido-acqua">'+twRapidoAcquaHTML()+'</div>';
    if(borgo)corpo+='<h4>'+esc(borgo.n)+'</h4>'+twScorteHTML(borgo)+'<button onclick="RG.tab=\'set\';pn(\'regno\')">Gestisci il borgo</button>';
  }
  const schede=[['registro','Registro'],['contratti','Contratti'],['carovane','Carovane']];
  edPanel('twrapido','<h3>Tomorrow</h3><div class="srow">'+schede.map(([k,n])=>
    '<button aria-pressed="'+(k===scheda)+'" onclick="twRapido(\''+k+'\')">'+n+'</button>').join('')+
    '<button onclick="twMapOpen()">Mappa</button></div>'+corpo+'<button onclick="cl()">Chiudi</button>');
}

const twAzioniHud=hud;
hud=function(){
  twAzioniHud();
  const barra=$('bar'), prima=$('twrapido-btn');
  if(!barra||!!prima===!!twOn())return;
  if(prima)prima.remove();
  else barra.insertAdjacentHTML('beforeend','<button id="twrapido-btn" onclick="twRapido()" title="Tomorrow">'+ico('pergamena',24)+'<span>Tomorrow</span></button>');
  wheelBuild();
};
