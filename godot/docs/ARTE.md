# Direzione artistica: la Bottega

**Scelta il 23 dicembre 2026.** L'autore ha lasciato decidere («Decidi tu»). Le altre due proposte, la Vetrata e l'Arazzo, sono nel commit `339eb76`
con foto e confronto.

![Piazza](arte/bottega_piazza.webp) ![Zaino](arte/bottega_zaino.webp) ![Dungeon](arte/bottega_dungeon.webp)

**Idea**: Voxelia è un plastico su un banco da falegname. Obiettivo lungo, fuoco corto, luce di finestra. È il «diorama vivo» preso alla lettera: spiega
perché il mondo è fatto di cubetti e perché lo si guarda dall'alto.

Dal vivo: `scenes/art/gallery.tscn`, F6. T per piazza o dungeon, I per lo zaino, tasto destro e rotella per la camera.
In foto: `node godot/tools/foto.mjs piazza,zaino,dungeon --lingua=it`.

## Il mondo
- Ogni luogo è **un plastico**: i bordi si vedono, poggiano su una base di legno, e la base sul banco. I dungeon sono plastici segati a metà.
- **Ogni regione ha il suo materiale di taglio** (`cut_color`) e la sua luce: così si riconosce prima ancora di leggere il nome.
  Deciso: Aldoria e Tana, legno `c39a68`. Le altre si decidono alla loro tappa.
- Una sola densità di voxel, 5 cm. Un voxel appartiene a un solo pezzo: niente facce sullo stesso piano e niente pezzi che si attraversano.
- Bagliore solo su magia e fuoco.
- **I cerchi per terra sono degli attacchi** e, tratteggiati, di quello che si può usare. Nessun pavimento ha cerchi o anelli luminosi: chi combatte li scambierebbe per un avviso.
- Quello che copre l'eroe si apre: all'aperto resta il ceppo degli alberi, nei dungeon e con lo zaino aperto si toglie tutto fino al suolo.

## Luce e obiettivo
- Di giorno la luce entra da una finestra: sole caldo `ffe2b8` da sinistra, ombre larghe, ombra fredda `b9c4d8`.
- **La Bottega è calda per natura.** Paura e lutto si costruiscono con la luce, non con un'altra materia: finestra chiusa, una sola lampada, banco al buio.
- **Il fuoco corto è per guardare, non per combattere.** In combattimento e in movimento la zona nitida copre tutto quello che può colpire l'eroe.
- **Filmati e Cuore della Corona** prendono la luce della Vetrata: sole basso, aria che si vede, camera vicina. Solo la luce: materia e interfaccia restano queste.
- Ogni scena deve restare bella anche con il renderer leggero, senza nebbia e senza sfocatura.

## Interfacce
- **Oggetti veri, non pannelli.** Ogni schermata è una cosa che può stare su quel banco: vita a cubi che si tolgono, obiettivo su un cartellino, zaino in una
  cassetta a scomparti, equipaggiamento legato all'eroe con fili rossi, scelta a segno di matita. Botteghe, missioni, mappa: cassetti, cartellini, plastici.
- **Colori**: betulla `e6c794`, noce `6b4530`, cartoncino `cfa873`, feltro `2f5a45`, rosso `c23b2c`, senape `e0a63a`, azzurro `2f6f8f`, gesso `f3eee2`,
  ottone `d9a441`.
- **Caratteri**: Averia Serif Libre per i titoli, Alegreya Sans per il resto. Testo scuro su carta.
- La rarità ha un colore **e** una forma (cerchio, rombo, triangolo, stella, spade incrociate per l'Arena); meglio e peggio una freccia piena in su e una
  vuota in giù. Così si leggono anche senza distinguere i colori.
- Accanto a ogni comando il simbolo del dispositivo in uso; il punto scelto sempre visibile.
- Le misure sono pensate in 16:9. In una finestra più larga o più alta i pezzi restano attaccati ai loro bordi e i fondi si allungano; provato da 4:3 a 21:9.

## Quanto costa
Piazza a 1080p con abitanti e interfaccia, caricabatterie attaccato: RTX 5060 portatile 116 fps in qualità alta, Radeon 860M integrata 63 in qualità leggera.
La tabella intera è in `docs/PROGRESSO.md`.
