/* ================= 10.0: ATTO III · LE REALTÀ ASSIMILATE E L'OMBRA =================
   Chi entra dalla crepa viene da realtà che l'ombra ha già preso: pezzi di mondi diversi, senza più un nome.
   - a3_cav: il cavaliere di un'altra realtà (armatura nera, crepe viola);
   - a3_sold: il soldato di una realtà moderna (giaccone, elmetto, un fucile spento usato come mazza);
   - a3_mago: il mago spezzato (tiene metà di un bastone, la veste che si sfalda in cubi);
   - a3_spet: lo spettro del vuoto (veloce, quasi trasparente);
   - a3_corr: il boss corrotto delle Aldorie del «e se...» (il Ciambellano, l'Abominio, la Regina di Pietra, Aldric
     con l'Occhio aperto), più piccolo, uno alla volta;
   - a3_ombra: l'ombra con l'occhio rosso, il boss dell'atto. Tre fasi: i tentacoli e le realtà evocate (fase 1), l'occhio
     si apre e colpisce lontano (fase 2, sotto i 2/3 della vita), l'ombra si sfalda e corre (fase 3, sotto 1/3).
   I modelli sono voxel come quelli del gioco. */
Object.assign(E,{
  a3_cav:{n:T88('Cavaliere di un\'altra realtà','Knight from another reality'),hp:300,at:20,xp:160,sp:1.7,r:1.4,cd:1.2,ag:12,m:hum('#1a1420','#c8b8a8',1.1,[6,'#6a2a8a'])},
  a3_sold:{n:T88('Soldato di una realtà moderna','Soldier from a modern reality'),hp:240,at:18,xp:140,sp:2,r:1.3,cd:1,ag:12,m:hum('#4a5a3a','#d8b898',1,[4,'#3a4a2a'])},
  a3_mago:{n:T88('Mago spezzato','Broken mage'),hp:220,at:24,xp:170,sp:1.6,r:4,cd:1.6,ag:13,rng:'#c8a8ff',m:hum('#3a1a5a','#c8b8d8',1,[5,'#1a0a2a'])},
  a3_spet:{n:T88('Spettro del vuoto','Void wraith'),hp:160,at:16,xp:120,sp:2.6,r:1.2,cd:.9,ag:14,m:hum('#2a1a3a','#8a7aa8',.95,[3,'#120a1a'])},
  a3_corr:{n:T88('Re corrotto di un\'Aldoria perduta','Corrupted king of a lost Aldoria'),hp:900,at:30,xp:700,sp:1.5,r:1.8,cd:1.4,ag:14,slam:1,m:hum('#5a1a2a','#e0c8a8',1.4,[7,'#d4af37'])},
  a3_ombra:{n:T88('L\'ombra','The shadow'),hp:9000,at:44,xp:12000,sp:1.5,r:3,cd:1.3,ag:20,boss:1,slam:1,rng:'#ff2a2a',sum:'a3_spet',m:kraken('#0a0610',2.4)}});
