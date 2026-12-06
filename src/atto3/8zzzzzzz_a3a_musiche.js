/* ================= 10.0: ATTO III · LE MUSICHE =================
   Sette brani nuovi (BSONG, come le altre musiche del gioco). Ogni battuta vale 16; ogni parte ha tante battute quanti accordi.
   - a3_crepa: la piazza spaccata e l'attesa (frigio, coro e timpani lontani);
   - a3_guerra: le battaglie (minore armonico, ottoni, tamburi militari, basso al galoppo);
   - a3_ugo: l'addio a Ugo (minore, arpa e archi, lento);
   - a3_ombra: l'ombra (minore armonico, organo e coro, veloce);
   - a3_viandante: la rivelazione (frigio, coro, un cuore che batte);
   - a3_funerale: i funerali (dorico, archi e campane);
   - a3_trono: il trono nel vuoto e il cristallo che gira (minore, carillon, bordone).
   In città durante la guerra suona la crepa (o la guerra, nelle battaglie); nel vuoto, l'ombra durante lo scontro. */
Object.assign(TRK,{
  a3_crepa:BSONG({bpm:72,root:45,sc:'phr',ld:'choir',lv:.05,echo:1,bs:'long',bv:.09,cp:'pad drone',dr:'timp',dv:.7,form:'AABA',parts:{
    A:{ch:[0,1,0,1],m:'0:12 1:4  0:8 r:8  4:6 3:2 1:8  0:16'},
    B:{ch:[5,3,1,0],m:'7:8 8:8  7:4 5:4 4:8  5:6 4:2 1:8  0:12 r:4'}}}),
  a3_guerra:BSONG({bpm:132,root:50,sc:'hm',ld:'brass',lv:.046,bs:'gallop',bv:.11,cp:'stab ens',dr:'military',dv:1,fill:1,form:'AABA',parts:{
    A:{ch:[0,0,5,4],m:'0:3 0:1 0:4 4:4 7:4  6:3 4:1 3:4 4:8  5:3 5:1 7:4 9:4 7:4  6:4 4:4 6:8'},
    B:{ch:[5,3,6,4],m:'9:4 11:4 12:8  11:4 9:4 7:8  9:3 7:1 6:4 4:8  6:8 7:8'}}}),
  a3_ugo:BSONG({bpm:62,root:57,sc:'min',ld:'harp',lv:.05,echo:1,bs:'long',bv:.07,cp:'pad',dr:'none',form:'AABA',parts:{
    A:{ch:[0,5,3,4],m:'4:4 3:4 2:4 0:4  2:6 3:2 4:8  5:4 4:4 3:4 2:4  1:12 r:4'},
    B:{ch:[5,6,2,4],m:'7:8 6:4 5:4  4:8 2:8  3:4 4:4 5:4 3:4  4:16'}}}),
  a3_ombra:BSONG({bpm:144,root:47,sc:'hm',ld:'organ',lv:.045,bs:'gallop',bv:.12,cp:'stab',dr:'timp',dv:1,fill:1,form:'AABA',parts:{
    A:{ch:[0,1,0,4],m:'0:2 1:2 0:2 6:2 0:4 7:4  8:4 7:4 6:8  0:2 1:2 0:2 6:2 4:4 3:4  1:8 0:8'},
    B:{ch:[5,4,3,4],m:'7:4 8:4 10:8  8:4 7:4 6:8  7:4 6:4 4:4 3:4  6:16'}}}),
  a3_viandante:BSONG({bpm:56,root:43,sc:'phr',ld:'choir',lv:.05,echo:1,bs:'long',bv:.1,cp:'drone',dr:'heart',dv:1,form:'AB',parts:{
    A:{ch:[0,1,0,1],m:'0:16  1:8 0:8  4:12 3:4  1:16'},
    B:{ch:[6,1,5,0],m:'7:12 8:4  7:8 5:8  4:8 1:8  0:16'}}}),
  a3_funerale:BSONG({bpm:58,root:53,sc:'dor',ld:'str',lv:.05,echo:1,bs:'long',bv:.08,cp:'pad bell',dr:'none',form:'AABA',parts:{
    A:{ch:[0,3,0,4],m:'0:8 2:4 3:4  4:12 2:4  3:6 2:2 0:8  1:16'},
    B:{ch:[5,3,6,0],m:'7:8 5:8  6:6 4:2 3:8  4:4 3:4 2:4 1:4  0:16'}}}),
  // il giuramento: Malakar parla agli ultimi rimasti (maggiore, ottoni e archi, lento, la speranza dopo tutto)
  a3_giuramento:BSONG({bpm:76,root:52,sc:'maj',ld:'brass',lv:.045,echo:1,bs:'long',bv:.09,cp:'pad ens',dr:'soft',dv:.6,form:'AABA',parts:{
    A:{ch:[0,4,5,3],m:'0:6 2:2 4:8  4:4 5:4 4:8  5:6 4:2 2:8  3:4 2:4 1:8'},
    B:{ch:[5,3,0,4],m:'7:8 5:8  6:4 5:4 3:8  4:4 5:4 7:8  8:16'}}}),
  a3_trono:BSONG({bpm:76,root:48,sc:'min',ld:'mbox',lv:.04,echo:1,bs:'long',bv:.07,cp:'drone',dr:'none',form:'AB',parts:{
    A:{ch:[0,5,0,4],m:'7:2 4:2 2:2 0:2 2:2 4:2 7:4  8:2 7:2 5:2 3:2 5:8  7:2 4:2 2:2 0:2 2:2 4:2 7:4  6:8 r:8'},
    B:{ch:[5,3,1,0],m:'9:4 8:4 7:8  5:4 4:4 3:8  4:2 3:2 2:2 1:2 2:8  0:16'}}})});
// quale brano, durante l'atto
function a3Mus(){if(!a3War())return null;const T=a3T(),bat=T&&(T.t==='kill'||T.t==='boss')&&T.z===Zk;
  if(Zk==='town')return bat?'a3_guerra':'a3_crepa';if(Zk==='a3rovine'||Zk==='a3ponti')return 'a3_guerra';if(Zk==='a3vuoto')return bat?'a3_ombra':'a3_crepa';return null}
{const z0=zoneMus;zoneMus=function(){try{const m=a3Mus();if(m)return m}catch(_){}return z0()}}
{const l0=loadPost;loadPost=function(k){const r=l0.apply(this,arguments);try{const m=a3Mus();if(m)music(m)}catch(_){}return r}}
{const a0=a3Adv;a3Adv=function(){a0.apply(this,arguments);try{const m=a3Mus();if(m)music(m)}catch(_){}}}
