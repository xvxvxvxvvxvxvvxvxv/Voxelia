/* ================= interfaccia HTML del gioco dentro la realtà virtuale =================
   Nel visore si vede solo il canvas del gioco: HUD, barra, finestre, dialoghi e mappa sono HTML e resterebbero fuori.
   Qui la pagina viene «fotografata» così com'è (stessi stili, stesse icone, stessa disposizione) in un'immagine SVG
   con foreignObject, e la foto è disegnata sopra il canvas prima che diventi lo schermo virtuale.
   La foto si rifà solo quando la pagina cambia (MutationObserver, scorrimento, testo scritto); il pulsante puntato si contorna dal vivo;
   al massimo una ogni XU.min ms; i canvas dell'interfaccia (minimappa, orologio…) invece si copiano dal vivo a ogni fotogramma.
   Coordinate: pixel CSS della pagina, le stesse che usano i clic dei controller (document.elementFromPoint). */
const XU={v:0,sc:0,rc:0,mo:null,dirty:1,busy:0,t:0,min:90,img:null,c:null,w:0,h:0,live:[],hov:null,ok:new WeakMap(),src:new Map(),css:'',cssK:''};

// animazioni CSS già concluse e ferme, nella foto e (durante la VR) anche nella pagina vera: nel visore il browser non disegna la pagina
// e il suo orologio delle animazioni può restare fermo all'inizio (finestre ancora rimpicciolite e spostate), così le posizioni vere
// dei pulsanti (clic e contorni gialli) non coinciderebbero più con quelle della foto
const XUFIN='*,*::before,*::after{animation-delay:-60s!important;animation-play-state:paused!important;transition:none!important}';
// i fogli di stile della pagina, con :hover reso anche come classe (l'elemento puntato dal controller la riceve).
// 8.16.1: la pagina ha più di 2000 regole (circa 230 kB, quasi tutte per finestre chiuse e icone non mostrate) e il browser
// doveva rileggerle tutte a ogni foto, più volte al secondo. Ora ogni regola si ricorda le classi, gli id e gli attributi che
// il suo selettore richiede, e nella foto entrano solo quelle che possono valere per gli elementi fotografati (XU.tk).
const XUEND='\nbody{background:transparent!important;margin:0!important;overflow:hidden!important}video{visibility:hidden!important}'+
  // nella foto le animazioni ripartirebbero da zero (finestre trasparenti): si mostrano già concluse
  XUFIN;
// i selettori separati dalle virgole (non quelle dentro le parentesi di :is(), :not()...)
function xuSplit(sel){const o=[];let d=0,a=0;for(let i=0;i<sel.length;i++){const c=sel[i];if(c==='('||c==='[')d++;else if(c===')'||c===']')d--;else if(c===','&&!d){o.push(sel.slice(a,i));a=i+1}}o.push(sel.slice(a));return o}
// quello che un selettore richiede: '.classe', '#id', '[attr=valore]'; null = vale comunque (nessun requisito sicuro)
function xuNeed(sel){if(!sel||/\\/.test(sel))return null;const B=[];
  for(let b of xuSplit(sel)){let p;do{p=b;b=b.replace(/:[\w-]+\([^()]*\)/g,'')}while(b!==p);  // :not(), :is(), :has()... non sono requisiti
    const T=[];b=b.replace(/\[\s*([\w-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([\w-]+))\s*\]/g,(m,n,v1,v2,v3)=>{const v=v1??v2??v3;if(v.length<64)T.push('['+n+'='+v+']');return''}).replace(/\[[^\]]*\]/g,'');
    for(const m of b.matchAll(/([.#])((?:[\w-]|[^\x00-\x7f])+)/g))T.push(m[1]+m[2]);if(!T.length)return null;B.push(T)}
  return B.length?B:null}
function xuRules(){const sh=[...document.styleSheets],k=sh.length+':'+[...document.querySelectorAll('style')].reduce((n,s)=>n+s.textContent.length,0);
  if(k===XU.cssK)return XU.rules;const R=[];
  const walk=(L,wrap)=>{for(const r of L){
      if(r.selectorText!==undefined&&r.style){R.push({t:wrap(r.cssText.replace(/:hover\b/g,'.xrh')),b:xuNeed(r.selectorText)});continue}
      // @media e @supports: le regole dentro si scelgono una per una, ognuna con la sua condizione
      if(r.cssRules&&r.conditionText!==undefined){const hd=r.cssText.slice(0,r.cssText.indexOf('{'));walk(r.cssRules,t=>wrap(hd+'{'+t+'}'));continue}
      R.push({t:wrap(r.cssText),b:null})}};
  for(const s of sh){let L=null;try{L=s.cssRules}catch(e){}if(L)walk(L,t=>t);else if(s.ownerNode&&s.ownerNode.textContent)R.push({t:s.ownerNode.textContent.replace(/:hover\b/g,'.xrh'),b:null})}
  XU.cssK=k;return XU.rules=R}
function xuCss(){const R=xuRules(),T=XU.tk,o=[];
  for(const r of R){const b=r.b;if(b&&T){let ok=0;for(const q of b){let a=1;for(const x of q)if(!T.has(x)){a=0;break}if(a){ok=1;break}}if(!ok)continue}o.push(r.t)}
  return XU.css=o.join('\n')+XUEND}
// classi, id e attributi di un elemento della foto (per scegliere le regole che servono)
function xuTok(el){const T=XU.tk;if(el.id)T.add('#'+el.id);for(const c of el.classList)T.add('.'+c);for(const a of el.attributes)if(a.name!=='style'&&a.name!=='class'&&a.name!=='id'&&a.value.length<64)T.add('['+a.name+'='+a.value+']')}

// immagini non incorporate (per esempio blob: o file del server): una foto SVG non può caricarle, quindi diventano data URL
function xuSrc(im){const u=im.currentSrc||im.src||'';if(!u||u.startsWith('data:'))return u;if(XU.src.has(u))return XU.src.get(u);
  let d='';if(im.complete&&im.naturalWidth)try{const c=document.createElement('canvas');c.width=im.naturalWidth;c.height=im.naturalHeight;c.getContext('2d').drawImage(im,0,0);d=c.toDataURL()}catch(e){d=''}
  if(im.complete)XU.src.set(u,d);return d}

// il canvas va copiato dal vivo se si vede (nessun elemento sopra il suo centro e i suoi angoli) e non è «sporcato» da immagini di altri siti
function xuLive(c,r){if(!c.width||!c.height||r.width<2||r.height<2)return 0;
  if(!XU.ok.has(c)){let ok=1;try{const x=c.getContext('2d');if(x)x.getImageData(0,0,1,1);else c.toDataURL('image/png').length}catch(e){ok=0}XU.ok.set(c,ok)}
  if(!XU.ok.get(c))return 0;
  for(const[fx,fy]of[[.5,.5],[.1,.1],[.9,.1],[.1,.9],[.9,.9]]){const e=document.elementFromPoint(r.left+r.width*fx,r.top+r.height*fy);if(e&&e!==c&&e!==cv&&!e.contains(c))return 0}
  return 1}

// copia di un elemento visibile con i suoi figli visibili: valori dei campi, scorrimento e :hover diventano attributi o stili
function xuClone(el,hov){const t=el.tagName;
  // le icone che volano verso l'HUD si muovono con animazioni che la foto non vede: resterebbero ferme a metà schermo
  if(XU.skip&&XU.skip(el)||el.classList.contains('fly'))return null;
  if(t==='SCRIPT'||t==='STYLE'||t==='LINK'||t==='TEMPLATE'||t==='VIDEO'||t==='AUDIO'||t==='IFRAME'||el===cv)return null;
  if(el.hidden||t!=='OPTION'&&t!=='OPTGROUP'&&!el.getClientRects().length)return null;
  if(t==='CANVAS'){const r=el.getBoundingClientRect(),k=el.cloneNode(false);xuTok(el);
    // visibile: copia vuota (trasparente) e il canvas vero si disegna sopra; coperto in parte: una foto ferma del suo contenuto
    if(xuLive(el,r)){XU.live.push({c:el,x:r.left+el.clientLeft,y:r.top+el.clientTop,w:el.clientWidth||r.width,h:el.clientHeight||r.height});return k}
    if(!XU.ok.get(el))return k;const im=document.createElementNS('http://www.w3.org/1999/xhtml','img');
    for(const a of['id','class','style'])if(el.hasAttribute(a))im.setAttribute(a,el.getAttribute(a));
    try{im.setAttribute('src',el.toDataURL())}catch(e){return k}im.style.width=r.width+'px';im.style.height=r.height+'px';return im}
  const k=el.cloneNode(false);xuPin(el,k);xuTok(el);
  if(t==='IMG'){const s=xuSrc(el);if(s)k.setAttribute('src',s);else k.removeAttribute('src');k.removeAttribute('srcset')}
  else if(t==='INPUT'){if(el.type==='checkbox'||el.type==='radio'){if(el.checked)k.setAttribute('checked','');else k.removeAttribute('checked')}else k.setAttribute('value',el.value)}
  else if(t==='OPTION'){if(el.selected)k.setAttribute('selected','');else k.removeAttribute('selected')}
  if(hov&&hov.has(el))k.classList.add('xrh');
  if(t==='TEXTAREA'){k.textContent=el.value;return k}
  const sx=el.scrollLeft,sy=el.scrollTop;
  for(let n=el.firstChild;n;n=n.nextSibling){
    if(n.nodeType===3)k.appendChild(n.cloneNode(false));
    else if(n.nodeType===1){const c=xuClone(n,hov);if(!c)continue;
      // lo scorrimento non passa nella copia: i figli si spostano della stessa quantità
      if(sx||sy)c.style.translate=`${-sx}px ${-sy}px`;k.appendChild(c)}}
  return k}

// la foto impagina di nuovo la pagina, e nel visore può uscire un po' diversa (caratteri, barre di scorrimento, testo ingrandito):
// ogni riquadro della copia prende le misure vere di quello della pagina, così pulsanti e caselle stanno dove arriva il clic
const XUNP=new Set(['OPTION','OPTGROUP','BR','WBR','TR','TD','TH','TBODY','THEAD','TFOOT','COL','COLGROUP','CAPTION']);
function xuPin(el,k){if(!(el instanceof HTMLElement)||XUNP.has(el.tagName))return;const cs=getComputedStyle(el),dp=cs.display;
  if(dp==='inline'||dp==='contents'||dp==='none'||dp.startsWith('table'))return;
  let w,h;if(cs.transform==='none'){const r=el.getBoundingClientRect();w=r.width;h=r.height}else{w=el.offsetWidth;h=el.offsetHeight}
  const s=k.style;s.setProperty('width',w+'px','important');s.setProperty('height',h+'px','important');s.setProperty('box-sizing','border-box','important');
  for(const p of['min-width','min-height'])s.setProperty(p,'0','important');for(const p of['max-width','max-height'])s.setProperty(p,'none','important');
  s.setProperty('flex','0 0 auto','important')}
function xuSnap(){const w=W,h=H;if(!w||!h)return;XU.busy=1;XU.dirty=0;XU.t=performance.now();XU.live=[];
  // il pulsante puntato non entra nella foto: lo evidenzia xuHi dal vivo, così muovere il raggio non costa una foto nuova
  const hov=null;
  const b=document.createElementNS('http://www.w3.org/1999/xhtml','body');b.className=document.body.className;
  const st=document.createElementNS('http://www.w3.org/1999/xhtml','style');b.appendChild(st);
  XU.tk=new Set();xuTok(document.documentElement);xuTok(document.body);
  for(let n=document.body.firstChild;n;n=n.nextSibling){if(n.nodeType===1){const c=xuClone(n,hov);if(c)b.appendChild(c)}else if(n.nodeType===3&&n.nodeValue.trim())b.appendChild(n.cloneNode(false))}
  st.textContent=xuCss();
  // il corpo è largo quanto l'area vera della pagina (senza l'eventuale barra di scorrimento), come gli elementi fissi della pagina
  const de0=document.documentElement;b.setAttribute('style',`width:${de0.clientWidth||w}px;height:${de0.clientHeight||h}px`);
  const de=document.documentElement,at=['lang','class','data-theme','style'].map(a=>de.hasAttribute(a)?` ${a}="${de.getAttribute(a).replace(/&/g,'&amp;').replace(/"/g,'&quot;')}"`:'').join('');
  const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}"${at}><foreignObject x="0" y="0" width="${w}" height="${h}">${new XMLSerializer().serializeToString(b)}</foreignObject></svg>`;
  // risoluzione della foto: al massimo 1,25 pixel per pixel CSS (nel visore basta e la foto costa la metà)
  const k=Math.min(DPR,1.25),im=new Image(),pw=Math.max(1,w*k|0),ph=Math.max(1,h*k|0);XU.sc=performance.now()-XU.t;
  im.onload=()=>{XU.busy=0;if(!XU.c)XU.c=document.createElement('canvas');const c=XU.c;if(c.width!==pw||c.height!==ph){c.width=pw;c.height=ph}
    XU.lt=performance.now()-XU.lt;const x=c.getContext('2d'),t1=performance.now();x.clearRect(0,0,pw,ph);try{x.drawImage(im,0,0,pw,ph);XU.w=w;XU.h=h;XU.v++}catch(e){XU.w=0}
    // il disegno della foto (dove il browser la impagina davvero) è la parte che costa: più costa, più di rado si rifà
    XU.rc=performance.now()-t1;XU.min=clamp((XU.sc+XU.rc)*4+XU.lt,90,1000)};
  im.onerror=()=>{XU.busy=0};
  XU.lt=performance.now();im.src='data:image/svg+xml;charset=utf-8,'+encodeURIComponent(svg);
}

function xuWatch(){if(XU.mo)return;
  if(!XU.fin){XU.fin=document.createElement('style');XU.fin.id='xrfin';XU.fin.textContent=XUFIN}document.head.appendChild(XU.fin);
  XU.mo=new MutationObserver(R=>{for(const r of R)if(!xuVar(r)){XU.dirty=1;return}});XU.mo.observe(document.documentElement,{subtree:true,childList:true,attributes:true,attributeOldValue:true,characterData:true});
  for(const e of['scroll','input','change'])document.addEventListener(e,xuMark,true)}
function xuUnwatch(){if(!XU.mo)return;XU.mo.disconnect();if(XU.fin)XU.fin.remove();XU.mo=null;for(const e of['scroll','input','change'])document.removeEventListener(e,xuMark,true);XU.c=null;XU.w=0;XU.live=[];XU.src.clear()}
function xuMark(){XU.dirty=1}
// è cambiata solo una variabile CSS nello stile (la ruota delle azioni la aggiorna a ogni fotogramma): non serve una foto nuova
const xuNoVar=v=>(v||'').replace(/--[\w-]+\s*:[^;]*;?/g,'').replace(/\s+/g,'');
const xuVar=r=>r.type==='attributes'&&r.attributeName==='style'&&xuNoVar(r.oldValue)===xuNoVar(r.target.getAttribute('style'));
// i pulsanti puntati dai controller, contornati dal vivo (posizione vera nella pagina, quella che riceve il clic)
function xuHiL(){const L=[];for(const st of XR.src.values()){const r=st.ray,h=r&&r.h;if(!h||!h.in)continue;const e=r.ck!==undefined?r.ck:xrClickable(xrTarget(h.x,h.y));if(e&&e.isConnected&&!L.includes(e))L.push(e)}return L}
function xuHi(x,k,L=xuHiL()){if(!L.length)return;x.save();x.setTransform(k,0,0,k,0,0);x.globalAlpha=1;x.lineWidth=3;x.strokeStyle='#ffd84a';x.shadowColor='rgba(255,216,74,.9)';x.shadowBlur=10;
  for(const e of L){if(!e.isConnected)continue;const b=e.getBoundingClientRect();if(b.width<1||b.height<1)continue;x.strokeRect(b.left-2,b.top-2,b.width+4,b.height+4)}
  x.restore()}

// chiamata dalla VR (src/8zf_xr.js) a ogni fotogramma disegnato, con il contesto 2D del canvas del gioco
function xrUiDraw(g){if(!XR.s){xuUnwatch();return}xuWatch();
  const now=performance.now();
  if(XU.w!==W||XU.h!==H||now-XU.t>2000)XU.dirty=1;
  // 8.16.1: in prima persona, senza finestre aperte, si vede solo l'interfaccia sotto lo sguardo (vita, monete, orologio...):
  // le basta una foto ogni 200 ms; con una finestra aperta (che si usa col raggio) resta più pronta
  const mn=XR.noPan&&typeof FP!=='undefined'&&!FP.win?Math.max(XU.min,200):XU.min;
  if(XU.dirty&&!XU.busy&&now-XU.t>=mn)xuSnap();
  // senza schermo sospeso (prima persona) la foto va solo sui pannelli (src/8zi_xrfp.js): non si disegna sul canvas del gioco
  if(!XU.c||!XU.w||XR.noPan)return;
  g.save();g.setTransform(1,0,0,1,0,0);g.globalAlpha=1;g.globalCompositeOperation='source-over';g.filter='none';g.imageSmoothingEnabled=true;
  g.drawImage(XU.c,0,0,g.canvas.width,g.canvas.height);
  g.setTransform(DPR,0,0,DPR,0,0);
  for(const l of XU.live)if(l.c.isConnected)try{g.drawImage(l.c,l.x,l.y,l.w,l.h)}catch(e){}
  g.restore();xuHi(g,DPR)}
