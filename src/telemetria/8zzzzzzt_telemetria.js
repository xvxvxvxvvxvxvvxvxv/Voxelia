/* ================= 8.16: TELEMETRIA CON GLITCHLESS (agganci al gioco) =================
   L'avvio è in 1b_telemetria.js. Qui il gioco racconta a Glitchless cosa succede, sempre attraverso GL.call (che non può
   rompere niente) e con parole del gioco, mai dati del giocatore:
   - proprietà della sessione: modalità, difficoltà, vista (2D/3D/VR), lingua, preimpostazione grafica, in rete o da soli,
     browser o client desktop, tocco o tastiera;
   - zona (setZone): la mappa dove si è, senza il piano dei dungeon e senza le coordinate di Tomorrow;
   - ogni dungeon è un «livello»: levelStart all'ingresso, levelComplete quando cade il suo boss, levelFail se si muore
     dentro, levelAbandon se si esce prima; i piani e i boss sconfitti come eventi;
   - morti (con una causa corta), nemici sconfitti (contati, non uno per uno), avanzamento della storia, livelli dell'eroe;
   - in rete: il ping misurato dal server, le disconnessioni e le riconnessioni, la stanza (cifrata dall'SDK) come partita;
   - indicatori per ogni fotogramma (entità, nemici, particelle, giocatori vicini), che Glitchless mette accanto agli scatti.
   Quasi tutto si legge con un controllo ogni mezzo secondo invece di toccare le funzioni del gioco: le funzioni avvolte sono
   solo quelle che segnano un momento preciso (die, kill, bossDown, dungeonClear, netMsg, setv). */
(()=>{if(!GL.on)return;
  const DIFF=['easy','normal','hard','nightmare'];
  const has=n=>typeof window[n]==='function';
  const mode=()=>!started?'menu':MODE==='dim'?'voxeliaverse':MODE==='ed'?'studio':typeof owOn==='function'&&owOn()?'tomorrow':'story';
  const diff=()=>{const i=typeof DFS!=='undefined'&&DF?DFS.indexOf(DF):-1;return DIFF[i]||'other'};
  const view=()=>typeof XR!=='undefined'&&XR.s?'vr':typeof D3!=='undefined'&&D3.act?'3d':'2d';
  // la zona senza il piano del dungeon (cripta@2 → cripta) e senza le coordinate del mondo di Tomorrow (tw:3,-1 → tomorrow)
  const zone=k=>{k=String(k||'');if(!k)return null;if(/^tw:/.test(k))return'tomorrow';return k.split('@')[0].split(':')[0].slice(0,40)};
  const band=n=>{n=n|0;return n<10?'1-9':n<20?'10-19':n<30?'20-29':n<40?'30-39':n<50?'40-49':'50+'};
  const lvl=()=>P&&P.lv|0;

  /* ---- proprietà della sessione ---- */
  let lastProps='';
  function props(){const p={mode:mode(),view:view(),lang:String(SET.lang||'it'),quality:['low','medium','high','ultra'][SET.q|0]||'custom',
      online:!!(NET.ok&&NET.code),client:window.__vxCover?'desktop':'browser',input:typeof TOUCH!=='undefined'&&TOUCH?'touch':'keyboard'};
    if(started)p.difficulty=diff();
    const s=JSON.stringify(p);if(s!==lastProps){lastProps=s;GL.call('setProperties',p)}}

  /* ---- dungeon come livelli ---- */
  let dg=null,dgDone=null;   // il dungeon in corso {id, at, fl}, finché non finisce; quello appena finito, finché non se ne esce
  const dgStart=id=>{dg={id,at:performance.now(),fl:0};GL.call('levelStart',id,{difficulty:diff(),cycle:Math.min(9,(ZZ&&ZZ.run|0)+1),hero_level:band(lvl()),online:!!NET.ok})};
  const dgSecs=()=>dg?Math.round((performance.now()-dg.at)/1000):0;

  /* ---- il controllo ogni mezzo secondo ---- */
  let was={started:0,zk:null,st:null,lv:null,net:false,lost:false,code:null};
  function poll(){try{
    if(started&&!was.started)GL.call('track','play',{mode:mode(),difficulty:diff(),hero_level:band(lvl())});
    if(!started&&was.started){if(dg){GL.call('levelAbandon',dg.id);dg=null}GL.call('setZone',null);was.zk=null}
    was.started=started;
    props();
    if(!started||!P)return;
    if(Zk!==was.zk){was.zk=Zk;GL.call('setZone',zone(Zk));
      const id=ZZ&&ZZ.dg||null;
      if(dg&&dg.id!==id){GL.call('levelAbandon',dg.id);dg=null}
      // fuori dal dungeon non si è più in un «livello»: Glitchless non ha una chiamata per dirlo e continuerebbe a segnare
      // i fotogrammi della città con il dungeon appena finito (la finestra del dungeon si è già chiusa con setZone)
      if(!id&&!dg)try{const g=GL.inst;if(g&&!g.levelOpen)g.level=null}catch(e){}
      if(!id)dgDone=null;
      if(id&&!dg&&id!==dgDone)dgStart(id);
      if(id&&dg){const fl=+String(Zk).split('@')[1]||1;if(fl!==dg.fl){dg.fl=fl;GL.call('track','dungeon_floor',{dungeon:id,floor:fl})}}}
    if(MODE==='story'&&P.st!==was.st){if(was.st!=null&&P.st!=null)GL.call('track','story_step',{step:P.st|0});was.st=P.st}
    if(lvl()!==was.lv){if(was.lv&&lvl()>was.lv)GL.call('track','level_up',{level:lvl(),mode:mode()});was.lv=lvl()}
    // rete: la stanza come «partita» (l'SDK cifra il codice prima di mandarlo), cadute e ritorni della connessione
    const on=!!(NET.ok&&NET.code);
    // (Glitchless vuole 8-64 caratteri semplici: il codice scelto dai giocatori passa prima dall'hash del gioco, uguale per tutti)
    if(on&&NET.code!==was.code){was.code=NET.code;GL.call('setGroup','match','room-'+hs(NET.code).toString(36))}
    if(!NET.code&&was.code){was.code=null;GL.call('setGroup','match',null)}
    if(was.net&&!on&&NET.code&&NET.st==='riconnessione…'&&!was.lost){was.lost=true;GL.call('disconnect',{reason:'connection_lost'})}
    if(on&&was.lost){was.lost=false;GL.call('reconnect')}
    was.net=on}catch(e){}}
  setInterval(poll,500);

  /* ---- indicatori per fotogramma: quante cose ci sono adesso ---- */
  let fr=0,en=0;
  function ctx(){requestAnimationFrame(ctx);if(!started||!Array.isArray(ents))return;
    if(++fr%10===0){en=0;for(const e of ents)if(e.k==='en')en++}
    GL.call('setContext',{entities:ents.length,enemies:en,particles:(parts?parts.length:0)+(fx?fx.length:0),players:NET.list?NET.list.length:0,view3d:view()==='3d'?1:0})}
  requestAnimationFrame(ctx);

  /* ---- i momenti precisi ---- */
  if(has('die')){const _die=die;die=function(){try{
      let cause='other';const near=r=>ents.some(e=>e.k==='en'&&(r<0?e.boss:1)&&Math.hypot(e.px-P.px,e.py-P.py)<Math.abs(r));
      if(near(-12))cause='boss';else if(near(6))cause='enemy';else if(NAV)cause='sea';
      GL.call('death',{x:P.px,y:P.py,z:0,cause});
      if(dg){GL.call('levelFail',dg.id,{cause});dg=null}dgDone=null;
      if(DF&&DF.pm)GL.call('track','run_end',{mode:mode(),difficulty:diff(),won:false,hero_level:band(lvl())})}catch(e){}
    return _die.apply(this,arguments)}}
  if(has('kill')){const _kill=kill;kill=function(e){try{if(e&&e.k==='en'&&ents.includes(e))GL.call('count','kill',{kind:e.boss?'boss':'enemy',mode:mode()})}catch(x){}
    return _kill.apply(this,arguments)}}
  if(has('bossDown')){const _bd=bossDown;bossDown=function(e){try{GL.call('track','boss_down',{boss:String(e&&e.n||'?').slice(0,40),dungeon:ZZ&&ZZ.dg||'',difficulty:diff()})}catch(x){}
    return _bd.apply(this,arguments)}}
  if(has('dungeonClear')){const _dc=dungeonClear;dungeonClear=function(e){try{const id=ZZ&&ZZ.dg;
      if(id){if(!dg||dg.id!==id)dgStart(id);GL.call('levelComplete',id,{durationS:dgSecs()});dg=null;dgDone=id;
        if(DG[id]&&DG[id].fin)GL.call('track','story_complete',{difficulty:diff(),hero_level:band(lvl())})}}catch(x){}
    return _dc.apply(this,arguments)}}
  if(has('netMsg')){const _nm=netMsg;netMsg=function(m){try{
      if(m&&m.t==='pi'&&m.me>=0)GL.call('netSample',{rtt_ms:+m.me,transport:'websocket'});
      if(m&&m.t==='kick'){GL.call('disconnect',{reason:'kicked'});was.lost=false}}catch(x){}
    return _nm.apply(this,arguments)}}
  // l'interruttore nelle impostazioni
  if(has('setv')){const _sv=setv;setv=function(k,v){const r=_sv.apply(this,arguments);if(k==='glx')GL.call('setEnabled',!!v);return r}}

  /* ---- strumenti per gli agenti (WebMCP), attivi solo con ?gldev=1 ---- */
  if(GL.dev){
    GL.call('registerTool','voxelia_get_state','Voxelia: modalità, zona, dungeon, eroe (livello, vita, posizione), nemici, particelle, vista e rete',{type:'object',properties:{}},()=>({
      mode:mode(),started:!!started,zone:Zk||null,dungeon:ZZ&&ZZ.dg||null,difficulty:started?diff():null,view:view(),
      hero:P?{level:lvl(),hp:P.hp,max_hp:P.mx,x:P.px,y:P.py}:null,entities:Array.isArray(ents)?ents.length:0,
      enemies:Array.isArray(ents)?ents.filter(e=>e.k==='en').length:0,particles:(parts?parts.length:0)+(fx?fx.length:0),online:!!NET.ok,ping:NET.ping||null}));
    GL.call('registerTool','voxelia_start','Voxelia: avvia una partita nuova. mode: story (Modalità Storia) o tomorrow; difficulty 0-3 (Facile…Incubo)',
      {type:'object',properties:{mode:{type:'string',enum:['story','tomorrow']},difficulty:{type:'number'}}},({mode:m='story',difficulty:d=1}={})=>{
        try{localStorage.setItem('voxelia_intro','1');if(started)toMenu();if(m==='tomorrow')owGo(d|0,null);else begin(d|0,null);return 'avviata: '+m}catch(e){return 'errore: '+e.message}});
    GL.call('registerTool','voxelia_load_zone','Voxelia: porta l\'eroe in una zona (town, forest, cripta@1…; i dungeon sono id@piano)',
      {type:'object',properties:{zone:{type:'string'}},required:['zone']},({zone:z})=>{try{if(!started)return 'prima avvia una partita';load(String(z),Zk||'town');return 'zona: '+Zk}catch(e){return 'errore: '+e.message}});
    GL.call('registerTool','voxelia_set_view','Voxelia: vista classica 2D o vera 3D',{type:'object',properties:{view:{type:'string',enum:['2d','3d']}},required:['view']},
      ({view:v})=>{try{d3Toggle(v==='3d');return 'vista: '+view()}catch(e){return 'errore: '+e.message}});
  }
})();
