/* ================= 7.9: comandi touch per telefoni e tablet =================
   Joystick a sinistra, pulsanti d'azione a destra (colpo, affondo, schiva, pozione, abilità, interagisci),
   menu a griglia al posto della ruota, chat a scomparsa, zoom con due dita.
   Si accendono da soli sugli schermi touch (Impostazioni → Comandi per sceglierlo a mano). */
const TCH={on:0,vis:0,jid:null,jx:0,jy:0,ox:0,oy:0,mag:0,pinch:new Map(),pd:0,menu:0,chat:0,lastIT:null,cdk:''};
const touchDev=()=>matchMedia('(pointer:coarse)').matches||(navigator.maxTouchPoints>0&&matchMedia('(hover:none)').matches);
const touchWanted=()=>SET.tch===1||(SET.tch!==2&&touchDev());
const icoU=n=>ICOS[n]?ICON(n,3).u:edIcoURL(n);
const tvib=ms=>{if(SET.tvib&&navigator.vibrate)try{navigator.vibrate(ms)}catch(e){}};
// direzione del joystick sullo schermo → direzione nel mondo isometrico (una casella è larga 64 e alta 32)
function touchDir(){if(!TCH.on||!TCH.vis||TCH.jid==null||TCH.mag<.18)return null;const wx=TCH.jx+2*TCH.jy,wy=2*TCH.jy-TCH.jx,d=Math.hypot(wx,wy);return d?[wx/d,wy/d]:null}
const _keyDir79=keyDir;keyDir=function(){return touchDir()||_keyDir79()};

function touchBuild(){if($('tc'))return;const el=document.createElement('div');el.id='tc';el.className='noico';
  const B=(id,ic,lab,cls='')=>`<button id="${id}" class="tb ${cls}" aria-label="${lab}"><img src="${ICON(ic,3).u}" alt=""><b>${lab}</b><i class="tcd"></i>${id==='t-pot'?'<span id="t-potn"></span>':''}</button>`;
  el.innerHTML=`<div id="tjz"><div id="tjb"><div id="tjk"></div></div></div>
  ${B('t-area','esplosione','Colpo','big')}${B('t-lunge','pugnale','Affondo')}${B('t-dodge','vortice','Schiva')}${B('t-pot','pozione','Pozione')}
  <div id="tsk"></div>
  <button id="t-use" class="tuse" hidden><img src="${icoU('mano')}" alt=""><b></b><span class="t-use-key" hidden></span></button>
  <button id="t-menu" class="tmenu" aria-label="Menu"><img src="${ICON('zaino',3).u}" alt=""><b>Menu</b></button>
  <div id="tmn" hidden><div class="tmb"></div></div>`;
  document.body.appendChild(el);
  const hold=(id,down,up)=>{const b=$(id);b.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();auInit();b.classList.add('pr');tvib(12);down()});
    const u=()=>{b.classList.remove('pr');if(up)up()};b.addEventListener('pointerup',u);b.addEventListener('pointercancel',u);b.addEventListener('pointerleave',u);b.addEventListener('contextmenu',e=>e.preventDefault())};
  hold('t-area',()=>area(),()=>{if(typeof NAV!=='undefined'&&NAV&&Zk==='mare')navHold(0);if(FSH&&PM==='fish')fishKey(0)});
  hold('t-lunge',()=>lunge());hold('t-dodge',()=>dodge());hold('t-pot',()=>pot());
  hold('t-use',()=>{const e=TCH.lastIT;if(e&&ents.includes(e)){P.path=[];P.tg=null;act(e)}});
  hold('t-menu',()=>touchMenu(!TCH.menu));
  $('tmn').addEventListener('pointerdown',e=>{if(e.target.id==='tmn')touchMenu(0)});
  // joystick: si tocca un punto qualsiasi della zona in basso a sinistra e il joystick parte da lì
  const z=$('tjz');z.addEventListener('pointerdown',e=>{if(TCH.jid!=null)return;e.preventDefault();e.stopPropagation();auInit();z.setPointerCapture(e.pointerId);TCH.jid=e.pointerId;
    const{r,Rv}=touchGeo(),cl2=(v,a,b)=>a>b?(a+b)/2:clamp(v,a,b);TCH.ox=cl2(e.clientX,r.left+Rv,r.right-Rv);TCH.oy=cl2(e.clientY,r.top+Rv,r.bottom-Rv);TCH.jx=TCH.jy=TCH.mag=0;P.path=[];P.tg=null;touchStick(e);z.classList.add('on')});
  z.addEventListener('pointermove',e=>{if(e.pointerId===TCH.jid)touchStick(e)});
  const end=e=>{if(e.pointerId===TCH.jid)touchStopStick()};
  z.addEventListener('pointerup',end);z.addEventListener('pointercancel',end);
  // chat: si apre dal menu e si richiude dopo l'invio
  $('ch').addEventListener('blur',()=>{if(TCH.on)setTimeout(()=>{if(document.activeElement!==$('ch'))touchChat(0)},150)})}
// grandezza automatica: telefoni piccoli, telefoni, telefoni grandi e pieghevoli, tablet piccoli e grandi, in verticale o in orizzontale.
// Si guarda il lato corto della finestra (in pixel CSS): sui tablet i pulsanti crescono, ma meno dello schermo, perché il pollice è sempre lo stesso.
function touchDevice(){const W=innerWidth,H=innerHeight,S=Math.min(W,H),L=Math.max(W,H),land=W>H;
  let k,f;if(S<360){k='small';f=Math.max(.78,S/400)}else if(S<480){k='phone';f=Math.min(1.1,S/400)}else if(S<600){k='big';f=1.12}else if(S<900){k='tablet';f=1.15+(S-600)/1300}else{k='tabletxl';f=Math.min(1.45,1.38+(S-900)/2000)}
  // telefono in orizzontale: lo schermo è basso, i pulsanti si stringono un po' (di più sotto i 360 pixel di altezza)
  if(land&&H<500)f*=H<360?.78:.86;
  // schermi molto allungati (21:9 e pieghevoli chiusi) in verticale: un filo più piccoli per lasciare spazio al gioco
  if(!land&&L/S>2.25)f*=.94;
  // mai sotto i 40 pixel per i pulsanti piccoli: sotto quella misura il dito sbaglia
  f=Math.max(f,.72);
  return{k,f:Math.round(f*100)/100,land,S,L}}
const TDEVN={small:'telefono piccolo',phone:'telefono',big:'telefono grande o pieghevole',tablet:'tablet',tabletxl:'tablet grande'};
function touchSize(){const d=touchDevice();TCH.dev=d;const auto=SET.tauto!==0?d.f:1,v=auto*(SET.tsz||100)/100;document.documentElement.style.setProperty('--tsz',v.toFixed(3));
  const b=document.body.classList;for(const k in TDEVN)b.toggle('td-'+k,TCH.on&&d.k===k);b.toggle('tland',TCH.on&&d.land);b.toggle('ttab',TCH.on&&(d.k==='tablet'||d.k==='tabletxl'))}
addEventListener('resize',()=>{if(TCH.on){touchSize();if(typeof hudApply==='function')hudApply()}});
addEventListener('orientationchange',()=>setTimeout(()=>{if(TCH.on){touchSize();hudApply()}},250));
// il joystick può essere ingrandito o rimpicciolito dall'editor dell'HUD (scale sulla zona): le misure sullo schermo
// vanno riportate alla scala della zona, altrimenti la levetta non sta sotto il dito
function touchGeo(){const z=$('tjz'),b=$('tjb'),r=z.getBoundingClientRect(),sc=(z.offsetWidth?r.width/z.offsetWidth:1)||1,R=(b.offsetWidth||104)/2;return{r,sc,R,Rv:R*sc}}
function touchStopStick(){TCH.jid=null;TCH.jx=TCH.jy=TCH.mag=0;$('tjz')?.classList.remove('on');touchStick(null)}
function touchStick(e){const b=$('tjb'),k=$('tjk');if(!b)return;
  if(!e){b.style.transform=b.style.left=b.style.top='';k.style.transform='';return}
  const{r,sc,R,Rv}=touchGeo();let dx=e.clientX-TCH.ox,dy=e.clientY-TCH.oy;const d=Math.hypot(dx,dy);if(d>Rv){dx*=Rv/d;dy*=Rv/d}
  TCH.jx=dx/Rv;TCH.jy=dy/Rv;TCH.mag=Math.min(1,d/Rv);
  b.style.left=b.style.top='0';b.style.transform=`translate(${(TCH.ox-r.left)/sc-R}px,${(TCH.oy-r.top)/sc-R}px)`;k.style.transform=`translate(${dx/sc}px,${dy/sc}px)`}

// menu a griglia (le stesse voci della ruota, più la chat e l'aspetto dell'eroe)
const TMENU=[['zaino','Zaino',()=>tog('inv')],['pergamena','Missioni',()=>tog('q')],['libro','Diario',()=>tog('dia')],['mappa','Mappa',()=>openMap()],
  ['pennello','Aspetto',()=>openLook()],['trofeo','Classifica',()=>tog('lb')],['gente','Giocatori',()=>tog('who')],['speech','Chat',()=>touchChat(1)],['ingranaggio','Opzioni',()=>openSet()]];
function touchMenu(on,pad=false){TCH.menu=on?1:0;const m=$('tmn');if(!m)return;if(on){const b=m.querySelector('.tmb');
    const L=[...TMENU];
    if(typeof twOn==='function'&&twOn())L.push(['pergamena','Tomorrow',twRapido]);
    if(pad&&typeof a3Ph==='function'&&a3Ph())L.push(['frammento','Phobes',()=>a3PhobesUsa()]);
    b.innerHTML=L.map(([ic,n],i)=>`<button data-i="${i}"><img src="${icoU(ic)}" alt=""><b>${n}</b></button>`).join('');
    b.querySelectorAll('button').forEach(x=>x.onclick=ev=>{ev.stopPropagation();touchMenu(0);L[+x.dataset.i][2]()})}
  m.hidden=!on;document.body.classList.toggle('tmenu-on',!!on)}
function touchChat(on){TCH.chat=on?1:0;document.body.classList.toggle('tchat',!!on);if(on){const c=$('ch');c.focus();$('cl').classList.add('on')}}

// abilità sbloccate: un pulsante ciascuna, con la ricarica
function touchSkills(){const el=$('tsk');if(!el||!P||!P.skl)return;const L=SKL.filter(s=>P.skl[s.id]);P.skc=P.skc||{};
  if(typeof a3Ph==='function'&&a3Ph())L.push({id:'phobes',n:'Phobes',cd:A3PHCD});
  const sig=L.map(s=>s.id).join();if(el.dataset.sig!==sig){el.dataset.sig=sig;el.innerHTML=L.map((s,i)=>`<button class="tb sm" data-s="${i}" data-pad-skill="${s.id==='phobes'?'menu':'sk'+(SKL.indexOf(s)+1)}" aria-label="${esc(s.n)}">${s.id==='phobes'?'<span class="tphi" aria-hidden="true">💠</span>':`<img src="${ICON('stella',3).u}" alt="">`}<b>${esc(s.n.split(' ')[0])}</b><i class="tcd"></i></button>`).join('');
    el.querySelectorAll('button').forEach(b=>b.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();tvib(12);const s=L[+b.dataset.s];if(s.id==='phobes')a3PhobesUsa();else useSkill(SKL.indexOf(s))}))}
  el.querySelectorAll('button').forEach(b=>{const s=L[+b.dataset.s],v=Math.max(0,(P.skc[s.id]||0)-t);touchCd(b,v,s.cd)})}
function touchCd(b,v,m){const p=v>0?Math.min(100,v/m*100):0,lab=v>0?(v>=1?Math.ceil(v)+'':v.toFixed(1)):'';const key=Math.round(p)+lab;if(b._k===key)return;b._k=key;b.style.setProperty('--cd',p+'%');b.querySelector('.tcd').textContent=lab;b.classList.toggle('cool',v>0)}

// cosa dice il pulsante «usa» in base a quello che hai vicino
const TUSE={npc:['Parla','gente'],po:['Entra','vortice'],ch:['Apri','forziere'],dr:['Raccogli','mano'],shard:['Prendi','frammento'],lore:['Leggi','pagina'],board:['Leggi','pergamena'],res:['Raccogli','mano'],fs:['Pesca','fish'],stash:['Baule','forziere'],letto:['Dormi','luna'],c100:['Prendi','oro'],reliq:['Prendi','frammento'],shard7:['Prendi','frammento']};
function touchTick(){if(!TCH.on)return;const hide=!started||PM||document.body.classList.contains('dlgo')||document.body.classList.contains('tour')||document.body.classList.contains('abin')||document.body.classList.contains('batt')||document.body.classList.contains('edcine')||document.body.classList.contains('edm')
    ||(typeof CN!=='undefined'&&CN)||(typeof INTRO!=='undefined'&&INTRO)||(typeof DREAM!=='undefined'&&DREAM)||($('mappa')&&$('mappa').style.display==='flex')||$('set').style.display==='block'||$('look').style.display==='block';
  const vis=hide?0:1;if(vis!==TCH.vis){TCH.vis=vis;document.body.classList.toggle('tcoff',!vis);if(!vis){touchStopStick();if(TCH.menu)touchMenu(0)}}
  if(!vis)return;
  for(const[id,f,m]of CDB){const b=$('t'+id.slice(1));if(b)touchCd(b,Math.max(0,f()||0),m())}
  const pn2=$('t-potn');if(pn2&&pn2.textContent!==String(P.pot))pn2.textContent=P.pot;$('t-pot').classList.toggle('dis',P.pot<=0);
  touchSkills();
  const u=$('t-use'),e=typeof IT!=='undefined'?IT:null;if(e!==TCH.lastIT){TCH.lastIT=e;if(!e)u.hidden=true;else{const d=TUSE[e.k]||['Usa','mano'];u.hidden=false;u.querySelector('img').src=icoU(d[1]);
      u.querySelector('b').textContent=d[0]+(e.n&&e.k!=='dr'?' · '+String(e.n).split(' · ')[0].slice(0,22):'')}}
  const cap=u.querySelector('.t-use-key'),k=e?padInteractionHint():'';
  if(cap.textContent!==k)cap.textContent=k;cap.hidden=!k}
setInterval(touchTick,100);

// zoom con due dita sulla mappa del gioco
(function(){const pts=TCH.pinch;let d0=0,s0=1;
  cv.addEventListener('pointerdown',e=>{if(!TCH.on||e.pointerType!=='touch')return;pts.set(e.pointerId,[e.clientX,e.clientY]);if(pts.size===2){const[a,b]=[...pts.values()];d0=Math.hypot(a[0]-b[0],a[1]-b[1]);s0=SZ;P.path=[];P.tg=null}},true);
  cv.addEventListener('pointermove',e=>{if(!pts.has(e.pointerId))return;pts.set(e.pointerId,[e.clientX,e.clientY]);if(pts.size===2&&d0>10){const[a,b]=[...pts.values()];SZ=clamp(s0*Math.hypot(a[0]-b[0],a[1]-b[1])/d0,.55,1.9)}});
  const up=e=>{pts.delete(e.pointerId);if(pts.size<2)d0=0};addEventListener('pointerup',up);addEventListener('pointercancel',up)})();
// tocco sulla minimappa: apre la mappa grande
(function(){const m=$('mm');if(m)m.addEventListener('click',()=>{if(TCH.on&&started)openMap()})})();

// i comandi touch si spostano e si ridimensionano con l'editor dell'HUD, uno per uno
HUDE.push(['tjz','Joystick'],['t-area','Colpo'],['t-lunge','Affondo'],['t-dodge','Schiva'],['t-pot','Pozione'],['t-use','Pulsante «usa»'],['tsk','Abilità'],['t-menu','Menu']);
const _hudApply80=hudApply;hudApply=function(){document.body.classList.toggle('tchwd',!(SET[HK()]&&SET[HK()].chw));_hudApply80()};
function touchApply(){const on=touchWanted()?1:0;TCH.on=on;document.body.classList.toggle('touch',!!on);document.body.classList.toggle('tlh',!!(on&&SET.tlh));
  touchSize();if(on)touchBuild();else{touchMenu(0);touchChat(0)}TCH.vis=-1;
  if(typeof wheelApply==='function')wheelApply()}
const _applySet79=applySet;applySet=function(k){_applySet79(k);if(!k||/^t(ch|sz|lh|vib|auto)$/.test(k))touchApply()};
const _wheelApply79=wheelApply;wheelApply=function(){_wheelApply79();if(TCH.on){const r=$('ruota'),b=$('bar');if(r)r.style.display='none';if(b)b.style.display='none'}};
matchMedia('(pointer:coarse)').addEventListener?.('change',()=>touchApply());
hudApply();touchApply();
// l'ultima tappa del giro della città spiega i comandi touch invece dei tasti
(function(){const s=TOURS&&TOURS.find(x=>x.ti==='Pronto a partire');if(s){const k=s.tx;Object.defineProperty(s,'tx',{get:()=>TCH.on?'Menu: zaino, missioni, diario, mappa, chat e opzioni. Il joystick in basso a sinistra ti muove, i pulsanti a destra combattono. Il primo passo è il castello del Re. Buona avventura!':k})}})();

(function(){const st=document.createElement('style');st.textContent=`
#tc{display:none}body.touch.ig #tc{display:block}body.touch.tcoff #tc{display:none}
body.touch #ruota,body.touch #bar{display:none!important}
${[['move','#tjz'],['atk','#t-area'],['lunge','#t-lunge'],['dodge','#t-dodge'],['pot','#t-pot'],['menu','#t-menu']]
  .concat(['sk1','sk2','sk3','sk4','menu'].map(k=>[k,'#tsk [data-pad-skill="'+k+'"]']))
  .map(([k,sel])=>'body[data-pad-controls~="'+k+'"]:not(.hudedit) '+sel).join(',')}{display:none!important}
#tc{--s:var(--tsz,1);position:fixed;inset:0;pointer-events:none;z-index:6;font:12px Georgia,serif;-webkit-user-select:none;user-select:none;-webkit-touch-callout:none}
#tc button{pointer-events:auto;touch-action:none;-webkit-tap-highlight-color:transparent;margin:0}
#tjz{position:absolute;left:0;bottom:0;width:calc(48vw);max-width:calc(330px * var(--s));height:calc(170px * var(--s) + env(safe-area-inset-bottom,0px));pointer-events:auto;touch-action:none}
#tjb{box-sizing:border-box;position:absolute;left:calc(24px * var(--s));top:calc(100% - 136px * var(--s) - env(safe-area-inset-bottom,0px));width:calc(104px * var(--s));height:calc(104px * var(--s));border-radius:50%;
  background:radial-gradient(circle,#1b2030aa 55%,#1b203066);border:2px solid #f5b94299;box-shadow:0 4px 0 #0007,inset 0 0 18px #0008;opacity:.75;transition:opacity .2s}
#tjz.on #tjb{opacity:1;transition:none}
#tjk{box-sizing:border-box;position:absolute;left:50%;top:50%;width:calc(46px * var(--s));height:calc(46px * var(--s));margin:calc(-23px * var(--s));border-radius:50%;background:radial-gradient(circle at 35% 30%,#ffe3a0,#f5b942 55%,#b8801a);border:2px solid #fff3c4;box-shadow:0 3px 0 #6a4a16,0 4px 10px #0008}
.tb{position:absolute;width:calc(56px * var(--s));height:calc(56px * var(--s));border-radius:50%;padding:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:0;
  background:radial-gradient(circle at 50% 35%,#3b4770,#1b2030);border:2px solid #f5b942bb;color:#fff;box-shadow:0 4px 0 #0009,0 6px 14px #0006}
.tb img{width:calc(26px * var(--s));height:calc(26px * var(--s));image-rendering:pixelated;position:relative;z-index:1}.tb b{font-size:calc(9.5px * var(--s));font-weight:normal;line-height:1;margin-top:1px;position:relative;z-index:1;text-shadow:0 1px 2px #000}
.tb.big{width:calc(84px * var(--s));height:calc(84px * var(--s));background:radial-gradient(circle at 50% 35%,#b8402c,#6a1c14);border-color:#ffd27a}.tb.big img{width:calc(38px * var(--s));height:calc(38px * var(--s))}.tb.big b{font-size:calc(11px * var(--s))}
.tb.pr{filter:brightness(1.35);box-shadow:0 1px 0 #0009,inset 0 3px 6px #0008}
.tb::before{content:'';position:absolute;inset:0;border-radius:inherit;background:conic-gradient(#000a var(--cd,0%),transparent 0);z-index:2;pointer-events:none}
.tb .tcd{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;font:bold calc(17px * var(--s)) Georgia,serif;font-style:normal;color:#fff;text-shadow:0 2px 3px #000;z-index:3;pointer-events:none}
.tb.cool img{opacity:.55}.tb.dis{filter:grayscale(1) brightness(.7)}
#t-area{right:calc(20px * var(--s) + env(safe-area-inset-right,0px));bottom:calc(24px * var(--s) + env(safe-area-inset-bottom,0px))}
#t-lunge{right:calc(114px * var(--s) + env(safe-area-inset-right,0px));bottom:calc(22px * var(--s) + env(safe-area-inset-bottom,0px))}
#t-dodge{right:calc(106px * var(--s) + env(safe-area-inset-right,0px));bottom:calc(86px * var(--s) + env(safe-area-inset-bottom,0px))}
#t-pot{right:calc(44px * var(--s) + env(safe-area-inset-right,0px));bottom:calc(118px * var(--s) + env(safe-area-inset-bottom,0px))}
#t-potn{position:absolute;right:-6px;top:-6px;min-width:18px;padding:0 5px;border-radius:9px;background:#e8484f;color:#fff;font:bold 11px Georgia,serif;font-style:normal;text-align:center;line-height:18px;box-shadow:0 2px 0 #0008;z-index:4}
#tsk{position:absolute;right:calc(14px + env(safe-area-inset-right,0px));bottom:calc(200px * var(--s) + env(safe-area-inset-bottom,0px));display:flex;flex-direction:column;gap:6px;align-items:flex-end}
#tsk .tb{position:relative;width:calc(48px * var(--s));height:calc(48px * var(--s));background:radial-gradient(circle at 50% 35%,#5a3a8a,#24163c);border-color:#c8a8ff}
#tsk .tphi{font-size:calc(21px * var(--s));line-height:1;position:relative;z-index:1}
.tuse{position:absolute;right:calc(14px + env(safe-area-inset-right,0px));bottom:calc(196px * var(--s) + env(safe-area-inset-bottom,0px));max-width:min(62vw,300px);display:flex;align-items:center;gap:6px;padding:6px 14px 6px 8px;border-radius:24px;
  background:linear-gradient(180deg,#4cd07a,#2a8a4a);border:2px solid #c8ffd8;color:#fff;font:bold calc(14px * var(--s)) Georgia,serif;box-shadow:0 4px 0 #0f4a24,0 8px 16px #0007;animation:tuse .25s ease-out}
.tuse img{width:calc(24px * var(--s));height:calc(24px * var(--s));image-rendering:pixelated;flex-shrink:0}.tuse b{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;text-shadow:0 1px 2px #0008}
.t-use-key{flex:none;padding:2px 6px;border:1px solid #c8ffd8;border-radius:6px;background:#0f4a24;font-size:calc(11px * var(--s));white-space:nowrap}
.tuse[hidden]{display:none}@keyframes tuse{from{transform:scale(.7);opacity:0}}
body.touch #tsk:not(:empty)~.tuse{right:calc(78px * var(--s) + env(safe-area-inset-right,0px))}
.tmenu{position:absolute;left:50%;bottom:calc(14px + env(safe-area-inset-bottom,0px));transform:translateX(-50%);width:calc(58px * var(--s));height:calc(58px * var(--s));border-radius:14px;padding:0;display:flex;flex-direction:column;align-items:center;justify-content:center;
  background:linear-gradient(180deg,#86603b,#5e3f25 60%,#4a301b);border:2px solid #f5b942;color:#ffd27a;box-shadow:0 4px 0 #2e1d10,0 6px 14px #0007}
.tmenu img{width:calc(28px * var(--s));height:calc(28px * var(--s));image-rendering:pixelated}.tmenu b{font-size:calc(10px * var(--s));font-weight:normal}
#tmn{position:fixed;inset:0;background:#05070fa6;pointer-events:auto;display:flex;align-items:flex-end;justify-content:center;padding-bottom:calc(84px * var(--s) + env(safe-area-inset-bottom,0px));z-index:7}#tmn[hidden]{display:none}
.tmb{display:grid;grid-template-columns:repeat(3,1fr);gap:calc(8px * var(--s));width:min(calc(340px * var(--s)),92vw);padding:12px;background:var(--pn);border:2px solid var(--ac);border-radius:6px;box-shadow:0 0 0 3px #4a301b,0 8px 0 3px #2e1d10,0 18px 40px #000b;animation:tmn .2s ease-out}
.tmb button{display:flex;flex-direction:column;align-items:center;gap:4px;padding:10px 4px;margin:0;border-radius:4px;color:#fff;box-shadow:0 3px 0 #0009}.tmb img{width:32px;height:32px;image-rendering:pixelated}.tmb b{font-weight:normal;font-size:13px}
@keyframes tmn{from{transform:translateY(30px);opacity:0}}
body.touch #ch{display:none}body.touch.tchat #ch{display:block}
body.touch.tchwd #chw{left:calc(10px + env(safe-area-inset-left,0px))!important;top:auto!important;right:auto!important;bottom:calc(178px * var(--tsz,1) + env(safe-area-inset-bottom,0px))!important;width:min(62vw,280px)!important;transform:none!important}
body.touch #cl{max-height:84px;font-size:11px}
body.touch.tchwd.tchat #chw{bottom:calc(50vh)!important;z-index:8}
body.touch.tlh #tjz{left:auto;right:0}body.touch.tlh #tjb{left:auto;right:calc(24px * var(--s))}
body.touch.tlh #t-area{right:auto;left:calc(20px * var(--s) + env(safe-area-inset-left,0px))}body.touch.tlh #t-lunge{right:auto;left:calc(114px * var(--s) + env(safe-area-inset-left,0px))}
body.touch.tlh #t-dodge{right:auto;left:calc(106px * var(--s) + env(safe-area-inset-left,0px))}body.touch.tlh #t-pot{right:auto;left:calc(44px * var(--s) + env(safe-area-inset-left,0px))}
body.touch.tlh #tsk,body.touch.tlh .tuse{right:auto;left:calc(14px + env(safe-area-inset-left,0px))}body.touch.tlh #tsk{align-items:flex-start}body.touch.tlh #tsk:not(:empty)~.tuse{right:auto;left:calc(78px * var(--s))}
body.touch.tlh.tchwd #chw{left:auto!important;right:calc(10px + env(safe-area-inset-right,0px))!important}
@media (orientation:landscape) and (max-height:500px){body.touch.tchwd #chw{bottom:calc(8px + env(safe-area-inset-bottom,0px))!important;left:calc(150px * var(--tsz,1))!important;width:min(34vw,260px)!important}
  body.touch #cl{max-height:64px}#tjz{height:calc(150px * var(--s))}}
body.touch kbd{display:none}
body.tland #tsk{flex-direction:row-reverse;bottom:calc(22px * var(--s) + env(safe-area-inset-bottom,0px));right:calc(182px * var(--s) + env(safe-area-inset-right,0px));align-items:flex-end}body.tland.tlh #tsk{right:auto;left:calc(182px * var(--s) + env(safe-area-inset-left,0px));flex-direction:row}
body.tland #tsk:not(:empty)~.tuse{right:calc(14px + env(safe-area-inset-right,0px))}body.tland.tlh #tsk:not(:empty)~.tuse{left:calc(14px + env(safe-area-inset-left,0px));right:auto}
.tmb button{padding:calc(10px * var(--s)) 4px}.tmb img{width:calc(32px * var(--s));height:calc(32px * var(--s))}.tmb b{font-size:calc(13px * var(--s))}
body.ttab.tchwd #chw{width:min(44vw,380px)!important}body.ttab #cl{max-height:140px;font-size:13px}
body.td-small #cl{max-height:60px}body.td-small .tuse{max-width:70vw}
body.hudedit.touch #tc,body.hudedit.touch.tcoff #tc{display:block}body.hudedit #t-use[hidden]{display:flex}body.hudedit #tsk:empty{width:calc(48px * var(--s));height:calc(48px * var(--s));border:2px dashed #c8a8ff;border-radius:50%}
body.hudedit #tsk:empty::after{content:'Abilità';display:flex;height:100%;align-items:center;justify-content:center;font-size:9px;color:#e0d0ff}
body.hudedit #tjb{opacity:1}body.hudedit #cl{display:block;min-height:40px;background:#0007}body.hudedit #cl:empty::before{content:'Chat';color:#aab;font-style:italic}body.hudedit #t-use b:empty::after{content:'Parla · Apri · Raccogli'}
@media (orientation:portrait),(max-width:560px){.tmenu{left:calc(10px + env(safe-area-inset-left,0px));bottom:auto;top:calc(108px + env(safe-area-inset-top,0px));transform:none;width:calc(48px * var(--s));height:calc(48px * var(--s));border-radius:10px}.tmenu img{width:calc(24px * var(--s));height:calc(24px * var(--s))}
  #tmn{align-items:flex-start;padding:calc(164px + env(safe-area-inset-top,0px)) 0 0}body.touch.tlh .tmenu{left:auto;right:calc(10px + env(safe-area-inset-right,0px))}}
body.touch #devfab{bottom:auto;right:auto;top:calc(108px + env(safe-area-inset-top,0px));left:calc(70px * var(--tsz,1))}
@media (orientation:landscape) and (min-width:561px){body.touch #devfab{top:auto;left:auto;right:10px;bottom:auto;top:calc(8px + env(safe-area-inset-top,0px));right:calc(50% - 300px)}}
@media (prefers-reduced-motion:reduce){.tuse,.tmb{animation:none}}
`;document.head.appendChild(st)})();
