# Direzione artistica

**Da scegliere.** Tre direzioni, tutte fatte in Godot con lo stesso mondo, gli stessi modelli e gli stessi dati: cambiano luce, materia,
camera e interfaccia. Quando l'autore sceglie, qui resta solo quella scelta, con le sue regole complete.

Dal vivo: scena `scenes/art/gallery.tscn`, F6. Tasti 1, 2, 3 per la direzione, T per piazza o dungeon, I per lo zaino (Esc lo chiude), tasto destro
per girare la camera, rotella per avvicinarla. Con il controller lo zaino si apre con la croce a sinistra e si chiude con B. In foto: `node godot/tools/foto.mjs bottega_piazza,vetrata_zaino,arazzo_dungeon --lingua=it`.

## 1 · La Bottega (consigliata)

![Piazza](arte/bottega_piazza.webp) ![Zaino](arte/bottega_zaino.webp) ![Dungeon](arte/bottega_dungeon.webp)

- **Idea**: Voxelia è un plastico su un banco da falegname. Obiettivo lungo, fuoco corto, luce di finestra. I dungeon sono plastici
  segati a metà: il taglio della roccia mostra il legno.
- **Interfaccia**: oggetti veri, non pannelli. La vita è una fila di cubi che si tolgono, l'obiettivo un cartellino, lo zaino una cassetta a
  scomparti con gli oggetti in 3D, l'equipaggiamento legato all'eroe con fili rossi; la scelta è un segno di matita.
- **Colori**: betulla `e6c794`, noce `6b4530`, cartoncino `cfa873`, feltro `2f5a45`, rosso `c23b2c`, senape `e0a63a`, azzurro `2f6f8f`, gesso `f3eee2`, ottone `d9a441`.
- **Caratteri**: Averia Serif Libre per i titoli, Alegreya Sans per il resto.
- **Punti deboli**: è calda per natura, quindi paura e lutto (l'Abominio, l'Atto III) vanno costruiti con la luce. In combattimento il fuoco corto va
  allargato: nel dungeon il goblin in basso è già sfocato.

## 2 · La Vetrata

![Piazza](arte/vetrata_piazza.webp) ![Zaino](arte/vetrata_zaino.webp) ![Dungeon](arte/vetrata_dungeon.webp)

- **Idea**: comanda la luce. Sole basso, aria che si vede, pietra bagnata, camera vicina: la più spettacolare.
- **Interfaccia**: vetro colorato e piombo, illuminato da dietro. Lo zaino è un rosone con l'eroe al centro; il colore del vetro è la rarità.
- **Colori**: notte `0b0d1e`, zaffiro `2456d6`, rubino `d8202c`, topazio `f09a1c`, smeraldo `1f9e5a`, ametista `8a3fd1`, scritte `f4ecd8`.
- **Caratteri**: Grenze Gotisch per i titoli, Ysabeau Office per il resto.
- **Punti deboli**: è la più pesante e senza nebbia volumetrica perde parte del suo carattere. Il rosone non si adatta a elenchi lunghi: botteghe,
  missioni e telefono chiederebbero un'altra forma.

## 3 · L'Arazzo

![Piazza](arte/arazzo_piazza.webp) ![Zaino](arte/arazzo_zaino.webp) ![Dungeon](arte/arazzo_dungeon.webp)

- **Idea**: il mondo è tessuto. Vista quasi senza prospettiva, luce a gradini, diciotto tinte di lana e un tratteggio dove due tinte si incontrano.
- **Interfaccia**: un fregio ricamato lungo il bordo basso, con stemmi per le abilità; lo zaino è un telo millefiori che si tesse dal basso.
  Un punto è 3×3 pixel, le scritte restano nitide.
- **Colori**: robbia `b8402f`, guado `3f6f90`, reseda `e6b64e`, verde `67894a`, lana `f0e6cc`, noce `3a2c22`.
- **Caratteri**: Jacquard 24 per i titoli, Jersey 25 e Jersey 20 per il resto.
- **Punti deboli**: è la più lontana dal «diorama vivo». La palette corta rende simili le regioni, e la trama fitta può stancare su uno schermo piccolo.

## Confronto

Fotogrammi al secondo a 1080p nella piazza, con abitanti e interfaccia (`foto.mjs --misura`), portatile con RTX 5060 e Radeon 860M:

| | Bottega | Vetrata | Arazzo |
|---|---|---|---|
| RTX 5060, Forward+ | 80 | 59 | 174 |
| RTX 5060, renderer leggero (web) | 160 | 87 | 168 |
| Radeon 860M integrata, Forward+ | 15 | 13 | 36 |

Con il caricabatterie attaccato: a batteria la RTX si ferma a 30 in tutte e tre. Il traguardo è 60 a 1080p: sulla scheda dedicata Bottega e
Arazzo ci stanno, la Vetrata è un soffio sotto. Sulla grafica integrata nessuna ci arriva: qualunque sia la scelta, alla tappa 3 serve un livello
di qualità più leggero.

## Perché la Bottega

1. È il «diorama vivo» del progetto preso alla lettera: spiega perché il mondo è fatto di cubetti e perché lo si guarda dall'alto.
2. Si legge meglio: sagome pulite, oggetti grandi e in 3D, testo scuro su carta.
3. Regge tutto il gioco. Ogni regione è un altro plastico, con il suo materiale di taglio; botteghe, missioni e mappa diventano cassetti,
   cartellini e fogli senza inventare un'altra lingua.
4. Costa il giusto e resta bella anche sul renderer leggero.

Due prestiti possibili, se piacciono: la **luce della Vetrata** per i filmati e per il Cuore della Corona, l'**Arazzo** per la mappa del mondo.

## Vale per tutte

- Una sola densità di voxel, 5 cm. Un voxel appartiene a un solo pezzo: niente facce sullo stesso piano e niente pezzi che si attraversano.
- La rarità ha un colore **e** una forma (cerchio, rombo, triangolo, stella, spade incrociate per l'Arena); meglio e peggio una freccia piena in su e una
  vuota in giù. Così si leggono anche senza distinguere i colori.
- Bagliore solo su magia e fuoco.
- Accanto a ogni comando il simbolo del dispositivo in uso; il punto scelto sempre visibile.
- Le misure sono pensate in 16:9. In una finestra più larga o più alta i pezzi restano attaccati ai loro bordi e i fondi si allungano; provato da 4:3 a
  21:9.
