# Inizio della storia, missioni e salvataggi

Regole dell'originale (cartella `src/`, versione 10.1.2) per la fetta verticale: Storia, da soli, fino al frammento della Tana.

- **[V]** verificato sul gioco in esecuzione · **[L]** letto nel codice e non provato · **[?]** non capito.
- `file:riga` è l'ultima definizione che vale; se più pezzi si sommano sono indicati tutti. I file `8z…` stanno nelle sottocartelle di `src/`.
- Unità: secondi veri, caselle, pixel. 1 secondo vero = 1 minuto di gioco. `arr` = arrotonda al più vicino, `giù` = tronca.
- I testi non si ricopiano: tabelle in `godot/data/tables/`. Un campo `{"$code":…}` è una funzione e va riscritto a mano.
- Orari, abitanti, porte e cambi di zona sono in `mondo.md`; danni, nemici e oggetti negli altri documenti.

## 0. Il percorso in breve

| # | Momento | Cosa scatta | Stato dopo |
|---|---|---|---|
| 1 | Menu, scelta della difficoltà | `newGame` | – |
| 2 | Prologo (90,5 s) | poi `begin` | eroe nuovo, `st=0` |
| 3 | Caricamento, giro della città | solo la prima volta il giro | – |
| 4 | Re Aldric: «⚜ Accetta la missione del Re» | `story(1)` | `st=1`, `a1x.s=0` |
| 5 | Filmato del giuramento (53 s), pannello del Re | | |
| 6 | Orsino, sala del trono | ultima pagina del dialogo | `s=1` |
| 7 | Marcus, porta nord | ultima pagina | `s=2` |
| 8 | Entrare nella Foresta | da solo, all'arrivo | `s=3` |
| 9 | 6 fra goblin e arcieri, nella Foresta | al sesto | `s=4` |
| 10 | Di nuovo Marcus | ultima pagina | `s=5`, `ch.c1=1`: Tana aperta |
| 11 | Re Goblin Grugnak si arrende: risparmiarlo o finirlo | scelta | `st48.b.tana=±1`, frammento a terra |
| 12 | Raccogliere il frammento | `act` | `sh=["tana"]`, filmato (16 s) |
| 13 | Fine della fetta | obiettivo: Lia al Tempio | `s` resta 5 |

## 1. Menu principale

**La Corona di Voxel** (`corona/8zzr_corona.js:5-164`; tabella `corona.json` → `CRGEM`) [L, gemme e blocchi V]:
sei gemme a 60° l'una dall'altra. La corona gira da sola a 0,32 rad/s; il mouse sopra illumina, il clic sceglie.
Il clic sulla gemma scelta o su «Entra ▶» avvia un'animazione di 1,3 s e poi l'azione. ◀ ▶, frecce o A/D cambiano gemma;
Invio sceglie la prima o entra; Esc toglie la scelta; trascinare gira la corona (0,008 rad per pixel).

| Gemma | Porta a | Stato con un browser nuovo [V] |
|---|---|---|
| Rubino | Modalità Storia | aperta |
| Smeraldo | Tomorrow | chiusa: «🔒 Sigillata» |
| Zaffiro | – | chiusa: «💔 Spezzata · in attesa» |
| Ametista | Parco giochi (Studio) | aperta |
| Topazio | mondi dei giocatori | aperta |
| Diamante | filmati: «Prologo» e «Scene della storia» | aperta |

- Lo Smeraldo si apre se un salvataggio della Storia ha `st>=4`, o se esiste già un eroe di Tomorrow (`corona/8zzzzf_zaffiro.js:8`).
  Da chiuso mostra per 4,2 s «Tomorrow si apre a chi ha finito la Storia: sconfiggi il Re Lich Malakar nella Cittadella del Vuoto.»
- Senza WebGL2 al posto della corona ci sono le stesse voci come schede (`head.html:171`).
- «Prologo» dal menu fa vedere il filmato e torna al menu, senza creare un eroe. «Scene della storia» elenca i filmati già visti nel browser.

**Pagina della Storia** (`head.html:171-230`):

1. Nome (al massimo 14 caratteri), codice stanza (multigiocatore: fuori fetta), pulsante Aspetto.
2. **Continua**, se c'è un salvataggio: «Continua: NOME · Livello N · difficoltà · frammenti n/6 · salvato DATA» (`base/8_main2_avvio.js:3`).
3. «📤 Esporta l'eroe» e «📥 Importa un eroe» (`sistemi/8zzzy_eroe.js:71`).
4. Quattro schede di difficoltà: **la scheda è il pulsante «Nuova partita»**.
5. In fondo: Impostazioni, Novità, Comandi (apre e chiude il testo dei tasti).

**Difficoltà** (`DFS`) [V]:

| i | Nome | Vita nemici | Danni nemici | XP dai nemici | Bottino | Cadere |
|---|---|---|---|---|---|---|
| 0 | Facile | ×0,7 | ×0,6 | ×1,25 | ×1,4 | niente |
| 1 | Normale | ×1 | ×1 | ×1 | ×1 | −15% oro |
| 2 | Difficile | ×1,5 | ×1,4 | ×1,2 | ×0,9 | −25% oro |
| 3 | Incubo | ×2,2 | ×2 | ×1,5 | ×0,8 | morte permanente |

Non si cambia dopo aver cominciato. L'esperienza delle missioni **non** dipende dalla difficoltà.

**Nuova partita con un salvataggio presente** (`sistemi/8zzzv_sovrascrivi.js:48`) [L]: doppia conferma. Prima finestra «Sovrascrivere la
partita?» con nome, livello, difficoltà, oro e data (il pulsante già scelto è Annulla); poi un secondo avviso, con il pulsante bloccato
per 1,5 s, che scade dopo 12 s. Esc annulla. Il salvataggio vecchio si perde solo quando la partita nuova salva.

**Pausa** (Esc, `grafica/8zn_pausa.js`) [V]: Riprendi, Vista, Compagni, Musica, Impostazioni, Aspetto, Comandi, Salva ora, Esporta l'eroe,
Menu principale (chiede conferma, salva e torna al menu).

## 2. Creazione dell'eroe

Si scelgono solo **nome, aspetto e difficoltà**. Non esistono razze, classi o punti da distribuire.

**Nome** (`base/8_main2_avvio.js:12`) [V], in quest'ordine: togli gli spazi ai lati; se è vuoto usa il nome del salvataggio; se manca anche
quello usa «Eroe»; togli `<` e `>`; taglia a 14 caratteri. `" <Ada> della Torre Lunga "` → `Ada della Torr`. Caso limite: `<>` → nome vuoto.

**Aspetto** (`base/78_aspetto.js:4-20`; `aspetto.json`: `APK` ordine, `APO` scelte, `APD` partenza): solo estetica.

| Chiave | Scelte | Partenza | Chiave | Scelte | Partenza |
|---|---|---|---|---|---|
| `sk` pelle | 6 colori | 1 | `pa` pantaloni | 6 colori | 0 |
| `hs` capelli | 6 tagli | 1 | `ca` mantello | niente + 6 colori | 0 |
| `hc` colore capelli | 9 | 1 | `sz` corporatura | Minuta, Normale, Robusta | 1 |
| `ec` occhi | 6 | 0 | `hh` elmo | Visibile, Nascosto | 0 |
| `bd` barba | 4 | 0 | `xh` cappello di Natale | No, Sì (solo a dicembre) | 0 |
| `tu` tunica | 8 | 0 | | | |

- `sz` scala solo il modello: 0,92 / 1 / 1,08. «Casuale» tira tutto tranne `hh`.
- Valori fuori misura: `giù`, poi stretti fra 0 e il massimo; non numerici → 0.
- Si salva in `voxelia_ap` (vale per gli eroi nuovi) e dentro l'eroe (`p.ap`). In gioco si riapre con C, gratis e sempre.

**Eroe nuovo** [V] (`godot/data/world/new_game.json`): livello 1, 0 XP, 30 oro, 3 pozioni, vita 75/75, attacco 9, difesa 0, critico 5%,
zaino da 24, Pugnale (arma comune, valore 3), zona `town`, casella (35,5; 43,5), ore 08:00 del giorno 1, `st=0`.

**Formule** (`base/5_game.js:3-12`) [V per vita, attacco, XP]:

```
attacco  = arr((4 + 2·livello + valore dell'arma) × (1,25 se elisir di forza))
difesa   = arr(somma dei valori di elmo, corazza e scudo × (1,25 se elisir di pietra))
critico% = 5 + somma dei bonus      vita massima = 60 + 15·livello + somma dei bonus vita
XP per il livello dopo = arr(20 + 11,5·livello²)
```

Salire di livello: `xp −= necessari`, `livello +1`, ricalcolo, **vita piena**; si ripete finché l'XP basta.

**Vie della storia** (`storia/8zzzq_scelte.js:13-28`) [karma e resa V, effetti L]. Non si scelgono alla creazione: nascono dalle scelte.

- `karma = somma(st48.b) + stringi(somma(st48.d), −5, 5)`; `b` = +1/−1 per ogni boss, `d` = +1/−1 per ogni giorno **vero** (dilemma).
- `karma >= 3` **misericordia**: prezzi ×0,9, doni degli alleati ×1,5. `karma <= −3` **spada**: vita massima `arr(×1,06)`, prezzi ×1,1.
  Altrimenti **equilibrio**, senza effetti. Nella fetta Grugnak dà ±1 e il dilemma ±1 al giorno: servono almeno tre scelte.
- **Il Viandante**, in città vicino a (34, 36): un dilemma al giorno vero, `hs("dil48|"+giorno) mod 7` nella tabella `DIL48`.
  Effetti: `g` oro, `p` pozioni, `x` XP `giù(v × max(1, livello/4))`, `i` compra un'arma. Si rifiuta se mancano oro, pozioni o posto.
- **Casa degli alleati**, vicino a (26, 44): ogni boss risparmiato, una volta al giorno vero, dà
  `arr((80 + 15·livello) × (1,5 se misericordia))` oro e 1 pozione.

## 3. Prologo e filmati

Dati in `filmati.json` → `FILMS`. Da riscrivere a mano i campi-funzione: `fx`, `shake`, `flash`, `over`, a volte `tint` e i modelli `L`.

| id | Quando | Scene | Durata |
|---|---|---|---|
| `prologo` | a ogni «Nuova partita», prima di creare l'eroe | 11 | 90,5 s [V] |
| `giuramento` + `a1_arrivo` | con `story(1)`, uniti in un filmato solo | 5 + 2 | 39 + 14 = 53 s [V] |
| `fr_tana` | 2,2 s dopo aver raccolto il frammento | 2 | 7,5 + 8,5 = 16 s [V] |

- Durate del prologo: 9,5 · 9 · 9 · 9 · 9 · 9 · 4,4 · 4,4 · 6,2 · 9,5 · 11,5. L'ultima mostra l'eroe con l'aspetto scelto e «VOXELIA».
- `fr_tana` **non** è in `FILMS`: la fa `frFilm` (`storia/8y_film2.js:110`). Scena 1: la sala del boss, Grugnak che svanisce, testo `DLORE.tana`.
  Scena 2: `FRMEM[n−1]`, dove `n` è l'**ordine** in cui il frammento è stato trovato, con il titolo «IL RICORDO DEL FRAMMENTO · n/6».

**Regole comuni** (`storia/8y_film.js:155-240`):

- Un filmato alla volta: gli altri aspettano in coda e partono 350 ms dopo. La coda si svuota tornando al menu o cominciando un'altra partita.
- Durante il filmato il gioco è fermo (`started=0`): niente orologio, nemici o salvataggi. HUD e pannelli nascosti. I cartelli aspettano;
  dei messaggi resta solo l'ultimo, mostrato 300 ms dopo la fine.
- Alla fine: riparte il gioco, torna la musica della zona, poi si riapre il pannello di prima (testo del Re o del frammento).
- Disegno: dissolvenza di 0,6 s fra le scene; il testo comincia a 0,6 s e corre a 40 caratteri al secondo; strisce nere alte 8,5% dello
  schermo, che salgono in 1,2 s; la telecamera va da `cam[0]` a `cam[1]` con curva morbida; il titolo sta negli ultimi `tt` s (se manca 3,6).
- «Salta ▸» chiude **tutto** il filmato, non la scena.
- **Una volta per partita**: `P.fsn[id]` (`storia/8zzzzzu_atto1.js:262`). L'elenco del browser (`voxelia_film`) serve solo al menu.
- Con «scene della storia» spente (`SET.film=0`) non parte nessun filmato, nemmeno il prologo; tutto il resto succede lo stesso [V].

## 4. Entrare in partita

**Ordine di `begin`** (`base/8_main2_avvio.js:10` e le aggiunte successive): eroe vuoto → copia dei campi del salvataggio → nome →
ricalcolo → vita piena se nuovo → zona `town` → giro o benvenuto → schermata di caricamento sopra tutto.

**Schermata di caricamento** (`storia/8zr_caricamento.js:58-99`, parte alla 276) [V]:

- Titolo «Il Regno Perduto»; sotto «Una nuova leggenda comincia» oppure «Bentornato, NOME».
- Lavoro vero, a pezzi di circa 10 ms per fotogramma: disegna la zona, disegna di nuovo, **salva**, aggiorna l'HUD.
- La barra segue il lavoro, ma non passa il 97% prima del tempo minimo (1,6 s).
- Quando è pronta: riquadro «NOME · livello · zona · ora» e l'obiettivo (prime 2 righe). Si entra da soli a `max(1,6; pronto + 2,4)`.
  Un tasto o un clic entrano prima, se è pronta e sono passati 0,5 s; altrimenti «Ancora un momento: si sta caricando…» per 0,9 s.
- Dissolvenza finale 0,75 s; un consiglio diverso ogni 3,4 s. Il gioco resta fermo sotto. Non c'è con le animazioni spente (`SET.cine=0`).

**Giro della città** (`base/8_main.js:1081-1107`; `varie.json` → `TOURS`) [V]: solo la **prima volta nel browser** (`voxelia_tour`), non a
ogni eroe, e solo con le animazioni accese. 7 tappe con testo, camera e un segno a terra (`mk`).

- Durate 6,5 · 7 · 6 · 6 · 7 · 6,5 · 7 s; ogni tappa passa da sola a durata + 0,4 s. Totale misurato 49,1 s.
- La camera va alla tappa in 1,5 s. L'eroe non si muove. Pulsanti: «Avanti ▸» (all'ultima «Inizia ▸») e «Salta».
- Alla fine, o saltando, pannello «Benvenuto ad Aldoria» con i tasti. Senza giro, stesso titolo con un testo più lungo.
- 9 s dopo l'inizio, una volta per eroe e solo senza pannelli aperti: cartello «Il combattimento è cambiato» (`8zu_combattimento.js:188`).

**I tasti** (`#mhelp`): clic o WASD muovi · clic attacca, apri, raccogli, parla · R interagisci · Q pozione · Spazio area · Shift/E schivata ·
F affondo · I zaino · J missioni · K diario · M mappa · V ruota · C aspetto · H cavallo · O opzioni · B vista 3D · Esc pausa.

## 5. Lo stato della storia

| Campo | Che cos'è |
|---|---|
| `st` | 0 prima del Re · 1 giurato · 2 sei frammenti · 3 Cittadella · 4 Malakar battuto · 5 Campione. **Nella fetta solo 0 e 1** |
| `sh` | elenco dei frammenti, nell'ordine in cui si trovano (`"tana"`) |
| `a1x.s` | passo dell'Atto I, contato **su tutti i capitoli** (il capitolo 1 ha i passi 0-4) |
| `a1x.kc` | contatore del passo in corso; torna a 0 a ogni passo |
| `a1x.ch` | capitoli finiti, `{c1:1}` |
| `a1x.cu` / `.leg` | apparizioni viste / domande sulle leggende già fatte |
| `unl` | sblocchi: `rovine`, `mulino`… (vuoto nella fetta) |
| `done.tana` / `runs.tana` | vittorie / ciclo del dungeon (+1 a ogni vittoria) |
| `st48` | `{b,d,g}`: boss, dilemmi, doni |
| `fsn` | filmati visti in questa partita |

**Il giuramento** (`6_ui.js:138`, `8y_film2.js:278`, `8zzzzzu_atto1.js:95`) [V]. Il Re è in `in_castle` (7,5; 2,5). A `st=0` dice «Avvicinati, eroe.
Il regno ha bisogno di te.» e ha il pulsante «⚜ Accetta la missione del Re». Premendolo: `st=1`, pannello «La missione del Re»
(`STORY.intro`), musichetta, segni, HUD, salvataggio; poi il filmato e di nuovo il pannello. Non si può rifiutare: si può solo andarsene.
Dopo, il Re dice «Hai recuperato N frammenti su 6. Ti mancano: …».

**Il motore dei passi** (`storia/8zzzzzu_atto1.js:52-91`; dati `atto1.json` → `A1C[0]`). Con `st=0` nessun passo è attivo.

| s | Tipo | Chi / dove | Finisce quando |
|---|---|---|---|
| 0 | `talk` | Ciambellano Orsino, `in_castle` (12,5; 13,5) | si legge l'ultima pagina (3) |
| 1 | `talk` | Capitano Marcus, `town` (37,5; 3,5) | ultima pagina (2) |
| 2 | `go` | `forest` | si entra nella zona: pannello «Le tracce nel fango» |
| 3 | `kill` 6 | `goblin` o `arciere`, **solo** in `forest` | al sesto: pannello «Predoni sulla strada» |
| 4 | `talk` | Marcus | ultima pagina (1); chiude il capitolo |
| 5 | `talk` | Sacerdotessa Lia, `in_temple` (capitolo 2) | fuori fetta; prima serve `"tana"` in `sh` |

- **Parlare**: chi è atteso ha il «!» e nella sua finestra compare «📖 Atto I · La strada del sud / titolo» con «Ascolta». Il testo si
  divide in pagine sulle righe vuote: «Continua ▸», all'ultima «Fine», con `i/n`. **Solo «Fine» fa avanzare**: chiudere prima = rileggere.
- Il controllo guarda solo chi è il personaggio e se è sveglio. Orsino e Marcus ci sono e sono svegli a ogni ora [V].
- I passi non si anticipano: entrare in Foresta a `s=1` non conta; le uccisioni fatte prima di `s=3` non contano [V].
- Al passo 3 contano solo i tipi esatti `goblin` e `arciere` (non sciamani né cavalcalupi), e non quelli nella Tana [V].
  Ogni uccisione: messaggio «Sconfiggi i goblin che razziano la strada: k/6». Vale anche per le missioni secondarie insieme.
- **Avanzare**: `s+1`, `kc=0`, nota, segni, HUD, salvataggio. Se era l'ultimo passo: `ch.c1=1`, musichetta, e dopo 400 ms il cartello
  «Atto I · La strada del sud / Si apre: Tana dei Goblin». I passi non danno oro né XP.

**La Tana chiusa** [V]: finché `ch.c1` manca, toccare l'ingresso (foresta, 54,5; 52,5) dà il messaggio `A1LOCK.tana` e non si entra.
Aperta, toccarla apre prima «☠ Maledizioni» (se `SET.mal43`, acceso di partenza), poi porta a `tana@1`.

**Obiettivo mostrato** (`storyObj`; in alto sull'HUD, nel pannello J e nel caricamento) [V]:

| Stato | Testo |
|---|---|
| `st=0` | Parla con il Re Aldric nel castello (nord-ovest) |
| `s=0` | Atto I · Il Ciambellano Orsino vuole parlarti, nella sala del trono |
| `s=1` | Atto I · Parla con il Capitano Marcus, alla porta nord |
| `s=2` | Atto I · Cerca le tracce dei carri nella Foresta di Elmwood |
| `s=3` | Atto I · Sconfiggi i goblin che razziano la strada (k/6) |
| `s=4` | Atto I · Torna dal Capitano Marcus con quello che hai scoperto |
| `s=5`, senza frammento | Atto I · Recupera il frammento: Tana dei Goblin |
| `s=5`, con il frammento | Atto I · La Sacerdotessa Lia ti cerca, al Tempio della Luce |

**La bussola non indica l'obiettivo** (`base/4_render.js:1736`) [L]: segna solo N, E, S, O. Per orientarsi ci sono il testo, i segni sopra le
teste, i puntini gialli sulla minimappa per chi ha un segno, e la mappa della zona (M) con !, ?, uscite e boss.

**Segni sopra le teste** (`base/5_game.js:87`, poi `8zzzzzu_atto1.js:86`), ricalcolati ogni 0,5 s, in ordine di precedenza:
passo dell'Atto I da ascoltare `!` (vince su tutto) → Re: `!` a `st=0`, altrimenti niente → missione pronta `?` → missione da offrire `!` →
persona con cui parlare per una missione `…`. L'Ispettore Carlo (`in_gazzetta`) ha `!` da subito: è un'altra storia, fuori fetta.

## 6. Grugnak e il frammento

1. **La resa** (`8zzzq_scelte.js:32`) [V]: quando la vita arriva a 0 il boss non muore. Vita 1, smette di combattere, scritta «Si arrende!»;
   dopo 500 ms si apre la scelta. Se si chiude il pannello, colpirlo ancora lo riapre [V].
2. **Risparmialo** `b.tana=+1` o **Finiscilo** `b.tana=−1`: bottino, XP e frammento sono **uguali**. La scelta si può rifare nei cicli dopo:
   vale l'ultima. Il cartello arriva dopo 2,6 s (0,4 s se il boss era già stato giudicato).
3. **Dungeon finito** (`base/5_game.js:36`) [V]: forziere ricco, frammento accanto al boss **se non lo si ha già**, portale per la Foresta,
   `done.tana+1`, `runs.tana = ciclo+1`, salvataggio. Dopo 2,9 s: «Dungeon completato! Al prossimo ingresso si rigenererà, più forte (ciclo 2).»
4. **Il frammento** (`base/5_game.js:117`) [V]: `sh` prende `"tana"`, pannello «Frammento della Corona (1/6)» con `SHT.tana`, salvataggio,
   e dopo 2,2 s il filmato. `st` diventa 2 solo con sei frammenti. **Non dà attacco, vita o altri bonus.**
5. **L'uscita** (`sistemi/8zzm_novita.js:12`) [L] chiede sempre conferma; se restano a terra frammento, oggetti o forziere ricco, li elenca.
   Uscendo senza il frammento bisogna rifare la Tana (ciclo 2): il boss lo lascia di nuovo.

**Cadere** (`base/5_game.js:47`) [V]: vita piena, oro `giù(×0,85)` a Normale, `giù(×0,75)` a Difficile, intatto a Facile; ci si risveglia in città.
101 oro → 85 / 75. XP, oggetti e missioni restano. A Incubo il salvataggio si cancella e compare «Sei morto».

## 7. Missioni secondarie

Dati in `missioni.json` → `QT` (oro e XP sono **già** quelli ribilanciati: non applicare altre correzioni). Codice `base/5_game.js:77-89`.

| Tipo `t` | Conta |
|---|---|
| `kill`, `boss` | ogni nemico con tipo in `e`, in qualunque zona, fino a `n` |
| `col` | come `kill`, ma ogni uccisione conta con probabilità `ch` (se manca 0,55) |
| `talk` | parlare con `to` (basta aprire la finestra, anche se dorme) |
| `gat` | raccogliere la risorsa `r` dopo aver accettato |

**Offerta** (`qAvail`; ultima `storia/8zzzzzz_missioni.js:22`) [V]. Un personaggio offre niente se ha già una missione attiva o se le attive sono 5.
Altrimenti scorre il suo elenco partendo da `qi[nid]` e offre la prima che passa tutto:

- non è `once` già fatta; `lv <= livello + 1`; `req` è in `unl`;
- non è `mo1` («Il cancello sbarrato»: tolta, ora il cancello lo apre la storia);
- i suoi nemici non vivono **solo** in dungeon ancora chiusi dall'Atto I (con la Tana chiusa Gilda non offre `g1`, i ratti).

Eccezione: il Moreau offre `mo5` dal livello 3, prima del suo elenco. Si possono prendere missioni anche **prima del giuramento** [V].

**Stati**: accettata (`c=0`) → in corso → pronta (`c >= n`, `n` vale 1 se manca) → consegnata **a chi l'ha data**.

- Accettare: si aggiunge `{id,npc,c:0}` a `P.q`, `qi[nid] = (posizione+1) mod lunghezza`, cartello, segni, salvataggio.
- Consegnare: oro `arr(g × (1 + 0,06·livello))`, XP `arr(x × (1 + 0,085·livello))`, con il livello **al momento della consegna**;
  `qd[id]+1`; `unl[T.unl]=1` se c'è. Tolte le `once`, le missioni si ripetono all'infinito, a giro.
- «Abbandona» (pannello J) la toglie senza chiedere: il conto si perde e `qi` resta avanti, quindi la prossima offerta è un'altra.
- Il conto non supera `n`. Una stessa uccisione conta per tutte le missioni che la vogliono.

**Quelle che si possono finire nella fetta** (oro e XP base):

| id | Da chi, dove | Che cosa | Liv. min. | Oro | XP |
|---|---|---|---|---|---|
| `c1` | Marcus, `town` | 8 lupi | 1 | 54 | 35 |
| `c2` | Marcus | 10 goblin o arcieri | 1 | 80 | 61 |
| `c3` | Marcus | il Troll di Elmwood | 1 | 170 | 126 |
| `t1` (una volta) | Tommaso, `town` (32,5; 27,5), non di notte | parla con il gatto in `in_house2` | 1 | 36 | 26 |
| `t2` (una volta) | Tommaso | 5 slime | 1 | 36 | 26 |
| `m1` | Mira, `in_alch` | 6 gelatine dagli slime (55%) | 1 | 45 | 31 |
| `b1` | Borin, `in_smith` | 6 pellicce dai lupi (55%) | 1 | 63 | 44 |
| `g1` (dopo `c1`) | Gilda, `in_tavern` | 8 ratti: nella Tana, pochi per ciclo | 1 | 45 | 35 |
| `g2`, `g3` | Gilda | parla con Marcus / con Borin | 1 | 27 | 18 |
| `r1`, `r2` | Rosa, `in_house1` | parla con Lia / con Nino (`town` 37,5; 61,5) | 1 | 23 | 18 |
| `ab3` | Ruggero, `in_caserma` | 15 goblin o arcieri | 1 | 122 | 86 |
| `ab7` | Sindaco, `in_municipio` | parla con Gemma (`in_panetteria`) | 1 | 54 | 35 |
| `bio1` [L] | Cacciatore, `in_capanna` (Foresta) | 6 Erbe Lunari al cerchio di pietre | 1 | 120 | 90 |
| `bio2` [L] | Cacciatore | 12 slime | 1 | 90 | 70 |

«Liv. min.» tiene conto di `lv <= livello + 1`. **Si prendono ma non si finiscono** nella fetta: `c4`, `c5`, `m2`, `b2` (deserto),
`ab1`, `ab4`, `ab8` (Campi), `ab5` (Faro), `mo5` (Aldoria Vecchia), `ry1` (battaglia di Ryan).

## 8. Dialoghi

`base/6_ui.js:119` (contenuto) e `base/8_main.js:1140-1200` (finestra).

- **Aprire**: interagire ferma il personaggio, aggiorna le missioni `talk`, chiude le domande aperte, apre la finestra, fa la voce e
  avvicina la camera (1,25).
- **Contenuto, dall'alto**: ritratto, nome, mestiere, stato («! nuova missione», «missione in corso», «✔ missione pronta»), battuta,
  riquadro dell'Atto I, domande, missione (una per personaggio), pulsanti del mestiere, «Arrivederci».
- **Battuta**: una a caso, tutte con la stessa probabilità, da `NPCS[nid].ln` a ogni ridisegno. Re, Saggio e gatto hanno righe fisse.
- **Testo** a 22 ms per carattere; clic, Invio o Spazio lo completano. I tasti 1-9 scelgono i pulsanti.
- **Chi dorme**: «Zzz... dorme profondamente. Meglio tornare di giorno.» e nessun pulsante.
- **Domande** (`dialoghi.json`: `QA`, `MQ`): sempre tutte visibili, si rifanno quante volte si vuole; la risposta prende il posto della
  battuta, sotto «Hai chiesto: «…»». Il Re ne ha 7, il Moreau 4.
- **Leggende** (`A1LEG`): `malakar` al Re e al Moreau da `st=1`; `culto` agli stessi due dopo `c1`. Segnano `a1x.leg`, senza premi.
- **Umore o relazioni non esistono** in Storia: nessuna risposta cambia qualcosa. Contano solo le vie del capitolo 2.

## 9. Diario, pagine, segreti, apparizioni

- **Pagine di Malakar** (`storia.json` → `LORE`) [V]: `tana1` al piano 1, (15,5; 23,5); `tana2` al piano 2, (48,5; 9,5), al primo ciclo.
  Raccoglierle: pannello con «Pagina n/14», id in `P.lore`, salvataggio. Nessun premio.
- **Diario** (K): frammenti, dungeon (livello, ciclo, vittorie), pagine (le mancanti come «??? — si trova in …»), segreti, nemici e missioni.
- **Missioni** (J): la storia; con `st=1` anche l'elenco dei sei frammenti con il luogo; poi le missioni secondarie.
- **Segreti** (`SECD`, `base/8_main.js:404`) [posizioni V, premi L]: oggetti da leggere nelle stanze di castello, Biblioteca, Taverna, Tempio,
  Municipio, Caserma, Casinò, Osservatorio. Ognuno **+25 XP** la prima volta; tutti quelli del castello +400 oro; tutti in assoluto +1000.
  Il passaggio dietro l'arazzo (`c2`, `cas_galleria`) si apre solo dopo averlo esaminato.
- **La figura incappucciata** (`cu1`, `8zzzzzu_atto1.js:229-251`) [V]: in città fra le 17 e le 21, durante il capitolo 1. Compare sulla casella
  libera più vicina a un punto a 6,5 caselle dall'eroe, in una direzione a caso; sotto le 4 caselle sparisce, dà il messaggio e non torna.

## 10. Salvataggi

**Un solo eroe della Storia**, in `localStorage["voxelia4"]` (`base/5_game.js:181`; campi aggiunti `8zv_domare.js:122`, `8zzt_aiuti.js:6`) [V]:

```
{ v:4, name, code:"", df:0-3, t:<ms dal 1970>, gnd:{oggetti a terra per zona}, p:{…} }
```

| Gruppo in `p` | Campi |
|---|---|
| eroe | `lv xp g pot hp ap kills gt` (`gt` = minuti di gioco dall'inizio, 480 = ore 8 del giorno 1) |
| oggetti | `eq` (`w h c s`), `inv`, `bag`, `stash`, `room`, `sold`, `res`, `fish`, `rod`, `skl`; un oggetto è `{u,s,r,v,n,p,…}` |
| storia | `st sh a1x unl lore sec fsn st48 tit48 done runs hc seen kd` |
| missioni | `q` (`[{id,npc,c}]`), `qd` (`{id:volte}`), `qi` (`{nid:indice}`) |
| altri sistemi | `pets seal bst cb19 dug disc th86 iv86 vv` e, se esistono, gli altri nomi della tabella `XSV` |

I campi mai toccati **mancano** dal file. **Zona e posizione non si salvano**: «Continua» riparte sempre da Aldoria (35,5; 43,5) [V].
Il piano di un dungeon a metà si perde; oro, oggetti, conti e ora restano.

**Quando si salva**: ogni 20 s di gioco [V: 3 volte in 61 s], a ogni cambio di zona, nella schermata di caricamento, tornando al menu,
«Salva ora», chiudendo o nascondendo la pagina; e a ogni giuramento, passo, missione presa o consegnata, scelta, pagina, segreto,
frammento, dungeon finito. Mai durante i filmati. Gli oggetti a terra (`gnd`) valgono per 10 minuti veri.

**Caricare** [V]: si parte dall'eroe vuoto e si copia ogni campo **non nullo**; si danno gli `u` mancanti agli oggetti e un Pugnale a chi non ha arma.

- La difficoltà è quella salvata. Il nome è quello **scritto nel campo del menu**, se c'è: cambiarlo prima di «Continua» rinomina l'eroe.
- Unico controllo: se manca `p.a1x` (partite prima della 8.18) comincia una partita nuova, con l'avviso «Una Storia nuova».
- **Oro e livello non si controllano**: oro −5 e livello 500 vengono accettati.
- File illeggibile = nessun salvataggio. Se il browser non ha spazio, il salvataggio fallisce in silenzio.

Altre chiavi, fuori dall'eroe: `voxelia_set` impostazioni · `voxelia_ap` aspetto · `voxelia_film` filmati visti · `voxelia_tour` giro fatto ·
`voxelia_intro` · `voxelia_unl55` Tomorrow aperto · `voxelia_crown80` schegge della corona · `voxelia_dal` primo giorno di gioco (Natale).

### Il file `.voxelia-eroe.json`

`sistemi/8zzzy_eroe.js:14-68`. Nome: `voxelia_NOME_livN_storia_AAAA-MM-GG.voxelia-eroe.json`; il nome perde gli accenti, ogni gruppo di
caratteri diversi da lettere, cifre, `_` e `-` diventa `_`, quelli ai lati si tolgono: «Èroe d'Oro!» → `Eroe_d_Oro` [V].

```
{ formato:"voxelia-eroe", v:1, gioco:"10.1.2", modo:"story", esportato:<data ISO>,
  eroe:{nome,livello,difficolta}, controllo:<16 cifre esadecimali>, dati:<il salvataggio, con code:""> }
```

**Codice di controllo** sul testo compatto di `dati`, unità UTF-16 per unità UTF-16, tutto a 32 bit [V]:

```
a = 2166136261;  b = 0x811C9DC5 XOR 0x5BD1E995
per i da 0:  c = codice dell'unità i;  a = imul(a XOR c, 16777619);  b = imul(b XOR ((c + i) AND 65535), 16777619)
risultato = esadecimale(a, 8 cifre) + esadecimale(b, 8 cifre), minuscole
```

**Attenzione in Godot**: conta il testo esatto di `JSON.stringify` di JavaScript (ordine delle chiavi, `3` e non `3.0`, niente spazi, accenti e
`/` non trasformati). `dati` è l'ultimo campo: conviene calcolarlo sul pezzo di testo del file, dopo `"dati":` e senza l'ultima `}` [L].

**Controlli all'importazione, in quest'ordine** [V]; il primo che fallisce ferma tutto:

| # | Controllo | Messaggio (inizio) |
|---|---|---|
| 1 | al massimo 25 MB | Il file è troppo grande per essere un eroe di Voxelia |
| 2 | è JSON | Il file non si legge: non è un file di Voxelia o è rovinato. |
| 3 | è un oggetto con `formato` giusto | Il file non è un eroe di Voxelia. (se ha `maps` e `name`: è un mondo di Studio) |
| 4 | `v` è 1 | Il file viene da una versione più nuova del gioco (anche se `v` manca) |
| 5 | `modo` è `story` o `ow` | Il file non dice di che modalità è l'eroe. |
| 6 | c'è `dati.p` | Nel file manca l'eroe. |
| 7 | non c'è `stagione` | L'eroe di un mese stagionale appartiene a quel mondo. |
| 8 | il codice torna | Il file è stato modificato o si è rovinato… |
| 9 | `dati.v` al massimo 4 | Il salvataggio viene da una versione più nuova del gioco |
| 10 | non è Incubo | con la morte permanente non si importa (e non si esporta) |
| 11 | livello fra 1 e 9999 | I dati dell'eroe non sono validi (livello). |
| 12 | `story` senza `ow` | I dati dicono che è un eroe di Tomorrow… |

Poi il nome si taglia a 14 (se non è testo: «Eroe»). **Solo il livello è controllato**: un file con mille miliardi d'oro e codice rifatto passa [V].
Il codice serve contro i file rovinati, non contro chi bara (lo dice il commento del sorgente). Si importa solo dal menu; se c'è già un eroe,
stessa doppia conferma della partita nuova, con «Esporta prima l'eroe attuale». Dopo la scrittura si rilegge per essere sicuri.

## 11. Contraddizioni

1. **Colonne di luce.** Il consiglio del caricamento dice che «indicano dove andare»; nella Storia non ci sono (solo in Tomorrow).
2. **Lingua.** `1_core.js:21` parte in italiano, ma `lingua/9a_lingua.js` mette l'inglese di partenza e cambia una volta anche chi aveva
   l'italiano. Un browser nuovo parte in **inglese** [V].
3. **«Comincia dalla Tana».** Re, Saggio, giro della città e pannello J mandano subito alla Tana, che resta chiusa fino alla fine del capitolo 1.
4. **Messaggio della Tana chiusa**: dice di parlare con Marcus anche a `st=0` e `s=0`, quando Marcus non ha ancora niente da dire sulla storia.
5. **Borgo delle Ceneri**: il benvenuto lungo dice «chiuso: chiedi al Moreau», ma il Moreau non può aprirlo prima del capitolo 2.
6. **Ordine dei dungeon**: `docs/STORIA.md` e la missione del Re li danno come liberi; l'Atto I impone l'ordine Tana, Cripta, Piramide…
7. **I frammenti**: per il prologo caddero dal cielo e «ognuno trovò un padrone»; per il diario di Malakar li affidò lui ai mostri.
8. **La figura incappucciata** guarda «dalla fontana», ma compare vicino all'eroe, ovunque sia in città.
9. **Prologo a ogni eroe, giro della città una volta per browser**: chi ricomincia vede l'uno e non l'altro.
10. **Il Risparmiato**: giura di non fare più del male, vive ad Aldoria, e al ciclo dopo è di nuovo nella Tana.

## 12. Da sapere / non provato

- [?] Se tastiera e controller saltano i filmati: nel codice ho trovato solo il pulsante «Salta ▸».
- [L] Effetti delle vie sui prezzi e sulla vita, dilemmi del Viandante, doni degli alleati, premi dei segreti: letti, non provati.
- [L] Aspetto e animazioni della corona del menu, doppia conferma di sovrascrittura, conferma d'uscita dal dungeon.
- Le uccisioni delle prove chiamano la funzione del conteggio (`questKill`), non un combattimento vero; il boss è portato a 0 a mano.
- `cb19 iv86 vv th86 disc dug kd` appartengono ad altri sistemi: qui solo nominati. `a1x.tol` e `.np` (Tolomino, Gazzetta) non si usano.

## 13. Casi di prova

Gli stessi 40, con testi interi e file da importare, in `godot/uscite/regole/storia.json` (li rimisura `storia_casi.mjs`).
Dove non è detto: difficoltà Normale, eroe nuovo.

| id | Ingresso | Atteso (misurato) |
|---|---|---|
| S01 | nome `""` / `" <Ada> della Torre Lunga "` / `"<>"` / `"Grugnak"` | `Eroe` / `Ada della Torr` / vuoto / `Grugnak` |
| S02 | eroe nuovo | liv. 1, 30 oro, 3 pozioni, vita 75, att. 9, dif. 0, crit. 5, 32 XP al livello, `town` (35,5; 43,5), 08:00 |
| S03 | livello 2 / 3 / 5 / 10 con il Pugnale | vita 90/105/135/210 · attacco 11/13/17/27 · XP 66/124/308/1170 |
| S04 | `st=0`, tocco la Tana | resto in `forest`, messaggio `A1LOCK.tana` |
| S05 | `st=0`, parlo con Orsino | nessun riquadro dell'Atto I |
| S06 | accetto dal Re | `st=1`, `s=0`, pannello «La missione del Re» |
| S07 | `s=0`, parlo con Marcus | nessun riquadro dell'Atto I |
| S08 | ascolto Orsino fino in fondo | 3 pagine, `s=1` |
| S09 | `s=1`, entro in `forest` | `s` resta 1 |
| S10 | ascolto Marcus | 2 pagine, `s=2` |
| S11 | entro in `forest` | `s=3`, «Le tracce nel fango», obiettivo «(0/6)» |
| S12 | in `forest` uccido lupo, slime, sciamano, cavalcalupi | `kc=0` |
| S13 | in `tana@1` uccido un goblin | `kc=0` |
| S14 | in `forest` 3 goblin e 2 arcieri | `kc=5`, `s=3` |
| S15 | un altro arciere | `s=4`, `kc=0`, «Predoni sulla strada» |
| S16 | `s=4`, tocco la Tana | ancora chiusa |
| S17 | torno da Marcus | 1 pagina, `s=5`, `ch.c1`, «Atto I · Recupera il frammento: Tana dei Goblin» |
| S18 | tocco la Tana | pannello delle maledizioni |
| S19 | vita di Grugnak a 0 | vivo con vita 1, pannello di scelta, nessun frammento a terra |
| S20 | Risparmialo | `b.tana=1`, karma 1, equilibrio, frammento a terra, vittorie 1, ciclo 1 |
| S21 | raccolgo il frammento | `sh=["tana"]`, `st=1`, `s=5`, «…Lia ti cerca, al Tempio della Luce» |
| S22 | premio di `c1` a livello 1 e 5 · `c2` a 2 · `c3` a 3 (oro/XP) | 57/38 e 70/50 · 90/71 · 201/158 |
| S22 | premio di `m1` e `t1` a livello 1 · `ab3` a 4 (oro/XP) | 48/34 e 38/28 · 151/115 |
| S23 | offerte: Marcus liv. 1 con `qi` 0 e 3 · Moreau liv. 1 e 3 · Gilda prima e dopo `c1` | `c1`, `c1` · niente, `mo5` · `g2`, `g1` |
| S24 | accetto `c1` | `q=[{id:"c1",npc:"marcus",c:0}]`, `qi.marcus=1`, Marcus non offre altro |
| S25 | uccido 10 lupi | conto 8, pronta |
| S26 | consegno `c1` a livello 1 con 0 XP | +57 oro, livello 2, 6 XP, `qd.c1=1`, prossima `c2` |
| S27 | 5 missioni attive | Gilda non offre niente |
| S28 | cado con 101 oro, Facile / Normale / Difficile / Incubo | 101 / 85 / 75 / salvataggio cancellato |
| S29 | salvo in `forest` | chiavi `v name code df t gnd p`, `v=4`, niente zona né posizione |
| S30 | salvo in `forest` con `s=3`, `kc=4`, 1234 oro, continuo | in `town`, `s=3`, `kc=4`, 1234 oro |
| S31 | salvato «Prova», nel campo «Altro», continuo | l'eroe si chiama «Altro» |
| S32 | salvataggio senza `a1x` | partita nuova: `st=0`, 30 oro, avviso |
| S33 | codice di `""` / `"a"` / `"Voxelia"` / `"È già"` | `811c9dc5dacd7450` / `e40c292ca26de923` / `9a0a0e21b251afb3` / `26dc6d37bcb7c3ce` |
| S34 | importo: buono · oro enorme con codice rifatto · nome lungo | accettati (il nome è tagliato a 14) |
| S34 | importo: rotto · `v:2` · oro cambiato · Incubo · livello 0 | rifiutati, con i messaggi 2, 4, 8, 10, 11 |
| S35 | nuova partita senza saltare | prologo 90,5 s |
| S36 | giuramento | 53 s, 7 scene, poi «La missione del Re» |
| S37 | primo frammento | parte dopo 2,2 s, dura 16 s |
| S38 | caricamento senza toccare niente | dissolvenza da 2,5 s, lunga 0,75 s |
| S39 | giro senza toccare niente | tappe a 0 · 6,9 · 14,4 · 20,9 · 27,3 · 34,8 · 41,7 s, fine a 49,1 s |
| S40 | 61 s di gioco fermo | 3 salvataggi |
