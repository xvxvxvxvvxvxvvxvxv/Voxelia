/* ================= 8.17: TASTI PERSONALIZZABILI E CONTROLLER (parte 1: le azioni e la tastiera) =================
   Tutte le azioni del gioco che si possono assegnare a un tasto o a un pulsante del controller stanno in INA. Ognuna ha il
   suo «tasto originale» (k): quello che il gioco ha sempre letto. Il gioco non cambia: chi riassegna un'azione cambia solo
   quale tasto (o pulsante) produce quel tasto originale.
   - Tastiera: un ascoltatore in fase di cattura, registrato prima di tutti gli altri, traduce il tasto premuto nel tasto
     originale dell'azione e lo rimanda al gioco come evento sintetico; l'evento vero si ferma lì. I tasti originali rimasti
     senza azione (perché l'azione è passata a un altro tasto) non fanno più niente durante la partita.
     Si traduce solo in partita, fuori dai campi di testo e fuori dall'editor di Voxelia Studio: menu, chat e editor
     ricevono i tasti veri.
   - Controller: in 8tz_controller.js, che manda gli stessi tasti originali con lo stesso evento sintetico (vKey).
   Le scelte stanno in localStorage 'voxelia_input': {kb:{azione:tasto}, pad:{profilo:{azione:ingresso}}, o:{opzioni}}.
   Esc non si può riassegnare: deve sempre poter chiudere e mettere in pausa. Il tasto della ruota resta SET.rk (com'era). */
const INA=[
  // id, nome, tasto originale, gruppo, simbolo; kb:1 solo tastiera (il controller si muove con la levetta), pad:1 solo controller
  {id:'up',kb:1,n:'Muovi in su',k:'w',g:'mov',e:'⬆️'},
  {id:'down',kb:1,n:'Muovi in giù',k:'s',g:'mov',e:'⬇️'},
  {id:'left',kb:1,n:'Muovi a sinistra',k:'a',g:'mov',e:'⬅️'},
  {id:'right',kb:1,n:'Muovi a destra',k:'d',g:'mov',e:'➡️'},
  {id:'atk',n:'Colpo',k:' ',g:'cmb',e:'⚔️'},
  {id:'lunge',n:'Affondo',k:'f',g:'cmb',e:'🗡️'},
  {id:'dodge',n:'Schivata',k:'e',g:'cmb',e:'💨'},
  {id:'pot',n:'Pozione',k:'q',g:'cmb',e:'🧪'},
  {id:'sk1',n:'Abilità 1',k:'1',g:'cmb',e:'✨'},
  {id:'sk2',n:'Abilità 2',k:'2',g:'cmb',e:'✨'},
  {id:'sk3',n:'Abilità 3',k:'3',g:'cmb',e:'✨'},
  {id:'sk4',n:'Abilità 4',k:'4',g:'cmb',e:'✨'},
  {id:'lock',n:'Aggancia il bersaglio (combattimento d\'azione)',k:'Tab',g:'cmb',e:'🎯'},
  {id:'tame',n:'Doma un animale',k:'z',g:'cmb',e:'🐾'},
  {id:'use',n:'Interagisci',k:'r',g:'mondo',e:'✋'},
  {id:'horse',n:'Cavallo',k:'h',g:'mondo',e:'🐎'},
  {id:'map',n:'Mappa',k:'m',g:'mondo',e:'🗺️'},
  {id:'view',n:'Vista 3D',k:'b',g:'mondo',e:'🧊'},
  {id:'photo',n:'Foto',k:'F8',g:'mondo',e:'📷'},
  {id:'camp',n:'Accampati (Tomorrow)',k:'t',g:'mondo',e:'🔥'},
  {id:'gems',n:'Gemme (Tomorrow)',k:'g',g:'mondo',e:'💎'},
  {id:'inv',n:'Zaino',k:'i',g:'menu',e:'🎒'},
  {id:'quest',n:'Missioni',k:'j',g:'menu',e:'📜'},
  {id:'diary',n:'Diario',k:'k',g:'menu',e:'📖'},
  {id:'board',n:'Classifica',k:'l',g:'menu',e:'🏆'},
  {id:'who',n:'Giocatori',k:'p',g:'menu',e:'👥'},
  {id:'pets',n:'Compagni animali',k:'n',g:'menu',e:'🐕'},
  {id:'look',n:'Aspetto',k:'c',g:'menu',e:'👕'},
  {id:'opts',n:'Impostazioni',k:'o',g:'menu',e:'⚙️'},
  {id:'chat',kb:1,n:'Chat',k:'Enter',g:'menu',e:'💬'},
  // solo per il controller (non sono tasti del gioco)
  {id:'pause',n:'Pausa',k:'Escape',g:'pad',e:'⏸️',pad:1},
  {id:'menu',n:'Menu rapido (la ruota)',k:null,g:'pad',e:'🎡',pad:1},
  {id:'ok',n:'Conferma nei menu',k:null,g:'pad',e:'✅',pad:1},
  {id:'back',n:'Indietro nei menu',k:null,g:'pad',e:'↩️',pad:1},
];
const INAG={mov:'Movimento',cmb:'Combattimento',mondo:'Nel mondo',menu:'Finestre',pad:'Menu e pausa'};
const INAI=Object.fromEntries(INA.map(a=>[a.id,a]));
// azioni della tastiera (non quelle solo del controller); la ruota ha già il suo tasto (SET.rk) e resta lì
const INKB=INA.filter(a=>!a.pad);
const INP=Object.assign({kb:{},pad:{},o:{}},LS.get('voxelia_input',{}));
INP.o=Object.assign({dz:.25,vib:1,inv:0,sens:1,glyph:'auto',swap:0,on:1,hint:1},INP.o||{});
function inpSave(){LS.set('voxelia_input',INP)}
// tasto in forma «normale»: le lettere minuscole, gli altri come li dà il browser ('Tab', 'F8', ' ')
const kbNorm=k=>k&&k.length===1?k.toLowerCase():k;
const kbOf=id=>{const a=INAI[id];return a?kbNorm(INP.kb[id]!=null?INP.kb[id]:a.k):null};
// tasto premuto → tasto originale (null: tasto non toccato dalle personalizzazioni; '' : da ignorare in partita)
let KBT=null;
function kbBuild(){const m=new Map();let any=false;
  for(const a of INKB){const k=kbOf(a.id);if(k!==kbNorm(a.k))any=true;m.set(k,kbNorm(a.k))}
  if(!any){KBT=null;return}
  // i tasti originali che nessuna azione usa più: in partita non fanno niente
  for(const a of INKB){const o=kbNorm(a.k);if(!m.has(o))m.set(o,'')}
  KBT=m}
kbBuild();
const KCODE={' ':'Space',Enter:'Enter',Escape:'Escape',Tab:'Tab',Shift:'ShiftLeft',F8:'F8',ArrowUp:'ArrowUp',ArrowDown:'ArrowDown',ArrowLeft:'ArrowLeft',ArrowRight:'ArrowRight'};
const kcode=k=>KCODE[k]||(k.length===1?(/[a-z]/i.test(k)?'Key'+k.toUpperCase():/\d/.test(k)?'Digit'+k:''):'');
// un tasto «finto», uguale a quelli veri per il gioco (che legge e.key). Va sul body: risale a document e window.
function vKey(key,down,repeat){try{const ev=new KeyboardEvent(down?'keydown':'keyup',{key,code:kcode(key),bubbles:true,cancelable:true,repeat:!!repeat});
  (document.activeElement&&document.activeElement!==document.body&&!/INPUT|TEXTAREA|SELECT/.test(document.activeElement.tagName)?document.activeElement:document.body).dispatchEvent(ev)}catch(e){}}
const kbTyping=t=>t&&(/INPUT|TEXTAREA|SELECT/.test(t.tagName)||t.isContentEditable);
// cattura di un tasto per le impostazioni: KBC={id} finché il giocatore non preme qualcosa
let KBC=null;
function kbCaptureKey(e){const id=KBC.id;KBC=null;e.preventDefault();e.stopImmediatePropagation();
  const k=kbNorm(e.key);if(['Escape','Meta','OS','ContextMenu','CapsLock'].includes(k)){inpRefresh();return}
  // il tasto della ruota resta suo: per darlo a un'azione, prima si cambia quello della ruota
  if(k===kbNorm(SET.rk)){msg('È il tasto della ruota: prima cambia quello.');inpRefresh();return}
  kbAssign(id,k);inpRefresh()}
// assegna un tasto a un'azione; se un'altra azione lo usava, le due si scambiano i tasti
function kbAssign(id,k){const old=kbOf(id);for(const a of INKB)if(a.id!==id&&kbOf(a.id)===k){INP.kb[a.id]=old;break}
  INP.kb[id]=k;for(const a of INKB)if(kbOf(a.id)===kbNorm(a.k))delete INP.kb[a.id];inpSave();kbBuild()}
function kbReset(){INP.kb={};inpSave();kbBuild()}
// la traduzione: prima di qualunque altro ascoltatore (questo file viene subito dopo 1_core.js)
function kbTranslate(e){if(!e.isTrusted)return;
  if(e.type==='keydown'&&KBC){kbCaptureKey(e);return}
  // scelta del tasto della ruota (4_render.js): niente traduzioni, e niente tasti che servono già a un'azione
  if(typeof RKW!=='undefined'&&RKW){if(e.type==='keydown'){const k=kbNorm(e.key);
    if(k!=='Escape'&&INKB.some(a=>kbOf(a.id)===k||kbNorm(a.k)===k)){RKW=0;e.preventDefault();e.stopImmediatePropagation();msg('Quel tasto è già usato dal gioco: scegline un altro.');inpRefresh()}}return}
  if(!KBT||kbTyping(e.target))return;
  if(typeof started==='undefined'||!started||(typeof EDIT!=='undefined'&&EDIT))return;
  const k=kbNorm(e.key);if(!KBT.has(k))return;const o=KBT.get(k);if(o===k)return;
  e.preventDefault();e.stopImmediatePropagation();if(o)vKey(o,e.type==='keydown',e.repeat)}
addEventListener('keydown',kbTranslate,true);addEventListener('keyup',kbTranslate,true);
// ridisegna la parte delle impostazioni sui comandi, se è aperta (definita in 8tz_controller.js)
let inpRefresh=()=>{};
