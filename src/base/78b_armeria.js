/* ================= 8.19: L'ARMERIA — armi, armature, elmi e scudi nuovi =================
   12 armi (ognuna con il suo modello e le sue mosse, in 8zzzzzzb_mosse.js), le armature e gli elmi delle otto fazioni
   (le sei del Mondo aperto, il Culto dell'Occhio e la Legione Nera) e 6 scudi. Lo stile è quello dei modelli classici:
   pochi blocchi grossi. Il colore della rarità va sulla lama, sullo scudo e sulla gemma dei pezzi di fazione; le armature
   di fazione colorano il busto con il colore della fazione (EQTU). Il tipo viene dal nome (itype), come sempre.
   Regola delle animazioni (vedi 78_aspetto.js): i pezzi delle armi hanno il centro oltre x .18 e partono sopra z 8.6, quelli
   degli scudi hanno il centro sotto x -.25 e partono tra z 8.6 e 22. */
const EQLT=(h,k)=>{const n=parseInt(String(h).slice(1),16)||0,f=s=>Math.round(((n>>s)&255)+(255-((n>>s)&255))*k);return'#'+((1<<24)+(f(16)<<16)+(f(8)<<8)+f(0)).toString(16).slice(1)};
const ARM8={};
{const B=EQB,G=EQG,W2=EQW,K=EQK,X=.37,DK='#7a7f8a',LT=EQLT,BL='#5a3a1e',BN='#e8e0c8',K2='#1d1d24';
  ARM8.w={kat:c=>[B(X,0,8.8,.05,.05,1,'#d4af37'),B(X,0,9.8,.048,.048,4.6,'#1d1d24'),B(X,0,10.6,.052,.052,.5,'#e8e2d0'),B(X,0,12,.052,.052,.5,'#e8e2d0'),B(X,0,13.4,.052,.052,.5,'#e8e2d0'),B(X,0,14.4,.15,.15,.7,G),B(X,.005,15.1,.028,.07,6,c),B(X,.02,21.1,.028,.068,6,c),B(X,.04,27.1,.026,.064,5,c),B(X,.065,32.1,.022,.05,3,c)],
 sci:c=>[B(X,0,8.8,.06,.06,1.2,G),B(X,0,10,.045,.045,4,W2),B(X,0,14,.06,.26,1.3,G),B(X,.0,15.3,.035,.09,5,c),B(X,.03,20.3,.035,.12,4.5,c),B(X,.07,24.8,.035,.14,4,c),B(X,.11,28.8,.032,.12,3,c),B(X,.15,31.8,.028,.07,2,c)],
 mzc:c=>[B(X,0,8.8,.06,.06,1.4,K),B(X,0,10.2,.05,.05,14,W2),B(X,0,24,.18,.18,6,DK),...[[.12,0],[-.12,0],[0,.12],[0,-.12]].map(([a,b])=>B(X+a,b,26,.06,.06,2,c)),B(X,0,30,.05,.05,2.4,c),B(X,0,23.4,.2,.2,.8,G)],
 fla:c=>[B(X,0,8.8,.06,.06,1.2,G),B(X,0,10,.05,.05,8,W2),B(X,0,18,.07,.07,1.2,K),...[0,1,2,3].map(i=>B(X+.03+i*.035,0,19.4+i*1.7,.03,.03,1.4,DK)),B(X+.2,0,26,.16,.16,5.5,DK),...[[.11,0],[-.11,0],[0,.11],[0,-.11]].map(([a,b])=>B(X+.2+a,b,27.6,.05,.05,2,c)),B(X+.2,0,31.5,.04,.04,2,c)],
 hal:c=>[B(X,0,8.8,.04,.04,31,W2),B(X,0,10.4,.05,.05,2.6,K),B(X,0,38,.06,.06,1.4,G),B(X+.12,0,34.6,.2,.035,6.4,c),B(X+.2,0,33.4,.04,.035,8.8,c),B(X-.07,0,36,.1,.03,1.6,c),B(X-.12,0,34.4,.03,.03,2.4,c),B(X,0,39.4,.03,.09,5.5,c),B(X,0,44.9,.02,.05,2.4,c)],
 gsw:c=>[B(X,0,8.8,.08,.08,1.6,G),B(X,0,10.4,.05,.05,7,W2),B(X,0,17.4,.07,.44,1.6,G),B(X,0,19,.05,.12,3,DK),B(X,0,22,.04,.16,.8,DK),B(X,0,22.8,.035,.12,16,c),B(X,0,38.8,.03,.07,2.6,c)],
 stc:c=>[B(X,0,8.8,.06,.06,1.6,G),B(X,0,10.4,.04,.04,4,W2),B(X,0,14.4,.05,.24,.8,G),B(X,.09,11.4,.02,.02,3.6,G),B(X,.06,12,.03,.03,.6,G),B(X,0,15.2,.02,.05,19,c),B(X,0,34.2,.015,.03,2.4,c)],
 bip:c=>[B(X,0,8.8,.05,.05,24,W2),B(X,0,9.6,.056,.056,2.6,K),B(X,0,25,.08,.08,5,K),B(X+.1,0,23.6,.12,.035,7.6,c),B(X+.17,0,22,.035,.04,10.8,c),B(X-.1,0,23.6,.12,.035,7.6,c),B(X-.17,0,22,.035,.04,10.8,c),B(X,0,32.8,.05,.05,2,c)],
 wrh:c=>[B(X,0,8.8,.05,.05,21,W2),B(X,0,9.6,.056,.056,2.8,K),B(X,0,29.4,.12,.12,6,DK),B(X+.12,0,29.8,.14,.14,5.2,c),B(X-.1,0,31,.1,.04,2.4,c),B(X-.155,0,31.4,.04,.03,1.6,c),B(X,0,35.4,.04,.04,4,c),B(X,0,29,.13,.13,.6,G)],
 run:c=>[B(X,0,8.8,.05,.05,8,W2),B(X+.015,0,16.8,.05,.05,8,'#5a3a2a'),B(X,0,24.8,.05,.05,8,W2),B(X+.015,0,32.8,.05,.05,4,'#5a3a2a'),B(X,0,14,.07,.07,.8,G),B(X,0,24,.07,.07,.8,G),B(X,0,37.2,.12,.03,.5,G),B(X,0,37.2,.03,.12,.5,G),B(X,0,40,.09,.09,4.4,'#7affea'),B(X,0,41.2,.04,.04,2,'#ffffff')],
 drl:c=>[B(X,0,8.8,.04,.04,29,W2),B(X,0,10.4,.05,.05,2.6,'#a8303a'),B(X,0,36.2,.07,.07,1.6,G),B(X,0,34.4,.03,.06,2,'#c0302a'),B(X-.02,0,32.6,.03,.03,2.6,'#c0302a'),B(X,0,37.8,.03,.2,1.6,c),B(X,-.1,38.6,.03,.04,2.4,c),B(X,.1,38.6,.03,.04,2.4,c),B(X,0,39.4,.03,.1,4.4,c),B(X,0,43.8,.02,.05,2.8,c)],
 gla:c=>[B(X,0,8.8,.04,.04,28,W2),B(X,0,10.4,.05,.05,2.6,K),B(X,0,36.6,.06,.06,1.4,G),B(X,.02,38,.04,.1,4,c),B(X,.05,42,.04,.13,3.6,c),B(X,.09,45.6,.035,.12,2.8,c),B(X,.13,48.4,.03,.07,1.8,c),B(X,-.05,38.6,.03,.03,1.6,'#a8303a')]};
  ARM8.c={cgua:c=>{const ST='#a8b0bc',BU='#2a5aa8',r=[B(0,0,9.4,.47,.31,11.4,ST),B(0,.16,4.6,.22,.03,15.4,BU),B(0,.18,12.6,.05,.02,5,G),B(0,.18,15.4,.14,.02,1.2,G),B(0,.18,11.6,.12,.02,1,G),B(0,0,9.2,.48,.32,1.4,BL),B(0,.17,9.3,.08,.02,1.2,c),B(0,0,20.4,.34,.28,1.4,ST)];
   for(const s of[-1,1])r.push(B(s*.3,0,18.6,.2,.26,2.8,ST),B(s*.3,0,21.4,.21,.27,.6,BU),B(s*.12,.01,5.4,.17,.26,3.6,ST));return r},
 cgil:c=>{const RB='#7a2a3a',GO='#c89a2a',r=[B(0,0,3.6,.47,.31,17,RB),B(-.07,.16,9.6,.06,.03,11,GO),B(.07,.16,9.6,.06,.03,11,GO),B(0,0,20.2,.38,.3,1.6,GO),B(0,0,9.6,.48,.32,1.2,BL),B(.14,.17,7.6,.09,.06,2,'#8a5a32'),B(.14,.2,9,.04,.02,.6,G)];
   for(const z of[12,14.6,17.2])r.push(B(0,.17,z,.04,.02,.8,G));
   for(const s of[-1,1])r.push(B(s*.29,0,17.8,.19,.25,3.4,RB),B(s*.29,0,10.2,.17,.21,1.4,GO));return r},
 ccol:c=>{const PU='#5a2a7a',LI='#c88aff',r=[B(0,0,1.3,.47,.31,20,PU),B(0,0,1.3,.48,.32,.9,LI),B(0,.16,2.2,.06,.02,8,LI),B(0,-.04,20.4,.4,.24,2.6,PU),B(0,-.04,22.8,.41,.25,.5,LI),B(0,0,10.6,.48,.32,1,G),
   B(0,.17,15.6,.12,.02,.8,LI),B(0,.17,14.8,.04,.02,2.4,LI),B(0,.18,15.8,.03,.01,.5,c)];
   for(const s of[-1,1])r.push(B(s*.29,0,10,.19,.24,4.4,PU),B(s*.29,0,10,.195,.245,.7,LI),B(s*.28,0,14.4,.15,.2,6,PU));return r},
 ctem:c=>{const WH='#f4ecd0',MA='#8a909a',r=[B(0,0,4.4,.47,.31,16.4,WH),B(0,.16,9,.06,.02,10,G),B(0,.16,15.4,.24,.02,1.2,G),B(0,0,10.4,.48,.32,1,G),B(0,.165,10.5,.06,.02,.8,c),B(0,0,20.2,.36,.29,1.4,MA)];
   for(const s of[-1,1])r.push(B(s*.29,0,17,.17,.23,4.2,MA),B(s*.29,0,10.2,.15,.2,2,MA));return r},
 ccam:c=>{const GR='#4a7a3a',SH='#d8c8a0',AP='#8a6a3a',r=[B(0,0,9.4,.47,.31,11.4,SH),B(-.13,.15,10,.15,.03,10,GR),B(.13,.15,10,.15,.03,10,GR),B(0,0,9.4,.48,.32,.8,'#6a4a2a'),B(0,.15,4,.26,.03,6.4,AP),B(0,.165,7.4,.12,.02,1.4,'#6a4a2a'),B(0,0,20.2,.36,.29,1,GR),B(.13,.17,15.6,.05,.02,1,c)];
   for(const s of[-1,1])r.push(B(s*.28,0,15.6,.15,.2,4.6,SH),B(s*.28,0,18.4,.155,.205,.8,GR));return r},
 cpor:c=>{const NV='#1a3a5a',LB2='#6ad0ff',WS='#ecf0f1',r=[B(0,0,9.4,.47,.31,11.4,NV),B(0,.15,10,.16,.03,10,WS),B(0,0,9.2,.48,.32,1.4,'#c8a878')];
   for(const z of[11,13.6,16.2,18.8])r.push(B(0,.168,z,.16,.012,1.1,'#2a6aa8'));
   for(let i=0;i<4;i++)r.push(B(-.15+i*.1,.17,17.8-i*2.4,.1,.02,2.6,LB2));
   for(const s of[-1,1])r.push(B(s*.29,0,20.4,.19,.25,.9,G),B(s*.29,0,17.8,.17,.23,2.6,NV),B(s*.11,.01,5.4,.19,.26,3.8,NV),B(s*.28,0,10.2,.15,.2,1.4,WS));return r},
 cocc:c=>{const BK='#1a1a22',RD='#c0302a',r=[B(0,0,1.3,.47,.31,20,BK),B(0,0,1.3,.48,.32,.8,RD),B(0,.16,1.3,.04,.02,8,RD),B(0,0,10.6,.48,.32,1,RD),B(0,.16,14.2,.24,.02,3.6,RD),B(0,.172,14.6,.16,.02,2.8,'#e8e0c8'),B(0,.184,15.2,.06,.02,1.6,'#1a0a0a'),
   B(0,-.06,20.4,.4,.22,3,BK)];
   for(const s of[-1,1])r.push(B(s*.29,0,10,.19,.24,4.4,BK),B(s*.29,0,10,.195,.245,.6,RD),B(s*.28,0,14.4,.15,.2,6,BK));return r},
 cleg:c=>{const DP='#3a1a4a',DK='#1a1020',r=[B(0,0,9.4,.47,.31,11.4,DP),B(0,.15,12.4,.4,.04,7.6,DK),B(0,.175,13.2,.2,.02,1,G),B(0,.175,15.6,.2,.02,1,G),B(0,.175,13.2,.05,.02,5,G),B(0,0,9.2,.48,.32,1.4,DK),B(0,.17,9.3,.08,.02,1.2,c),B(0,0,20.4,.34,.28,1.4,DK)];
   for(const s of[-1,1])r.push(B(s*.31,0,18.4,.22,.28,3.2,DK),B(s*.31,0,21.6,.22,.28,.5,G),B(s*.36,0,22,.04,.04,2.2,G),B(s*.12,.01,5.4,.17,.26,3.6,DP),B(s*.12,.01,5.4,.175,.265,.6,G));return r}};
  ARM8.h={hgua:c=>{const ST='#a8b0bc',BU='#2a5aa8';return[B(0,0,29.4,.35,.3,3.4,ST),B(0,0,29,.44,.38,.7,ST),B(-.162,0,23,.036,.28,6.4,ST),B(.162,0,23,.036,.28,6.4,ST),B(0,-.14,23,.35,.04,6.4,ST),B(0,0,29.7,.355,.305,.6,G),B(0,-.02,32.8,.06,.22,1.8,BU)]},
 hgil:c=>{const RB='#7a2a3a';return[B(0,0,30.4,.46,.4,.6,RB),B(0,0,31,.3,.26,2.2,RB),B(0,0,31,.305,.265,.6,G),B(.13,-.04,31.6,.03,.04,3,'#ecf0f1'),B(.15,-.06,34.4,.025,.035,1.4,'#ecf0f1'),B(0,.135,31.2,.05,.01,.5,c)]},
 hcol:c=>{const PU='#5a2a7a',LI='#c88aff';return[B(0,0,30,.5,.44,.6,PU),B(0,0,30.6,.32,.28,2.2,PU),B(0,0,30.6,.325,.285,.6,LI),B(.02,-.01,32.8,.24,.2,2,PU),B(.04,-.02,34.8,.15,.12,2,PU),B(.07,-.03,36.8,.07,.06,1.8,PU),B(0,.145,31.4,.06,.01,.8,LI)]},
 htem:c=>{const SL='#d8dce4';return[B(0,0,21.6,.34,.3,9.8,SL),B(0,0,31.4,.28,.24,.6,SL),B(0,.152,25.6,.28,.012,.7,EQN),B(0,.153,22,.05,.012,3.4,G),B(0,.153,27,.05,.012,3.6,G),B(0,.153,28.4,.16,.012,.7,G),B(0,0,21.6,.345,.305,.6,G)]},
 hcam:c=>{const SW='#d8b860',GR='#4a7a3a';return[B(0,0,30,.54,.48,.5,SW),B(0,0,30.5,.3,.27,2.2,SW),B(0,0,30.5,.305,.275,.6,GR),B(.16,.12,30.5,.04,.01,.6,c)]},
 hpor:c=>{const NV='#1a3a5a';return[B(0,0,30,.46,.4,.8,NV),B(0,0,30,.465,.405,.3,G),B(0,0,30.8,.32,.28,1.8,NV),B(0,.16,30.6,.32,.05,1.8,NV),B(0,.16,32.1,.325,.055,.3,G),B(0,.19,31,.06,.01,.8,'#ecf0f1')]},
 hocc:c=>{const BK='#1a1a22',RD='#c0302a';return[B(0,-.01,30.4,.37,.31,3.4,BK),B(-.168,-.01,21,.035,.29,9.6,BK),B(.168,-.01,21,.035,.29,9.6,BK),B(0,-.145,19,.37,.05,12,BK),B(0,.13,28.6,.34,.04,1.8,BK),B(0,.152,28.6,.34,.01,.4,RD),B(0,.152,30.2,.07,.01,1,RD),B(0,0,18.4,.5,.33,2.4,BK)]},
 hleg:c=>{const DK='#1a1020';const r=[B(0,0,29.4,.35,.3,3.6,DK),B(-.162,0,22.8,.036,.28,6.8,DK),B(.162,0,22.8,.036,.28,6.8,DK),B(0,-.14,22.4,.35,.04,7.2,DK),B(0,.135,28.4,.35,.03,1.3,G),B(0,.143,24.2,.04,.02,4.4,DK)];
   for(const s of[-1,1])r.push(B(s*.2,0,30,.07,.07,1.6,G),B(s*.24,0,31.4,.05,.05,1.8,G),B(s*.26,0,33,.035,.035,1.6,G));return r}};
  ARM8.s={tor:c=>{const X0=-.38;return[B(X0,.125,8.8,.27,.05,13.4,c),B(X0,.128,8.8,.28,.054,.8,G),B(X0,.128,21.4,.28,.054,.8,G),B(X0,.152,10.4,.05,.02,10.2,G),B(X0,.152,15,.2,.02,1,G),B(X0,.165,14.6,.08,.02,1.8,LT(c,.45))]},
 rot:c=>{const X0=-.37,dk=eqDk(c,.3),r=[];[[10.2,1.6,.14],[11.8,1.6,.22],[13.4,1.6,.26],[15,1.6,.26],[16.6,1.6,.22],[18.2,1.6,.14]].forEach(([z,h,w],k)=>r.push(B(X0,.125,z,w,.045,h,(k===0||k===5)?dk:c)));
   r.push(B(X0,.15,13.6,.09,.03,2.8,G),B(X0,.17,14.2,.05,.03,1.6,LT(EQG,.4)));return r},
 chi:c=>{const X0=-.37,r=[B(X0,.125,11.6,.25,.045,9.6,c),B(X0,.125,9.8,.16,.045,1.8,c),B(X0,.125,8.8,.07,.045,1,c),B(X0,.128,21.2,.26,.05,.7,EQK)];
   for(const[dx,z]of[[-.07,12.6],[.07,12.6],[0,16],[-.07,19.2],[.07,19.2]])r.push(B(X0+dx,.155,z,.05,.03,1.4,EQK),B(X0+dx,.18,z+.3,.025,.03,.8,'#d8dce4'));return r},
 ara:c=>{const X0=-.37,lt=LT(c,.55);return[B(X0-.0625,.125,13.2,.125,.045,8.2,c),B(X0+.0625,.125,13.2,.125,.045,8.2,lt),B(X0-.05,.125,11.4,.1,.045,1.8,lt),B(X0+.05,.125,11.4,.1,.045,1.8,c),B(X0,.125,10,.09,.045,1.4,c),
   B(X0,.128,21,.26,.05,.8,G),B(X0,.152,10.4,.04,.02,10.4,G),B(X0,.152,16.2,.2,.02,1,G)]},
 dra:c=>{const X0=-.38,dk=eqDk(c,.35),r=[B(X0,.125,10.4,.24,.045,10,c),B(X0,.125,9,.12,.045,1.4,dk),B(X0,.16,11.8,.12,.04,3.6,dk),B(X0,.125,20.2,.24,.05,.8,dk)];
   for(const s of[-1,1])r.push(B(X0+s*.07,.152,17,.05,.02,1.2,'#ffd84a'),B(X0+s*.09,.125,21,.04,.04,1.8,BN),B(X0+s*.035,.165,10.8,.025,.02,1,BN));return r},
 cri:c=>{const X0=-.37,lt=LT(c,.45);return[B(X0,.125,9.6,.12,.045,1.4,lt),B(X0,.125,11,.2,.045,1.6,lt),B(X0,.125,12.6,.26,.045,6,lt),B(X0,.125,18.6,.2,.045,1.6,lt),B(X0,.125,20.2,.12,.045,1.4,lt),
   B(X0-.05,.15,12,.06,.02,7,LT(c,.8)),B(X0,.155,14.2,.08,.03,2.8,c),B(X0-.06,.125,21.4,.04,.04,1.6,LT(c,.8))]}}}
// nome (o pezzo di nome) → tipo; si controllano prima dei nomi classici
const ARM8N={w:[['Katana','kat'],['Scimitarra','sci'],['Mazza chiodata','mzc'],['Flagello','fla'],['Alabarda','hal'],['Spadone','gsw'],['Stocco','stc'],['Ascia bipenne','bip'],['Martello da guerra','wrh'],['Bastone runico','run'],['Lancia draconica','drl'],['Falcione','gla']],
  c:[['Tabarro della Guardia','cgua'],['Giubba della Gilda','cgil'],['Toga del Collegio','ccol'],['Sopravveste del Tempio','ctem'],['Gilet dei Campi','ccam'],['Giacca del Porto','cpor'],["Saio dell'Occhio",'cocc'],['Usbergo della Legione','cleg']],
  h:[['Barbuta della Guardia','hgua'],['Cappello della Gilda','hgil'],['Cappello a punta del Collegio','hcol'],['Elmo del Tempio','htem'],['Cappello di paglia','hcam'],['Tricorno del Porto','hpor'],["Cappuccio dell'Occhio",'hocc'],['Elmo cornuto della Legione','hleg']],
  s:[['Scudo torre','tor'],['Scudo rotondo','rot'],['Scudo chiodato','chi'],['Scudo araldico','ara'],['Scudo draconico','dra'],['Scudo di cristallo','cri']]};
for(const s of'whcs')for(const[,ty]of ARM8N[s])if(!EQT[s].includes(ty))EQT[s].push(ty);
for(const ty in ARM8.c)EQTU[ty]=ARM8.c[ty]('#ffffff')[0][6];
['hgil','hcol','hcam','hpor'].forEach(h=>EQHAT.add(h));EQFACE.add('htem');
// i pezzi di fazione hanno un nome solo (niente « d'Acciaio» e simili); le armi e gli scudi nuovi seguono le rarità come gli altri
// (ma niente «Lancia draconica del Drago»)
const ARM8F=new Set([...ARM8N.c,...ARM8N.h].map(q=>q[0]));
SL.w.push(...ARM8N.w.map(q=>q[0]).filter(n=>!SL.w.includes(n)));for(const s of'chs')SL[s].push(...ARM8N[s].map(q=>q[0]));
{const i0=item;item=function(lv,minR,slot){const it=i0(lv,minR,slot);if(it&&!it.uq){const f=[...ARM8F].find(n=>it.n.startsWith(n+' ')||it.n===n);if(f)it.n=f;else if(/draconic/.test(it.n))it.n=it.n.replace(/ del Drago$/,'')}return it}}
{const t0=itype;itype=function(it){const n=it&&it.n||'',L=ARM8N[it&&it.s];if(L)for(const[k,ty]of L)if(n.includes(k))return ty;return t0(it)}}
{const w0=wpnL;wpnL=function(ty,c){const f=ARM8.w[ty];return f?f(c):w0(ty,c)}}
{const a0=armL;armL=function(ty,c){const f=ARM8.c[ty];return f?f(c):a0(ty,c)}}
{const h0=helmL;helmL=function(ty,c){const f=ARM8.h[ty];return f?f(c):h0(ty,c)}}
{const s0=shdL;shdL=function(ty,c){const f=ARM8.s[ty];return f?f(c):s0(ty,c)}}
// icona e modellino a terra: lo stesso modello che si indossa, messo dritto al centro (le armature con il busto sotto)
{const i0=iconModel;iconModel=function(ty,c){let L=null;
  if(ARM8.w[ty])L=ARM8.w[ty](c);else if(ARM8.s[ty])L=ARM8.s[ty](c);else if(ARM8.h[ty])L=ARM8.h[ty](c);else if(ARM8.c[ty])L=[[-.22,-.14,9,.44,.28,12,EQTU[ty]],...ARM8.c[ty](c)];
  if(!L)return i0(ty,c);let x0=1e9,x1=-1e9,y0=1e9,y1=-1e9,z0=1e9;for(const q of L){x0=Math.min(x0,q[0]);x1=Math.max(x1,q[0]+q[3]);y0=Math.min(y0,q[1]);y1=Math.max(y1,q[1]+q[4]);z0=Math.min(z0,q[2])}
  const mx=(x0+x1)/2,my=(y0+y1)/2,k=ARM8.c[ty]||ARM8.h[ty]?1.25:1;return L.map(q=>[(q[0]-mx)*k,(q[1]-my)*k,(q[2]-z0)*k,q[3]*k,q[4]*k,q[5]*k,q[6]])}}
