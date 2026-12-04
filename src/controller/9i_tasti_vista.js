/* ================= 9.2.1: I TASTI GIUSTI PER IL DISPOSITIVO =================
   Le scritte dei tasti seguono quello che si sta usando: col controller compaiono i suoi pulsanti (Xbox, PlayStation,
   Nintendo, con i colori di Impostazioni → Comandi), con tastiera e mouse i tasti (quelli riassegnati, se cambiati).
   - Il dispositivo è la classe «pad» del body (la mette padLoop quando si tocca il controller, la toglie il mouse);
     qui la tolgono anche un tasto vero e un clic vero.
   - I testi non cambiano nel codice: la conversione avviene quando si mostrano, dopo la traduzione, con regole strette
     («tasto X», «premi X», «X per <verbo>», «X apre/chiude», gli elenchi dei tasti). In inglese le stesse regole.
   - I <kbd> (barra, ruota, abilità) ricordano il tasto di partenza in data-k0 (anche i cloni della ruota).
   - Restano come sono: Voxelia Studio, Impostazioni, le Novità, la realtà virtuale e la prima persona. */
const KH={v:1,dev:'kb',on:false,t:0};
const KH_EXCL='script,style,kbd,textarea,input,select,#set,#chg,#chgnew,#ed,#edtoast,#edend,#edcin,#cl,.nol,.khno';
const KH_KEXCL='#set,.pgk,#ed,#edcin,#edend,#chg,#chgnew,.khno';
// il tasto com'è scritto → l'azione (quelle solo da tastiera, come il movimento e la chat, restano tasti)
const KHA=(()=>{const m={};for(const a of INA){if(!a.k||a.kb||a.pad)continue;if(a.k.length===1){if(a.k!==' ')m[a.k.toUpperCase()]=a.id}else m[a.k]=a.id}
  Object.assign(m,{'Spazio':'atk','Space':'atk','␣':'atk','Shift':'dodge','Maiusc':'dodge','⇧':'dodge','Esc':'pause','V':'_rk'});
  return m})();
const KHFIX={'Shift':1,'Maiusc':1,'⇧':1,'Esc':1};   // con la tastiera fanno sempre la stessa cosa
const khTok=t=>KHA[t]||(/^[A-Z]$/.test(t)?'_none':null);
// nei testi niente «✚», «✕», «🎡»: le icone del gioco li cambierebbero in disegni (la croce di PlayStation diventerebbe una «chiudi»)
const khGT=g=>String(g).replace(/✚/g,SET.lang==='en'?'D-pad ':'croce ').replace(/✕/g,'×');
const khWheel=tx=>tx?khGT(padGlyph(padOf('menu')))+(SET.lang==='en'?' (wheel)':' (ruota)'):'🎡'+padGlyph(padOf('menu'));
// l'etichetta di un tasto per il dispositivo di adesso (tx: dentro un testo, non in un <kbd>)
function khLab(id,tok,tx){
  if(KH.dev==='pad'){if(id==='_rk'||id==='_none')return khWheel(tx);const p=padOf(id);return p?(tx?khGT(padGlyph(p)):padGlyph(p)):khWheel(tx)}
  if(KHFIX[tok]||id==='_none')return tok;
  if(id==='_rk')return SET.rk&&SET.rk!=='v'?keyName(SET.rk):tok;
  const a=INAI[id],k=kbOf(id);if(!a||k==null||kbNorm(a.k)===k)return tok;return keyName(k)}
function khOn(){if(KH.dev==='pad')return true;if(SET.rk&&SET.rk!=='v')return true;for(const id in INP.kb||{}){const a=INAI[id];if(a&&a.k&&kbOf(id)!==kbNorm(a.k))return true}return false}

/* ---- la conversione di un testo ---- */
const KHT='(?:F8|Spazio|Space|Shift|Maiusc|Esc|Tab|[A-Z]|[0-9])';
const KHV='(?:[a-zà-ù]+(?:are|ere|ire|arl[aeio]|erl[aeio]|irl[aeio]|arsi|ersi|irsi|arti|erti|irti|arne|erne|irne|arci|erci|irci))';
const KHART="(?:il|la|lo|i|gli|le|l'|un|una|la tua|il tuo|i tuoi|le tue)";
const KHVOC=/^[AEIOU]$/;
function khConv(s){
  if(!s||typeof s!=='string')return s;const pad=KH.dev==='pad',M=[];
  // segna i tasti trovati: «\uE000n\uE001» al posto del tasto, così una regola non riprende quello che ha preso un'altra
  const mk=(tok,ok)=>{const id=khTok(tok);if(!id||(/^[0-9]$/.test(tok)&&!/^sk/.test(id)))return null;if(!ok&&id==='_none')return null;M.push([id,tok]);return'\uE000'+(M.length-1)+'\uE001'};
  // una vocale da sola è un tasto solo dopo «(», «, », «· », «: », « o », « or » (non «E per questo» a inizio frase)
  const vok=(tok,str,off,b)=>!KHVOC.test(tok)||/(\(|, |· |: | o | or )$/.test(str.slice(Math.max(0,off-4),off)+b);
  let t=s;
  if(pad){t=t.replace(/WASD e la levetta si muovono/g,'la levetta si muove').replace(/WASD and the stick move/g,'the stick moves').replace(/WASD e la levetta/g,'la levetta').replace(/WASD and the stick/g,'the stick').replace(/WASD (?:o|e) (?:le )?frecce/g,'levetta sinistra').replace(/WASD (?:or|and) (?:the )?arrows/g,'left stick')
      .replace(/\bWASD\b/g,SET.lang==='en'?'left stick':'levetta sinistra')
      .replace(/\bI tasti utili\b/g,'I pulsanti utili').replace(/\bUseful keys\b/g,'Useful buttons').replace(/\bun tasto\b/g,'un pulsante')}
  // «tasto X», «tasti X» (anche le lettere senza azione, come quelle di Tomorrow), «the X key», «key X»
  t=t.replace(new RegExp('\\b([Tt]ast[oi]) ('+KHT+')(?![\\p{L}\\p{N}-])','gu'),(m0,w,tok)=>{const r=mk(tok,1);if(!r)return m0;return(pad?(w[0]==='T'?'P':'p')+'ulsant'+(w.endsWith('o')?'e':'i'):w)+' '+r});
  t=t.replace(new RegExp('(^|[^\\p{L}\\p{N}])('+KHT+') (keys?)\\b','gu'),(m0,b,tok,w)=>{if(/^[0-9]$/.test(tok)&&!/^sk/.test(khTok(tok)||''))return m0;const r=mk(tok,1);if(!r)return m0;return b+r+' '+(pad?w.replace('key','button'):w)});
  t=t.replace(new RegExp('\\b([Kk]ey) ('+KHT+')(?![\\p{L}\\p{N}])','gu'),(m0,w,tok)=>{const r=mk(tok,1);if(!r)return m0;return(pad?(w[0]==='K'?'Button':'button'):w)+' '+r});
  // «premi X», «press X»
  t=t.replace(new RegExp('\\b([Pp]remi|[Pp]ress) ('+KHT+')(?![\\p{L}\\p{N}])','gu'),(m0,w,tok)=>{if(/^[0-9]$/.test(tok))return m0;const r=mk(tok);return r?w+' '+r:m0});
  // «X per interagire», «X per la mappa», «X to dismount»: le vocali solo dopo «(», «, », «o »… e solo davanti a un verbo
  t=t.replace(new RegExp('(^|[\\s(«"\'·,;:/])('+KHT+') per (?=('+KHART+'\\s|'+KHV+'\\b))','gu'),(m0,b,tok,nx,off,str)=>{if(/^[0-9]$/.test(tok))return m0;
    if(KHVOC.test(tok)&&(!new RegExp('^'+KHV+'$').test(nx.trim())||!vok(tok,str,off,b)))return m0;const r=mk(tok);return r?b+r+' per ':m0});
  t=t.replace(new RegExp('(^|[\\s(«"\'·,;:/])('+KHT+') to (?=[a-z]+\\b)','gu'),(m0,b,tok,off,str)=>{if(/^[0-9]$/.test(tok)||!vok(tok,str,off,b))return m0;const r=mk(tok);return r?b+r+' to ':m0});
  t=t.replace(new RegExp('(^|[\\s(«"\'·,;:/])('+KHT+') for (?=(?:the|your|a)\\b)','gu'),(m0,b,tok)=>{if(/^[0-9]$/.test(tok)||KHVOC.test(tok))return m0;const r=mk(tok);return r?b+r+' for ':m0});
  // «X apre», «X chiude», «X opens», «X o clic», «X o il pulsante»
  t=t.replace(new RegExp('(^|[\\s(«"\'·,;:/])('+KHT+') (apre|chiude|apri|chiudi|cambia|opens|closes|toggles|changes|o clic|or click|o il pulsante|or the button)\\b','gu'),(m0,b,tok,w,off,str)=>{if(/^[0-9]$/.test(tok)||!vok(tok,str,off,b)&&!/^(o |or )/.test(w))return m0;const r=mk(tok);return r?b+r+' '+w:m0});
  // gli elenchi: dopo «tasti utili:» / «Useful keys:» ogni voce, e le righe divise da «·» («R interagisci · Q pozione»)
  const li=(m0,b,tok,sep,tok2)=>{if(/^[0-9]$/.test(tok))return m0;const r=mk(tok);if(!r)return m0;let r2='';if(tok2){r2=mk(tok2);if(!r2)return m0}return b+r+(tok2?sep+r2:'')};
  const LI=new RegExp('(^|: |, |· )('+KHT+')(?:(/| o | or )('+KHT+'))?(?=:? \\p{Ll})','gu');
  if(/tasti utili|pulsanti utili|Useful (keys|buttons)/.test(t)){const i=t.search(/(tasti|pulsanti) utili|Useful (keys|buttons)/);t=t.slice(0,i)+t.slice(i).replace(LI,li)}
  else if(/ · /.test(t)){
    // una riga divisa da «·» è un elenco di tasti se ha almeno tre voci così; «X: …» con i due punti conta sempre («· I due Re» no)
    const LD=new RegExp('(^|· )('+KHT+')(?:(/| o | or )('+KHT+'))?(?=(:?) \\p{Ll})','gu');let n=0;for(const m of t.matchAll(LD))if(khTok(m[2]))n++;
    t=t.replace(LD,(m0,b,tok,sep,tok2,col,off,str)=>col||n>=3?li(m0,b,tok,sep,tok2):m0)}
  if(!M.length)return t;
  const lab=M.map(([id,tok])=>khLab(id,tok,1));
  // «Shift o E» col controller sono lo stesso pulsante: uno solo
  t=t.replace(/\uE000(\d+)\uE001(\/| o | or )\uE000(\d+)\uE001/g,(m0,a,sep,b)=>lab[a]===lab[b]?'\uE000'+a+'\uE001':m0);
  return t.replace(/\uE000(\d+)\uE001/g,(m0,i)=>lab[i])}

/* ---- i testi della pagina ---- */
const khXR=()=>typeof XR!=='undefined'&&XR&&XR.s;
function khWalk(root){if(!root||khXR())return;const st=[root];
  while(st.length){const nd=st.pop();
    if(nd.nodeType===3){const p=nd.parentNode;if(!p||p.closest&&p.closest(KH_EXCL))continue;
      const fresh=!(nd.__ko!=null&&nd.nodeValue===nd.__kt);
      if(!fresh&&nd.__kv===KH.v)continue;
      if(fresh&&!KH.on){nd.__ko=null;continue}
      const base=fresh?nd.nodeValue:nd.__ko;const out=KH.on?khConv(base):base;
      nd.__ko=base;nd.__kt=out;nd.__kv=KH.v;
      if(nd.nodeValue!==out){nd.nodeValue=out;if(nd.__t!==undefined)nd.__t=out}}
    else if(nd.nodeType===1&&!/^(SCRIPT|STYLE|CANVAS|INPUT|TEXTAREA|SELECT|KBD)$/.test(nd.tagName)){if(nd.closest&&nd.closest(KH_EXCL))continue;for(const c of nd.childNodes)st.push(c)}}}
// i <kbd>: il tasto di partenza resta in data-k0
// (noico: le icone del gioco non toccano il kbd; __kl/__kv: già fatto per questa versione, così niente rimpalli)
function khKbd(el){if(!el||!el.closest||el.closest(KH_KEXCL))return;let k0=el.getAttribute('data-k0');
  if(k0==null){k0=(el.textContent||'').trim();if(!k0||!khTok(k0)||khTok(k0)==='_none')return;el.setAttribute('data-k0',k0);el.classList.add('noico')}
  const id=khTok(k0);if(!id)return;let lab=KH.on?khLab(id,k0):k0;const pad=KH.dev==='pad';
  if(pad&&lab.startsWith('🎡')&&el.closest('#bar,#ruota'))lab='';
  if(el.__kv===KH.v&&el.__kl===lab&&el.textContent===lab)return;el.__kv=KH.v;el.__kl=lab;
  if(el.textContent!==lab)el.textContent=lab;
  const c=pad&&lab?(PADC[padGlyphSet()]||{})[padOf(id)]:null;el.classList.toggle('khp',pad&&!!lab);
  if(c)el.style.setProperty('--pc',c);else el.style.removeProperty('--pc')}
function khAll(){KH.t=0;KH.on=khOn();try{for(const k of document.querySelectorAll('kbd'))khKbd(k)}catch(e){}try{khWalk(document.body)}catch(e){}}
function khBump(){KH.v++;if(KH.t)return;KH.t=setTimeout(khAll,0)}

// la traduzione passa di qui: dopo di lei, i tasti
{const t0=trNode;trNode=function(root){t0(root);try{khWalk(root)}catch(e){}}}
// in italiano la traduzione non guarda la pagina: ci pensa questo osservatore (e ai <kbd> nuovi in ogni lingua)
(function(){try{new MutationObserver(R2=>{const it=SET.lang==='it';
    for(const r of R2){if(r.type==='characterData'){const p=r.target.parentNode;if(p&&p.tagName==='KBD')khKbd(p);else if(it)khWalk(r.target);continue}
      for(const n of r.addedNodes){if(n.nodeType===1){if(n.tagName==='KBD')khKbd(n);else if(n.querySelectorAll)for(const k of n.querySelectorAll('kbd'))khKbd(k)}
        else if(n.nodeType===3&&n.parentNode&&n.parentNode.tagName==='KBD'){khKbd(n.parentNode);continue}
        if(it)khWalk(n)}}}).observe(document.body,{subtree:true,childList:true,characterData:true})}catch(_){}})();
// il dispositivo: la classe «pad» del body
(function(){const upd=()=>{const d=document.body.classList.contains('pad')?'pad':'kb';if(d!==KH.dev){KH.dev=d;khBump()}};
  try{new MutationObserver(upd).observe(document.body,{attributes:true,attributeFilter:['class']})}catch(_){}
  const toKb=e=>{if(!e.isTrusted||!document.body.classList.contains('pad'))return;document.body.classList.remove('pad');try{padFocus(null)}catch(_){}};
  addEventListener('keydown',toKb,true);addEventListener('mousedown',toKb,true);
  setTimeout(()=>{upd();khBump()},0)})();
// la barra delle abilità si ridisegna solo se il suo HTML cambia: confronta quello che ha scritto il gioco, non i tasti cambiati qui
{const D=Object.getOwnPropertyDescriptor(Element.prototype,'innerHTML'),s0=skBar;
  skBar=function(){const el0=$('skbar');const r=s0.apply(this,arguments);const el=$('skbar');
    if(el&&!el.__khh){el.__khh=1;const raw=el0===el?null:D.get.call(el);el.__raw=raw;
      Object.defineProperty(el,'innerHTML',{configurable:true,get(){return this.__raw!=null?this.__raw:D.get.call(this)},set(v){this.__raw=v;D.set.call(this,v)}})}
    return r}}
// tasti riassegnati, controller diverso, simboli scelti in Impostazioni
{const s0=inpSave;inpSave=function(){const r=s0.apply(this,arguments);khBump();return r}}
{const r0=inpRefresh;inpRefresh=function(){const r=r0.apply(this,arguments);khBump();return r}}
(function(){const st=document.createElement('style');st.textContent='kbd.khp{color:var(--pc,#ffd84a);opacity:1;font-weight:700;font-size:11px}';document.head.appendChild(st)})();
