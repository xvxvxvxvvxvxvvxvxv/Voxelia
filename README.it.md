# Voxelia – Il Regno Perduto

**Un gioco di ruolo in grafica voxel isometrica, che gira nel browser e si gioca con mouse, tastiera o touch.**
Si gioca da soli o con gli amici. Si esplora la città di Aldoria e il regno intorno e si combatte nei dungeon. In
Tomorrow si fonda un regno proprio, e con l'editor **Voxelia Studio** si costruiscono mondi da far giocare agli altri.

🇬🇧 **[English](README.md)** · 🇮🇹 Italiano

**Versione attuale: 10.1.2** · [📖 Guida](#la-guida-completa) · [🎮 Come iniziare](#come-iniziare) ·
[⌨️ Comandi](#comandi) · [🖥 Server](#il-server-multigiocatore) · [🛠 Sviluppo](#sviluppo) ·
[📝 Novità (CHANGELOG)](CHANGELOG.it.md)

![Aldoria, la città, nella vista classica](docs/aldoria.jpg)

> *Il Re Lich Malakar ha spezzato la Corona di Voxel in sei frammenti. Esplora Aldoria, accetta missioni, conquista i
> dungeon che rinascono a ogni vittoria e sfida gli altri eroi nel Colosseo.*

---

## La guida completa

> 📖 **[Il Codice di Aldoria, la guida completa di Voxelia](https://xvxvxvxvvxvxvvxvxv.github.io/Voxelia/)** (aggiornata alla 7.49.1)
> Questo README è il riassunto: dice cos'è il gioco, come si avvia e come è fatto il progetto. La guida spiega
> tutto, passo per passo: storia e vero finale, personaggi, missioni, dungeon, combattimento, Tomorrow e il tuo regno,
> Thalassa, mestieri, Voxelia Studio, il server e i plugin, con la mappa di Aldoria, le immagini del gioco e la ricerca.
> È un sito statico pubblicato con GitHub Pages dal ramo `gh-pages`.

Le novità di ogni versione, dalla più recente, sono in [CHANGELOG.it.md](CHANGELOG.it.md) (in inglese in [CHANGELOG.md](CHANGELOG.md)), e nel gioco nel menu **Novità**.

---

## Indice

| Per giocare | Il gioco | Il server | Il progetto |
|---|---|---|---|
| [In breve](#in-breve) · [Galleria](#galleria) | [La Modalità Storia](#la-modalità-storia) | [Il server multigiocatore](#il-server-multigiocatore) | [Struttura del progetto](#struttura-del-progetto) |
| [Come iniziare](#come-iniziare) | [Il combattimento](#il-combattimento) | [Il pannello admin](#il-pannello-admin) | [Sviluppo](#sviluppo) |
| [Comandi](#comandi) | [Il mondo di Aldoria](#il-mondo-di-aldoria) | [Plugin del server](#plugin-del-server) | [Versioni precedenti](#versioni-precedenti) |
| [Le modalità](#le-modalità) | [L'eroe e l'equipaggiamento](#leroe-e-lequipaggiamento) | [Pubblicare il server online](#pubblicare-il-server-online) | |
| [Impostazioni e salvataggi](#impostazioni-lingue-e-salvataggi) | [Cose da fare](#cose-da-fare) | | |
| | [Tomorrow](#tomorrow) | | |
| | [La vista 3D e la grafica](#la-vista-3d-e-la-grafica) | | |
| | [Musica](#musica) | | |
| | [Voxelia Studio](#voxelia-studio) e [Mondi della community](#mondi-della-community) | | |

---

## In breve

- **Un solo file.** Il gioco intero è `voxelia.html`: grafica, musica, testi e logica. Per giocare da soli non servono
  installazioni, librerie o connessione a internet.
- **Un regno grande**: 121 zone (84 interni da esplorare), 12 dungeon a più piani, 196 personaggi, 130 missioni, 93 tipi di
  nemici di cui 18 boss. Oltre il mare c'è un secondo regno, **Thalassa**; dopo il vero finale, l'**Atto II**.
- **Una storia raccontata da filmati** girati nei luoghi veri del gioco, con scelte che cambiano il finale.
- **Tomorrow**: un mondo senza confini, generato mentre cammini, dove conquisti terre, fondi città e fai la guerra
  con le fazioni, anche insieme agli altri giocatori.
- **Vista classica o vista 3D**, da alternare quando vuoi, con luce del sole, ombre, acqua che riflette e orizzonte.
- **70 brani scritti nota per nota**, più quelli procedurali, suonati in tempo reale dal sintetizzatore del gioco.
- **Multigiocatore** con un server Node.js **senza dipendenze**: stanze, chat, scambi, arena PvP, pannello admin e plugin.
- **Voxelia Studio**: un editor completo per creare mondi e **pubblicarli** sul server.
- **Su ogni schermo**: computer, telefoni e tablet (comandi touch) e Meta Quest (realtà virtuale).
- In **inglese** (la lingua di partenza) e in **italiano**, la lingua in cui è scritto, più l'eldoriano, la lingua antica del regno.

---

## Galleria

Immagini della versione 7.51.

<table>
<tr>
<td width="50%"><img src="docs/vista3d.jpg" alt="Aldoria nella vista 3D, con l'orizzonte"><br><sub><b>La vista 3D</b> · Aldoria con le colline e i campi fino all'orizzonte</sub></td>
<td width="50%"><img src="docs/prologo.jpg" alt="Una scena del prologo"><br><sub><b>Il prologo</b> · il Primo Re e la Corona di Voxel, nella sala del trono</sub></td>
</tr>
<tr>
<td><img src="docs/combattimento.jpg" alt="L'eroe combatte i goblin nella Foresta di Elmwood"><br><sub><b>Il combattimento</b> · contro i goblin nella Foresta di Elmwood</sub></td>
<td><img src="docs/thalassa.jpg" alt="Il Mercato delle spezie di Thalassa, sul lungomare"><br><sub><b>Thalassa</b> · il regno oltre il mare: il Mercato delle spezie e i moli</sub></td>
</tr>
<tr>
<td><img src="docs/regno.jpg" alt="Una città costruita in Tomorrow, in 3D"><br><sub><b>Tomorrow</b> · la tua città al livello 15, nella vista 3D</sub></td>
<td><img src="docs/telefono.jpg" alt="Il gioco su un telefono in orizzontale, con il joystick e i pulsanti"><br><sub><b>Sul telefono</b> · joystick, Colpo, Affondo, Schiva, Pozione e Menu</sub></td>
</tr>
</table>

---

## Come iniziare

### Da soli, nel browser
1. Scarica o apri `voxelia.html` con un browser recente (Chrome, Edge, Firefox, Safari).
2. Nel menu, la Corona di Voxel, scegli la gemma **Modalità Storia**, crea l'eroe e scegli la difficoltà.

La partita si salva da sola nel browser. Il gioco funziona anche offline.

### Con gli amici
Serve [Node.js](https://nodejs.org) 16 o più recente:

```sh
node server.js
```

Il server chiede la password del pannello admin (oppure la legge da `ADMIN_PASSWORD`) e stampa gli indirizzi da aprire,
per esempio `http://192.168.1.20:3000`. Chi scrive lo **stesso codice stanza** nel menu (campo «Stanza») gioca insieme;
con il campo vuoto si gioca da soli.

Per giocare con amici su reti diverse si usa un tunnel (per esempio `cloudflared tunnel --url http://localhost:3000`)
oppure si pubblica il server: vedi [Pubblicare il server online](#pubblicare-il-server-online).

### Il client desktop (Windows e Linux)
Non vuoi configurare niente? Scarica il client dalle release del progetto: **`Voxelia.exe`** per Windows o
**`Voxelia-linux-x64.tar.gz`** per Linux. Apre il gioco sul server online, quindi il multigiocatore funziona subito:
basta scrivere lo stesso codice stanza degli amici. Usa la scheda video dedicata quando il PC ne ha una. I sorgenti e
lo script di build sono in [`client/`](client/README.it.md).

### Su itch.io
Voxelia è anche su [itch.io](https://voxeliagame.itch.io/voxelia): lì si gioca nel browser (multigiocatore compreso: si
collega al server online) o si scarica il client desktop. Ogni nuova versione arriva su itch.io da sola:
[`.github/workflows/itch.yml`](.github/workflows/itch.yml) carica la versione per browser (canale `html5`, preparata da
`tools/itch.sh`) e il client (canali `windows` e `linux`) con `butler` di itch.io, usando il segreto del repository
`BUTLER_API_KEY`. Il riepilogo del lavoro ha poi il devlog di quella versione, scritto da `tools/devlog.js` partendo da
`CHANGELOG.md` (`node tools/devlog.js [versione]`), pronto da incollare su itch.io.

---

## Comandi

### Tastiera e mouse

| Tasto | Azione |
|---|---|
| Clic sul terreno, **W A S D** o frecce | Muoversi |
| Clic su nemici, forzieri, oggetti, personaggi | Attaccare (se il nemico è lontano l'eroe ci va prima), aprire, raccogliere, parlare |
| **R** | Interagire con ciò che hai vicino |
| **Spazio** o **X** | Attacco: ogni pressione fa la mossa seguente della catena; tenuto premuto, il colpo caricato |
| **Maiusc** | Capriola (appena lo premi) · corsa (tenendolo premuto mentre ti muovi) |
| **E** | Capriola |
| **F** | Affondo (diverso per ogni arma) |
| **1 2 3 4** | Abilità delle arti marziali |
| **Q** | Bere una pozione |
| **Tab** | Blocca il bersaglio · passa al nemico dopo |
| **Z** | Domare il mostro indebolito più vicino |
| **H** | Montare o smontare da cavallo |
| **I** · **J** · **K** | Zaino · Missioni · Diario |
| **L** · **P** | Classifica · Giocatori |
| **M** | Mappa (in Tomorrow, la mappa del mondo) |
| **N** | I compagni (la stalla) |
| **C** | Aspetto dell'eroe |
| **O** | Opzioni |
| **V** | Ruota delle azioni (il tasto si può cambiare) · nel tuo borgo o nella tua casa, l'editor |
| **B** | Vista classica o vista 3D |
| **F8** | Modalità foto |
| **F9** | Pannello sviluppatore (sui server solo con la password admin) |
| **Invio** | Chat |
| **Esc** | Chiude la finestra aperta; con niente di aperto, il menu di pausa |
| Rotella del mouse | Zoom (in 3D avvicina la telecamera) |
| Tasto destro del mouse, trascinando | In 3D, gira la telecamera |

**Solo in Tomorrow:** **U** territorio, conquista e insediamenti · **Y** fazioni · **T** accamparsi · **G** gemme del
teletrasporto.

Ogni tasto apre e chiude la sua finestra, e si apre una finestra alla volta.

**I tuoi tasti** (dalla 8.17): Impostazioni → Comandi → Tastiera elenca ogni azione con il suo tasto. Premi **Cambia** e
poi il tasto nuovo: se era di un'altra azione, le due si scambiano. I tasti cambiati sono in dorato, e **Ripristina la
tastiera** riporta quelli qui sopra. Esc mette sempre in pausa e chiude.

### Controller
Funziona qualunque controller che il browser vede, via USB o Bluetooth: Xbox, PlayStation, Nintendo Switch Pro e anche
quelli generici, pure senza la disposizione standard (i loro pulsanti sono numerati e la croce può essere una «hat»).
Collegalo e premi un pulsante.

| Controller (Xbox · PlayStation) | Azione |
|---|---|
| Levetta sinistra | Muoversi (nei menu: scegliere) |
| Levetta destra | Girare la telecamera in 3D, zoom in 2D (nei menu: scorrere) |
| **A** · **✕** | Colpo (tenuto premuto: colpo caricato) · nei menu: conferma |
| **B** · **○** | Schivata · nei menu: indietro |
| **X** · **□** | Interagire |
| **Y** · **△** | Affondo |
| **LB RB LT RT** · **L1 R1 L2 R2** | Abilità 1 2 3 4 |
| Croce ↑ · ↓ · ← · → | Pozione · menu rapido (la ruota delle azioni) · Zaino · Missioni |
| **View** · **Create** | Mappa |
| **Menu** · **Options** | Pausa |
| **L3** · **R3** | Cavallo · vista 3D |

Nei menu, nelle finestre, nei dialoghi e nella pausa un riquadro dorato indica il pulsante scelto: lo sposti con la
levetta o la croce e lo premi con A. Ogni azione si sposta su un altro pulsante in Impostazioni → Comandi → Controller
(premi **Cambia** e poi il pulsante; lì i pulsanti si illuminano quando li premi, per provarli), con i simboli giusti per il
tuo controller, la zona morta delle levette, velocità e verso della telecamera, levette scambiate e vibrazione quando
vieni colpito.

Le scritte dei tasti seguono quello che usi: appena tocchi il controller la barra, la ruota, le abilità, i messaggi e i
suggerimenti mostrano i suoi pulsanti (con i simboli e i colori del tuo controller); appena premi un tasto o muovi il
mouse tornano i tasti.

### Telefoni e tablet
Sui dispositivi touch compaiono il **joystick** (in basso a sinistra, parte dal punto in cui tocchi), i pulsanti
**Colpo**, **Affondo**, **Schiva**, **Pozione** e le abilità, il pulsante verde **usa** quando c'è qualcosa vicino e il
**Menu** a griglia con tutte le finestre. Lo zoom si fa con due dita. I comandi si adattano da soli a telefoni,
pieghevoli e tablet, e si spostano e ridimensionano con l'**editor dell'HUD** (Impostazioni → Interfaccia).

### Meta Quest (realtà virtuale)
Nel browser del Quest compare il pulsante **Entra in VR**. Si gioca **in prima persona**, a grandezza naturale, con
l'arma in mano: si attacca muovendo il controller. Durante filmati e minigiochi si torna da soli a uno schermo sospeso.
La pagina deve essere aperta da un indirizzo **https** (o da `localhost`): vedi [Giocare dal Meta Quest](#giocare-dal-meta-quest).

<details>
<summary><b>I comandi dei controller</b></summary>

**Schermo sospeso**

| Comando | Controller |
|---|---|
| Puntare e cliccare / scorrere una finestra | Raggio del controller + grilletto / levetta destra su e giù |
| Muoversi | Levetta sinistra |
| Zoom | Levetta destra (avanti e indietro) |
| Interagire (R) / Schivata (o chiudi finestra) | A / B |
| Pozione / Zaino | X / Y |
| Colpo ad area / Affondo | Impugnatura sinistra / destra |
| Mappa / Rimettere lo schermo davanti | Premere la levetta sinistra / destra |

**Prima persona**

| Comando | Controller |
|---|---|
| Attaccare | Fendente con il controller destro · grilletto destro (nemico davanti) |
| Affondo / Colpo ad area | Stoccata in avanti · impugnatura destra / le due mani giù insieme · impugnatura sinistra |
| Camminare / Girarsi | Levetta sinistra (si cammina dove guardi, o davvero nella stanza) / levetta destra |
| Interagire / Schivata o chiudi | A, o grilletto puntato su una persona, porta o oggetto / B |
| Pozione / Zaino / Mappa | X / Y / premere la levetta sinistra |
| Menu della VR | Grilletto sinistro puntato nel vuoto: prima persona sì/no, rotazione, vignetta, distanza di visuale, velocità, altezza degli occhi |

</details>

---

## Le modalità

![Il menu](docs/menu.jpg)

Il menu è la **Corona di Voxel** in 3D: ogni gemma porta a una modalità.

| Gemma | Modalità | Che cos'è |
|---|---|---|
| Rubino | **Modalità Storia** | Il Regno Perduto: l'avventura principale, con quattro difficoltà. |
| Smeraldo | **Tomorrow** | Un mondo senza confini, mille anni dopo Aldoria, con un eroe e un salvataggio suoi. Si apre quando hai finito la Storia. |
| Ametista | **Parco giochi · Voxelia Studio** | L'editor per costruire e giocare i propri mondi. |
| Topazio | **Mondi della community** | I mondi pubblicati dagli altri giocatori sul server: si giocano, si votano, si commentano. |
| Diamante | **Prologo e filmati** | Il prologo e le scene della storia già viste. Sul server anche le [versioni precedenti](#versioni-precedenti). |
| Zaffiro | **Atto II · La città sepolta** | Spezzato dalla 8.4, quando è stata tolta Aldoria 3026: torna intero quando finisci l'Atto II (8.8), e da lì porta alla Storia. |
| Senza colore (la settima) | **Il Voxeliaverse · Le Aldorie del «e se...»** | Compare quando prendi il settimo frammento nel Cuore della Corona (8.9): si gira la Corona fino alla punta piccola fra il Diamante e il Rubino. |

### Il Cuore della Corona e il settimo frammento

Con tutte e sei le schegge si entra nel **Cuore della Corona**: un piazzale d'oro sospeso nel vuoto, con sei passerelle
verso sei stanze, una per scheggia. L'Eco della Corona non combatte più: ti fa da guida. In ogni stanza la scheggia ha
un potere, e serve per risolvere un enigma:

| Stanza | Enigma |
|---|---|
| 🔴 Rubino · il fuoco | Sette bracieri in cerchio: accenderne uno accende o spegne anche i due vicini. Vanno accesi tutti. |
| ⚪ Diamante · la verità | Tre file di tre ponti uguali sul vuoto, uno solo per fila regge: il Diamante li mostra per qualche secondo, poi bisogna ricordarseli. |
| 🟢 Smeraldo · il tempo | Un ponte crollato: lo Smeraldo lo riporta indietro nel tempo, ma si sbriciola dietro di te. |
| 🟣 Ametista · costruire | Tre blocchi da mettere sul vuoto per arrivare dall'altra parte: una sola strada riesce con tre. |
| 🟡 Topazio · il viaggio | Sei isole con due portali ciascuna: quelli sbagliati riportano all'inizio. |
| 🔵 Zaffiro · la memoria | Sei colonne si accendono in sequenza: va ripetuta, in giri da 4, 6 e 8. |

Gli enigmi sono difficili: dopo tre errori nella stessa stanza l'Eco dà un indizio. Si fanno una volta sola, e quello che
è risolto resta risolto. Risolte tutte e sei, al centro si apre il **settimo frammento**, il frammento dei Fondatori: un
filmato («Il mondo si scompone»), 20.000 monete, la Corona Riunita e la porta del Voxeliaverse.

### Il Voxeliaverse

Dalla 9.1 il Voxeliaverse continua la storia: sono le **Aldorie del «e se...»**, quelle in cui la storia è andata in un
altro modo. Ci si entra dal menu girando la Corona fino alla settima gemma, con l'eroe della Storia, oppure subito dopo
il filmato del settimo frammento.

- **La Riva secca.** Il letto asciutto del fiume di Aldoria continua nel vuoto viola. Lì aspetta l'uomo senza forma, e
  ci sono quattro porte di fango, una per ogni pagina del libro della dimensione A502. Le porte si aprono solo se hai
  trovato il libro, sepolto nel fiume di Aldoria dopo l'Atto II. La quinta porta riporta al menu.
- **Le quattro Aldorie.** Ognuna è costruita con la mappa vera di Aldoria di una versione vecchia del gioco:
  - *Il trono del Ciambellano* (e se l'eroe non fosse mai arrivato?): il villaggio della 2.0;
  - *La Regina di Pietra* (e se Elara non fosse scesa nella nebbia?): la città della 4.0;
  - *Thalassa sommersa* (e se Aldric avesse ascoltato il fratello?): la città con il fiume della 5.1;
  - *La città degli occhi chiusi* (e se Malakar non avesse spezzato la Corona?): la prima città grande della 6.0.
- **Ogni Aldoria è un capitolo breve.** Ascolti le persone che conosci, cambiate dalle loro scelte, guardi tre indizi
  e poi arriva il boss di quella realtà. Sconfitto lui, lascia una pagina del libro: la porta sulla Riva secca si
  accende. Le porte delle case e i cancelli sono murati; la porta viola riporta alla Riva. Se muori in una realtà ti
  svegli sulla Riva secca, senza perdere niente.
- **L'ultima pagina.** Con le quattro pagine l'uomo senza forma ti spiega perché solo nella tua Aldoria il fiume si è
  seccato. Si rilegge dal Diario.

### L'Atto III · La guerra delle realtà (10.0)

Dopo «L'ultima pagina» del Voxeliaverse, la prima volta che torni ad Aldoria la fontana della piazza crolla e al suo
posto si apre una crepa: dalle altre realtà, prese dall'ombra del prologo, arriva la guerra. È il finale della Storia.

- **Il raduno.** L'uomo senza forma ti chiede di radunare tutti: Re Malakar al castello, suo fratello Aldric in cella,
  la Regina Elara, Lia al tempio, Ugo alla bottega. L'obiettivo è sempre in alto, e il «!» indica chi ascoltare.
- **Le battaglie.** La piazza (i nemici escono dalla fontana spaccata), le mura di Aldoria, l'Aldoria perduta (un'Aldoria
  di un'altra realtà ridotta in macerie), i ponti fra le realtà (le isole del prologo, giocabili), il vuoto. I personaggi radunati, e i boss che hai risparmiato, **combattono accanto a te**. Se muori
  riparti dall'inizio della battaglia senza perdere niente; se esci, la battaglia ricomincia da capo.
- **Tredici filmati e otto brani nuovi**, i titoli di coda e una scena dopo i titoli. Si rivedono da «Prologo e filmati».
- **Il cristallo Phobes.** Alla fine le sette gemme si fondono (quelle che ti mancano le completa la storia): l'abilità
  Phobes (tasto 5, o il pulsante 💠), +20% di vita e di danno, il titolo «Portatore di Phobes».

<details>
<summary><b>Attenzione: questa parte racconta il finale</b></summary>

Nella guerra cadono il piccolo Tommaso, Aldric e Ugo. L'ombra, vinta, è il Viandante dei dilemmi della piazza, cioè
l'uomo senza forma: quando cade a terra Malakar lo infilza con il bastone, poi giura agli ultimi rimasti che insieme
scopriranno chi ha fatto tutto questo. Dopo la fine Aldoria è grigia e in rovina (molto al centro, poco
ai bordi e nei quartieri), ma funziona: al posto della fontana c'è il memoriale dei caduti, e la bottega di Ugo la tiene
la sua apprendista, Nina.
</details>

---

## La Modalità Storia

Re Aldric affida all'eroe la missione di ritrovare i **sei frammenti della Corona di Voxel**, custoditi dai signori dei
dungeon. Poi c'è la **Cittadella del Vuoto**, dove aspetta il Re Lich Malakar. Dalla 8.18 la strada passa dall'**Atto I · Le voci di Aldoria**:
sette capitoli con i personaggi della città, e ogni dungeon si apre finendo il capitolo prima. Ci sono le tre leggende
(il culto dell'Occhio, il Vuoto, la guerra dei Fondatori), il **Culto dell'Occhio** che ti osserva in ogni capitolo, il
**Palazzo di Tolomino** ad Aldoria Vecchia e, nella battaglia finale, la fase segreta del **Ciambellano dell'Occhio**. Aldoria nasconde anche segreti, pagine di
diario, un quartiere murato e più di un finale: il vero finale si conquista sotto Aldoria Vecchia, contro l'**Abominio**,
in una battaglia in cinque fasi.

- **Filmati** girati nei luoghi veri del gioco, con i personaggi e l'eroe con il suo equipaggiamento. Il **prologo**
  racconta in undici scene la storia della Corona. Ogni filmato si salta con «Salta» e si rivede dal menu.
- **Le scelte**: i boss dei dungeon si arrendono e tu decidi se risparmiarli o finirli. La tua via (misericordia, spada o
  equilibrio) cambia i prezzi, gli alleati e l'epilogo. Ogni giorno il Viandante in piazza porta un dilemma.
- **Thalassa**, il regno oltre il mare: dal livello 10 la Capitana Marina, al Porto, ci porta l'eroe. È un capitolo
  nuovo, con i Sigilli di Giada, il Tempio di Quetzal, le Tavolette di Giada e il mistero della Perla. Thalassa è una
  città bianca sulla baia, con il Palazzo della Regina, la Piazza del Serpente, la Taverna della Sirena, il Mercato
  delle spezie, i moli e il faro; la Giungla di Smeraldo ha la cascata, il fiume con i ponti di corda e il tempio fra le
  rovine.
- **Atto II · La città sepolta** (riscritto nella 8.8), dopo il vero finale: Aldoria trema ogni notte e il pozzo
  prosciugato di Aldoria Vecchia crolla su una scala. Sotto c'è **Eldora**, la città degli scribi e dei costruttori che
  Aldric il Primo seppellì, cancellandone tutti i nomi, per sigillare l'Occhio. Con Oriana la cartografa e Vael,
  l'ultimo scriba (un fantasma), liberi i tre Custodi legati al sigillo (Brunilde la Fonditrice delle Campane, Ysolde
  la Regina che nessuno ricorda, Orsolo il Custode dei Nomi), ognuno nel suo dungeon, poi affronti Aldric il Primo, il
  Re di Pietra, nel Palazzo Sepolto. Dodici Pietre della Memoria da leggere, domande ai personaggi che si aprono man
  mano che la storia va avanti, tre filmati. Finirlo riporta intero lo **Zaffiro** della Corona.

### Difficoltà

| Difficoltà | Nemici | Bottino | Quando si cade |
|---|---|---|---|
| **Facile** | vita −30%, danni −40% | più ricco | si rinasce in città |
| **Normale** | equilibrati | normale | si rinasce in città perdendo il 15% dell'oro |
| **Difficile** | vita +50%, danni +40% | meno ricco | si rinasce in città perdendo il 25% dell'oro |
| **Incubo** | vita ×2,2, danni ×2 | povero | **morte permanente**: il salvataggio viene cancellato |

In ogni difficoltà i nemici attaccano **in branco** e compaiono i **Campioni**, nemici più grossi con un alone dorato e
un bottino sicuro. I boss combattono in **tre fasi**, hanno un **punto debole** che li stordisce e sotto un quarto della
vita entrano nell'**ultima furia**. I mondi di Voxelia Studio tengono l'equilibrio scelto dal loro autore.

**La Minaccia del Regno** (8.6): nella Storia il regno diventa più pericoloso andando avanti, con la storia e con i
giorni di gioco passati. Va da 0 a 10 e si vede sotto l'orologio. A ogni livello i nemici imparano qualcosa: la guardia
dei guerrieri, le schivate delle bestie, le cariche e i colpi pesanti annunciati da cerchi rossi, i tiri a ventaglio,
la furia del branco; i Campioni hanno poteri (Scudo, Veloce, Vampiro, Esplosivo, Evocatore) e i boss nuove mosse
(Croce, Anello, Ultimo Respiro). Dal livello 2 le notti nelle zone aperte sono più pericolose, dal 3 i predoni
invadono i quartieri di Aldoria.

---

## Il combattimento

Si combatte cliccando dove si vuole colpire: l'eroe si gira verso il cursore e fa la mossa della sua arma. Un clic su un
nemico lontano fa camminare l'eroe fino a lui e poi attaccare. Il combattimento classico si riattiva in
Impostazioni → Comandi.

- **Catene e colpi caricati.** Ogni pressione fa la mossa seguente della catena di tre colpi; premere di nuovo appena la
  mossa finisce dà un **colpo perfetto** (+30%). Tenendo premuto si carica il colpo pesante.
- **Stamina.** Attacchi, capriole e corsa la consumano e si ricarica da sola (il massimo è 100 più il livello, fino a
  160). A zero si resta **senza fiato**: niente attacchi, capriole o corsa finché non torna al 30%.
- **Bersaglio** (Tab): l'eroe guarda sempre il nemico bloccato e ogni colpo va su di lui.
- **Combattimento reattivo** (8.13). Le pressioni non si perdono: una in qualsiasi momento della mossa prenota la
  seguente, e dopo che il colpo è arrivato la mossa dopo parte senza aspettare la fine di quella prima; il colpo arriva
  prima (a circa un terzo della mossa) e la capriola parte appena premi Maiusc. Ogni colpo è un affondo vero in avanti;
  quando prende il gioco si ferma un istante, il nemico diventa bianco e scivola indietro, le scintille volano dalla
  parte del colpo. Il terzo colpo della catena fa barcollare i nemici normali. In combattimento l'eroe guarda sempre il
  nemico con cui combatte (quello bloccato, l'ultimo colpito o quello che lo attacca), anche camminando di lato o
  all'indietro.
- **I nemici avvisano prima di colpire** (8.13). Si fermano, compare un **!** rosso e per terra un cerchio rosso che si
  riempie: quando è pieno colpiscono. Se esci dal cerchio vanno a vuoto; se rotoli proprio all'ultimo è una **schivata
  perfetta**: il tempo rallenta e il colpo dopo è un **contrattacco** con il doppio della forza.
- **Armi che crescono**: con l'uso prendono un nome e una mossa speciale. La **maestria** di ogni tipo d'arma sale fino
  a ★10 (+4% di danno per livello).
- **Domare i mostri**: un mostro sotto un terzo della vita si doma con un **Sigillo di doma** (tasto Z; i boss no). I
  compagni (tasto N, fino a 12 nella stalla) combattono al tuo fianco, crescono, si evolvono ai livelli 10 e 20 e si
  possono incrociare per far nascere specie nuove. Dagli incroci il piccolo può nascere con una **variante**: Cromatica,
  Perla, Corallo, Smeraldo, Ghiaccio, Ombra, Neon, Tempesta, Magma, Spettro, Oro, Stellare, Diamante e RGB, dalle comuni
  alle leggendarie (più è rara, più è forte; i genitori la possono passare). I compagni si rinominano nella stalla e si
  **scambiano** con gli altri giocatori; in rete si vede il compagno di ognuno e i suoi colpi arrivano a tutti.

<details>
<summary><b>Le mosse di ogni arma</b></summary>

| Arma | Catena | Colpo caricato | Affondo (F) |
|---|---|---|---|
| Pugnale, stocco | Taglio · Rovescio · Doppia pugnalata (sanguinamento) | Danza delle lame | Fendente rapido · Affondo di stocco |
| Spada | Fendente · Montante · Colpo del cavaliere (spinge lontano) | Turbine | Affondo |
| Ascia | Fendente pesante · Rovescio · Spaccascudi (+30% danni) | Salto del boia | Fendente |
| Martello, mazza | Colpo · Montante · Schianto (stordisce) | Terremoto | Schianto |
| Lancia | Stoccata · Stoccata alta · Spazzata | Carica | Stoccata |
| Tridente | Affondo · Affondo · Tre punte (tira a te) | Maremoto | Stoccata |
| Bastone, scettro | Dardo arcano · Dardo arcano · Catena di fulmini | Nova arcana | Colpo di bastone |
| Falce | Mietitura · Rovescio · Raccolto (ruba vita) | Danza della morte | Falciata |

Le mosse sono scritte anche nella scheda dell'arma, nello zaino. Le **arti marziali** del Maestro Dino, in caserma (tasti
1–4), sono il Palmo del Drago (livello 3), il Calcio del Tornado (5), il Passo dell'Ombra (8) e il Respiro della Tigre (10).

</details>

---

## Il mondo di Aldoria

![La Taverna del Drago Ubriaco](docs/taverna.jpg)

- **Aldoria, la città**: la piazza con la fontana e il mercato, il castello del Re, la biblioteca, la taverna, le
  botteghe, il tempio, il casinò, il motel, la caserma, la banca, la Torre della Corona e decine di case da visitare.
- **I quartieri**: Aldoria Nord (il Quartiere Nobile), Aldoria Est (Campi e Mestieri), il **Porto**, il **Borgo delle
  Ceneri** con le rovine di Aldoria Vecchia, e il **Colosseo** con l'arena PvP.
- **Il tempo**: un giorno di gioco dura 24 minuti. Di giorno i cittadini sono in giro, di sera tornano a casa e di notte
  restano le guardie (e l'esperienza vale il 20% in più). Ogni mezz'ora c'è un **evento del mondo**: un drago, una
  meteora o un mercante raro.

### Fuori dalle mura

| Zona | Livello | Boss | Da vedere |
|---|---|---|---|
| Foresta di Elmwood | 1 | Troll della Foresta | radura delle lucciole, cerchio di pietre, capanna del Cacciatore, Grande Quercia |
| Deserto di Khem | 4 | Faraone Eterno | oasi del Mercante Amir, Piramide con la Sfinge, città sepolta, necropoli |
| Picchi Gelidi | 7 | Drago di Brina | rifugio di Ilva, villaggio congelato, lago ghiacciato, grotte di cristallo |

### I dungeon
I dungeon cambiano forma a ogni discesa e **rinascono a ogni vittoria**, più forti e più ricchi. Nei piani ci sono
forzieri, pagine di diario, **falò** e la scala che si apre tirando **due leve insieme**. Prima di entrare si possono
scegliere **maledizioni** che rendono il dungeon più duro e il bottino più ricco.

| Dungeon | Ingresso | Livello | Piani | Boss |
|---|---|---|---|---|
| Tana dei Goblin | Foresta di Elmwood | 2 | 2 | Re Goblin Grugnak |
| Cripta Dimenticata | Borgo delle Ceneri | 4 | 3 | Necromante Velka |
| Piramide di Khem | Deserto di Khem | 6 | 3 | Sfinge Antica |
| Caverne di Cristallo | Picchi Gelidi | 8 | 3 | Regina dei Ragni |
| Fucina Infernale | Picchi Gelidi | 10 | 3 | Signore della Fiamma Ignis |
| Abisso Sommerso | Porto (pozzo delle alghe) | 12 | 3 | Leviatano |
| Tempio di Giada | Giungla di Smeraldo (Thalassa) | 14 | 3 | Quetzal, il Serpente di Giada |
| Cittadella del Vuoto | Castello di Aldoria | 15 | 4 | Re Lich Malakar |

![Nella Piramide di Khem, al primo piano](docs/dungeon.jpg)

La **Torre della Corona** è la sfida del giorno: piani costruiti a caso, uguali per tutti e sempre più difficili, con le
benedizioni e la classifica del plugin Torre. Ad Aldoria sta a nord-est, sull'erba vicino all'Osservatorio. Dopo ogni
piano si sceglie una benedizione (anche dall'altare al centro della sala), poi si apre la scala.

### Il mare e le battaglie
- **Battaglia navale** contro la *Vedova Nera* del Capitano Scarlatto, con cannonate e arrembaggio.
- **I campi di battaglia di Ryan il Pelato**: cinque battaglie in cui si comanda un esercito.

---

## L'eroe e l'equipaggiamento

- **Aspetto** (tasto C): pelle, capelli, occhi, barba, vestiti, mantello e corporatura.
- **Quattro posti**: arma, elmo, corazza e scudo. Ogni oggetto si vede addosso all'eroe, con lo stesso modello
  dell'icona nello zaino.
- **L'armeria** (8.19): 20 tipi di arma, ognuno con la sua catena di tre colpi e il suo colpo caricato (katana, scimitarra,
  mazza chiodata, flagello, alabarda, spadone, stocco, ascia bipenne, martello da guerra, bastone runico, lancia draconica e
  falcione, oltre a quelle classiche); l'armatura e l'elmo di otto fazioni (Guardia di Aldoria, Gilda dei Mercanti, Collegio
  Arcano, Ordine del Tempio, Gente dei Campi, Fratellanza del Porto, Culto dell'Occhio e Legione Nera); 9 tipi di scudo.
- **Rarità**: Comune, Raro, Epico, Leggendario e Arena. I boss lasciano anche **oggetti unici**.
- **Fucina di Borin**: set completi, forgia di oggetti rari ed epici e potenziamento fino a **+5**.
- **Zaini** da 24 fino a 48 posti. Gli oggetti si bloccano, si gettano, si vendono o si distruggono.
- **Pozioni** (tasto Q): ognuna ridà il 35% della vita, con 2,5 secondi tra un sorso e l'altro.

![Lo zaino, con l'equipaggiamento indossato e i filtri](docs/zaino.jpg)

![Le icone dello zaino accanto all'eroe che le indossa](docs/equipaggiamento.png)

---

## Cose da fare

| | |
|---|---|
| **Missioni** | 130 missioni ad Aldoria (punto esclamativo giallo), più il capitolo di Thalassa |
| **Pesca** | 25 specie dal molo e dalla barca, con la gara di pesca del plugin |
| **Mestieri** | Alla Bottega dei mestieri si cucina, si fanno pozioni e si forgia; le ricette si scoprono provando gli ingredienti |
| **Cavalli** | Allo Stallo dei Campi, con la corsa a cavallo |
| **Carte** | Il duello delle carte elementali in taverna, con i personaggi di Aldoria |
| **Animali** | Un amico dal Negozio degli animali che ti segue e scava per te |
| **Scavare** | Con la pala si trovano tesori sepolti e grotte segrete |
| **Casinò e motel** | Slot, dadi, roulette e blackjack; una stanza con il letto per dormire (e sognare) |
| **Foto** | Modalità foto (F8) con pose, filtri e cornice |
| **Scoperte** | Il diario di luoghi, creature, risorse e pesci, con i premi |
| **Classifiche** | Ogni settimana pesca, Colosseo, dungeon e città premiano i primi tre con titoli e mantelli |

---

## Tomorrow

Mille anni dopo Aldoria la Corona è distrutta e il mondo si è ricomposto in terre nuove. Tomorrow ha un eroe e un
salvataggio suoi: la partita della Storia non viene toccata.

![Sassofosca, un villaggio di Tomorrow, con la piazza, la Bacheca dei Contratti e le case](docs/tomorrow.jpg)

### Un mondo che non finisce
- Il mondo è fatto di **regioni** generate mentre cammini, con cinque biomi (prati, boschi, deserti, vette innevate, lande
  di cenere), fiumi e sentieri che continuano da una regione all'altra.
- **Villaggi e città** con strade, piazza, mercato, case in cui si entra e gente che segue le sue abitudini.
- **Dungeon** con nome proprio e un boss con abilità mescolate; **mostri sempre diversi**, più forti man mano che ti
  allontani. Il livello non ha limite.
- **Mappa del mondo** (M), **campo** (T) per riposare e cucinare, **gemme del teletrasporto** (G) e la Pietra del viaggio.
- **Meteo e stagioni** che cambiano i raccolti e i viaggi.

![La mappa del mondo di Tomorrow, con città, villaggi, dungeon e la scheda della regione](docs/mappa.jpg)

### Contratti, oggetti unici e scambi
- **La Bacheca dei Contratti** in ogni villaggio propone ogni giorno contratti nuovi e unici (taglie, infestazioni,
  spedizioni, reliquie, assedi, messaggi, battaglie), con bersagli con nome, patti che alzano la posta, stelle e la
  reputazione con sei fazioni.
- **Oggetti unici**: ogni oggetto nasce da un seme che decide forma, rarità, qualità, poteri, nome, storia e numero di
  serie. Negli scambi viaggia solo il seme, così un oggetto non si può gonfiare a mano.
- **Scambi** fra eroi di unici, reperti, oro e pozioni, con la **provenienza** di ogni oggetto.
- **La Bacheca delle missioni** (plugin Bacheca): consegne e cacce che i giocatori si danno tra loro.

### Il tuo regno

| | |
|---|---|
| **Conquista** (U) | Pianta lo stendardo in una regione selvaggia e abbatti i suoi mostri: al 100% la regione è tua |
| **Città** | Fino a 8 città, ognuna fino al livello 15, con edifici, tesoro, abitanti, tasse ed esercito; si riparte dalla capitale |
| **Editor del borgo** (V) | Sposta e costruisci edifici, case, strade, piazze, mura, arredi e cubi a blocchi; edifici su misura |
| **Risorse** | Legna, pietra, argilla e ferro dalle terre selvagge, da Segheria, Cava e **Miniera** (dove si scava a mano) |
| **Cittadini** | Mangiano, bevono, vogliono lavoro e felicità: se mancano se ne vanno o protestano |
| **Esercito** | La Caserma addestra i soldati che difendono le terre e combattono con te |
| **La tua casa** | Il deposito, gli interni da arredare, la lavagna dei messaggi e la mensola dei trofei |
| **Carovane** | Portano merci alle tue città o ai villaggi; i banditi le possono assaltare |
| **Fazioni** (Y) | Sei fazioni con stemma e terre; ti unisci a una o fondi la tua. In rete la fazione costruisce una città comune |
| **Guerre** | Le fazioni assaltano le tue terre e si dichiarano guerra, con assedi a orario (plugin Territori e Fazioni) |

---

## La vista 3D e la grafica

Si passa dalla vista classica alla vista 3D in qualsiasi momento con il tasto **B**, con il pulsante **3D** o dal menu
di pausa.

- **Telecamera** dietro l'eroe: si gira con il tasto destro (o due dita) e si avvicina con la rotellina (o il pizzico).
  Muri e alberi davanti all'eroe diventano trasparenti.
- **Luce e materiali**: il sole segue l'ora, con ombre, stelle di notte e torce che illuminano davvero. L'acqua riflette
  il cielo e l'orizzonte arriva fino alle montagne. Lo stile è voxel (cubi a spigoli netti) o liscio.
- **Opzioni** (Impostazioni → Vista 3D e → Grafica): dettaglio, ombre, erba, orizzonte, campo visivo, nebbia,
  risoluzione interna con upscaling e nitidezza in stile FSR. Se il gioco rallenta, la risoluzione scende da sola.
- Nei filmati, nella pesca, nella navigazione e nell'editor si torna da soli alla vista classica. Serve WebGL 2.

---

## Musica

Tutta la musica è generata in tempo reale dal sintetizzatore del gioco (Web Audio): **70 brani scritti** nota per nota,
con melodia, accordi, basso, accompagnamento e batteria, e brani procedurali per le zone speciali. Ogni zona e ogni
edificio di Aldoria ha il suo brano: la taverna balla una giga, la fucina batte sull'incudine, il tempio canta in coro.
Gli strumenti sono 19. La musica si sceglie dalle Impostazioni o dal menu di pausa: automatica, un brano fisso, la radio o
spenta.

---

## Voxelia Studio

![Voxelia Studio](docs/studio.jpg)

Il **Parco giochi** è un editor per creare avventure con gli stessi blocchi, arredi, personaggi, nemici e musiche del
gioco, provarle al volo (**▶ Prova**) e giocarle dall'inizio alla fine.

- **Mappe** da 16×16 a 96×96, collegate da porte, con 14 modelli di partenza.
- **Personaggi** con dialoghi a nodi, mestieri e passeggiate; **missioni**, **oggetti e armi** con effetti speciali.
- **Eventi** con variabili, condizioni e 26 azioni; **compositore di brani**; **cinematiche**.
- **Controllo del mondo** (🩺): trova porte senza destinazione, missioni impossibili e oggetti irraggiungibili.
- I mondi si salvano nel browser e si **esportano** in un file `.voxelia.json`. C'è un mondo di esempio, «La Valle di
  Pratofiorito».

## Mondi della community

Con un server, i mondi di Voxelia Studio si **pubblicano** (pulsante **Pubblica** nell'editor) e compaiono nel browser
dei mondi: in evidenza, di tendenza, più votati e più giocati, con ricerca, filtri, galleria, stelle, recensioni e
commenti. Gli admin possono nascondere mondi, rispondere alle segnalazioni e bloccare gli autori.

---

## Impostazioni, lingue e salvataggi

- **Impostazioni** in 8 categorie: Generale, Audio, Grafica, Prestazioni, Animazioni, Interfaccia, Comandi e Cursore,
  più la Vista 3D.
- **Lingue**: **English**, la lingua di partenza (dalla 8.7: si traduce il gioco man mano, a tappe; la prima tappa copre menu,
  impostazioni, interfaccia e Storia, la seconda (8.10) i sistemi del gioco e il combattimento, la terza (8.11) Tomorrow, la vista 3D e VR e il Voxeliaverse, la quarta (8.12) Voxelia Studio, i messaggi del server e il pannello admin); **italiano**, la lingua in cui il gioco è scritto; **eldoriano**, la lingua antica del regno.
  Si cambia in Impostazioni → Generale → Lingua.
- **Salvataggi**: tutto resta nel browser (`localStorage`): la partita, Tomorrow a parte, le impostazioni, l'aspetto
  dell'eroe, i mondi di Voxelia Studio e i filmati già visti. Il salvataggio si aggiorna da solo, anche chiudendo la
  pagina, e resta compatibile da una versione all'altra.
- **Esportare e importare l'eroe**: nel menu della Storia e di Tomorrow (e nel menu di pausa, per esportare) l'eroe si
  scarica in un file `.voxelia-eroe.json` e si ricarica da lì, anche su un altro computer. Il file ha tutto l'eroe tranne
  il codice della stanza; all'importazione il gioco controlla che sia intero e non ritoccato, e se c'è già un eroe chiede
  le due conferme, con la possibilità di esportarlo prima. Gli eroi in difficoltà Incubo non si esportano e non si
  importano, perché la loro morte è permanente.
- **Sovrascrivere una partita** chiede due conferme: una schermata nel menu con l'eroe che si perde, poi un avviso in
  basso da confermare entro 12 secondi. Senza la seconda conferma non si cancella niente.
- **Dati sulle prestazioni** (dalla 8.16): quando si gioca da un sito (il server, itch.io), il gioco manda dati anonimi
  sulle prestazioni a [Glitchless](https://www.glitchless.gg): quanto è fluido (tempi dei fotogrammi e scatti, con browser,
  sistema, dimensioni dello schermo e una fascia approssimativa della scheda video), gli errori e cosa succede nella partita con le parole del gioco
  (modalità, difficoltà e vista, la zona, i dungeon iniziati, finiti o lasciati, le sconfitte, i boss battuti, in
  multigiocatore il ping e le cadute della connessione). Nessun ID del giocatore, nessuna posizione sulla mappa, niente
  nomi degli eroi, chat o dati personali; il codice stanza parte cifrato. Si spegne in Impostazioni → Prestazioni →
  «Condividi dati anonimi sulle prestazioni» e resta spento anche alla visita successiva. Aperto come file dal computer,
  il gioco non manda niente. Il codice è in `src/telemetria/`.

---

## Versioni precedenti

La cartella [`releases/`](releases/) contiene le build pubblicate, dalla 4.5 a oggi, con l'elenco in
[`releases/LEGGIMI.md`](releases/LEGGIMI.md).

Sul server si giocano anche dal menu: pulsante **Versioni precedenti** o gemma Diamante. Ogni versione vecchia si apre
da `/versioni/<versione>/` con due garanzie:
- **solo da soli**: niente chat, arena, scambi, mondi della community o plugin (il browser le vieta ogni connessione);
- **salvataggi separati**: ogni versione scrive in una sua parte del salvataggio e non tocca la partita attuale.

---

## Il server multigiocatore

`server.js` avvia il server per Node.js 16+ **senza dipendenze npm**. Serve il gioco e il pannello admin, tiene le
**stanze** (chi scrive lo stesso codice gioca insieme), la **chat** con i link cliccabili, gli **scambi**, l'**arena
PvP** con il suo negozio, la **classifica**, i **cicli dei dungeon** e l'**orologio del mondo** condivisi, i **nemici
condivisi** (tutti vedono gli stessi), i **Mondi della community** e i **plugin**.

Il gioco, le versioni precedenti e il pannello admin si preparano una volta e restano in memoria **già compressi**
(brotli o gzip, secondo il browser): il gioco arriva in circa 0,8 MB invece di 3, e chi torna riceve solo la conferma
che non è cambiato (ETag). `/salute` risponde subito, per i controlli di salute.

### Variabili d'ambiente

| Variabile | Predefinito | A cosa serve |
|---|---|---|
| `PORT` | `3000` | Porta HTTP e WebSocket |
| `ADMIN_PASSWORD` | (chiesta all'avvio) | Password del pannello admin. Senza terminale ne viene generata una e stampata nel registro. |
| `TLS_CERT` / `TLS_KEY` | (nessuno) | Certificato e chiave PEM: il server parla **https** e i WebSocket passano in **wss** |
| `DATA_FILE` | `voxelia-data.json` | Classifica, punti arena, cicli dei dungeon, impostazioni, ban, dati dei plugin |
| `MONDI_DIR` | `mondi/` | Cartella dei mondi pubblicati |
| `PLUGINS_DIR` | `plugins/` | Cartella dei plugin |

### Il pannello admin
Si apre su `http://indirizzo:porta/admin`.

| Pagina | Cosa fa |
|---|---|
| **Panoramica** | Stato del server |
| **Giocatori** | Lista dei giocatori, con cura, teletrasporto ed espulsione |
| **Stanze** | Stanze aperte e dungeon |
| **Chat** | Chat e annunci |
| **Classifica** | La classifica |
| **Ban e silenzi** | Ban e silenzi |
| **Impostazioni** | Massimo di giocatori, stanze chiuse, PvP, scambi e chat, messaggio del giorno, moltiplicatori, mondi della community |
| **Registro** | Il registro degli eventi |
| **Plugin** | Plugin accesi e spenti, errori, comandi e pagine |
| **Mondi** | Moderazione dei mondi pubblicati |
| **Server** | Memoria, carico e backup dei dati |

**Il pannello sviluppatore sui server** è solo per gli admin: il pulsante 🛠 non si vede, e F9 (o `#dev` in fondo
all'indirizzo) chiede la password admin, che controlla il server. Ogni azione finisce nel registro del pannello admin.
Aprendo `voxelia.html` dal disco il pannello resta quello di sempre.

### Giocare dal Meta Quest
Il Quest offre la realtà virtuale solo su pagine **https** o su `localhost`.

<details>
<summary><b>Tre modi per avere l'https</b></summary>

1. **Server online o tunnel** (la più semplice). Sul server pubblicato l'https c'è già. In casa basta un tunnel, poi si
   apre sul Quest l'indirizzo `https://` che stampa:
   ```sh
   cloudflared tunnel --url http://localhost:3000
   # oppure: ngrok http 3000
   ```
2. **HTTPS dal server, in rete locale.** Crea un certificato per l'indirizzo del PC e avvia il server con `TLS_CERT` e
   `TLS_KEY`:
   ```sh
   # con mkcert
   mkcert 192.168.1.20 localhost
   TLS_CERT=192.168.1.20+1.pem TLS_KEY=192.168.1.20+1-key.pem node server.js
   # oppure autofirmato con openssl
   openssl req -x509 -newkey rsa:2048 -nodes -days 365 -keyout key.pem -out cert.pem \
     -subj /CN=192.168.1.20 -addext "subjectAltName=IP:192.168.1.20,DNS:localhost"
   TLS_CERT=cert.pem TLS_KEY=key.pem node server.js
   ```
   Sul Quest apri `https://192.168.1.20:3000` e accetta il certificato (**Avanzate → Procedi**).
3. **Cavo USB con `adb reverse`** (con la modalità sviluppatore del Quest attiva):
   ```sh
   adb reverse tcp:3000 tcp:3000
   ```
   Poi sul Quest apri `http://localhost:3000`.

</details>

---

## Plugin del server

I plugin sono file `.js` nella cartella `plugins/`. Si caricano all'avvio o con **Plugin → Ricarica** nel pannello admin,
e si accendono e spengono senza riavviare. Come scriverne uno è spiegato in [plugins/LEGGIMI.md](plugins/LEGGIMI.md); le
loro versioni sono in [plugins/CHANGELOG.md](plugins/CHANGELOG.md).

L'acqua del borgo in rete e il mondo stagionale sono servizi di Tomorrow avviati con il server. I loro archivi restano
nei file `<DATA_FILE>.acqua.*.json` e `<DATA_FILE>.stagione.*.json`.

> ⚠️ Un plugin è codice che gira sul server con tutti i permessi: installa solo plugin di cui ti fidi.

<details>
<summary><b>I 29 plugin inclusi</b></summary>

| Plugin | Cosa fa |
|---|---|
| **Albo degli eroi** (`albo.js`) | Pagina web con la scheda di ogni eroe e il comando `/albo` |
| **Bacheca** (`bacheca.js`) | Le missioni dei giocatori di Tomorrow: consegne e cacce con un premio in oro (`/bacheca`) |
| **Boss del mondo** (`boss.js`) | Un boss enorme da affrontare tutti insieme, con premi in base al contributo (`/boss`) |
| **Case** (`housing.js`) | Una casa per ogni eroe da arredare, con deposito, pet e il Borgo delle Case (`/casa`) |
| **Caccia al tesoro** (`tesoro.js`) | Un tesoro nascosto in città con indizi a tappe (`/tesoro`) |
| **Classifiche** (`classifiche.js`) | Le classifiche della settimana con titoli e mantelli (`/classifiche`) |
| **Discoteca** (`discoteca.js`) | Una discoteca con DJ, brani da YouTube e SoundCloud, coda, voti e luci (`/discoteca`) |
| **Emote e fumetti** (`emote.js`) | Emote con il fumetto sopra la testa (`/saluta`, `/ridi`, `/balla`…) e la ruota delle emote |
| **Esempio** (`esempio.js`) | Un plugin di prova da cui partire |
| **Fazioni** (`fazioni.js`) | Le fazioni dei giocatori di Tomorrow: ruoli, permessi, città comune, guerre e assedi (`/fazione`) |
| **Foto** (`foto.js`) | La Galleria del server per le foto della modalità foto (`/foto`) |
| **Gara di pesca** (`pesca.js`) | Albo dei record, gare a tempo e annunci dei pesci leggendari |
| **Gruppi d'avventura** (`gruppi.js`) | Gruppi fino a 4 eroi con chat, esperienza e oro condivisi (`/gruppo`) |
| **Guardiano** (`guardiano.js`) | Riconosce oro, livelli e oggetti ottenuti con trucchi, con una pagina admin delle prove |
| **Guardie e ladri** (`guardieladri.js`) | Nascondino a squadre in un quartiere (`/guardie`) |
| **Lavagna** (`lavagna.js`) | La lavagna dei messaggi nelle case, con i coinquilini (`/lavagna`) |
| **Mercatino di Aldoria** (`mercato.js`) | Compravendita di oggetti tra giocatori, anche offline (`/mercato`) |
| **Notti di caccia** (`notti.js`) | Eventi notturni con esperienza moltiplicata e gara a punti (`/evento`) |
| **Posta e amici** (`posta.js`) | Messaggi per chi è offline (`/posta`) e avvisi sugli amici (`/amici`) |
| **Premio giornaliero** (`giornaliero.js`) | Un premio al giorno, più ricco giorno dopo giorno (`/giornaliero`) |
| **Ritorno ad Aldoria** (`hub.js`) | `/hub` riporta ad Aldoria da qualunque zona |
| **Il Sindaco di Aldoria** (`sindaco.js`) | Elezione settimanale del sindaco e decreti (`/vota`, `/sindaco`) |
| **Speedrun dei dungeon** (`speedrun.js`) | Cronometro, classifiche, record e sfida della settimana (`/speedrun`) |
| **Stress test** (`stress.js`) | Bot finti che giocano sul server per misurare latenza, memoria ed errori |
| **Taglie del giorno** (`taglie.js`) | Nuove taglie ogni giorno (`/taglie`) |
| **Teletrasporto** (`tpa.js`) | `/tpa <nome>` per raggiungere un altro eroe, se accetta |
| **Territori** (`territori.js`) | Le terre di Tomorrow condivise: assedi, saccheggi e cronaca (`/terre`) |
| **Torneo dell'arena** (`torneo.js`) | Tornei a eliminazione diretta nel Colosseo, con tabellone e premi |
| **Torre** (`torre.js`) | Classifica del giorno della Torre della Corona: piani superati e tempo (`/torre`) |

</details>

---

## Pubblicare il server online

### Docker
Il `Dockerfile` crea un'immagine con server, gioco, versioni precedenti, pannello admin e plugin (da `node:20-alpine`,
con un utente non root e un controllo di salute). I dati persistenti stanno in `/data`.

```sh
docker build -t voxelia .
docker run -d -p 3000:3000 -e ADMIN_PASSWORD='la-tua-password' -v voxelia-data:/data --name voxelia voxelia
```

### Docker Compose
`docker-compose.yml` avvia l'immagine pubblicata su GitHub Container Registry (`ghcr.io/xvxvxvxvvxvxvvxvxv/voxelia`):

```sh
ADMIN_PASSWORD='la-tua-password' docker compose up -d
```

L'immagine la pubblica il workflow `.github/workflows/docker.yml` a ogni push su `main`, con l'etichetta della versione
del gioco e `latest`. Per l'https dal container, metti `cert.pem` e `key.pem` in `certs/` e togli i commenti alle righe
`TLS_CERT`, `TLS_KEY` e `./certs` in `docker-compose.yml`.

### Suga
Il server ufficiale gira su [Suga](https://suga.app). Il container si costruisce **da questo repository** a ogni push
su `main`, con un endpoint HTTPS sulla porta 3000, un volume su `/data` e `ADMIN_PASSWORD` come variabile sensibile.
Dopo il push la nuova versione è online in un paio di minuti, e nel registro compare
`Voxelia <versione> in ascolto sulla porta 3000`.

---

## Struttura del progetto

```
voxelia.html            il gioco completo, generato da build.sh (non si modifica a mano)
server.js               server multigiocatore, pannello admin, plugin, mondi e versioni precedenti
admin.html              interfaccia del pannello admin (in inglese o in italiano: pulsante 🌐 in basso a destra)
build.sh                unisce i sorgenti in voxelia.html e ne controlla la sintassi
tools/verifica.sh       la verifica prima di pubblicare (build, sintassi, versioni, server di prova)
tools/prova.js          la prova automatica: le modalità, i salvataggi e due giocatori in rete (serve Playwright)
tools/bilancia.js       il bilanciamento: un robot gioca i dungeon e dice quanta vita costa ogni nemico
CHANGELOG.md            le modifiche in inglese, dalla più recente (finisce anche dentro il gioco)
CHANGELOG.it.md         tutte le modifiche in italiano, dalla prima versione (anche questo dentro il gioco)
README.it.md            questo file; README.md è la versione in inglese
src/                    i sorgenti del gioco
plugins/                plugin del server (con LEGGIMI.md e CHANGELOG.md)
releases/               le build delle versioni pubblicate, con l'elenco in LEGGIMI.md
docs/                   immagini di questo README
Dockerfile              immagine del server
docker-compose.yml      avvio con Docker Compose
.github/workflows/      la verifica a ogni push e PR, e la pubblicazione dell'immagine su GitHub Container Registry
```

I sorgenti stanno in cartelle, una per parte del gioco:

| Cartella | Che cosa c'è |
|---|---|
| `src/base/` | Le basi: motore, dati, mondo, disegno, eroe, interfaccia, rete, avvio |
| `src/storia/` | La Modalità Storia: Aldoria, i filmati, Thalassa, le scelte e il finale |
| `src/combattimento/` | Combattimento, boss, dungeon, compagni, elementi e chimere |
| `src/tomorrow/` | Tomorrow: il mondo senza fine, i borghi, le fazioni e le guerre |
| `src/corona/` | Il menu della Corona, i frammenti, il Cuore della Corona e l'Album |
| `src/voxeliaverse/` | Il Voxeliaverse (9.1): la Riva secca e le Aldorie del «e se...» sulle mappe delle versioni vecchie |
| `src/atto3/` | L'Atto III · La guerra delle realtà (10.0): il motore dei passi, i compagni, i nemici e l'ombra, le zone, Aldoria dopo, musiche, filmati, Phobes |
| `src/studio/` | Voxelia Studio (l'editor) e i Mondi della community |
| `src/grafica/` | La vista 3D, la realtà virtuale e le opzioni grafiche |
| `src/sistemi/` | Le parti comuni a tutto il gioco: eventi, mestieri, animali, foto, menu, correzioni |
| `src/lingua/` | Le lingue: il motore che traduce il gioco mentre lo mostra e le traduzioni in inglese |

Restano direttamente in `src/` solo `head.html` (la pagina) e `9_changelog.js` (generato da `build.sh`).

`build.sh` mette in fila `src/head.html` e tutti i file `[numero]_*.js` delle cartelle in ordine alfabetico del **nome
del file**, qualunque sia la cartella (`LC_ALL=C`, per cui `75_tempo.js` viene prima di `7_net.js`). Due file con lo
stesso nome in cartelle diverse fermano la build. Tutto il codice condivide un unico ambito globale: i file successivi
possono estendere o sostituire le funzioni di quelli precedenti. Per questo i file nuovi si aggiungono in fondo, con un
nome che viene dopo gli altri (`8zzzzk_…`, `8zzzzl_…`), nella cartella della parte del gioco che toccano.

<details>
<summary><b>Che cosa c'è in ogni file di <code>src/</code></b></summary>

**Le basi**

| File | Contenuto |
|---|---|
| `head.html` | Pagina, stili, menu e struttura dell'interfaccia |
| `base/1_core.js` | Utilità, proiezione isometrica, disegno delle scatole voxel, motore audio, versione (`GAME_VER`) |
| `base/2_data.js` | Modelli voxel, oggetti e rarità, nemici, zone, dungeon, personaggi, missioni, interni |
| `base/3_world.js` | Generazione del mondo: città, zone aperte, dungeon, interni, porte |
| `base/4_render.js` | Disegno del mondo e degli arredi, scene, pesca, battaglia navale, mappa, sogni, Dimension, traduzioni, icone |
| `base/4a_aldoria.js` | Aldoria più grande: edifici nuovi e arredi degli interni |
| `base/4b_fast.js` | Grafica più veloce: muri e arredi fermi disegnati una volta sola in fogli di sprite |
| `base/5_game.js` | Eroe, combattimento, bottino, missioni, interazioni, aggiornamento del mondo, salvataggio |
| `base/6_ui.js` | HUD, finestre (zaino, missioni, negozi, dialoghi, casinò…), impostazioni, novità |
| `base/75_tempo.js` | Giorno e notte |
| `base/76_icone.js` | Icone dell'HUD in pixel art |
| `base/77_scene.js` | Animazioni sceniche: inquadrature, iride, stendardi, oggetti che volano |
| `base/78_aspetto.js` | Aspetto dell'eroe, modelli dell'equipaggiamento indossato, ritratti |
| `base/78b_armeria.js` | L'armeria (8.19): modelli, nomi e icone delle 12 armi nuove, delle armature e degli elmi delle fazioni, dei 6 scudi nuovi |
| `base/79_hudedit.js` | Editor dell'HUD |
| `base/7_net.js` | Multigiocatore (WebSocket verso `server.js`), chat con i link |
| `base/8_main.js` | Menu animato, musiche scritte, storia, piazza e routine della città, castello, Malakar, animazioni, luoghi, dialoghi, aspetto dei personaggi |
| `base/8_main0_attivita.js` | La pesca, Stefano e la Puledra, le battaglie di Ryan il Pelato, Manuel |
| `studio/8_main1_studio.js` | Voxelia Studio: l'editor, i mondi da giocare, le finestre, le musiche, le cinematiche, le icone, gli strumenti |
| `base/8_main2_avvio.js` | Avvio, salvataggi e menu, tastiera, ciclo principale, cursore |
| `9_changelog.js` | Generato da `build.sh` a partire da `CHANGELOG.md` e `CHANGELOG.it.md`: non si modifica a mano |
| `lingua/9a_lingua.js` | Il motore delle lingue (8.7): l'inglese è la lingua di partenza; traduce testi, suggerimenti, scritte disegnate e finestre del browser, con le parti che cambiano ({0}, {1}…) |
| `lingua/9b_en_base.js` | Le traduzioni in inglese di menu, impostazioni, interfaccia e Modalità Storia (dal testo italiano all'inglese) |
| `lingua/9c_en_atto2.js` | Registra l'inglese dell'Atto II (8.8), scritto accanto all'italiano in `storia/8zzzzs_atto2.js`, e della Corona con sei schegge |
| `lingua/9d_en_sistemi.js` | Le traduzioni in inglese dei sistemi del gioco e del combattimento (8.10): mestieri, compagni, Serraglio, animali, cavalli, carte, foto, Torre, maledizioni, pannello sviluppatore |
| `lingua/9e_en_tomorrow.js` | Le traduzioni in inglese di Tomorrow, della vista 3D e VR, degli oggetti unici e del Voxeliaverse (8.11): contratti, fazioni, borghi, case, miniere, carovane, guerre e assedi, stagioni |
| `lingua/9f_en_studio.js` | Le traduzioni in inglese di Voxelia Studio e dei mondi della community (8.12): editor, strumenti, personaggi, missioni, musica, cinematiche, il mondo di esempio, pubblicazione e recensioni |
| `lingua/9g_en_server.js` | Le traduzioni in inglese dei messaggi che il server e i plugin mandano al gioco (8.12): si traducono quando arrivano nel gioco, così il server continua a scrivere in italiano |

**Storia, Aldoria e filmati**

| File | Contenuto |
|---|---|
| `storia/8t_touch.js` | Comandi touch per telefoni e tablet |
| `storia/8u_musiche.js` | Le canzoni degli edifici, gli strumenti e le batterie nuove |
| `storia/8v_abominio.js` | Il vero finale: l'Abominio in cinque fasi, l'ombra della Regina Elara, lo scudo di Malakar |
| `storia/8v_sfida.js` | La difficoltà della Modalità Storia: nemici più forti, branco, Campioni, ultima furia dei boss |
| `storia/8w_icone.js` | Icone voxel in tutto il gioco |
| `storia/8x_dev.js` | Pannello sviluppatore (sui server, con la password admin controllata dal server) |
| `storia/8y_film.js` | Il motore dei filmati: luoghi veri, attori che camminano, telecamera, sottotitoli |
| `storia/8y_film2.js` | I filmati della storia, della battaglia navale e di Voxelia Dimension |
| `storia/8y_film3.js` | La scena del prologo sotto la città: gli strati della terra, il pozzo, l'Occhio |
| `studio/8z_mondi.js` | Mondi della community: browser, schede e pubblicazione |
| `storia/8za_mondo.js` | Arredi nuovi, il Colosseo vero (fuori e dentro) |
| `storia/8zb_mappa.js` | La mappa della zona in cui ti trovi (tasto M) |
| `storia/8zc_prova.js` | Pannello sviluppatore: prova di tutte le boss fight |
| `storia/8zd_biomi.js` | Foresta, deserto e picchi: la pianta, i luoghi, le raccolte |
| `storia/8zd_biomi2.js` | Come si disegnano i biomi, gli interni e i loro personaggi |
| `storia/8ze_ricordo.js` | Il ricordo del Moreau: Aldoria Vecchia prima della nebbia |
| `storia/8zj_citta.js` | «Le vie di Aldoria», il tema della città, e le sezioni dinamiche del motore dei brani |
| `storia/8zr_caricamento.js` | Le schermate di caricamento e il filmato del viaggio con la gemma |
| `storia/8zs_modelli.js` | I modelli con scheletro e animazioni dei boss e degli animali |
| `storia/8zza_prologo.js` | Il prologo della Storia: le scene e le sue tre musiche |

**Realtà virtuale e vista 3D**

| File | Contenuto |
|---|---|
| `grafica/8zf_xr.js` | Realtà virtuale (WebXR) per Meta Quest: schermo sospeso, controller, levette |
| `grafica/8zg_xrui.js` | L'interfaccia HTML del gioco mostrata nel visore |
| `grafica/8zh_xr3d.js` | Il mondo in 3D sul tavolo (diorama) |
| `grafica/8zi_xrfp.js` | La prima persona: mondo a grandezza naturale, attacchi con i controller, pannelli fluttuanti |
| `grafica/8zm_3d.js` | La vista 3D in WebGL 2: luce, ombre, materiali, cielo, orizzonte, stile voxel o liscio, telecamera |
| `grafica/8zn_pausa.js` | Il menu di pausa e la sezione «Vista 3D» delle impostazioni |
| `grafica/8zzl_grafica.js` | L'acqua su un foglio a parte, la risoluzione dinamica, le opzioni grafiche e l'upscaling in stile FSR |

**Combattimento e compagni**

| File | Contenuto |
|---|---|
| `combattimento/8zu_combattimento.js` | Catene di colpi, colpo perfetto, colpi caricati, mosse di ogni arma, pose dell'eroe |
| `combattimento/8zv_domare.js` | Domare i mostri: sigilli, compagni, livelli ed evoluzioni, la stalla, il bestiario |
| `combattimento/8zzg_azione.js` | Il combattimento d'azione: clic verso il cursore, stamina, capriola, corsa, blocco del bersaglio |
| `combattimento/8zzu_boss.js` | I boss a tre fasi, con il punto debole e lo stordimento |
| `combattimento/8zzv_leve.js` | Le due leve dei piani dei dungeon, da tirare insieme (anche in rete) |
| `combattimento/8zzw_maledizioni.js` | Le maledizioni a scelta prima dei dungeon |
| `combattimento/8zzx_armi.js` | Le armi che crescono (nome, mossa speciale) |
| `combattimento/8zzy_torre.js` | La Torre della Corona, la sfida del giorno |
| `combattimento/8zzz_scavo.js` | La pala, i tesori sepolti e le grotte segrete |

**Tomorrow**

| File | Contenuto |
|---|---|
| `tomorrow/8zk_unici.js` | Oggetti unici: generatore dal seme, poteri, scheda, provenienza; scambi |
| `tomorrow/8zl_aperto.js` | La base: menu, salvataggio a parte, Bacheca dei Contratti, bersagli, assedi, reputazione |
| `tomorrow/8zo_tomorrow.js` | Il mondo: regioni senza fine, biomi, villaggi, dungeon, specie, contratti, mappa, orizzonte 3D |
| `tomorrow/8zp_vivo.js` | Città, case con interni, abitanti, animali, santuari, il campo, le gemme, le battaglie |
| `tomorrow/8zq_mappa.js` | La mappa del mondo interattiva e le finestre dei contratti |
| `tomorrow/8zt_mondo.js` | Le regioni ricordate, il campo che resta, il pavimento a blocchi, i borghi |
| `tomorrow/8zw_regno.js` | Conquista, insediamento, fazioni con sedi, emissari e stemmi |
| `tomorrow/8zx_guerre.js` | Assalti delle fazioni, assedi e saccheggi fra giocatori (plugin Territori), la cronaca |
| `tomorrow/8zy_tw_film.js` | Il filmato del reset dell'universo, le sue musiche e i cimeli di Aldoria |
| `tomorrow/8zz_borghi.js` | Villaggi e città con strade, lotti, piazza, mercato e la gente con le sue abitudini |
| `tomorrow/8zzb_editborgo.js` | L'editor dell'insediamento |
| `tomorrow/8zzc_gestione.js` | Risorse, costi, Cisterna, Fattoria, Segheria, Cava, statistiche, cibo, acqua e abitanti |
| `tomorrow/8zzd_editor2.js` | L'editor completo: tutti i pavimenti, i muri e gli arredi, edifici su misura |
| `tomorrow/8zze_esercito.js` | La Caserma, i soldati, la potenza dell'esercito, le battaglie |
| `tomorrow/8zzf_miniere.js` | Le miniere: lo scavo a mano, i minerali, i reperti storici |
| `tomorrow/8zzh_casa.js` | La tua casa con il deposito, gli interni su misura e le mura del borgo |
| `tomorrow/8zzi_citta.js` | Più città (fino a 8), la capitale, i materiali a prezzi del giorno |
| `tomorrow/8zzj_legna.js` | Gli alberi da abbattere, il legno, la città fino al livello 15 |
| `tomorrow/8zzk_viaggio.js` | La Pietra del viaggio con tutti i luoghi con una gemma del teletrasporto |
| `tomorrow/8zzn_fazione.js` | Le fazioni dei giocatori (plugin Fazioni) |
| `tomorrow/8zzq_ordine.js` | La città che cresce in ordine e le mura sul perimetro |
| `tomorrow/8zzza_cittadini.js` | I bisogni dei cittadini (lavoro, felicità, tasse, proteste) |
| `tomorrow/8zzzb_meteo.js` | Meteo e stagioni, con effetti sui borghi e sullo schermo |
| `tomorrow/8zzzc_carovane.js` | Le carovane e gli assalti dei banditi |
| `tomorrow/8zzzd_blocchi.js` | Costruire a blocchi nell'editor del borgo |
| `tomorrow/8zzze_assedi.js` | Le guerre programmate fra le fazioni e gli assedi (plugin Fazioni) |
| `tomorrow/8zzzr_bacheca.js` | La bacheca delle missioni dei giocatori (plugin Bacheca) |

**Vita, mondo e sistemi**

| File | Contenuto |
|---|---|
| `sistemi/8zzm_novita.js` | Il portale dopo il boss che chiede prima di uscire, la musica a scelta, le mappe casella per casella, l'Allevamento |
| `sistemi/8zzo_dev2.js` | Il pannello sviluppatore che dà e crea tutto, con gli strumenti di Tomorrow |
| `sistemi/8zzp_sync.js` | In rete ogni nemico ha un padrone che lo guida e tutti ne vedono la stessa copia |
| `corona/8zzr_corona.js` | Il menu della Corona di Voxel in 3D |
| `storia/8zzzzzs_filmati814.js` | I filmati nello stile classico (8.14): niente filtro delle scene disegnate e niente patine colorate, il prologo girato da capo nei luoghi veri del gioco; la scheda «Partita di prova» del pannello sviluppatore |
| `sistemi/8zzt_aiuti.js` | Aiuti comuni per le novità (campi da salvare, pannelli, giorno della sfida) |
| `sistemi/8zzt_versioni.js` | Il selettore delle versioni precedenti (serve il server) |
| `sistemi/8zzta_frasi.js` | Le frasi gialle del titolo |
| `sistemi/8zzzf_cavalli.js` | I cavalli (H), lo stallo e la corsa a cavallo |
| `sistemi/8zzzh_eventi.js` | Gli eventi del mondo ogni mezz'ora |
| `sistemi/8zzzi_scoperte.js` | Il diario delle scoperte |
| `sistemi/8zzzk_mestieri.js` | I mestieri e la Bottega (Fornello, Alambicco, Incudine), le ricette, il Ricettario |
| `sistemi/8zzzl_casa.js` | La lavagna di casa e la mensola dei trofei |
| `sistemi/8zzzm_foto.js` | La modalità foto (F8) |
| `combattimento/8zzzn_animali.js` | Gli animali da compagnia |
| `sistemi/8zzzo_carte.js` | Il duello delle carte elementali |
| `sistemi/8zzzp_incroci.js` | Gli incroci dei compagni |
| `storia/8zzzq_scelte.js` | Le scelte, la via, gli alleati, l'epilogo, i titoli |
| `storia/8zzzs_oltremare.js` | Thalassa, la Giungla di Smeraldo e il Tempio di Giada |
| `sistemi/8zzzt_classifiche.js` | Le classifiche della settimana |
| `storia/8zzzu_thalassa2.js` | Thalassa più ricca: luoghi, personaggi, Tavolette di Giada, il mistero della Perla |
| `storia/8zzzv_insegne.js` | Le insegne luminose del Motel e del Casinò |
| `sistemi/8zzzv_sovrascrivi.js` | Le due conferme prima di sovrascrivere una partita: la schermata nel menu e l'avviso finale |
| `sistemi/8zzzw_correzioni.js` | Niente cose una sopra l'altra, testi dei pannelli che vanno a capo, correzioni varie |
| `storia/8zzzx_thalassa3.js` | Thalassa e la Giungla di Smeraldo costruite da capo, con gli interni e gli arredi nuovi |
| `sistemi/8zzzy_eroe.js` | Esportare e importare l'eroe in un file, con il codice di controllo e le conferme |
| `combattimento/8zzzz_compagni.js` | I compagni in rete (visti dagli altri, colpi condivisi), negli scambi, le varianti degli incroci, il nome cambiato nella stalla |
| `sistemi/8zzzza_fermo.js` | Quando si apre una finestra l'eroe si ferma; un clic fuori da una finestra la chiude e basta |
| `combattimento/8zzzzb_elementi.js` | I nove elementi di mostri, armi e compagni (fuoco, ghiaccio, fulmine, acqua, veleno, terra, vento, ombra, luce) e i loro punti deboli |
| `combattimento/8zzzzc_chimere.js` | Le chimere: armi, armature e compagni montati con i pezzi di quelli che ci sono già |
| `combattimento/8zzzzzzb_mosse.js` | Le mosse delle armi dell'armeria (8.19) |
| `combattimento/8zzzzd_serraglio.js` | Il Serraglio di Aldoria, la casa dei compagni, con la Domatrice Selene e le sue postazioni |
| `combattimento/8zzzze_dungeon.js` | Ogni dungeon un'altra dimensione: stanze di forme diverse, stile e arredi propri |
| `corona/8zzzzf_zaffiro.js` | Voxelia Dimension (7.55) e Aldoria 3026 (8.4) tolte dal gioco; lo sblocco di Tomorrow |
| `sistemi/8zzzzn_dev3.js` | Il pannello sviluppatore per provare tutto (8.5): missioni e variabili della storia, trucchi, mondo, debug sopra il gioco, console, stati e prova di tutte le zone |
| `combattimento/8zzzzq_minaccia.js` | La Minaccia del Regno (8.6): il livello dalla storia e dai giorni, le mosse nuove dei nemici, i poteri dei Campioni, le mosse in più dei boss |
| `combattimento/8zzzzr_notti.js` | Le notti pericolose e le invasioni dei quartieri di Aldoria (8.6) |
| `storia/8zzzzs_atto2.js` | Atto II · La città sepolta (8.8): Eldora, quattro dungeon, creature, quattro boss a fasi, personaggi, dialoghi, Pietre della Memoria e filmati |
| `sistemi/8zzzzt_dev86.js` | La scheda «☠ Minaccia e Atto II» del pannello sviluppatore (8.6) |
| `storia/8zzzzzu_atto1.js` | Atto I · Le voci di Aldoria (8.18): i sette capitoli, i dungeon chiusi, le tre leggende, le apparizioni del culto, il filmato dell'arrivo, le partite di prima della 8.18 |
| `storia/8zzzzzv_tolomino.js` | Il Palazzo di Tolomino ad Aldoria Vecchia e i suoi sei segreti (8.18) |
| `storia/8zzzzzw_ciambellano.js` | Il culto e il Ciambellano nella battaglia finale, la fase segreta, il vero finale riscritto e la Gazzetta di Aldoria (8.18) |
| `sistemi/8zzzzzx_dev118.js` | La scheda «📖 Atto I» del pannello sviluppatore (8.18) |
| `storia/8zzzzzz_missioni.js` | Le missioni secondarie seguono la Storia nuova (9.0.4): niente «Il cancello sbarrato», le missioni nei dungeon chiusi aspettano, il Moreau e Vexmoor dopo la verità |
| `storia/8zzzzzz_aldoria_fasi.js` | Aldoria che cambia con la storia (9.0): le cinque fasi, il fiume che cala, lo scarico, decorazioni, personaggi, Nonno Remo, i terremoti e il libro della dimensione A502 |
| `storia/8zzzzzz_killerdragon.js` | La missione del Killer Dragon (8.20): gli indizi al Porto, il quartiere di Montalbo ad Andorra, la casa blu di Teo e la stanza nascosta, i tre finali |
| `storia/8zzzzzz_senzaforma.js` | L'uomo senza forma del diario di Tolomino: il suo modello che cambia (12 fasi), non ancora in nessuna zona (8.19.3) |
| `storia/8zzzzzz_carlo.js` | L'Ispettore Carlo (8.19.2): il suo modello; dalla 8.19.4 sta alla Gazzetta, con le domande sul Macellaio di Montalbo |
| `storia/8zzzzzy_gazzetta.js` | La sede della Gazzetta di Aldoria: i 15 numeri vecchi, le immagini in stile giornale, la Gazzetta del vero finale (8.18.2) |
| `combattimento/8zzzzk_bilancio.js` | Il bilanciamento: Campioni per piano, Cripta, Fucina, Tempio di Giada, Tomorrow ai livelli alti (8.1); nemici, Campioni e prezzi che seguono il tuo livello (8.3) |
| `corona/8zzzzh_corona80.js` | La Corona Riunita: i sei frammenti, il Cuore della Corona e l'Album |
| `corona/8zzzzu_cuore89.js` | Il Cuore della Corona rifatto (8.9): le sei stanze degli enigmi, l'Eco come guida, il settimo frammento e il suo filmato |
| `voxeliaverse/8zzzzv_mappe.js` | Le mappe di Aldoria delle versioni 2.0, 4.0, 5.1 e 6.0, come dati (scritto da `tools/mappe_vecchie.js`) |
| `voxeliaverse/8zzzzw_riva.js` | La Riva secca: l'uomo senza forma, le quattro porte, l'entrata dalla settima gemma e dopo il filmato, il finale «L'ultima pagina» |
| `voxeliaverse/8zzzzv_musiche.js` | I sei brani del Voxeliaverse (9.2): la Riva secca, la guerra, le quattro Aldorie |
| `voxeliaverse/8zzzzy_filmati.js` | I filmati del Voxeliaverse (9.2): il prologo della guerra fra le realtà, arrivo, metà e fine di ogni Aldoria |
| `atto3/8zzzzzzz_a3_stato.js` | L'Atto III (10.0): lo stato (`P.a3`), i 21 passi su più zone, dialoghi, battaglie, morte e ritorno, i portali della guerra |
| `atto3/8zzzzzzz_a3a_musiche.js` | I sette brani dell'Atto III e quale suona dove |
| `atto3/8zzzzzzz_a3b_compagni.js` | I compagni che combattono accanto all'eroe (Malakar, Aldric, Lia, Ugo, gli alleati o i soldati) |
| `atto3/8zzzzzzz_a3c_nemici.js` | Le realtà assimilate (otto nemici) e l'ombra con le sue tre fasi |
| `atto3/8zzzzzzz_a3d_zone.js` | La piazza spaccata con la crepa, i ponti fra le realtà, il vuoto, i fuochi e le macerie |
| `atto3/8zzzzzzz_a3e_dopo.js` | Aldoria dopo la guerra: grigia, i danni dal centro ai bordi, il memoriale, la bottega di Ugo, le voci della gente |
| `atto3/8zzzzzzz_a3f_filmati.js` | Gli undici filmati dell'Atto III, i titoli di coda e «Continua...» |
| `atto3/8zzzzzzz_a3g_phobes.js` | Il cristallo Phobes: le gemme fuse, l'abilità, il bonus e il titolo |
| `voxeliaverse/8zzzzx_realta.js` | Le quattro Aldorie del «e se...»: le mappe vecchie ricostruite, le porte murate, i capitoli (persone, indizi, boss, pagine) |
| `voxeliaverse/8zzzzz_dev_vv.js` | Pannello sviluppatore (10.0.1): sblocca subito il Voxeliaverse (settima gemma e libro A502) e porta alla Riva secca |
| `sistemi/8zzzzh_menu.js` | Il menu si adatta alla finestra: la Corona riempie lo schermo, le altre schermate si rimpiccioliscono invece di scorrere |
| `sistemi/8zzzzi_avvisi.js` | Le scritte del gioco (eventi, cibo attivo, guerre…) non coprono il riquadro dell'eroe, le finestre e la fine della battaglia |
| `sistemi/8zzzzj_intralcio.js` | Gli animali da compagnia camminano dietro all'eroe; R, il pulsante verde e il clic scelgono prima porte, oggetti e personaggi |

</details>

---

## Sviluppo

### Costruire e provare
```sh
sh build.sh             # rigenera src/9_changelog.js e voxelia.html, e controlla la sintassi
node server.js          # per provarlo con il server (oppure apri voxelia.html nel browser)
sh tools/verifica.sh    # la verifica completa: build, sintassi, versioni e un server di prova
node tools/prova.js     # le modalità, i salvataggi dopo un riavvio e due giocatori in rete
node tools/prova_atto1.js  # tutto l'Atto I (8.18): capitoli, dungeon chiusi, culto, Tolomino, fase segreta, Gazzetta
node tools/prova_armeria.js  # l'armeria (8.19): tipi, modelli, icone, mosse, bottino, nomi in inglese
node tools/prova_modelli.js  # ogni personaggio, nemico ed equipaggiamento dell'eroe confrontato con un disegno esatto (9.0.3)
node tools/prova_natale.js   # il tema natalizio solo a dicembre, il cappellino, i titoli delle feste e dei veterani, un regalo al giorno (10.1)
node tools/prova_voxeliaverse.js  # il Voxeliaverse (9.1): mappe vecchie, Riva secca, le quattro Aldorie, il finale
node tools/prova_tasti.js          # le scritte dei tasti col controller e con la tastiera (9.2.1)
node tools/prova_atto3.js          # l'Atto III (10.0): passi, compagni, nemici, zone, Aldoria dopo, musiche, filmati, Phobes, il giro completo
node tools/mappe_vecchie.js  # ricopia le mappe di Aldoria dalle versioni vecchie in releases/
node tools/prova_missioni.js  # le missioni secondarie allineate alla Storia nuova (9.0.4)
node tools/prova_aldoria.js  # Aldoria che cambia con la storia (9.0): fasi, fiume, personaggi, terremoti, libro A502
node tools/prova_killer.js  # la missione del Killer Dragon (8.20): indizi, zone, i tre finali
node tools/bilancia.js  # un robot gioca i dungeon e dice quanta vita costa ogni nemico ("storia" per la sola Storia)
```

La stessa verifica gira su GitHub a ogni push e a ogni pull request (workflow **Verifica**): una PR che rompe la build,
la sintassi o i numeri di versione si vede prima del merge.

### Pubblicare una versione nuova
1. Aggiorna il numero di versione in tre posti: `GAME_VER` in `src/base/1_core.js`; `<title>` e `<sup id="ver">` in
   `src/head.html`; `VER` e il commento iniziale in `server.js`.
2. Scrivi la voce in cima a `CHANGELOG.md` in inglese e in cima a `CHANGELOG.it.md` in italiano.
3. Esegui `sh build.sh`, copia la build in `releases/voxelia_v<versione>.html` e aggiungi la riga in `releases/LEGGIMI.md`.
4. Esegui `sh tools/verifica.sh`: deve finire con «Tutto a posto».
5. Fai commit e push su `main`: Suga ricostruisce e pubblica da solo.

### Convenzioni
- Nessuna dipendenza esterna: niente framework né librerie, solo JavaScript, Canvas 2D, WebGL e Web Audio.
- Il gioco è scritto in italiano; i testi nuovi vanno tradotti in inglese in `src/lingua/` (si cerca il testo italiano
  com'è nel gioco, con {0}, {1}… al posto delle parti che cambiano). Commenti in italiano; README, LEGGIMI e CHANGELOG
  in inglese, con le copie in italiano (`README.it.md`, `CHANGELOG.it.md`).
- I salvataggi devono restare compatibili tra una versione e l'altra.
- Le versioni seguono lo schema `7.9` → `7.9.1` → … → `7.10`: il secondo numero per gli aggiornamenti con novità, il
  terzo per le correzioni.

---

Voxelia è sviluppato da **TeamVoxelia**.
