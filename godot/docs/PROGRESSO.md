# Progresso

## Dove siamo
- **Tappa 0 · Fondamenta**: fatta (23 dicembre 2026).
- **Tappa 1 · Estrazione dei dati**: in corso.

## Cosa funziona
- Il progetto si apre senza errori, anche da una copia pulita. `node godot/tools/prova.mjs` lancia tutte le prove.
- Comandi per tastiera, mouse e controller, controllati da una prova. Tema minimo con un font nostro.
- Impostazioni (lingua, dimensione del testo, daltonismo) con salvataggio e valori rovinati gestiti.
  La correzione dei colori per daltonici è solo un valore salvato: non cambia ancora niente a schermo.
- Modalità foto: `node godot/tools/foto.mjs base`.

## Cosa manca
- Gli autoload di eventi, stato della partita, salvataggi, audio e scene nascono quando servono (tappa 3).
- La schermata iniziale è **provvisoria**: dice solo che il progetto è vivo.

## Problemi noti
- Mancano sul PC ffmpeg (serve alla tappa 3 per l'audio) e i modelli di esportazione di Godot (tappa 8).
