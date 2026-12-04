/* ================= 9.2 · LE MUSICHE DEL VOXELIAVERSE =================
   Sei brani nuovi, scritti con il sistema di musiche del gioco (BSONG, come le musiche degli edifici):
   la Riva secca, la guerra fra le realtà (il prologo), e uno per ogni Aldoria del «e se...».
   Ogni battuta vale 16; ogni parte ha tante battute quanti accordi. */
Object.assign(TRK,{
  // la Riva secca: frigio, archi lontani e un bordone, come vento in un letto di fiume vuoto
  vv_riva:BSONG({bpm:60,root:50,sc:'phr',ld:'str',lv:.05,echo:1,bs:'long',bv:.08,cp:'pad drone',form:'AABA',parts:{
    A:{ch:[0,1,0,6],m:'0:8 1:8  4:6 3:2 1:8  0:4 1:4 3:4 1:4  0:16'},
    B:{ch:[3,1,5,0],m:'4:6 5:2 4:8  7:8 5:8  4:4 3:4 1:8  0:12 r:4'}}}),
  // la guerra fra le realtà: minore armonico, ottoni e tamburi di marcia
  vv_guerra:BSONG({bpm:120,root:52,sc:'hm',ld:'brass',lv:.045,bs:'gallop',bv:.1,cp:'stab',dr:'march',dv:1,fill:1,form:'AABA',parts:{
    A:{ch:[0,5,3,4],m:'0:4 0:2 0:2 4:4 0:4  5:4 4:2 2:2 0:8  0:4 0:2 0:2 7:4 5:4  4:6 6:2 4:8'},
    B:{ch:[5,3,4,0],m:'7:4 9:4 11:4 9:4  7:6 5:2 4:8  5:4 7:4 9:6 7:2  11:8 7:8'}}}),
  // il trono del Ciambellano: minore, flauto e campane, un villaggio che aspetta da vent'anni
  vv_ciamb:BSONG({bpm:84,root:55,sc:'min',ld:'flute',lv:.044,echo:1,bs:'long',bv:.07,cp:'pad bell',dr:'soft',dv:.6,parts:{
    A:{ch:[0,5,3,4],m:'4:4 3:4 2:4 0:4  1:6 2:2 0:8  4:4 5:4 7:6 5:2  4:8 r:8'},
    B:{ch:[3,0,5,4],m:'7:6 6:2 5:4 4:4  3:8 1:8  2:4 4:4 5:4 4:4  0:16'}}}),
  // la Regina di Pietra: dorico, archi gravi e un cuore che batte sotto i pozzi
  vv_pietra:BSONG({bpm:70,root:57,sc:'dor',ld:'str',lv:.05,echo:1,bs:'long',bv:.09,cp:'ens pad drone',dr:'heart',dv:1,parts:{
    A:{ch:[0,3,0,4],m:'0:8 2:8  3:8 2:4 0:4  4:6 3:2 2:8  0:16'},
    B:{ch:[5,3,1,0],m:'7:8 6:4 4:4  5:8 3:8  4:4 2:4 1:4 2:4  0:12 r:4'}}}),
  // Thalassa sommersa: lidio, violino da festa, ma con il mare sotto
  vv_thal:BSONG({bpm:104,root:60,sc:'lyd',ld:'fiddle',lv:.038,bs:'shanty',bv:.08,cp:'strum',dr:'light',dv:.7,form:'AABB',parts:{
    A:{ch:[0,1,4,0],m:'0:2 2:2 4:2 7:2 6:4 4:4  5:2 4:2 2:4 0:8  2:2 4:2 7:2 9:2 8:4 7:4  6:4 4:4 2:8'},
    B:{ch:[3,4,1,0],m:'9:4 8:2 7:2 6:8  7:4 6:2 4:2 2:8  4:4 6:4 7:4 9:4  7:12 r:4'}}}),
  // la città degli occhi chiusi: frigio, lento, un flauto che non trova la nota
  vv_occhi:BSONG({bpm:66,root:48,sc:'phr',ld:'flute',lv:.042,echo:1,bs:'long',bv:.08,cp:'pad drone',dr:'heart',dv:.8,form:'AB',parts:{
    A:{ch:[0,1,0,1],m:'0:12 1:4  0:8 r:8  4:4 5:4 4:4 1:4  0:16'},
    B:{ch:[6,1,5,0],m:'7:8 8:8  7:4 5:4 4:8  5:4 4:4 1:8  0:12 r:4'}}})});
