/* ================= 7.25: LE MUSICHE DEL PROLOGO =================
   Le tre musiche scritte per il prologo della 7.25: «La saga di Aldoria», «L'ombra di Malakar» e «L'alba dell'eroe».
   Il prologo di oggi è quello girato da capo nella 8.14 (storia/8zzzzzs_filmati814.js) e usa queste musiche; scene e
   filmato della 7.25, che non si vedevano più, sono stati tolti nella 9.0.2. */
Object.assign(TRK,{
  pr_saga:{sng:1,dyn:1,bpm:86,root:55,sc:'maj',ld:'flute',lv:.05,echo:1,bs:'pulse',bv:.08,cp:'pad arp',dr:'soft',dv:.75,form:'IABAC',ld2:'str',lv2:.026,parts:{
    I:{ch:[0,4,5,3],ld:'harp',lv:.065,cp:'pad',dr:'none',bs:'long',m:'0:2 2:2 4:2 7:2 4:2 2:2 4:4  4:2 6:2 8:2 11:2 8:2 6:2 4:4  5:2 7:2 9:2 12:2 9:2 7:2 5:4  3:2 5:2 7:2 10:6 r:4'},
    A:{ch:[0,3,4,0],m:'4:6 5:2 4:4 2:4  3:6 4:2 5:8  6:4 5:4 4:4 3:4  4:12 r:4',m2:'0:16 3:16 4:16 0:16'},
    B:{ch:[5,3,0,4],ld:'str',dr:'light',m:'7:4 9:4 7:4 5:4  5:4 3:4 5:8  4:4 5:4 7:4 9:4  8:12 r:4',hm:1},
    C:{ch:[0,4,5,3],ld:'brass',lv:.055,cp:'stab ens',dr:'march',dv:.85,bs:'gallop',m:'7:3 7:1 9:4 11:4 9:4  8:3 8:1 7:4 6:8  9:3 9:1 10:4 12:4 10:4  11:16',m2:'4:16 4:16 5:16 3:16',hm:1}}},
  pr_ombra:{sng:1,dyn:1,bpm:70,root:50,sc:'hm',ld:'str',lv:.05,echo:1,bs:'long',bv:.075,cp:'pad drone',dr:'heart',dv:.7,form:'IABAC',ld2:'choir',lv2:.026,parts:{
    I:{ch:[0,0,5,4],ld:'harp',lv:.06,dr:'none',m:'0:4 3:4 2:4 1:4  0:8 r:8  5:4 4:4 3:4 2:4  1:8 -1:8'},
    A:{ch:[0,3,4,0],m:'7:8 6:4 5:4  6:6 5:2 4:8  3:4 4:4 5:4 6:4  4:16',m2:'0:16 3:16 4:16 0:16'},
    B:{ch:[5,3,1,4],ld:'choir',dr:'timp',m:'8:8 7:8  6:4 5:4 3:8  5:4 6:4 7:4 8:4  7:16',hm:1},
    C:{ch:[0,6,5,4],ld:'organ',dr:'timp',cp:'pad ens',m:'7:4 8:4 9:4 10:4  11:8 10:8  9:4 8:4 7:4 6:4  7:16',hm:1}}},
  pr_alba:{sng:1,dyn:1,bpm:86,root:55,sc:'maj',ld:'brass',lv:.055,echo:1,bs:'gallop',bv:.08,cp:'stab ens',dr:'march',dv:.85,form:'ABB',ld2:'str',lv2:.028,parts:{
    A:{ch:[3,4,0,0],ld:'str',cp:'pad arp',dr:'soft',bs:'pulse',m:'3:4 4:4 5:4 7:4  6:4 7:4 8:8  7:8 9:8  7:16'},
    B:{ch:[0,4,5,3],m:'7:3 7:1 9:4 11:4 9:4  8:3 8:1 7:4 6:8  9:3 9:1 10:4 12:4 10:4  11:8 r:8',m2:'4:16 4:16 5:16 3:16',hm:1}}}});
if(typeof ETRKN!=='undefined')Object.assign(ETRKN,{pr_saga:'La saga di Aldoria',pr_ombra:'L\'ombra di Malakar',pr_alba:'L\'alba dell\'eroe'});
