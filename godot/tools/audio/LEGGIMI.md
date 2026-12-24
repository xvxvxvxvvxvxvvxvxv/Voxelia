# Fabbrica dell'audio

Dallo spartito al file che il gioco suona, in Node e senza programmi da installare a parte. Un comando solo:

```
node godot/tools/audio/rifai.mjs
```

La prima volta installa il codificatore OGG (`npm ci`) e scarica i campioni in `godot/uscite/campioni/` (circa 750 MB, fuori dal repository), controllando grandezza e sha256.
Poi scrive `godot/audio/musica`, `godot/audio/suoni`, `godot/audio/catalogo.json` e le tabelle di `godot/docs/AUDIO.md`. Con i campioni già scaricati ci mette circa un minuto e
mezzo; un brano da solo fra 13 e 24 secondi (misurato su questo computer).

| Comando | Che cosa fa |
|---|---|
| `rifai.mjs --solo=menu,parata` | rifà solo quei brani e quei suoni |
| `rifai.mjs --misure` | non rifà niente: misura i file che ci sono e riscrive tabelle e catalogo |
| `rifai.mjs --originale` | registra anche l'originale (circa due minuti e un quarto; serve Playwright, come per `tools/estrai`) |
| `campioni.mjs --aggiorna` | dopo aver aggiunto uno strumento o un pacchetto: rifà l'elenco dei campioni |
| `inventario.mjs` | riscrive in `docs/AUDIO.md` l'inventario di quello che suona in `src/` |
| `node --test godot/tools/audio` | le prove (non servono né campioni né `node_modules`) |

Lo stesso spartito dà sempre lo stesso file: il caso viene da un seme.

## Spartiti (`spartiti/*.json`)

- `bpm`, `tonica` (nota MIDI), `scala`, `stanza` (il riverbero: sala, piazza, grotta, stretta), `seme`.
- `strati` e `stati`: ogni strato diventa un file; uno stato dice quali strati si sentono e a che volume (LUFS).
- `parti`: strumento (da `strumenti.json`), `volume` in dB, `pan`, `riverbero` in dB, `eq`, `strato`.
- `sezioni`: `battute`, `dinamica` da…a (0…1: cambia forza e timbro insieme), `accordi` (una battuta fra due `|`, `R:8 5:8` per il basso), `canto` e, per ogni parte, che cosa suona:
  `canto`, `accordo`, `figura`, `basso`, `colpi` (sedici segni per battuta: `x` forte, `o` piano, `.` niente), `registro`, `forza`, `db`.
- Il canto si scrive come nell'originale, `grado:sedicesimi`. In più: `!` accento, `'` staccato, `r` pausa, oppure il nome della nota (`A4:4`).
- `originale` in una sezione è la parte di `TRK` che deve combaciare: se cambia una nota la prova fallisce.
- Uno strumento con `"ottava": null` non è ancora stato misurato e il programma si ferma: nelle raccolte certe note hanno il nome un'ottava sotto.

## Ricette dei suoni (`suoni/suoni.json`)

La descrizione dei campi è nella prima riga del file. Ogni strato pesca da un pacchetto, da uno strumento o da una sintesi. `volume` è il momento più forte in LUFS. `altezza`, `casoVolume` e
`voci` non cambiano il file: dicono al gioco quanto variarlo a ogni ascolto e quanti se ne sentono insieme.

## Come funziona

`motore/`: `partitura` (spartito → note), `campionatore` (note → suono: intonazione misurata, giri alternati, forza, note allungate), `stanza` (riverbero), `mixer` (piazza, somma, limitatore),
`brano`, `suoni`, `volume` (LUFS, picco vero, escursione), `ogg`, `wav`, `zip`. Un brano è calcolato su un anello: quello che esce dalla fine rientra dall'inizio.
I file scaricati sono dati di altri: gli archivi si leggono in memoria e i nomi che contengono non diventano mai percorsi.
