# Voxelia in Godot 4.8 — regole di lavoro

Remake di **Voxelia – Il Regno Perduto**. L'originale (JavaScript, un solo HTML) sta nella radice del repository.
Storia, testi, mappe e numeri restano quelli; cambiano motore, aspetto, sensazione in mano, interfacce, musiche e suoni.

**All'inizio di ogni sessione** leggi `docs/PROGRESSO.md`, poi `docs/DECISIONI.md` e `docs/ARTE.md`.
**Alla fine** aggiorna `docs/PROGRESSO.md`: cosa funziona, cosa manca, problemi noti, prossimo passo.

## Git
- Si lavora solo sul branch **`remake`**. Mai commit, push o merge su `main`: ogni push su `main` ripubblica il server vero e
  la pagina di itch.io. Niente pull request verso `main` e niente force push, a meno che lo chieda l'autore.
- Prima di ogni commit: `git branch --show-current`. Commit piccoli, in italiano; push alla fine di ogni tappa.
- Si scrive solo in `godot/`. I file dell'originale (`src/`, `voxelia.html`, `server.js`, `plugins/`, `docs/`, `releases/`)
  sono da leggere: non si modificano e non si spostano.
- Mai password, chiavi o token. `godot/.env.local` (con `GODOT_BIN`) resta fuori dal repository.

## Comandi
```
node godot/tools/prova.mjs                      tutte le prove (importazione, GDScript, strumenti, avvio, copia pulita)
node godot/tools/prova.mjs --solo=parola        solo le prove GDScript che contengono «parola»
node godot/tools/foto.mjs nome[,nome]           fotografa una scena (--lingua= --dimensioni= --cartella= --compatibile)
"$GODOT_BIN" --headless --path godot --import   importa e fa vedere gli errori
```
`GODOT_BIN` si legge da `godot/.env.local`. Per un dubbio sulle API: `"$GODOT_BIN" --headless --doctool <cartella fuori dal
progetto>` scrive il riferimento esatto delle classi. Godot 4.8 è più recente di quello che ricordi: controlla.

## Editor aperto
- L'editor può sovrascrivere una scena cambiata da fuori: prima di toccare un `.tscn` aperto avvisa, oppure usa gli
  strumenti MCP dell'editor.
- A mano solo scene piccole. Mappe e modelli li generano gli script a partire dai dati.
- Mai modificare a mano `.godot/`, i file `.import` e gli UID. I `.uid` vanno nel repository.

## Codice
- **GDScript con tipi statici ovunque**: i tipi mancanti sono errori (impostazioni del progetto). Niente C#.
- Commenti e documenti in italiano, nomi nel codice in inglese.
- **Dati separati dal codice**: i JSON di `data/` escono da `tools/estrai/`; non si ricopiano contenuti a mano.
- **Composizione**: componenti piccoli condivisi da eroe, nemici, compagni e personaggi. Macchine a stati per combattimento e IA.
- **Pochi autoload**: eventi, stato della partita, salvataggi, audio, scene, impostazioni.
- **Logica separata dalla grafica**: danni, statistiche, missioni e generazione si provano senza scene.
- **Generazione deterministica** da un seme (dungeon, oggetti unici, Tomorrow).
- **Salvataggi** con versione e migrazioni.
- **Rete** dietro un'interfaccia: il gioco da solo non ne dipende.
- **Nessun testo nel codice**: inglese (predefinito) e italiano dal sistema di traduzioni, in `i18n/`. I testi nuovi hanno una
  chiave (`backpack.title`); quelli dell'originale usano come chiave la frase italiana.
- Le scene non scrivono dimensioni del testo: usano le varianti del tema, altrimenti «Dimensione del testo» non le ingrandisce.

## Misure
- 1 casella = 1,6 m = 32 voxel da 5 cm. Dal gioco originale: `Vector3(x * 1.6, z * 0.05, y * 1.6)`.
- Terreno: 0 pavimento, 1 muro, 2 acqua o lava, 3 edificio, 4 sentiero, 6 erba con decorazione, 8 tappeto, 9 vuoto.
  Si cammina su 0, 4 e 8.
- Gruppi dello scheletro: `hd` testa, `bd` busto, `al`/`ar` braccia, `ll`/`lr` gambe.

## Aspetto
- Un **diorama vivo** con **una sola densità di voxel (5 cm)**. Modelli rifatti ma riconoscibili dalla sagoma.
- Mai due facce sullo stesso piano, mai pezzi che si attraversano: è il difetto peggiore dell'originale.
- Bagliore solo su magia e fuoco. Ogni scena deve restare bella anche senza nebbia volumetrica e SDFGI (Compatibility).
- Interfacce con un solo `Theme`, da mouse, tastiera, controller e touch, focus sempre visibile, da 1280×720 al 4K.
  Niente tema predefinito di Godot, niente pannelli tutti uguali con bordo dorato, niente emoji come icone.
- Obiettivo: 60 fps a 1080p nella piazza di Aldoria. Si misura e si scrive il numero, non si stima.

## Prima di dire «funziona»
1. Errori: diagnostica dell'IDE e importazione senza messaggi.
2. Prove: `node godot/tools/prova.mjs`. Prima si scrive la prova e la si vede fallire.
3. Occhi: `foto.mjs`, e **guardare** le immagini (sagome, facce che si attraversano, testo tagliato, contrasto).
4. Gioco: uno script che gioca il percorso toccato e controlla lo stato finale.
5. Numeri uguali all'originale: stesso eroe, stessa arma, stesso nemico, stesso danno.

Se un controllo fallisce si cerca la causa: non si spegne la prova e non si allarga la tolleranza.

## Con l'autore
- Si parla in **italiano**. Le scelte tecniche si prendono da soli e si scrivono in `docs/DECISIONI.md`, una riga con il motivo.
  Si chiede solo se cambia l'esperienza di gioco o se non si può tornare indietro.
- Una cosa provvisoria si dichiara provvisoria. Se due testi dell'originale si contraddicono si segnala, non si inventa.
- Nessun addon senza dire a cosa serve, che licenza ha e se dichiara la compatibilità con la 4.8 (vedi `docs/CREDITI.md`).
- Solo contenuti originali, di Voxelia o con licenza libera annotata. Campioni audio annotati in `audio/LICENZE.md`.

## Tappe
0 fondamenta · 1 dati · 2 direzione artistica **STOP** · 3 fetta verticale **STOP** · 4 storia · 5 attività · 6 multigiocatore ·
7 Tomorrow **STOP prima di cominciare** · 8 Studio ed esportazioni.
