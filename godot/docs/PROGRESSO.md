# Progresso

## Dove siamo
- **Tappa 0 · Fondamenta** e **Tappa 1 · Estrazione dei dati**: fatte (23 dicembre 2026).
- **Tappa 2 · Direzione artistica**: fatta. Scelta **la Bottega**, su delega dell'autore: regole in `docs/ARTE.md`.
- **Tappa 3 · Fetta verticale**: completa e provata (24 dicembre 2026). **Punto STOP: la gioca l'autore.** Finché non dà il via non si comincia la tappa 4.

## Per cominciare
Dopo aver scaricato il repository: `npm ci` nella cartella principale, `GODOT_BIN` in `godot/.env.local`, poi `node godot/tools/prepara.mjs` (importa e
costruisce i modelli, circa mezzo minuto). **Per giocare**: aprire il progetto in Godot e premere F5.

Musiche e suoni nuovi si confrontano con gli originali aprendo `scenes/audio/confronto.tscn` e premendo F6.

## Cosa funziona
- **La partita intera**: menu con la Corona, eroe nuovo, prologo, Aldoria con abitanti e orari, castello e giuramento, Foresta di Elmwood, due piani della
  Tana, Re Goblin Grugnak, frammento, uscita, salvataggio e ripresa dal menu.
- **Combattimento**: catena di tre colpi, colpo caricato, affondo, capriola, schivata perfetta, bersaglio bloccato, cerchi rossi e frecce che avvisano.
  Danni, vita, esperienza e bottino sono confrontati con numeri misurati sull'originale.
- **Interfacce**: zaino con l'eroe che indossa le cose, botteghe, forgia, baule, dialoghi con ritratto, missioni, diario, mappa, pausa, impostazioni.
  Inglese e italiano; tastiera, mouse e controller; scritte fino al 160%; correzione dei colori per daltonici.
- **Salvataggi** con versione, copia di riserva, importazione ed esportazione di `.voxelia-eroe.json`.
- **Audio**: solo il campione. Tre brani a strati (menu, Aldoria, Grugnak) e venti suoni di combattimento.
- Dati: 138 zone, 12 dungeon, 216 personaggi, 113 nemici, 130 missioni, 55 filmati, dalla versione 10.1.2. Quando ne esce una nuova: unire `main` in
  `remake` e rilanciare `estrai.mjs`.

## Come si prova
- `node godot/tools/prova.mjs`: tutte le prove, in circa un minuto e un quarto.
- `node godot/tools/giocata.mjs`: un controller simulato gioca la fetta dal menu all'uscita della Tana.
- `node godot/tools/foto.mjs nome`: fotografa una scena.
- `node godot/tools/esporta.mjs --verifica`: prepara lo zip per chi prova, in `godot/build/` (Windows a 64 bit, con le istruzioni dentro), e gioca la fetta nel gioco
  esportato. Lo zip porta nel nome il commit da cui nasce. Non è firmato: Windows avvisa al primo avvio. Usa la stessa cartella dei salvataggi dell'editor.

## Misure
Partita vera a 1080p con abitanti e interfaccia, caricabatterie attaccato (`foto.mjs gioco --zona=town --ora=9 --tappa=2 --qualita=2 --misura=3`),
fotogrammi al secondo:

| | Piazza | Foresta | Tana |
|---|---|---|---|
| RTX 5060 portatile, qualità alta | 116 | 144 | 88 |
| RTX 5060 portatile, media | 165 | 216 | 159 |
| RTX 5060 portatile, leggera | 222 | 289 | 230 |
| Radeon 860M integrata, alta | 17 | | |
| Radeon 860M integrata, media | 39 | | |
| Radeon 860M integrata, leggera | 63 | 83 | 72 |

Il traguardo (60 nella piazza) è raggiunto con la qualità alta sulla RTX e con quella leggera sulla grafica integrata. A batteria i numeri calano circa della metà
sulla RTX. Due momenti del prologo scendono a 51 e 59.

## Provvisorio
**Combattimento.** Le abilità speciali delle armi e le lezioni di Maestro Dino sono spente. Gli elisir di Mira sono nascosti: il combattimento non conosce gli effetti
a tempo. Le essenze non si conservano, le chimere funzionano in parte, la maledizione «fragile» non c'è, la Minaccia del Regno nemmeno. Con dodici armi il colpo
arriva un po' dopo il gesto. Nella capriola alabarda, falcione e katana sfiorano il suolo.

**Mondo.** Le zone fuori dalla fetta e i luoghi segnati «più avanti» sono chiusi. Le porte della città non si aprono a vista e le bancarelle di notte non si coprono.
Mancano la grotta segreta, gli oggetti del culto da leggere, il sogno del Saggio, la canzone di Lino, il premio finale del Re, il Serraglio e gli eroi di Tomorrow.
Quartiere vecchio, deserto e ghiacci dei filmati sono quinte. La gemma dei filmati mostra solo il prologo.

**Interfacce.** Mancano il touch, il cammino con un clic, i tasti da riassegnare, la mappa del regno e un pulsante del controller per il diario (si apre dalla pausa).
La finestra dei file del sistema, per importare un eroe, non è mai stata provata a mano.

**Audio.** Foresta, Tana prima del boss e filmati sono muti; finestre e menu non hanno suoni; mancano gli spari. **Nessuno ha ancora ascoltato il campione**: ci sono solo
misure. Il resto della musica aspetta il giudizio dell'autore.

**Aspetto.** Con la vista da dietro, nei corridoi stretti restano pezzi di roccia ai bordi del foro. Il controller fisico non è stato provato: le prove usano pulsanti simulati.

## Da decidere con l'autore
- **Difficoltà**: un pilota automatico che non schiva cade circa una volta al minuto nella Tana, uno che schiva la finisce con una caduta o nessuna. I numeri sono quelli
  dell'originale. Va bene così?
- **Contraddizioni della storia**, da chiarire prima della tappa 4 (`docs/STORIA.md` dell'originale, parte 3): due «settimi», la Corona distrutta e poi riusata, chi ha
  appiccato l'incendio, due Aldric il Primo.
- Trovate in questa tappa:
  - il prologo, il diario di Malakar e il Re («Mio fratello l'ha spezzata») raccontano in tre modi chi ha rotto la Corona;
  - il Saggio manda alla Tana quando è ancora chiusa;
  - la leva parla del compagno anche a chi è solo;
  - Dino insegna i tasti 1–4 e i consigli del caricamento citano il tasto J, le colonne di luce e il Colosseo, che qui non ci sono o possono cambiare;
  - «affare del giorno» e «saldi» abbassano anche quello che Ulrico paga;
  - i testi delle difficoltà non dicono che nei dungeon i nemici crescono fino a 1,3 volte, né del bonus di esperienza;
  - il mantello promette sei colori, la tabella ne ha dieci;
  - lo scettro del Re brilla, ma la regola è bagliore solo su magia e fuoco.
- **Contenuti tolti dal gioco** ma ancora nel codice (modalità Dimensioni, vecchia arena del Cuore, vecchio prologo): fuori dal conto, salvo richiesta.
- Altare della cappella, obelischi e altari di fiamma non compaiono mai neanche nell'originale. Copiato com'è.

## Dipendenze aggiunte
Solo per rifare l'audio, in `tools/audio`: `wasm-media-encoders` 0.7.0 (MIT) e `@wasm-audio-decoders/ogg-vorbis` 0.1.20 (MIT). Il gioco non ne ha bisogno. Campioni CC0,
elencati in `audio/LICENZE.md`. Nessun addon di Godot.

## Prossimo passo
Aspettare il giudizio dell'autore su fetta e campione audio. Poi la tappa 4, la storia.

## Sul PC dell'autore
I modelli di esportazione di Godot 4.8 ci sono solo per Windows a 64 bit. Quelli per web, Linux e telefoni si scaricano alla tappa 8.
