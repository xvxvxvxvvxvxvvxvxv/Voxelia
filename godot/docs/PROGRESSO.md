# Progresso

## Dove siamo
- **Tappa 0 · Fondamenta**: fatta (23 dicembre 2026).
- **Tappa 1 · Estrazione dei dati**: fatta (23 dicembre 2026). Numeri in `data/counts.json`, righe non estratte in `data/RAPPORTO.md`.
- **Tappa 2 · Direzione artistica**: in corso.

## Cosa funziona
- Il progetto si apre senza errori, anche da una copia pulita. `node godot/tools/prova.mjs` lancia tutte le prove.
- Comandi per tastiera, mouse e controller, controllati da una prova. Tema minimo con un font nostro.
- Impostazioni (lingua, dimensione del testo, daltonismo) con salvataggio e valori rovinati gestiti.
  La correzione dei colori per daltonici è solo un valore salvato: non cambia ancora niente a schermo.
- Modalità foto: `node godot/tools/foto.mjs base`.
- Dati: 138 zone, 12 dungeon, 216 personaggi, 113 nemici, 130 missioni, 55 filmati, 112 brani, 14.835 testi inglesi. Come sono fatti: `tools/estrai/LEGGIMI.md`.
- Generatore dei dungeon identico all'originale (10 ms a piano).

## Cosa manca
- Gli autoload di eventi, stato della partita, salvataggi, audio e scene nascono quando servono (tappa 3).
- La schermata iniziale è **provvisoria**: dice solo che il progetto è vivo.

## Problemi noti
- `game.en.po` si carica in 218 ms: andrà dietro la schermata di caricamento.
- Nei dungeon l'altare della cappella, gli obelischi e gli altari di fiamma non compaiono mai, neanche nell'originale: la regola che tiene liberi i corridoi centrali li scarta sempre. Copiato com'è, da decidere.
- `docs/STORIA.md` (parte 3) ha contraddizioni fra i testi: due «settimi», la Corona distrutta e poi riusata, chi ha appiccato l'incendio, due Aldric il Primo. Da chiarire con l'autore prima della tappa 4.
- Mancano sul PC ffmpeg (serve alla tappa 3 per l'audio) e i modelli di esportazione di Godot (tappa 8).
