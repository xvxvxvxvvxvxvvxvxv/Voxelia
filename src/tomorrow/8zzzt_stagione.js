const STAGIONE={partita:null, catalogo:null, premi:[], stato:null};
const STAGIONE_API='/plugins/stagione/';
const stagioneSalvataggio=()=>STAGIONE.partita?'voxelia_stagione_'+STAGIONE.partita.id:OWK;
const stagioneOrigine=(x,y)=>STAGIONE.partita?.origine[0]===x&&STAGIONE.partita?.origine[1]===y;
const stagioneId=()=>Array.from(crypto.getRandomValues(new Uint8Array(16)),b=>b.toString(16).padStart(2,'0')).join('');
function stagioneProfilo(){
  let token=LS.get('voxelia_stagione_profilo',null);
  if(!token){token=stagioneId();LS.set('voxelia_stagione_profilo',token)}
  return token;
}

async function stagioneApri(){
  const pannello=$('stagione-menu');
  if(!pannello)return;
  pannello.textContent='Caricamento del mondo stagionale…';
  try{
    const r=await fetch(STAGIONE_API);
    if(!r.ok)throw Error();
    STAGIONE.catalogo=await r.json();
    const premi=await fetch(STAGIONE_API+'premi',{method:'POST',headers:{'Content-Type':'application/json'},
      body:JSON.stringify({token:stagioneProfilo()})});
    if(premi.ok){
      for(const premio of (await premi.json()).premi){
        const collezione=LS.get('voxelia_stagione_premi',{});
        collezione[premio.id]=premio;
        LS.set('voxelia_stagione_premi',collezione);
      }
    }
    const mese=STAGIONE.catalogo.attiva;
    pannello.innerHTML='<h4>'+esc(mese.regole.icona+' '+mese.tema)+'</h4><p>'+esc(mese.regole.descrizione)+'</p>'+
      '<button onclick="stagioneEntra()">Entra nel mese '+esc(mese.id.slice(4))+'</button>'+
      STAGIONE.catalogo.archivi.map((m,i)=>'<button onclick="stagioneArchivio('+i+')">Archivio '+esc(m.id.slice(4))+'</button>').join('')+
      Object.values(LS.get('voxelia_stagione_premi',{})).map(p=>'<p>❄ '+esc(p.titolo)+' · 🏆 '+esc(p.trofeo)+' · '+esc(p.cosmetico)+' · '+esc(p.id.slice(4))+'</p>').join('')+
      '<div id="stagione-archivio"></div>';
  }catch(e){pannello.textContent='Il mondo stagionale è disponibile dal server di gioco.'}
}

function stagioneArchivio(i){
  const m=STAGIONE.catalogo.archivi[i], pannello=$('stagione-archivio');
  if(!m||!pannello)return;
  const r=m.regole;
  const consegne=r.merci.map(([merce])=>m.arrivi.filter(c=>c.risorsa===merce).reduce((n,c)=>n+c.quantita,0)+' misure di '+merce);
  pannello.innerHTML='<h4>'+esc(m.tema)+' · '+esc(m.id.slice(4))+'</h4><p>Archivio in sola lettura · '+m.totale+'/'+m.obiettivo+' misure consegnate</p>'+
    '<table aria-label="Carta della stagione"><tbody>'+[0,5,10,15,20].map(j=>'<tr>'+
      m.carta.slice(j,j+5).map(c=>'<td title="'+esc(c.borgo||c.bioma)+' ('+c.x+', '+c.y+')">'+
      (c.borgo?(c.x||c.y?'🏘':'📦'):c.via?'🐫':esc(r.icona))+'</td>').join('')+'</tr>').join('')+'</tbody></table>'+
    '<p>📦 '+esc(r.base)+' · 🏘 '+esc(r.origine)+' · 🐫 Via della carovana · '+esc(r.icona+' '+r.passi)+'</p>'+
    '<p>'+esc(consegne.join(' · '))+'</p>';
}

function stagioneEntra(){
  const mese=STAGIONE.catalogo?.attiva;
  if(started||!mese)return;
  STAGIONE.partita=mese;STAGIONE.stato=mese;
  const s=LS.get(stagioneSalvataggio(),null);
  const n=$('nm'),r=$('rc'),nome=n.value,codice=r.value;
  n.value=$('ownm')?.value||nome;r.value=mese.id;OW.next=1;
  try{begin(1,s);cl();msg(mese.tema+'. Consulta la bacheca per trovare '+mese.regole.origine+'.')}
  finally{n.value=nome;r.value=codice}
}

function stagioneRegistro(){
  const m=STAGIONE.stato;
  if(!m)return '';
  const r=m.regole;
  const a=twP(Zk), origine=a&&stagioneOrigine(...a);
  const secondi=r.durata%60000/1000;
  const durata=Math.floor(r.durata/60000)+' min'+(secondi?' '+secondi+' s':'');
  const bottoni=origine&&NET.ok&&m.totale<m.obiettivo
    ? r.merci.map(([merce,quantita])=>`<button data-merce="${esc(merce)}" onclick="stagioneSpedisci(this.dataset.merce)">Spedisci ${quantita} misure di ${esc(merce)}</button>`).join(' ')
    : '';
  return '<article class="twk"><div class="twkb"><h4>'+esc(r.icona+' '+r.base)+'</h4>'+
    '<p>'+m.totale+'/'+m.obiettivo+' misure consegnate · '+m.inViaggio+' carovane in viaggio</p>'+
    (origine?'<p>Il mercante fornisce il carico. Tempo di viaggio '+durata+'.</p>':
      '<p>'+esc(r.origine)+' · '+esc(twDir(...m.origine))+'</p><button onclick="stagioneDestinazione()">Segna il borgo sulla mappa</button>')+
    bottoni+'</div></article>';
}
function stagioneSpedisci(risorsa){
  if(STAGIONE.partita&&NET.ok)VXP.send('stagione','carovana',{risorsa,token:stagioneProfilo(),id:stagioneId()});
}
function stagioneDestinazione(){
  if(!STAGIONE.partita)return;
  P.tw.wp=twK(...STAGIONE.partita.origine);save();twMapOpen();
}

VXP.on('stagione','stato',m=>{
  if(m.id!==STAGIONE.partita?.id)return;
  const prima=STAGIONE.stato;
  STAGIONE.stato=m;
  if(PM==='owb'&&(prima?.totale!==m.totale||prima?.inViaggio!==m.inViaggio))pn('owb');
});
VXP.on('stagione','errore',m=>{if(STAGIONE.partita)msg(m.testo)});
setInterval(()=>{
  if(STAGIONE.partita&&started&&NET.ok)VXP.send('stagione','stato');
},2000);

const stagioneMenu=owMenu;
owMenu=function(){
  stagioneMenu();
  const extra=$('owextras');
  if(window.GAME_WS&&extra&&!$('owseason'))extra.insertAdjacentHTML('beforeend',
    '<button id="owseason" class="mbtn" onclick="stagioneApri()"><span><b>❄ Mondo stagionale e archivio</b><small>Gioca il mese attivo o consulta quelli conclusi.</small></span></button>');
};
const stagioneRitorno=toMenu;
toMenu=function(){stagioneRitorno();STAGIONE.partita=null;STAGIONE.stato=null};

const stagioneConfine=twEdge;
twEdge=function(){
  if(STAGIONE.partita&&started){
    const a=twP(Zk);
    if(a){
      const x=clamp(P.px,a[0]===-2?.6:0,a[0]===2?N-.6:N);
      const y=clamp(P.py,a[1]===-2?.6:0,a[1]===2?N-.6:N);
      if(x!==P.px||y!==P.py){P.px=x;P.py=y;P.path=[];return}
    }
  }
  stagioneConfine();
};
