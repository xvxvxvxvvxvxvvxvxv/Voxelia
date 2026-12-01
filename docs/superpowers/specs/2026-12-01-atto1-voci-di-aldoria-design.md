# Atto I · Le voci di Aldoria — progetto

## Perché

Oggi la Storia è piatta: arrivi, parli con Aldric e vai a prendere sei frammenti in qualsiasi ordine. Si vuole una
storia che si sviluppi con i personaggi di Aldoria, i dungeon che si aprono andando avanti nella storia, tre leggende
che preparano tutto quello che viene dopo (il culto, il Vuoto, i Fondatori) e un nemico nascosto: il Culto dell'Occhio.

## Obiettivi

- Prima del Re Lich, una catena di **missioni principali**: ogni dungeon si apre solo finendo il capitolo che lo
  precede.
- Missioni con i **personaggi della città**: allargano la lore di Aldoria e non sono "uccidi 10 lupi".
- **Tre leggende** raccontate da Aldric, che le liquida come voci di strada, e da altri personaggi (il Moreau, Viola,
  Tolomeo, Ada, Oreste), ognuno con la sua versione.
- **Il Culto dell'Occhio**: nemico nascosto, pericolosissimo, quasi sconosciuto. Una o due apparizioni per capitolo,
  come se seguisse ogni mossa dell'eroe. I suoi obiettivi restano un mistero.
- **Il Palazzo di Tolomino** ad Aldoria Vecchia: l'inventore della tecnologia eldoriana (magia più scienza). Dentro
  si scopre che il culto ha trovato il modo di cambiare la storia, con un portale e un uomo misterioso.
- **Nuovo finale dell'Abominio**: entrano il Ciambellano e il culto. L'Abominio divora il Ciambellano, ne prende
  l'aspetto e parte la battaglia finale segreta.
- **Vero finale riscritto**: Aldric viene arrestato, il Ciambellano non c'è più.

## Fuori dal progetto

- Gli obiettivi del culto e chi è l'uomo misterioso: si aggiungono negli aggiornamenti dopo. Qui si semina e basta.
- L'Atto II, il Cuore della Corona e Tomorrow non cambiano, a parte le righe che citano il Ciambellano arrestato.

## Da evitare

- Missioni-riempitivo senza storia.
- Spiegare il culto: deve restare un mistero.

## Approcci

- **A · Missioni nel sistema di oggi** (`QT`): veloce ma piatto, e non chiude i dungeon. Scartato.
- **B · Fasi nuove in `P.st`**: tocca tutto il codice che legge `P.st` e i salvataggi. Scartato.
- **C · Capitolo a passi come l'Atto II** ✅ scelto. Un file nuovo, `src/storia/8zzzzzu_atto1.js`, con il suo stato
  nel salvataggio, i dialoghi, le apparizioni, la porta dei dungeon e il diario. `P.st` resta com'è.

## La storia, capitolo per capitolo

*(È una mia proposta: si corregge prima del piano.)*
Ogni capitolo ha: chi dà la missione → 2–4 passi → una leggenda o un pezzo di lore → un'apparizione del culto → il
dungeon che si apre.

| # | Capitolo | Personaggi | Cosa succede | Culto | Si apre |
|---|---|---|---|---|---|
| 1 | **La strada del sud** | Araldo, Re Aldric, Ciambellano Orsino, Capitano Marcus | Giuramento. Il Ciambellano ti dà il benvenuto (troppo gentile). Marcus: i goblin rapiscono i carrettieri sulla strada di Elmwood; segui le tracce fino alla Tana. | Al tramonto un incappucciato ti guarda dalla fontana e sparisce. | Tana dei Goblin |
| 2 | **Le campane della notte** | Sacerdotessa Lia, Vecchia Ada, il Moreau | Di notte i morti del cimitero si alzano. Veglia notturna con Lia. Ada e il Moreau raccontano la **leggenda del culto**. | Candela nera accesa nella tua stanza al motel, con un biglietto: «Ti vediamo». | Cripta Dimenticata |
| 3 | **Le stelle di Khem** | Astronomo Tolomeo, Archivista Oreste, Mercante Amir | Tolomeo cerca un astrolabio perduto nel deserto. Oreste mostra registri "riordinati dal Ciambellano" e racconta la **guerra dei Fondatori**. | Oreste trova le pagine sui Fondatori strappate la notte dopo. | Piramide di Khem |
| 4 | **Chi torna dal Vuoto** | Veterano Bruno, Esploratrice Ilva, Re Aldric | Il figlio di Bruno è tornato dal Vuoto "diverso": parla di un mondo che crolla su se stesso. Lo cerchi ai Picchi. **Leggenda del Vuoto** («sciocchezze, giusto?» dice Aldric). | Il figlio sparisce nella neve; restano orme che finiscono nel nulla. | Caverne di Cristallo |
| 5 | **Il metallo che pensa** | Fabbro Borin, Capomastro Ettore | Alle cave Ettore trova un ingranaggio eldoriano che si muove da solo. Borin ci forgia la protezione dal fuoco per la Fucina. Primo nome: **Tolomino**. | Il culto ruba l'ingranaggio di notte: inseguimento in città, l'incappucciato svanisce in una nube. | Fucina Infernale |
| 6 | **La ballata dei Fondatori** | Cantastorie Viola, Guardiano Anselmo, Ammiraglio Corvo | La luce del faro si spegne: qualcuno l'ha sabotata. Viola canta la ballata (la terza versione dei Fondatori). | La lanterna era stata spenta con la cera nera del culto. | Abisso Sommerso |
| 7 | **La Corona riforgiata** | Re Aldric, Ciambellano | Con i sei frammenti il Ciambellano chiede di portarli lui al Re. Aldric racconta l'ultima storia: "vecchi libri dicono che la Corona nasconde qualcosa di peggio". Forgia. | Nella sala del trono, fra le guardie, c'è un incappucciato. | Cittadella del Vuoto |

**Le tre leggende** (voci in `QA` per Aldric, prima del Campione, e per gli altri personaggi):

- **Il culto dell'Occhio del Ciambellano**: voci di strada per rovinare la reputazione di Orsino, "ormai parte della
  famiglia reale".
- **Il Vuoto**: chi ci finisce torna diverso e dice di aver visto futuri in cui il mondo crolla. "Sciocchezze, giusto?"
- **La guerra dei Fondatori**: oltre mille anni fa i Fondatori, che costruirono la Corona, si fecero la guerra. Alcune
  civiltà finirono in rovina, altre crebbero. Non si sa perché la Corona fu creata. Ogni re l'ha usata per proteggere
  Aldoria, ma vecchi libri dicono che nasconde qualcosa di peggiore.

**Accordo con la lore di oggi (mia proposta):** i Fondatori fecero le sei gemme. Mille anni fa Brunilde, per il
Prefetto Aldric, le fuse nei sette cuori del sigillo. Così Atto II e Fondatori non si contraddicono.

## Il Palazzo di Tolomino

- Una zona nuova ad Aldoria Vecchia: un palazzo in rovina a più stanze (laboratorio, biblioteca, osservatorio
  crollato, la sala del portale spento).
- Contiene i **segreti del culto**, un elenco a parte: non contano per la verità, che resta legata ai 27 segreti.
  - Tolomino, la tecnologia eldoriana.
  - Gli appunti sul portale.
  - Il culto che "ha trovato il modo di cambiare la storia".
  - L'uomo misterioso, senza nome, che li ha portati attraverso il portale.
- Si raggiunge quando Aldoria Vecchia è aperta (missione mo5 del Moreau). Il capitolo 5 la cita.

## La battaglia finale

1. Le cinque fasi di oggi restano.
2. All'inizio della fase 4 (la testa) entrano il Ciambellano e 4–6 membri del culto: combattono contro di te,
   "per l'Occhio".
3. Battuti i membri del culto, il Ciambellano si getta verso l'Abominio, che lo divora vivo. Breve scena.
4. **Fase segreta**: *il Ciambellano dell'Occhio*, l'Abominio con l'aspetto di Orsino. Attacchi nuovi: le sue
   parole, le catene, le anime del culto.
5. Quando cade, del Ciambellano resta solo la veste (mia proposta: non si sa se è morto o scappato).
6. Vero finale (`ENDC`): Aldric arrestato da solo, "il Ciambellano non fu mai trovato".
   Nella scena dell'arresto c'è un filmato nuovo: **la prima pagina del giornale di Aldoria** (si legge a schermo).
   Il titolo è l'arresto di Aldric, con tutte le accuse: i cancelli chiusi con la gente dentro, più di mille
   scomparsi, la verità nascosta, il silenzio comprato, il fratello incolpato. Intorno, altre notizie della città
   (il Ciambellano scomparso, la Cripta di nuovo tranquilla, notizie di mercato e del porto, un trafiletto strano
   sul culto). La pagina resta anche nel Diario, da rileggere.
7. Si aggiornano le righe che dicono "Con lui, il Ciambellano" (il vero finale, le risposte di Malakar e di Aldric
   deposto, l'Atto II se lo cita).

## Come funziona (le decisioni)

- **Stato**: `P.a1 = {s, ch:{}, cu:{}, leg:{}}`: il passo, i capitoli finiti, le apparizioni viste, le leggende
  ascoltate.
- **Dungeon chiusi**: l'ingresso di un dungeon (`po` verso un `DG` dello `SHARDS`, più la Cittadella) controlla il
  capitolo. Se è chiuso, un messaggio dice chi cercare.
- **Salvataggi vecchi** (deciso): l'aggiornamento obbliga a ricominciare la Storia da zero. Le partite della Storia
  di prima della 8.18 non si aprono più: un avviso lo spiega e propone una partita nuova. *Mia proposta:* restano le
  cose che valgono per tutto il gioco (le schegge della Corona, Tomorrow già sbloccato, le partite di Tomorrow, i
  mondi di Studio), perché non sono della Storia.
- **Mondo condiviso**: segue la stessa regola dell'Atto II (`th86Mode()`). Nel mondo condiviso i dungeon restano
  aperti.
- **Apparizioni**: un incappucciato che si vede da lontano e sparisce quando ti avvicini, legato a zona, ora del
  giorno e capitolo. Si vede una volta sola.
- **Filmati**: uno breve per l'inizio (capitolo 1) e uno per la scena del Ciambellano divorato. Si usano il motore e
  `FLIST` di oggi.
- **Diario**: il capitolo si legge sotto l'orologio, nel Diario (K) e nella Cronaca, come l'Atto II.
- **Pannello sviluppatore**: una scheda "Atto I" per saltare a ogni passo, aprire o chiudere i dungeon, far partire
  ogni apparizione e la fase segreta.
- **Inglese**: ogni testo nuovo passa per una coppia italiano-inglese, come `T88`.
- **Versione**: 8.18.0, con il changelog in italiano e in inglese, il README e `docs/STORIA.md` aggiornati.

## Lasciato a chi costruisce

- I dialoghi parola per parola, i nomi dei membri del culto, la pianta del Palazzo di Tolomino, i numeri della
  battaglia (vita e danni, bilanciati con `tools/bilancia.js`).
