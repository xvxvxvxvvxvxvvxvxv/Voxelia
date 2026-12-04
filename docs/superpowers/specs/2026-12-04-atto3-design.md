# Atto III · La guerra delle realtà (10.0.0) — design

## Intento
Chiudere la storia di Voxelia con una guerra da film: tutte le realtà contro chi le distrugge e le assimila, i
personaggi di sempre che combattono accanto all'eroe, tre morti che pesano, la rivelazione del nemico e un finale aperto
(«Continua»). Filmati, musiche e scene «con il budget della Marvel».

## Obiettivi
- L'Atto III segue il salvataggio della Storia: parte dopo il finale del Voxeliaverse (`P.vv.fin`).
- Il nemico è **l'ombra con l'occhio rosso** del prologo del Voxeliaverse. Quando cade, sotto c'è **il Viandante**
  (quello dei dilemmi in piazza), che è **l'uomo senza forma**: la stessa persona. Ci ha giudicati per tutto il gioco.
- **I compagni combattono davvero** accanto all'eroe: Malakar, Aldric, Elara, Lia, Ugo e i boss risparmiati (alleati).
- Muoiono **Ugo** (tra le braccia dell'eroe, con un addio vero: c'è stato dal giorno zero), **Aldric** (salvando il
  fratello Malakar) e **il piccolo Tommaso** (segue l'eroe di nascosto per essere coraggioso; niente di crudo).
- Alla fine le **7 gemme** (le sei della Corona e la settima del Voxeliaverse) si fondono nel **cristallo Phobes**.
- Titoli di coda, poi la scena dopo i titoli: i funerali dei caduti; l'eroe sul trono oscuro nel vuoto che fa girare
  il cristallo come una moneta, in attesa; nero; «Continua».

## Non obiettivi
- Il prequel dei Fondatori (verrà dopo).
- Una modalità separata dal menu: l'Atto III è nel salvataggio della Storia.
- Il multigiocatore dell'Atto III (si gioca da soli; con altri giocatori in stanza i filmati restano propri come oggi).

## Anti-obiettivi (sarebbe un fallimento anche se funziona)
- Una guerra che si guarda e basta: le battaglie devono essere giocate, con i compagni che colpiscono davvero.
- Morti frettolose: ognuna ha il suo filmato, le sue parole e un segno dopo (i funerali, Aldoria cambiata).
- Il Viandante svelato prima della fine: fino all'ultimo colpo è solo «l'ombra».
- Perdere un negozio o una missione per sempre perché il personaggio è morto.

## Vincoli
- Codice in `src/atto3/` con i modelli già usati (motore dei passi del Voxeliaverse, FILMS, BSONG, `T88` per l'inglese,
  `XSV.add`), stile del progetto (estensioni per avvolgimento).
- Si attiva solo nella Storia (`th86Mode()`), non in Tomorrow né con Aldoria Open World.
- Tutti i testi in italiano e in inglese.

## Approcci (scelto: A)
- **A — Motore dei capitoli del Voxeliaverse + tre novità** (compagni che combattono, zone nuove, filmati più grandi).
  Riusa un motore che funziona già; la guerra si gioca. *Scelto.*
- **B — Quasi tutto a filmati**, battaglie solo a ondate senza compagni. Più rapido, ma la guerra si guarda.
- **C — Modalità separata dal menu.** Scartata: l'Atto III deve continuare il salvataggio.

## La storia, passo per passo (`P.a3.s`)
**Cap. 1 · La crepa**
1. Filmato *La crepa*: in Aldoria la terra trema, la piazza della fontana si spacca, la fontana crolla, tutto intorno
   va in pezzi; al centro si apre una crepa con un portale. Ne esce l'uomo senza forma.
2. Parla con l'uomo senza forma, alla crepa: «È il momento. Raduna tutti.»
3. Le prime ondate escono dal portale (nella piazza): sconfiggile.

**Cap. 2 · Il raduno**
4. Re Malakar, nel castello. 5. Aldric, in cella: Malakar lo libera («Combatti con me, fratello.»).
6. Elara e Lia. 7. Ugo, alla bottega («Ti ho venduto la prima spada. Ti vendo anche l'ultima.»).
8. Gli alleati (i boss risparmiati), se ce ne sono. 9. Tommaso chiede di venire; l'eroe gli dice di no.
10. Filmato *Il raduno*: l'esercito in piazza, tutti insieme davanti alla crepa.

**Cap. 3 · Le mura di Aldoria** — si combatte in città con i compagni (ondate dal portale e dalle porte).
11. Filmato *Tommaso*: il bambino ha seguito l'eroe con una spada di legno; cade. Mamma Rosa.

**Cap. 4 · La Riva secca** — battaglia sulla Riva: le realtà assimilate escono dalle porte.
12. Filmato *Aldric*: si mette davanti a Malakar e prende il colpo. Muore da fratello, non da re.

**Cap. 5 · I ponti fra le realtà** — una zona nuova: isole sospese nel vuoto unite da ponti, eserciti delle altre
realtà che combattono con noi. L'uomo senza forma sparisce: «Vado avanti, ad aprire la strada.»
13. Filmato *Ugo*: colpito sul ponte, muore tra le braccia dell'eroe; il dialogo d'addio è a pagine (si legge con calma).

**Cap. 6 · Il vuoto**
14. Il boss: **l'ombra con l'occhio rosso**, in tre fasi (più tentacoli e realtà assimilate; l'occhio si apre; l'ombra
    si sfalda). I compagni rimasti combattono.
15. Filmato *La rivelazione*: l'ombra cade, il volto è quello del Viandante (e la sua vera forma è l'uomo senza forma).
    Il suo discorso (vedi sotto), interrotto da Malakar che lo infilza con il bastone magico: per Aldric, per Ugo, per
    il piccolo Tommaso.
16. Filmato *Phobes*: l'eroe prende il suo potere; le 7 gemme si fondono nel cristallo Phobes.
17. I titoli di coda (scorrono: i personaggi, i caduti «in memoria»), poi la scena dopo i titoli: i funerali; il trono
    oscuro nel vuoto, il cristallo che gira come una moneta; nero; «Continua».

## Il discorso del Viandante (testo dell'utente)
«Non sono io il cattivo. Cercavo di mettere controllo in un mondo pieno di caos.»
«VOI CREDETE CHE SIA IO IL MOSTRO? Siete stati voi stessi a distruggervi, con le vostre stesse mani. Vi ho osservato per
tanto tempo, per secoli. Ho visto tutto: le guerre, i sacrifici, la distruzione, tutto il male che avete causato. Io sono
soltanto il giudice che è arrivato per le vostre azioni. MORIRETE TUTTI PER QUELLO CHE AVETE FATTO.»
«C'è soltanto un futuro su 1.934.328 realtà. L'unico futuro per salvarci tutti, l'unico modo, è l'estinzione: il reset di
tutte le realtà fino alla seguente. L'unico modo per porre fine al loop. Ma ormai è tardi…»
«Voi esseri sapete solo combattere e uccidere. Non rimarrà nulla di voi. NULLA. Perché siete nati per uccidere, e
morirete—» → Malakar lo infilza.

## Le parti nuove
- **Compagni in battaglia:** seguono l'eroe, attaccano il nemico più vicino, hanno il loro modello e le loro frasi.
  Non possono morire in battaglia (cadono solo nelle tre morti scritte). Chi è morto non torna nelle battaglie dopo.
- **Zone:** Aldoria in guerra (la piazza distrutta, la crepa col portale, fuochi e macerie; una fase nuova di
  `aldoria_fasi`); la Riva secca invasa; *I ponti fra le realtà* (giocabile, dalle isole del prologo); *Il vuoto*
  (l'arena del boss).
- **Nemici:** le realtà assimilate (soldati di altri mondi, versioni corrotte dei boss delle quattro Aldorie, creature
  del vuoto) e l'ombra.
- **Filmati (10):** la crepa, il raduno, Tommaso, Aldric, l'arrivo ai ponti, Ugo, il vuoto, la rivelazione, Phobes,
  il dopo (funerali + trono + «Continua»); più i titoli di coda. Più inquadrature, effetti, bande nere da cinema.
- **Musiche (7):** la crepa, la guerra, l'addio a Ugo, l'ombra, la rivelazione, il funerale, il trono.

## Dopo la fine
- **Aldoria disastrata: abbiamo vinto, ma a che prezzo.** Il cielo diventa triste e la città perde colore (toni spenti,
  grigi). Edifici rotti, case in fiamme, terreno bruciato. Il danno cresce verso il centro:
  - Aldoria centrale (la piazza della fontana e intorno): danni gravi, in condizioni pietose;
  - i quartieri e le zone più lontane di Aldoria: danni lievi ma visibili.
  La città continua a funzionare: negozi, missioni, porte e personaggi restano raggiungibili.
- Sulle macerie della fontana un memoriale con i nomi dei caduti. Mamma Rosa ha frasi nuove.
- La bottega di Ugo resta aperta come «La bottega di Ugo», tenuta dalla sua apprendista: stessi oggetti.
- Il Viandante non c'è più in piazza; la Riva secca è vuota.
- Il cristallo Phobes (vedi sotto). Il titolo «Portatore di Phobes». Si può rivedere tutto da «Prologo e filmati».

## Decisioni mie (da controllare)
- I due discorsi che hai scritto sono uniti in uno (prima le parole calme, poi quelle urlate).
- Le gemme che mancano al giocatore (alcune si prendono in Tomorrow o nello Studio) le completa il potere del Viandante:
  il finale non si blocca.
- Il cristallo Phobes nel gioco: un'abilità nuova, «Phobes», che annienta i nemici vicini (con un tempo di ricarica),
  più bonus a tutte le statistiche. «Creare» resta per il seguito («Continua»).
- Chi manca dai boss risparmiati: niente alleati boss, combattono i soldati di Aldoria.
- Lo scarico fognario e il terzo piano delle prigioni: le prime ondate escono anche da lì (si chiude il filo).

## Lasciato a chi costruisce
Mappe e posizioni precise, numero e forza delle ondate, modelli dei nemici nuovi, inquadrature e note dei brani,
test automatici (`tools/prova_atto3.js`).
- La forza dei nemici segue il livello dell'eroe. Se l'eroe muore in battaglia riparte dall'inizio di quella battaglia,
  senza perdere niente (come nel Voxeliaverse). Uscire da una battaglia la sospende; tornando, riparte da capo.
