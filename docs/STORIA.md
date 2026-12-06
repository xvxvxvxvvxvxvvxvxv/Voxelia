# Voxelia — La timeline della storia

Ricostruita dal codice della 8.17.1, aggiornata alla 10.0.0 (l'Atto III, la guerra delle realtà) (i testi veri del gioco, non il README). Serve per due cose: sapere cosa è
successo e in che ordine, e avere dei "posti liberi" numerati dove aggiungere eventi nuovi.

Il documento ha quattro parti:

1. **La cronologia del mondo**: gli eventi nell'ordine in cui sono successi davvero, dai Fondatori a Tomorrow.
2. **L'ordine di gioco**: gli eventi nell'ordine in cui li vive il giocatore, con le variabili del salvataggio e i
   file dove stanno.
3. **Cose che non tornano**: i punti in cui due testi del gioco si contraddicono. Vanno decisi prima di aggiungere
   eventi.
4. **I fili lasciati aperti**: indizi già nel gioco che non portano ancora da nessuna parte. Sono i posti più naturali
   per gli eventi nuovi.

---

## 1. La cronologia del mondo

Ogni evento ha un codice (`M` = mondo) con dei salti di 10 fra un numero e l'altro: un evento nuovo fra M-120 e
M-130 diventa M-125, senza rinumerare niente.

### Era 0 · I Fondatori (leggenda, prima di tutto)

| Codice | Evento | Da dove viene |
|---|---|---|
| M-010 | I Fondatori camminano nel tempo e viaggiano da un mondo all'altro. Il fuoco è il loro primo dono. | Cuore della Corona, frasi dell'Eco (`corona/8zzzzu_cuore89.js`) |
| M-015 | **La guerra dei Fondatori** (8.18): i Fondatori, che costruirono la Corona (le sei gemme), si fanno la guerra; alcune civiltà finiscono in rovina, altre crescono sulle loro macerie. Perché fecero la Corona non si sa. | Aldric, Oreste, Tolomeo, la ballata di Viola |
| M-020 | "Sei luci per i sei regni del mondo." La settima luce non ha colore e non ha regno: chi la trova "non la porta, ne è portato" e apre la porta di una realtà che gli occhi non sanno guardare. | Pietra della Memoria, la più antica (`storia/8zzzzs_atto2.js`) |

### Era 1 · Eldora, la città degli scribi (più di mille anni prima del gioco)

| Codice | Evento | Da dove viene |
|---|---|---|
| M-100 | Eldora viene fondata sulla roccia viva: è la città degli scribi e dei costruttori. "Ciò che è scritto resta." | Pietre della Memoria |
| M-110 | Eldora non ha re. Il Consiglio ha tre membri: chi fonde (Brunilde), chi coltiva (Ysolde, la giardiniera della luna) e chi ricorda (Orsolo). | Pietre, Vael |
| M-120 | Usanze: una campana suona per ogni bambino che nasce, e la città risponde con il suo nome. Le case non hanno serrature. È vietato scrivere nel Pozzo dei Nomi parole che non si conoscono. | Pietre, Oriana |
| M-130 | Arriva **l'Occhio**: "una fame che veniva da fuori dal mondo", che divora i nomi e con loro le cose. | Vael |

### Era 2 · Il Prefetto Aldric e il sigillo (circa mille anni prima del gioco)

| Codice | Evento | Da dove viene |
|---|---|---|
| M-200 | Il Prefetto Aldric arriva da oltre le montagne con i suoi soldati. Eldora gli dà pane, tetto e un nome. | Pietra della Memoria |
| M-210 | Aldric sposa Ysolde perché la città e i soldati smettano di odiarsi. | Ysolde |
| M-220 | Brunilde fonde i **sette cuori** del sigillo: sei per la corona e uno per la serratura. | Brunilde |
| M-230 | Le campane suonano tutte insieme. Aldric **seppellisce Eldora** con la sua gente, Ysolde compresa (lei chiede di restare). Orsolo raschia via tutti i nomi, perché l'Occhio non trovi il sigillo. Vael ha quindici anni. | Pietre, Ysolde, Orsolo, Vael |
| M-240 | Sopra Eldora, Aldric costruisce Aldoria e si fa chiamare **il Primo Re**. Con sei cuori fa la **Corona di Voxel** (la versione ufficiale: "sei gemme per tenere insieme sei terre lontane"); il settimo cuore resta nella serratura, sotto il quartiere che diventerà Aldoria Vecchia. | Prologo, Pietre, segreto c6 |
| M-250 | Aldric il Primo viene sepolto nella cripta del castello: "Che nessuno del suo sangue lo riapra, né per amore né per potere." | Segreto c6 |
| M-260 | *Nello stesso periodo, oltre il mare:* i primi navigatori, guidati dalla Stella di Giada, fondano **Thalassa**. Poi i re di Thalassa sfidano Quetzal e falliscono (restano le teste di pietra). La prima Regina, Nerea I, stringe il patto con Quetzal: il popolo custodirà la Perla di Giada, il cuore del Serpente. | Tavolette di Giada (`storia/8zzzu_thalassa2.js`) |

### Era 3 · Mille anni di Aldoria

| Codice | Evento | Da dove viene |
|---|---|---|
| M-290 | Tolomino, inventore di Aldoria Vecchia, crea la tecnologia eldoriana (magia e scienza) e un portale che porta "in un momento". Il culto lo perseguita per il portale; un uomo senza nome arriva dal portale spento, il culto lo segue e trova il modo di cambiare la storia. Tolomino fugge. (8.18) | Palazzo di Tolomino |
| M-290 · nota | L'uomo senza nome è l'uomo senza forma (8.19.3): ha camminato nel multiverso e non ha una forma sua (corpo di vuoto con le stelle, pezzi di altri mondi addosso, un volto che cambia, l'anello dei mondi). Il modello è nei file di gioco (`senzaforma`) ma non è ancora in nessuna zona. |
| M-300 | Aldoria cresce: "mille anni di mercati, di campane e di pane caldo". Nasce un culto che adora l'Occhio e gli porta doni. | Prologo, Malakar |
| M-310 | La costellazione dell'Occhio sorge una volta ogni cento anni. | Segreto e7 |

### Era 4 · I due fratelli (gli anni prima del gioco)

| Codice | Evento | Da dove viene |
|---|---|---|
| M-400 | Crescono due fratelli: Aldric vuole regnare, Malakar vuole capire. | Prologo |
| M-410 | Aldric viene incoronato e giura sulla Corona; Elara è la sua regina. Malakar diventa mago di corte. | Diario I, Aldric |
| M-420 | Malakar trova nei libri proibiti "turmsi lahig uoi" (in eldoriano: "il re nasconde ciò che sta sotto"). | Diario II |
| M-430 | Nella Cripta i morti gli dicono che la Corona non protegge il regno: tiene chiuso qualcosa. Insegna a Velka a risvegliare le ossa. | Diario III–IV |
| M-440 | Risponde all'enigma della Sfinge ("la paura"). Legge a Khem che chi spezza la corona prende la sua maledizione. | Diario V–VI |
| M-450 | Malakar vede l'Occhio sotto le cantine di Aldoria Vecchia: ogni volta che Aldric porta la Corona, l'Occhio si apre un poco. | Diario VII |
| M-460 | Malakar supplica il fratello di svuotare il quartiere. Aldric ride di lui davanti al Consiglio. Elara gli crede e scrive ad Aldric ("cerca sotto la cappella"). Il Consiglio fa murare le cantine e vieta di nominare "ciò che dorme". | Diario VIII, segreti c5, c8, c11 |
| M-470 | Malakar si fa forgiare le catene da Ignis. | Diario IX |

### Era 5 · La notte della nebbia

| Codice | Evento | Da dove viene |
|---|---|---|
| M-500 | Sorge la costellazione dell'Occhio. L'Occhio si sveglia e la nebbia sale da sotto Aldoria Vecchia. | Segreto e7, prologo |
| M-510 | Malakar sveglia gli abitanti e li fa correre verso la città, poi scende da solo nella nebbia. | Segreto v2 (lettera di una sopravvissuta) |
| M-520 | Elara scende a cercare i bambini rimasti nel quartiere. Non torna più: l'Abominio la prende. | Malakar, Abominio |
| M-530 | Aldric fa chiudere i cancelli con la gente ancora dentro. Quaranta lance e venti torce "per contenere"; dodici guardie tornano su quaranta. | Segreti c3, e5, v5, Aldric deposto |
| M-540 | Malakar **spezza la Corona** per chiudere la bocca all'Occhio e prende su di sé la maledizione. Sei schegge di luce attraversano il cielo. | Diario X, prologo |
| M-550 | All'alba Malakar, ferito e già grigio, passa dalla cappella: chiede a Fratel Tobia di pregare per lui e di non dire niente. | Segreto v3 |

### Era 6 · Dopo la nebbia (il silenzio)

| Codice | Evento | Da dove viene |
|---|---|---|
| M-600 | Aldric fa murare il quartiere e dà la colpa al fratello. Al popolo dice che è stato un incendio. Malakar diventa "il Re Lich". | Prologo, segreto c13 |
| M-610 | Su più di mille abitanti di Aldoria Vecchia, 312 risultano "trasferiti", gli altri "non ritrovati". | Segreto c10 |
| M-620 | Il Ciambellano paga duecento monete al mese a ogni guardia di quella notte. Il capitano della Guardia, che voleva parlare, finisce in cella. | Segreti e6, v5 |
| M-630 | In città gira la voce che l'incendio l'abbia appiccato Lord Vexmoor. | Missione mo4 del Moreau |
| M-640 | Malakar affida le sei schegge alle creature più terribili del regno (Grugnak, Velka, la Sfinge, la Regina dei Ragni, Ignis, il Leviatano). Nasconde il settimo cuore nel pozzo della vecchia piazza. | Diario XI, segreto v6 |
| M-650 | Malakar si chiude nella Cittadella, sospesa sul Vuoto. La maledizione lo consuma. | Diario XII–XIV |

### Era 7 · Il presente: l'eroe (Modalità Storia)

Qui la cronologia del mondo e l'ordine di gioco coincidono: i dettagli sono nella parte 2.

| Codice | Evento |
|---|---|
| M-700 | L'eroe arriva ad Aldoria dalla strada del sud. |
| M-705 | **Atto I · Le voci di Aldoria** (8.18): sette capitoli con i personaggi della città; il Culto dell'Occhio lo osserva. |
| M-710 | Ritrova le sei schegge, la Corona viene riforgiata e Aldric la indossa: gli occhi gli brillano di rosso. |
| M-720 | Malakar cade nella Cittadella. Aldric nomina l'eroe Campione di Aldoria. |
| M-730 | L'eroe scopre la verità e trova il settimo cuore. Aldric lo fa arrestare. |
| M-740 | Il fantasma di Malakar libera l'eroe. Nella battaglia entrano il Ciambellano e il culto; l'Abominio divora Orsino e si rialza con il suo volto (il Ciambellano dell'Occhio). Elara viene liberata, l'Abominio cade; di Orsino resta solo la veste. (8.18) |
| M-750 | Aldric viene arrestato (la Gazzetta di Aldoria ne riporta le accuse); il Ciambellano non si trova più. Malakar torna in vita e viene incoronato. La Corona di Voxel viene distrutta. (8.18) |
| M-760 | *In qualsiasi momento dal livello 10:* a Thalassa la Regina Nerea è scomparsa nel Tempio di Giada; l'eroe la libera, poi ritrova la Perla rubata da Scirocco. |

### Era 8 · Atto II, la città sepolta (dopo il vero finale)

| Codice | Evento |
|---|---|
| M-800 | Ora che l'Occhio è chiuso, il sigillo si slega: Aldoria trema ogni notte e il pozzo della vecchia piazza crolla su una scala. |
| M-810 | L'eroe scende a Eldora con Oriana la cartografa e incontra Vael, l'ultimo scriba. |
| M-820 | Libera i tre Custodi: Brunilde, Ysolde e Orsolo. |
| M-830 | Sconfigge Aldric il Primo, il Re di Pietra, nel Palazzo Sepolto: i Sepolti lo trattengono. |
| M-840 | Le due metà del Registro si ritrovano: centomila nomi tornano. Le campane di Eldora suonano di nuovo. Ad Aldoria si incidono i nomi sulle mura, e Aldric il deposto lavora la pietra per primo. Lo Zaffiro torna intero. |

### Era 9 · Fuori dal tempo: il Cuore della Corona e il Voxeliaverse

| Codice | Evento |
|---|---|
| M-900 | Con le sei schegge riunite l'eroe entra nel Cuore della Corona. L'Eco ("tutto quello che la Corona ha visto") gli fa da guida nelle sei stanze. |
| M-910 | Al centro si apre il **settimo frammento, quello dei Fondatori**: "Il mondo si scompone". |
| M-920 | Il Voxeliaverse (9.1): la Riva secca, dove il fiume di Aldoria continua nel vuoto; l'uomo senza forma e le quattro Aldorie del «e se...» del libro A502 (il trono del Ciambellano, la Regina di Pietra, Thalassa sommersa, la città degli occhi chiusi). «L'ultima pagina»: il fiume è il confine fra le Aldorie, e il letto asciutto è la strada dell'uomo senza forma. |

### Era 9b · Atto III, la guerra delle realtà (10.0)

| Codice | Evento |
|---|---|
| M-930 | La fontana di Aldric il Primo crolla: al suo posto una crepa con un portale. Dalla fontana spaccata entrano le realtà assimilate dall'ombra. |
| M-940 | Il raduno: Re Malakar libera Aldric e gli rende la spada; Elara porta le famiglie al castello; Lia, Ugo e gli alleati (i boss risparmiati) combattono con l'eroe. |
| M-950 | Le mura di Aldoria: cade **il piccolo Tommaso**, venuto di nascosto con la spada di legno. |
| M-960 | Oltre la crepa, l'Aldoria perduta (un'Aldoria di un'altra realtà, già presa dall'ombra: solo macerie): cade **Aldric**, davanti al fratello. |
| M-970 | I ponti fra le realtà: l'uomo senza forma «va avanti ad aprire la strada»; cade **Ugo**, tra le braccia dell'eroe. |
| M-980 | Il vuoto: l'ombra con l'occhio rosso cade. È **il Viandante** (quello dei dilemmi in piazza), cioè **l'uomo senza forma**. Il suo discorso (1 futuro su 1.934.328 realtà, l'estinzione, il reset); poi crolla a terra, e Malakar lo infilza con il bastone: «Questo è per mio fratello. E per tutte le persone morte.» Il giuramento di Malakar agli ultimi rimasti: «Abbiamo vinto questa battaglia, ma la guerra è dietro l'angolo... scopriremo colui che ci ha fatto tutto questo.» |
| M-990 | Le sette gemme diventano il **cristallo Phobes**. I funerali in piazza; Aldoria grigia e in rovina, ma viva. L'eroe sul trono nel vuoto, il cristallo che gira come una moneta. «Continua...» |

### Era 10 · Mille anni dopo: Tomorrow

| Codice | Evento |
|---|---|
| M-1000 | La Corona viene distrutta e il cuore del mondo si spezza: Aldoria si scioglie cubo dopo cubo nel cielo (il reset). |
| M-1010 | Il vuoto: i cubi del vecchio mondo vagano nel buio. |
| M-1020 | I cubi ricadono in un ordine nuovo. Pochi sopravvivono, senza nomi e senza mappe, e ricostruiscono. |
| M-1030 | Passano mille anni: villaggi, borghi, città, fazioni in guerra. Di Aldoria restano leggende e dodici cimeli. |
| M-1040 | L'eroe di Tomorrow. |

---

## 2. L'ordine di gioco

Come il giocatore vive la storia. Codici: `P` prologo, `A1` Atto I, `V` la verità e il vero finale, `A2` Atto II,
`C` Corona e Voxeliaverse, `L` capitoli laterali. Anche qui i numeri vanno di 10 in 10.

### P · Il prologo (filmato, 11 scene)

| Codice | Evento | Dove sta |
|---|---|---|
| P-10 | Aldoria e le sue campane → Aldric il Primo e la Corona → i due fratelli → Malakar davanti alla Corona → la notte della nebbia → la Corona in pezzi → le schegge cadono nei boschi, a Khem, tra i ghiacci → il quartiere murato e il Re Lich → l'eroe arriva dalla strada del sud. | `storia/8zzzzzs_filmati814.js` (8.14) |

### A1 · Atto I · Le voci di Aldoria (dalla 8.18)

Variabile: **`P.a1x`** (`s` il passo su tutti i capitoli, `ch` capitoli finiti, `cu` apparizioni, `leg` leggende, `tol` segreti di Tolomino, `np` Gazzetta letta). File: `storia/8zzzzzu_atto1.js`. Comincia dopo il giuramento (`P.st >= 1`); ogni capitolo dal 2 aspetta il frammento del dungeon prima. Dalla 9.0.2 vale anche collegati a un server con un codice stanza; nel mondo condiviso i dungeon restano aperti a tutti (`a1Shared`).

| Codice | Capitolo | Personaggi | Apre | Culto |
|---|---|---|---|---|
| A1-1 | La strada del sud | Ciambellano, Marcus | Tana | figura alla fontana (sera) |
| A1-2 | Le campane della notte | Lia, Moreau, Ada | Cripta | candela nera al Tempio |
| A1-3 | Le stelle di Khem | Tolomeo, Oreste | Piramide | pagine strappate all'Archivio |
| A1-4 | Chi torna dal Vuoto | Bruno, Ilva, Livio | Caverne | figura nella neve |
| A1-5 | Il metallo che pensa | Ettore, Borin | Fucina | ladro di notte in città |
| A1-6 | La ballata dei Fondatori | Viola, Anselmo, Corvo | Abisso | cera nera sul faro |
| A1-7 | La Corona riforgiata | Ciambellano, Aldric | Cittadella (la forgia) | incappucciato tra le guardie |

Le leggende si aprono con i capitoli: il culto dopo A1-1, i Fondatori dopo A1-2, il Vuoto dopo A1-3.

**Malakar (8.18.1):** Aldric gli dà la caccia perché crede che abbia ceduto al lato oscuro e spezzato la Corona per il potere (`STORY.intro`, la domanda «Perché Malakar ha spezzato la Corona?»). Alla fine dei capitoli A1-2, A1-4 e A1-6 il Re Lich appare all'eroe e lo avverte (filmati `a1_mk1`, `a1_mk2`, `a1_mk3`). I ricordi dei frammenti (`fr_*`) si vedono in ogni partita (`P.fsn`).

### A1 · I sei frammenti (la linea principale, `P.st`)

Variabile: **`P.st`** (la fase della storia, da 0 a 5) e **`P.sh`** (le schegge trovate).

| Codice | `P.st` | Evento | Cosa lo fa partire | Filmato |
|---|---|---|---|---|
| A1-10 | 0 | Il Re Aldric affida la missione (`STORY.intro`) | parlare con il Re | `giuramento` |
| A1-20 | 1 | Tana dei Goblin · Re Goblin Grugnak (liv. 2) | | `fr_tana` |
| A1-30 | 1 | Cripta Dimenticata · Necromante Velka (liv. 4) | | `fr_cripta` |
| A1-40 | 1 | Piramide di Khem · Sfinge Antica (liv. 6) | | `fr_piramide` |
| A1-50 | 1 | Caverne di Cristallo · Regina dei Ragni (liv. 8) | | `fr_cristallo` |
| A1-60 | 1 | Fucina Infernale · Ignis (liv. 10) | | `fr_fucina` |
| A1-70 | 1 | Abisso Sommerso · Leviatano (liv. 12) | | `fr_abisso` |
| A1-80 | 2 | Sei schegge: si torna dal Re | sesta scheggia raccolta | |
| A1-90 | 3 | La Corona riforgiata, gli occhi rossi del Re, il portale (`STORY.forge`) | parlare con il Re | `forgia` |
| A1-100 | 4 | Cittadella del Vuoto · Re Lich Malakar (liv. 15) | boss finale battuto | `caduta` |
| A1-110 | 5 | Campione di Aldoria (`STORY.end`): "sotto la città qualcosa respira" | parlare con il Re | `campione` |

Le schegge si prendono in qualsiasi ordine (l'ordine in tabella è quello che consiglia il Re). In ogni dungeon ci sono
due pagine del diario di Malakar (`LORE`, riscritto nella 6.9 in `base/8_main.js`). Ogni boss si arrende: risparmiarlo
o finirlo cambia la "via" (vedi L-40).

**Sblocca:** la scheggia di Rubino (`P.st >= 4`) e Tomorrow (`unl55` in `corona/8zzzzf_zaffiro.js`).

### V · La verità e il vero finale

Variabili: **`P.sec`** (i segreti), **`P.tru`** (la verità), **`P.s7`** (il settimo cuore: 0 no, 1 trovato,
2 mostrato al Re), **`P.te`** (il vero finale: 0, 1 avviato, 2 visto), **`P.key`** (la chiave dell'Occhio).

| Codice | Evento | Cosa lo fa partire | Variabile | Filmato |
|---|---|---|---|---|
| V-10 | Il Moreau chiede aiuto (mo1–mo4: il cancello, gli spettri, i cimeli, Lord Vexmoor). Si apre il Borgo delle Ceneri. | parlare con il Moreau | `P.q`, `P.unl` | |
| V-20 | Il buco nel muro (mo5): col piccone si scava fino ad Aldoria Vecchia (mo6). | liv. 4 | `P.vdug` | `ricordo` (alla prima entrata) |
| V-30 | Il sogno al motel: la figura nera, "turmsi lahig uoi". Il Saggio della Biblioteca lo traduce. | dormire (a caso, o alla 20ª notte) | `P.dreamt`, `P.dream` | |
| V-40 | I segreti: 14 nel castello (c1–c14), 7 in città (e1–e7), 6 della verità (v1–v6). | trovarli | `P.sec` | |
| V-50 | **La verità su Aldoria Vecchia** (`TRUTHT`): Malakar voleva salvarla. | tutti i 27 segreti | `P.tru = 1` | `verita` |
| V-60 | Il settimo cuore, nel pozzo della vecchia piazza | dopo V-50 | `P.s7 = 1` | `settimo` |
| V-70 | Mostrarlo al Re: "È un falso. Arrestatelo!" | `P.st >= 5` | `P.te = 1`, `P.s7 = 2` | `arresto` |
| V-80 | La cella; il fantasma di Malakar dà la chiave della porta di pietra | | `P.key = 1` | |
| V-90 | Il varco, la stanza del culto, la porta di pietra | | | |
| V-100 | **L'Abominio**, cinque fasi: le braccia, il ventre, l'ombra della Regina Elara (da liberare), la testa (entrano il Ciambellano e 5 membri del culto; caduto il culto, l'Abominio divora Orsino), il cuore | | | |
| V-105 | **Fase segreta**: il Ciambellano dell'Occhio. Resta la veste. (`storia/8zzzzzw_ciambellano.js`) | dopo il cuore | | `ciamb_divorato` |
| V-110 | **Il vero finale**: Aldric arrestato, la **Gazzetta di Aldoria** (accuse e notizie, si rilegge dal Diario), Re Malakar, la Corona distrutta. Epilogo secondo la via. | fase segreta vinta | `P.te = 2` | `verofinale` |
| V-120 | Dopo: Re Malakar sul trono, Aldric il deposto in cella (si può parlare con tutti e due) | | | |

**Sblocca:** la scheggia di Diamante e l'Atto II.

### A2 · Atto II: la città sepolta

Variabile: **`P.a88.s`** (da 0 a 7) e **`P.a88.b`** (i tre Custodi). Tutto in `storia/8zzzzs_atto2.js`.

| Codice | `s` | Evento | Filmato |
|---|---|---|---|
| A2-10 | 0 | Re Malakar: la terra trema, il pozzo è crollato | `a88_inizio` |
| A2-20 | 1 | Aldric il deposto, in cella: il Canto dei Re nomina Eldora | |
| A2-30 | 2 | Giù per la scala del pozzo, ad Aldoria Vecchia | arrivo a Eldora |
| A2-40 | 3 | Oriana, la cartografa, al suo accampamento | |
| A2-50 | 4 | Vael, l'ultimo scriba, nella piazza grande | |
| A2-60 | 5 | Brunilde (Fonderia delle Campane), Ysolde (Giardini Pensili), Orsolo (Archivio dei Nomi), in qualsiasi ordine | |
| A2-70 | 6 | Il Palazzo Sepolto · Aldric il Primo, il Re di Pietra | |
| A2-80 | 7 | L'alba di Eldora; da Re Malakar: "Custode della Memoria" e lo Zaffiro | alba |

A parte: le 12 Pietre della Memoria ("Lettore di Eldora").

### C · La Corona Riunita e il Voxeliaverse

Lo stato non sta nell'eroe ma in tutto il gioco (`cr80()`, chiave `voxelia_crown80` in `corona/8zzzzh_corona80.js`).

| Codice | Evento | Cosa lo fa partire |
|---|---|---|
| C-10 | Le sei schegge: Rubino (Malakar), Diamante (vero finale), Smeraldo (Tomorrow: boss di un dungeon di liv. 20+), Ametista (un mondo di Studio finito), Topazio (un mondo della community finito), Zaffiro (Atto II) | ognuna nella sua modalità |
| C-20 | Il Cuore della Corona: le sei stanze degli enigmi, con l'Eco come guida | tutte e sei le schegge |
| C-30 | Il settimo frammento, quello dei Fondatori: "Il mondo si scompone" | sei stanze risolte (`cu9().f7`) |
| C-40 | La Riva secca e le quattro Aldorie del «e se...» (mappe delle versioni 2.0, 4.0, 5.1, 6.0) | settima gemma nel menu; porte aperte con il libro A502 (`P.alc.lib`) |
| C-45 | La guerra fra le realtà: il prologo del Voxeliaverse (centinaia di realtà contro un nemico comune, un'ombra che non si vede mai bene); l'uomo senza forma: «Per te è ancora presto». «Sconfiggere chi?» «Non ancora. Scoprire chi è sarà una rivelazione pesante.» | prima volta alla Riva secca (`P.vv.pr`); il dialogo (`P.vv.q`) |
| C-50 | «L'ultima pagina»: l'uomo senza forma spiega il fiume e il confine; aggancio all'Atto III | le quattro pagine (`P.vv.p`) → `P.vv.fin` |

### A3 · Atto III: la guerra delle realtà (10.0)
Parte dopo `P.vv.fin`, la prima volta in città. Salvataggio: **`P.a3`** (`s` passo, `kc` contati, `dead` caduti, `fin`, `ph` Phobes). File: `src/atto3/`.

| Codice | Passo | Dove | Chi cade |
|---|---|---|---|
| A3-10 | Filmato *La crepa*; l'uomo senza forma: «Raduna tutti»; tieni la piazza (12) | piazza | |
| A3-20 | Il raduno: Malakar, Aldric (in cella), Elara, Lia, Ugo, Tommaso (resta a casa); filmato | castello, prigioni, tempio, città | |
| A3-30 | Le mura di Aldoria (20), con i compagni; filmato *Tommaso* | città | Tommaso |
| A3-40 | L'Aldoria perduta (18); filmato *Aldric* | Aldoria perduta (`a3rovine`) | Aldric |
| A3-50 | I ponti fra le realtà (24); filmato *Ugo* e il suo addio a pagine | ponti | Ugo |
| A3-60 | Il vuoto: l'ombra (tre fasi); *La rivelazione*; *Il colpo di Malakar*; *Il giuramento*; *Phobes* | vuoto | il Viandante |
| A3-70 | Titoli di coda, *I funerali*, *Il trono nel vuoto*, «Continua...»; Aldoria dopo (grigia, danni dal centro ai bordi, memoriale, la bottega di Ugo tenuta da Nina) | | |

### L · Capitoli laterali (si fanno in parallelo)

| Codice | Capitolo | Quando si apre | Variabile | File |
|---|---|---|---|---|
| L-10 | **Thalassa**: Marina → Oreste → tre Sigilli di Giada → Tempio di Giada e Quetzal → la Regina Nerea liberata | liv. 10 | `P.ol48.s` (0–5) | `storia/8zzzs_oltremare.js` |
| L-20 | Le sei Tavolette di Giada ("Storico di Thalassa") | a Thalassa | | `storia/8zzzu_thalassa2.js` |
| L-30 | Il mistero della Perla: Ilio, il relitto, la sciarpa, Scirocco | dopo L-10 | stato della Perla (0–6) | `storia/8zzzu_thalassa2.js` |
| L-40 | Le scelte: boss risparmiati o finiti, i dilemmi del Viandante, la via (misericordia, spada, equilibrio), gli alleati e l'epilogo | sempre | `stFix()` | `storia/8zzzq_scelte.js` |
| L-50 | La battaglia navale con la Vedova Nera del Capitano Scarlatto | liv. 4, dall'Ammiraglio | `P.navw` | `base/4_render.js` |
| L-70 | **La sede della Gazzetta** (8.18.2): 15 numeri vecchi del giornale, dall'Anno 312 al 1020 della Corona (la versione ufficiale della storia, i miti, i misteri) | sempre, in città | `P.a1x.gz` | `storia/8zzzzzy_gazzetta.js` |
| L-80 | **L'Ispettore Carlo alla Gazzetta** (8.19.4): un ispettore di Andorra, la città tropicale oltre il mare a sud, insegue il Macellaio di Montalbo («The Montalbo Butcher»). Undici vittime, tutte colpevoli di crimini che la legge non aveva punito; i loro resti in sacchi di tela in fondo al mare; un sacco uguale nelle reti del Porto di Aldoria. Il caso è aperto: chi è il Macellaio e perché è ad Aldoria resta da scrivere | sempre | `QA.carlo` | `storia/8zzzzzz_carlo.js` |
| L-90 | **Il Killer Dragon** (8.20): la missione di Carlo. Il Macellaio è Teo Lanza, della scientifica di Andorra (il giaccone con la toppa rossa col drago, che lascia in ogni sacco). Porto di Aldoria → nave → Montalbo (molo, mercato del pesce) → casa blu → stanza nascosta. Finali: arresto (Gazzetta, 1500 oro), libero (Teo lascia Andorra), morto (il tavolo, i crimini dell'eroe, il risveglio ad Aldoria: l'unica volta che l'eroe parla). Teo resta un filo aperto negli ultimi due | dopo L-80 | `P.kd` | `storia/8zzzzzz_killerdragon.js` |
| L-60 | Le missioni dei personaggi della città (`QT`) | sempre | `P.q`, `P.qd` | `base/2_data.js` e altri |

---

### AL · Aldoria che cambia con la storia (9.0)

La città ha cinque fasi (`alF()` in `storia/8zzzzzz_aldoria_fasi.js`), calcolate dal salvataggio a ogni ingresso. Salvataggio: **`P.alc`** (`lib`: il libro A502 trovato).

| Codice | Fase | Quando | Il fiume | Cosa cambia in città |
|---|---|---|---|---|
| AL-0 | Inizio | sempre | pieno | stendardi di Aldric, manifesti contro il Re Lich, fiori al muro di Aldoria Vecchia; Nonno Remo racconta la versione del Re |
| AL-1 | Corona riforgiata | `P.st >= 3` | riva in secca, barche arenate | festa in piazza, guardie in più, il Banditore, candele nere e occhio rosso del culto |
| AL-2 | Campione | `P.st >= 5` | come AL-1 | la statua del Campione in costruzione, i passanti salutano l'eroe |
| AL-3 | Vero finale | `P.te >= 2` | fango, pozze, pesci morti | stendardi strappati e stendardi di Re Malakar, il memoriale di Elara e dei 312, tre sopravvissuti; Remo dice la verità. Durante l'Atto II, le prime crepe |
| AL-4 | Dopo l'Atto II | `P.a88.s >= 7` | asciutto: fango secco, sassi, immondizia, erba | i danni dei terremoti (4 case, la torre est, le crepe), muratori e Capomastro, scribi di Eldora, le mura dei nomi; il libro della dimensione A502 nel letto del fiume |

Lo scarico fognario, nel muro ovest dove nasce il fiume, c'è in tutte le fasi: nella AL-4 è chiuso da un lucchetto nuovo, dall'interno (aggancio per il "terzo piano delle prigioni").

**Il libro della dimensione A502** (7 pagine): un'Aldoria dove la storia è andata in un altro modo (Malakar che non spezza la Corona, Aldric che ascolta il fratello, Elara che non scende, l'eroe che non arriva) e i futuri sconosciuti. L'ultima pagina è firmata "un viandante senza forma": aggancio per l'Atto III.

## 3. Cose che non tornano

Questi punti vanno decisi prima di aggiungere eventi, perché ogni evento nuovo ci si appoggerà.

1. **Ci sono due "settimi".** Nella Storia c'è il **settimo cuore**: rosso scuro, è la serratura dell'Occhio e sta
   nel pozzo (V-60). Nel Cuore della Corona c'è il **settimo frammento dei Fondatori**: senza colore, apre il
   Voxeliaverse (C-30). Il commento in `corona80` dice perfino che della settima gemma "si parla solo nelle
   leggende" e che "non compare da nessuna parte", ma il settimo cuore nella Storia compare eccome. Sono la stessa
   cosa o due cose diverse? Se sono diverse, il gioco dovrebbe dirlo da qualche parte.
2. **La Corona viene distrutta nel vero finale** (V-110: "La Corona di Voxel viene distrutta"), ma dopo le sue sei
   schegge sono le gemme del menu e si entra nel Cuore della Corona.
3. **Tomorrow arriva troppo presto.** Il filmato di Tomorrow dice che la Corona viene distrutta e il mondo si resetta
   subito. Ma nella Storia, dopo la distruzione, c'è tutto l'Atto II con il mondo intatto. In più Tomorrow si sblocca
   battendo Malakar (A1-100), cioè prima che la Corona venga distrutta.
4. **Come sono arrivate le schegge ai boss?** Il prologo dice che sono cadute dal cielo e "ognuna trovò un padrone".
   Il diario di Malakar (XI) dice che le ha affidate lui ai mostri.
5. **Chi ha appiccato il fuoco?** Aldric dice "un incendio" e incolpa Malakar, la gente incolpa Lord Vexmoor (mo4), la
   verità dice che è stato l'Occhio. Ha senso che siano tre versioni, ma la missione di Vexmoor non dice mai se lui
   c'entrava o no.
6. **Due Aldric il Primo.** Il prologo racconta la versione ufficiale (fondatore della Corona per unire sei terre),
   l'Atto II quella vera (il Prefetto che ha seppellito Eldora). Va bene così, ma il prologo andrebbe riguardato
   dopo l'Atto II: per esempio un'ultima riga che cambia, o un "prologo vero" sbloccabile.
7. ✅ *Corretto nella 8.18.* **Etichette sbagliate nel pannello sviluppatore** (`sistemi/8zzzzn_dev3.js`, `DV3V`): `s7` si chiama "Capitolo dei
   pirati" ma è il settimo cuore; `tru` si chiama "Tesoro del Capitano" ma è la verità su Aldoria Vecchia. Sono
   rimaste da versioni vecchie. Si correggono in un minuto.
8. ✅ *Corretto nella 8.18.* **Il README** diceva che il prologo ha quattordici scene: dalla 8.14 sono undici.

---

## 4. I fili lasciati aperti (dove aggiungere eventi)

Indizi che il gioco semina e poi non raccoglie. Il codice fra parentesi è il punto della timeline dove andrebbe il
nuovo evento.

| Filo | Dove si trova | Dove potrebbe andare |
|---|---|---|
| La costellazione dell'Occhio sorge ogni cento anni. "La prossima..." e il resto è cancellato. | Segreto e7 | dopo A2-80, o come evento del cielo |
| "Ogni notte un vassoio giù nelle prigioni, al terzo piano sotterraneo. Ma le prigioni hanno un piano solo." | Segreto c12 (Pippo) | ancora aperto |
| Il Moreau non ricorda più il suo vero nome. A Eldora i nomi sono tutto. | Il Moreau, Atto II | dopo A2-80 (il Registro potrebbe avere il suo nome) |
| Il culto dell'Occhio: chi erano, dove sono finiti? | Malakar, stanza del culto | dopo V-110 |
| Lord Vexmoor: colpevole o capro espiatorio? | mo4 | V-10 |
| I Fondatori: chi erano, che rapporto hanno con Eldora e con l'Occhio? | Eco della Corona | Era 0, C-20 |
| Thalassa è stata fondata "mille anni fa", proprio quando il Prefetto seppelliva Eldora. Coincidenza? | Tavolette di Giada | M-260, L-30 |
| I 312 "trasferiti" di Aldoria Vecchia: trasferiti dove? | Segreto c10 | fra V-50 e V-70 |
| ~~Gli alleati (i boss risparmiati) non fanno niente nella storia.~~ Chiuso nella 10.0: combattono nell'Atto III. | Scelte | A3-30 |
| Fra la sesta scheggia e la Cittadella (A1-80 → A1-100) c'è solo un dialogo. | Atto I | A1-85, A1-95 |
| Fra il Campione (A1-110) e la verità (V-50) il gioco non spinge il giocatore: deve trovare 27 segreti da solo. | Atto I → V | A1-115, V-45 |
| ~~Il libro della dimensione A502 e il viandante senza forma.~~ Chiuso nella 10.0: il viandante senza forma è il Viandante, il nemico dell'Atto III. | AL-4 | A3-60 |
| Il cristallo Phobes può «creare»: che cosa aspetta l'eroe sul trono nel vuoto? «Continua...» | A3-70 | il seguito |
| «Scopriremo colui che ci ha fatto tutto questo» (Malakar): dietro il Viandante c'è qualcun altro? | A3-60 | il seguito |
| Il prequel dei Fondatori. | Era 0 | prima di tutto |
