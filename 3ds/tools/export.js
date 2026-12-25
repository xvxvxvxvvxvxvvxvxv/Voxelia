// Esporta dalla versione browser di Voxelia (voxelia.html) i dati per la 3DS:
// geometria voxel di ogni zona (le chiamate box/rbox del renderer originale), collisioni, luci, entità,
// modelli animati di nemici e personaggi, l'eroe componibile e le tabelle del gioco.
// Uso: VOXELIA_HTML=../voxelia.html node export.js ../romfs
const {ev}=require('./headless.js');const fs=require('fs'),path=require('path');
const OUT=process.argv[2]||'romfs';fs.mkdirSync(OUT,{recursive:true});
const JS=`(${function(){
  const cols={};
  const col=c=>{if(cols[c]!=null)return cols[c];let r=0,g2=0,b=0;c=String(c||'#888');
    if(c[0]==='#'){if(c.length===4){r=parseInt(c[1]+c[1],16);g2=parseInt(c[2]+c[2],16);b=parseInt(c[3]+c[3],16)}else{r=parseInt(c.slice(1,3),16);g2=parseInt(c.slice(3,5),16);b=parseInt(c.slice(5,7),16)}}
    else{const m=c.match(/[\d.]+/g)||[];r=+m[0]||0;g2=+m[1]||0;b=+m[2]||0}
    return cols[c]=((r&255)<<16)|((g2&255)<<8)|(b&255)};
  const WARM=new Set([0xffd27a,0xffe9a8,0xffe08a,0xffcc33,0xfff2a0,0xff8a2a,0xff7a2a,0xffd84a,0xfff6c0,0xffd890,0xff6a1a,0xffb04a]);
  let CUR=null;
  box=function(x,y,z,w,d,h,c,f){if(!CUR)return;if(f===undefined)f=1;if(!(w>0)||!(d>0))return;CUR.push([x,y,z,w,d,Math.max(0,h),col(c),f,g.globalAlpha,0,0,0])};
  rbox=function(x,y,z,w,d,h,c,ca,sa,ox,oy){if(!CUR)return;CUR.push([x,y,z,w,d,Math.max(0,h),col(c),1,g.globalAlpha,1,ox,oy])};
  let LREC=null;nlight=function(x,y,z,r,c,a){if(LREC)LREC.push([x,y,z,r,c,a])};
  const enc=(B,ox,oy,tileOf)=>{const o=[];for(const b of B){let x=b[0],y=b[1];if(b[9]){x=b[0];y=b[1]}else{x-=ox;y-=oy}
    const fl=((b[7]>1.05||WARM.has(b[6]))?1:0)|(b[9]?2:0);
    o.push([Math.round(x*256),Math.round(y*256),Math.round(b[2]*8),Math.round(b[5]*8),Math.round(b[3]*256),Math.round(b[4]*256),b[6],Math.min(255,Math.round(b[7]*100)),Math.round(Math.max(0,Math.min(1,b[8]))*255),fl,tileOf?tileOf(b):0])}return o};
  const MODELS=[],MH={};
  const addModel=(frames,fpd)=>{const k=JSON.stringify(frames);if(MH[k]!=null)return MH[k];MODELS.push({fpd,frames});return MH[k]=MODELS.length-1};
  const DIR=[[0,1],[-1,1],[-1,0],[-1,-1],[0,-1],[1,-1],[1,0],[1,1]];
  const OCCK='rlSsWwFK';
  function capNpc(e){const fr=[];const o={px:e.px,py:e.py,path:e.path,lpx:e.lpx,lpy:e.lpy,nmv:e.nmv,nfd:e.nfd,fc0:e.fc0};
    for(let fc=0;fc<8;fc++)for(let j=0;j<3;j++){t=j?1+j*.21:0;if(j){e.nmv=t;e.nfd=DIR[fc]}else{e.nmv=-9;e.fc0=fc}e.lpx=e.px;e.lpy=e.py;e.path=[];CUR=[];try{ent(e)}catch(err){}fr.push(enc(CUR,e.px,e.py));CUR=null}
    Object.assign(e,o);return addModel(fr,3)}
  function capEn(e){const fr=[];
    for(let fc=0;fc<8;fc++){for(let j=0;j<4;j++){if(j<3){t=10+j*.2094;e.mvT=t;e.atkT=0;e.atkD=null}else{t=20;e.mvT=-9;e.atkT=t-.09;e.atkD=DIR[fc]}
      e.fd=DIR[fc];e.lpx=e.px;e.lpy=e.py;e.al=1;e.cdt=1;e.fl=0;e.enr=0;CUR=[];try{ent(e)}catch(err){}fr.push(enc(CUR,e.px,e.py));CUR=null}}
    return addModel(fr,4)}
  // 3DS 1.5: le cose della storia che la 3DS disegna e usa da sé (con la posizione del browser) non vanno nella geometria fissa
  const XK=['dig','dil48','stalla46','gara46','ani47s','mest47','al48','sig48','torre43','merc46','met46','ani47','pet','rpet','torb54'];
  const STATICK=(k,e)=>!['npc','en','ch','cho','dr','shard','lore','dead','pl','tc','abo','resx','lev','reliq','shard7','figura','mkghost','elara_free','a1gz','kdi','a1tol','a1cu','a1veste','a1sign','vvp','vvm','vvi','vvo','vvpag','a3po','a3mem','xmt','xmg','xmr','xms'].includes(k)&&!XK.includes(k)&&!(e&&e.t==='libro');
  function capZone(k){load(k);const sp=[+P.px.toFixed(2),+P.py.toFixed(2)];let vp=null;if(ZZ.lay)ZZ.lay.forEach((r,y)=>{const x=r.indexOf('V');if(x>=0)vp=[x+.5,y+.5]});t=0;NK=0;DK=0;FC=null;P.px=-999;P.py=-999;P.path=[];P.tg=null;PA=null;PM=0;
    const z=ZZ,n=N,B=[],L=[];LREC=L;
    for(let y=0;y<n;y++)for(let x=0;x<n;x++){CUR=[];try{tile(x,y)}catch(err){}for(const b of enc(CUR,0,0))b[10]=y*n+x,B.push(b)}
    const E2=[];
    for(const e of ents){if(e.tr||e.nav==='en')continue;   // 3DS 1.11: le truppe delle battaglie e la nave pirata le mette la 3DS
      const q={k:e.k,x:+e.px.toFixed(3),y:+e.py.toFixed(3)};if(e.k==='fs'){q.ox=e.ox;q.oy=e.oy}if(e.k==='tav48')q.i=e.i;
      const seal=e.seal;if(seal)e.seal=0;   // la grata la disegna la 3DS, finché le leve non la aprono
      if(STATICK(e.k,e)){CUR=[];try{ent(e)}catch(err){}const tx=Math.max(0,Math.min(n-1,Math.floor(e.px))),ty=Math.max(0,Math.min(n-1,Math.floor(e.py)));for(const b of enc(CUR,0,0))b[10]=ty*n+tx,B.push(b);CUR=null}
      if(e.k==='npc'){q.nid=e.nid;q.n=e.n;q.wd=e.wd?1:0;q.mdl=capNpc(e);if(e.slp)q.slp=1;if(e.ghost)q.ghost=1}
      else if(e.k==='en'){q.t=e.t;if(e.boss)q.boss=1}
      else if(e.k==='po'){q.to=e.to;q.st=e.st;q.n=e.n0||e.n;q.col=e.col;if(seal)q.seal=1,e.seal=seal;if(e.lock)q.lock=e.lock,q.lockMsg=e.lockMsg;}
      else if(e.k==='ch'){if(e.rich)q.rich=1;if(e.hc)q.hc=e.hc}
      else if(e.n)q.n=e.n;
      if(e.sid)q.sid=e.sid;if(e.t&&typeof e.t==='string'&&e.k!=='en')q.t=e.t;if(e.k==='alg'&&e.cantiere)q.cant=1;if(typeof e.li==='number')q.li=e.li;if(e.k==='ins88')q.i=e.i;if(e.look)q.look=e.look;
      if(e.id!=null&&typeof e.id==='string')q.id=e.id;if(e.r!=null&&typeof e.r==='string')q.r=e.r;
      E2.push(q)}
    LREC=null;
    B.sort((a,b)=>a[10]-b[10]);
    const occ=[];for(let y=0;y<n;y++)for(let x=0;x<n;x++){const c=M[y][x];occ.push(c===1&&!(typeof openW==='function'&&openW(x,y))||c===3||(c===6&&OCCK.includes(DEC[y][x]))?1:0)}
    const grid=[];for(let y=0;y<n;y++)for(let x=0;x<n;x++)grid.push(M[y][x]);
    const lights=L.filter(l=>l&&isFinite(l[0])).map(l=>[+l[0].toFixed(2),+l[1].toFixed(2),Math.round(l[2]),Math.round(l[3]),String(l[4]),+(+l[5]).toFixed(2)]);
    const elz=typeof ELTH55!=='undefined'?(ELTH55[z.th]||ELTH55[DG[z.dg]&&DG[z.dg].th]||''):'';
    if(typeof WAR!=='undefined'&&WAR){WAR=null;TRP=[];try{warUI(0)}catch(_){}}
    return{k,elz,N:n,n:z.n,lv:(z.lv0!=null?z.lv0:z.lv)|0,bg:z.bg||'#141820',mus:z.mus||'',int:z.int?1:0,dg:z.dg||'',dn:z.dn||0,boss:z.boss||'',out:SKY[k]?1:0,tc:z.tc||'',sp,vp,grid,occ,boxes:B,lights,ents:E2}}
  // eroe componibile: corpo, corazza, elmo, scudo e arma per tipo, in coordinate locali (senza posa)
  // 3DS 1.9: l'eroe a pezzi (9.0.3: 20 armi, 12 elmi, 11 corazze, 9 scudi): il corpo per ogni corazza ed elmo, poi arma e scudo
  // a parte (con il depth buffer l'ordine non conta). Colori segnaposto: 1 corazza, 2 elmo, 3 arma, 4 scudo.
  function capHero(){const oRC=RC.slice();const MK=['#fe0100','#fe0200','#fe0300','#fe0400','#fe0500'];for(let i=0;i<5;i++)RC[i]=MK[i];
    const H=[];const ty=(w,h,c,s)=>[w<0?'-':EQT.w[w],h<0?'-':EQT.h[h],c<0?'-':EQT.c[c],s<0?'-':EQT.s[s]].join('.');
    const pk=L=>L.map(b=>[b[0],b[1],b[2],b[3],b[4],b[5],col(b[6])]);
    for(let c=-1;c<EQT.c.length;c++)for(let h=-1;h<EQT.h.length;h++){const L=heroL(APM,c<0?-1:0,h<0?-1:1,2,20,-1,0,ty(-1,h,c,-1));H.push(pk(L))}
    for(let w=0;w<EQT.w.length;w++)H.push(pk(wpnL(EQT.w[w],RC[2])));
    for(let s=0;s<EQT.s.length;s++)H.push(pk(shdL(EQT.s[s],RC[3])));
    for(let i=0;i<5;i++)RC[i]=oRC[i];return{H,nc:EQT.c.length+1,nh:EQT.h.length+1,nw:EQT.w.length,ns:EQT.s.length,EQT}}
  // 3DS 1.5: modelli della Storia della 7.57 (cavalli, animali, botteghe), ripresi dalle funzioni di disegno originali
  function capFn(draw,specs){const fr=[];for(let fc=0;fc<8;fc++)for(const sp of specs){CUR=[];try{draw(fc,sp)}catch(err){}fr.push(enc(CUR,12,12));CUR=null}return addModel(fr,specs.length)}
  function capX(){const X={};
    if(typeof cavL==='function'){X.cav={};for(const k of Object.keys(CAVC).concat(['corsiero'])){const C=CAVC[k]||CAVC.baio,col=k==='corsiero'?'#d8b048':C[1],mane=k==='corsiero'?'#fff0b0':C[2];
      X.cav[k]=capFn((fc,sp)=>drawHero(cavL(col,mane,'y',sp>=0,sp),12,12,0,0,fc),[0,2.1,4.2,-1])}}
    if(typeof aniL==='function'){X.ani={};const ST=[['walk',0],['walk',.35],['walk',.7],['idle',0],['sit',0],['sleep',0],['happy',.1],['dig',.2]];
      for(const k of Object.keys(ANI47))X.ani[k]=capFn((fc,sp)=>{const t0=t;t=sp[1]*6.283/12+3;try{drawHero(aniL(k,sp[0],0,sp[1]*3+3),12,12,0,0,fc)}finally{t=t0}},ST)}
    const one=(k,px)=>{const e={k,px:12,py:12,n:''};CUR=[];try{ent(e)}catch(err){}const f=enc(CUR,12,12);CUR=null;return addModel([f],1)};
    X.props={};for(const k of ['stalla46','gara46','ani47s','al48','sig48','mest47','torre43'])X.props[k]=one(k);
    // la Regina Nerea (torna nel palazzo di Thalassa a fine capitolo, 7.48/7.51)
    try{const e=mkNpc('nerea48',7,2);X.nerea=capNpc(e)}catch(err){}
    // il Viandante (scelte, 7.48): figura in 8 direzioni
    try{const e={k:'dil48',px:12,py:12,n:'Il Viandante'};try{e.m=npcModel('viandante',{},e)}catch(_){e.m=hum('#6a5a3a',SKIN,1,[5,'#4a3a2a'])}
      const D=[[0,1],[-1,1],[-1,0],[-1,-1],[0,-1],[1,-1],[1,0],[1,1]],ox=P.px,oy=P.py;
      X.props.dil48=capFn((fc)=>{P.px=12+D[fc][0]*3;P.py=12+D[fc][1]*3;ent(e)},[0]);P.px=ox;P.py=oy}catch(err){}
    // l'elemento di ogni specie (7.55): dal nome o dal colpo; '' se dipende dal tema della zona
    X.el={};if(typeof elOfType==='function')for(const k of Object.keys(E)){const a=elOfType(k,{th:'cave'}),b=elOfType(k,{th:'fire'});X.el[k]=a===b?a:'';X.elh=X.elh||{};X.elh[k]=ELK55[hs(k)%ELK55.length]}
    // 8.12.1: il vero finale e l'Atto II (l'Abominio: il corpo nelle sue fasi e le quattro braccia; i fantasmi; i personaggi che cambiano)
    try{X.abo={};const sv=ents,oO=OCC,t0=t,te=P.te;t=1.3;
      const cap=(arms,ph,cl,te2)=>{ents=arms.map(i=>({k:'en',t:'abo_braccio',ax:ARMS[i][0],ay:ARMS[i][1],fl:0}));OCC=ph?{ph,closed:cl?1e9:0,pools:[]}:null;P.te=te2||1;
        CUR=[];try{aboDraw({k:'abo',px:BX,py:BY})}catch(err){}const f=enc(CUR,BX,BY);CUR=null;return f};
      const none=cap([],1),key=b=>JSON.stringify(b),base=new Set(none.map(key));
      X.abo.b1=addModel([none],1);for(let i=0;i<4;i++){const f=cap([i],1).filter(b=>!base.has(key(b)));X.abo['a'+i]=addModel([f],1)}
      X.abo.b2=addModel([cap([],2)],1);X.abo.b2c=addModel([cap([],2,1)],1);X.abo.b4=addModel([cap([],4)],1);X.abo.b5=addModel([cap([],5)],1);X.abo.b0=addModel([cap([],0,0,2)],1);
      ents=sv;OCC=oO;t=t0;P.te=te}catch(err){console.error('abo',String(err).slice(0,200))}
    try{X.npc88={};const gh=mkNpc('malakar_g',12,12);gh.m=malakarGhostM();gh.ghost=1;X.npc88.malakar_g=capNpc(gh);
      for(const id of ['malakar_re','aldric_p','elara','a1_figlio','teo','carlo','kd_marisol','ciambellano','senzaforma','marcus','tommaso','nino','araldo','moreau','malakar_p','lia','ugo','ugo_app','guardia','guardia2','rosa']){const e=mkNpc(id,12,12);X.npc88[id]=capNpc(e)}
      const v=mkNpc('vael88',12,12);if(typeof vael88M==='function')v.m=vael88M();v.ghost=1;X.npc88.vael88=capNpc(v)}catch(err){console.error('npc88',String(err).slice(0,200))}
    // 3DS 1.10: Natale (10.1): l'albero, i regali, la renna (testa su e giù), il pupazzo di neve, il cappellino
    try{const capL=L=>{CUR=[];try{drawL(L,12,12,0)}catch(err){}const f=enc(CUR,12,12);CUR=null;return f};
      const rn=d=>XRENNA.map((q,i)=>i>=XRENNA.HEAD?[q[0]+d*.006,q[1],q[2]-d,q[3],q[4],q[5],q[6]]:q);
      X.xm={tree:addModel([capL(XTREE)],1),gift:addModel([capL(XGIFT)],1),renna:addModel([capL(rn(0)),capL(rn(3.6))],2),renna2:addModel([capL(rotL(rn(0),1)),capL(rotL(rn(3.6),1))],2),pupazzo:addModel([capL(XPUPAZZO)],1)};
      const ok=[];for(const id in NPCS){if(XNOHAT.has(id)||(typeof ANIMN!=='undefined'&&ANIMN.has(id)))continue;const sp=(typeof NPS!=='undefined'&&NPS[id])||NPCS[id];
        const hf=typeof sp==='string'?(sp.split('|')[3]||'').split(':')[0]:'';if(!(sp&&typeof sp==='object'&&sp.hat)&&(hf===''||hf==='none'))ok.push(id)}X.xmok=ok}catch(err){console.error('xm',String(err).slice(0,200))}
    // 3DS 1.11: la nave pirata della battaglia navale, le truppe e gli accampamenti delle battaglie di Ryan
    try{const sh=mkShip('pirata',0,0,'y');sh.px=12;sh.py=12;const t0=t;t=0;CUR=[];try{ent(sh)}catch(err){}const f=enc(CUR,12,12);CUR=null;t=t0;X.nav={pirata:addModel([f],1),ex:sh.ex,ey:sh.ey}}catch(err){console.error('nav',String(err).slice(0,200))}
    try{X.war={u:{},b:{}};const w0=typeof WAR!=='undefined'?WAR:null;
      const rep=f=>{const fr=[];for(let i=0;i<32;i++)fr.push(f);return addModel(fr,4)};
      const capB=(side,big)=>{CUR=[];try{drawL(warBldL(side,big),12,12,0)}catch(err){}const f=enc(CUR,12,12);CUR=null;return rep(f)};
      const unit=(side,ut)=>{const e={k:'en',t:'tr_'+ut,tr:1,side,ut,px:12,py:12,fl:0,al:1,cdt:1,b:{n:''},m:warModel(side,ut)};return capEn(e)};
      WAR={b:{fac:'banditi'}};X.war.u.aldoria={};for(const ut of UTK)X.war.u.aldoria[ut]=unit(0,ut);X.war.b.aldoria=[capB(0,0),capB(0,1)];
      for(const id in BATS){const B=BATS[id];WAR={b:B};const o={};for(const ut of B.eu)o[ut]=unit(1,ut);if(B.gen)o.gen=unit(1,'gen');X.war.u[B.fac]=o;X.war.b[B.fac]=[capB(1,0),capB(1,1)]}
      WAR=w0}catch(err){console.error('war',String(err).slice(0,200))}
    return X}
  window.__VX={capZone,capEn,capNpc,capHero,capX,MODELS,col};return 1}})()`;
setTimeout(()=>{try{
  ev('try{SET.xmas=0}catch(_){}');ev('begin(1,null)');ev('try{SET.xmas=0;if(typeof xmSyncZone===\'function\')xmSyncZone()}catch(_){}');ev(JS);
  const skip=/^(neo_|pl82_|cuore80|dim_|vecchia_viva|torre\d|cava43|abissi46|vx2|vxr)/;
  const zones=ev('Object.keys(Z)').filter(k=>!skip.test(k));
  const dgs=ev('Object.keys(DG).map(k=>[k,DG[k].fls])');
  const list=[];for(const k of zones)list.push([k,0]);for(const[d,f]of dgs)for(let fl=1;fl<=f;fl++)for(let run=0;run<2;run++)list.push([d+'@'+fl,run]);
  const meta={};let tot=0;
  for(let f=1;f<=6;f++)list.push(['town#f'+f,f]);
  // 3DS 1.10: Aldoria in guerra (f5) e dopo la guerra (f6); le zone dell'Atto III con la guerra in corso
  const VVF='P.vv={fin:1,p:{ciamb:1,pietra:1,thal:1,occhi:1},c:{}}';
  const A3ST={5:VVF+';P.a3={s:3,kc:0,got:[],dead:{}}',6:VVF+';P.a3={s:23,kc:0,got:[],dead:{tommaso:1,aldric:1,ugo:1},fin:1,ph:{g:7,v:0,sh:1}}'};
  for(const[k,run]of list){const d=k.includes('@')?k.split('@')[0]:null;
    const tf=k.startsWith('town#f');
    const a3z=/^a3/.test(k);
    try{if(d)ev(`P.runs[${JSON.stringify(d)}]=${run}`);if(tf)ev(`P.st=${run>=2?5:3};P.te=${run>=3?2:0};P.a88={s:${run>=4?7:0}};${A3ST[run]||''}`);
      if(a3z)ev(`P.st=5;P.te=2;P.a88={s:7};${A3ST[5]}`);
      const z=ev(`__VX.capZone(${JSON.stringify(tf?'town':k)})`);if(tf||a3z)ev('P.st=0;P.te=0;P.a88={s:0};P.vv={};delete P.a3');const name=(tf?'town_f'+run:k+(d?'#'+run:'')).replace(/[@#]/g,'_');
      writeZone(path.join(OUT,'z_'+name+'.bin'),z);delete z.grid;delete z.occ;delete z.boxes;
      fs.writeFileSync(path.join(OUT,'z_'+name+'.json'),JSON.stringify(z));if(!tf)meta[k+(d?'#'+run:'')]={n:z.n,N:z.N};tot++}
    catch(e){console.error('zona',k,run,String(e).slice(0,150))}}
  // nemici
  ev(`load('forest')`);
  const et=ev('Object.keys(E)');const EN={};
  for(const t of et){try{const mdl=ev(`(()=>{const e=mk(${JSON.stringify(t)},12,12);if(e.t==='elara_ombra'&&typeof elaraShade==='function')e.m=elaraShade();return __VX.capEn(e)})()`);EN[t]=mdl}catch(e){console.error('nemico',t,String(e).slice(0,120))}}
  const XM=ev('__VX.capX()');
  const models=ev('__VX.MODELS');writeModels(path.join(OUT,'models.bin'),models);
  const HR=ev('__VX.capHero()');const hero=HR.H;writeHero(path.join(OUT,'hero.bin'),hero);
  const data=ev(`JSON.parse(JSON.stringify({E:Object.fromEntries(Object.entries(E).map(([k,v])=>[k,Object.assign({},v,{m:undefined,kind:v.m&&v.m.kind||''})])),
    NPCS,QT,DG,STORY,RESN:typeof RESN!=='undefined'?RESN:{},SHT,LORE,DGH:typeof DGH!=='undefined'?DGH:{},RC,RN,SL,SN,UQ,LG,LGA,DFS,TH,VILL,VLINES,EQT,
    Z:Object.fromEntries(Object.entries(Z).map(([k,v])=>[k,{n:v.n,N:v.N,lv:v.lv,int:v.int?1:0,out:SKY[k]?1:0}]))}))`);
  for(const t in EN)if(data.E[t])data.E[t].mdl=EN[t];
  // 8.12.1: i testi della verità, dell'Atto II, della Minaccia del Regno e dei filmati
  const XD=ev(`JSON.parse(JSON.stringify((()=>{const F={};for(const k in FILMS){const f=FILMS[k];F[k]={n:f.n,L:(f.L||[]).map(s=>({ti:s.title||'',sub:s.sub||'',who:s.who||'',tx:s.tx||''}))}}
    const cond=q=>{if(!q[3])return'';const s=String(q[3]);if(s.includes('ins'))return'ins';const m=s.match(/b\\[(\\d)\\]/);return m?'b'+m[1]:''};
    const QB={};for(const id in QA88)QB[id]=QA88[id].map(q=>[q[0],q[1],q[2],cond(q)]);
    return{TRU:{SECD,TRUTHT,QA,VNOTES:typeof VNOTES!=='undefined'?VNOTES:[],DLINES,ENDC:ENDC.map(c=>c.tx),ARRC:ARRC.map(c=>c.tx),WELL},
      A88:{INS88,A88T,A88S,A88WHO,QA88:QB,B88,A88P},TH86:{N:THN86,D:THD86},FILMS:F}})()))`);
  Object.assign(data,XD);
  // 3DS 1.9: la Storia della 9.0.3 (Atto I, Tolomino, la Gazzetta, il Ciambellano, il Killer Dragon, Aldoria che cambia, l'armeria)
  const X9=ev(`JSON.parse(JSON.stringify((()=>{try{SET.lang='it'}catch(_){}
    const A1=A1C.map(C=>({id:C.id,ti:C.ti,dg:C.dg,passi:C.passi.map(T=>({t:T.t,who:T.who||'',z:T.z||'',ob:T.ob||'',ti:T.ti||'',tx:T.tx||'',e:T.e||[],n:T.n||0,it:T.it||'',ch:T.ch||0,rq:T.rq||''}))}));
    const LEG=A1LEG.map(L=>({k:L.k,dopo:L.dopo||'',who:L.who}));
    // le battute dei personaggi dalle loro finestre di dialogo (il testo sta in data-t)
    const say=(nid,setup)=>{try{if(setup)setup();const e=mkNpc(nid,5,5);const h=npcHTML(e);const m=h.match(/id="dlgl" data-t="([^"]*)"/);const t=document.createElement('textarea');t.innerHTML=m?m[1]:'';return t.value}catch(x){return ''}};
    const kdo=kdO();const KDC={};for(const s of [0,1,2,3,4,5,6]){kdo.s=s;KDC[s]=say('carlo')}for(const f of ['arresto','libero','morto']){kdo.s=7;kdo.f=f;KDC['7'+f]=say('carlo')}
    const KDOB={};kdo.f='';for(const s of [1,2,3,4,5,6]){kdo.s=s;kdo.i={};KDOB[s]=kdObj()}
    P.kills=11111;P.g=22222;P.done={tana:33333};P.sh=['tana','cripta','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x','x'];
    const CRIM=kdCrimini();P.kills=0;P.g=0;P.done={};const CRIM0=kdCrimini();P.sh=[];
    kdo.s=0;kdo.i={};kdo.f='';
    // le battute di Aldoria per fase
    const ALN={};for(const id in ALLN)ALN[id]=ALLN[id];
    const ALT={};const oS=P.st,oT=P.te,oA=P.a88;
    for(let f=0;f<5;f++){P.st=f>=2?5:f>=1?3:0;P.te=f>=3?2:0;P.a88={s:f>=4?7:0};const o={};
      for(const lk of ['scarico','manifesto','fiori','candele','occhio','statua','memoriale','nomi']){const q=alTesto({look:lk,cantiere:f===2});if(q)o[lk]=q}
      o.statua_c=alTesto({look:'statua',cantiere:true});ALT[f]=o}
    P.st=oS;P.te=oT;P.a88=oA;
    return{A1,A1LOCK,LEG,A1CU,A1MK,TOL1,GZ:GZ.map(q=>({id:q.id,anno:q.anno,titolo:q.titolo,occhiello:q.occhiello||'',pezzi:q.pezzi||[],trafiletto:q.trafiletto||null,accuse:q.accuse||null,didasc:q.didasc||''})),GZP,NEWS1,
      KDI,KDP,KDTEO,KDC,KDOB,CRIM,CRIM0,KDVOCE,ALN,ALCAMP,ALST,ALT,ALLIB,A502,
      CBW:Object.fromEntries(Object.entries(CBW).map(([k,v])=>[k,v])),STW,ARM8N}})()))`);
  data.X9=X9;
  // 3DS 1.10: il Voxeliaverse (9.1-9.2), l'Atto III (10.0), le missioni della 9.0.4
  const X10=ev(`JSON.parse(JSON.stringify((()=>{try{SET.lang='it'}catch(_){}
    const S=A1C.find(c=>c.id==='c2'),M=S&&S.passi.find(p=>p.who==='moreau');const u0=P.unl;P.unl=Object.assign({},u0||{},{rovine:1});const MO2=M?M.tx:'';P.unl=u0;
    const te0=P.te;P.te=2;const MO4=QT.mo4?QT.mo4.tx:'';P.te=te0;const nm=P.nm;P.nm='@';const TIT=A3TIT();P.nm=nm;
    return{VVPORTE,VVPOS,VVS,VVSF,VVSFN,VVFIN,VVGUERRA,VVCHI,VVGEN,VVPOSTO,VVRM,
      A3S,A3ZN,A3GRIDO,A3CADUTI,A3ROSA,A3VOCI,A3TIT:TIT,A3FASI,A3COMP,A3PORTA,
      MSDG:msDungeon(),MSOLD:[...MSOLD],MO2,MO4}})()))`);
  data.X10=X10;
  // 3DS 1.11: la pesca (7.3), le uscite in mare con Stefano, la battaglia navale, le battaglie di Ryan, la Perla e le Tavolette (7.48)
  const X11=ev(`JSON.parse(JSON.stringify((()=>{try{SET.lang='it'}catch(_){}
    const F=FISHT.map(f=>({id:f.id,n:f.n,w:f.w||0,p:f.p,d:f.d,r:f.r||0,kg:f.kg,nt:f.nt?1:0,sea:f.sea?1:0,leg:f.leg?1:0}));
    const me=mkShip('galeone',10,15,'y'),en=mkShip('pirata',29,15,'y');
    return{FISHT:F,FGR,SEAG,ROD,FRN,BATS,UT,UTK,ABL,TAV48,PERS,
      STORM:STORMC.map(c=>c.tx),BOARD:BOARDC.map(c=>c.tx),TREAS:TREASC.map(c=>c.tx),
      NAV:{me:[me.px,me.py,me.ex,me.ey],en:[en.px,en.py,en.ex,en.ey]},WA,WE}})()))`);
  data.X11=X11;

  data.zones=meta;data.XM=XM;data.HERO={nc:HR.nc,nh:HR.nh,nw:HR.nw,ns:HR.ns,EQT:HR.EQT};fs.writeFileSync(path.join(OUT,'data.json'),JSON.stringify(data));
  console.log('zone',tot,'modelli',models.length,'eroe',hero.length);process.exit(0)}catch(e){console.error(e);process.exit(1)}},2500);
function u16(a,v){a.push(v&255,(v>>8)&255)}
function boxBytes(a,b){for(let i=0;i<4;i++)u16(a,b[i]&0xffff);u16(a,Math.min(65535,b[4]));u16(a,Math.min(65535,b[5]));a.push((b[6]>>16)&255,(b[6]>>8)&255,b[6]&255,b[7],b[8],b[9]);u16(a,b[10])}
function writeZone(f,z){const a=[];a.push(86,88,90,49);u16(a,z.N);u16(a,z.boxes.length);u16(a,z.lights.length);for(const v of z.grid)a.push(v&255);for(const v of z.occ)a.push(v);
  for(const b of z.boxes)boxBytes(a,b);
  for(const l of z.lights){const c=l[4].split(',').map(Number);u16(a,Math.round(l[0]*256)&0xffff);u16(a,Math.round(l[1]*256)&0xffff);u16(a,l[2]&0xffff);u16(a,l[3]&0xffff);a.push(c[0]|0,c[1]|0,c[2]|0,Math.round(Math.min(1,l[5])*255))}
  fs.writeFileSync(f,Buffer.from(a))}
function writeModels(f,M){const a=[86,88,77,49];u16(a,M.length);for(const m of M){a.push(m.frames.length,m.fpd);for(const fr of m.frames){u16(a,fr.length);for(const b of fr)boxBytes(a,b)}}fs.writeFileSync(f,Buffer.from(a))}
function writeHero(f,H){const a=[86,88,72,50];u16(a,H.length);for(const L of H){u16(a,L.length);for(const b of L){const q=[Math.round(b[0]*256),Math.round(b[1]*256),Math.round(b[2]*8),Math.round(b[5]*8),Math.round(b[3]*256),Math.round(b[4]*256),b[6],100,255,0,0];boxBytes(a,q)}}fs.writeFileSync(f,Buffer.from(a))}
