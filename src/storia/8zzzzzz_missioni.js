/* ================= 9.0.4 · Le missioni secondarie seguono la Storia nuova =================
   Dalla 8.18 la Storia è nuova (Atto I), ma alcune missioni secondarie erano rimaste quelle di prima:
   - «Il cancello sbarrato» del Moreau apriva il Borgo delle Ceneri, che ora lo apre il Moreau stesso nel capitolo
     «Le campane della notte»: nella Storia nuova non si offre più (e una già presa sparisce dal diario);
   - le missioni con nemici o boss che vivono solo nei dungeon chiusi dall'Atto I (cripta, abisso, piramide...) si
     offrivano subito ma non si potevano fare: ora aspettano che la storia apra il dungeon;
   - dopo il vero finale il Moreau non dice più che nessuno sa cosa sia successo, e «La verità su Vexmoor» non parla
     più dell'incendio.
   Fuori dalla Storia nuova (multigiocatore, Tomorrow, dimensioni) tutto resta com'era. */
const MSOLD=new Set(['mo1']);
// i dungeon in cui vivono i nemici di ogni missione; una missione aspetta se tutti i suoi posti sono dungeon chiusi
let MSDG=null;
function msDungeon(){if(MSDG)return MSDG;MSDG={};
  for(const[id,T]of Object.entries(QT)){if(!T||!Array.isArray(T.e))continue;const dg=new Set();let fuori=false;
    for(const e of T.e){let dove=false;for(const k in Z){const z=Z[k];if(z&&((z.en||[]).includes(e)||z.boss===e)){fuori=true;dove=true}}
      for(const k in DG){const d=DG[k];if(d&&((d.en||[]).includes(e)||d.boss===e)){dove=true;if(A1DG.includes(k))dg.add(k);else fuori=true}}
      if(!dove)fuori=true}// nemici che nascono altrove (rovine, mare...): la missione non dipende dai dungeon
    if(!fuori&&dg.size)MSDG[id]=[...dg]}
  return MSDG}
// la missione si può offrire adesso?
function msOk(id){if(!a1On())return true;if(MSOLD.has(id))return false;const D=msDungeon()[id];return!D||D.some(dg=>a1Open(dg))}
{const q0=qAvail;qAvail=function(nid){if(!(typeof a1On==='function'&&a1On()))return q0(nid);const tolte=[];
  try{for(const id of(NPCS[nid]&&NPCS[nid].qs)||[]){const T=QT[id];if(T&&!msOk(id)){tolte.push([T,T.lv]);T.lv=1e9}}return q0(nid)}
  finally{for(const[T,lv]of tolte)T.lv=lv}}}
// una «Il cancello sbarrato» presa prima della 9.0.4 sparisce dal diario
{const l0=load;load=function(){const r=l0.apply(this,arguments);try{if(P&&a1On()&&Array.isArray(P.q)&&P.q.some(q=>MSOLD.has(q.id)))P.q=P.q.filter(q=>!MSOLD.has(q.id))}catch(_){}return r}}
// il Moreau, nel capitolo 2, con il cancello già aperto (partite che avevano fatto «Il cancello sbarrato»)
{const S=A1C.find(c=>c.id==='c2'),M=S&&S.passi.find(p=>p.who==='moreau');if(M){const tx0=M.tx;
  const tx1=T88('Il Moreau impallidisce. «Candele nere. Le ho già viste, da bambino, la sera prima della nebbia: alla casa del fabbricante di candele, ad Aldoria Vecchia.\n\nIn città lo chiamano il culto dell\'Occhio. Dicono che lo guidi il Ciambellano in persona. Il Re dice che sono chiacchiere da taverna. Io dico che chi ha visto quelle candele non ne parla più.\n\nNel Borgo delle Ceneri vive la Vecchia Ada: non se n\'è mai andata. Lei sa più di me. Il cancello ovest è già aperto: vai da lei, subito.»',
    'The Moreau goes pale. "Black candles. I\'ve seen them before, as a child, the evening before the fog: at the candlemaker\'s house, in Old Aldoria.\n\nIn town they call it the cult of the Eye. They say the Chamberlain himself leads it. The King says it\'s tavern gossip. I say that those who have seen those candles don\'t talk about them anymore.\n\nOld Ada lives in the Ash Borough: she never left. She knows more than I do. The west gate is already open: go to her, now."');
  Object.defineProperty(M,'tx',{configurable:true,enumerable:true,get(){return P&&P.unl&&P.unl.rovine?tx1:tx0}})}}
// «La verità su Vexmoor» dopo il vero finale
{const T=QT.mo4;if(T){const tx0=T.tx;
  const tx1=T88('Adesso sappiamo cosa successe quella notte, e Lord Vexmoor non c\'entrava. Ma il suo spettro non lo sa: vaga ancora nella villa a nord-est delle rovine, convinto di dover difendere un quartiere che non c\'è più. Dagli pace, una volta per tutte.',
    'Now we know what happened that night, and Lord Vexmoor had nothing to do with it. But his ghost doesn\'t know: it still wanders the villa north-east of the ruins, convinced it must defend a quarter that no longer exists. Give it peace, once and for all.');
  Object.defineProperty(T,'tx',{configurable:true,enumerable:true,get(){return P&&P.te>=2?tx1:tx0}})}}
// il Moreau dopo il vero finale e dopo l'Atto II (le battute di Aldoria che cambia con la storia)
if(typeof ALLN!=='undefined')ALLN.moreau={
  3:[T88('Ora lo sanno tutti, cosa successe quella notte. Vent\'anni a sentirmi dire che era stato un incendio.','Now everyone knows what happened that night. Twenty years of being told it was a fire.'),
     T88('L\'uomo che bussava alle porte era Malakar. L\'ho sempre saputo. Ora lo posso dire ad alta voce.','The man knocking on the doors was Malakar. I always knew it. Now I can say it out loud.'),
     T88('Dietro quel cancello non ci sono più solo i miei ricordi. C\'è il memoriale, con il mio nome sopra.','Behind that gate there are no longer just my memories. There\'s the memorial, with my name on it.')],
  4:[T88('Gli scribi di Eldora mi hanno chiesto il mio vero nome, per inciderlo sulle mura. Ci sto ancora pensando.','The scribes of Eldora asked me for my real name, to carve it on the walls. I\'m still thinking about it.'),
     T88('Aldoria Vecchia si sta ripopolando. Stanotte, per la prima volta, ho sentito ridere qualcuno di là dal muro.','Old Aldoria is filling up again. Last night, for the first time, I heard someone laughing on the other side of the wall.')]};
