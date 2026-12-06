const crypto = require('crypto');
const codice = data => 'gelo' + new Date(data).toISOString().slice(0,7).replace('-','');
const riservata = code => /^gelo\d{6}$/.test(code);
const TEMI = [
  {nome:'Il Grande Gelo', icona:'❄', bioma:'neve', borghi:'bosco', passi:'Passi innevati',
    base:'Deposito invernale', origine:'Borgo dei rifornimenti', obiettivo:60, durata:240000,
    descrizione:'La neve rallenta i carri. Porta grano e legna al deposito.',
    merci:[['grano',10],['legna',8]],
    premi:{titolo:'Custode del Grande Gelo',trofeo:'Lanterna del deposito',cosmetico:'Stemma del fiocco'}},
  {nome:'I Ponti della Piena', icona:'🌊', bioma:'bosco', borghi:'prato', passi:'Boschi lungo il fiume',
    base:'Cantiere dei ponti', origine:'Cava del Guado', obiettivo:72, durata:180000,
    descrizione:'I carri seguono le strade alte lungo il fiume. Porta legna e pietra al cantiere.',
    merci:[['legna',9],['pietra',12]],
    premi:{titolo:'Maestro dei Guadi',trofeo:'Chiave del ponte',cosmetico:'Stemma dell’onda'}},
  {nome:'Le Strade di Cenere', icona:'🔥', bioma:'cenere', borghi:'prato', passi:'Lande di cenere',
    base:'Rifugio delle Braci', origine:'Mercato delle Torce', obiettivo:80, durata:210000,
    descrizione:'La cenere rallenta i rifornimenti. Porta grano e ferro al rifugio.',
    merci:[['grano',14],['ferro',10]],
    premi:{titolo:'Custode delle Braci',trofeo:'Braciere del rifugio',cosmetico:'Stemma della fiamma'}},
  {nome:'Le Cisterne delle Dune', icona:'☀', bioma:'deserto', borghi:'deserto', passi:'Dune',
    base:'Oasi delle Cisterne', origine:'Fornaci della Duna', obiettivo:84, durata:270000,
    descrizione:'L’oasi ha bisogno di nuove cisterne. Spedisci argilla per rivestirle e rame per le condotte.',
    merci:[['argilla',12],['rame',9]],
    premi:{titolo:'Custode dell’Oasi',trofeo:'Brocca delle Dune',cosmetico:'Stemma del sole'}},
  {nome:'La Semina dei Prati', icona:'🌾', bioma:'prato', borghi:'prato', passi:'Prati coltivabili',
    base:'Granai della Semina', origine:'Mercato dei Campi', obiettivo:90, durata:120000,
    descrizione:'I borghi preparano la semina. Porta grano per le sementi e legna per riparare i granai.',
    merci:[['grano',18],['legna',12]],
    premi:{titolo:'Custode delle Sementi',trofeo:'Falce dei Prati',cosmetico:'Stemma della spiga'}},
  {nome:'I Fuochi della Selva', icona:'🏮', bioma:'bosco', borghi:'bosco', passi:'Sentieri della selva',
    base:'Torre delle Lanterne', origine:'Fucina della Selva', obiettivo:96, durata:195000,
    descrizione:'La torre prepara le lanterne dei sentieri. Porta ferro per le intelaiature e carbone per la fucina.',
    merci:[['ferro',13],['carbone',11]],
    premi:{titolo:'Guardiano delle Lanterne',trofeo:'Lanterna della Selva',cosmetico:'Stemma della lanterna'}}
];
const regoleMese = mese => mese.regole||TEMI[0];

function creaMese(ora) {
  const data = new Date(ora);
  const id = codice(ora);
  let seed = 2166136261;
  for (const c of 'tw|' + id) seed = Math.imul(seed ^ c.charCodeAt(0), 16777619);
  seed >>>= 0;
  const origine = [[2,0],[0,2],[-2,0],[0,-2]][(seed >>> 12)%4];
  // Dicembre 2026 apre il ciclo con il tema originale. I mesi già creati conservano le proprie regole.
  const mesiDalPilota = (data.getUTCFullYear()-2026)*12+data.getUTCMonth()-11;
  const regole = TEMI[((mesiDalPilota%TEMI.length)+TEMI.length)%TEMI.length];
  return {id, seed, tema:regole.nome, regole, versioneCarta:1,
    fine:Date.UTC(data.getUTCFullYear(),data.getUTCMonth()+1,1),
    origine, obiettivo:regole.obiettivo, carovane:[]};
}

function carta(mese) {
  const celle = [];
  const regole = regoleMese(mese);
  for (let y=-2;y<=2;y++) for (let x=-2;x<=2;x++) {
    const borgo = !x&&!y?regole.base:
      x===mese.origine[0]&&y===mese.origine[1]?regole.origine:'';
    const via = x*mese.origine[1]===y*mese.origine[0] &&
      x*mese.origine[0]+y*mese.origine[1]>0;
    celle.push({x,y,borgo,bioma:borgo?regole.borghi:regole.bioma,via});
  }
  return celle;
}

function vista(mese, ora) {
  const regole=regoleMese(mese);
  if(mese.archivio)return {...mese.archivio,regole};
  const chiusa = ora>=mese.fine;
  const arrivate = mese.carovane.filter(c=>c.arrivo<=Math.min(ora,mese.fine));
  const totale = arrivate.reduce((n,c)=>n+c.quantita,0);
  const {id,seed,tema,versioneCarta,fine,origine,obiettivo} = mese;
  return {id,seed,tema,regole,versioneCarta,fine,origine,obiettivo,chiusa,totale,carta:carta(mese),
    arrivi:arrivate.map(({risorsa,quantita,arrivo})=>({risorsa,quantita,arrivo})),
    inViaggio:chiusa?0:mese.carovane.length-arrivate.length};
}

const identita = token => typeof token==='string' && /^[a-f0-9]{32}$/.test(token)
  ? crypto.createHash('sha256').update(token).digest('hex') : '';

module.exports = {
  name:'Mondo stagionale', version:'1.0', codice, riservata, creaMese, vista,
  setup(api) {
    function attiva(ora) {
      const id = codice(ora);
      let mese = api.durableRoom(id);
      if(!mese){
        const indice = api.durableRoom('indice')||[];
        if(!indice.includes(id))api.durableRoom('indice',[...indice,id]);
        mese = creaMese(ora);
        api.durableRoom(id,mese);
      }
      return mese;
    }
    function archivi(ora) {
      return (api.durableRoom('indice')||[]).filter(id=>id<codice(ora)).flatMap(id=>{
        const mese = api.durableRoom(id);
        if(!mese)return [];
        if(!mese.archivio){
          mese.archivio=vista(mese,mese.fine);
          api.durableRoom(id,mese);
        }
        return [mese];
      });
    }
    api.route('GET','/',(req,res,x)=>{
      const ora=Date.now();
      x.json({ora,attiva:vista(attiva(ora),ora),archivi:archivi(ora).map(m=>vista(m,ora))});
    });
    api.route('POST','/premi',(req,res,x)=>x.body(d=>{
      const eroe=identita(d.token);
      if(!eroe)return x.json(400,{err:'Profilo stagionale mancante'});
      const premi=archivi(Date.now()).filter(m=>m.archivio.totale>=m.obiettivo &&
        m.carovane.some(c=>c.eroe===eroe&&c.arrivo<=m.fine)).map(m=>({
          id:m.id,...regoleMese(m).premi
        }));
      x.json({premi});
    }));
    api.onClient('stato',p=>{
      const ora=Date.now();
      if(p.room===codice(ora))p.send('stato',vista(attiva(ora),ora));
    });
    api.onClient('carovana',(p,d)=>{
      const ora=Date.now();
      if(p.room!==codice(ora)||!d)return;
      const mese=attiva(ora), eroe=identita(d.token);
      const regole=regoleMese(mese), carico=regole.merci.find(([risorsa])=>risorsa===d.risorsa);
      const errore = testo=>p.send('errore',{testo});
      if(!eroe||!carico||typeof d.id!=='string'||!/^[a-f0-9]{32}$/.test(d.id))return;
      if(mese.carovane.some(c=>c.eroe===eroe&&c.id===d.id))return p.send('stato',vista(mese,ora));
      if(p.zone!=='tw:'+mese.origine.join(','))return errore('Incarica il mercante a '+regole.origine+'.');
      if(ora+regole.durata>mese.fine)return errore('La carovana arriverebbe dopo la chiusura del mese.');
      if(vista(mese,ora).totale>=mese.obiettivo)return errore('La stagione ha raggiunto l’obiettivo.');
      if(mese.carovane.some(c=>c.eroe===eroe&&c.arrivo>ora))return errore('Hai già un carico in viaggio.');
      mese.carovane.push({eroe,id:d.id,risorsa:d.risorsa,quantita:carico[1],arrivo:ora+regole.durata});
      api.durableRoom(mese.id,mese);
      api.broadcast('stato',vista(mese,ora),p.room);
    });
  }
};
