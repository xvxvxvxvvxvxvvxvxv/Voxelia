# Estrazione dei dati dall'originale

`estrai.mjs` apre `voxelia.html` in un browser nascosto, comincia una partita e legge i contenuti dalla memoria del gioco:
valgono i numeri del gioco **in esecuzione**, non quelli scritti nei sorgenti (molti si correggono all'avvio).

```
node godot/tools/estrai/estrai.mjs              riscrive tutto (circa 20 secondi)
node godot/tools/estrai/estrai.mjs --verifica   non scrive: dice se i file sul disco sono ancora quelli giusti
node --test godot/tools/estrai/estrai.test.mjs  conta tutto con un codice indipendente e confronta (fa parte di prova.mjs)
```

Serve `npm ci` nella cartella principale (Playwright). Lanciato due volte dà gli stessi file, byte per byte: data ferma al
15 giugno 2026, ore 10, caso con seme fisso, niente rete, niente Natale. Se qualcosa non torna **non scrive niente**.

## Chi fa che cosa

| File | Compito |
|---|---|
| `gioco.mjs` | Apre il gioco sempre nello stesso modo |
| `pagina.js` | Gira dentro la pagina: trasforma la memoria del gioco in dati |
| `estrai.mjs` | Divide il lavoro fra sei pagine e scrive i file |
| `regole.mjs` | Cerca nei sorgenti le funzioni che cambiano vita, forza, oro o esperienza, per l'elenco nel rapporto |
| `rapporto.mjs` | Scrive `RAPPORTO.md`, `report.json` e `INDICE.md`; si ferma se manca una spiegazione |
| `globali.json` | Ogni variabile globale del gioco: che cos'è e se si estrae |
| `funzioni.json` | Le funzioni dentro le tabelle: che cosa fanno e che cosa diventano nel remake |
| `nascosti.json` | I contenuti scritti dentro le funzioni, senza una tabella |
| `varianti.json` | I momenti della storia: come arrivarci |
| `modelli.json` | Come ottenere i modelli che non stanno in una tabella |
| `leggi.mjs`, `conta.js`, `estrai.test.mjs` | La prova |

## I file

Tutto sta in `godot/data/`. Il gioco legge direttamente `data/world` e `data/tables`; `data/models` serve solo a costruire i modelli e resta fuori dall'esportazione.

| File | Che cosa c'è |
|---|---|
| `INDICE.md` | Ogni tabella e in quale file sta |
| `RAPPORTO.md`, `report.json` | Che cosa non è un dato, riga per riga |
| `counts.json` | I numeri: zone, nemici, missioni… |
| `tables/<argomento>.json` | Le tabelle con il loro nome originale (`E`, `NPCS`, `QT`…) |
| `models/<categoria>.json` | I modelli a blocchi |
| `world/zones/<zona>.json` | Le zone di una partita nuova |
| `world/geometry/<zona>.json` | Com'è disegnata la zona nell'originale, casella per casella |
| `world/variants.json`, `world/variants/<zona>.json` | Come cambiano le zone con la storia |
| `world/dungeons.json` | Di che pezzi è fatto ogni dungeon |
| `world/new_game.json` | Il salvataggio di una partita appena cominciata |
| `world/sample_hero.json` | Un eroe di livello 14 con lo zaino pieno, fatto dalle funzioni del gioco: serve a provare le interfacce finché non c'è una partita vera |
| `../i18n/game.en.po` | I testi in inglese; la chiave è la frase italiana, `{0}` e `{1}` le parti che cambiano |
| `../tests/data/dungeon_floors.json` | I piani di dungeon con cui si prova `DungeonGenerator` |

### Segni speciali

- `{"$model": "nemico/lupo"}`: un modello di `models/nemico.json`.
- `{"$code": "PR55.ⓐ", "$result": …}`: qui c'era una funzione, spiegata nel rapporto. `$result` è quello che restituisce o disegna.
- `{"$set": […]}`, `{"$map": [[chiave, valore]…]}`, `{"$regex", "flags"}`, `{"$list": […], "$props": {…}}` (elenco con proprietà).

- `"$variants": {"0.85": …}` accanto a `$result` (muri dello Studio): le altre forme che il caso può dare, con il valore di `h` da cui compaiono.

Negli elenchi `globali.json`, `funzioni.json`, `nascosti.json` e `varianti.json`: `removed` dice che la cosa è nel codice ma è stata tolta dal
gioco, e quando; `partial` che nei dati c'è un momento solo di qualcosa che si muove.

### Modelli

```
{"blocks": [[x, y, z, larghezza, profondità, altezza, "#colore", luce, angolo, trasparenza]…],
 "kind": "h", "groups": {"hd": [5, 6], "bd": […], "al", "ar", "ll", "lr"}, "gesture", "female", "top", "note"}
```

`x`, `y`, larghezza e profondità in **caselle** (1 = 1,6 m); `z` e altezza in **pixel** (1 = 5 cm). In metri:
`Vector3(x * 1.6, z * 0.05, y * 1.6)`. Luce (1 se manca) oltre 1,16 vuol dire che il blocco brilla. L'angolo è in radianti
intorno al centro del blocco. `groups` dice di quale parte dello scheletro è ogni blocco. I modelli della Corona hanno anche
`materials` (0 oro, 1 velluto, 2 gemma, 3 perla, 4 pietra, 5 scintilla) e `gems`.

### Zone

`cella = y * lato + x`. `terrain` è una riga di cifre per ogni `y` (0 pavimento, 1 muro, 2 acqua o lava, 3 edificio, 4 sentiero,
6 decorazione che blocca, 8 tappeto, 9 vuoto). `decor` va da codice a celle, `building_cells` da numero di edificio a celle.
Le entità tengono i nomi dell'originale: `k` tipo (`npc`, `en` nemico, `po` porta o portale, `ch` forziere…), `px` e `py` posto,
`n` nome, `m` modello, `to` dove porta, `building` a quale edificio appartiene.

`geometry`: `pieces` sono gruppi di blocchi (al posto del colore c'è il numero in `palette`), ogni pezzo una volta sola.
`floors` e `objects` sono tratti `[quante caselle, pezzo, quante, pezzo…]`, con -1 dove non c'è niente; `buildings` ed `entities`
un pezzo per voce. `night` è come cambiano di notte, `moving` quali si muovono, `lights` le luci `[x, y, z, raggio in pixel, "r,g,b", forza]`.

`definition.lv0` è il livello della zona, `definition.lv` quello dei nemici per un eroe di livello 1 (il gioco li alza di 2, e di più se l'eroe
è più forte): per le formule si parte sempre da `lv0`. Dove `lv0` non c'è, il livello non cambia. `index.json` porta il livello della zona.
`pier` (solo al Porto) elenca le caselle d'acqua coperte da assi di molo. Le zone elencate in `report.json` alla voce `rerolled` cambiano a ogni
ingresso: il loro file è un esemplare.

### Momenti della storia

`variants.json` dice quando succede ogni momento, che cosa cambia nel salvataggio (`state`) e, zona per zona, quale stato usare.
`variants/<zona>.json` ha gli stati: solo le **differenze** dalla zona di una partita nuova (`terrain` e `decor` per cella, con `""`
per una decorazione tolta; `entities` con `removed`, `added` e `changed`).

### Dungeon

I piani si generano (`scripts/world/dungeon_generator.gd`). `dungeons.json` elenca per ogni dungeon gli esemplari di muri,
pavimenti (`pavimento <stile>`), arredi (`arredo <codice>`), scale, torce e forzieri, tutti modelli di `models/dungeon.json`. Quelli con
una `note` nell'originale non si vedono.
