/* ================= 8.17: CONTROLLER (parte 2: il controller, i menu col controller e le impostazioni) =================
   Funziona con qualunque controller che il browser vede (Gamepad API): Xbox, PlayStation, Nintendo, i controller «standard»
   e anche quelli generici senza mappatura (pulsanti e assi numerati, croce direzionale come «hat»).
   - In partita: levetta sinistra per muoversi (come il joystick touch, nella direzione dello schermo), levetta destra per la
     telecamera in 3D e lo zoom in 2D, i pulsanti mandano al gioco i tasti delle azioni (vKey, 1c_tasti.js), premuti e
     rilasciati come sulla tastiera (così il colpo caricato, la pesca e la nave funzionano tenendo premuto).
   - Nei menu e nelle finestre (menu iniziale, pannelli, dialoghi, impostazioni, mappa, pausa…): levetta o croce spostano
     un riquadro dorato tra i pulsanti visibili, «Conferma» li preme, «Indietro» fa Esc, la levetta destra scorre.
     Il riquadro considera solo quello che si vede davvero (la finestra sopra copre quelle sotto).
   - «Menu rapido» porta il riquadro sulla ruota, sulla barra o sul menu touch, per aprire zaino, missioni e il resto.
   - Ogni azione si riassegna: Impostazioni → Comandi → «Cambia» e poi il pulsante. Se il pulsante era già di un'altra azione,
     le due si scambiano. I pulsanti hanno i simboli del controller collegato (A/B/X/Y, ✕/○/□/△, B/A/Y/X).
   Profili: 'std' per tutti i controller con la mappatura standard, uno per ogni modello degli altri (i loro pulsanti
   cambiano da modello a modello). */
const PAD={i:null,id:'',ty:'gen',std:true,prof:'std',st:{},prev:{},rest:{},sent:new Set(),ui:null,hud:null,f:null,
  nav:null,navT:0,navN:0,cap:null,last:0,seen:0,tsMap:{}};
const PAD_MINI=['fish','dig','duel'];   // in questi minigiochi il pannello è aperto ma si gioca coi tasti
const PAD_STD={atk:'b0',dodge:'b1',use:'b2',lunge:'b3',sk1:'b4',sk2:'b5',sk3:'b6',sk4:'b7',map:'b8',pause:'b9',horse:'b10',view:'b11',
  pot:'b12',menu:'b13',inv:'b14',quest:'b15',ok:'b0',back:'b1'};
const PAD_GEN={atk:'b0',dodge:'b1',use:'b2',lunge:'b3',sk1:'b4',sk2:'b5',sk3:'b6',sk4:'b7',map:'b8',pause:'b9',menu:'b10',inv:'b11',ok:'b0',back:'b1'};
const PADA=INA.filter(a=>!a.kb);
const padUI=id=>id==='ok'||id==='back';
function padMap(){return INP.pad[PAD.prof]||{}}
function padOf(id){const m=padMap();if(id in m)return m[id];return(PAD.std?PAD_STD:PAD_GEN)[id]||null}

/* ---- che controller è, e i simboli dei suoi pulsanti ---- */
function padType(id){const s=String(id).toLowerCase();
  if(/045e|xbox|xinput|microsoft/.test(s))return'xbox';
  if(/054c|playstation|dualshock|dualsense|ps[345]\b|^wireless controller/.test(s))return'ps';
  if(/057e|nintendo|pro controller|joy-con|switch/.test(s))return'nin';
  return'gen'}
const PADTN={xbox:'Xbox',ps:'PlayStation',nin:'Nintendo',gen:'Generico'};
const PADG={
  xbox:['A','B','X','Y','LB','RB','LT','RT','View','Menu','L3','R3','✚↑','✚↓','✚←','✚→','Xbox','Share'],
  ps:['✕','○','□','△','L1','R1','L2','R2','Create','Options','L3','R3','✚↑','✚↓','✚←','✚→','PS','Touchpad'],
  nin:['B','A','Y','X','L','R','ZL','ZR','−','+','L3','R3','✚↑','✚↓','✚←','✚→','Home','Capture']};
const PADC={xbox:{b0:'#5bb543',b1:'#e2413b',b2:'#2f7fe0',b3:'#e8b923'},ps:{b0:'#6f9cff',b1:'#ff6b6b',b2:'#e58ad3',b3:'#36c9a8'},nin:{}};
const padGlyphSet=()=>INP.o.glyph!=='auto'?INP.o.glyph:PAD.ty==='gen'&&PAD.std?'xbox':PAD.ty;
function padGlyph(inp){if(!inp)return'—';const m=/^b(\d+)$/.exec(inp),gs=padGlyphSet();
  if(m){const i=+m[1];if(PAD.std&&PADG[gs]&&PADG[gs][i])return PADG[gs][i];return'Pulsante '+(i+1)}
  let a=/^a(\d+)([+-])$/.exec(inp);if(a)return'Asse '+(+a[1]+1)+(a[2]==='+'?'+':'−');
  a=/^h(\d+)([udlr])$/.exec(inp);if(a)return'Croce '+{u:'↑',d:'↓',l:'←',r:'→'}[a[2]];
  return inp}
function padBadge(inp,big){const g=padGlyph(inp),c=(PADC[padGlyphSet()]||{})[inp];
  return`<span class="pgb${big?' big':''}${inp?'':' none'}" data-pin="${inp||''}"${c?` style="--pc:${c}"`:''}>${esc(g)}</span>`}

/* ---- lettura del controller ---- */
const padList=()=>{try{return navigator.getGamepads?[...navigator.getGamepads()].filter(g=>g&&g.connected):[]}catch(e){return[]}};
/* Il «riposo» di ogni asse (il valore quando non lo tocchi). Prima si leggeva dal primo valore visto: ma il browser fa
   vedere il controller solo dopo il primo input, e chi lo sveglia spingendo la levetta faceva prendere per riposo la
   levetta tutta spinta, che restava spenta per tutta la partita (8.17.1). Ora:
   - mappatura standard: le levette (assi 0-3) riposano sempre a 0, e i grilletti sono pulsanti;
   - controller generici: la levetta sinistra (assi 0 e 1) riposa sempre a 0; un asse che vale più di 1 è una croce
     («hat», da ferma circa 1.29); un altro asse che al primo sguardo vale -1 o +1 è preso per un grilletto (riposo ±1),
     ma se poi resta vicino a 0 per un secondo era una levetta e torna a riposare a 0. */
function padRest(g){const k=g.index+'|'+g.id;return PAD.rest[k]||(PAD.rest[k]={v:{},t:{}})}
function padRead(g){const st={},ax=g.axes||[];
  (g.buttons||[]).forEach((b,i)=>{if(b&&(b.pressed||b.value>.5))st['b'+i]=1});
  const RS=padRest(g),R=RS.v,now=performance.now();
  ax.forEach((v,i)=>{
    if(!(i in R)||(Math.abs(v)>1.01&&Math.abs(R[i])<=1.01)){
      R[i]=Math.abs(v)>1.01?v:(g.mapping==='standard'||i<2)?0:Math.abs(v)>=.98?Math.sign(v):0}
    if(Math.abs(R[i])>1.01){   // una croce direzionale letta come un solo asse («hat»)
      if(Math.abs(v)<=1.01){const k=((Math.round((v+1)/(2/7))%8)+8)%8;
        if(k===7||k===0||k===1)st['h'+i+'u']=1;if(k>=1&&k<=3)st['h'+i+'r']=1;if(k>=3&&k<=5)st['h'+i+'d']=1;if(k>=5&&k<=7)st['h'+i+'l']=1}
      return}
    if(R[i]!==0){if(Math.abs(v)<.15){if(!RS.t[i])RS.t[i]=now;else if(now-RS.t[i]>1000)R[i]=0}else RS.t[i]=0}
    const d=v-R[i];if(d>.5)st['a'+i+'+']=1;else if(d<-.5)st['a'+i+'-']=1});
  return st}
function padStick(g,right){const ax=g.axes||[],R=padRest(g).v;let i=right!==!!INP.o.swap?2:0;
  if(ax.length<i+2||Math.abs(R[i]||0)>.5||Math.abs(R[i+1]||0)>.5)return[0,0];
  let x=ax[i],y=ax[i+1];if(!isFinite(x)||!isFinite(y))return[0,0];
  const m=Math.hypot(x,y),dz=INP.o.dz;if(m<dz)return[0,0];const s=Math.min(1,(m-dz)/(1-dz))/m;return[x*s,y*s]}
// direzione dalla croce: i 4 pulsanti della mappatura standard (solo nei menu) o le «hat» dei controller generici
function padDpad(st,menus){let x=0,y=0;
  if(PAD.std&&menus){if(st.b12)y--;if(st.b13)y++;if(st.b14)x--;if(st.b15)x++}
  for(const k in st){const m=/^h\d+([udlr])$/.exec(k);if(m){if(m[1]==='u')y--;else if(m[1]==='d')y++;else if(m[1]==='l')x--;else x++}}
  return[Math.sign(x),Math.sign(y)]}

/* ---- in partita o nei menu? ---- */
// visibile davvero (anche se è position:fixed, che non ha offsetParent)
const padVis=id=>{const el=$(id);return!!(el&&!el.hidden&&el.getClientRects().length&&getComputedStyle(el).visibility!=='hidden')};
function padMenus(){if(PAD.hud)return true;if(typeof started==='undefined'||!started)return true;
  const b=document.body.classList;if(b.contains('dlgo')||b.contains('batt'))return true;
  if(PM&&!PAD_MINI.includes(PM))return true;if(typeof overOpen==='function'&&overOpen())return true;
  for(const id of['vmenu','al80','mmod','ovrm','tmn','hed'])if(padVis(id))return true;
  return false}

/* ---- movimento e telecamera ---- */
function padDir(){if(!PAD.g||PAD.ui||!INP.o.on)return null;let[x,y]=padStick(PAD.g,false);
  if(!x&&!y){const[dx,dy]=padDpad(PAD.st,false);x=dx;y=dy}if(!x&&!y)return null;
  const wx=x+2*y,wy=2*y-x,d=Math.hypot(wx,wy);return d?[wx/d,wy/d]:null}
const _keyDirPad=keyDir;keyDir=function(){return padDir()||_keyDirPad()};
function padCam(g,dt){const[x,y]=padStick(g,true);if(!x&&!y)return;const s=INP.o.sens||1;
  if(typeof D3!=='undefined'&&D3.act){D3.yaw-=x*2.6*s*dt;D3.pitch=clamp(D3.pitch+y*1.6*s*dt*(INP.o.inv?-1:1),.1,1.35)}
  else if(typeof SZ!=='undefined')SZ=clamp(SZ*(1-y*1.1*s*dt),.55,1.9)}

/* ---- i tasti mandati al gioco ---- */
function padKey(k,down){if(!k)return;if(down){PAD.sent.add(k);vKey(k,true)}else if(PAD.sent.has(k)){PAD.sent.delete(k);vKey(k,false)}}
function padReleaseAll(){for(const k of[...PAD.sent])padKey(k,false)}

/* ---- il riquadro nei menu ---- */
const PAD_SEL='button,a[href],input:not([type=hidden]),select,textarea,summary,[tabindex]:not([tabindex="-1"]),[onclick],label[for]';
// dove cercare i pulsanti: la ruota col menu rapido, altrimenti la finestra aperta più in alto (le altre restano fuori)
function padRoot(){if(PAD.hud)return $(PAD.hud)||document;
  for(const id of['ovrm','vmenu','al80','mmod','set','look','chg','mappa','tmn'])if(padVis(id))return $(id);
  if(started&&PM&&padVis('pn'))return $('pn');return document}
function padCands(){const W=innerWidth,H=innerHeight,out=[];
  for(const el of padRoot().querySelectorAll(PAD_SEL)){if(el.disabled||el.closest('[hidden],#cv'))continue;if(el.id==='cv')continue;
    const r=el.getBoundingClientRect();if(r.width<4||r.height<4||r.right<0||r.bottom<0||r.left>W||r.top>H)continue;
    const cx=clamp(r.left+r.width/2,1,W-1),cy=clamp(r.top+r.height/2,1,H-1),h=document.elementFromPoint(cx,cy);
    if(!h||!(el===h||el.contains(h)||(h.closest&&h.closest('label')===el)))continue;
    // un pulsante dentro un altro elemento cliccabile: resta solo il più interno
    out.push({el,r,cx,cy})}
  return out.filter(c=>!out.some(o=>o!==c&&c.el.contains(o.el)&&!/SELECT|LABEL/.test(o.el.tagName)))}
function padFocus(el){if(PAD.f&&PAD.f!==el)PAD.f.classList.remove('gpf');PAD.f=el;if(!el)return;el.classList.add('gpf');
  try{el.focus({preventScroll:true})}catch(e){}try{el.scrollIntoView({block:'nearest',inline:'nearest'})}catch(e){}}
function padFocusOk(){const f=PAD.f;if(!f||!f.isConnected)return false;return padCands().some(c=>c.el===f)}
function padDefault(){const C=padCands();if(!C.length){padFocus(null);return}
  // prima la scheda scelta, poi il primo pulsante vero (non una scritta cliccabile, non la ✕) in ordine di lettura
  const ord=C.slice().sort((a,b)=>(Math.abs(a.r.top-b.r.top)>8?a.r.top-b.r.top:a.r.left-b.r.left));
  const skip=c=>c.el.id==='devbtn'||c.el.matches('.stx,[aria-label="Chiudi"],[aria-label="Close"]');
  const pick=C.find(c=>c.el.id==='twmpick'||c.el.matches('[autofocus],[aria-selected="true"]'))||ord.find(c=>c.el.tagName==='BUTTON'&&!skip(c))||ord.find(c=>!skip(c))||ord[0];padFocus(pick.el)}
function padMove(dx,dy){if(PM==='twmap'&&twMapPicking()){twMapPickMove(dx,dy);return}const f=PAD.f;
  // cursori e menu a tendina: destra e sinistra cambiano il valore
  if(f&&dx&&!dy&&f.matches('input[type=range]')){const st=+f.step||((+f.max-+f.min)/20)||1;f.value=clamp(+f.value+dx*st,+f.min,+f.max);f.dispatchEvent(new Event('input',{bubbles:true}));f.dispatchEvent(new Event('change',{bubbles:true}));return}
  if(f&&dx&&!dy&&f.tagName==='SELECT'){const n=clamp(f.selectedIndex+dx,0,f.options.length-1);if(n!==f.selectedIndex){f.selectedIndex=n;f.dispatchEvent(new Event('change',{bubbles:true}))}return}
  if(!padFocusOk()){padDefault();return}
  const C=padCands(),r=f.getBoundingClientRect(),ox=r.left+r.width/2,oy=r.top+r.height/2;let best=null,bs=1e9;
  for(const c of C){if(c.el===f)continue;const vx=c.cx-ox,vy=c.cy-oy,pr=dx?vx*dx:vy*dy,sec=dx?Math.abs(vy):Math.abs(vx);
    if(pr<=4)continue;
    // ci si muove davvero in quella direzione: gli elementi sulla stessa riga (o colonna) vengono prima
    const ov=dx?Math.min(r.bottom,c.r.bottom)-Math.max(r.top,c.r.top):Math.min(r.right,c.r.right)-Math.max(r.left,c.r.left);
    if(ov<=0&&pr<sec*.5)continue;   // troppo di lato: non è «in quella direzione»
    const sc=pr+sec*(ov>0?.3:2.2);if(sc<bs){bs=sc;best=c}}
  if(best){padFocus(best.el);tone(700,.02,'triangle',.02);return}
  // niente in quella direzione: si scorre il riquadro che contiene il pulsante, se si può
  const sp=padScroller(f);if(sp){sp.scrollBy({left:dx*sp.clientWidth*.6,top:dy*sp.clientHeight*.6});setTimeout(()=>{if(padFocusOk())return;padDefault()},120)}}
function padScroller(el){for(let e=el;e&&e!==document.body;e=e.parentElement){const s=getComputedStyle(e);if(/(auto|scroll)/.test(s.overflowY+s.overflowX)&&(e.scrollHeight>e.clientHeight+2||e.scrollWidth>e.clientWidth+2))return e}return null}
function padPress(){const f=PAD.f;
  // un dialogo che si sta ancora scrivendo: lo completa (come Spazio)
  const dl=$('dlgl');if(document.body.classList.contains('dlgo')&&dl&&!dl.classList.contains('done')){vKey(' ',true);vKey(' ',false);return}
  if(!padFocusOk()){const C=padCands();if(!C.length){vKey('Enter',true);vKey('Enter',false);return}padDefault();return}
  if(f.matches('input[type=text],input[type=search],input[type=number],input:not([type]),textarea')){f.focus();return}
  if(f.matches('input[type=range]'))return;
  tone(820,.03,'triangle',.03);
  // alcuni comandi rispondono al tocco (pointerdown) e non al clic
  try{const o={bubbles:true,cancelable:true,pointerId:99,isPrimary:true,pointerType:'mouse'};f.dispatchEvent(new PointerEvent('pointerdown',o));f.dispatchEvent(new PointerEvent('pointerup',o))}catch(e){}
  f.click();if(PAD.hud)padHud(0)}
function padHud(on){
  const b=document.body.classList;
  if(on){
    if(!started||PAD.hud)return;
    const id=TCH.on?'tmn':SET.oldbar?'bar':'ruota';
    if(id==='tmn'){touchTick();if(!padVis('tc'))return}
    if(id==='ruota')wheelBuild();
    PAD.hud=id;b.add('pad-quick-'+id);
    if(id==='tmn')touchMenu(1,true);
    if(!padVis(id)){padHud(0);return}
    setTimeout(()=>{if(PAD.hud===id&&!padFocusOk())padDefault()},30);
  }else if(PAD.hud){
    const id=PAD.hud;PAD.hud=null;b.remove('pad-quick-'+id);
    if(id==='tmn'&&TCH.menu)touchMenu(0);
    padFocus(null);
  }
}

// Nascondi solo i controlli sostituiti da ingressi realmente disponibili sul controller.
const PAD_TOUCH=['atk','lunge','dodge','pot','sk1','sk2','sk3','sk4'];
function padHas(g,id){const k=padOf(id);if(!k)return false;
  const i=+k.slice(1).replace(/[+udlr-]$/,'');return k[0]==='b'?!!g.buttons?.[i]:Number.isFinite(g.axes?.[i])}
function padInteractionHint(){
  if(!INP.o.on||!PAD.g||!document.body.classList.contains('pad')||!padHas(PAD.g,'use'))return '';
  return padGlyph(padOf('use'));
}
function padScreen(g){
  const enabled=!!(g&&INP.o.on),quick=enabled&&padHas(g,'menu')&&padHas(g,'ok');
  document.body.classList.toggle('pad-quick',quick);
  const a=enabled&&TCH.on?PAD_TOUCH.filter(id=>padHas(g,id)):[];
  if(enabled&&TCH.on){
    if(g.axes?.length>=2)a.push('move');
    if(quick)a.push('menu');
  }
  const v=a.join(' '),b=document.body;
  if((b.dataset.padControls||'')!==v){
    if(v)b.dataset.padControls=v;else delete b.dataset.padControls;
    if(a.includes('move')&&!b.classList.contains('hudedit'))touchStopStick();
  }
}

/* ---- il ciclo: ogni fotogramma ---- */
let padT0=0;
function padLoop(n){requestAnimationFrame(padLoop);const dt=Math.min(.05,padT0?(n-padT0)/1000:0);padT0=n;
  if(typeof XR!=='undefined'&&XR.s)return;
  const L=padList();if(!L.length){if(PAD.g){PAD.g=null;padReleaseAll();padHud(0);padScreen(null);PAD.prev={};document.body.classList.remove('pad')}return}
  // il controller usato per ultimo: si passa a un altro quando comincia a essere usato e quello di adesso è fermo
  // (conta anche la levetta: prima solo i pulsanti e gli assi spinti a metà)
  // un pulsante appena premuto fa sempre passare a quel controller (anche se l'altro ha una levetta che «deriva»)
  const act={},was=PAD.act||{},btn={};
  for(const x of L){const s=padRead(x),hb=o=>Object.keys(o||{}).some(k=>k[0]==='b');btn[x.index]=hb(s)&&!hb(PAD.tsMap[x.index]);PAD.tsMap[x.index]=s;
    act[x.index]=Object.keys(s).length>0||Math.hypot(...padStick(x,false))>0||Math.hypot(...padStick(x,true))>0}
  PAD.act=act;let g=L.find(x=>x.index===PAD.i)||null;
  for(const x of L)if(x!==g&&(btn[x.index]||act[x.index]&&!was[x.index]&&(!g||!act[g.index]))){g=x;break}
  if(!g)g=L.find(x=>act[x.index])||L[0];
  if(g.index!==PAD.i||g.id!==PAD.id){padReleaseAll();PAD.i=g.index;PAD.id=g.id;PAD.std=g.mapping==='standard';PAD.ty=padType(g.id);
    PAD.prof=PAD.std?'std':'g:'+String(g.id).slice(0,80);PAD.prev={};inpRefresh()}
  PAD.g=g;const st=PAD.tsMap[g.index]||{},prev=PAD.prev;PAD.st=st;
  const any=Object.keys(st).length>0||Math.hypot(...padStick(g,false))>0||Math.hypot(...padStick(g,true))>0;
  if(any){PAD.last=performance.now();if(!document.body.classList.contains('pad'))document.body.classList.add('pad')}
  padLive(st);padScreen(g);
  if(PAD.cap){padCapture(st,prev);PAD.prev=st;return}
  if(!INP.o.on){padReleaseAll();padHud(0);PAD.prev=st;return}
  if(PAD.hud&&(!padVis(PAD.hud)||!!TCH.on!==(PAD.hud==='tmn')))padHud(0);
  const ui=padMenus();
  if(ui!==PAD.ui){PAD.ui=ui;padReleaseAll();if(ui){if(document.body.classList.contains('pad'))setTimeout(()=>{if(PAD.ui&&!padFocusOk())padDefault()},60)}else padFocus(null)}
  const ed=(id)=>{const k=padOf(id);return k&&st[k]&&!prev[k]},er=(id)=>{const k=padOf(id);return k&&!st[k]&&prev[k]};
  if(ui){
    // spostamento con levetta o croce, con la ripetizione quando si tiene premuto
    let[x,y]=padStick(g,false);let dx=Math.abs(x)>.5&&Math.abs(x)>=Math.abs(y)?Math.sign(x):0,dy=Math.abs(y)>.5&&Math.abs(y)>Math.abs(x)?Math.sign(y):0;
    if(!dx&&!dy){const[a,b]=padDpad(st,true);dx=a;dy=dx?0:b}
    const key=dx+','+dy,now=performance.now();
    if(dx||dy){if(PAD.nav!==key){PAD.nav=key;PAD.navT=now+380;padMove(dx,dy)}else if(now>PAD.navT){PAD.navT=now+120;padMove(dx,dy)}}else PAD.nav=null;
    // levetta destra: scorre la finestra
    const[,ry]=padStick(g,true);if(ry){const sp=(PAD.f&&padScroller(PAD.f))||padScroller(document.elementFromPoint(innerWidth/2,innerHeight/2));if(sp)sp.scrollTop+=ry*900*dt}
    if(ed('ok'))padPress();
    if(ed('back')||ed('pause')){if(PAD.hud)padHud(0);else if(PM==='twmap'&&twMapPicking())twMapPick(false);else if(padVis('tmn'))touchMenu(0);else{vKey('Escape',true);vKey('Escape',false)}}
    // nei minigiochi di testo (scavo, pesca…) non serve altro; nei dialoghi i numeri delle risposte restano coi tasti
  }else{
    for(const a of PADA){if(padUI(a.id))continue;
      if(ed(a.id)){if(a.id==='menu')padHud(1);else if(a.id==='pause')padKey('Escape',true);else padKey(a.k,true)}
      else if(er(a.id)){if(a.id==='pause')padKey('Escape',false);else if(a.k)padKey(a.k,false)}}
    padCam(g,dt)}
  PAD.prev=st}
requestAnimationFrame(padLoop);
// col mouse il riquadro sparisce; torna appena si tocca il controller
addEventListener('pointermove',e=>{if(e.isTrusted&&document.body.classList.contains('pad')&&performance.now()-PAD.last>400){document.body.classList.remove('pad');padFocus(null)}},{passive:true});
addEventListener('gamepadconnected',e=>{const g=e.gamepad;if(!INP.o.hint||PAD.seen)return;PAD.seen=1;
  setTimeout(()=>msg('🎮 Controller '+PADTN[padType(g.id)]+' collegato · i comandi si cambiano in Impostazioni → Comandi'),300)});
addEventListener('gamepaddisconnected',()=>{padReleaseAll();setTimeout(()=>{if(!padList().length)msg('🎮 Controller scollegato')},200)});

/* ---- vibrazione quando l'eroe viene colpito ---- */
function padRumble(ms,s,w){if(!INP.o.vib||!PAD.g||performance.now()-PAD.last>20000)return;const v=PAD.g.vibrationActuator;
  try{if(v&&v.playEffect)v.playEffect('dual-rumble',{duration:ms,strongMagnitude:s,weakMagnitude:w});else if(PAD.g.hapticActuators&&PAD.g.hapticActuators[0])PAD.g.hapticActuators[0].pulse(s,ms)}catch(e){}}
{const hp0=hurtP;hurtP=function(){const h=P&&P.hp,r=hp0.apply(this,arguments);try{if(P&&P.hp<h)padRumble(140,.55,.35)}catch(e){}return r}}
{const d0=die;die=function(){padRumble(420,1,.6);return d0.apply(this,arguments)}}

/* ---- assegnare un pulsante ---- */
function padCapture(st,prev){const c=PAD.cap;
  if(!c.armed){if(!Object.keys(st).length)c.armed=1;return}   // prima si lascia il pulsante che ha aperto la scelta
  if(performance.now()>c.until){PAD.cap=null;inpRefresh();return}
  for(const k in st){if(prev[k])continue;
    if(!/^b\d+$/.test(k)&&PAD.std)continue;                    // con la mappatura standard le levette sono già usate
    if(/^a[01][+-]$/.test(k))continue;                          // la levetta di movimento dei controller generici
    PAD.cap=null;padAssign(c.id,k);inpRefresh();tone(880,.06,'triangle');return}}
function padAssign(id,inp){const m=INP.pad[PAD.prof]||(INP.pad[PAD.prof]={}),old=padOf(id),grp=padUI(id);
  for(const a of PADA)if(a.id!==id&&padUI(a.id)===grp&&padOf(a.id)===inp)m[a.id]=old;
  m[id]=inp;const D=PAD.std?PAD_STD:PAD_GEN;for(const a of PADA)if(m[a.id]===(D[a.id]||null))delete m[a.id];inpSave()}
function padStartCap(id){PAD.cap={id,armed:0,until:performance.now()+8000};inpRefresh()}
function kbStartCap(id){KBC={id};inpRefresh()}
addEventListener('keydown',e=>{if(PAD.cap&&e.key==='Escape'){PAD.cap=null;e.preventDefault();e.stopImmediatePropagation();inpRefresh()}},true);
function padResetProf(){delete INP.pad[PAD.prof];inpSave();inpRefresh()}
function inpOpt(k,v){INP.o[k]=v;inpSave();if(k==='glyph'||k==='on')inpRefresh()}

/* ---- le impostazioni: Impostazioni → Comandi ---- */
inpRefresh=()=>{try{if($('set').style.display==='block'&&SETC==='ctrl')openSet()}catch(e){}};
function padLive(st){if(!document.body.classList.contains('setp'))return;
  for(const el of document.querySelectorAll('#set .pgb[data-pin]')){const on=!!st[el.dataset.pin];if(el.classList.contains('on')!==on)el.classList.toggle('on',on)}
  // la prova delle levette: dove sono adesso (già con la zona morta) e i valori grezzi degli assi
  const g=PAD.g;if(!g)return;
  for(const r of[0,1]){const d=$('pgs'+r);if(!d)continue;const ax=g.axes||[],i=(r===1)!==!!INP.o.swap?2:0,raw=[ax[i]||0,ax[i+1]||0],[x,y]=padStick(g,r===1);
    d.style.setProperty('--x',(clamp(raw[0],-1,1)*24).toFixed(1)+'px');d.style.setProperty('--y',(clamp(raw[1],-1,1)*24).toFixed(1)+'px');d.classList.toggle('on',!!(x||y))}
  const t=$('pgax');if(t){const v=(g.axes||[]).map((a,i)=>i+': '+(+a).toFixed(2)).join('  ');if(t.textContent!==v)t.textContent=v}}
function inpSetHTML(sGrp){
  const g=PAD.g&&PAD.g.connected?PAD.g:null,glyphs=[['auto','Come il controller collegato'],['xbox','Xbox (A, B, X, Y)'],['ps','PlayStation (✕, ○, □, △)'],['nin','Nintendo (B, A, Y, X)'],['gen','Numeri (Pulsante 1, 2…)']];
  const sel=(k,opts)=>`<select id="s_in_${k}" onchange="inpOpt('${k}',this.value)">${opts.map(([v,n])=>`<option value="${v}" ${String(INP.o[k])===v?'selected':''}>${n}</option>`).join('')}</select>`;
  const ck=(k,l)=>`<div class="row"><label for="s_in_${k}">${l}</label><input type="checkbox" id="s_in_${k}" ${INP.o[k]?'checked':''} onchange="inpOpt('${k}',this.checked?1:0)"></div>`;
  const rg=(k,l,a,b,s)=>`<div class="row"><label for="s_in_${k}">${l}</label><input type="range" id="s_in_${k}" min="${a}" max="${b}" step="${s}" value="${INP.o[k]}" oninput="inpOpt('${k}',+this.value)"></div>`;
  const grpRows=(list,cell)=>Object.keys(INAG).map(gk=>{const L=list.filter(a=>a.g===gk);if(!L.length)return'';
    return`<tr class="pgh"><th colspan="3">${INAG[gk]}</th></tr>`+L.map(a=>`<tr><td><span class="pge">${a.e}</span> ${a.n}</td>${cell(a)}</tr>`).join('')}).join('');
  // controller
  let h=`<div class="pgst ${g?'on':''}">${ico('gamepad',30)}<div>${g?`<b>${PADTN[PAD.ty]} collegato</b><small>${esc(String(g.id).slice(0,70))}${PAD.std?'':' · mappatura non standard: i pulsanti sono numerati'}</small>`:`<b>Nessun controller collegato</b><small>Collegalo e premi un pulsante qualsiasi: il gioco lo vede da solo (USB o Bluetooth, di ogni tipo).</small>`}</div></div>`;
  h+=ck('on','Usa il controller')+`<div class="row"><label for="s_in_glyph">Simboli dei pulsanti</label>${sel('glyph',glyphs)}</div>`;
  if(g)h+=`<div class="row pgsr"><label>Prova le levette: il punto segue la levetta e diventa dorato quando l'eroe si muoverebbe</label><span class="pgsw"><span class="pgs" id="pgs0"><i></i></span><span class="pgs" id="pgs1"><i></i></span></span></div><div class="pgax mu" id="pgax"></div>`;
  h+=`<table class="pgt"><tbody>`
    +`<tr class="pgh"><th colspan="3">Levette e croce</th></tr>`
    +`<tr><td><span class="pge">🕹️</span> Levetta ${INP.o.swap?'destra':'sinistra'}</td><td colspan="2" class="mu">Muovi l'eroe · nei menu: scegli</td></tr>`
    +`<tr><td><span class="pge">🎥</span> Levetta ${INP.o.swap?'sinistra':'destra'}</td><td colspan="2" class="mu">Gira la telecamera in 3D, zoom in 2D · nei menu: scorri</td></tr>`
    +(PAD.std||!g?`<tr><td><span class="pge">✚</span> Croce direzionale</td><td colspan="2" class="mu">Nei menu: scegli · in partita: le azioni qui sotto</td></tr>`:`<tr><td><span class="pge">✚</span> Croce direzionale</td><td colspan="2" class="mu">Muovi l'eroe · nei menu: scegli</td></tr>`)
    +grpRows(PADA,a=>{const cap=PAD.cap&&PAD.cap.id===a.id;return`<td>${cap?'<span class="pgw">Premi un pulsante… (Esc annulla)</span>':padBadge(padOf(a.id))}</td><td><button class="pgc" onclick="padStartCap('${a.id}')" ${g?'':'disabled'}>Cambia</button></td>`})
    +`</tbody></table><p class="mu">Premi «Cambia» e poi il pulsante che vuoi sul controller. Se era già di un'altra azione, le due si scambiano. I pulsanti si illuminano qui quando li premi: è un modo facile per provarli.</p>`;
  h+=rg('dz','Zona morta delle levette (quanto spingere prima che si muova)',.05,.6,.05)+rg('sens','Velocità della telecamera',.3,2.5,.1)+ck('inv','Inverti la telecamera in su e in giù')+ck('swap','Scambia le levette (muoviti con la destra)')+ck('vib','Vibrazione quando vieni colpito')+ck('hint','Avviso quando colleghi un controller')
    +`<div class="row"><label>Torna ai pulsanti di partenza${g?' per questo controller':''}</label><button onclick="padResetProf()">Ripristina il controller</button></div>`;
  let out=sGrp('Controller',h);
  // tastiera
  const kb=`<table class="pgt"><tbody>`+grpRows(INKB,a=>{const cap=KBC&&KBC.id===a.id,k=kbOf(a.id),def=k===kbNorm(a.k);
      return`<td>${cap?'<span class="pgw">Premi un tasto… (Esc annulla)</span>':`<kbd class="pgk${def?'':' cus'}">${esc(keyName(k))}</kbd>`}</td><td><button class="pgc" onclick="kbStartCap('${a.id}')">Cambia</button></td>`})
    +`<tr class="pgh"><th colspan="3">Altro</th></tr><tr><td><span class="pge">🎡</span> Mostra o nascondi la ruota</td><td>${RKW?'<span class="pgw">Premi un tasto…</span>':`<kbd class="pgk">${esc(keyName(SET.rk))}</kbd>`}</td><td><button class="pgc" onclick="RKW=1;inpRefresh()">Cambia</button></td></tr>`
    +`<tr><td><span class="pge">⏸️</span> Pausa e chiudi</td><td><kbd class="pgk">Esc</kbd></td><td class="mu">fisso</td></tr>`
    +`</tbody></table><p class="mu">Premi «Cambia» e poi il tasto. Se era già di un'altra azione, le due si scambiano. In dorato i tasti cambiati. Le frecce muovono sempre, Shift fa sempre la schivata. Con WASD spento ci si muove col clic.</p>`
    +`<div class="row"><label>Torna ai tasti di partenza</label><button onclick="kbReset();inpRefresh()">Ripristina la tastiera</button></div>`;
  return out+sGrp('Tastiera',kb)}
// «Ripristina questa sezione» in Comandi rimette anche controller e tastiera come all'inizio
{const rc0=resetCat;resetCat=function(){if(SETC==='ctrl'){INP.kb={};INP.pad={};INP.o={dz:.25,vib:1,inv:0,sens:1,glyph:'auto',swap:0,on:1,hint:1};inpSave();kbBuild()}return rc0.apply(this,arguments)}}
// la classe setp sul body dice al ciclo del controller se illuminare i pulsanti nelle impostazioni
{const os0=openSet;openSet=function(){const r=os0.apply(this,arguments);document.body.classList.toggle('setp',SETC==='ctrl');return r}
 const cs0=closeSet;closeSet=function(){document.body.classList.remove('setp');KBC=null;PAD.cap=null;return cs0.apply(this,arguments)}}

/* ---- aspetto ---- */
{const css=document.createElement('style');css.id='padcss';css.textContent=`
body.pad .gpf{outline:3px solid #ffd84a!important;outline-offset:2px;box-shadow:0 0 0 6px rgba(255,216,74,.28),0 0 18px rgba(255,216,74,.5)!important;position:relative;z-index:1}
body.pad #ruota .gpf{transform:rotate(calc(-1 * var(--a,0deg))) scale(1.15)}
body.pad-quick:not(.hudedit):not(.pad-quick-ruota) #ruota,
body.pad-quick:not(.hudedit):not(.pad-quick-bar) #bar{display:none!important}
body.ig.pad-quick-ruota:not(.touch):not(.batt):not(.edm) #ruota{display:block!important}
body.ig.pad-quick-bar:not(.touch) #bar{display:flex!important}
body.pad-quick-tmn #tmn{align-items:center;padding:0;box-sizing:border-box}
body.pad-quick-tmn .tmb{max-height:calc(100% - 32px);max-width:calc(100% - 32px);box-sizing:border-box;overflow:auto}
.pgst{display:flex;gap:12px;align-items:center;padding:10px 12px;border-radius:10px;background:rgba(255,255,255,.05);border:1px solid rgba(255,255,255,.12);margin:4px 0 10px}
.pgst.on{border-color:rgba(120,220,140,.55);background:rgba(90,190,110,.12)}.pgst b{display:block}.pgst small{opacity:.75;display:block;margin-top:2px;word-break:break-word}
.pgt{width:100%;border-collapse:collapse;margin:6px 0}.pgt td{padding:5px 6px;border-bottom:1px solid rgba(255,255,255,.07);vertical-align:middle}
.pgt td:nth-child(2){text-align:center;white-space:nowrap}.pgt td.mu{opacity:.8;color:inherit;font-size:.92em}.pgt td:nth-child(3){text-align:right;width:1%}
.pgh th{text-align:left;font-size:.82em;letter-spacing:.06em;text-transform:uppercase;opacity:.7;padding:12px 6px 4px}
.pge{display:inline-block;width:1.6em;text-align:center}
.pgb{display:inline-flex;align-items:center;justify-content:center;min-width:30px;height:30px;padding:0 8px;border-radius:15px;font-weight:700;font-size:13px;
 color:#fff;background:var(--pc,#3a4256);border:2px solid rgba(255,255,255,.35);box-shadow:inset 0 -3px 0 rgba(0,0,0,.25);transition:transform .08s,box-shadow .08s}
.pgb.none{opacity:.45;background:transparent;border-style:dashed}.pgb.on{transform:scale(1.18);box-shadow:0 0 0 4px rgba(255,216,74,.55),0 0 14px #ffd84a}
.pgsw{display:inline-flex;gap:12px}.pgs{position:relative;width:58px;height:58px;border-radius:50%;background:radial-gradient(circle,#4a5268,#262b38);border:2px solid rgba(255,255,255,.3);display:inline-block}
.pgs i{position:absolute;left:50%;top:50%;width:14px;height:14px;margin:-7px;border-radius:50%;background:#cfd6e6;transform:translate(var(--x,0),var(--y,0))}
.pgs.on i{background:#ffd84a;box-shadow:0 0 10px #ffd84a}.pgax{font:11px/1.4 monospace;word-break:break-all;margin:-2px 0 8px;color:inherit;opacity:.65}
.pgk{display:inline-block;min-width:28px;padding:3px 8px;border-radius:6px;background:#2a3040;border:1px solid rgba(255,255,255,.3);border-bottom-width:3px;font:600 13px/1.3 inherit;color:#fff}
.pgk.cus{background:#5a4a14;border-color:#ffd84a;color:#ffe9a0}
.pgw{display:inline-block;padding:4px 10px;border-radius:8px;background:rgba(255,216,74,.18);color:#ffe28a;animation:pgw 1s ease-in-out infinite alternate}
@keyframes pgw{to{background:rgba(255,216,74,.38)}}
button.pgc{padding:4px 12px}`;document.head.appendChild(css)}
