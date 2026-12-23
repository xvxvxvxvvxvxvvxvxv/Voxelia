# Progresso

## Dove siamo
- **Tappa 0 · Fondamenta**: fatta (23 dicembre 2026).
- **Tappa 1 · Estrazione dei dati**: fatta (23 dicembre 2026) e ricontrollata.
- **Tappa 2 · Direzione artistica**: tre direzioni pronte (23 dicembre 2026), **in attesa della scelta dell'autore**. Vedi `docs/ARTE.md`.

## Per cominciare
Dopo aver scaricato il repository: `npm ci` nella cartella principale, `GODOT_BIN` in `godot/.env.local`, poi `node godot/tools/prepara.mjs` (importa e
costruisce i modelli, circa mezzo minuto). Le direzioni si guardano aprendo `scenes/art/gallery.tscn` e premendo F6.

## Cosa funziona
- `node godot/tools/prova.mjs` lancia tutte le prove, compresa l'apertura di una copia pulita.
- Comandi per tastiera, mouse e controller. Impostazioni (lingua, dimensione del testo, daltonismo) con salvataggio e valori rovinati gestiti.
- Dati: 138 zone, 12 dungeon, 216 personaggi, 113 nemici, 130 missioni, 55 filmati, 112 brani, 14.835 testi inglesi. Formato in `tools/estrai/LEGGIMI.md`.
  Il pannello sviluppatore dell'originale ne prova 167: sono le stesse, più i 36 piani dei dungeon e meno le 7 che salta (`mare`, `cuore80`, `dim_*`).
- I dati vengono dalla versione 10.1.2, quella di `main` il 23 dicembre 2026. La 10.1.3, ancora su un ramo suo, cambia solo il pannello sviluppatore.
  Quando esce una versione nuova: unire `main` in `remake` e rilanciare `estrai.mjs`.
- Generatore dei dungeon identico all'originale (10 ms a piano).
- Modelli a voxel: 331, da `tools/voxel/`. Piazza di Aldoria con edifici, bancarelle, fontana e abitanti; Tana dei Goblin.
- Tre direzioni complete su piazza, dungeon, HUD e zaino: filtri, ordine, confronto, equipaggiamento, blocco. Mouse, tastiera e controller provati con
  eventi veri; finestre da 4:3 a 21:9.
- Tutto si vede anche con il renderer leggero (`foto.mjs --compatibile`).

## Misure
Piazza a 1080p con abitanti e interfaccia, `foto.mjs --misura=3`, fotogrammi al secondo:

| | Bottega | Vetrata | Arazzo |
|---|---|---|---|
| RTX 5060 portatile, Forward+ | 80 | 59 | 174 |
| RTX 5060 portatile, renderer leggero | 160 | 87 | 168 |
| Radeon 860M integrata, Forward+ | 15 | 13 | 36 |

**Si misura con il caricabatterie attaccato.** A batteria la RTX si ferma a 30 esatti in tutte e tre le direzioni, anche se la scheda video lavora solo
12,5, 18 e 5,8 ms: è un tetto messo da fuori, quasi certamente dal driver NVIDIA. Il renderer leggero scende a 93, 58 e 93; la Radeon non cambia.

## Provvisorio
- Eroe e abitanti hanno solo la posa ferma. Nello zaino l'eroe non cambia aspetto quando si equipaggia qualcosa.
- Nella piazza mancano le insegne grandi, i portali e il fumo dei camini. Le altre parti della città ci sono ma non sono rifinite.
- Dei dungeon c'è solo il kit della Tana; gli altri undici temi arrivano con la tappa 4.
- L'obiettivo mostrato è sempre lo stesso testo, anche nel dungeon. «Getta» e «Distruggi» non ci sono ancora.
- Nello zaino i filtri si cambiano anche con LB/RB o Pag su/giù, ma a schermo non è ancora scritto.
- Disposizione per telefono e touch non fatta. Gli ingrandimenti del testo oltre il 100% non sono stati controllati in queste tre interfacce.
- La correzione dei colori per daltonici è solo un valore salvato: non cambia ancora niente a schermo.
- La schermata iniziale dice solo che il progetto è vivo.

## Problemi noti
- **Grafica integrata**: nessuna direzione arriva a 60. Serve un livello di qualità più leggero (tappa 3).
- `game.en.po` si carica in 218 ms: andrà dietro la schermata di caricamento.

## Da decidere con l'autore
- La **direzione artistica**.
- Nei dungeon l'originale mette **colonne che bloccano il passo ma non si vedono** (e isole sospese invisibili): è un difetto nato nella 8.9. Mostrarle o toglierle?
- **Altare della cappella, obelischi e altari di fiamma** non compaiono mai neanche nell'originale: la regola che tiene liberi i corridoi li scarta sempre. Copiato com'è.
- **Contenuti tolti dal gioco** ma ancora nel codice (modalità Dimensioni, vecchia arena del Cuore, vecchio prologo): fuori dal conto, salvo richiesta.
- `docs/STORIA.md` (parte 3) ha contraddizioni fra i testi: due «settimi», la Corona distrutta e poi riusata, chi ha appiccato l'incendio, due Aldric il
  Primo. Da chiarire prima della tappa 4.

## Prossimo passo
1. L'autore sceglie; la scelta si scrive in `docs/ARTE.md` e le altre due direzioni si tolgono dal progetto, con i loro font.
2. Tappa 3, la fetta verticale. Prima cosa: la forza dei nemici e il danno, con una prova che li confronta con l'originale (regole in `data/RAPPORTO.md`).

## Mancano sul PC
ffmpeg (tappa 3, audio) e i modelli di esportazione di Godot (tappa 8).
