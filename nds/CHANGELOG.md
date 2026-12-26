# Voxelia DS · novità

Il port ha una versione sua. In ogni versione c'è anche la versione di Voxelia (il gioco per browser) da cui
arrivano mappe, modelli, nemici, personaggi e missioni.

## 1.5 · contenuti di Voxelia 10.1.3

**Aggiornato alla 10.1.3, come il port 3DS 1.11: l'Atto I, l'armeria, il Voxeliaverse, l'Atto III, il Natale, la pesca,
il mare e le battaglie.** Il DS era ancora alla 8.12.1.
- **Dalla 9.0.3 (3DS 1.9):**
  - il combattimento più reattivo (8.13): il «!» e il cerchio rosso prima del colpo, la schivata perfetta che rallenta il
    tempo, il fermo immagine, il terzo colpo che fa barcollare;
  - il prologo (8.14) e l'**Atto I · Le voci di Aldoria** (8.18): sette capitoli con i personaggi della città, i dungeon
    che si aprono a capitolo finito, le leggende, il Culto dell'Occhio, il giuramento;
  - il **Palazzo di Tolomino** ad Aldoria Vecchia e la **Gazzetta di Aldoria** con i 15 numeri vecchi;
  - la fase segreta dell'Abominio con il Ciambellano dell'Occhio;
  - l'**armeria** (8.19): 12 armi nuove con le loro catene di colpi, le armature e gli elmi delle fazioni, 6 scudi nuovi;
  - il **Killer Dragon** (8.19.2–8.20): l'Ispettore Carlo, Montalbo, la casa blu di Teo e la scelta finale;
  - **Aldoria che cambia con la storia** (9.0): cinque città, Nonno Remo, il libro A502; le cronache di Aldoria nel menu.
- **Dalla 10.1.3 (3DS 1.10):**
  - il **Voxeliaverse** (10.0): le quattro realtà della Riva e la Guerra dei mondi;
  - l'**Atto III** (10.1): Aldoria grigia (sul DS si ingrigiscono le caselle e i box), le ondate, i compagni che
    combattono con te, l'Ombra in tre fasi, il potere di Phobes (tasto **Phobes** sul touch), i titoli di coda;
  - **Natale a Voxelia**: a dicembre il prato delle zone aperte si copre di neve, l'albero, i regali, le renne, i
    pupazzi, il cappellino ai personaggi e (se vuoi) all'eroe, le musiche di Natale, i titoli delle feste;
  - le missioni della 9.0.4 (niente missioni per i dungeon ancora chiusi, il Moreau e la Corona non restano bloccati).
- **Parti più vecchie del gioco che non erano mai arrivate sulle console (3DS 1.11):**
  - la **pesca** con le canne, le esche e il libro dei pesci, e le **uscite in mare** (scogliera, banco, fossa, grotta,
    naufragio);
  - la **battaglia navale** con i cannoni, la tempesta e l'arrembaggio della nave pirata, e la stiva;
  - le **battaglie della caserma**: cinque campi (guado, ponte, colle, forte, spade), truppe, torri e accampamenti per
    fazione, gli ordini;
  - la **Perla rubata** con la Regina Nerea e Scirocco il contrabbandiere, e le **Tavolette di Giada**.
  - Il Viaggio nelle dimensioni non c'è: nel browser è stato tolto dalla 8.4.
- **L'eroe a pezzi.** Con 11 corazze, 12 elmi, 20 armi e 9 scudi le combinazioni intere non starebbero sulla scheda né
  nella memoria video. Ora l'eroe è fatto di tre sprite uno sull'altro: il corpo con corazza ed elmo (che ora si vede,
  per tipo), lo scudo e l'arma, e dall'arma e dallo scudo sono già tolti i pixel coperti dal corpo.
- **Memoria.** I dati del gioco sono cresciuti di metà: il lettore JSON ora tiene i testi alla loro misura, e
  l'albero dei dati occupa meno della 1.4.
- Dati rigenerati dal port 3DS 1.11 (198 zone, 89 brani).
- **Memoria e velocità.** La tabella delle entità ha 480 posti invece di 640 (la zona più piena ne usa 285): restano
  circa 440 KB di RAM liberi, quasi come nella 1.4. Nelle battaglie della caserma le truppe lontane si scartano senza
  calcolare la distanza, perché il DS fa i conti con la virgola a mano.
- Sul DS le braccia dell'eroe non oscillano quando cammina (9.0.5): arma e scudo sono sprite a parte e si
  staccherebbero dalle mani. Il colpo con l'arma non ha più l'immagine a parte, come sul 3DS.
- I salvataggi della 1.4 si caricano: le novità stanno nello spazio libero del salvataggio, come sul 3DS.

## 1.4 · contenuti di Voxelia 8.12.1

**Aggiornato alla 8.12.1: il vero finale, la Minaccia del Regno e l'Atto II.**
- **Aldoria Vecchia e la verità (6.9/7.11), che sul port non c'erano.** Il Moreau ora chiede di scavare il muro
  crepato dietro le casse vicino al porto: si apre il passaggio per Aldoria Vecchia (96x96: sul DS ci sta), con il ricordo del
  quartiere prima della nebbia, le reliquie da raccogliere ogni giorno, la botola e la stanza del culto con la porta
  di pietra. I **27 segreti di Aldoria** (castello, biblioteca, taverna, tempio, municipio, caserma, casinò,
  osservatorio, rovine) si esaminano e finiscono nel menu «La verità su Aldoria Vecchia».
- **Il vero finale.** Con tutti i segreti si compone la verità e nel pozzo della vecchia piazza compare il settimo
  cuore della Corona. Mostrato al Re, ti arresta: la cella, il fantasma di Malakar, la chiave, il varco, e la
  battaglia contro **l'Abominio in cinque fasi** (le braccia, il ventre che si chiude, l'ombra della Regina Elara da
  liberare, l'Occhio con lo sguardo che ruota, il cuore con la nebbia che si stringe e lo scudo di Malakar). Poi il
  vero finale: Re Malakar sul trono, Aldric nelle prigioni, le loro domande, la Lama dell'Alba e il Diadema.
- **La Minaccia del Regno (8.6).** Da 0 (Quieta) a 10 (Il Crepuscolo): sale con la storia e con i giorni di gioco,
  si legge sul touch sotto la zona e nel menu. I nemici si mettono in guardia, schivano, caricano, colpiscono
  pesante, indietreggiano, tirano a ventaglio; i Campioni hanno poteri (Scudo, Veloce, Vampiro, Esplosivo,
  Evocatore); i boss aggiungono la Croce, l'Anello e l'Ultimo Respiro; la furia del branco. Tutto annunciato dai
  cerchi rossi. **Le notti pericolose** (creature in più nelle zone aperte) e **le invasioni** dei quartieri ogni due
  giorni di gioco, con tre ondate e il Capitano dei predoni.
- **L'Atto II · La città sepolta (8.8).** Dopo il vero finale: Re Malakar, Aldric, la scala nel pozzo, **Eldora**,
  Oriana e il fantasma di Vael, le dodici Pietre della Memoria, i tre Custodi (Brunilde, Ysolde, Orsolo) con le
  loro mosse e le loro fasi in tre dungeon nuovi, il Palazzo Sepolto e Aldric il Primo, il Re di Pietra. Premi, i
  titoli «Lettore di Eldora» e «Custode della Memoria». I filmati del browser diventano pagine di testo.
- Sul DS l'Abominio è disegnato a blocchi (un'immagine così grande non ci starebbe).
- Dati riesportati dalla 8.12.1 (164 zone, 13 creature e 4 boss nuovi). Le zone dell'Atto II, i segreti e le figure
  nuove arrivano dal gioco per browser come sempre.
- Restano solo nel browser: la traduzione in inglese (8.7), il Cuore della Corona e le sue stanze (8.9) e le altre
  modalità.

## 1.3 · contenuti di Voxelia 8.5

**La Modalità Storia della 8.5, come sul 3DS 1.7.** Il DS era ancora ai contenuti della 7.50.
- **Dati rigenerati dalla 8.5:** mappe, personaggi, missioni e nemici (Thalassa e la giungla rifatte, il Serraglio, i
  dungeon nuovi, i falò che non chiudono più i passaggi, il bilanciamento della 8.1 e della 8.3).
- **Tutte le meccaniche della Storia del port 3DS**, con lo stesso codice:
  - nemici condivisi in rete (7.41); in rete si vedono cavallo, animale, compagno e titolo degli altri;
  - cavalli e corsa, animali da compagnia, compagni domati con Serraglio, incroci e varianti;
  - elementi ed Essenze; scelte, alleati, vie e titoli; il regno oltre il mare;
  - boss a fasi, armi che crescono, maledizioni, scavi, eventi a orario, diario delle scoperte;
  - Bottega dei mestieri, Torre della Corona (le sale si costruiscono sul DS), duello delle carte;
  - la difficoltà della 7.11 e della 8.3 (Campioni, branchi, nemici che seguono il tuo livello, prezzi).
- Cavalli, animali e botteghe sono sprite ricavati dai modelli del gioco, come nemici e personaggi.
- I salvataggi della 1.2 si caricano: le novità si salvano in coda al file.

## 1.2.1 · contenuti di Voxelia 7.50

**Il nome dell'eroe in rete.** All'accensione il gioco prende il nome della console. Se ti collegavi al server
prima di caricare la partita (o cambiavi nome dopo), il server teneva quel nome: in chat, nel pannello admin e nella
lista dei giocatori compariva il nome della console invece di quello dell'eroe. Ora, quando il nome dell'eroe cambia,
il gioco lo comunica subito al server.

## 1.2 · contenuti di Voxelia 7.50

**La musica è quella del gioco per browser.** Prima anche la 1.1 usava il vecchio generatore procedurale, mentre
il browser suona brani scritti. Ora il DS usa lo stesso sequencer del port 3DS 1.4:
- **brani scritti** di città, menu, zone, taverne, notte, boss e arena, con melodia, seconda voce, armonia, basso,
  batteria e accordi come nel browser;
- **brani procedurali dei dungeon** con il seme e i parametri del browser;
- **cambio di brano** come nell'originale (notte, boss vicino, dissolvenze).

Il suono non usa più i canali PSG (solo onde quadre): ogni strumento è un'onda campionata (sinusoide, triangolo,
dente di sega o quadra) suonata alla frequenza giusta, con il secondo oscillatore quando ci sono canali liberi, e
il volume a 11 bit per code delle note senza scalini. Il basso ha di nuovo il timbro morbido dell'originale.

## 1.1 · contenuti di Voxelia 7.50

**La musica è di nuovo quella del gioco.**
- **Altezza delle note.** Prima le note uscivano tre ottave più basse. Il PSG del DS genera onde di 8 passi, quindi
  per una nota di frequenza F il timer va impostato a 8×F; ora la frequenza è giusta.
- **Inviluppo.** Ogni nota ha di nuovo l'attacco e il decadimento esponenziale del sintetizzatore del 3DS
  (le rampe Web Audio del browser). Prima basso e cassa restavano a volume pieno fino alla fine.
- **Batteria come nell'originale:**
  - la cassa è una nota che scende da 130 a 40 Hz in 0,12 secondi, piano, al posto del colpo secco e forte;
  - piatti e rullante sono rumore leggero.
- **Tempo e parti.**
  - Ogni brano avanza a sedicesimi come nell'originale (prima i brani a 12 passi andavano più lenti).
  - Tornano il pad e gli accordi del valzer.

**Mappa.** La mappa grande (SELECT o il pulsante Mappa) riempie di nuovo tutto il suo riquadro: prima l'immagine era
limitata alla misura della minimappa e veniva più piccola.

## 1.0 · contenuti di Voxelia 7.50

La prima versione per Nintendo DS / DS Lite / DSi, sulla stessa base del port 3DS 1.3.

- **Grafica.**
  - Mondo isometrico sul 3D del DS: ogni casella è un pavimento più al massimo un blocco, ricavato dai voxel.
  - Luce per casella: giorno, tramonto, notte, torce e la luce intorno all'eroe.
  - I blocchi davanti all'eroe diventano trasparenti.
- **Personaggi e nemici come sprite**, ricavati dai modelli animati; l'eroe mostra arma ed equipaggiamento con i
  colori della rarità.
- **Contenuti e gioco** del port 3DS: zone, dungeon con le leve, missioni, storia, combattimento con catene,
  colpo caricato e stamina, negozi, diario.
- **Multigiocatore** sul server ufficiale o su qualunque `server.js`:
  - Wi-Fi: reti aperte e WEP su DS e DS Lite (WPA/WPA2 sul DSi in modalità DSi), con la scelta della rete dal menu;
  - TLS con mbedtls in un thread a parte;
  - stesso protocollo, stessi plugin e stesso protocollo generico del 3DS.
- **Interfaccia** del 3DS su due bitmap a 8 bit:
  - testo proporzionale con accenti;
  - testi lunghi che scorrono;
  - registro della chat dal pulsante Chat;
  - tastiera sullo schermo touch.
- **Audio:** la musica procedurale del 3DS sui canali PSG.
