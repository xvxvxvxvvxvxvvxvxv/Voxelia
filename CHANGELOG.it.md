# Changelog di Voxelia – Il Regno Perduto

Tutte le modifiche al gioco, dalla più recente alla prima.
I numeri delle versioni precedenti alla 4.0 sono stati assegnati a posteriori, seguendo l'ordine degli aggiornamenti.

---

## 10.1.1 — Manutenzione: un regalo di Natale al giorno davvero, l'HUD e Tomorrow in inglese, niente insegne fantasma nei dungeon (17 dicembre 2026)

- **Il regalo sotto l'albero di Aldoria ora è davvero uno al giorno.** Il giorno dell'ultimo regalo aperto non finiva nel
  salvataggio dell'eroe: ricaricando la pagina e riprendendo la partita, sotto l'albero c'era di nuovo il regalo di oggi,
  con altro oro, altra esperienza e un passo in più verso il titolo «Elfo di Natale». Ora il giorno si salva con l'eroe.
- **La difficoltà nell'HUD ora è tradotta.** Accanto al livello dell'eroe, il gioco in inglese mostrava ancora
  «(Normale)», «(Facile)», «(Difficile)» o «(Incubo)»: le parentesi impedivano la traduzione della parola. Ora si legge
  «(Normal)», «(Easy)», «(Hard)» e «(Nightmare)».
- **Lo stato del multigiocatore ora è tradotto.** Mentre si collega al server, o dopo aver perso la connessione, l'HUD
  mostrava «connessione…» e «riconnessione…» anche in inglese: ora si legge «connecting…» e «reconnecting…».
- **Le novità di Tomorrow ora sono tradotte.** L'acqua del borgo, il pulsante «Tomorrow» delle azioni rapide e il mondo
  stagionale (arrivati con la 10.0.3) restavano in italiano anche nel gioco in inglese: il registro della cisterna, la
  chiusa, la carovana d'acqua, le scorte del borgo, gli avvisi della mappa, il menu e l'archivio del mondo stagionale, i
  sei temi del mese con i loro borghi e premi, e i messaggi del server per l'acqua e le carovane stagionali. Ora sono
  tutti in inglese (anche al singolare: «1 day of supplies», «1 caravan on the road»).
- **La prova del mondo stagionale non fallisce più a caso.** `tools/prova_stagione.js` sposta l'orologio del server
  scrivendo un file: se il server lo leggeva a metà scrittura (vuoto) credeva di essere nel 1970 e cacciava un giocatore
  («La stagione si è conclusa»). Ora il file si scrive a parte e poi si rinomina. Le prove di Tomorrow cercano i pulsanti
  con il testo italiano, quindi giocano in italiano.
- **Niente più insegne del casinò e del motel nei dungeon.** Entrando in un dungeon dalla città, le insegne luminose del
  casinò e del motel di Aldoria restavano «appese» nel dungeon, nello stesso punto in cui stavano in città (si vedevano
  per esempio nella Fucina Infernale e nelle Caverne di Cristallo). Il gioco teneva l'elenco degli edifici della zona di
  prima: ora ogni zona riparte con il suo. Per lo stesso motivo, dopo l'Atto III, nelle zone senza case non si
  calcola più il fumo sopra case che non ci sono.
- **«📖 Nuovo luogo» ora è tradotto.** Il testo che vola sopra l'eroe quando scopre un posto nuovo, e gli altri testi
  volanti con un'icona dentro, restavano in italiano nel gioco in inglese: ora si legge «📖 New place».
- **I nomi delle stanze dei dungeon ora sono tradotti.** Entrando in una stanza («✦ La sala delle catene») il nome
  restava in italiano nel gioco in inglese, perché la maiuscola iniziale impediva di trovarne la traduzione; mancava
  anche quella dell'ossario. Ora si legge «✦ The hall of chains», «✦ The ossuary».

## 10.1.0 — Natale a Voxelia, il cappellino, i titoli dei veterani e delle feste (17 dicembre 2026)

- **Per tutto dicembre Voxelia è in festa, da sola.** Segue la data del computer o del telefono su cui giochi. Il primo gennaio
  torna tutto come prima senza toccare niente, e il dicembre dopo ricomincia. È dentro il gioco, non un plugin, così sono in
  festa anche il menu e l'interfaccia. In dicembre, Impostazioni → Generale → Natale lo spegne.
- **Neve ovunque all'aperto.** Aldoria, il Bosco, i Picchi Gelidi, il Nord, i Campi, il Porto, Montalbo e Aldoria Vecchia:
  nevica e il terreno è bianco. C'è la neve sui tetti, e lungo le grondaie delle case corrono le luci di Natale, che di notte
  illuminano la strada.
- **L'albero di Natale in piazza ad Aldoria,** con le palline e la stella d'oro, due renne che brucano e fanno suonare il
  campanello, e i regali sotto: **un regalo al giorno per ogni eroe** (oro ed esperienza). Nelle altre zone ci sono i pupazzi
  di neve. Ogni tanto la slitta di Babbo Natale attraversa il cielo.
- **I cappellini di Natale.** Li hanno gli abitanti (non chi ha già un cappello, un elmo, una corona o un cappuccio, e non gli
  animali). Ce l'ha anche il tuo eroe, se vuoi: nell'**Aspetto dell'eroe** c'è la voce nuova **Cappellino di Natale**. Il pulsante
  c'è solo in dicembre: dopo sparisce, il cappellino resta salvato ma non si vede, e tornano tutti e due il dicembre dopo.
  Gli altri giocatori lo vedono.
- **Le musiche di Natale.** Canzoni di Natale vere, arrangiate con sonagli, campanelli, archi pizzicati e ottoni nei ritornelli:
  Deck the Halls e We Wish You a Merry Christmas nel menu, Jingle Bells (strofa e ritornello) ad Aldoria di giorno, Joy to the
  World nelle altre zone innevate, God Rest Ye Merry, Gentlemen sui Picchi Gelidi e Astro del ciel di notte in città. Sono
  melodie tradizionali di pubblico dominio, riscritte per il sintetizzatore del gioco. Gli altri brani del gioco restano com'erano.
- **Menu e interfaccia in festa, in stile voxel come il gioco:** una ghirlanda di lampadine a cubetto che si accendono a turno, la
  neve che cade a cubetti, un cappello di Natale e due alberi fatti di cubetti sul titolo (disegnati dallo stesso motore del
  mondo), cornici squadrate rosse e verdi e un saluto con tutto quello che c'è da scoprire.
- **I titoli dei veterani.** Contano gli anni da quando giochi a Voxelia in questo browser: «Eroe dal 2026», «Veterano · 1 anno»,
  «Veterano · 2 anni» e così via. Non ci sono account, quindi conta il browser. Chi giocava già parte dalla data della versione più
  vecchia che ha visto.
- **I titoli delle feste,** anno per anno: «Natale 2026» (giocando in dicembre), «Vigilia di Natale», «Giorno di Natale»,
  «Santo Stefano», «Notte di San Silvestro», «Capodanno», «La Befana», «Veterano del Natale» (due dicembri), «Leggenda del
  Natale» (cinque), «Elfo di Natale» (10 regali aperti in un dicembre) e «Amico delle renne». Sono del tuo profilo, quindi li
  ricevono tutti i tuoi eroi. Si scelgono nella Cronaca (Diario, K): un titolo nuovo, di qualsiasi tipo, non si indossa da solo,
  va sopra l'eroe solo dopo che lo scegli.
- Per gli sviluppatori: il tema sta in `src/natale/8zzzzzzzz_natale.js`. `?natale=1` nell'indirizzo lo accende in qualsiasi
  mese. Il nuovo `tools/prova_natale.js` ferma l'orologio su 7 date: dentro e fuori da dicembre, la Vigilia, Capodanno, i
  veterani, un secondo dicembre. `tools/prova_modelli.js` confronta con il disegno esatto anche i cappellini, l'albero, i
  regali, la renna e il pupazzo di neve.

---

## 10.0.3 — Atto III: il colpo di Malakar, rifatto (6 dicembre 2026)

- **Un filmato nuovo, «Il colpo di Malakar».** Finito il suo discorso, il Viandante crolla a terra. Malakar attraversa il
  vuoto piano, stringe il bastone con tutte e due le mani (la pietra in cima si accende sempre più forte), lo alza e
  dice: «Questo è per mio fratello. E per tutte le persone morte.» Il bastone scende: la crepa di luce si spegne, i cubi
  di otto colori saltano via e il corpo si sfalda in polvere. Malakar resta in ginocchio, il bastone piantato nella pietra.
- **Un filmato nuovo, «Il giuramento».** Malakar parla al Campione e agli ultimi rimasti: «Abbiamo vinto questa
  battaglia. Ma la guerra è dietro l'angolo. Non so cosa ci prospetta il futuro. Ma sono sicuro di una cosa: insieme
  arriveremo in fondo a questa storia, e scopriremo colui che ci ha fatto tutto questo.» Uno alla volta, alzano le armi.
  Con un brano nuovo, «Il giuramento».
- Il vecchio colpo (in piedi, a metà della frase) non c'è più. Tutti e due i filmati si rivedono da «Prologo e filmati».
- Per chi sviluppa: `node tools/prova_atto3.js` (54 prove).
- **Tomorrow:** il contratto dell’acqua di Sassofosca permette di riparare l’acquedotto o mandare una carovana di rifornimenti. Nelle stanze condivise, scelta e scorte valgono per tutti. I mondi stagionali mensili hanno salvataggi separati, obiettivi comuni e un archivio delle stagioni passate.
- **Azioni rapide di Tomorrow:** registro, contratti, carovane e mappa del mondo si aprono dallo stesso menu. La mappa segnala scorte critiche e carovane in viaggio.
- **Controller:** sulla mappa di Tomorrow puoi scegliere una regione e impostare una destinazione con la croce o la levetta sinistra. Vicino a porte e personaggi compare il pulsante assegnato a «Interagisci», anche se lo hai cambiato.
- **Corona e compagni:** le gemme nel menu seguono l’ordine dei pulsanti delle modalità, e i compagni scambiati conservano addestramento, elemento, taglia e forme.
- **Correzioni a Tomorrow:** il Registro rapido aperto si aggiorna quando qualcuno nella stanza sceglie come rifornire il borgo. Con «Continua», il gioco ripristina i bersagli dei contratti procedurali salvati, comprese le Infestazioni attive.
- **Prestazioni grafiche e del server:** la vista 2D salta il terreno fuori schermo e puoi continuare a giocare in 2D mentre si prepara la scena 3D. Il server riduce il lavoro per aggiornare la presenza degli altri giocatori e comprime le versioni del gioco in background.
- **Tomorrow online:** i contratti dell’acqua condivisa e i mondi stagionali sono integrati nel server di gioco, senza plugin separati. I dati già salvati restano validi.

---

## 10.0.2 — Atto III: le correzioni dopo la prima partita (5 dicembre 2026)

- **I nemici escono tutti dalla fontana.** In città (e nell'Aldoria perduta) le ondate escono dalla fontana spaccata,
  appena fuori dalla vasca, con un anello viola: niente più nemici negli angoli scomodi o dentro le macerie.
- **Al posto della stanza delle quattro porte, l'Aldoria perduta.** La battaglia dopo le mura non è più sulla Riva secca:
  dalla crepa si arriva in un'Aldoria di un'altra realtà, già presa dall'ombra. Case crollate, fuochi, cenere, alberi
  bruciati, nessuno. Anche il filmato di Aldric è girato lì.
- **Il colpo di Malakar sistemato.** Il lampo non è più un grande cubo bianco ma un bagliore su tutto lo schermo; Malakar
  arriva dal fianco e non copre più il Viandante, e il bastone lo attraversa davvero. Corretti allo stesso modo gli altri
  lampi dell'atto (Aldric, Ugo, la rivelazione, Phobes, il trono).
- Per chi sviluppa: `node tools/prova_atto3.js` (53 prove).
- **Altre correzioni dell’Atto III e dell’interfaccia:** le macerie della fontana restano al loro posto dopo il filmato di Aldric. L’Uomo senza forma usa il modello animato fino alla rivelazione. Phobes si attiva dai comandi touch, le scritte degli edifici restano in primo piano e su mobile il controller apre il menu rapido senza mostrare i comandi touch duplicati.

---

## 10.0.1 — Il Voxeliaverse subito, dal pannello sviluppatore (5 dicembre 2026)

- Nel pannello sviluppatore, scheda «⚔ Eroe e storia», c'è la riga **🌌 Il Voxeliaverse**: «Sblocca subito» dà la settima
  gemma sulla Corona e il libro A502 (le porte della Riva secca si aprono), «Vai alla Riva secca» ci porta l'eroe.
- Per chi sviluppa: una prova nuova in `tools/prova_voxeliaverse.js` (32 prove).

---

## 10.0.0 — Atto III · La guerra delle realtà (4 dicembre 2026)

La storia di Voxelia arriva al suo finale.

- **L'Atto III.** Dopo «L'ultima pagina» del Voxeliaverse, la fontana di Aldoria crolla e al suo posto si apre una
  crepa: le realtà prese dall'ombra del prologo entrano in città. L'uomo senza forma ti chiede di radunare tutti.
- **Sei capitoli, ventuno passi:** la crepa, il raduno (Re Malakar, suo fratello Aldric in cella, la Regina Elara, Lia,
  Ugo, il piccolo Tommaso), le mura di Aldoria, la Riva secca, i ponti fra le realtà, il vuoto. L'obiettivo è sempre in
  alto, il «!» indica chi ascoltare, i dialoghi sono a pagine.
- **I compagni combattono con te:** Malakar con il bastone, Aldric, Lia, Ugo e i boss che hai risparmiato (o i soldati di
  Aldoria). Se muori riparti dall'inizio della battaglia, senza perdere niente.
- **Zone nuove:** la piazza spaccata con la crepa, i fuochi e le macerie; i ponti fra le realtà, con le isole del
  prologo e gli eserciti delle altre realtà; il vuoto, dove aspetta l'ombra, un boss in tre fasi.
- **Otto nemici nuovi**, le realtà assimilate: cavalieri, soldati, maghi spezzati, spettri, i re corrotti delle Aldorie.
- **Undici filmati, i titoli di coda e una scena dopo i titoli**, con **sette brani nuovi**. Alcuni personaggi non
  tornano a casa. Tutto si rivede da «Prologo e filmati».
- **Il cristallo Phobes:** le sette gemme si fondono (quelle che mancano le completa la storia). L'abilità Phobes (tasto 5
  o il pulsante 💠), +20% di vita e di danno, il titolo «Portatore di Phobes».
- **Aldoria dopo la guerra:** il cielo è grigio e la città ha perso colore; danni gravi al centro, lievi ai bordi e nei
  quartieri, ma tutto continua a funzionare. Al posto della fontana c'è il memoriale.
- Per chi sviluppa: `node tools/prova_atto3.js` (48 prove, compreso un giro completo dell'atto).

---

## 9.2.1 — I tasti giusti per il controller e per la tastiera (4 dicembre 2026)

- **Le scritte dei tasti seguono quello che usi.** Se tocchi il controller compaiono i suoi pulsanti; se premi un tasto o muovi il mouse tornano tastiera e mouse. Il cambio è immediato.
- **I simboli del tuo controller:** A/B/X/Y per Xbox, ✕/○/□/△ per PlayStation, i pulsanti Nintendo, con i loro colori. Se hai cambiato i tasti in Impostazioni → Comandi mostra quelli tuoi, anche per la tastiera.
- **Dove cambia:** la barra e la ruota, i pulsanti delle abilità, i messaggi, i suggerimenti (cavallo, scavo, domare, vista 3D, Tomorrow), l'aiuto e i consigli della schermata di caricamento. In italiano e in inglese.
- Col controller «tasto» diventa «pulsante» e «WASD» diventa «levetta sinistra». Le azioni senza un pulsante proprio (Classifica, Giocatori, alcuni tasti di Tomorrow) indicano il pulsante della ruota, da cui si raggiungono.
- Voxelia Studio e Impostazioni restano come prima.
- Per chi sviluppa: `node tools/prova_tasti.js` (16 prove).

---

## 9.2.0 — Il Voxeliaverse: capitoli veri, filmati, musiche e la guerra fra le realtà (4 dicembre 2026)

- **Capitoli veri in ogni Aldoria del «e se...».** Al posto di «parla con due persone e guarda tre leggii» ogni realtà ha 7–9 passi: dialoghi, posti da raggiungere, cose da trovare, ondate di nemici, un registro da leggere, il boss e la pagina. **L'obiettivo è sempre scritto in alto**, con il conto quando serve, e sopra la persona da ascoltare c'è il «!». I dialoghi si leggono a pagine, con il ritratto, come nell'Atto I.
  - **Il trono del Ciambellano:** Ugo ti prende per un pellegrino, Lia ti manda a cercare le tre candele bianche della Luce, otto guardiani del culto difendono il tempio, e nel registro del culto scopri che il vecchio Re è stato avvelenato. Alla fontana senti il Ciambellano parlare con l'Occhio.
  - **La Regina di Pietra:** Marcus ti arresta, Tommaso ti fa uscire di cella, i tre pozzi murati contano a voce bassa, Elara ti vieta di aprirli. Con il piccone di Nino apri il pozzo grande.
  - **Thalassa sommersa:** al balcone ci sono i due Re insieme. Poi i relitti verdi sulla riva, la lettera mai spedita del Moreau, gli uomini-pesce, e la campana di giada di Malakar.
  - **La città degli occhi chiusi:** Marcus ti prende per un fantasma, prendi la chiave alle guardie cieche e liberi Malakar dalla cella, poi spegni i quattro lumi dell'Occhio.
- **I filmati.** Un **prologo** la prima volta che arrivi alla Riva secca: centinaia di realtà sospese nel vuoto come isole, eserciti che marciano sui ponti fra l'una e l'altra, isole che si spengono, e un'ombra enorme ai margini che non si vede mai bene. Poi un filmato all'arrivo, uno a metà e uno alla fine di ogni Aldoria: il Ciambellano alla fontana, l'arresto, i due Re sul balcone, Malakar che spezza la Corona. Si rivedono da «Prologo e filmati».
- **La guerra fra le realtà.** L'uomo senza forma, alla Riva secca, racconta delle Aldorie che combattono e di quelle già cadute: «Per te è ancora presto. Prima devo mostrarti alcune cose. Poi ci uniremo agli altri per sconfiggerlo.» Puoi chiedergli **«Sconfiggere chi?»**, e lui risponde: «Non ancora. Scoprire chi è sarà una rivelazione pesante, e non so se tu sarai pronto a riceverla.» Dopo ogni pagina ti svela un pezzo in più, di sé e della guerra.
- **Sei brani nuovi:** la Riva secca, la guerra (nel prologo) e uno per ogni Aldoria.
- Alla Riva secca anche lì l'obiettivo è scritto in alto (trova il libro, apri una porta, ascolta l'ultima pagina).
- Chi aveva già fatto una realtà nella 9.1 la rifà con i passi nuovi, ma tiene la pagina e non riprende la ricompensa due volte.
- Per chi sviluppa: `node tools/prova_voxeliaverse.js` (31 prove).

---

## 9.1.0 — Il Voxeliaverse rifatto: le Aldorie del «e se...» (4 dicembre 2026)

Il Voxeliaverse adesso continua la storia. Al posto della stanza dietro la Corona e delle realtà fatte a caso ci sono le Aldorie in cui la storia è andata in un altro modo, costruite con le mappe vere delle versioni vecchie del gioco.

- **La Riva secca.** Dal settimo frammento (subito dopo il filmato, oppure dalla settima gemma della Corona nel menu) si arriva sul letto asciutto del fiume di Aldoria, che continua nel vuoto viola. Lì aspetta l'uomo senza forma, e ci sono quattro porte di fango, una per ogni pagina del libro della dimensione A502. Le porte si aprono solo se il libro l'hai trovato nel fiume di Aldoria.
- **Quattro Aldorie del «e se...»**, ognuna sulla mappa di una versione vecchia:
  - **Il trono del Ciambellano** (e se l'eroe non fosse mai arrivato?): il villaggio della 2.0, con quattro case e una fontana. Il culto ha preso il trono e il vecchio Re è morto aspettando un eroe.
  - **La Regina di Pietra** (e se Elara non fosse scesa nella nebbia?): la città della 4.0. I pozzi sono murati, i fratelli in esilio, e sotto la città l'Abominio non l'ha mai fermato nessuno.
  - **Thalassa sommersa** (e se Aldric avesse ascoltato il fratello?): la città con il fiume della 5.1. Aldoria è in festa con due re, ma dal mare arrivano i relitti di Thalassa.
  - **La città degli occhi chiusi** (e se Malakar non avesse spezzato la Corona?): la prima città grande della 6.0. La gente ha le palpebre cucite, Malakar è in cella e il Re sorride, con l'Occhio aperto sopra la Corona.
- **Un capitolo per Aldoria:** le persone che conosci, cambiate dalle loro scelte; tre indizi da guardare; il boss di quella realtà; e la pagina del libro, che accende la sua porta sulla Riva secca. Le porte delle case e i cancelli sono murati; la porta viola riporta alla Riva. Se muori in una realtà ti svegli sulla Riva secca, senza perdere niente.
- **«L'ultima pagina».** Con le quattro pagine l'uomo senza forma ti dice perché solo nella tua Aldoria il fiume si è seccato: il fiume è il confine fra le Aldorie, e adesso il letto asciutto è la sua strada. «Ora sai dove aspettarmi.» Si rilegge dal Diario.
- Le realtà salvate del Voxeliaverse di prima non ci sono più.
- Per chi sviluppa: `tools/mappe_vecchie.js` copia le mappe dalle build in `releases/` in `src/voxeliaverse/8zzzzv_mappe.js`; `node tools/prova_voxeliaverse.js` (20 prove). La prova del vecchio Voxeliaverse è tolta da `tools/prova.js`.

---

## 9.0.5 — Le braccia che si muovono camminando (4 dicembre 2026)

- **Quando l'eroe cammina, ora muove anche le braccia.** Ogni braccio va avanti insieme alla gamba opposta, e si alza un po' quando è davanti. Arma e scudo seguono la mano. Vale anche per gli altri giocatori in multigiocatore.
- Per chi sviluppa: una prova nuova in `node tools/prova_armeria.js` controlla che le braccia oscillino in versi opposti e che busto e gambe restino come prima (16 prove).

---

## 9.0.4 — Le missioni secondarie seguono la Storia nuova (4 dicembre 2026)

- **«Il cancello sbarrato» del Moreau non c'è più nella Storia:** il cancello del Borgo delle Ceneri lo apre il Moreau stesso, nel capitolo «Le campane della notte» dell'Atto I. Se l'avevi già presa, sparisce dal diario. Se il cancello era già aperto, il Moreau nel capitolo non dice più «ti apro il cancello», ma ti manda subito dalla Vecchia Ada.
- **Le missioni nei dungeon ancora chiusi aspettano.** Prima si potevano prendere subito anche se il posto non si poteva ancora raggiungere. Ora arrivano quando la storia apre il dungeon. Sono 21 missioni:
  - nella Cripta: Lia, Gilda, Gerald, l'Astronomo;
  - nell'Abisso: Nino, Baldo, Anselmo, il Capitano Ferro;
  - nelle Caverne di Cristallo e nella Fucina: Borin, Mira, Ottavia;
  - nella Piramide: Gerald, con la Sfinge;
  - nella Tana: le missioni dei ratti.
- **Dopo il vero finale:**
  - il Moreau non dice più che «nessuno sa cosa sia successo quella notte»: ora lo sanno tutti. Dopo l'Atto II parla degli scribi e di Aldoria Vecchia che si ripopola;
  - «La verità su Vexmoor» non parla più dell'incendio: Vexmoor non c'entrava, ma il suo spettro va comunque messo in pace.
- Fuori dalla Storia (multigiocatore, Tomorrow, dimensioni) le missioni restano com'erano.
- Per chi sviluppa: `node tools/prova_missioni.js` (8 prove).

---

## 9.0.3 — Modelli puliti, niente sfarfallio, caricamenti veri, e la Storia che parte come deve (3 dicembre 2026)

- **Modelli senza sovrapposizioni né sfarfallio.** In molti modelli i pezzi si attraversavano: dove si sovrapponevano i colori sfarfallavano o venivano sbagliati. Ora ogni modello viene tagliato dove i pezzi si toccano e disegnato da dietro in avanti, così si vede solo la parte che sta davvero davanti. Vale con ogni qualità grafica, anche «Bassa». Gli oggetti alla stessa profondità mantengono un ordine fisso e non si scambiano più di posto da un fotogramma all'altro.
- **I dettagli dalla parte che si vede.** Alcuni dettagli stavano dentro un blocco o sulla sua faccia nascosta: i libri della libreria, l'insegna della bancarella, il foglio della Gazzetta, gli avvisi della bacheca, le maniglie delle porte, la luce dei portali, il muschio del tempio di Thalassa, le righe della tavoletta di pietra. Prima si vedevano solo perché venivano disegnati sopra a tutto. Ora stanno sulla faccia davanti o sopra, e quelli sottili ci vengono spostati da soli. I pali della bacheca stanno dietro al pannello invece di attraversarlo. La corona del Re poggia sui capelli invece di starci dentro.
- **Personaggi puliti anche nei dialoghi e nei filmati.** Il ritratto del dialogo e gli attori dei filmati vengono disegnati allo stesso modo. I personaggi con un modello fatto a mano (l'Ispettore Carlo, per esempio) nel ritratto erano un groviglio di pezzi; ora sono in ordine e rivolti verso di te. Nei filmati gli attori alla stessa profondità hanno un ordine fisso e non si mescolano più tra loro.
- **Schermate di caricamento che servono a qualcosa.** Prima erano un'animazione fissa di 3,8 secondi che si saltava con due clic. Ora sotto la schermata il gioco fa il lavoro vero, un passo alla volta, e la barra lo segue: online aspetta che il server confermi l'ingresso nel mondo (al massimo 8 secondi), disegna la zona in anticipo così i primi passi non scattano, salva la partita e legge le missioni. La scritta sotto la barra dice quale lavoro si sta facendo. Un riquadro ricorda dove eri rimasto: eroe e livello, zona, ora del giorno, l'obiettivo di adesso e, online, il mondo e chi c'è. Prima che il lavoro sia finito clic e tasti non la saltano; quando è pronta, un clic o un tasto fanno entrare, altrimenti si entra da soli dopo un attimo per leggere. Nel viaggio con la gemma il caricamento della città d'arrivo è uno dei passi, a metà volo come prima.
- **Corretto: niente prologo per un personaggio nuovo.** Il prologo partiva solo per il primissimo personaggio creato nel browser. Ora ogni personaggio nuovo comincia da lì. Si può saltare come ogni filmato e non parte se le scene della storia sono spente.
- **Corretto: schermo nero dopo il Ciambellano.** Il filmato del giuramento e quello dell'arrivo dell'Atto I partivano insieme, così a volte si vedeva l'uno e a volte l'altro. Quando vinceva quello dell'Atto I, dopo la frase del Ciambellano il gioco restava fermo su uno schermo nero. Ora sono **un filmato solo, «Il giuramento – Atto I»**, senza tornare al gioco in mezzo, e alla fine la partita riparte sempre. In generale i filmati partono uno alla volta: se ne parte un secondo, aspetta il suo turno.
- **Disegnati in modo esatto, e controllati con un disegno perfetto.** L'ordine dei pezzi ora si calcola dalla vera sagoma di ciascuno sullo schermo. Prima si usava il rettangolo che la contiene, così pezzi che nemmeno si toccavano venivano messi in ordine tra loro: a volte restava una barba sopra la faccia o un pezzo davanti a quello sbagliato. Quando tre pezzi si bloccano a vicenda in cerchio, uno viene tagliato finché esiste un ordine giusto. La barba del Re sta appena dietro agli occhi, che non sembrano più bucarla.
- Per gli sviluppatori: il nuovo `tools/prova_modelli.js` disegna due volte ogni personaggio (216 schede, 4 direzioni), ogni nemico e l'eroe con gli equipaggiamenti delle fazioni. Un disegno è quello del gioco, l'altro un ray tracing esatto pixel per pixel; la prova fallisce se un modello differisce di più di 25 pixel. Oggi coincidono tutti (l'eroe al massimo di 18 pixel, dove due facce coincidono). `tools/prova_atto1.js` controlla il prologo, il filmato unito e la schermata di caricamento (38 prove). `tools/prova_armeria.js` accetta due pezzi che si toccano solo se quello disegnato dopo copre l'altro.

---

## 9.0.2 — La Storia nuova anche online, e i filmati nella tua lingua (3 dicembre 2026)

- **Corretto: sul server tornava la Storia vecchia.** L'Atto I (Le voci di Aldoria, dalla 8.18) si spegneva da solo appena giocavi collegato a un server con un codice stanza: niente Ciambellano, niente capitoli, niente avvertimenti di Malakar, nessun incappucciato a guardarti, e il vero finale vecchio al posto di quello nuovo con la Gazzetta. Da soli funzionava, quindi si vedeva solo online. Ora la Storia nuova è uguale online e da soli. Nel mondo condiviso i dungeon restano aperti a tutti, così si entra ancora insieme agli amici; capitoli, dialoghi, missioni e filmati ci sono tutti.
- **I filmati in inglese mentre si scrivono.** Il testo sotto un filmato si scriveva in italiano e si traduceva una frase alla volta: la frase che si stava scrivendo restava in italiano finché non era finita. Ora la riga si traduce tutta prima e si scrive nella tua lingua, con il suo ritmo (anche il sogno al motel). Tradotta una riga che mancava nell'inizio di Tomorrow.
- **Pulizia:** tolti quattro filmati che non si potevano più vedere: due copie vecchie del prologo (quello che si vede è il rifatto della 8.14) e i due filmati di Voxelia Dimension (la modalità non c'è più dalla 8.4). Le tre musiche del prologo restano.
- Per chi sviluppa: `tools/prova_atto1.js` prova l'Atto I anche collegati a un server (35 prove).

---

## 9.0.1 — Le mura dei nomi dal verso giusto (3 dicembre 2026)

- **Le mura dei nomi erano girate al contrario:** i nomi incisi stavano dalla parte del muro e non si vedevano. Ora sono verso la strada e stanno su tratti di muro che nessun edificio copre.
- Stesso errore, ora corretto, anche su altre cose nuove della 9.0:
  - **i manifesti:** il foglio era sul retro della bacheca;
  - **l'occhio dipinto:** la pupilla stava dietro al bianco;
  - **il memoriale:** nomi, ritratto di Elara e candele erano sul retro;
  - **la statua del Campione:** targa e doni erano dietro. Nel cantiere non c'è più l'asse che copriva la statua.
- **Più alti, perché si vedano:** i fiori al muro, le candele nere, le macerie, il carro di pietre e la torre rotta.
- Per chi sviluppa: due prove nuove controllano che i dettagli guardino verso chi gioca e che i murali stiano attaccati al muro. Una terza prova controlla i testi in inglese (37 prove).

---

## 9.0.0 — Aldoria cambia con la storia (3 dicembre 2026)

- **Aldoria non è più sempre uguale: cambia in cinque fasi, una per ogni tappa della trama principale.**
  - **All'inizio:** gli stendardi azzurri di Aldric, i manifesti "Ricercato: il Re Lich", i fiori lasciati di nascosto al muro di Aldoria Vecchia.
  - **Dopo la Corona riforgiata:** festa in piazza con le bandiere d'oro e il palco, il doppio delle guardie, il Banditore. Di notte il culto lascia candele nere e dipinge un occhio rosso sul muro.
  - **Quando sei Campione:** in piazza si scolpisce la tua statua, e la gente ti saluta per strada.
  - **Dopo il vero finale:** gli stendardi di Aldric strappati e quelli viola di Re Malakar, il memoriale di Elara e dei 312, i sopravvissuti di Aldoria Vecchia che raccontano quella notte.
  - **Dopo l'Atto II:** i terremoti hanno fatto danni. Quattro case sono crollate in parte, la torre est delle mura è rotta e ci sono crepe nelle strade. I muratori ricostruiscono sulle impalcature, guidati dal Capomastro Gualdo, e gli scribi di Eldora visitano la città e le mura dei nomi.
- **Il fiume a sud cala a tappe:** prima la riva in secca con le barche arenate, poi fango, pozze e pesci morti, infine il letto asciutto con fango crepato, sassi, immondizia ed erba. Dove nasce, nel muro ovest, c'è uno scarico fognario chiuso da una grata, e ogni volta che lo guardi racconta qualcosa in più.
- **Nonno Remo, il cantastorie di piazza:** in ogni fase racconta una storia diversa. Prima la versione del Re, poi, dopo il vero finale, la verità, e chiede scusa.
- **Gli oggetti da guardare:** manifesti, candele, l'occhio sul muro, la statua, il memoriale, le mura dei nomi, lo scarico. Ognuno ha un testo che cambia con la fase.
- **Il libro della dimensione A502:** quando il fiume è asciutto, nel fango spunta l'angolo di una copertina. Col piccone lo tiri fuori. Racconta un'Aldoria dove la storia è andata in un altro modo: e se Malakar non avesse spezzato la Corona? E se Aldric avesse ascoltato il fratello? L'ultima pagina è firmata da un viandante senza forma. Si rilegge dal Diario.
- Corretto: nei due changelog erano rimasti dei segni di un'unione di versioni (le righe con `<<<<<<<`).
- Per chi sviluppa: `node tools/prova_aldoria.js` prova le cinque fasi (34 prove).

---

## 8.20.2 — Andorra in stile Palermo (3 dicembre 2026)

- **Il quartiere di Montalbo è rifatto in stile Palermo.**
  - **I palazzi:** sono alti, di tufo color ocra, sabbia e rosa antico, fitti uno accanto all'altro. Hanno i balconi di ferro battuto, le persiane verdi, le cornici chiare e i portoni ad arco. Sopra ci sono le terrazze con i vasi e i panni bianchi, oppure i tetti di coppi.
  - **La chiesa:** ha tre cupole rosse.
  - **I Quattro Canti:** una piazza all'incrocio delle due vie dritte, con la fontana e quattro statue.
  - **La Vucciria:** il mercato del pesce, con le bancarelle a strisce e le casse di ghiaccio.
  - **Le vie:** i panni stesi tra le case, le edicole votive con i lumini, le barche colorate che dondolano nella cala, il lungomare con le palme e le strade di pietra lavica grigia.
- Gli indizi, i personaggi e la casa blu di Teo restano dov'erano.

---

## 8.20.1 — Il registro della capitaneria (3 dicembre 2026)

- **Il terzo indizio del Killer Dragon ora è dentro la Capitaneria di Porto**, non più sulla strada davanti. Ha la forma di un registro vero: un librone aperto su un leggio di legno, con le pagine scritte, il nastro rosso, il calamaio e la penna d'oca.

---

## 8.20.0 — Il Killer Dragon (2 dicembre 2026)

- **Una missione nuova: la caccia al Killer Dragon.** È il Macellaio di Montalbo, quello dell'Ispettore Carlo: in ogni sacco lascia una toppa rotonda rossa con un drago nero. Alla Gazzetta Carlo ti chiede aiuto, con un **!** sopra la testa.
  - **Il Porto di Aldoria:** il sacco nelle reti, la toppa del drago impigliata nella corda, il registro della capitaneria con la nave arrivata da Andorra e un passeggero senza nome.
  - **La nave per Andorra:** dal molo grande del Porto si va al quartiere di **Montalbo**, una zona nuova da esplorare: sabbia, palme, case colorate, il molo e il mercato del pesce. Lì ci sono le cime uguali a quella del sacco, i fiori di ringraziamento sul molo, Marisol la pescivendola e Teo Lanza, l'analista della scientifica che lavora con Carlo.
  - **La casa blu di Teo:** la scatola di latta con undici toppe, il giaccone con il segno di una toppa che non c'è più, e dietro la libreria la porta della **stanza nascosta**: teli di plastica dappertutto, un tavolo con le cinghie, un vassoio di strumenti, la parete con le foto delle vittime.
- **Teo ti scopre**, e tocca a te scegliere:
  - **Arrestalo:** arriva Carlo, e la Gazzetta esce con la prima pagina «Preso il Killer Dragon». Ricompensa: 1500 oro.
  - **Lascialo andare:** Teo se ne va da Andorra, e sul tavolo resta una toppa con il drago.
  - **Uccidilo:** Teo è più veloce. Ti risvegli legato al suo tavolo, avvolto nella plastica, e lui ti legge i tuoi crimini, presi da quello che hai fatto davvero nella partita: le creature uccise, i dungeon, l'oro, i frammenti. Poi il buio. Ti svegli ad Aldoria, ed è **l'unica volta in tutto il gioco in cui l'eroe parla**: racconta lui, nel riquadro dei dialoghi, cos'è successo.
- L'obiettivo si vede in alto a destra e nel pannello delle missioni; Carlo commenta ognuno dei finali.
- Per gli sviluppatori: `src/storia/8zzzzzz_killerdragon.js`; `node tools/prova_killer.js` prova tutta la missione e i tre finali.

---

## 8.19.5 — L'Ispettore Carlo sistemato (2 dicembre 2026)

- **L'Ispettore Carlo non si vede più a pezzi.** Il suo modello veniva disegnato senza mettere in ordine i blocchi, così sembrava schiacciato e scomposto: la testa vuota come un secchio, l'impermeabile come un tavolo. Ora si disegna come l'eroe e gli altri abitanti, con i blocchi in ordine, e si gira verso di te quando gli sei vicino o ci parli.
- Il modello è anche più pulito: le braccia lungo i fianchi, il taccuino nella mano destra e la penna nella sinistra (si muovono con le braccia), le falde dell'impermeabile più corte, così si vedono le gambe, il colletto alzato solo dietro e sui lati, i capelli grigi corti e più fini.
- Vale anche per l'uomo senza forma, che aveva lo stesso problema.

---

## 8.19.4 — L'Ispettore Carlo alla Gazzetta (2 dicembre 2026)

- **L'Ispettore Carlo è arrivato ad Aldoria.** Lo trovi nella sede della Gazzetta, accanto all'archivio. Viene da Andorra, la città tropicale oltre il mare a sud, e insegue il Macellaio di Montalbo, «The Montalbo Butcher», come lo chiamano i giornali.
- Otto domande raccontano il caso. Le vittime sono undici e avevano tutte commesso dei crimini: un usuraio, un trafficante, un giudice corrotto. I pescatori di Andorra hanno trovato i loro resti in fondo al mare, chiusi in sacchi di tela legati con la corda delle navi. Un mese fa un sacco uguale è finito nelle reti del Porto di Aldoria. Le risposte le dice lui, nel riquadro in alto, come le leggende dell'Atto I.

---

## 8.19.3 — L'uomo senza forma (2 dicembre 2026)

- **L'uomo del diario di Tolomino ha un corpo, o quasi.** È uscito dal portale spento, ha camminato nel multiverso e il Culto dell'Occhio lo segue. Non ha una forma sua: è un corpo di vuoto con le stelle dentro e una crepa di luce sul petto, che si increspa di continuo e si sfalda in cubi che cadono e tornano. Addosso porta pezzi di altri mondi: un braccio di cavaliere, una manica di giaccone moderno, un brandello di mantello da mago. Il volto cambia ogni pochi istanti: una maschera d'oro, mezzo teschio, un colletto alzato. Intorno gli gira l'anello dei mondi, otto cubi di otto colori, e la cima della testa si disfa verso l'alto. È più alto dell'eroe.
- Ha il nome e tre frasi, in italiano e in inglese. Come l'Ispettore Carlo, è pronto ma non è ancora in nessuna zona: entrerà nella storia più avanti.
- Per gli sviluppatori: `src/storia/8zzzzzz_senzaforma.js` (12 fasi calcolate una volta); per metterlo in una zona basta `N2('senzaforma',x,y)` nel generatore.

---

## 8.19.2 — L'Ispettore Carlo e le «Novità» senza segni strani (2 dicembre 2026)

- **Un personaggio nuovo, in attesa.** L'Ispettore Carlo ha il suo modello: impermeabile beige lungo, camicia bianca e cravatta scura, distintivo d'oro al collo, taccuino nero e penna blu in mano, capelli grigi ai lati e barba brizzolata. Ha il nome e tre frasi, in italiano e in inglese, ma non è ancora in nessuna zona: entrerà nella storia più avanti.
- Per gli sviluppatori: `src/storia/8zzzzzz_carlo.js`; per metterlo in una zona basta `N2('carlo',x,y)` nel generatore.
- La schermata «Novità» mostrava alcune righe di segni da programmatore (`<<<<<<<`, `=======`, `>>>>>>>`) tra la versione 8.18.0 e la 8.17.2, rimaste quando sono stati uniti due filoni di lavoro. Ora non ci sono più, e le note di entrambi ci sono per intero.
- La versione scritta in cima al README è di nuovo quella giusta.

---

## 8.19.1 — Niente più pezzi che si compenetrano (2 dicembre 2026)

- **I pezzi dei modelli non si attraversano più.** Due blocchi che entravano uno nell'altro (la cintura nel busto, la lama nel braccio durante il colpo, l'orlo nello spallaccio, lo scudo sul braccio, la cresta nell'elmo) venivano disegnati in un ordine sbagliato: uno passava attraverso l'altro, oppure lo copriva tutto e spariva. Ora, prima di disegnarli, si toglie a uno dei due la parte in comune, che tanto non si vede: restano blocchi che si toccano soltanto, e l'ordine viene sempre giusto.
- Vale per tutto quello che ha un modello: l'eroe e il suo equipaggiamento, i personaggi della città, i mostri, i cavalli, le comparse dei filmati. Si vedono di nuovo dettagli che sparivano: le cinture, gli orli d'oro, gli stemmi sul petto, gli occhi dei lupi e dei ratti, le bende delle mummie.
- I tagli si calcolano una volta per posa e si tengono da parte, così il gioco non rallenta. Con la grafica «Bassa» resta tutto come prima.
- Per gli sviluppatori: `isoSplit()` e la cache `ISOC` in `src/base/8_main0_attivita.js`; `node tools/prova_armeria.js` controlla anche che non resti nessun pezzo dentro un altro e la velocità del disegno.

---

## 8.19.0 — L'armeria (2 dicembre 2026)

- **Dodici armi nuove**, ognuna con il suo modello voxel e le sue mosse: tre colpi in catena e un colpo caricato.
  - **Katana**: Iaido, Taglio di ritorno, Lama del vento (sanguinamento); caricato: Passo fulmineo.
  - **Scimitarra**: Mezzaluna, Rovescio curvo, Giro del deserto; caricato: Vortice di sabbia (rallenta).
  - **Mazza chiodata**: colpi che fanno sanguinare e lo Spezzaossa (stordisce e spezza la corazza); caricato: Pioggia di chiodi.
  - **Flagello**: Frustata e Rovescio di catena a lunga portata, il Mulinello tutto intorno; caricato: Catena rotante.
  - **Alabarda**: Affondo d'asta, Fendente d'asta, la Mietitura ad ampio raggio; caricato: Colpo dall'alto, con il salto.
  - **Spadone**: fendenti a due mani e il Colpo del gigante (stordisce); caricato: Ruota d'acciaio.
  - **Stocco**: ora è un'arma a sé, con Stoccata, Doppia stoccata e Affondo mortale; caricato: Flèche, uno scatto in avanti.
  - **Ascia bipenne**: Doppio taglio, Turbine d'asce; caricato: Salto del berserker.
  - **Martello da guerra**: il più pesante, con il Rompiscudi; caricato: Scossa (stordisce a lungo).
  - **Bastone runico**: dardi runici, la Catena runica su tre nemici; caricato: Cerchio runico.
  - **Lancia draconica**: Morso del drago, Artiglio, Coda del drago; caricato: Fiato di fuoco.
  - **Falcione**: fendenti lunghi e l'Uncino, che tira il nemico verso di te; caricato: Mietitore (risucchia vita).
- **Le armature e gli elmi delle fazioni**: Guardia di Aldoria (tabarro e barbuta), Gilda dei Mercanti (giubba e cappello con la piuma), Collegio Arcano (toga e cappello a punta), Ordine del Tempio (sopravveste ed elmo chiuso), Gente dei Campi (gilet e cappello di paglia), Fratellanza del Porto (giacca e tricorno), Culto dell'Occhio (saio e cappuccio) e Legione Nera (usbergo ed elmo cornuto). Hanno i colori della fazione; la rarità si vede nella gemma. Con i cappelli si vedono i capelli.
- **Sei scudi nuovi**: torre, rotondo, chiodato, araldico, draconico e di cristallo.
- Si trovano nel bottino come gli altri oggetti, con le loro icone nello zaino e i loro modellini a terra. Lo stesso stile dei modelli di sempre: pochi blocchi grossi.
- Per gli sviluppatori: `src/base/78b_armeria.js` (modelli, nomi, icone) e `src/combattimento/8zzzzzzb_mosse.js` (mosse); `node tools/prova_armeria.js` prova tutto. Le chimere restano con i tipi classici.

---

## 8.18.3 — L'insegna della Gazzetta (2 dicembre 2026)

- L'insegna della Gazzetta ora sta sul bordo del tetto, sopra la porta, su due pali: prima era a metà muro e l'edificio la copriva in parte.

---

## 8.18.2 — La sede della Gazzetta di Aldoria (2 dicembre 2026)

- **La sede della Gazzetta.** L'edificio vuoto in basso a sinistra della città (vicino alle mura sul fiume) ora è la redazione del giornale, con l'insegna sopra la porta. Dentro: scrivanie, la stamperia, pile di carta, gli archivi e Tito, il direttore.
- **Quindici numeri vecchi della Gazzetta**, sparsi nella sede, raccontano la storia di Aldoria dal primo numero (Anno 312 della Corona): il mulino, il faro, la Biblioteca, la costellazione dell'Occhio, Tolomino e la sua scomparsa, la leggenda dei Fondatori, la campana senza campanaro, l'incoronazione di Aldric, la versione ufficiale della notte di fuoco, il Re Lich, chi torna dal Vuoto, le candele nere e i carri scomparsi. Ognuno ha un'immagine in stile giornale. Letti tutti: 1000 oro. Si rileggono dal Diario (K).
- **La Gazzetta del vero finale** ha la foto di Aldric in cella.
- Pannello sviluppatore: nella scheda «📖 Atto I» c'è «La sede della Gazzetta».

---

## 8.18.1 — Malakar torna nella storia (2 dicembre 2026)

- **I filmati dei frammenti si rivedono in ogni partita.** Un filmato visto una volta non ripartiva più, in nessuna partita: ricominciando la Storia da zero non si vedevano più i ricordi di Aldric e Malakar. Ora nella Storia ogni partita ha il suo elenco.
- **Aldric racconta perché dà la caccia al fratello**: crede che Malakar abbia ceduto al lato oscuro e spezzato la Corona per prenderne il potere. Al Re (e al Moreau) si può chiedere di Malakar.
- **Malakar avverte l'eroe**: tre filmati nuovi, alla fine dei capitoli 2, 4 e 6 (al Tempio, sui Picchi, al porto).
- **I dialoghi dell'Atto I sono come quelli del gioco**: ritratto, nome, macchina da scrivere, una pagina alla volta con «Continua». Le domande delle leggende stanno nell'elenco «Domande» del personaggio, e la risposta la dice lui.
- **Il Palazzo di Tolomino è un edificio vero**: da fuori un grande palazzo in rovina, con il tetto sfondato e le finestre sbarrate; dentro colori spenti, macchine distrutte, macerie, ragnatele, carte sparse e il portale spento. L'uscita riporta ad Aldoria Vecchia (prima portava in città).
- Il filmato dell'arrivo non mostra più due Ciambellani.

---

## 8.18.0 — Atto I · Le voci di Aldoria (2 dicembre 2026)

**La Storia ricomincia da zero.** Le partite della Storia di prima della 8.18 non si possono più continuare: aprendole parte una partita nuova, con un avviso. Le schegge della Corona, Tomorrow e i mondi di Studio restano.

- **Sette capitoli prima del Re Lich.** Dopo il giuramento la Storia non è più «vai a prendere sei frammenti»: ogni dungeon si apre finendo il capitolo che lo precede, con i personaggi della città. La strada del sud (il Ciambellano Orsino e il Capitano Marcus, i carri che spariscono, i goblin pagati con monete di Aldoria) → Le campane della notte (la Sacerdotessa Lia, la veglia al cimitero, il Moreau, la Vecchia Ada) → Le stelle di Khem (l'Astronomo Tolomeo, l'Archivista Oreste e i registri «riordinati», l'astrolabio) → Chi torna dal Vuoto (il Veterano Bruno e suo figlio Livio, Ilva) → Il metallo che pensa (Ettore, Borin, l'ingranaggio che si muove da solo e il nome di Tolomino) → La ballata dei Fondatori (Viola, il faro spento di Anselmo, l'Ammiraglio Corvo) → La Corona riforgiata (il Ciambellano vuole i frammenti; l'ultima storia di Aldric).
- **Le tre leggende.** Aldric, il Moreau, Ada, Oreste, Tolomeo e Bruno rispondono a domande nuove: il culto dell'Occhio del Ciambellano («voci di strada»), il Vuoto («sciocchezze, giusto?») e la guerra dei Fondatori, che costruirono la Corona.
- **Il Culto dell'Occhio ti osserva.** In ogni capitolo un incappucciato ti guarda da lontano e sparisce, oppure lascia qualcosa: una candela nera con un biglietto, pagine strappate, cera nera sul faro.
- **Il Palazzo di Tolomino**, ad Aldoria Vecchia: l'inventore della tecnologia eldoriana. Sei segreti raccontano le sue macchine, il portale e come il culto ha trovato il modo di cambiare la storia, con un uomo senza nome.
- **La fase segreta.** Nella battaglia contro l'Abominio, alla fase 4, entrano il Ciambellano e cinque membri del culto. Quando il culto cade l'Abominio divora vivo Orsino e, dopo il cuore, si rialza con il suo volto: il Ciambellano dell'Occhio. Di Orsino resta solo la veste.
- **Il vero finale riscritto e la Gazzetta di Aldoria.** Aldric viene arrestato da solo; il Ciambellano non si trova più. Dopo l'arresto si legge la prima pagina del giornale: le accuse contro il Re e le altre notizie della città. Si rilegge dal Diario (K).
- **Pannello sviluppatore:** la scheda «📖 Atto I» per scegliere e finire i passi, aprire e chiudere i dungeon, far partire le apparizioni, andare al palazzo, cominciare dalla fase segreta e leggere la Gazzetta. Corrette le etichette del settimo cuore e della verità.
- Per chi sviluppa: `docs/STORIA.md` è la timeline della storia; `node tools/prova_atto1.js` prova tutto l'Atto I.

---

## 8.17.2 — Voxelia su itch.io, aggiornato da solo (2 dicembre 2026)

- **Ogni nuova versione arriva da sola sulla pagina itch.io** ([voxeliagame.itch.io/voxelia](https://voxeliagame.itch.io/voxelia)): un workflow di GitHub carica la versione per browser e il client desktop per Windows e Linux con lo strumento di itch.io (butler), solo quando qualcosa è cambiato, segnati con il numero di versione.
- **Multigiocatore nella versione per browser di itch.io.** Su itch.io il gioco gira su un indirizzo di itch.io, e il server del multigiocatore lo cercava lì. Ora la versione di itch.io conosce l'indirizzo del server online e gioca con tutti gli altri (le stesse stanze del sito e del client desktop). Il gioco servito dal tuo server si collega sempre a quel server, come prima.

---

## 8.17.1 — La levetta sinistra funziona sempre (1 dicembre 2026)

- **Corretto: la levetta sinistra poteva restare spenta per tutta la partita.** Il browser fa vedere un controller solo dopo il suo primo input, e il gioco prendeva la primissima posizione di ogni levetta come la sua posizione di riposo. Se svegliavi il controller spingendo la levetta sinistra (succede spesso col Pro Controller di Nintendo Switch), il gioco credeva che «tutta spinta» fosse la levetta ferma, e la levetta non faceva niente finché non ricaricavi la pagina. Capitava con ogni tipo di controller; premendo prima un pulsante funzionava. Ora le levette dei controller standard riposano sempre al centro, e nei controller generici imparano il riposo solo gli assi in più (i grilletti letti come assi), correggendosi da soli se sbagliano.
- **Due controller insieme** (per esempio quello virtuale che Steam aggiunge accanto a quello vero): premere un pulsante passa sempre a quel controller, e muovere una levetta ci passa quando l'altro è fermo. Prima la levetta del secondo controller poteva essere ignorata.
- **Prova le levette** in Impostazioni → Comandi → Controller: due cerchi mostrano dove sta ogni levetta e diventano dorati quando l'eroe si muoverebbe, con sotto i valori grezzi di ogni asse, per controllare un controller con un'occhiata.

---

## 8.17.0 — Si gioca col controller, e i tasti sono tuoi (1 dicembre 2026)

- **Funziona qualunque controller.** Xbox, PlayStation, Nintendo Switch Pro e quelli generici, via USB o Bluetooth, anche senza la disposizione standard (i loro pulsanti sono numerati e la croce può essere una «hat»). Collegalo e premi un pulsante: un avviso ti dice che è collegato.
- **In partita.** La levetta sinistra muove l'eroe nella direzione in cui la spingi sullo schermo (anche in 3D, seguendo la telecamera); la levetta destra gira la telecamera in 3D e fa lo zoom in 2D. A/✕ colpisce (tenuto premuto: il colpo caricato), B/○ schiva, X/□ interagisce, Y/△ fa l'affondo, dorsali e grilletti sono le quattro abilità, la croce dà pozione, menu rapido, zaino e missioni, View/Create la mappa, Menu/Options la pausa, L3 il cavallo e R3 la vista 3D. Pesca, nave, scavo e duelli funzionano tenendo premuto, come con la tastiera. Quando vieni colpito il controller vibra.
- **I menu col controller.** Nel menu iniziale, nelle finestre, nei dialoghi, nelle impostazioni, sulla mappa e nella pausa un riquadro dorato indica il pulsante scelto: lo sposti con la levetta o la croce, A lo preme, B torna indietro, la levetta destra scorre. Cursori e menu a tendina cambiano con destra e sinistra. Il riquadro vede solo la finestra in primo piano e sparisce appena muovi il mouse. Il «menu rapido» porta il riquadro sulla ruota delle azioni, per aprire ogni finestra senza mouse.
- **Ogni pulsante si cambia.** Impostazioni → Comandi → Controller elenca ogni azione con il suo pulsante, con i simboli giusti per il tuo controller (A/B/X/Y, ✕/○/□/△ o B/A/Y/X, oppure numeri). Premi «Cambia» e poi il pulsante: se era di un'altra azione, le due si scambiano. Lì i pulsanti si illuminano quando li premi, per provarli facilmente. In più: simboli a scelta, zona morta delle levette, velocità e verso della telecamera, levette scambiate, vibrazione e ripristino del controller. Ogni tipo di controller tiene i suoi pulsanti.
- **I tasti della tastiera, come vuoi tu.** Impostazioni → Comandi → Tastiera fa lo stesso con la tastiera: ogni azione (movimento, combattimento, mondo, finestre) con il suo tasto, «Cambia» e poi il tasto, scambio se il tasto è già preso, tasti cambiati in dorato e «Ripristina la tastiera». Il tasto della ruota ora sta nello stesso elenco. Esc mette sempre in pausa e chiude. Chat, editor di Studio e menu ricevono sempre i tasti veri.
- L'elenco dei comandi nel menu iniziale cita il controller, e il README ha la tabella del controller.

---

## 8.16.1 — VR: più fluida nelle partite lunghe (1 dicembre 2026)

- **Meno fotogrammi persi nel visore.** L'interfaccia HTML (HUD, finestre, menu) viene «fotografata» più volte al secondo per mostrarla sui pannelli della VR, e ogni foto si portava dietro tutti i fogli di stile della pagina: più di 2000 regole, circa 239 kB, quasi tutte per finestre chiuse e icone che non si vedono. Ora ogni foto ha solo le regole che possono valere per quello che c'è sullo schermo (circa 20 kB): la foto costa un terzo in meno da preparare, molto meno da ridisegnare, e le finestre restano identiche, pixel per pixel.
- **Meno rifiuti, meno pause.** Nel visore simulato, in una partita di 15 minuti attraverso 15 zone, la memoria usata dalla pagina saliva fino a 209 MB e poi scendeva (ogni discesa è una pausa per fare pulizia); ora resta sotto i 90 MB.
- **Cose che crescevano senza limite.** I colori del mondo 3D si ricordavano per sempre (da circa 350 a più di 1200 in 15 minuti, e continuavano a crescere); i pezzi di mondo già attraversati restavano nella memoria della scheda video fino al cambio di zona. Ora tutti e due hanno un limite: i pezzi lontani si liberano e si ricostruiscono quando torni.
- **Meno lavoro a ogni fotogramma in prima persona.** Il canvas piatto del gioco, che in prima persona non si vede, veniva comunque caricato sulla scheda video a ogni fotogramma; i nomi e le barre della vita sospesi si ridisegnavano 15 volte al secondo anche fermi; i personaggi alle spalle si preparavano anche se non si vedono; l'interfaccia sotto lo sguardo (vita, monete, orologio) ora si aggiorna 5 volte al secondo invece che fino a 11. Le finestre aperte restano pronte come prima.
- **Risultato.** Stesso percorso di 7 minuti nel visore simulato: fotogrammi oltre gli 11 ms (quelli che il Quest 3 rischia di perdere a 72 Hz) da 4,5–6,6% a circa il 2%, e il 5% più lento da 11–12 ms a meno di 9 ms. L'interfaccia sotto lo sguardo fa il 20% di foto in meno.
- Fuori dalla VR non cambia niente.
## 8.16.0 — I dati sulle prestazioni con Glitchless (1 dicembre 2026)

- **Il gioco ora può dirci come gira da te.** Quando si gioca da un sito (il server, itch.io), Voxelia manda dati anonimi sulle prestazioni a [Glitchless](https://www.glitchless.gg), un servizio che tiene d'occhio i giochi: quanto è fluido (tempi dei fotogrammi, scatti e cosa c'era sullo schermo in quel momento), gli errori e cosa succede nella partita, per capire dove il gioco va a scatti, cosa si rompe e quali dungeon sono troppo difficili.
- **Cosa manda, con le parole del gioco.** Modalità, difficoltà e vista (2D, 3D o VR), lingua e preimpostazione grafica, la zona dove sei, ogni dungeon come una prova (iniziato, finito, perso o lasciato, con i piani raggiunti), le sconfitte con una causa breve, i boss battuti, i nemici sconfitti (contati, non uno per uno), i passi della storia e i livelli dell'eroe. In multigiocatore: il ping misurato dal server e le cadute della connessione; il codice stanza parte cifrato.
- **Cosa non manda mai.** Nessun ID del giocatore, nessuna posizione sulla mappa, niente nomi degli eroi, chat o dati personali. Il dispositivo è descritto a grandi linee: browser, sistema, dimensioni dello schermo e una fascia approssimativa della scheda video. Aperto come file dal computer, il gioco non manda niente.
- **Si può spegnere.** Impostazioni → Prestazioni → «Condividi dati anonimi sulle prestazioni». Da spento si ferma tutto subito, e resta spento anche alle visite successive.
- Per chi sviluppa: il codice è in `src/telemetria/` (l'SDK web di Glitchless 0.9.0, licenza MIT, è incluso nel file del gioco, quindi non si scarica niente da altri siti). `?nogd=1` nell'indirizzo lo spegne del tutto, `?gldev=1` mostra il pannello di Glitchless (tasto `` ` ``) e gli strumenti WebMCP per gli agenti. I test automatici sono segnati come «synthetic» e restano fuori dai numeri dei giocatori.

---

## 8.15.7 — Una nuova icona: l'eroe con la spada alzata (27 novembre 2026)

- **Il gioco ha un'icona nuova.** Al posto del cubo giallo e verde nella scheda del browser c'è l'eroe con l'aspetto predefinito (capelli castani, tunica blu) che alza al cielo la spada di partenza, con un bagliore di luce sulla punta, su uno sfondo blu notte con la cornice d'oro. È disegnata con il modello dell'eroe del gioco, lo stesso che vedi quando giochi.
- **Dappertutto.** La scheda del browser, l'icona che compare quando aggiungi il gioco alla schermata del telefono e la scheda del pannello admin. L'immagine grande è in `docs/icona.png`.

---

## 8.15.6 — Manutenzione: i contratti e i nomi di Tomorrow in inglese (26 novembre 2026)

- **La bacheca dei contratti in inglese.** Nel Mondo aperto e in Tomorrow titoli, tappe, direzioni, reliquie, trofei e committenti restavano a metà in italiano («Elimina Morva Sette Cicatrici · Meadows of Erethas (Goblin Arciere delle Ceneri, Campione: evocatore) · 2 regioni a sud-est»). Ora si legge «Eliminate Morva Seven Scars · Meadows of Erethas (Goblin Archer of Ashes, Champion: summoner) · 2 regions to the south-east», e così «Bounty on…», «Recover the Codex of the First King · Crypt of Veyogor · floor 2», «Banner of Kroll Brokenfang», «The Keeper Guido». Su 800 contratti di prova non resta niente in italiano.
- **I nomi di Tomorrow in inglese.** I mostri delle regioni («Bandito delle Rovine» → «Bandit of the Ruins»), i loro capi («Re dei Goblin Itherax» → «Goblin King Itherax»), i dungeon («Grotte di Aurolith» → «Caves of Aurolith») e i paesani («Fabbro Bruno» → «Bruno the Smith», «Mercante ambulante Dino» → «Dino the Traveling Merchant») restavano in italiano, sopra la testa e nei testi.
- **Gli oggetti chimera in inglese.** I nomi nati dalla fusione di Borin («Pugnale-falce della Chimera») ora si leggono «Dagger-scythe of the Chimera»; c'era anche un soprannome senza traduzione («dell'Innesto»).
- **Le commissioni in italiano.** Il testo delle commissioni diceva «il artiglio», «il amuleto» e «il zanna»: ora «l'artiglio», «l'amuleto» e «la zanna». I contratti già presi restano come sono.
- **Pannello admin.** In inglese l'ora del mondo si leggeva «Day 1, ore 08:10»: ora «Day 1, at 08:10».
- In italiano, a parte le commissioni, non cambia niente.

## 8.15.5 — Manutenzione: gli eventi del mondo in inglese (25 novembre 2026)

- **Gli eventi del mondo nei quartieri.** In inglese, quando un drago, una meteora o un mercante raro arrivavano ad Aldoria Est o ad Aldoria Nord, l'avviso e il cartello in alto restavano a metà in italiano («☄ A meteor fell on Aldoria Est · Fields and Crafts · 11:01», «🐉 A dragon attacks Aldoria Nord · Quartiere Nobile · 11:01»): il nome del quartiere contiene un «·» e veniva spezzato in due. Ora si legge «☄ A meteor fell on East Aldoria · Fields and Trades · 11:01» e «North Aldoria · Noble Quarter».
- **Campi e Mestieri.** In inglese alcuni messaggi (del server, del pannello admin e un indizio del tesoro) chiamavano il quartiere «Fields and Crafts»: ora è sempre «Fields and Trades», come sulla mappa.
- In italiano non cambia niente.

## 8.15.4 — Manutenzione: le creature e i forzieri del Voxeliaverse (24 novembre 2026)

- **Creature e forzieri irraggiungibili nelle realtà.** Nelle realtà con i canyon e con le guglie, a volte una creatura o un forziere compariva in una conca chiusa dalle rocce: il forziere non si poteva aprire e la creatura non si poteva colpire (su 400 realtà provate, 38 creature e 10 forzieri). Ora compaiono solo dove si arriva a piedi dal centro dell'isola. La forma delle realtà, i nomi e le realtà salvate non cambiano, e le creature sono tante quante prima.
- **Per gli sviluppatori.** «Prova tutte le zone» del pannello sviluppatore segnalava ogni volta i Campi di Aldoria Est (mucche e pecore «non raggiungibili»): il pascolo grande è chiuso apposta. Ora gli animali al pascolo non contano, come già nel controllo che fa il gioco quando prepara le zone.

## 8.15.3 — Manutenzione: i biglietti e le iscrizioni in inglese (21 novembre 2026)

- **Le porte dell'Occhio.** In inglese la porta di pietra sotto Aldoria Vecchia e la porta dell'Occhio nella cripta del castello restavano in italiano («Una lastra di pietra nera, liscia come vetro…», «Sotto, incise in lettere antiche:», «La verità sarà nei tuoi occhi, a tempo debito.»). Questi testi vanno a capo a metà, e le frasi inglesi che finiscono con ” non si dividevano come quelle italiane che finiscono con »: le righe non si trovavano. Ora le frasi si dividono anche dopo ”, e le righe che si fermano sui due punti hanno la loro traduzione.
- **I biglietti firmati.** I biglietti segreti del castello firmati sotto il testo («…» — M., «— Il Ciambellano») mostravano l'ultima frase in italiano («…Evacuate the quarter, I beg you. Se non mi ascolterai, la spezzerò io stesso.”») e la firma del Ciambellano non tradotta. Ora battuta e firma si traducono riga per riga.
- **I testi con una parte che cambia in fondo** (il settimo cuore della Corona, il finale della Corona Riunita) ora si dividono anch'essi frase per frase, e una frase tra «» si trova anche senza le virgolette: il verbale del Consiglio («Il Consiglio approva all'unanimità…») ora è tutto in inglese.
- **La grammatica eldoriana e il muro della cella.** Le righe «turmsi» — il re, «lahig» — nasconde, «uoi» — ciò che sta sotto ora si leggono in inglese.
- **Il mondo di esempio di Voxelia Studio.** Le ultime righe del cartello di Pratofiorito ora sono in inglese.
- In italiano non cambia niente.

## 8.15.2 — Manutenzione: il ciclo dei dungeon, gli avvisi in inglese e il pannello sviluppatore (20 novembre 2026)

- **«Ciclo NaN».** Il messaggio «Dungeon completato! Al prossimo ingresso si rigenererà, più forte (ciclo …)» compare circa tre secondi dopo la caduta del boss: se nel frattempo si era già in un'altra zona (dopo Malakar, o nell'Atto II, dove la storia porta al castello) diceva «ciclo NaN». Ora il numero si legge quando il boss cade.
- **Gli avvisi con un simbolo, in inglese.** Con gli effetti dei filmati spenti, gli avvisi il cui titolo comincia con un simbolo tenevano il titolo in italiano («🌙 Una notte pericolosa — With the Kingdom Threat…», e così «🏠 La tua casa», «🥚 Un uovo misterioso», «⛏ La miniera» e gli altri). Ora titolo e testo sono tutti e due in inglese.
- **Le regioni di Tomorrow in inglese.** I nomi delle regioni restavano a metà in italiano («Boschi di Thalagor», «Prati di Orgor»): ora «Woods of Thalagor», «Meadows of Orgor», «Dunes of…», «Peaks of…», «Ash wastes of…».
- **La vista 3D.** Le descrizioni per i lettori di schermo dei due pulsanti che girano la telecamera restavano in italiano: ora «Turn the camera left/right».
- **Per gli sviluppatori.** Dopo aver giocato a Tomorrow, il pannello sviluppatore di una partita di Storia elencava anche le regioni di Tomorrow già visitate (più di 200): senza un eroe di Tomorrow non si possono caricare, quindi il teletrasporto e «Prova tutte le zone» finivano con un errore («Cannot read properties of undefined (reading 'ch')»). Ora compaiono solo in Tomorrow. `tools/prova.js` ora fallisce anche quando una zona della prova lancia un errore, non solo quando ne scrive uno nella console.
- In italiano cambiano solo il primo e l'ultimo punto.

## 8.15.1 — Manutenzione: le gemme della Corona, la battaglia campale e le Essenze in inglese (19 novembre 2026)

- **Le gemme della Corona.** Con gli effetti dei filmati spenti, l'avviso di una scheggia trovata usciva a metà in italiano («Rubino della Corona — Splinters gathered: 1/6…»): mancavano «Rubino/Diamante/Smeraldo/Ametista/Topazio della Corona» e la frase intera. Ora si legge «Ruby of the Crown — Splinters gathered: 1/6 · see them in the Crown Album».
- **I pulsanti delle gemme nel menu.** Il riquadro che compare passando sopra lo Smeraldo, l'Ametista, il Diamante e la settima gemma restava in italiano («Ametista: Parco giochi», «Senza colore: Dietro la Corona»): ora «Amethyst: Playground», «Colorless: Behind the Crown» e così via.
- **La battaglia campale di Ryan.** Il riquadro sopra i pulsanti delle truppe («Arcieri: Tirano da lontano…»), la bandiera bianca («Abbandona la battaglia») e la scritta «rifornimenti» restavano in italiano anche se nomi e descrizioni erano tradotti.
- **Le Essenze.** Il riquadro sopra ogni Essenza dello zaino («Essenza di fuoco») ora si legge «Fire essence», per tutti e nove gli elementi.
- **Per gli sviluppatori.** In `tools/prova.js` il passo della Minaccia del Regno a volte falliva per caso («mosse nuove mancanti»): la carica di un nemico parte solo con il 55% di probabilità e nei 50 secondi della prova poteva capitare una sola occasione. Ora durante la prova l'attesa tra una carica e l'altra si azzera finché la carica non si è vista (14 prove su 14 riuscite; prima ne falliva 3 su 6). Il gioco non cambia.
- In italiano non cambia niente.

## 8.15 — Il Voxeliaverse nel gioco normale (17 novembre 2026)

- **La stanza dietro la Corona è una zona del gioco.** Ci si entra come prima dalla Corona del menu (la settima gemma) o subito dopo il filmato del settimo frammento, ma adesso è una stanza come quelle di Aldoria: vista isometrica (o la vista 3D del gioco), l'eroe della Storia che si muove con il clic o con la tastiera. Dentro ci sono il camino con la poltrona e il tappeto, la libreria alta fino al soffitto con la scala e i libri che brillano, la finestra rotonda con le stelle, il settimo frammento sul piedistallo, il tavolino con il libro aperto (una nota di Vael), le candele e la porta che riporta al menu.
- **Le realtà sono zone del gioco.** Ogni realtà è un'isola sospesa nel cielo, generata dal suo numero come prima, con la grafica del gioco: colli sparsi, terrazze di roccia, crateri pieni di liquido, guglie altissime o canyon con le creste; alberi, cristalli, funghi giganti, coralli o massi con i colori della realtà; il mare fermo, il cielo di giorno, al tramonto, di notte o con un sole di un altro colore. Si combatte con il combattimento del gioco (d'azione o classico), con le armi, le pozioni e la mappa.
- **Le creature** hanno ancora nomi del tutto a caso e i colori della loro realtà: la palla che salta, la bestia che carica, il gigante, l'occhio che spara da lontano; il guardiano è un boss vero, con la sua barra e il suo colpo a terra. Crescono con il livello dell'eroe e con il pericolo della realtà.
- **Il mistero resta lo stesso.** Tre obelischi con un raggio di luce, ognuno protetto dalle sue creature; letti i tre segni si sveglia il guardiano, e dietro di lui c'è il Cuore (monete all'eroe). Dopo il guardiano la realtà si salva e si ritrova com'era; la porta viola chiede prima di andare via senza salvare. Chi muore in una realtà si sveglia nella stanza, senza perdere niente. I sentieri dal centro alla porta e ai segni (con i ponti sul liquido) fanno sì che si arrivi sempre dappertutto.
- **Via il motore 3D a parte** (`src/voxeliaverse/8zzzzv_motore.js`): la gravità delle realtà non c'è più (in vista isometrica non si salta). Le realtà già salvate nella libreria restano, con lo stesso nome.
- **Per gli sviluppatori.** `8zzzzw_stanza.js` e `8zzzzx_realta.js` riscritti per il motore del gioco (zone `vx2stanza` e `vxr:<seme>`). Il passo del Voxeliaverse di `tools/prova.js` entra dalla Corona, prova la stanza e la libreria, controlla che in una realtà per ogni forma della terra si arrivi ai segni e al Cuore, poi legge i segni, sconfigge il guardiano, salva, prende il Cuore, torna, muore e dimentica.

## 8.14 — I filmati nello stile classico, il prologo rifatto e la partita di prova (17 novembre 2026)

- **Via il filtro delle scene disegnate.** I filmati non passano più dal quadro in pixel art con il riquadro bianco del testo e i «bip»: si vedono a tutto schermo, con la grafica voxel del gioco, le bande nere del cinema e il testo sotto. L'opzione nelle impostazioni non c'è più.
- **Via le patine colorate.** Niente più seppia sui ricordi né alone viola sulle visioni: la luce di una scena è quella del luogo e dell'ora.
- **Il prologo girato da capo.** Undici scene nuove e un testo nuovo, tutte nei luoghi veri del gioco e con i suoi personaggi: la piazza di Aldoria al mattino, il Primo Re e la Corona di Voxel nella sala del trono, i due fratelli da bambini, Malakar di notte davanti alla Corona, la fuga dal quartiere vecchio nella notte della nebbia, le sei schegge che attraversano il cielo sopra il castello e cadono nei boschi, nelle sabbie di Khem e tra i ghiacci, il cancello murato, e l'eroe che arriva in città dalla strada del sud. Le musiche restano le tre del prologo.
- **Niente richiami ad altri giochi.** Tolti i due filmati di Voxelia Dimension (la modalità non c'è più dalla 8.4) e la frase del titolo che citava un altro gioco.
- **🧪 Partita di prova nel pannello sviluppatore.** Una scheda nuova, la prima: si scelgono la difficoltà, il livello, l'oro, le pozioni, la fase della storia, i frammenti già trovati, l'arma leggendaria, l'invincibilità, il combattimento (d'azione o classico) e la zona di partenza, e si avvia. Tre partenze già fatte: «Eroe nuovo», «A metà storia», «Fine del gioco». È una partita a parte: non si salva e non tocca il salvataggio vero. Con la prova avviata, dalla stessa scheda si cura l'eroe, si cambia zona, si ricomincia con le stesse scelte o si chiude.
- **Per gli sviluppatori.** Tolto `src/sistemi/8zzs_disegnate.js`; il file nuovo è `src/storia/8zzzzzs_filmati814.js`. Gli altri filmati della storia hanno ancora le scene di prima (senza filtro e senza patine): verranno rigirati negli aggiornamenti seguenti.

## 8.13 — Il combattimento più reattivo: si muove, si sente, e i nemici avvisano (16 novembre 2026)

Il combattimento d'azione risponde subito, si vede muovere e si sente quando il colpo prende; e i nemici non colpiscono più senza avviso. Le armi, le mosse e i danni restano quelli di prima.

- **Le pressioni non si perdono.** Prima, durante il primo terzo di una mossa, premere non contava: chi premeva in fretta aveva l'impressione che il gioco non rispondesse. Ora una pressione in qualsiasi momento prenota la mossa dopo.
- **Il colpo arriva prima.** A circa un terzo della mossa invece che a metà (con la spada dopo 0,12 secondi invece di 0,17); le armi pesanti restano un po' più lente.
- **La coda della mossa si salta.** Dopo che il colpo è arrivato, se hai già premuto parte subito la mossa dopo; se ti muovi, cammini. Con la spada in 1,6 secondi i colpi passano da 5 a 6.
- **Il colpo perfetto va preso al momento giusto.** Il +30% arriva se premi dopo che il colpo è arrivato; premere a ripetizione non lo dà più (prima arrivava quasi sempre da solo).
- **La capriola parte appena premi Maiusc**, non quando lo lasci; tenendolo premuto, poi si corre come prima.
- **L'affondo.** Con ogni colpo l'eroe fa un passo vero in avanti, scorrevole (prima era un salto di pochi pixel), più lungo col terzo colpo; si ferma davanti al nemico invece di passargli attraverso.
- **Il colpo si sente.** Quando prende, il gioco si ferma per qualche centesimo di secondo (di più col terzo colpo e i colpi forti), il nemico diventa bianco e scivola indietro (prima scattava), le scintille volano dalla parte del colpo e la visuale dà un piccolo strattone; la capriola e l'affondo alzano la polvere.
- **Il terzo colpo della catena fa barcollare** i nemici normali per un attimo (i boss no).
- **Sempre girato verso il nemico.** In combattimento l'eroe guarda il nemico con cui sta combattendo anche mentre cammina di lato o all'indietro: quello bloccato con Tab; se no l'ultimo che ha colpito o quello che lo attacca (anche da dietro); se no il più vicino che gli sta addosso. Mentre colpisce guarda dove va il colpo, mentre rotola o corre guarda dove va.
- **I nemici avvisano prima di colpire.** Prima un nemico faceva male nello stesso istante in cui decideva di colpire, e schivarlo era solo fortuna. Ora si ferma, sopra compare un «!» rosso e per terra un cerchio rosso che si riempie in mezzo secondo (un po' meno per i boss): quando è pieno colpisce. Se sei uscito dal cerchio va a vuoto, se stai rotolando lo schivi. Il ritmo dei suoi attacchi resta lo stesso, e un nemico che barcolla perde l'attacco che stava preparando.
- **Schivata perfetta e contrattacco.** Se la capriola parte proprio all'ultimo (meno di tre decimi di secondo prima del colpo) il tempo rallenta un attimo e il colpo dopo è un contrattacco con il doppio della forza.
- Tutto vale per il combattimento d'azione; chi ha scelto il combattimento classico nelle impostazioni lo ritrova com'era. Gli effetti (fermo immagine, rallentatore, strattone) seguono l'opzione degli effetti cinematografici.
- **Per gli sviluppatori.** Il file nuovo `src/combattimento/8zzzzzr_reattivo.js`; in `src/base/5_game.js` il colpo di un nemico vicino passa da `rxWind()`. `tools/prova.js` ha un passo nuovo che prova la catena, la capriola, lo sguardo verso il nemico, l'avviso, la schivata perfetta e il contrattacco.

## 8.12.3 — Manutenzione: il Maestro Dino, la vetrina del fabbro e altri testi in inglese (16 novembre 2026)

- **Le tecniche del Maestro Dino.** Nella sua finestra la descrizione delle quattro tecniche (Palmo del Drago, Calcio del Tornado, Passo dell'Ombra, Respiro della Tigre) restava in italiano, in maiuscolo, anche se la traduzione c'era: la battuta è scritta tra «», e il motore della lingua con le virgolette non la trovava. Ora una battuta tra «» che ha la traduzione si legge in inglese tra “ ”.
- **La merce del giorno di Borin.** I set nella finestra del fabbro («Spada del Grifone», «Elmo dell'Orso (epico)»…) avevano il nome italiano: ora sono «Griffin Sword», «Bear Helmet (epic)» e così via, per tutti e nove i set e i quattro pezzi, anche nello zaino dopo averli comprati.
- **I suggerimenti dei Mestieri.** Il riquadro sopra ogni ingrediente («Grano: Campi di Aldoria (est), o al Mercato del banco») restava in italiano anche se le due parti erano tradotte.
- **Testi più piccoli:** la descrizione del Cane e del Pinguino nel negozio degli animali («Trova monete e, a volte, an item»), «From days passed (0 giorni)» nella finestra della Minaccia del Regno, e i nomi dei pulsanti delle gemme della Corona per i lettori di schermo («Gemma precedente», «Gemma successiva»).
- In italiano non cambia niente.

---

## 8.12.2 — Manutenzione: nomi degli oggetti e personaggi in inglese (15 novembre 2026)

- **Le armi e le armature trovate hanno il nome in inglese.** L'equipaggiamento d'Acciaio, delle Rune e del Drago (tutti gli oggetti rari, epici e leggendari trovati a caso) in inglese teneva il nome italiano: «Pugnale delle Rune», «Cotta di maglia d'Acciaio». Ora si legge «Rune Dagger», «Steel Chainmail», «Dragon Sword», nello zaino, nelle botteghe e nei messaggi («Collected: Rune Dagger +2»).
- **Anche gli oggetti potenziati.** Un nome seguito dal potenziamento o dalla maestria («Spada +2», «Clava del Troll +1 ★3») restava in italiano anche per gli oggetti comuni: ora si traduce, con il numero com'era.
- **Il confronto nello zaino.** La riga «Rispetto a …» sotto un oggetto, con le differenze di attacco, difesa e vita, e il suggerimento della barra dello zaino («3 oggetti su 24») erano in italiano.
- **Dieci battute** di personaggi di Aldoria (la Guardia Reale, Gerald, il croupier, Stefano il Cavallo Pazzo, l'archivista e altri) non avevano la traduzione e comparivano in italiano.
- **Frasi con una parte che può mancare.** Alcuni testi con un pezzo a volte vuoto (per esempio «…lasciarli in pensione.» nella finestra dei compagni, o «Venduti 7 oggetti») restavano in italiano quando quel pezzo mancava.
- In italiano non cambia niente.

---

## 8.12.1 — Manutenzione: la scheda Stanze e il registro del pannello admin (14 novembre 2026)

- **Niente più «undefined» nella scheda Stanze.** Il pannello admin non conosceva il nome del Tempio di Giada (un dungeon dalla 7.48): in ogni stanza la casella del suo ciclo si chiamava «undefined», e un giocatore al suo interno compariva come «tempio48@2» nell'elenco dei Giocatori. Ora si legge «Tempio di Giada» come gli altri dungeon.
- **Il registro e i piani in inglese.** Con il pannello in inglese molte righe del registro restavano in italiano o uscivano a metà («Anna joined nella stanza prova»): accessi, ban, espulsioni, silenzi, annunci, mondi, classifica, stanze, plugin e avvio del server. Ora sono in inglese, come i piani dei dungeon nell'elenco dei Giocatori («Forgotten Crypt · floor 2») e i nomi delle caselle dei cicli per i lettori di schermo. In italiano non cambia niente.

---

## 8.12 — Voxelia in inglese, l'ultima tappa: Voxelia Studio, il server e il pannello admin (13 novembre 2026)

La traduzione in inglese è completa: ogni parte del gioco ora parla inglese come lingua di partenza, e l'italiano resta a un clic nelle Impostazioni.

- **Voxelia Studio** (circa 1.500 testi, in `src/lingua/9f_en_studio.js`): l'editor e tutti i suoi strumenti, terreni, muri, decorazioni ed edifici, i personaggi con aspetto, movimenti e dialoghi, nemici, oggetti, porte, zone evento e le loro azioni, missioni, variabili, il compositore di musica, le cinematiche, il controllo del mondo, la guida, il mondo di esempio «La Valle di Pratofiorito», e i mondi della community: browser, schede dei mondi, recensioni, commenti, preferiti, segnalazioni, pubblicazione con anteprime e video.
- **I messaggi del server** (circa 1.000 testi, in `src/lingua/9g_en_server.js`): quello che il server e i plugin scrivono ai giocatori (entrate e uscite, scambi, ban, pubblicazioni, gruppi, fazioni, case, mercatino, sindaco, tornei, caccia al tesoro, taglie, gare di pesca, richieste di teletrasporto, posta e amici…) si traduce quando arriva nel gioco, così il server funziona come prima. Si traducono anche i messaggi di sistema nel registro della chat; quello che scrivono i giocatori resta com'è.
- **Il pannello admin** è in inglese, con un pulsante 🌐 in basso a destra per passare all'italiano (la scelta resta in quel browser). Sono tradotte anche le descrizioni dei plugin e i loro comandi.
- **Il changelog in inglese** ora finisce con l'elenco di tutte le versioni precedenti, dalla 1.0 alla 8.5, con il titolo in inglese; le note complete di quelle versioni restano in italiano in `CHANGELOG.it.md`.
- **Suggerimenti e testi d'aiuto** sulle tele di disegno e nelle caselle di testo si traducono anche loro, e la finestra «Novità» ha titolo e pulsante Chiudi in inglese.

Restano in italiano: le pagine web separate di alcuni plugin (l'Albo degli avventurieri, le pagine del boss, del torneo, dello speedrun e della caccia al tesoro…) e il registro della console del server, che vede solo chi lo gestisce.

---

## 8.11 — Voxelia in inglese, tappa 2: Tomorrow, la vista 3D e il Voxeliaverse (13 novembre 2026)

La terza tappa della traduzione in inglese. Circa 1.600 testi nuovi, in `src/lingua/9e_en_tomorrow.js`:

- **Tomorrow**: il filmato d'apertura (il reset dell'universo), i contratti con committenti, testimoni e bersagli, le fazioni e la reputazione, la mappa del mondo, i campi, i santuari, le gemme del teletrasporto e le Pietre del viaggio, le battaglie per le città.
- **Il tuo regno**: conquista e stendardi, insediamenti e registro, edifici, l'editor del borgo (edifici, strade, mura, arredi, isolati), le case da arredare con il deposito, la miniera e i reperti storici, la caserma e l'esercito, felicità, lavoro, tasse e proteste, stagioni e meteo, carovane, fazioni dei giocatori con ruoli e permessi, guerre e assedi, la bacheca delle missioni.
- **Oggetti unici**: nomi, affissi e poteri, le storie di dove sono stati forgiati, i cimeli di Aldoria.
- **La vista 3D e la VR**: opzioni, risoluzione e nitidezza, il menu di pausa, i comandi del visore.
- **Il Voxeliaverse** (8.9), che parlava già inglese da solo, ora segue anche il motore delle lingue.

Italiano ed eldoriano non cambiano. Restano: Voxelia Studio, e poi il server e i changelog più vecchi.

---

## 8.10 — Voxelia in inglese, tappa 1: i sistemi del gioco e il combattimento (13 novembre 2026)

La seconda tappa della traduzione in inglese (la prima, nella 8.7, copriva menu, interfaccia e Modalità Storia). Circa 1.400 testi nuovi, in `src/lingua/9d_en_sistemi.js`:

- **Combattimento**: le mosse di ogni arma e le loro descrizioni, i colpi caricati, la stamina, il blocco del bersaglio, le fasi e i punti deboli dei boss, le leve dei dungeon, le maledizioni, le armi leggendarie con il nome e la loro mossa speciale, l'infusione elementale, gli oggetti chimera.
- **Compagni e creature**: la doma e la stalla, l'Allevamento, gli incroci e le varianti, il Serraglio (potenzia, modifica, muta forma, pensione, uova chimera), gli animali da compagnia, i cavalli e le corse a cavallo.
- **Mestieri e passatempi**: la Bottega dei mestieri (cucina, alchimia, forgia, tempra, fusione, il ricettario e gli esperimenti), il tavolo delle carte con i suoi giocatori, il Diario delle scoperte, gli eventi del mondo (draghi, meteore, il mercante raro), lo scavo e le grotte segrete, la Torre della Corona e le sue benedizioni, le classifiche della settimana, la modalità foto e la galleria, la casa con la lavagna e la mensola dei trofei.
- **Tutto il resto dei sistemi**: la musica e la radio, le versioni precedenti, l'esportazione e l'importazione dell'eroe, gli avvisi prima di sovrascrivere, le frasi sotto il titolo e il pannello sviluppatore.

Italiano ed eldoriano non cambiano. Quello che è ancora in italiano (Tomorrow, Voxelia Studio, la grafica disegnata, il server) arriva con le prossime tappe.

---

## 8.9.2 — Le battute nella lingua giusta dalla prima lettera (13 novembre 2026)

- **La battuta si scrive subito nella tua lingua.** In inglese la finestra del dialogo scriveva la battuta lettera per lettera in italiano e la faceva diventare inglese solo alla fine; in eldoriano ogni pezzo già scritto si traduceva da solo, così le parole cambiavano mentre la battuta si scriveva. Ora la battuta intera si traduce prima della prima lettera, e il traduttore della pagina non la tocca più.
- **Il cursore segue le lettere.** Il cursore lampeggiante stava in fondo alla parte di battuta non ancora mostrata, spesso molto più a destra del testo (in eldoriano ancora di più, perché la parte nascosta era quella italiana). Ora sta subito dopo l'ultima lettera scritta.

---

## 8.9.1 — Le battute dei dialoghi senza codice in mezzo (13 novembre 2026)

- **Le battute dei personaggi non mostrano più `<span>`.** Dalla 8.8 ogni battuta nella finestra del dialogo si leggeva con il codice intorno: `«<span>La Biblioteca custodisce le pagine del diario di Malakar.</span>»`, e in eldoriano `«<ven>…</ven>»` (l'alfabeto eldoriano traduceva anche il codice). La finestra che scrive la battuta lettera per lettera ora prende solo il testo, in italiano, in inglese e in eldoriano, per le battute normali e per le risposte alle domande.

---

## 8.9 — Il settimo frammento e il Voxeliaverse (13 novembre 2026)

Il Cuore della Corona non finisce più con una battaglia: finisce con una porta. Dietro c'è un gioco nuovo, fatto con un motore 3D nuovo, e realtà che nessuno ha mai contato.

- **💎 Il Cuore della Corona rifatto.** Niente più ondate e niente più boss fight contro l'Eco: l'Eco ora è la guida. Il Cuore è un piazzale d'oro sospeso nel vuoto, nella nebbia viola, con cubi e pietre che galleggiano e sei passerelle verso **sei stanze di enigmi**, una per scheggia: il **Rubino** (il fuoco: sette bracieri, accenderne uno cambia anche i vicini), il **Diamante** (la verità: tre file di ponti uguali, uno solo per fila regge, il Diamante li mostra per qualche secondo), lo **Smeraldo** (il tempo: un ponte che torna indietro nel tempo e si sbriciola dietro di te), l'**Ametista** (costruire: tre blocchi da mettere sul vuoto, una sola strada riesce), il **Topazio** (il viaggio: sei isole e dodici portali) e lo **Zaffiro** (la memoria: sequenze da 4, 6 e 8 colonne).
- **Difficili, con aiuti.** Cadere nel vuoto riporta all'ingresso della stanza; dopo tre errori nella stessa stanza l'Eco dà un indizio. Gli enigmi si fanno una volta sola: quello che è risolto resta risolto.
- **Il settimo frammento.** Risolte le sei stanze, al centro si apre il frammento dei Fondatori, quello delle leggende: il filmato «Il mondo si scompone», 20.000 monete, la Corona Riunita e tanta esperienza. E poi la stanza dietro la Corona.
- **La settima gemma.** Sulla Corona del menu compare una gemma senza colore, sulla punta piccola fra il Diamante e il Rubino: girando la Corona fin lì si entra nella stanza.
- **🧊 Un motore 3D nuovo.** La stanza e le realtà non sono la vista 3D del gioco: sono un motore a parte, con voxel veri in tre dimensioni (si sale, si salta, ci sono piani sopra e sotto), le ombre negli angoli, le ombre morbide del sole o della luna, fino a otto luci che tremano, la nebbia in lontananza e i bagliori. L'eroe è il tuo, con il suo equipaggiamento, in terza persona: WASD per camminare, Spazio per saltare, il mouse per guardare, E per usare, e sul telefono un joystick con i bottoni.
- **La stanza dietro la Corona.** Un camino acceso con la poltrona e il tappeto, una libreria alta fino al soffitto con la scala, una finestra rotonda da cui si vede la Corona girare nelle stelle, il settimo frammento sul piedistallo e un libro aperto con una nota di Vael.
- **🌌 Le realtà.** Ogni realtà nasce da un numero, e da quel numero viene tutto: nomi del tutto a caso (la realtà, il popolo, chi l'ha fondata, le creature, il guardiano), un'isola sospesa nel nulla (colli, terrazze, crateri, guglie o canyon, con il mare fermo o senza), alberi, cristalli, funghi giganti, coralli o massi, il cielo (giorno, tramonto, notte o un sole di un altro colore), fino a tre lune e la gravità (in alcune si cade piano, in altre tutto pesa di più). Il soprannome viene da quello che la rende strana: «la realtà dove si cade piano», «dalle tre lune».
- **Il camino e la libreria.** Il camino porta in una realtà ignota, nuova a ogni viaggio e più pericolosa; la libreria ha i libri che brillano, ognuno una realtà con il suo nome e il suo pericolo, e «Cerca un altro libro» ne trova sempre altri.
- **Il mistero.** Tre raggi di luce sono i tre segni, ognuno protetto dalle sue creature: letti tutti e tre (raccontano il popolo di quella realtà, e a volte nominano Vael o una corona con sette punte), in mezzo all'isola si sveglia il guardiano. Sconfitto lui, si prende il Cuore della realtà: monete per il tuo eroe e la realtà svelata. In alto c'è sempre l'obiettivo, con una bussola e la distanza.
- **⚔ Il combattimento.** Clic o J per colpire con la spada (l'eroe si gira da solo verso il nemico più vicino), tre colpi di fila fanno il colpo forte; Maiusc, Q o il tasto destro per la capriola, durante la quale non si viene colpiti (tenendo Maiusc poi si corre). Quattro tipi di creature: la palla che salta addosso, la bestia che carica, il gigante che schiaccia il terreno, l'occhio che vola e spara; prima di colpire si illuminano o disegnano un cerchio rosso per terra. Il guardiano ha tre attacchi (il colpo largo, i cerchi sotto i piedi, la raffica) e a metà vita chiama i suoi. Barre della vita sopra i nemici, i numeri dei colpi, le sfere verdi che curano; se si cade nel nulla si torna indietro.
- **💾 Salvare una realtà.** Quando il guardiano cade il gioco chiede se salvare la realtà (e lo chiede di nuovo alla porta, se si va via senza): resta in cima alla libreria e tornandoci la si ritrova com'era, con i segni letti e il guardiano sconfitto. Prendere il Cuore la salva da solo; dalla libreria la si può anche dimenticare.
- **Correzione dell'Atto II (8.8):** le catene dei Sepolti non si vedevano, perché erano disegnate con le luci della notte, che nei posti chiusi non ci sono; ora si vedono.
- **Per gli sviluppatori.** I file nuovi: `src/corona/8zzzzu_cuore89.js` (il Cuore e il settimo frammento) e la cartella `src/voxeliaverse/` con `8zzzzv_motore.js` (il motore), `8zzzzw_stanza.js` (la stanza e la settima gemma) e `8zzzzx_realta.js` (le realtà). `tools/prova.js` entra nel Cuore e controlla le stanze, poi apre la stanza dietro la Corona e una realtà: colpisce, schiva, legge i segni, sconfigge il guardiano, salva la realtà e ci torna.

## 8.8 — L'Atto II rifatto: La città sepolta, e le sei schegge della Corona (13 novembre 2026)

L'Atto II non è più «La costellazione perduta»: è stato riscritto da capo, con un posto nuovo, boss nuovi e una storia più lunga, piena di dialoghi.

- **📜 La storia.** Dopo il vero finale Aldoria trema ogni notte, sempre alla stessa ora, e il pozzo prosciugato di Aldoria Vecchia crolla su una scala. Re Malakar ti manda dal fratello Aldric, il Re deposto, nelle prigioni: lui conosce il Canto dei Re, la ninna nanna dei figli dei re, che nomina una città che nessun libro ricorda. Sotto il pozzo c'è **Eldora**, la città degli scribi e dei costruttori che c'era prima di Aldoria. Lì incontri **Oriana**, una cartografa della Biblioteca scesa per prima, e **Vael**, l'ultimo scriba, un fantasma che da mille anni scrive nomi sulla polvere. Vael racconta la verità: l'Occhio aveva fame di nomi, e per sigillarlo Aldric il Primo, allora Prefetto della Guardia, cancellò i nomi di Eldora e seppellì la città con tutta la sua gente, poi le costruì sopra Aldoria e si fece chiamare il Primo Re.
- **I tre Custodi.** Legati al sigillo e ora svegli, ognuno in fondo al suo dungeon (tre piani, creature nuove, il suo stile): **Brunilde, la Fonditrice delle Campane** (la Fonderia delle Campane: rintocchi a cerchi, automi di bronzo, corazzata a metà vita), **Ysolde, la Regina che nessuno ricorda** (i Giardini Pensili: radici sotto i piedi, e due volte si divide in copie di specchio che svaniscono al primo colpo), **Orsolo, il Custode dei Nomi** (l'Archivio dei Nomi: cancellature che ti inseguono, e ombre d'inchiostro che lo proteggono finché non le sconfiggi). Parlano durante lo scontro e, liberati, raccontano chi erano.
- **Il Re di Pietra.** Con i tre Custodi liberi si aprono le porte del Palazzo Sepolto. Sul trono, Aldric il Primo ti parla prima di combattere; poi tre fasi: i crolli, la corona di pietra (immune un attimo, con le sue guardie), e nell'ultima i Sepolti di Eldora lo trattengono con catene di luce: rallenta e prende il 40% di danni in più.
- **La fine.** Un filmato per l'alba di Eldora, poi Re Malakar: 18.000 oro, 9.000 esperienza, la Lama della Memoria, la Corona di Eldora, il titolo «Custode della Memoria» e lo **Zaffiro**.
- **I dialoghi.** Ogni passo ha la sua scena, e Re Malakar, Aldric, Oriana e Vael hanno domande nuove che si aprono man mano che la storia va avanti (una compare solo dopo aver letto tutte le pietre). Ogni Custode e il Re di Pietra hanno le loro parole prima, durante e dopo lo scontro.
- **Eldora** è una città intera: la piazza con la statua senza volto e i bracieri, la Fonderia con le campane cadute e le incudini, i Giardini con le vasche di luna, le radici che scendono dal cielo di pietra e i funghi luminosi, l'Archivio a colonne, il Palazzo con le mura, le case, e l'accampamento di Oriana accanto alla scala. Sotto terra è sempre notte: si vedono solo le luci dei funghi, dei bracieri e del fuoco. Per andare e venire ci sono la scala del pozzo e il Passaggio dei re, che porta dritto alle prigioni del castello.
- **Le dodici Pietre della Memoria**, sparse per la città, raccontano a pezzi la storia di Eldora; leggerle tutte dà 3.000 oro, 1.500 esperienza e il titolo «Lettore di Eldora».
- **💎 Le sei schegge della Corona.** Le schegge della Corona ora sono sei: torna lo **Zaffiro**, la gemma spezzata dalla 8.4. «Si spezzò quando una città fu dimenticata»: torna intero quando finisci l'Atto II. Sulla Corona del menu da lì in poi si vede intero e porta alla Storia; l'Album e il Cuore della Corona contano sei (il Cuore si apre con tutte e sei).
- **La settima.** Di una settima luce, senza colore, il gioco parla solo nelle leggende: nel Canto dei Re, su una pietra antica di Eldora, in una risposta di Vael e in un bagliore dentro il Cuore della Corona. Non compare da nessun'altra parte.
- **Chi aveva giocato il vecchio Atto II** comincia questo da capo (lo dice un annuncio); il titolo «Portatore dell'Alba» resta.
- **In più:** nelle domande ai personaggi, in inglese, le risposte tra « » si traducevano solo a metà (la prima e l'ultima frase restavano in italiano); ora si traducono per intero, anche nelle domande di prima, e così le frasi che i personaggi dicono quando ti avvicini.
- **Per chi sviluppa.** I testi dell'Atto II stanno accanto al loro inglese in `src/storia/8zzzzs_atto2.js` (`T88(italiano, inglese)`), registrati da `src/lingua/9c_en_atto2.js`. La scheda del pannello sviluppatore «☠ Minaccia e Atto II» ha i passi nuovi, i Custodi, le pietre, i dungeon e i filmati; la scheda Boss ha i quattro boss nuovi. La prova automatica (`tools/prova.js`) gioca il nuovo Atto II dall'inizio alla fine, fasi dei Custodi comprese, e controlla che ogni testo abbia il suo inglese.

## 8.7.2 — I cancelli, sistemati: niente più dentro le mura, ante che si aprono intere (13 novembre 2026)

- **I cancelli non entrano più nelle mura.** I due pali di ogni cancello stavano a cavallo tra due caselle, mezzi dentro le torrette delle mura; sopra il varco le mura disegnavano un architrave di pietra pieno e le ante ci passavano attraverso; le decorazioni dei quartieri (le siepi del Quartiere Nobile, i covoni dei Campi, le fioriere di Thalassa, la cenere del Borgo delle Ceneri) stavano sulla linea delle mura, dentro i blocchi del muro. Ora ogni cancello è fatto sulle caselle: il varco è di caselle intere e i due pilastri stanno ciascuno al centro della casella di muro accanto al varco (in città, al posto delle torrette). Le mura non disegnano più niente nelle caselle dei pilastri né sopra il varco: l'architrave è quello del cancello.
- **I pilastri.** Prendono il colore delle mura della zona (o del cancello, dove le mura sono alberi o siepi), sono larghi una casella lungo il muro e un po' più spessi del muro, e in cima hanno la cimasa del cancello del quartiere (oro per i nobili, paglia per i Campi, carbone e braci per il Borgo delle Ceneri…).
- **Le ante girano sui cardini.** Prima ogni asse era un blocco dritto spostato lungo un arco: a metà l'anta si spezzava in una scala di assi staccate e, aperta, diventava un pettine di assi messe di traverso. Ora il cardine è sul fianco interno del pilastro e l'anta è divisa in tanti pezzi piccoli che seguono la sua inclinazione: a metà resta un'anta intera, e aperta è un'anta sottile appoggiata al pilastro, a 90 gradi. Assi, sbarre, traverse e bandelle di ferro restano al loro posto sull'anta mentre gira. Nella vista classica l'anta che si apre verso il fondo si disegna dietro i pilastri e quella che viene verso di te davanti: non si vede più passare sopra il pilastro.
- **Le decorazioni davanti al pilastro.** Siepi, covoni, fioriere e cenere stanno ora davanti al pilastro, dalla parte del quartiere, in una casella libera che diventa un ostacolo (l'eroe non attraversa più un covone); dove quella casella non è libera (un lampione, una casa, una persona) non ci sono.
- **Dappertutto.** I sette cancelli di Aldoria, quelli per tornare in città dal Quartiere Nobile, dai Campi, dal Borgo delle Ceneri, dal Porto, dalla Foresta, dal Deserto e dai Picchi, Thalassa e la Giungla di Smeraldo. Le catene e il lucchetto del cancello sbarrato restano tra i pilastri, dalla parte del quartiere.
- **Voxelia Studio.** Il cancello che metti si adatta al passaggio in cui lo metti: il varco è la sua casella più quelle libere accanto (al massimo una per parte, quindi largo 1, 2 o 3 caselle) e i pilastri vanno nelle caselle subito fuori, al posto del muro. Non entra più nei muri accanto, come facevano i cancelli larghi sempre tre caselle.
- **Per chi sviluppa.** `gateGeo()` dà i pilastri, il varco e le caselle delle decorazioni di un cancello; `gateFit()` li prepara una volta per zona (quando si carica). La prova automatica (`tools/prova.js`) ha un passo nuovo: in ogni zona, a cinque aperture, nessun pezzo di un cancello deve finire dentro un muro, una casa o un oggetto, le ante non entrano mai nei pilastri e la casella davanti al varco resta raggiungibile.

## 8.7.1 — Manutenzione: lingua della pagina, date e numeri in inglese (12 novembre 2026)

- **La pagina dice in che lingua è.** Si dichiarava sempre in italiano, anche in inglese: i lettori di schermo leggevano il testo inglese con la voce italiana e il browser proponeva di «tradurre dall'italiano» una pagina già in inglese (e tradurla mescolerebbe i testi del gioco). Ora segue la lingua scelta nelle Impostazioni.
- **Date, ore e oro nel formato inglese.** In inglese le date restavano all'italiana, così «12/11/2026» sul pulsante Continua si leggeva 11 dicembre, e «43.210 oro» nell'avviso di sovrascrittura sembrava 43 monete. Ora in inglese seguono il formato del browser (11/12/2026, 43,210); in italiano non cambia niente. Vale per il menu, l'avviso di sovrascrittura, le foto, l'Album, la Corona, le case, le fazioni, Voxelia Studio e il pannello sviluppatore.

## 8.7 — Voxelia in inglese (12 novembre 2026)

- **L'inglese è la lingua di partenza.** Chi apre il gioco per la prima volta lo trova in inglese, e chi lo aveva in italiano lo trova in inglese una volta sola: si rimette in italiano da Impostazioni → Generale → Lingua, e da lì in poi resta come lo hai scelto.
- **La traduzione si fa a tappe.** Questa prima tappa traduce menu, impostazioni, interfaccia (zaino, missioni, diario, negozi, finestre, messaggi), Aldoria con i suoi personaggi e i loro dialoghi, la Modalità Storia con le missioni, i filmati, il vero finale e Thalassa, la Corona e l'Album. Tomorrow, Voxelia Studio, il combattimento, i compagni e le altre parti arrivano nelle prossime tappe: fino ad allora lì qualche testo resta in italiano.
- **Si traduce tutto quello che si vede**: i testi delle finestre e dei pulsanti, i suggerimenti che compaiono passando sopra le cose, i segnaposto dei campi, le scritte disegnate sulla mappa (i nomi sopra le teste, i cartelli), le finestre del browser e il titolo della scheda. Anche i testi che il gioco compone al volo («Hai sconfitto Lupo del Gelo!») si traducono per intero, nomi compresi.
- **Le novità nella lingua scelta.** In inglese la finestra «What's new» mostra il registro in inglese (CHANGELOG.md); in italiano il registro completo di sempre (ora in CHANGELOG.it.md).
- **La repository in inglese.** README.md, l'elenco delle versioni precedenti (releases/LEGGIMI.md) e il changelog sono in inglese; le copie in italiano sono README.it.md e CHANGELOG.it.md.
- **Per chi sviluppa.** Il gioco resta scritto in italiano: la cartella nuova `src/lingua/` contiene il motore delle lingue e le traduzioni, una voce per ogni testo italiano com'è nel codice, con {0}, {1}… al posto delle parti che cambiano. La logica del gioco non vede mai la traduzione.

## 8.6 — La Minaccia del Regno e la costellazione perduta (12 novembre 2026)

La Modalità Storia diventa più impegnativa andando avanti, e dopo il vero finale c'è un capitolo nuovo.

- **☠ La Minaccia del Regno.** Un livello da 0 (Quieta) a 10 (Il Crepuscolo), sotto l'orologio: toccandolo si legge che cosa fa ogni livello. Sale con la **storia** (frammenti, Malakar, il vero finale, le stelle dell'Atto II) e con i **giorni** passati con il tuo eroe (24 minuti veri = un giorno, fino a +4). Vale nei dungeon e nelle zone aperte della Storia, non in città, negli interni, in Tomorrow, nelle battaglie e nell'arena. A difficoltà Facile sale più piano. Quando sale di livello un annuncio dice che cosa cambia.
- **I nemici imparano mosse nuove**, sempre annunciate (si schivano con la capriola):
  - dal livello 1 i guerrieri si mettono **in guardia** (scudo azzurro sopra la testa: parano quasi tutto, ma due colpi rompono la guardia e restano storditi con la corazza spezzata); arcieri e maghi **indietreggiano** se ti avvicini (mentre si spostano non tirano);
  - dal 2 le bestie agili **schivano** di lato una parte dei colpi;
  - dal 3 le **cariche** (una fila di cerchi rossi, poi lo scatto) e i **colpi pesanti** dei nemici grossi (un cerchio rosso davanti a loro);
  - dal 4 attaccano più spesso; dal 5 arcieri e maghi tirano **a ventaglio**; dal 6 la guardia regge tre colpi; dal 7 la **furia del branco** (quando un nemico cade, quelli vicini si infuriano per cinque secondi);
  - a ogni livello i nemici hanno il 2% di vita e l'1,5% di attacco in più.
- **I Campioni hanno poteri**, scritti sopra «★ Campione» (anche nella vista 3D) e nel nome: **Scudo** (una barriera azzurra da rompere prima, si ricarica una volta), **Veloce**, **Vampiro** (vicino a lui perdi vita e lui la recupera), **Esplosivo** (quando cade, scappa dal cerchio rosso), **Evocatore** (a metà vita chiama due rinforzi). Uno dal livello 1, due dal 5, tre dal 9; in cambio hanno un po' meno vita e attacco di un Campione semplice. Con la Minaccia ne escono un po' di più.
- **Boss più duri**: le tre fasi della 7.44 restano, e con la Minaccia si aggiungono la **Croce** (quattro file di cerchi intorno al boss, dal livello 3, dalla seconda fase), l'**Anello** (cerchi tutto intorno a te con un solo varco, dal 5, in terza fase) e l'**Ultimo Respiro** (dall'8: quasi sconfitto, il boss è immune un attimo e poi scatena Croce ed esplosione insieme).
- **🌙 Le notti pericolose.** Dal livello 2, di notte, nelle zone aperte (foresta, deserto, picchi, giungla, valle) dal buio arrivano altre creature, una o due alla volta, sempre più spesso.
- **⚔ Le invasioni.** Dal livello 3, ogni due giorni di gioco i predoni attaccano un quartiere di Aldoria (Porto, Campi dell'Est o Quartiere Nobile). Sotto l'orologio si vede dove e quanto tempo resta (6 ore di gioco). Nel quartiere arrivano tre ondate, l'ultima con il Capitano dei predoni (un Campione con i poteri). Respinti: oro, esperienza e un oggetto raro. Se il tempo finisce il quartiere viene saccheggiato e per un giorno i prezzi salgono del 10%.
- **✦ Atto II · La costellazione perduta**, dopo il vero finale. Le notti si allungano e in cielo si spengono tre stelle: sulle carte manca la Lanterna, la costellazione dove Aldric il Primo chiuse **Morvath, l'Ultimo Custode**. Re Malakar → l'Astronomo Tolomeo → Stella sulla cupola dell'Osservatorio, che apre il **Portale delle Stelle** verso la **Valle del Crepuscolo**, una zona nuova con alberi morti, cristalli di stella e menhir con le rune. Lì tre dungeon nuovi riaccendono le tre stelle (si vedono tornare a brillare sulle lanterne della Valle):
  - **Il Pozzo delle Stelle Spente** (livello 18) e **Vespero, la Stella Caduta**;
  - **La Forgia dell'Eclissi** (livello 21) e **il Colosso dell'Eclissi**;
  - **Il Giardino della Luna Capovolta** (livello 24) e **Selene, la Strega della Luna**;
  - con le tre stelle si apre **La Rocca di Morvath** (livello 24): a metà vita Morvath fa l'**Eclissi** (la stanza si fa buia e arrivano le ombre).
  Undici creature nuove, quattro boss con il loro oggetto unico, tre filmati. Alla fine: 15000 oro, la Lama del Portatore dell'Alba, lo Scudo della Lanterna, il titolo **«Portatore dell'Alba»**, e la Minaccia del Regno scende di un livello e mezzo. Il capitolo si segue nell'elenco delle missioni, con il «!» sopra chi devi cercare, e nella Cronaca.
- **Pannello sviluppatore**: la scheda **☠ Minaccia e Atto II** (forzare la Minaccia, aggiungere giorni, far comparire un nemico per ruolo o un Campione con i poteri, notte subito, cominciare/vincere/perdere un'invasione, ogni passo dell'Atto II, i dungeon nuovi, i filmati); i quattro boss nuovi anche nella scheda 👑 Boss.
- **Prove**: `tools/prova.js` prova la Minaccia (mosse, Campioni, boss, notti, invasioni) e l'Atto II dall'inizio alla fine. `tools/bilancia.js` gioca anche i dungeon nuovi, e con `MINACCIA=5` gioca con la Minaccia fissata: i numeri sono stati usati per bilanciare mosse, poteri e creature.

## 8.5 — Il pannello sviluppatore prova tutto (10 novembre 2026)

Primo passo dell'aggiornamento della Modalità Storia: gli strumenti per costruirla e provarla. Il pannello sviluppatore (🛠 nel menu, F9 in gioco) ha sei schede nuove.

- **📜 Storia e missioni.** Tutte le 130 missioni secondarie in un elenco: ognuna si può accettare, completare o azzerare, anche tutte insieme. Sotto, le variabili della storia (fase, vero finale, capitoli segreti, luoghi aperti) si leggono e si cambiano una per una.
- **🧪 Trucchi.**
  - Combattimento: invincibile, un colpo e via, stamina infinita, abilità senza attesa, nemici che non ti vedono.
  - Equipaggiamento leggendario completo e tutte le abilità con un pulsante.
  - Movimento: attraversare i muri con WASD, teletrasporto con Alt+clic sulla mappa.
  - Tempo: velocità da ×0,25 a ×8, pausa e avanzamento di un fotogramma alla volta.
- **🌦 Mondo.** Ora del giorno e salto di giorni; meteo e stagione a scelta (in Tomorrow); qualunque pannello del gioco da aprire; tutti gli 89 brani da ascoltare.
- **🔍 Debug.**
  - Sopra il gioco: la griglia delle collisioni (verde libero, rosso chiuso, blu acqua), il raggio di vista e di attacco dei nemici, i percorsi, nome e vita di ogni cosa.
  - Un riquadro con zona, posizione, casella, conteggi, fotogrammi al secondo ed errori.
  - L'elenco di tutto quello che c'è nella zona, con ricerca: vai, elimina, guarda tutti i campi e cambiane uno.
- **⌨ Console.** Una riga per eseguire codice con tutto il gioco a portata di mano, e l'elenco degli errori e degli avvisi raccolti da quando hai aperto la pagina, da copiare.
- **💾 Stati e prove.**
  - **Stati**: una fotografia della partita (eroe, zaino, missioni, storia, zona e posizione), fino a otto. Ricaricandola parte una partita di prova che non tocca i salvataggi veri.
  - **Salvataggi veri**: si esportano in un file e si importano, per passare a un altro una partita con un difetto.
  - **Prova questa zona**: controlla che passaggi, personaggi e nemici siano raggiungibili e che non ci siano errori.
  - **Prova tutte le zone**: carica una dopo l'altra tutte le 139 zone del gioco, le fa girare e le disegna, e alla fine elenca quelle da guardare. Ci mette una decina di secondi.
- La prova automatica (`tools/prova.js`) ora apre tutte le schede del pannello e fa girare la prova di tutte le zone, anche su GitHub.
- Vale tutto quello che valeva: le partite di prova non si salvano, sul server serve la password admin e ogni pulsante finisce nel registro.

## 8.4 — Storia e Tomorrow al centro (10 novembre 2026)

- **Aldoria 3026 non c'è più.** La città del futuro, la Cronoporta e lo spazio (la nave, la mappa galattica, i pianeti) sono stati tolti, per concentrare il gioco sulla Modalità Storia e su Tomorrow.
  - Sulla Corona lo Zaffiro torna **spezzato**, e la sua gemma non si apre.
  - I salvataggi del 3026 non vengono cancellati dal browser, ma non si possono più aprire.
  - Il gioco è più leggero: circa 140 KB di codice in meno.
- **Le schegge della Corona sono cinque**, e due stanno nella Storia:
  - **Rubino**: sconfiggi il Re Lich;
  - **Diamante**: arriva al vero finale della Storia e chiudi l'Occhio (prima era nella Cronoporta);
  - **Smeraldo**: vinci un dungeon di Tomorrow di livello 20 o più;
  - **Ametista** e **Topazio**: come prima, nel Parco giochi e nei Mondi della community.

  Chi aveva già la scheggia di Zaffiro la conserva nel salvataggio, ma non conta più. Chi ha già visto il vero finale riceve subito il Diamante.
- **Il Cuore della Corona** si apre con le cinque schegge e ha cinque pilastri. Al posto dell'ondata degli androidi c'è **l'Oltremare**, con i guerrieri, le serpi e le sacerdotesse di Thalassa. L'Eco della Corona evoca spettri invece di droni.
- **L'Album della Corona** mostra solo Storia, Tomorrow, Studio e mondi.
- Tomorrow si apre come prima, sconfiggendo il Re Lich.
- La prova automatica controlla che la gemma spezzata non porti da nessuna parte, e la prova in rete usa due giocatori nella Storia.

## 8.3.2 — Manutenzione: i falò non chiudono più i passaggi (10 novembre 2026)

- **I falò dei dungeon non tagliano più fuori un pezzo del piano.** Il fuoco e i due ceppi stanno in diagonale e non si attraversano: messi in un passaggio stretto facevano da muro. Nel ciclo attuale, al primo piano della Piramide restavano chiuse 73 caselle con due nemici dentro; succedeva anche alla Fucina, all'Abisso, alla Cittadella, al Tempio di Giada e nelle grotte segrete degli scavi, dove a volte restavano murati i forzieri. Se un falò lascerebbe una parte del piano irraggiungibile, ora non si accende: gli altri restano dove erano.

## 8.3.1 — Manutenzione: i Campioni di Tomorrow e la riga dei prezzi (6 novembre 2026)

- **Tomorrow: i Campioni tornano quelli di prima.** L'aumento dei Campioni con il livello della 8.3 era pensato per la Storia, ma valeva anche in Tomorrow: a livello 30 un nemico su sette era un Campione (prima uno su venticinque), in aggiunta ai nemici di Tomorrow che già crescono con l'eroe. Ora, come il livello dei nemici e i prezzi della 8.3, vale solo nella Storia.
- **La riga dei prezzi nei negozi fa il conto giusto.** A livello 1 diceva «i prezzi sono più alti dell'1% rispetto a un eroe all'inizio», cioè rispetto a te stesso; ai livelli alti contava un paio di punti in più (a livello 30 il 104% invece del 102%). Ora il confronto è davvero con un eroe all'inizio: la riga compare solo quando i prezzi sono saliti. I prezzi non cambiano.

## 8.3 — La difficoltà che cresce con te (5 novembre 2026)

- **I nemici della Storia seguono due livelli**: quello del dungeon o della zona, e il tuo.
  - Ogni dungeon chiede di essere un po' più forti: i nemici partono 2 livelli sopra il dungeon. Quando entri, un avviso dice il livello dei nemici e quello consigliato. Se sei sotto, l'avviso è rosso.
  - Se sei più in alto, i nemici recuperano il 60% della distanza. A livello 30 i goblin della Tana sono di livello 20: più facili di te, ma non più innocui.
  - Vale per i dungeon e le zone aperte. Città, interni, Tomorrow e Aldoria 3026 non cambiano.
  - Oro e oggetti dei nemici seguono il loro livello, quindi chi rischia guadagna di più.
- **Più Campioni ai livelli alti**: la probabilità sale con il tuo livello, fino al +12%. Il limite per piano è 2, più 1 ogni 10 livelli (e 1 in più sul piano del boss).
- **Il mercato segue il livello**: nella Storia i prezzi dei negozi salgono di un altro 2% a livello dal livello 5. A livello 30 si paga circa il doppio di un eroe all'inizio: una pozione costa 62 monete invece di 31. In cima ai negozi c'è scritto di quanto sono saliti.
- **Cripta e Fucina**: quello che la 8.1 aveva alleggerito torna a metà strada. Il Tempio di Giada resta come nella 8.1, perché con i nemici due livelli più su era di nuovo il posto più duro del gioco.
- **Aldoria 3026, nello spazio: le missioni non si chiudono più da sole.** È lo stesso problema corretto nella 7.57.1 per la città: i nemici di una missione non si salvano. Lasciando un pianeta a metà di «distruggi la guarnigione» o di uno scontro con un boss, al ritorno il passo risultava già fatto. Ora i nemici tornano al loro posto ogni volta che arrivi, anche dopo «Continua».
- **«Continua» riparte da dove eri**, sulla nave o sul pianeta. Prima ripartiva sempre dalla città, perché il salvataggio fatto all'avvio cancellava il posto.
- **Le prove del robot**:
  - all'altezza del livello consigliato ogni nemico costa tra l'11% e il 40% della vita;
  - con 12 livelli in più costa tra il 5% e il 24%.

## 8.2 — Aldoria 3026: oltre il cielo (5 novembre 2026)

Quando finisci le missioni della città, allo spazioporto di Aldoria 3026 ti aspetta la **Stella di Aldric**, la prima nave a salto. Ispirazione: Mass Effect.

- **La nave.** Si sale dalla banchina dello spazioporto, dove la nave è posata e si vede da lontano. Dentro ci sono:
  - la plancia, con il tavolo olografico della mappa galattica, la pilota Vera Kade e IRIS, l'intelligenza della nave;
  - l'ingegneria, con il nucleo del motore e la console dei potenziamenti;
  - l'armeria e l'infermeria, dove ci si cura gratis;
  - gli alloggi;
  - il portello, da cui si scende sul pianeta intorno a cui sei in orbita.
- **La mappa galattica**, a tutto schermo. Ha cinque sistemi: il Sole di Aldoria, la Nebulosa di Vesper, l'Ammasso Kharon, il Velo di Lumen e l'Abisso Esterno.
  - Ogni salto costa una cella di carburante. Al Sole di Aldoria carburante e sonde si riempiono gratis.
  - Dentro un sistema i pianeti girano sulle loro orbite: toccane uno per vederlo, scansionarlo o atterrare.
- **Le sonde**, come in Mass Effect 2. Muovi il mirino sul pianeta: le barre in basso mostrano quanto Iridio, Palladio, Platino ed Etere ci sono sotto. Tocca per lanciare una sonda. Ogni pianeta ha i suoi giacimenti nascosti, che si esauriscono.
- **Otto pianeti dove atterrare**, ognuno con il suo cielo e i suoi colori:
  - Selene, la luna delle miniere;
  - Ardea, il deserto rosso;
  - Brina, il mondo di ghiaccio;
  - Kharon Prime, il pianeta-fabbrica;
  - Ferro-7, l'asteroide;
  - Brace, la lava;
  - Lumen, la giungla di funghi luminosi;
  - l'Ultima Soglia, le rovine dei Costruttori.

  Su ogni pianeta ci sono la navetta per tornare a bordo, un rover a sei ruote da guidare, cristalli di minerali da raccogliere, rovine, accampamenti, Sintetici e fauna aliena. La fauna sono chimere di creature del gioco, con un nome nuovo.
- **La rotta dei Costruttori**, sei missioni. Elara ti dà le chiavi della nave. Poi:
  - il Faro di Ardea e il suo Guardiano;
  - il mondo-macchina di Kharon, dove liberi Ferro, un Sintetico ribelle;
  - il popolo dei Lumari e il Divoratore;
  - la Corazza di Kharon e la Barriera, senza cui la nave non regge le tempeste dell'Abisso;
  - l'Ultima Soglia contro l'Araldo dei Costruttori, dove si scopre chi ha forgiato la Corona.

  Ferro e Thal'en dei Lumari salgono a bordo. Quello che dice l'equipaggio cambia con la storia.
- **Sei potenziamenti**, da costruire con i minerali:
  - Serbatoio maggiorato;
  - Scanner a lungo raggio;
  - Barriera personale (+25 allo scudo);
  - Acceleratore (+15% ai danni delle armi del 3026);
  - Corazza di Kharon;
  - Barriera della nave.
- Se cadi su un pianeta, IRIS ti riporta in infermeria. La partita riprende dove l'avevi lasciata: sulla nave o sul pianeta.
- **In rete** chi ha lo stesso codice stanza si ritrova sulla stessa nave e sugli stessi pianeti, anche in rover.
- **I veicoli del 3026 ridisegnati.** Prima erano piccoli e bassi, e dall'alto sembravano lastre. Ora sono grandi il 30% in più e alti il doppio, con:
  - la cabina a vetri, i montanti e il tetto;
  - il muso, i fari bianchi e le luci rosse;
  - i levitatori agli angoli;
  - un dettaglio per ogni modello: l'alettone della Saetta, il cassone del Cargo, la scritta TAXI, la croce della Medi-navetta, le strisce blu della Volante.
- La prova automatica ora gioca anche lo spazio: la nave, un salto, un atterraggio, il rover e una sonda.

## 8.1 — Ordine, prove e bilanciamento (5 novembre 2026)

- **Il bilanciamento.** Un robot ha giocato da solo ogni dungeon e ha misurato quanta vita costa ogni nemico. Dove i numeri erano fuori scala, ora sono in linea:
  - **Campioni**: al massimo 2 per piano, 3 sul piano del boss. Prima uscivano a caso, e nelle Caverne di Cristallo potevano essere 5 al primo piano.
  - **Chimere dei dungeon**: non possono più essere anche Campioni. Insieme davano nemici con il triplo della vita.
  - **Cripta Dimenticata**: zombie e scheletri sono un po' più deboli. Era il secondo dungeon, ma i nemici avevano il doppio della forza di quelli della Tana dei Goblin.
  - **Fucina Infernale**: demoni, golem di magma, salamandre e fabbri demoni sono un po' più deboli. Prima erano più forti dei nemici dell'Abisso Sommerso, che è due livelli più su.
  - **Tempio di Giada**: Guerrieri, Serpi e Sacerdotesse sono più deboli. Prima il Tempio (livello 14) era il posto più duro del gioco, più della Cittadella del Lich (livello 15).
  - **Tomorrow**: i nemici crescevano più piano dell'eroe e ai livelli alti non facevano quasi danno. Dal livello 8 vita e attacco crescono del 3% in più per livello, quindi al livello 30 sono circa 1,7 volte quelli di prima.
  - **Il Cuore della Corona**: 19 nemici in cinque ondate invece di 25. I nemici sono di 8 livelli sotto il tuo, e fra un'ondata e l'altra recuperi metà della vita (prima il 40%). Il robot del bilanciamento, che non schiva, adesso arriva fino all'Eco della Corona.
- **La prova automatica, più grande.** `node tools/prova.js` non si limita più a giocare un po' ogni modalità:
  - salva in Storia, Tomorrow e Aldoria 3026, ricarica la pagina e controlla che monete, livello e pozioni tornino com'erano;
  - avvia il server con due giocatori e controlla che si vedano.

  Gira da sola su GitHub a ogni modifica, insieme alla verifica.
- **Il robot del bilanciamento**: `node tools/bilancia.js` rifà le misure, con «storia» o «tomorrow» per una sola modalità.
- **I sorgenti in ordine.** Le parti del gioco ora stanno in cartelle (`src/base`, `src/storia`, `src/combattimento`, `src/tomorrow`, `src/aldoria3026`, `src/corona`, `src/studio`, `src/grafica`, `src/sistemi`). Il gioco costruito è identico a prima, byte per byte.

## 8.0 — La Corona Riunita (5 novembre 2026)

- **Sei frammenti, uno per modalità.** Ogni gemma della Corona ora si conquista finendo la sua avventura:
  - **Rubino**, Storia: sconfiggi il Re Lich;
  - **Smeraldo**, Tomorrow: batti il boss di un dungeon di livello 20 o più;
  - **Zaffiro**, Aldoria 3026: sconfiggi il Corvo;
  - **Ametista**, il Parco: finisci un'avventura dell'editor;
  - **Topazio**, i Mondi: finisci un mondo che hai giocato;
  - **Diamante**, la Cronoporta: arriva alla fine del viaggio nel tempo.
  
  Chi aveva già finito queste avventure si trova i frammenti già assegnati.
- **Il Cuore della Corona.** Con tutti e sei i frammenti si apre l'arena finale: una piattaforma circolare sospesa, con le sei gemme sui piedistalli.
  - Si combatte con l'eroe della Storia contro cinque ondate: il passato, le epoche, il futuro, le chimere di Tomorrow e poi tutti insieme.
  - Fra un'ondata e l'altra recuperi il 40% della vita e una pozione. Se cadi torni in città e puoi riprovare dall'Album.
  - Alla fine arriva **l'Eco della Corona**, una chimera del Re Lich e del Drago di Brina.
  - Chi vince riceve 20.000 monete e l'elmo **Corona Riunita**.
- **L'Album della Corona.** Un nuovo pulsante nel menu apre l'album, con i frammenti presi (e quando), quelli mancanti con cosa serve per averli, e l'ingresso al Cuore.
- Nella Corona del menu ogni gemma mostra se il suo frammento è già tuo.
- **Prova automatica**: `node tools/prova.js` gioca qualche secondo di ogni modalità e si ferma se il gioco dà un errore.
## 7.57.1 — Manutenzione: le missioni di Aldoria 3026 non si chiudono da sole (5 novembre 2026)

- **Aldoria 3026: «Continua» a metà missione non regala più la missione.** I nemici e l'auto del corriere di una missione non vengono salvati: riaprendo la partita durante «I Corvi di Neon», «Il nucleo», «Il corriere», «Assalto alla Banca Corona» o «Il Corvo», il passo da combattere risultava già fatto e la missione si chiudeva da sola, con crediti ed esperienza, senza combattere (anche lo scontro con Max «il Corvo»). Ora, quando continui, i Corvi, il Corvo o la Saetta del corriere tornano al loro posto e la missione riprende da dove eri. Se il passo aveva un tempo limite, resta il tempo che avevi.

## 7.57 — Aldoria 3026, la Cronoporta e le modalità che si sbloccano (5 novembre 2026)

- **Aldoria 2026 diventa Aldoria 3026: la città fra mille anni.**
  - La città: torri di vetro con le fasce al neon che salgono fino al tetto, abitazioni a capsula con la cupola luminosa, viali scuri con le corsie azzurre e i bordi magenta. Ci sono piloni al neon al posto dei lampioni, semafori olografici, cartelloni olografici, alberi bioluminescenti, colonnine di ricarica, l'ologramma di Re Aldric in piazza e droni che volano sopra le strade. Il porto è uno spazioporto.
  - **Veicoli a levitazione**: scivolano a un metro da terra, con l'ombra sotto e i levitatori che brillano. Nove modelli: Navetta, Saetta, Corazzata, Cargo, Aerotaxi, Rover, Volante-drone, Medi-navetta e la nuova **Moto jet**, la più veloce.
  - **Armi laser**: pistola laser, raffica ionica, disgregatore a impulsi e fucile al plasma, con i raggi colorati. C'è anche lo **scudo energetico**: assorbe i colpi e si ricarica da solo dopo quattro secondi di calma. Nell'HUD si vede la sua carica.
  - **Robot e androidi**: un passante su tre è un androide. La polizia schiera agenti androidi e, da 4 stelle, i mech. I Corvi di Neon hanno droni da combattimento e cyborg. Tommaso del Bar è diventato Tommaso-7, un androide barista.
  - I soldi sono **crediti** (₡). Anche negozi e oggetti sono del 3026: Armeria Fotonica, Levitatori Aldric, Moda 3026 (visori, cappucci a led, giacche riflettenti), le nanocure dell'ospedale, la tua capsula.
  - **La storia è riscritta per il 3026**: la Corona è diventata la Rete Corona che alimenta la città, i Corvi di Neon rubano i nuclei di Zaffiro e Max «il Corvo» è mezzo uomo e mezzo macchina. Le missioni sono **nove**: l'ultima, con la nuova **Professoressa Elara**, accende la Cronoporta.
- **La Cronoporta: Voxelia Dimension torna, dentro Aldoria 3026.** Dal Laboratorio Cronos (in centro, con l'anello di luce che gira sul tetto) si viaggia nel tempo nelle quattro epoche della Dimension: Far West, Londra vittoriana, Rivoluzione e Grande Guerra, con le loro missioni, le scelte e i finali. Dalla console della cabina «⏎ Torna nel 3026», e alla fine del viaggio si torna da soli in città.
- **Le modalità si sbloccano una dopo l'altra.**
  - **Tomorrow** si apre quando sconfiggi il Re Lich nella Storia.
  - **Aldoria 3026** si apre quando in Tomorrow fondi il tuo borgo e arrivi al livello 15.
  - In partita un annuncio dice cosa si è aperto. Nel menu della Corona le gemme chiuse spiegano cosa serve.
  - Chi aveva già una partita in Tomorrow o in Aldoria la tiene aperta.
- **Dentro anche le correzioni della 7.54.1 e della 7.54.2**, che valgono pure per le cose nuove: la schermata di Aldoria 3026 nel menu sta nella finestra come le altre, e le scritte del gioco non coprono il riquadro in alto di Aldoria 3026.

## 7.56 — Aldoria 2026: la città moderna nello Zaffiro (5 novembre 2026)

Lo Zaffiro della Corona si è riacceso, intero. Dentro c'è **Aldoria mille anni dopo**: una metropoli del 2026, con un eroe nuovo e un salvataggio tutto suo.

- **La città.** 36 isolati su una griglia di viali, ognuno con il suo quartiere:
  - i grattacieli di vetro del centro, con le finestre accese;
  - le villette con il giardino e la zona industriale con i magazzini;
  - il porto con i container e le gru;
  - la spiaggia con le palme, gli ombrelloni e la torretta del bagnino;
  - il parco con il lago;
  - la piazza con la statua di Re Aldric.

  Per le strade ci sono strisce pedonali, semafori che cambiano colore, lampioni che di notte si accendono, panchine, alberi e cartelloni, e passanti che girano per i marciapiedi e parlano.
- **Le auto.** Il traffico gira per i viali: svolta agli incroci, si ferma davanti agli ostacoli e suona il clacson. Altre auto sono parcheggiate.
  - Ci si sale con **R** (o toccandole). Se c'è qualcuno al volante, scende di corsa.
  - Si guida con **WASD** o la levetta (l'auto gira verso la direzione premuta), **Spazio** per frenare, **R** per scendere.
  - Otto modelli: berlina, sportiva, SUV, furgone, taxi, pick-up, volante della polizia, ambulanza.
  - Le auto si ammaccano, fumano e, se si insiste, prendono fuoco ed esplodono.
- **Le armi da fuoco.** Pistola, mitraglietta, fucile a pompa e fucile d'assalto, in mano all'eroe.
  - Si spara **cliccando su un nemico** (l'eroe si ferma alla sua gittata) o con **Spazio/X** verso il nemico più vicino davanti a te. I proiettili si fermano sui muri.
  - Anche il bottino è del 2026: pistole e mitra, berretti, giacche di pelle, giubbotti antiproiettile.
- **La polizia.** Le stelle del ricercato salgono fino a 5 se investi i passanti, spari alla gente, rubi una volante o colpisci gli agenti.
  - Più stelle vuol dire più agenti che arrivano a cercarti, e da 4 stelle le squadre speciali.
  - Se per un po' nessuno ti vede, le stelle scendono. Alla Stazione di polizia si paga la multa.
- **Soldi e negozi.**
  - Armeria Ferro & Piombo.
  - Motori Aldric: le auto comprate si chiamano con il telefono (📱 o tasto **T**).
  - Moda 2026: vestiti e cambio di look.
  - Officina di Nino: riparazioni.
  - Ospedale San Lia, dove ti risvegli se cadi e perdi il 10% dei soldi.
  - Il tuo appartamento, dove si riposa e si salva.
  - Bar del Drago, l'edicola e la gelateria.
  - I Corvi lasciano dollari.
- **La storia.** Otto missioni con i discendenti dei personaggi di Aldoria (Tommaso del Bar, Nino il meccanico, la Dottoressa Lia, il Commissario Marcus) contro la banda dei Corvi, che cerca le schegge dello Zaffiro:
  1. l'arrivo;
  2. la prima auto;
  3. il porto;
  4. una corsa a tempo con le medicine;
  5. il magazzino;
  6. l'inseguimento del corriere;
  7. la rapina alla Banca Corona;
  8. lo scontro finale con **Max «il Corvo» Malakar**.

  Il prossimo obiettivo ha una colonna di luce. Chi ha una missione per te ha il segno giallo sopra la testa.
- **Con gli amici.** Con lo stesso codice stanza si gira nella stessa città e si vedono gli altri, anche quando guidano.

## 7.55 — Il Serraglio, gli elementi, le chimere e i dungeon come un'altra dimensione; lo Zaffiro si è spezzato (5 novembre 2026)

- **Il Serraglio di Aldoria, la casa dei compagni.** È un edificio nuovo vicino al lungomare a est, accanto al recinto dei cavalli. Dentro c'è la **Domatrice Selene** con cinque postazioni:
  - **💪 Potenzia**: Forza, Vita (10 gradini ciascuna) e Rapidità (5). Ogni gradino costa oro ed Essenze dell'elemento del compagno.
  - **🎨 Modifica**: il nome, l'elemento (con il suo livello, fino a V) e la taglia, da Piccolo a Enorme.
  - **🧬 Muta forma** (all'Altare della Mutazione): il compagno prende l'aspetto di un'altra specie del tuo bestiario, oppure diventa una **chimera**: tiene il suo corpo e prende la testa (e le ali, se le ha) di un'altra specie. Forza, mossa e livello restano i suoi, e si torna indietro gratis.
  - **🏡 Pensione** (i recinti): ci lasci fino a 30 compagni in attesa, fuori dalla stalla. Mentre aspettano guariscono e si allenano da soli, piano piano, mai oltre il tuo livello + 2. Li vedi girare nei recinti.
  - **🥚 Uova chimera** (il nido): un uovo misterioso da cui nasce, in un minuto e mezzo, un compagno che non esiste in natura, con il corpo di una specie, la testa di un'altra e un elemento suo.

  In Tomorrow le stesse cose si fanno dall'Allevamento del borgo.
- **Gli elementi.** Ci sono nove elementi, gli stessi già presenti nel gioco: 🔥 fuoco, ❄ ghiaccio, ⚡ fulmine, 💧 acqua, ☠ veleno, 🪨 terra, 💨 vento, 🌑 ombra, ✨ luce.
  - **Ogni mostro ha il suo elemento**, dal nome (Golem di Magma è fuoco, Medusa è acqua…) o dal dungeon.
  - Gli elementi si battono a vicenda: fuoco > ghiaccio > vento > terra > fulmine > acqua > fuoco. Il veleno batte l'acqua, luce e ombra si battono l'una con l'altra. Contro un elemento debole si fa il 30% in più, contro lo stesso il 30% in meno.
  - **Le armi** possono avere un elemento, dal livello I al V. Le rare in su a volte ci nascono già; alla Fucina di Borin si infondono con le Essenze. Una parte dei colpi (dal 24% al 48%) fa scattare l'effetto:
    - il fuoco brucia;
    - il ghiaccio rallenta e dal III congela;
    - il fulmine salta sui nemici vicini;
    - l'acqua bagna e spinge;
    - il veleno avvelena;
    - la terra stordisce;
    - il vento respinge e fa colpire più in fretta;
    - l'ombra ruba vita;
    - la luce cura te e il compagno e brucia l'ombra.
  - Gli elementi si combinano: bagnato + fulmine fa una scossa doppia, gelato + fuoco fa vapore.
  - **I compagni** hanno l'elemento della loro specie (si cambia al Serraglio) e i loro colpi fanno scattare lo stesso effetto.
  - Sopra i mostri girano i cubetti degli stati (bruciato, avvelenato, rallentato, bagnato, stordito). Intorno all'arma elementale volano le scintille del suo colore.
  - **Le Essenze elementali** le lasciano i mostri, ognuno quelle del suo elemento (i boss ne lasciano tante).
- **Le chimere: armi, armature e compagni nuovi, mescolando i pezzi di quelli che ci sono già.**
  - **Armi**: la testa di un'arma sull'impugnatura di un'altra, per esempio un'ascia-lancia o un martello-pugnale. Combattono come la loro testa.
  - **Armature**: un elmo con le punte di una corona, una corazza con gli spallacci di un'altra, uno scudo con le decorazioni di un altro, con un secondo colore.
  - Nascono a volte come bottino (circa una su undici tra le rare in su). Alla Fucina di Borin c'è anche la **Fusione**: due oggetti dello stesso tipo diventano uno nuovo, con la rarità più alta, un po' più di forza e l'elemento.
  - In rete chi ti vede vede la tua arma vera. Nell'icona c'è il segno ✦.
  - **Compagni chimera**: oltre al Serraglio e alle uova, nei dungeon a volte si incontrano **mostri chimera**, più forti e con un alone viola. Se li domi, il compagno resta chimera.
- **I dungeon, ognuno un'altra dimensione.**
  - Le stanze hanno forme diverse secondo il dungeon: rotonde, sale a colonne, a croce, ottagoni, anelli sospesi su una fossa di lava, acqua o vuoto con due ponti.
  - Ogni stanza ha un compito, arredato come il suo bioma:
    - **Tana dei Goblin**: l'accampamento, la fungaia, il deposito, la tana dei ratti, la vecchia miniera.
    - **Cripta**: l'ossario, la cappella, i sarcofagi, la biblioteca, le prigioni.
    - **Piramide**: la sala degli dei, il tesoro, i geroglifici, le trappole, la tomba del sacerdote.
    - **Caverne di Cristallo**: il giardino di cristallo, il lago gelato, il nido, le statue nel ghiaccio, le guglie.
    - **Fucina**: la fucina dei demoni, il fiume di magma, le catene, l'ossidiana, l'altare della fiamma.
    - **Abisso**: il corallo, il relitto, il santuario sommerso, le alghe, le perle.
    - **Cittadella**: la biblioteca che galleggia, l'osservatorio stellare, il ponte sul nulla, le rune, gli specchi.
    - **Tempio di Giada**: le statue, il giardino, l'altare, le vasche.
  - Il pavimento cambia da stanza a stanza: geroglifici, lastre spaccate, ghiaccio lucido, sabbia, basalto con le crepe di lava, un cielo di stelle, specchi.
  - Sopra le stanze galleggiano pezzi di un'altra dimensione: isole di roccia, schegge, rune che girano, piramidi rovesciate. Gli arredi che brillano fanno luce nel buio.
  - La stanza del boss è un santuario, con le colonne in cerchio, il varco dimensionale e le rune sul pavimento.
  - Entrando in una stanza speciale compare il suo nome. La mappa resta la stessa per tutti i giocatori della stanza.
- **Voxelia Dimension non c'è più.** Sulla Corona, al posto della sua gemma, resta lo **Zaffiro infranto**, in schegge: «in attesa» di quello che nascerà dai suoi frammenti. La modalità è tolta anche dal menu di riserva e dal pannello sviluppatore.
## 7.54.2 — Gli animali e i compagni non stanno più in mezzo (5 novembre 2026)

- **Gli animali da compagnia camminano dietro all'eroe.** Cane, gatto, volpe, coniglio, gufo, maialino, pinguino e draghetto seguivano l'eroe a un passo, spesso proprio davanti o addosso a lui. Ora gli stanno dietro, un po' di lato (dalla parte opposta del compagno domato), e si fermano lì.
- **Porte, oggetti e personaggi vengono prima dell'animale.** L'animale era sempre «la cosa più vicina» con cui interagire: R, il pulsante verde e il clic prendevano lui invece della porta, del forziere, dell'oggetto a terra o del personaggio, e non si riusciva più ad aprire, raccogliere o parlare. Ora scelgono prima tutto il resto: l'animale si accarezza quando lì vicino non c'è altro.
- **Il compagno domato non si clicca più per sbaglio.** Un clic su di lui fa camminare l'eroe dove hai cliccato, o colpisce il nemico che c'è lì (prima l'eroe gli andava incontro e basta).

## 7.54.1 — Il menu sta nella finestra, le scritte non coprono più le finestre, il cavallo guarda dove guardi tu (5 novembre 2026)

- **Niente più spazio vuoto sotto la difficoltà.** Nella Modalità Storia le carte della difficoltà riempiono tutto il pannello «Nuova partita», anche quando il pannello dell'eroe accanto è più alto (con i pulsanti per esportare e importare l'eroe lo era diventato).
- **Il menu si adatta alla finestra.** La schermata della Corona riempie sempre la finestra, né più né meno: il titolo in alto, i pulsanti in basso e la Corona nello spazio che resta, anche quando la finestra si allarga o si stringe. Le altre schermate (Storia, Tomorrow, Parco giochi…) si rimpiccioliscono quanto serve per starci intere, invece di scorrere su e giù oltre la pagina; scorrono solo quando servirebbe rimpicciolirle troppo, come sui telefoni in verticale.
- **Le scritte del gioco non coprono più il resto.** L'evento in corso («Un drago attacca…»), il cibo o l'elisir attivo («Torta di mele · 14:28»), la guerra tra fazioni, la maledizione e i contatori di miniera e insediamento stavano sopra a tutto: coprivano il riquadro dell'eroe, la schermata di fine battaglia e le finestre del gioco, e due insieme si accavallavano. Ora stanno sotto le finestre e si mettono da sole nel primo posto libero: il cibo sotto il riquadro dell'eroe (che cambia altezza con stamina, notte e giocatori), le altre una sotto l'altra al centro, sotto il nome della zona e i riquadri della battaglia.
- **Anche gli avvisi passeggeri stanno sotto le finestre.** I titoli grandi («Vittoria!»), il nome della zona, il «Perfetto!» delle combo e i pulsanti d'azione in basso finiscono sotto una finestra quando la apri. A fine battaglia il titolo «Vittoria!» o «Sconfitta» compare sotto il riquadro con i pulsanti, e il nome della zona non si vede più in trasparenza dietro la barra della battaglia.
- **Il cavallo guarda dove guarda l'eroe.** Prima seguiva solo l'ultimo passo e in quattro versi: quando l'eroe si girava per colpire, raccogliere o mirare, il cavallo restava di traverso sotto di lui, e i cavalli degli altri giocatori guardavano sempre dalla stessa parte. Ora si gira con l'eroe in tutti gli otto versi, anche per gli altri giocatori.

## 7.54 — I compagni in rete, negli scambi e con le varianti; la Torre fuori dai piedi; l'eroe non cammina più da solo (4 novembre 2026)

- **I compagni degli altri si vedono.** In rete ogni giocatore vede il compagno in campo degli altri, con il nome, il livello, la forma evoluta e la variante: cammina con il suo padrone, attacca con lui e ha la sua barra della vita. Nel profilo di un eroe (doppio clic) c'è anche la sua stalla.
- **I colpi dei compagni arrivano a tutti.** Quando il compagno di qualcuno colpisce un mostro guidato da un altro giocatore, il danno arriva anche a lui (prima restava solo sullo schermo del padrone del compagno), come i colpi degli eroi.
- **I compagni si scambiano.** Nella finestra degli scambi c'è la sezione «🐾 Compagni»: se ne offrono fino a tre per volta. Passano con la specie, il nome, il livello, l'esperienza e la variante; quelli nati dagli incroci portano con sé le specie dei genitori, così chi li riceve li ritrova identici.
- **Le varianti.** Negli incroci il piccolo può nascere con una variante, una volta su due circa, con i suoi colori e i suoi effetti e più forza in attacco:
  - comuni (+5%): **Cromatica** (colori stravolti, ognuna a modo suo), **Perla**, **Corallo**;
  - non comuni (+8%): **Smeraldo**, **Ghiaccio** (con i fiocchi di neve), **Ombra** (con il fumo viola), **Neon** (con l'alone);
  - rare (+12%): **Tempesta** (con i lampi), **Magma** (roccia e lava), **Spettro** (trasparente come un fantasma);
  - epiche (+18%): **Oro** (con le scintille), **Stellare** (blu notte con le stelle);
  - leggendarie (+25%): **Diamante** (lucente, con i lampi di luce) e **RGB** (cambia colore di continuo).

  Un genitore con una variante la passa al piccolo una volta su quattro; se ce l'hanno tutti e due uguale, una volta su due. Nel pannello degli incroci c'è l'elenco, e alla nascita un annuncio dice quale variante è uscita.
- **Il nome dei compagni si cambia nella stalla.** «Rinomina» apre il campo del nome direttamente sulla scheda (Invio per salvare, Esc per lasciar stare), invece della finestra del browser.
- **La Torre della Corona non dà più fastidio.** Ad Aldoria stava sul bordo del viale grande e lo restringeva; ora sta a nord-est, sull'erba vicino all'Osservatorio, lontana da strade, porte e personaggi. Anche nelle città di Tomorrow si cerca prima un posto così.
- **La benedizione della Torre non si perde più.** La scelta dopo un piano non si chiude più cliccando fuori dal riquadro (prima si chiudeva e, senza benedizione, la scala per il piano dopo non compariva). Se si chiude con Esc o un'altra finestra, al centro della sala c'è l'**altare delle benedizioni** che la riapre.
- **L'eroe non cammina più da solo.** Se una finestra si apriva mentre l'eroe camminava, lui continuava ad andare sotto la finestra: finiva il percorso del clic, seguiva i tasti ancora premuti o il joystick rimasto agganciato quando la finestra copriva il dito. Ora quando si apre una finestra si ferma, e finché è aperta i comandi di movimento non lo muovono; un clic fuori da una finestra la chiude e basta (prima intanto faceva anche camminare o attaccare); dopo le conferme del browser e quando la pagina si nasconde, i tasti non restano «premuti».

## 7.53 — Ottimizzazione generale: il gioco arriva compresso, meno codice morto, sorgenti più ordinati, una verifica prima di pubblicare (4 novembre 2026)

Nel gioco non cambia niente da vedere: cambia come arriva e come è fatto dentro.

- **Il gioco arriva tre volte più leggero.** Il server mandava i 3 MB del gioco senza compressione, rileggendo il file dal disco a ogni visita. Ora il gioco, le versioni precedenti e il pannello admin si preparano una volta e restano in memoria già compressi: con brotli il gioco pesa circa **0,8 MB** (con gzip 1,1 MB). Chi torna non lo riscarica: il browser chiede se è cambiato e il server risponde «no» in pochi byte (ETag). Una versione nuova arriva comunque subito.
- **Controllo di salute leggero.** Docker controllava il server chiedendo l'intera pagina del gioco ogni 30 secondi; ora chiede `/salute`, che risponde subito con la versione.
- **Meno codice morto (31 KB).** Tolte 48 parti che il gioco non eseguiva mai: i vecchi doppioni sostituiti da versioni più nuove (la pesca di prima, le funzioni della battaglia navale scritte due volte, la vecchia mappa di Tomorrow, i vecchi villaggi e città di Tomorrow, il vecchio prologo, il vecchio sfondo del menu) e funzioni mai usate. Ho controllato che tutte le altre funzioni del gioco restino identiche.
- **Sorgenti più ordinati.** `8_main.js` pesava 669 KB: ora Voxelia Studio è in `8_main1_studio.js`, la pesca e le battaglie di Ryan in `8_main0_attivita.js`, l'avvio e il ciclo principale in `8_main2_avvio.js`. Il gioco costruito è lo stesso di prima, riga per riga.
- **Una verifica prima di pubblicare.**
  - `build.sh` ora controlla la sintassi del gioco e, se c'è un errore, si ferma dicendo la riga.
  - `tools/verifica.sh` controlla build, sintassi del server e dei plugin, numeri di versione (gioco, menu, server, CHANGELOG, build in `releases/`) e prova un server vero su una porta libera.
  - Lo stesso controllo gira su GitHub a ogni push e a ogni pull request: una PR che rompe il gioco si vede prima del merge.
- **`.gitignore`**: i dati che il server crea quando lo si prova in locale (classifica, mondi pubblicati, configurazioni dei plugin) non finiscono più per sbaglio nel repository.

## 7.52.2 — La freccia di sinistra come quella di destra (4 novembre 2026)

- **Le frecce della Corona uguali.** Nella scheda della gemma la freccia ▶ era l'icona gialla del gioco, mentre la ◀ restava un triangolo bianco del carattere di sistema. Ora anche la ◀ è un'icona, la stessa girata. Vale ovunque compaia ◀ nell'interfaccia: il suggerimento sotto la Corona e i pulsanti «sposta a sinistra» delle immagini dei mondi della community.

## 7.52.1 — Gli eroi Incubo restano con la morte permanente (4 novembre 2026)

- **Niente copie degli eroi Incubo.** In difficoltà Incubo la morte è permanente: con un file esportato si poteva tenere una copia dell'eroe e ricaricarla dopo la morte. Ora gli eroi Incubo (della Storia e di Tomorrow) non si esportano, né dal menu né dal menu di pausa (il pulsante dice perché), e un file con un eroe Incubo non si importa.

## 7.52 — Esportare e importare l'eroe (4 novembre 2026)

- **L'eroe in un file.** Nel menu della Modalità Storia e in quello di Tomorrow, sotto «Continua», ci sono **📤 Esporta l'eroe** e **📥 Importa un eroe**; nel menu di pausa c'è **Esporta l'eroe**. Serve per tenere una copia dell'eroe, spostarlo su un altro computer o in un altro browser, o passarlo a un amico.
  - **Esportare** salva la partita e scarica un file `.voxelia-eroe.json` con tutto l'eroe: livello, oggetti, missioni, aspetto, compagni e, per Tomorrow, il tuo regno. Il codice della stanza non ci va, perché può essere privato.
  - **Importare** controlla il file: deve essere un eroe di Voxelia, intero e non ritoccato a mano (c'è un codice di controllo calcolato sui dati), e non venire da una versione più nuova del salvataggio. Il gioco capisce da solo se è un eroe della Storia o di Tomorrow e lo mette nella modalità giusta.
  - Se in quella modalità c'è già un eroe, chiede le **due conferme** della 7.50 e offre di **esportare prima l'eroe attuale**. Senza un eroe salvato, l'importazione è immediata.
  - I file sbagliati vengono rifiutati con un avviso che dice perché (un mondo di Voxelia Studio, un file rovinato o modificato, un file di un'altra cosa) e il salvataggio resta com'era.
- Il codice di controllo riconosce i file rovinati o modificati per sbaglio: non ferma chi vuole barare di proposito, perché il gioco gira tutto nel browser. Sui server il Guardiano continua a controllare oro, livelli e oggetti.

## 7.51 — Thalassa e la giungla rifatte, le insegne luminose, la polvere della corsa, via immersioni e nave, tanti bug sistemati (4 novembre 2026)

Preparata il 29 ottobre come «7.50» (PR #47) e unita ora, dopo la 7.50.1.

- **Thalassa costruita da capo.** Una città bianca sulla baia, molto più grande (56×56) e piena di dettagli:
  - in alto il **Palazzo della Regina** con il piazzale di marmo, il tappeto rosso, le colonne dorate, le statue e i cipressi; **si entra**: nella sala del trono c'è il Cancelliere Oreste con le guardie (e la Regina Nerea, quando torna);
  - il **Viale delle palme** con le **luci appese** vere: un filo che pende fra due pali di ferro, con le lanterne di carta che dondolano al vento e di notte si accendono (prima erano lanterne sospese nel vuoto), il **giardino dei limoni** e il **giardino delle statue** con le siepi;
  - la **Piazza del Serpente** a mosaico, con la fontana nuova (due vasche e il serpente di giada che getta l'acqua), le panchine e le aiuole;
  - il **Santuario del Mare** (dentro: Fratel Corallo e una tavoletta), la **Taverna della Sirena** con i tavolini fuori (dentro: l'Ostessa Gaia, il Vecchio Glauco e la Velaia Iride), la **casa della Nonna Marea**;
  - due quartieri di case dai tetti colorati con i vicoli, gli archi di bouganvillea, i vasi, le anfore e i **panni stesi**;
  - il **Mercato delle spezie** con due file di bancarelle dalle tende a righe (pesce, frutta, spezie, vasi), il lungomare con le bitte, tre moli con le barche, il frangiflutti e il **faro** sullo scoglio;
  - a ovest la **spiaggia** di sabbia con gli ombrelloni, le palme, una barca in secco e gli scogli del relitto;
  - personaggi nuovi: la Pescivendola Teti, il Vasaio Nereo, la piccola Ondina, l'Ostessa Gaia, il Vecchio Glauco, la Velaia Iride.
- **La Giungla di Smeraldo rifatta** (60×60): alberi giganti con le liane, palme, banani, felci, fiori enormi, cespugli fioriti e rocce coperte di muschio; una **cascata** che scende da una parete di roccia, il fiume con i **ponti di corda** e il lago; sentieri di terra battuta; il **Tempio di Giada** a gradoni in cima a un piazzale di rovine con le colonne e i bracieri di fuoco verde; i tre santuari, l'accampamento di Ilva, la capanna di Scirocco, le teste di pietra, farfalle e pappagalli. Gli alberi alti diventano trasparenti quando ci passi dietro.
- **Via le immersioni e la nave da costruire.** Niente più Boa dei tuffatori, cantiere della nave e isole: l'Elisir del respiro diventa l'**Elisir di vigore** (rigenera la vita) e chi ne aveva lo ritrova cambiato.
- **Le insegne del Motel e del Casinò.** Prima il Motel aveva una sbarra rosa appoggiata sopra la porta e il Casinò niente. Ora sul tetto c'è una vera insegna: MOTEL al neon rosa con le lampadine che si rincorrono e la freccia, CASINÒ rosso e oro con le lampadine tutto intorno, i semi delle carte e la moneta che gira. Di notte illuminano la strada.
- **La polvere della corsa nasce dai piedi**: piccoli sbuffi a terra, a ogni passo, del colore del terreno (sabbia, neve, strada, prato), invece delle scintille a mezz'aria.
- **Bug sistemati**
  - Le **palme e gli scogli** di Thalassa e della giungla erano invisibili ma bloccavano il passaggio: ora si vedono.
  - L'**acqua di una zona** a volte restava disegnata nella zona dopo (dentro le case, o sopra il mercato).
  - Personaggi, raccolte e forzieri **sopra le porte** o uno sopra l'altro (soprattutto nei villaggi di Tomorrow) vengono spostati nella casella libera più vicina.
  - I testi lunghi nei pannelli (il Diario, per esempio) **vanno a capo** invece di uscire di lato.
  - Il pannello delle benedizioni della Torre, aperto da fuori, dava errore.

## 7.50.1 — Manutenzione: la tavoletta del faro, il banco del cantiere, le terre smosse a portata di mano (3 novembre 2026)

- **La terza Tavoletta di Giada si può leggere.** Quella del faro di Thalassa stava sul lato dello scoglio verso il mare, chiuso fra i pali e il faro: non ci si arrivava, e il titolo «Storico di Thalassa» (tutte e sei le tavolette) non si poteva prendere. Ora è ai piedi del faro, dal lato del ponticello. Le tavolette già lette restano lette.
- **Il Banco del progetto del Cantiere Navale si raggiunge.** Nel cantiere del Porto il banco per progettare la tua nave compariva dentro la sagoma della nave in costruzione, dove l'eroe non entra: ora compare sulla casella libera più vicina che si raggiunge a piedi (vale anche per le città di Tomorrow sul mare).
- **Le terre smosse da scavare** compaiono solo dove l'eroe arriva a piedi: ogni tanto una finiva in una radura chiusa dagli alberi.
- **Teletrasporto (plugin del server, 1.3).** Se `/tpa` non parte perché stai già cambiando zona, stai facendo uno scambio o sei in cella, il messaggio dice solo questo: prima cominciava con «… è in una zona che non puoi raggiungere», anche quando la zona andava benissimo.

---

## 7.50 — Due conferme prima di cancellare una partita (30 ottobre 2026)

- **Niente più finestre del browser per sovrascrivere una partita.** Iniziare una nuova partita della Storia, un nuovo mondo di Tomorrow, un nuovo viaggio della Dimension o ricominciare «Da capo» un mondo di Voxelia Studio o della community ora chiede due volte, con schermate del gioco:
  1. **una schermata nel menu** mostra che cosa si perde: l'eroe, il livello, la difficoltà, l'oro e quando è stato salvato l'ultima volta (per la Dimension le epoche visitate). Il pulsante già scelto è «Annulla, tieni la partita»; Esc o un clic fuori chiudono senza toccare niente;
  2. **un avviso in basso** chiede l'ultima conferma: «I dati di … verranno cancellati per sempre». Il pulsante «Cancella i dati» si sblocca dopo un secondo e mezzo, così un doppio clic non passa per sbaglio, e se non lo premi entro 12 secondi (la barra si accorcia) l'avviso dice che non è stato cancellato niente e sparisce. Anche «Annulla» lo dice.
- Se nel frattempo sei entrato in un'altra partita, l'ultima conferma non cancella niente.
- Mentre si decide, la Corona del menu non gira e non sente i tasti (e non li sente più nemmeno con l'elenco delle versioni precedenti aperto).

## 7.49.2 — Manutenzione: un pasto alla volta davvero, il giullare spiegato bene (30 ottobre 2026)

- **Un pasto alla volta, davvero.** L'attacco della Torta di mele e la difesa della Frittata di mare (e del Banchetto del cavaliere) restavano attivi per tutti i loro dieci minuti anche dopo aver mangiato un altro pasto, che avrebbe dovuto sostituirli: mangiando tre pasti di fila si sommavano attacco, difesa e vita, più del Banchetto. Ora il pasto nuovo prende il posto di quello vecchio, e restano solo gli altri effetti che avevi già (gli elisir del Mercante, il riposo al tempio…). Anche quando il pasto finisce, o se torni a giocare dopo che è scaduto, la sua forza e la sua difesa finiscono con lui.
- **Il duello delle carte spiega bene le mani del giullare.** Quando c'era di mezzo l'Attore Fabio la spiegazione diceva «vince: 99 contro 0»: ora mostra i valori delle carte («Attore Fabio vince: 1 contro 10 (il giullare beffa i grandi)»).

---

## 7.49.1 — Manutenzione: la Torre senza vicoli ciechi, l'elenco delle versioni completo (29 ottobre 2026)

- **Il guardiano della Torre sta sul pavimento.** Ai piani 5 e 10 il guardiano compariva sempre nello stesso punto, anche quando lì la sala aveva una colonna, il vuoto dell'anello o una pozza di lava: in circa un piano 5 su cinque restava dentro il muro o sospeso nel vuoto. Ora, se quel punto non è calpestabile, compare sulla casella libera più vicina.
- **Le pozze di lava non tagliano più la sala.** Dal piano 6 una pozza poteva finire su un ponte dell'anello o in un passaggio stretto e lasciare la scala del centro o qualche nemico irraggiungibili (la sala non si poteva finire e si doveva uscire dalla Torre). Ora una pozza che taglierebbe la sala non viene messa.
- **Le versioni precedenti dalla 7.45 alla 7.49** hanno di nuovo titolo e data nel menu «Versioni precedenti»: mancavano nell'elenco di `releases/LEGGIMI.md`.

---

## 7.49 — Le rifiniture: carte con i personaggi, modelli nuovi, la Torre vera, la Bottega dei mestieri, Thalassa più ricca, animali più vivi (29 ottobre 2026)

- **Il duello delle carte con i personaggi di Aldoria.** Ogni carta ora è un personaggio della città, con il suo **ritratto** (lo stesso modello che si vede per strada): 54 personaggi divisi fra 🔥 fuoco (chi lavora col fuoco e chi combatte: Borin, il Generale Arturo, Kael, Gilda…), 💧 acqua (la gente del porto e del sapere: l'Ammiraglio Corvo, la Sacerdotessa Lia, il Capitano Baldo…) e 🌿 natura (campi, boschi e bambini: Ulrico, la Vecchia Ada, Mira…), più tre speciali: il **Re Aldric** (10), l'**Attore Fabio** (il giullare) e il **Saggio Elandor** (sempre l'elemento giusto).
  - Gli avversari sono il Bardo Lino, l'Oste Gilda, il Moreau e il Conte Lucrezio, con il loro ritratto e le loro battute. A ogni mano si legge perché si è vinto («+3, elemento giusto»), la collezione si sfoglia per elemento e le buste mostrano le carte trovate.
  - Le carte che avevi già diventano i personaggi con lo stesso elemento e valore.
- **Basta modelli vecchi.** Le creature di Thalassa (scimmie, pantere, serpi, guerrieri e sacerdotesse di giada, Quetzal), il **Re Malakar** a palazzo dopo il vero finale, il **fantasma di Malakar**, il Viandante, i soldati del tuo esercito di Tomorrow e tutti i personaggi dei filmati del vero finale (Aldric, le guardie, la folla, l'incoronazione) hanno i modelli nuovi con le animazioni.
- **I cancelli delle zone nuove** sono come quelli dei quartieri di Aldoria: il cancello di marmo e turchese di Thalassa e quello di giada e liane della giungla, con le ante che si aprono.
- **La Torre della Corona è una torre vera.** In piazza c'è una torre di pietra di tre caselle, con le paraste, le finestre accese, gli stendardi, i merli, il tetto a punta e la corona che gira in cima.
  - Dentro, **ogni piano si costruisce a caso a ogni salita**: sala rotonda, delle colonne, a croce, ad anello sul vuoto, le quattro stanze, il labirinto, la sala dei ponti, con le torce e, più in alto, la lava.
  - **Ogni piano è più difficile**: più nemici e di più tipi, più vita e più forza a ogni piano, campioni dal piano 3, e dal piano 4 una **legge del piano** (nemici più veloci, corazzati, furiosi, uno sciame, i rinforzi a metà sala, tutti campioni). Al piano 10 i guardiani sono due. I colori della Torre cambiano salendo.
- **La Bottega dei mestieri, rifatta.** Tre postazioni con un senso chiaro:
  - 🍲 il **Fornello**: un **pasto** alla volta, che dura dieci minuti e si vede in alto (vita massima, attacco, difesa, rigenerazione, esperienza, oro, o il Banchetto del cavaliere);
  - ⚗ l'**Alambicco**: pozioni, Sigilli di doma, la Pietra del ritorno e gli **elisir** (aria doppia sott'acqua, fortuna, esperienza);
  - ⚒ l'**Incudine**: **forgia** armi, elmi, corazze e scudi con il tuo nome, **tempra** quello che indossi (fino a tre volte) e **fonde** quello che non ti serve per riavere ferro, carbone, rame e gemme.
  - Il **Ricettario** mostra tutte le ricette con gli ingredienti, dove si trovano e quanti ne hai; i livelli del mestiere sbloccano ricette nuove; tre ricette segrete si trovano solo sperimentando. Al **Mercato** del banco si comprano gli ingredienti di base.
- **Thalassa più ricca di dettagli e di storia.**
  - In città: la piazza con la **fontana del Serpente**, il **Santuario del Mare** con Fratel Corallo, il **faro** sullo scoglio con il guardiano Basilio, le **lanterne** colorate sopra il viale (di notte si accendono), gabbiani e gatti, la **Nonna Marea**, il **Mozzo Tito**, e battute nuove per tutti.
  - Nella giungla: l'**accampamento dell'Esploratrice Ilva**, le **teste di pietra** degli antichi re, i **pappagalli** che volano, le **lucciole** di notte, l'**altare della Perla** davanti al tempio.
  - Le **sei Tavolette di Giada** (tre in città e tre nella giungla) raccontano la storia di Thalassa, dal primo approdo al patto con Quetzal: trovarle tutte vale il titolo «Storico di Thalassa».
  - **Il mistero della Perla** (dopo aver liberato la Regina): chi ha rubato la Perla di Giada, il cuore calmo di Quetzal? Il pescatore Ilio, un relitto dalla vela arancione sugli scogli, la sciarpa di Zefiro, una capanna nella giungla e **Scirocco il contrabbandiere**. Riportata la Perla sull'altare, il tempio si risveglia; se Quetzal è vivo, ti benedice (+5% di vita massima per sempre). In premio lo Scudo della Perla e il titolo «Custode della Perla».
- **Animali da compagnia più vivi.** Si girano verso dove vanno, da fermi si siedono, annusano e si guardano intorno, si addormentano se stai fermo a lungo (con le zeta), saltano di gioia quando li accarezzi, scavano con le zampe; battono le palpebre e scodinzolano; il coniglio saltella, il pinguino scivola sulla pancia, il gufo sbatte le ali e gira la testa, il draghetto sbuffa fumo.

---

## 7.48 — Storia e studio: le scelte che cambiano la storia, la bacheca delle missioni, il regno oltre il mare, le classifiche della settimana (29 ottobre 2026)

- **Le scelte che cambiano la storia.** Quando il boss di un dungeon sta per cadere, **si arrende**: lo **risparmi** o lo **finisci**. Il bottino è lo stesso, la storia no.
  - Chi risparmi diventa un **alleato**: lo ritrovi ad Aldoria, nella **Casa degli alleati**, e ogni giorno ti fa un dono (oro e una pozione).
  - Ogni giorno in piazza c'è il **Viandante** con un dilemma (un ragazzino che ha rubato una mela, una vedova, un goblin ferito, una spada rubata…): una risposta più generosa e una più dura, ognuna con il suo piccolo premio. Una scelta al giorno.
  - Le scelte fanno la tua **via**: 🕊 **della misericordia** (prezzi -10%, doni degli alleati più ricchi), ⚔ **della spada** (vita massima +6%, ma prezzi +10%) o ⚖ **dell'equilibrio**.
  - Il **vero finale** ha un **epilogo** diverso per ogni via, con il suo titolo («il Misericordioso», «la Spada di Aldoria», «il Custode dell'Equilibrio»).
  - La **Cronaca** (Diario, K) racconta i boss risparmiati e finiti, i dilemmi, gli alleati, il nuovo capitolo e tiene i **titoli**: quello scelto si vede sopra il tuo eroe, anche dagli altri giocatori.
  - In rete, quando il mondo è condiviso con altri giocatori, i boss cadono come sempre: la scelta è per chi gioca da solo.
- **Nuovo capitolo: il regno oltre il mare.** Dal livello 10 la **Capitana Marina**, al Porto di Aldoria, porta l'eroe a **Thalassa**, una città bianca sul mare con il palazzo della Regina, il mercato del Mercante Zefiro e il molo. La Regina Nerea è scomparsa nel **Tempio di Giada**, nel cuore della **Giungla di Smeraldo** (fiume, guadi, rovine, scimmie ladre, pantere d'ombra, serpi di giada).
  - Il Cancelliere Oreste racconta la storia; nella giungla tre santuari custodiscono i **Sigilli di Giada**, ognuno difeso da due Custodi; con i tre sigilli si apre il tempio (tre piani, guerrieri e sacerdotesse di giada) e in fondo c'è **Quetzal, il Serpente di Giada**, che lascia la Zanna di Quetzal.
  - Anche Quetzal si può risparmiare o finire, e la Regina ne parla in modo diverso. In premio: 4000 oro, 3000 esperienza, cinque pozioni, la **Corona di Corallo** e il titolo «Eroe di Thalassa».
- **La bacheca delle missioni dei giocatori (Tomorrow).** Nelle città di Tomorrow c'è la **Bacheca**: appendi una **consegna** («portami 20 legna») o una **caccia** («abbatti 10 lupi») con un premio in oro, che il server tiene da parte. Un altro eroe dello stesso mondo la prende e la porta a termine: il premio va a lui, le risorse a te (anche se sei offline). Se nessuno la prende in tre giorni, l'oro torna indietro. Serve il nuovo plugin **Bacheca**.
- **Le classifiche della settimana.** 🎣 Pesca (i chili pescati), ⚔ Colosseo (le vittorie nell'arena), 🗝 Dungeon (i dungeon completati) e 🏰 Città (i livelli degli edifici delle tue città di Tomorrow), dall'**Albo dei campioni** davanti al Colosseo e dal Diario. Ogni lunedì si riparte: i primi tre di ogni gara vincono un **titolo**, il primo anche un **mantello** che non si trova altrove (del mare, di fiamma, stellato, d'avorio). Serve il nuovo plugin **Classifiche**.
- **Server:** il Tempio di Giada entra tra i dungeon con i cicli.
- **Plugin:** nuovi **Bacheca 1.0** e **Classifiche 1.0**.

---

## 7.47 — La vita: mestieri, la casa, la modalità foto, gli animali, le carte, gli incroci (29 ottobre 2026)

- **I mestieri: cucina, alchimia e fabbro.** Al **Banco dei mestieri** (in piazza ad Aldoria, nelle Cucine del castello e nelle città di Tomorrow) si lavora con quello che hai raccolto, pescato e scavato. Le ricette non si comprano: si **scoprono** scegliendo due ingredienti e provando (se non esiste, gli ingredienti vanno persi ma si impara qualcosa).
  - 🍲 **Cucina:** pane dolce, torta di mele, zuppa del pescatore, frittata di mare, orata alle mele, sidro di luna — cura, forza, difesa, rigenerazione, più esperienza.
  - ⚗ **Alchimia:** pozioni di rosa, tonico di brina, polvere della furia, essenza del saggio (+50% esperienza), elisir di vigore e il **Respiro del mare**, che raddoppia l'aria sott'acqua.
  - ⚒ **Fabbro:** con il ferro e un secondo metallo (carbone, rame, pietra, marmo) si forgiano armi, elmi, corazze e scudi **con il tuo nome**; con pepite e gemme un Capolavoro raro.
  - Ogni mestiere ha il suo livello (fino al 10): i piatti durano di più, la cucina ne fa due alla volta, la forgia dà oggetti più rari, e dal livello 3 le ricette ancora da scoprire danno un indizio. I piatti vanno nella **Dispensa** (anche dal Diario, K) e si mangiano quando vuoi.
- **La vita in casa.** Nella tua stanza del Motel, nella tua casa di Tomorrow e nelle case del Borgo c'è la **Lavagna**: chi entra lascia un messaggio, il padrone di casa li fissa in alto o li cancella e sceglie fino a sei **coinquilini**, che hanno i suoi stessi permessi sulla lavagna. In rete la tiene il nuovo plugin **Lavagna** (così la leggono anche gli ospiti); senza server è un quaderno di appunti. In casa tua c'è anche la **Mensola dei trofei**: una coppa per ogni dungeon liberato, i frammenti della Corona, la Torre, le corse a cavallo, le isole e le pagine complete del Diario.
- **La modalità foto (F8, o 📷 nel Diario).** Sparisce tutto quello che copre il mondo e resta una barra: l'eroe si mette in **posa** (saluto, vittoria, pensieroso, seduto, inchino, salto), si sceglie un **filtro** (seppia, bianco e nero, vivido, sogno, notte, tramonto) e la **cornice** con il nome del luogo e la data, e si scatta, in 2D e in 3D. La foto si scarica subito e le ultime dodici restano nella galleria del browser. In rete, con il nuovo plugin **Foto**, si appendono nella **Galleria del server**, che vedono tutti (anche dalla pagina web del plugin).
- **Gli animali da compagnia.** Al **Negozio degli animali** (ad Aldoria vicino alla piazza e nelle città di Tomorrow): cane, gatto, volpe, coniglio, gufo, maialino, pinguino e draghetto. Ti seguono dappertutto, si chiamano come vuoi, si accarezzano toccandoli, li vedono anche gli altri giocatori, e ogni tanto fiutano e scavano: ognuno trova cose diverse (monete, pesci, risorse, frutta, pozioni, tartufi, conchiglie, gemme, e a volte un oggetto).
- **Il duello delle carte.** Nella Taverna del Drago Ubriaco (e nelle città di Tomorrow) c'è il **Tavolo delle carte**: 🔥 fuoco batte 🌿 natura, 🌿 natura batte 💧 acqua, 💧 acqua batte 🔥 fuoco (+3), più tre carte speciali (Drago, Giullare, Arcobaleno). Cinque mani con cinque carte della tua collezione, contro quattro avversari sempre più bravi, per gioco o con una posta. Chi vince prende la posta raddoppiata e spesso una carta; la prima vittoria contro i tre avversari più forti dà una carta speciale. Le prime dieci carte sono in regalo, le altre si vincono o si comprano a buste da tre (150 monete). Collezione di trenta carte.
- **Gli incroci dei compagni.** Nel pannello dei compagni (N) c'è **🥚 Incroci**: due compagni domati dal livello 5 in su fanno un uovo che si schiude in tre minuti. Il piccolo è una **specie nuova, solo tua**: la forma e la mossa del primo genitore, la forza di tutti e due, un nome mescolato e un colore nuovo; a volte c'è una **mutazione ✦** (colori strani, statistiche più alte). Si possono incrociare anche gli incroci.
- **Plugin:** nuovi **Lavagna 1.0** e **Foto 1.0**.

---

## 7.46 — Il mondo: cavalli, la tua nave e le isole, eventi a orario, il diario delle scoperte, le immersioni (29 ottobre 2026)

- **Cavalli e corse.** Allo Stallo dei Campi (Aldoria Est) e nelle tue città di Tomorrow si comprano il Puledro, il Destriero e il Corsiero d'oro, sempre più veloci, in quattro mantelli. Con **H** si sale e si scende, all'aperto (non nei dungeon, negli interni o in mare). Gli altri giocatori ti vedono a cavallo.
  - Accanto allo stallo c'è la **Corsa**: otto porte di luce da attraversare in ordine e di nuovo al traguardo. Il tuo record resta, e sul cartello si vedono i record degli altri giocatori della zona.
- **La tua nave e le isole da scoprire.** Nel Cantiere Navale del Porto (e in Tomorrow nelle tue città sul mare) c'è il banco del progetto: scegli lo scafo (barca, caravella o galeone), i colori di scafo, vele e bandiera e il nome. La nave resta ormeggiata accanto al molo, con i tuoi colori.
  - Dal molo si salpa: ogni viaggio verso l'ignoto scopre un'isola nuova, con spiagge, palme, rovine, forzieri, tesori sepolti, messaggi in bottiglia e qualche abitante poco amichevole. Le isole restano nel giornale di bordo e si può tornarci quando vuoi (4, 8 o 14 secondo la nave).
- **Gli eventi del mondo, a orario.** Ogni mezz'ora, all'ora in punto e alla mezza, per dodici minuti succede qualcosa, nello stesso momento per tutti:
  - 🐉 un **drago** attacca una zona: chi lo abbatte prende un premio grande e un oggetto epico;
  - ☄ cade una **meteora**: nel cratere c'è il forziere della stella e del ferro, ma anche le creature arrivate con lei;
  - 🛒 arriva un **mercante raro** in piazza, con tre oggetti preziosi.
  - In alto si vede che cosa succede, dove e per quanto. Nella storia gli eventi sono intorno ad Aldoria; in Tomorrow arrivano nella tua città.
- **Il diario delle scoperte.** Nel Diario (K): luoghi visitati, creature vinte, risorse raccolte, pesci pescati e isole trovate, con quanto manca a ogni pagina. Ogni dieci scoperte c'è un premio, e una pagina completa vale 1500 oro.
- **Le immersioni.** Al Porto c'è la Boa dei tuffatori (in Tomorrow nelle regioni con tanta acqua): ci si tuffa sul fondo del mare, fra rovine sommerse, coralli, forzieri e creature degli abissi. L'aria è poca: la barra blu dell'ossigeno scende e si riempie solo nelle colonne di bolle; senza ossigeno si perde vita. Si risale dalla cima. Il fondale cambia ogni giorno.

---

## 7.45 — Tomorrow: guerre fra fazioni, carovane, cittadini, meteo e stagioni, blocchi (28 ottobre 2026)

- **Le guerre programmate fra le fazioni.** Dal registro (U → 🤝 Fazione → Guerre) il capo, o chi comanda l'esercito, dichiara guerra a una fazione che ha una città comune, con un preavviso da 5 minuti a 2 ore. All'ora stabilita comincia l'assedio, per 20 minuti, su un campo di battaglia uguale per tutti:
  - gli attaccanti aprono brecce nelle mura e nella porta con le catapulte, poi devono tenere la piazza, vicino allo stendardo, per 30 secondi senza difensori intorno: se ci riescono prendono il 30% del tesoro della città;
  - i difensori riparano le brecce (2 pietre l'una) e restano in piazza: finché c'è un difensore la piazza non cade. Allo scadere dei 20 minuti vincono loro;
  - in alto compare il conto alla rovescia dell'assedio, con il pulsante per andarci. Serve il plugin Fazioni 1.1 del server.
- **Le carovane e il commercio fra le città.** Dal registro del borgo (Insediamento → Carovane) parte una carovana carica di legna, pietra, argilla, ferro, grano, mele o uova:
  - verso un'altra tua città le merci finiscono nel suo magazzino; verso un villaggio vengono vendute, e ogni villaggio paga di più quello che gli manca (nel deserto la legna, al nord il grano), con prezzi che cambiano ogni settimana;
  - il viaggio dura qualche minuto (di più con la neve) e continua anche quando non giochi;
  - per strada i banditi possono assaltarla: hai tre minuti per raggiungerla e difenderla, se no metà del carico è perduta. Con la scorta armata il rischio è molto più basso.
- **I cittadini hanno bisogni.** Oltre a cibo e acqua, la gente del borgo vuole **lavorare** ed essere **contenta**:
  - ogni edificio dà posti di lavoro; chi resta senza è scontento;
  - la felicità (da 0 a 100) sale con il tempio, la locanda, le fontane e il borgo curato (alberi, aiuole, panchine, lampioni, statue) e scende con la disoccupazione, la fame, la sete e le tasse alte. Le tasse (basse, giuste, alte) si scelgono nel registro;
  - con la gente contenta arrivano abitanti in più e le tasse rendono il 15% in più; sotto 35 c'è **protesta in piazza**, con i cartelli, e se dura una parte della gente se ne va.
- **Meteo e stagioni.** In Tomorrow le stagioni cambiano ogni settimana, uguali per tutti: primavera, estate, autunno (la domenica è festa del raccolto) e inverno, ognuna con i suoi colori. Il tempo cambia ogni giorno del gioco ed è adattato al bioma (nel deserto non nevica, ma c'è la tempesta di sabbia). E conta:
  - la pioggia fa rendere di più i campi e riempie le cisterne; il temporale (lampi e tuoni) dimezza il raccolto; la siccità toglie cibo e acqua; la neve rallenta le carovane;
  - pioggia, neve, sabbia e nebbia si vedono, anche nella vista 3D; il tempo e la stagione sono sotto l'orologio e nel registro del borgo.
- **Costruire liberamente, a blocchi.** Nell'editor del borgo (V) c'è lo strumento «🧲 Blocchi»: cubi di pietra, mattone, legno, marmo, basalto, colori e lanterne, uno sopra l'altro fino a otto, dove vuoi dentro il borgo (mai sugli edifici o davanti alle porte). Torri, muretti, sculture, scritte: quello che vuoi. In una città della fazione li mette chi può costruire, e li vedono tutti. Si vedono anche in 3D.
- **Più frasi gialle accanto al titolo**, più da meme: «Skill issue!», «GG EZ!», «Stonks!», «Quel boss è sus», «POV: sei un cubo» e altre cinquanta.

---

## 7.44.1 — Manutenzione: si esce dalla Torre davanti alla porta (28 ottobre 2026)

- **Uscendo dalla Torre della Corona si torna davanti alla sua porta.** Prima, finita la prova (dalla porta della sala o cadendo), l'eroe ricompariva al punto di partenza della zona: ad Aldoria all'ingresso sud della città, a una dozzina di caselle dalla Torre. Ora riappare proprio davanti all'arco, ad Aldoria come nella città di Tomorrow.
- **Il nome dell'arma non ne cambia più il tipo.** Quando un'arma prende il suo nome (maestria 3), il nome finisce fra « » accanto a quello dell'oggetto, e il gioco riconosceva il tipo dell'arma dalle parole del nome: con «Lama Lucente», per esempio, una Mannaia, una Clava, una Daga o un Tridente diventavano una spada, con l'affondo e la mossa speciale della spada al posto dei loro. Ora per il tipo conta solo il nome dell'oggetto, e le armi già battezzate tornano subito come prima.

---

## 7.44 — Combattimento e dungeon: boss a fasi, leve, maledizioni, armi con un nome, la Torre e la pala (28 ottobre 2026)

- **I boss combattono in tre fasi.** A due terzi e a un terzo della vita ruggiscono (per un attimo sono immuni), cambiano mosse e attaccano più spesso; nell'ultima fase chiamano rinforzi.
  - **Il punto debole:** ogni tanto sopra la testa del boss si accende un nucleo luminoso. Finché brilla i colpi fanno il doppio, e quattro colpi a segno lo **stordiscono** per tre secondi: resta fermo, non attacca e prende più danni.
- **Le leve dei dungeon, da tirare insieme.** Nei piani dei dungeon (non in quello del boss) la scala che scende è chiusa da una grata. La aprono due leve, in due stanze lontane, tirate nello stesso momento: ogni leva resta giù 18 secondi.
  - In gruppo uno tira e l'altro corre: le leve degli altri si vedono e contano.
  - Quando tiri una leva escono dei guardiani: chi resta alla leva deve difendersi.
  - Le leve sono nello stesso posto per tutti i giocatori della stanza.
- **Le maledizioni, a scelta.** Sulla soglia di un dungeon puoi entrare maledetto: Nemici veloci, Furia, Orda, Gola secca (niente pozioni) e Fragile (vita −30%).
  - Ogni maledizione aumenta oro, esperienza e oggetti (dal 20% al 35% l'una, si sommano); con il 60% o più il boss lascia anche un oggetto epico.
  - Valgono finché resti nel dungeon. Si può entrare anche senza, e smettere di farsi chiedere.
- **Le armi crescono.** Oltre alla maestria che c'era già:
  - a maestria 3 l'arma prende **un nome tutto suo** («Morso d'Inverno», «Ultima Parola», «Ala della Fenice»…);
  - a maestria 5 sblocca la sua **mossa speciale**, che parte insieme all'affondo (F): Lama del vento (spade, stocchi, pugnali), Terremoto (asce e martelli, stordisce), Mulinello (lance e falci, respinge), Nova arcana (bastoni);
  - a maestria 10 diventa **leggendaria** e la mossa speciale colpisce più forte e più lontano. Le armi già cresciute nei salvataggi di prima prendono subito nome e mossa.
- **La Torre della Corona, la sfida del giorno.** Una porta di pietra con la luce d'oro, in piazza ad Aldoria e nella tua città di Tomorrow.
  - Dieci piani: ripulisci la sala, scegli una di tre **benedizioni** (Forza, Vigore, Sete, Fortuna, Scorta, Pelle di pietra, Scoppio, Occhio fino, Rigenerazione, Riflessi) e sali. Ai piani 5 e 10 c'è un boss.
  - Ogni giorno la Torre cambia, ma è **uguale per tutti**: stessi nemici, stesse sale, stesse benedizioni.
  - Cadere nella Torre non costa niente: la prova finisce e prendi il premio dei piani fatti (oro, esperienza, un oggetto raro dal quinto piano, uno epico in cima).
  - **Classifica del giorno** in rete con il nuovo plugin **Torre** del server (`/torre` in chat e una pagina web).
- **La pala.** All'aperto (intorno ad Aldoria e nelle regioni di Tomorrow) ogni giorno ci sono tre punti dove la terra luccica appena: avvicinati e scava (R o clic). Sotto c'è oro, una pozione, un oggetto, a volte un tesoro e, ogni tanto, **un passaggio segreto** che porta in una grotta nascosta con i suoi forzieri e i suoi abitanti.
- **Le frasi del titolo, come in Minecraft.** Accanto a VOXELIA compare una frase gialla, storta, che pulsa: una diversa ogni volta (cliccandola cambia), e in certi giorni dell'anno ne arrivano di speciali.

---

## 7.43 — Le versioni precedenti, da rigiocare (28 ottobre 2026)

- **Si possono giocare le versioni vecchie di Voxelia.** Nel menu c'è il pulsante **Versioni precedenti** (anche nella gemma Diamante della Corona): si sceglie una delle 69 versioni conservate, dalla 4.5 alla 7.42.3, con titolo e data, e si gioca nel browser. C'è anche la ricerca per numero, parola o data.
- **Solo da soli.** Le versioni vecchie non hanno multigiocatore né funzioni online: non si collegano al server, e il browser impedisce loro qualunque connessione. Il codice stanza è spento. Le funzioni online restano nella versione attuale.
- **Salvataggi separati.** Ogni versione vecchia ha i suoi salvataggi, che non vedono e non toccano la partita, le impostazioni e i mondi di Voxelia Studio della versione attuale.
- In alto c'è una fascia con il numero della versione e il collegamento per tornare a quella attuale.
- Il selettore c'è quando il gioco arriva dal server; aprendo il file dal disco non compare.

---

## 7.42.3 — Il pannello sviluppatore, sui server, solo per gli admin (28 ottobre 2026)

- **Sbloccato dal server, non dal browser.** Prima il codice del pannello sviluppatore si controllava solo nel gioco: bastava un comando nella console del browser per aprirlo, anche sul server ufficiale, e da lì dare oro, livelli e oggetti che poi finivano nel mondo condiviso. Ora, quando il gioco arriva da un server, il pannello chiede la **password admin del server** e la controlla il server stesso (con lo stesso limite di tentativi del pannello admin). Lo sblocco vale finché non ricarichi la pagina e non si ricorda nel browser.
- **Il pulsante 🛠 sui server non si vede.** Gli admin aprono la richiesta della password con **F9**, oppure aggiungendo `#dev` in fondo all'indirizzo.
- **Tutto nel registro.** Ogni pulsante premuto nel pannello finisce nel registro del pannello admin (chi, cosa). Chi manda al server azioni del pannello senza averlo sbloccato viene registrato come «usato SENZA password».
- **Guardiano 2.7:** non segnala l'admin che ha sbloccato il pannello con la password, per 12 ore e solo con lo stesso nome e lo stesso indirizzo. Chiunque altro faccia le stesse cose viene segnalato come sempre.
- Aprendo `voxelia.html` dal disco, da soli, il pannello resta com'era.

---

## 7.42.2 — La stamina a zero lascia davvero senza fiato (28 ottobre 2026)

- **Con la stamina a zero non si scatta più.** Prima bastava che se ne ricaricasse un filo (anche meno di 1) per tornare a correre, rotolare o attaccare, e così si poteva continuare quasi all'infinito. Ora, quando la stamina arriva a zero, l'eroe resta **senza fiato** finché non torna almeno al 30%: niente corsa, capriole, attacchi o colpi caricati. La barra diventa rossa e dice «Senza fiato».
- La barra ora mostra anche il massimo (per esempio «Stamina 62/109»). Che superi 100 è voluto: il massimo è 100 più il livello dell'eroe, fino a 160.

---

## 7.42.1 — Il clic su un nemico lontano fa camminare l'eroe (28 ottobre 2026)

- **Cliccando un nemico lontano l'eroe ci va camminando, e attacca quando arriva.** Con il combattimento d'azione il clic su un nemico fuori portata faceva partire subito l'animazione del colpo nel vuoto, senza muoversi. Ora l'eroe raggiunge il nemico aggirando gli ostacoli e colpisce appena è a portata dell'arma (il bastone, che colpisce da lontano, attacca subito come prima). L'avvicinamento si annulla se ti muovi con i tasti, clicchi altrove o fai una capriola. Il clic sul terreno vicino ai nemici resta un colpo verso il cursore.
- **Via la dicitura «punta e clicca».** Il gioco ormai si comanda tutto anche con la tastiera (e con il touch): nel menu e nel README ora è «gioco di ruolo in grafica voxel isometrica, con mouse, tastiera o touch», anche in inglese.

---

## 7.42 — La Corona di Voxel, le scene disegnate e la vista 3D sistemata (27 ottobre 2026)

- **Un menu tutto nuovo: la Corona di Voxel in 3D.** Nella scelta della modalità c'è la Corona, in vero 3D, che gira su se stessa sopra un cuscino di velluto, con le scintille che le volano intorno. Ogni gemma è una modalità:
  - **Rubino** → Modalità Storia · **Smeraldo** → Tomorrow · **Zaffiro** → Voxelia Dimension (ancora sigillata) · **Ametista** → Parco giochi · **Topazio** → Mondi della community · **Diamante** → Prologo e scene della storia;
  - clic su una gemma (oppure sui bottoni sotto la Corona, o le frecce ◀ ▶ e A/D): la Corona si ferma con quella gemma davanti e la telecamera le si avvicina; la scheda dice che cosa c'è dentro;
  - **Entra** (o Invio, o un altro clic sulla gemma) e la gemma **si accende del suo colore**: la sua luce illumina la Corona, lo schermo si colora e si entra nella modalità;
  - Esc torna alla Corona intera; trascinando con il mouse o con il dito la si fa girare a mano;
  - Impostazioni, Novità e Comandi restano in basso. Senza WebGL 2 resta il menu a schede di prima.
- **Le scene diventano disegnate, come in Undertale.** Il prologo, le scene della storia, l'arrivo in Tomorrow e i viaggi della Dimension non si vedono più a tutto schermo: ogni inquadratura è un quadro in pixel art (pochi colori, retinatura leggera, contorni scuri) su fondo nero, e sotto c'è il riquadro bianco del testo, che si scrive lettera per lettera con il suo «bip». Ogni personaggio ha la sua voce, e il suo nome compare con l'asterisco, come nei dialoghi di Undertale. Si torna ai filmati di prima da Impostazioni → Animazioni.
- **Vista 3D, edifici sistemati:**
  - niente più tremolio su tetti, finestre, porte, insegne e facce dei personaggi: dove due facce combaciano vince quella che la vista classica disegna sopra (prima le due facce si contendevano gli stessi pixel e i tetti si riempivano di strisce);
  - il fumo dei camini, i fantasmi e le cose semitrasparenti non sono più blocchi grigi pieni che galleggiano: in 3D si vedono trasparenti, a trama fine;
  - le persone vicine all'eroe non diventano più «a puntini»: davanti alla telecamera si apre solo ciò che è costruito (muri, tetti, alberi);
  - i nomi sopra le teste non si accavallano più: prima quelli più vicini, gli altri salgono di una riga o si nascondono.
- **Le mura della città non hanno più buchi** (Tomorrow): accampamenti, rovine, santuari e falò non nascono più dentro la tua città (prima, quando la città era grande, ci finivano dentro e aprivano varchi nelle mura); le raccolte di pietra, legna e ferro possono stare in città, ma mai al posto di un pezzo di mura.

---

## 7.41.1 — Manutenzione: si esce dal dungeon accanto all'ingresso (27 ottobre 2026)

- **Il portale dopo il boss ti riporta all'ingresso del dungeon.** Prima, uscendo dal portale che si apre quando cade il boss, si arrivava al punto di partenza della zona, anche a 30–50 caselle dal dungeon (per esempio all'altro capo del Deserto di Khem o dei Picchi Gelidi). Ora si arriva accanto all'ingresso, come quando si esce dal primo piano. Vale per i sette dungeon della storia e per quelli di Tomorrow.
- **Plurali giusti:** quando il server ti regala una sola pozione (per esempio il primo Premio giornaliero) il gioco scrive «+1 pozione», non più «+1 pozioni». Lo stesso nei premi delle Notti di caccia, delle Taglie, del Torneo e della Gara di pesca, in «/serie» («1 premio in tutto») e nell'Albo degli eroi («1 ritirato»), in chat e nella pagina web.
- **Premio giornaliero:** il promemoria «Il premio di oggi ti aspetta» non arriva più se il premio l'hai già ritirato nei primi secondi dopo l'ingresso.

---

## 7.41 — Tutti vedono gli stessi nemici, la città in ordine e le mura sul confine (26 ottobre 2026)

- **In rete tutti vedono gli stessi nemici.** Prima ogni giocatore muoveva i nemici per conto suo: lo stesso lupo poteva essere in due posti diversi, e chi arrivava vedeva nemici che gli altri non vedevano. Ora:
  - i nemici di una zona li guida chi ci è da più tempo, e gli altri vedono la stessa cosa: stessi nemici, nello stesso posto, con la stessa vita;
  - se chi li guida esce, li prende chi resta, senza farli sparire; chi entra dopo trova i nemici com'erano;
  - anche quelli che nascono dopo (contratti, conquiste, assedi, rinforzi dei boss) li vedono tutti;
  - i nemici attaccano chi hanno più vicino, e i colpi arrivano a chi li prende; i colpi di tutti arrivano ai nemici;
  - quando un nemico cade, cade per tutti: chi ha combattuto (o era vicino) prende la sua parte di esperienza e bottino, e il portale dopo il boss si apre per tutti.
  - Vale nella storia e in Tomorrow. Con chi ha una versione vecchia del gioco si gioca come prima.
- **La città cresce in ordine** (Tomorrow):
  - una piazza lastricata al centro, due viali a croce e un reticolo di sentieri;
  - isolati con quattro case ciascuno, e gli edifici più importanti vicino alla piazza;
  - ogni Espansione allarga il reticolo e mette le case nuove negli isolati liberi, senza toccare quello che hai fatto tu nell'editor;
  - le città nuove nascono già in ordine; nell'editor c'è «📐 Riordina il borgo» per rimettere tutto in ordine quando vuoi (gli edifici tengono colori, interni e chi ci abita).
- **Le mura sul confine** (editor → Mura):
  - coprono tutto il perimetro della città, anche dove arriva al bordo della regione, con una porta dove passano le strade;
  - si **spostano**, più vicine o più lontane dal centro;
  - si **cancellano** a pezzi (clic, con «Clic = cancella/rimetti») o tutte insieme, e si rimettono.

---

## 7.40 — Il pannello sviluppatore fa tutto (25 ottobre 2026)

- **Pannello sviluppatore** (🛠, tasto F9), due schede nuove:
- **🎁 Dai e crea**:
  - monete (fino a 10 milioni alla volta, o a zero), pozioni, esperienza, il livello esatto che vuoi, i sigilli di doma;
  - **tutte le risorse e i minerali**, una per una o tutte insieme (grano, legna, mele, pietra, argilla, ferro, carbone, rame, marmo, pepite, gemme, erbe, scarabei, fiori di ghiaccio...), anche per azzerarle; tutti i pesci;
  - **oggetti** di ogni tipo (armi, elmi, corazze, scudi), rarità (fino ad Arena), livello e quantità; gli **unici** della storia e quelli di Tomorrow con i poteri; tutti i cimeli e i reperti della miniera;
  - **compagni** di qualunque specie (anche i boss) e livello, nella stalla o subito in campo;
  - **nemici e boss** da far comparire intorno a te, del livello e nel numero che vuoi, e un pulsante per sconfiggerli tutti.
- **🏰 Tomorrow**:
  - conquistare subito la regione in cui sei e fondarci una città;
  - portare la città al livello che vuoi, costruire tutti gli edifici al massimo (uno alla volta, ognuno nel suo posto), riempire tesoro, magazzino, cibo, acqua, abitanti ed esercito;
  - scoprire la mappa, avere tutte le gemme del teletrasporto, far passare i giorni.
- Il pannello resta allo stesso punto dopo ogni clic.

---

## 7.39 — Le fazioni dei giocatori: costruire insieme (25 ottobre 2026)

- **Le fazioni dei giocatori** (in rete, nello stesso mondo di Tomorrow): nel registro (tasto U) c'è la nuova scheda **🤝 Fazione**.
  - Si fonda una fazione, o si chiede di entrare in una di quelle del mondo; gli inviti arrivano con un avviso e si accettano dalla stessa scheda.
  - Il capo **mette in comune una delle sue città**: tutti i membri la trovano fra le loro città (con 🤝), ci vanno, la vedono crescere e la costruiscono insieme. Nella città comune non ci sono mostri, e le terre dei compagni non si assediano.
- **Chi entra parte con il potere limitato**: è una *recluta*, visita la città comune e la difende con gli altri, ma non la cambia.
- **Ruoli e permessi**: capo, staff, membro, recluta e tutti i ruoli che il capo vuole creare (costruttori, tesorieri...).
  - **Solo il capo** decide cosa può fare ogni ruolo, con una tabella di caselle, e passa il comando a un altro.
  - Lo **staff** fa il lavoro al posto suo: invita, accoglie, cambia i ruoli dei membri ed espelle.
  - I permessi: costruire e potenziare (anche l'editor del borgo e delle mura), arredare le case, ritirare il tesoro e il magazzino, addestrare l'esercito, dare il nome alla città, invitare, cambiare i ruoli ed espellere.
- **Con i permessi si fa tutto, insieme**: chi costruisce paga con le sue risorse, e le modifiche arrivano subito a tutti i membri online. Le parti che il ruolo non può toccare restano come sono. Tasse, raccolto e abitanti della città comune li fa andare avanti il gioco del capo.
- Una cronaca racconta chi è entrato, chi ha cambiato cosa, i ruoli dati e tolti.
- Serve il nuovo plugin del server **Fazioni** (incluso nello zip del server, in `plugins/fazioni.js`).

---

## 7.38 — Il portale dopo il boss, la musica a scelta, le mappe in dettaglio e l'Allevamento (25 ottobre 2026)

- **Il portale dopo il boss**: sconfitto il boss di un dungeon si apre il portale, ma non si viene più portati fuori per sbaglio (mentre si combatte, si raccoglie il bottino o si preme il tasto per interagire). Toccando il portale il gioco chiede sempre se uscire o restare. Un messaggio avvisa quando il portale è aperto.
- **La musica si sceglie** (Impostazioni → Audio, o il menu di pausa con Esc):
  - **automatica**: ogni luogo ha la sua musica, come sempre;
  - **un brano fisso**, che suona ovunque, anche contro i boss;
  - **la radio**: un brano dopo l'altro, con il pulsante «⏭ Prossimo brano»;
  - **spenta**.
  - **Otto brani nuovi**: Alba sulle colline, Il viandante, Notturno di stelle, Giga della taverna, Marcia degli eroi, Sabbie dorate, Vento di mare, Tempesta d'acciaio. Ci sono anche venti brani del gioco.
- **Le mappe in dettaglio**: la mappa della zona (tasto M) disegna ogni casella.
  - Erba con i ciuffi, sentieri e lastricati con le pietre, l'acqua con le onde e le rive.
  - Alberi con la chioma, la luce e l'ombra, rocce, muri, pavimenti e muri su misura, lampioni accesi e arredi.
  - Gli edifici con il tetto, il colmo, il camino e la porta.
  - Nella **mappa del mondo di Tomorrow**, avvicinandosi (ora si ingrandisce molto di più), le regioni visitate si vedono casella per casella: strade, case, piazze, fiumi, boschi e le tue città come sono davvero.
- **L'Allevamento dei compagni**, un edificio nuovo del borgo (U → Insediamento → Costruire), fino al livello 5:
  - a ogni livello **tutti i compagni** diventano più forti (+6% di vita e di forza per livello);
  - **addestramento**: un livello in più a un compagno, per monete, fino a un tetto che sale con l'allevamento (fino al 40);
  - **catalogo**: trenta creature da comprare, in cinque file (comuni, insolite, rare, leggendarie, mitiche) che si aprono potenziando l'allevamento. Arrivano a un livello che sale con l'allevamento;
  - davanti all'edificio c'è l'allevatrice Gioia, con il recinto, il fieno e l'abbeveratoio; l'allevamento si apre anche dal registro del borgo.

---

## 7.37.1 — Manutenzione del borgo, dell'esercito e della tua casa (24 ottobre 2026)

- **La tua casa, i modelli e gli arredi:** nelle case del borgo alcuni arredi si vedevano come mobili diversi. Le colonne della Villa nobiliare erano mappamondi, i cristalli della Torre del mago erano letti, il pupazzo di neve dell'Igloo era un recinto, e così gli arredi «Colonna», «Cristalli» e «Pupazzo di neve» messi con ✏ Arreda. Ora si vedono come nel catalogo.
- **Esercito, cambiare zona:** se durante un assalto o un'incursione entravi in una casa o lasciavi la regione, tutti i soldati scesi in campo con te venivano contati come caduti. Ora tornano alla caserma, e si perdono solo quelli caduti davvero.
- **Esercito, assalto perso sul campo:** se lo stendardo del borgo cadeva mentre combattevi, il gioco faceva combattere di nuovo l'esercito «in tua assenza». Così morivano altri soldati e spesso arrivava una vittoria con +3 di reputazione, senza saccheggio. Ora la sconfitta resta una sconfitta, come quando non c'è l'esercito.
- **Guerra, senza soldati:** il riquadro «Se non arrivi in tempo» mostrava una probabilità di vittoria anche con la caserma vuota, contando solo torri e mura, ma senza soldati non combatte nessuno. Ora dice che il borgo verrà saccheggiato (o che perderai la terra).
- **L'Espansione costruisce le case:** comprarla alzava il livello e il numero massimo di case, ma non aggiungeva né case né abitanti. Ora le due case nuove si costruiscono da sole nel borgo, con la porta raggiungibile, e si possono spostare con l'editor. Se la compri da lontano, compaiono quando torni.
- **Borghi di prima della 7.28 e borghi nuovi:** quando il borgo passava all'editor, gli edifici occupavano il posto di alcune case. Gli abitanti in più restavano senza tetto e, il giorno dopo, metà se ne andava per sempre. Ora le case mancanti si costruiscono da sole.
- **Il raccolto dei vecchi borghi:** nei salvataggi di prima della 7.28, il cibo del granaio oltre le scorte andava perso. Ora va nel magazzino come grano e mele, da ritirare con 💰 Ritira.
- **Fontane e acqua:** le fontane e gli arredi d'acqua messi con l'editor facevano credere al borgo di avere un fiume vicino, e l'acqua contava due volte. Ora il bonus del fiume viene solo dall'acqua vera.
- **Editor, strade sul terreno:** una strada (o l'erba) disegnata su una casella dipinta con lo strumento Terreno non si vedeva, anche se i passanti la usavano come strada. Ora la strada prende il posto del terreno dipinto.
- **Materiali:** se nel magazzino c'erano solo i minerali della miniera, il riquadro mostrava «nel magazzino:» senza niente dopo. Ora li elenca tutti.

---

## 7.37 — Più fluido, e la grafica come vuoi tu (23 ottobre 2026)

- **Più fluido**:
  - l'acqua (fiumi, laghi, mare), che era la cosa più pesante da disegnare, ora si disegna su un foglio a parte poche volte al secondo e a ogni fotogramma si copia, spostata con la telecamera (Impostazioni → Prestazioni → «Acqua veloce»);
  - la **risoluzione dinamica**: se il computer non sta dietro allo schermo, la risoluzione scende un po' da sola (fino al 60%) e risale quando il gioco torna fluido. Si può spegnere.
- **Impostazioni → Grafica**, molte più cose da regolare:
  - **Immagine**: luminosità, contrasto e colori, anche mentre giochi;
  - la **risoluzione** va dal 40% al 150% (sopra il 100% l'immagine è più fine);
  - **Movimento**: quantità di particelle (da nessuna al doppio) e forza degli scossoni dello schermo.
- **Vista 3D** (in Grafica e in Vista 3D):
  - **risoluzione interna** e **upscaling con nitidezza in stile FSR**: il mondo si disegna più piccolo, poi viene ingrandito a schermo pieno e reso nitido con un filtro adattivo al contrasto. Più fotogrammi al secondo, immagine pulita;
  - quanto rendere nitida l'immagine;
  - il **campo visivo** (da 40° a 100°), la **distanza della nebbia**, la **qualità delle ombre** (fino a 4096) e quante **luci** (lampioni, torce) accendere insieme.
- **DLSS**: il DLSS di NVIDIA in un browser non si può usare, perché richiede un gioco nativo (DirectX o Vulkan) e una scheda RTX. L'upscaling con nitidezza della vista 3D fa la stessa cosa in modo più semplice e funziona su qualunque scheda, anche integrata.

---

## 7.36 — La Pietra del viaggio (23 ottobre 2026)

- **La Pietra del viaggio** (una waystone): c'è in ogni tua città, vicino alla piazza, e in ogni città che vende la sua gemma, accanto alla Casa delle Gemme. Si tocca come un personaggio, e si apre anche con il tasto G.
  - Elenca **tutti i luoghi che hanno una gemma del teletrasporto**: le tue città e le città con il Custode delle Gemme che hai visitato, con la direzione.
  - **Ogni gemma va comprata, una volta sola**: dal Custode delle Gemme, al mercato della tua città o alla pietra di quel luogo. Poi ci viaggi quando vuoi, gratis, dalla pietra o con il tasto G.
  - I luoghi di cui non hai ancora la gemma si vedono con il lucchetto: la gemma si compra lì.
- Le gemme comprate prima di questa versione valgono come gemme comprate. Il prezzo di una gemma è più alto, perché ora non si consuma più.

---

## 7.35 — Il legno e la città che cresce (23 ottobre 2026)

- **Gli alberi si abbattono**: clic (o tocco) su un albero di Tomorrow, e l'eroe ci va e lo colpisce con l'ascia. Servono **5 colpi**, e l'albero lascia **2 legna**.
  - Querce, pini, betulle e cespugli dei boschi, palme e cactus del deserto, abeti dei picchi.
  - Gli alberi abbattuti restano a terra e ricrescono dopo tre giorni.
- **Il legno serve in quantità**: gli edifici e i potenziamenti del borgo chiedono tre volte la legna di prima, e anche quelli che prima non ne chiedevano (fucina, tempio, torri, pozzo) ora ne vogliono. Nell'editor costano di più anche pavimenti, muri e arredi di legno.
  - La legna si trova abbattendo gli alberi, nei mucchi delle terre selvagge, dalla segheria e nei mercati delle altre città.
- **La città arriva al livello 15**: con un'Espansione dopo l'altra si allarga, fino a coprire tutta la regione.
  - Dal livello 6 le espansioni chiedono anche ferro e marmo, e costano sempre di più.
  - Fuori dal vecchio centro i fiumi e i laghi restano, e sull'acqua non si costruisce (le strade sì, come ponti).

---

## 7.34 — Le tue città (23 ottobre 2026)

- **Più città**: conquistando altre regioni si fondano altre città, fino a 8 (U → Territorio, «Fonda qui una nuova città»). Ogni città nuova costa di più: monete, legna e pietra.
  - Ogni città ha tutto suo: livello, edifici, tesoro, magazzino, abitanti, cibo e acqua, esercito, miniera, pianta, case e mura.
  - Nel registro (U → Insediamento) una barra in alto mostra tutte le tue città: scegli quale gestire. Quando entri in una città (o nelle sue case, o nella sua miniera) il registro passa da solo a quella.
  - Le città che non stai guardando vanno avanti lo stesso: tasse, raccolto e lavori arrivano ogni giorno.
  - Se un esercito marcia su una delle tue città, il registro passa a lei e la difesa è la sua.
- **La capitale**: ogni volta che entri in Tomorrow, e quando rinasci, parti dalla tua capitale. All'inizio è la prima città; dal registro si cambia («⭐ Fanne la capitale»).
- **Al mercato della tua città** si compra la gemma del teletrasporto della città (tasto G per usarla).
- **Nelle altre città e nei villaggi** i mercanti vendono i materiali da costruzione (legna, pietra, argilla, ferro, carbone, rame, marmo) a prezzi che cambiano ogni giorno e da un posto all'altro: a volte convenienti, a volte cari.
- Sulla mappa lo stemma compare su tutte le tue città. Nella partita in rete gli altri vedono tutte le tue città, con la loro forza.

---

## 7.33 — La tua casa e le mura del borgo (23 ottobre 2026)

- **La tua casa**: nel registro del borgo (U → Insediamento) c'è «Costruisci la tua casa». Si può anche scegliere una casa che c'è già, dall'editor del borgo o da dentro.
  - Niente inquilini, il tuo nome sulla porta e un **deposito** (il forziere viola) per oggetti e monete, che restano al sicuro.
- **Tutte le case si arredano da dentro**, come quelle della storia: tasto V o il pulsante «✏ Arreda» quando sei dentro.
  - Il **modello** della casa: i dieci della storia (casetta di legno, cottage, villetta con giardino, baita, torre del mago, casa del pescatore, villa nobiliare, tenda del deserto, igloo, casale), ognuno con i suoi arredi.
  - I **colori** dei muri e del pavimento (le tinte della storia o un colore qualsiasi) e i **materiali**: muri di mattoni, pietra, assi, oro..., pavimenti di marmo, parquet, tappeti e tutti gli altri.
  - **Tutti gli arredi del gioco**: quelli di casa a portata di mano e il catalogo completo con la ricerca. I tappeti si calpestano. Nessun arredo può chiudere un pezzo della casa.
  - Il **nome** sulla porta e la **musica**.
  - Si arredano anche le botteghe, la locanda, la fucina e il tempio del borgo (colori, materiali, arredi, nome, musica).
- **Le mura del borgo** si cambiano dall'editor, nella nuova scheda «🏰 Mura»:
  - il tipo (palizzata, pietra, mura merlate, mattoni, assi, muretto basso, siepe, roccia, cripta, ghiaccio, cristalli, ossidiana, oro, roccia lavica) e il colore;
  - le **porte**: clic su un pezzo di mura per aprirci una porta, su una porta per chiuderla;
  - le **torri**: quante (4, 6 o 8), il colore dei muri e del tetto, lo stile e l'altezza.
- In modalità azione, la realtà virtuale usa di nuovo i comandi del visore.

---

## 7.32 — Il combattimento d'azione (23 ottobre 2026)

- **Clic per colpire**: per combattere non si clicca più sul nemico, si clicca dove si vuole colpire.
  - L'eroe si gira verso il cursore e fa la mossa della sua arma, con la catena di tre colpi e il colpo perfetto, facendo un passo avanti a ogni colpo.
  - Se c'è un nemico in quella direzione, il colpo va su di lui.
  - Tenendo premuto il tasto del mouse si carica il colpo pesante. Funziona anche in 3D.
- **La stamina**, la barra verde sotto la vita:
  - ogni attacco la consuma secondo l'arma (il pugnale poco, il martello tanto), e così il colpo pesante, la capriola e la corsa;
  - quando finisce si resta senza fiato e bisogna aspettare un attimo;
  - si ricarica da sola quando ti fermi.
- **La capriola** (Maiusc premuto e lasciato, E, o il pulsante Schiva): un rotolamento veloce nella direzione in cui ti muovi, invulnerabile per un istante.
  - Da fermo è un passo indietro.
  - Non c'è più l'attesa di tre secondi: basta avere stamina.
- **La corsa**: tenendo premuto Maiusc mentre ti muovi corri più veloce.
- **Il blocco del bersaglio** (Tab, o il pulsante **Blocca** sul telefono):
  - l'eroe resta girato verso il nemico scelto anche mentre si sposta, e ogni colpo va su di lui;
  - Tab di nuovo passa al nemico dopo;
  - un mirino rosso lo segna.
- Lontano dai nemici il clic fa camminare come sempre; cliccare persone, porte, forzieri e oggetti funziona come prima.
- Il combattimento classico si riattiva nelle impostazioni (**Comandi → Combattimento**).

---

## 7.31 — Le miniere (23 ottobre 2026)

- **La Miniera**: si costruisce nel borgo e si potenzia fino al livello 5. Ha un'entrata nella roccia, con il carrello, le rocce e la legna dei puntelli.
- **Dentro si scava a mano**: clic (o tocco) sulla roccia accanto a te, e un colpo di piccone dopo l'altro la galleria avanza.
  - Se la roccia è lontana, l'eroe ci va da solo e poi scava. Una barra mostra a che punto sei.
- **Cosa si trova**: ogni blocco dà pietra e, sempre più spesso man mano che si scende, carbone, ferro, rame, marmo, pepite d'oro e gemme.
  - Le vene colorate si vedono nella roccia che tocca le gallerie; il resto è buio finché non ci arrivi.
  - In fondo la roccia è troppo dura: potenziando la miniera si scava più lontano, e più in fretta.
- **I reperti storici** (dal livello 3): monete, elmi, sigilli, mosaici, mappe e altri oggetti di prima del reset, ognuno con la sua storia, nel sacco dei reperti.
  - Al livello 5, nelle viscere della terra, anche i **cimeli di Aldoria**.
- Le gallerie scavate restano. Nella miniera lavorano i minatori e una barra in alto mostra livello, profondità e minerali.
- Ogni giorno i minatori portano al magazzino del borgo pietra, carbone, ferro e, ai livelli alti, rame e marmo.
- **I minerali servono a costruire**: il Tempio dal livello 2 chiede marmo, la Fucina carbone e rame, il Mercato dal livello 3 rame; nell'editor il marmo costa marmo e il pavimento d'oro una pepita.
- I minerali si vendono ai mercanti. Nel registro del borgo c'è la scheda della miniera, con l'entrata.

---

## 7.30 — La caserma e l'esercito (23 ottobre 2026)

- **La Caserma**: si costruisce nel borgo con monete, legna, pietra e ferro, e si potenzia fino al livello 5.
  - A ogni livello ci stanno 6 soldati in più e ognuno diventa più forte.
  - Ha accanto le rastrelliere, le armature e lo stendardo.
- **Addestrare i soldati** (U → Insediamento → Caserma ed esercito): ogni soldato costa 60 monete, 1 ferro e 2 di cibo dalle scorte.
  - Ogni giorno i soldati mangiano e prendono la paga.
  - Se il borgo resta senza cibo o acqua, disertano.
  - Più soldati ci sono, più guardie fanno la ronda nel borgo.
- **La potenza dell'esercito**: soldati per forza, più torri e palizzata. Si vede nelle statistiche del borgo e nella barra in alto.
- **Difendersi dagli attacchi delle fazioni**:
  - se non arrivi in tempo, combatte l'esercito, sul tuo borgo con tutta la potenza e sulle altre terre con il 60%;
  - con un esercito più debole del nemico la probabilità di vittoria è bassa, con uno più forte è alta;
  - i soldati caduti non tornano;
  - nel registro (U → Guerra) c'è la probabilità di vittoria dell'assalto in corso;
  - se sei lì, i tuoi soldati scendono in campo con te contro le ondate, con la loro barra della vita.
- **Guerre fra giocatori**:
  - la potenza dell'esercito viaggia con le terre;
  - chi assedia un borgo trova più ondate di guardie, e più forti, quanto più l'esercito di chi lo difende è potente;
  - i tuoi soldati vengono con te all'assedio;
  - chi viene saccheggiato perde anche una parte dei soldati.
- Server: il plugin **Territori 1.1** ricorda la potenza dell'esercito di ogni insediamento.

---

## 7.29 — L'editor con tutti i materiali (23 ottobre 2026)

- **Terreno**: tutti i pavimenti del gioco e di Voxelia Studio si disegnano a pennello nel borgo.
  - Erbe, prati fioriti, sabbia, neve, ghiaccio, fango, rocce, cripta, cristallo, lava.
  - Lastricato, ciottoli, mattoni, pontile, assi, parquet, marmo, piastrelle, tappeti, oro.
  - I terreni, le strade e i pavimenti dei luoghi del gioco.
  - Con la ricerca per nome.
- **Muri**: tutti i tipi di muro, con il colore che vuoi.
  - Pietra, mura merlate, mattoni, assi, muro di casa, roccia, cripta, ghiaccio, cristalli, ossidiana, oro, roccia lavica, muretto basso.
- **Arredi**: oltre ai preferiti, tutto il catalogo del gioco, diviso per tipo e con la ricerca.
  - Natura, Campagna, Città, Casa, Castello, Segrete, Guerra, Porto, Acqua, Oggetti speciali.
  - Gli arredi d'acqua (barca, boa, zampillo) si mettono sull'acqua.
- **Edifici su misura**:
  - lo stile: casa, castello, tempio, arena, osservatorio, municipio, motel, mulino o faro;
  - il colore dei muri e del tetto, scelto liberamente;
  - l'altezza e il camino;
  - sette misure per le case.
- **Ogni cosa costa le sue risorse**, scritte su ogni pulsante: legna per il legno, pietra per la pietra, argilla per i mattoni, ferro per il metallo e monete per i materiali preziosi. I terreni naturali sono gratis.
- **Correzioni**:
  - un edificio appena costruito trova sempre un posto da cui la sua porta si raggiunge;
  - il banco del mercante non si può più chiudere;
  - il borgo non si può più tagliare fuori dalle strade della regione.

---

## 7.28 — La gestione del borgo (23 ottobre 2026)

- **Per costruire servono risorse**: legna, pietra, argilla e ferro, oltre alle monete. La legna mancante non si paga più in monete.
  - Nelle terre selvagge di Tomorrow ci sono rocce, cave d'argilla e vene di ferro da raccogliere, ognuna dove è più comune; ogni raccolta dà da 1 a 3 pezzi.
  - Il costo di ogni edificio è scritto pezzo per pezzo, in rosso quello che manca.
- **Edifici nuovi**:
  - la **Cisterna**, per l'acqua;
  - la **Fattoria**, per il cibo;
  - la **Segheria**, che produce legna ogni giorno;
  - la **Cava**, che produce pietra e un po' d'argilla.
  - Hanno accanto quello che serve al lavoro: pozzi, campi, cataste, rocce.
- **Le statistiche del borgo** (U → Insediamento):
  - abitanti e case libere, cibo, acqua (con le scorte e quanto si produce e si consuma ogni giorno), monete e tasse, potenza dell'esercito, materiali tuoi e del magazzino;
  - gli avvisi su cosa manca, e la cronaca di chi arriva e chi se ne va;
  - nel borgo una barra in alto mostra sempre le risorse.
- **La vita del borgo, giorno per giorno**:
  - gli abitanti mangiano e bevono;
  - il cibo viene dalla fattoria, dal granaio, dai campi seminati con l'editor e da quello che porti tu (**Porta il cibo**: grano, mele, uova);
  - l'acqua viene dalla cisterna, dai pozzi, dalle fontane, dagli zampilli e dal fiume, se passa vicino;
  - se per due giorni il cibo o l'acqua non bastano, una parte degli abitanti se ne va, e torna solo quando ci sono di nuovo abbastanza cibo, acqua e case libere;
  - con case libere e scorte piene arrivano abitanti nuovi;
  - più abitanti vuol dire più tasse e più gente per le strade.
- **Ritira** prende le monete e i materiali del magazzino; il cibo e l'acqua restano al borgo.
- Il borgo ora usa sempre la sua pianta, quella che si modifica con l'editor.
- **Correzioni nell'editor**:
  - non si può più chiudere l'eroe fra le case;
  - se un passaggio era già chiuso, si possono comunque mettere gli arredi altrove;
  - il banco del mercante non sparisce più.

---

## 7.27.1 — La realtà virtuale al passo con il combattimento nuovo (23 ottobre 2026)

- **Realtà virtuale, prima persona:** dalla 7.19 i colpi dati muovendo il braccio non facevano più danno nella storia, perché il combattimento nuovo tiene fermo il vecchio attacco. Ora ogni fendente col controller è la mossa seguente della catena dell'arma (tre colpi diversi, con il «Colpo perfetto» se lo dai al momento giusto), verso il nemico che guardi.
- Le due mani giù insieme fanno il colpo caricato dell'arma, al massimo della carica, quando è pronto.
- Provati nel visore simulato anche Tomorrow (camminare, colpire, passare da una regione all'altra) e la vista 3D, che si spegne da sola mentre si è in VR e torna quando si esce.

---

## 7.27 — La vista 3D in stile voxel (23 ottobre 2026)

- **Stile voxel** per la vista 3D, ora quello predefinito:
  - facce nette e lo spigolo scuro di ogni cubo, al posto degli spigoli arrotondati;
  - ogni materiale ha la sua grana a cubetti: erba, pietra, legno, sabbia, neve, terra, metallo e anche l'acqua, che si increspa a quadretti;
  - ogni cubetto ha una sfumatura sua, come nei modelli voxel;
  - i fili d'erba sono fatti di cubetti.
  - I dettagli restano tutti: luce del sole, ombre, torce, nebbia, orizzonte.
  - Nelle opzioni della vista 3D (**Stile della vista 3D**) si torna allo stile liscio.
- **Correzioni della vista 3D**:
  - nei castelli, nelle locande, nelle cripte e in altri luoghi alcune caselle del pavimento comparivano come quadrati bianchi accesi: erano scambiate per luci;
  - le luci troppo vicine (lampioni, torce, la lanterna dell'eroe) non bruciano più l'immagine in bianco;
  - nei deserti e sulla neve al sole l'immagine non è più slavata: le luci forti hanno una sfumatura morbida;
  - nei villaggi e nelle città di Tomorrow il bordo delle fontane e gli arredi fatti dal paese (bancarelle, panchine, lampioni, orti) si vedono anche in 3D.
- Nelle città di Tomorrow i cittadini partono sempre da una strada: a volte uno nasceva chiuso in un cortile e non si poteva raggiungere.
- Dentro questa versione ci sono anche le correzioni della manutenzione 7.17.1 (assedi, difesa dei villaggi, mondi nuovi davvero nuovi).

---

## 7.26 — L'editor del borgo (23 ottobre 2026)

- **Editor del tuo insediamento** (Registro → Insediamento → **Modifica il borgo**, oppure il tasto **V** quando sei nel borgo).
  - Costruisci camminando fra le case; un clic sulla mappa piazza quello che hai scelto, con l'anteprima verde (si può) o rossa (non c'è spazio).
  - La prima volta l'editor parte dal borgo così com'è.
- **Edifici**: sposti mercato, fucina, tempio, locanda, stalla, granaio e le case dove vuoi.
  - Aggiungi o demolisci case, quante ne permette il livello del borgo, in cinque misure.
  - Cambi i colori dei muri e del tetto di ogni casa.
  - Gli edifici che costruisci dopo trovano un posto da soli, e poi li sposti.
- **Strade**: disegni lastricati e sentieri, o rimetti l'erba, cliccando o trascinando.
- **Arredi** (10 monete l'uno): alberi, meli, cespugli, aiuole, roseti, siepi, rocce, zampilli, pozzi, lampioni, lanterne, panchine, statue, bandiere, stendardi, vasi, bancarelle, botti, casse, carretti, grano, ortaggi, vigne, fieno, spaventapasseri, staccionate, arnie, legna, stenditoi e altro.
  - La **fontana** 4×4 costa 120 monete.
- **Banco del mercante**: scegli dove sta il banco; il mercante ci resta dietro.
- **Stendardo**: scegli dove piantare lo stendardo del borgo.
- **Gomma**: togli arredi, strade, fontane e case.
- L'editor non ti lascia chiudere il passaggio verso una porta, la bacheca o il mercante.
- **Ripristina** torna al borgo automatico. La palizzata e le torri seguono sempre il confine.
- **La gente del borgo va in giro**, come nei villaggi: in piazza, sulle strade, a casa, la sera alla locanda. Il mercante e il fabbro restano al loro posto, le guardie fanno la ronda.
- L'editor funziona anche in 3D e sui telefoni, dove il pannello sta in basso.

---

## 7.25 — Il nuovo prologo (23 ottobre 2026)

- **Il prologo della Storia, rifatto**: quattordici scene, con scene nuove e le migliori di quello di prima rimontate in un racconto solo.
  - Si apre sul mare di notte, con il titolo: la nave di Aldric il Primo arriva a una costa di pietra bianca.
  - Aldoria sorge cubo dopo cubo: le mura, le torri, il mastio e gli stendardi.
  - La Corona di Voxel, e le **sei terre** che teneva unite: sei isole che fluttuano intorno alla Corona, ognuna con la sua gemma e un raggio di luce che le lega.
  - Ciò che dormiva sotto la città, e gli anni felici di Aldoria.
  - **Malakar chino sui libri proibiti**, in una biblioteca a lume di candela, con un libro che fluttua e le rune viola che gli girano intorno.
  - Il Re Lich e la notte del fuoco in Aldoria Vecchia.
  - **La Corona va in frantumi**: trema, si incrina e sei schegge colorate attraversano il cielo, ognuna con la sua scia.
  - I signori dei frammenti, la Cittadella del Vuoto, il quartiere murato.
  - Infine l'alba: l'eroe sale sulla collina e guarda Aldoria all'orizzonte, mentre compare il titolo.
- Tre musiche nuove, anche nel juke-box: **La saga di Aldoria**, **L'ombra di Malakar** e **L'alba dell'eroe**.
- Il prologo si rivede dal menu delle scene, come prima.

---

## 7.24 — Villaggi e città costruiti con criterio (23 ottobre 2026)

- **I villaggi di Tomorrow, rifatti**: non più case in cerchio, ma un vero paese.
  - Una strada maestra, due vicoli e una via che lo attraversa da nord a sud; i sentieri ripartono dalle sue strade.
  - La piazza lastricata con la fontana (o il pozzo, dove l'acqua è poca), le panchine, i lampioni e la bacheca.
  - Il mercato con i banchi, e chi vende dietro al banco.
  - Le case allineate lungo le strade, ognuna con la porta sulla via; dietro ci sono orti, giardini, alberi da frutto, legna e panni stesi.
  - La locanda sulla piazza, con l'oste dentro, e la forgia del fabbro all'aperto.
  - Fuori dal paese i campi a strisce con i sentieri in mezzo, gli spaventapasseri e il fienile.
- **Le città di Tomorrow, divise in isolati**:
  - viali, strade e la circonvallazione dentro le mura;
  - in ogni isolato una fila di case sulla strada, un cortile con pozzi, panchine e alberi, e una fila di case che si affaccia sul cortile;
  - la piazza con la fontana, le statue e gli stendardi, e il **tempio in fondo al viale**;
  - il mercato con le bancarelle e i suoi mercanti (fruttivendoli, fornai, pescivendoli, tessitori), che richiamano i clienti;
  - la locanda e la bottega sul viale vicino alla piazza, la fucina verso le porte, la Casa delle Gemme sulla piazza;
  - un **parco** con il laghetto, le aiuole e una statua, i lampioni agli incroci e un filare di alberi lungo la piazza.
- **La gente si muove**:
  - i paesani vanno in piazza, al mercato, nei campi, a trovare i vicini e a casa;
  - la sera vanno alla locanda, di notte rientrano in casa e la mattina escono di nuovo;
  - le guardie fanno la ronda fra le porte, le mura e la piazza;
  - i mercanti restano al loro banco;
  - chi ti parla si ferma e ti guarda, e chi stai raggiungendo ti aspetta;
  - dentro le case chi ci abita si muove per le stanze.
- I mostri restano più lontani dalle case dei villaggi.

---

## 7.23 — Il reset dell'universo (23 ottobre 2026)

- **Il filmato di Tomorrow**: la prima volta che cominci un mondo di Tomorrow parte un filmato di dieci scene che racconta cosa è successo.
  - Mille anni fa la Corona di Voxel teneva insieme Aldoria e il mondo intero.
  - La Corona va in frantumi e Aldoria si scioglie cubo dopo cubo, salendo verso il cielo.
  - Il vuoto: i cubi del vecchio mondo vagano nel buio, in una spirale.
  - L'universo ricomincia: i cubi ricadono in un ordine nuovo e formano mari, montagne, deserti, ghiacci e lande di cenere.
  - I pochi sopravvissuti si svegliano in terre sconosciute e ricostruiscono villaggi e città.
  - Mille anni dopo le fazioni si contendono le terre, e sotto la terra qualcosa del vecchio mondo brilla ancora.
  - Infine l'alba: «Ora tocca a te. Ricostruisci ciò che è andato perduto.»
- Due musiche nuove, **Il reset dell'universo** e **Tomorrow**, anche nel juke-box.
- Il filmato si rivede quando vuoi dal menu di Tomorrow (**Il reset dell'universo**) e si salta con «Salta».
- **I cimeli di Aldoria**: dodici oggetti del vecchio mondo sono sopravvissuti al reset.
  - Si trovano nei forzieri di Tomorrow (più spesso in quelli preziosi) e sui boss dei dungeon.
  - Sei si indossano e sono leggendari: la Lama di Aldric, lo Scudo del Faro, il Diadema della Regina Elara e altri.
  - Gli altri sei sono reperti: un Frammento della Corona, il Diario di Malakar, il Collare di Briciola e altri.
  - Ognuno ha la sua storia, scritta nella scheda dell'oggetto.
  - La raccolta è nel menu di pausa (**Cimeli di Aldoria**).

---

## 7.22 — Le guerre (22 ottobre 2026)

- **Le fazioni attaccano:** ogni giorno una fazione può marciare su una delle tue terre. Lo fanno più spesso quelle ostili, con cui hai la reputazione sotto zero.
  - Hai fino al giorno dopo per correre a difenderla: le loro ondate di soldati, guidate da un capitano, attaccano lo **stendardo**, che ha la sua barra della vita.
  - Nel tuo insediamento le **guardie** combattono con te e le **torri** riducono gli assalitori.
  - Se respingi l'assalto vinci oro, esperienza e reputazione.
  - Se non arrivi in tempo o lo stendardo cade, la terra passa a loro (puoi riprenderla) oppure il borgo viene **saccheggiato**: torri e palizzata riducono la perdita.
- **Guerre fra giocatori** (con il server e il nuovo plugin **Territori**, nello stesso mondo con il codice stanza):
  - le terre di tutti gli eroi compaiono sulla mappa con lo stemma di chi le tiene, e lì i mostri non ci sono;
  - le terre di un altro eroe si prendono con un **assedio** contro le sue guardie: più ondate se il suo borgo ha torri e palizzata;
  - il suo insediamento non si prende, si **saccheggia** e se ne porta via una parte del tesoro;
  - chi perde una terra o viene saccheggiato lo scopre subito, o al suo ritorno se era offline.
- **Registro → Guerra** (tasto U): l'assalto in corso con il tempo che resta e la destinazione, le fazioni ostili, le terre degli altri eroi e la **cronaca** delle battaglie, la tua e quella del mondo.
- Sulla mappa la terra sotto assalto lampeggia in rosso.
- Server: nuovo plugin `plugins/territori.js`, nel pacchetto del server.

---

## 7.21 — Il tuo regno (22 ottobre 2026)

- **Conquistare le terre** (tasto **U**): in una regione selvaggia di Tomorrow pianti lo **stendardo** (100 monete) e abbatti i suoi mostri.
  - Quando la conquista arriva al 100% la regione è tua: i mostri se ne vanno e **non tornano più**, e sulla mappa prende i tuoi colori.
  - Se te ne vai a metà, la conquista resta al punto in cui l'hai lasciata.
  - Le terre intorno alle città delle fazioni sono **difese dalle loro guardie**, che arrivano a ondate con il loro capitano. Prenderle costa 25 punti di reputazione con quella fazione.
- **Il tuo insediamento:** in una regione conquistata fondi il tuo borgo (500 monete), che diventa casa tua.
  - Cresce fino al **livello 5**: più case, più abitanti, più spazio.
  - Ci costruisci e migliori **mercato, fucina, tempio, locanda, stalla, granaio, palizzata e torri di guardia**, ognuno con la sua gente: mercante, fabbro, guaritrice, oste, guardie. La stalla aggiunge 4 posti per i compagni a ogni livello.
  - Il tempio ti cura e ti protegge una volta al giorno.
  - Ogni giorno raccoglie **tasse e raccolto** da ritirare.
  - Lo **personalizzi**: nome, colori di tetti e muri, fontana, statua, giardini, lanterne e stendardi.
  - Dal registro ci torni quando vuoi («Torna a casa»).
- **Fazioni** (tasto **Y**):
  - le sei fazioni di Tomorrow hanno un **stemma**, una **città sede** con l'emissario e i loro stendardi, e le loro **terre** sulla mappa;
  - parlando con l'emissario le incontri e puoi **unirti** a loro: +20% di monete e +50% di reputazione nei loro contratti;
  - oppure **fondi la tua fazione** (300 monete): nome, motto e uno **stemma disegnato da te**, scegliendo forma, partizione, colori e simbolo. Lo stemma sventola sui tuoi stendardi e segna le tue terre sulla mappa.
- **La mappa** mostra le terre delle fazioni, le tue e il tuo insediamento, con gli stemmi sulle città sede. La scheda di ogni regione dice di chi è.
- Nel **menu di pausa** c'è «Il tuo mondo», con compagni, territorio, insediamento e fazioni.

---

## 7.20 — Domare i mostri (22 ottobre 2026)

- **Domare i mostri:** indebolisci un mostro sotto un terzo della vita e lancia un **Sigillo di doma** con il tasto **Z**, o con il pulsante «Doma» che compare vicino a lui.
  - Il mostro resta preso nel cerchio di luce e si dibatte tre volte: se il sigillo tiene, è tuo.
  - Più è debole, più è facile; i mostri delle zone di livello alto resistono di più, e chi è già nel bestiario si doma un po' meglio.
  - I boss, i bersagli dei contratti e i nemici delle battaglie non si domano.
  - Sopra i mostri pronti per il sigillo brilla un segno dorato.
- **Compagni:** uno alla volta ti segue e combatte con te.
  - Si gira verso il nemico che colpisci, ha la sua barra della vita e il suo nome.
  - I nemici che colpisce lo prendono di mira.
  - Ha una **mossa speciale** secondo la sua natura: le belve mordono e fanno sanguinare, i guerrieri stordiscono, gli artropodi avvelenano e rallentano, le creature magiche colpiscono da lontano, le melme ti curano, i volanti piombano sul nemico.
- **Crescono:** con i nemici abbattuti vicino a loro salgono di livello. Al **livello 10** e al **20 si evolvono**: diventano più grandi e più forti, e cambiano nome («Grande…», «Antico…»).
- Se un compagno cade è **stremato**: si riprende da solo in un minuto, o subito al campo, al santuario o alla locanda.
- **La stalla** (tasto **N**): fino a 12 compagni, ognuno con il suo ritratto, livello, vita, esperienza e mossa. Si possono chiamare, richiamare, rinominare e liberare.
- Il **bestiario** conta le specie domate: in Tomorrow ce ne sono centinaia.
- I **Sigilli di doma** si comprano dai mercanti, 60 monete l'uno o 5 per 270. Un eroe nuovo di Tomorrow ne ha 3.
- Compagni, sigilli e bestiario si salvano con l'eroe, nella Storia come in Tomorrow.

---

## 7.19.1 — Il passaggio fra le regioni (22 ottobre 2026)

- **Tomorrow:** il passaggio da una regione all'altra torna com'era prima della 7.18. Si carica una regione alla volta e, camminando oltre il bordo, si passa alla regione accanto con la transizione. Le impostazioni non hanno più la distanza di visuale.
- Restano i borghi agli incroci, il campo che resta dove l'hai montato, i modelli nuovi e il combattimento della 7.19.

---

## 7.19 — Le mosse delle armi (22 ottobre 2026)

- **Combattimento nuovo:** non si clicca e basta. **Spazio**, **X**, il pulsante grande sul telefono o un clic sul nemico a portata fanno la mossa seguente della **catena** dell'arma, tre colpi diversi.
  - Premere di nuovo appena la mossa finisce dà un **colpo perfetto** (+30% di danno). Premere a raffica non basta.
  - Chi lascia fare all'eroe (bersaglio cliccato e basta) ripete solo il primo colpo, più lentamente.
- **Colpo caricato:** tieni premuto Spazio, X o il pulsante grande. Più carichi, più fa male; ogni arma ha il suo e la sua ricarica.
- **Otto stili:**
  - pugnale e stocco: veloci, fanno sanguinare;
  - spada: equilibrata, con il Turbine;
  - ascia: spezza la corazza (+30% di danni subiti) e salta sui nemici;
  - martello e mazza: lenti, stordiscono, con il Terremoto;
  - lancia: colpisce da lontano e carica;
  - tridente: tira a te i nemici e con il Maremoto li travolge;
  - bastone e scettro: dardi arcani, catena di fulmini e Nova arcana;
  - falce: colpi larghi che rubano vita.
- Le mosse **colpiscono tutti i nemici nella loro forma** (arco, affondo, cerchio, onda, dardo), con animazioni dell'eroe, scie ed effetti propri.
- I nemici **storditi**, **sanguinanti**, con la **corazza spezzata** o **rallentati** lo mostrano sopra la testa o ai piedi. Sui boss gli effetti durano meno e non vengono spinti.
- Sotto l'eroe compaiono lo stile dell'arma, i tre segni della catena, la barra della carica e «Perfetto!».
- Le mosse dell'arma sono scritte nella sua scheda, nello zaino.
- Il pulsante «Colpo» ora si chiama «Attacco». Affondo (F), schivata e tecniche del Maestro restano come prima.

---

## 7.18 — Un mondo solo (22 ottobre 2026)

- **Tomorrow senza passaggi:** le regioni sono unite. Il gioco tiene caricata la tua regione e una fascia di quelle intorno, con i loro abitanti, i mostri e le case. Quando cammini oltre il bordo, il mondo si sposta con te senza fermarsi:
  - niente schermo che si chiude;
  - i nemici che ti inseguono ti seguono davvero;
  - quello che è a terra resta dov'è;
  - i nemici abbattuti tornano solo dopo tre ore di gioco.
  
  Le regioni intorno si preparano mentre giochi, così lo spostamento non si sente.
- **Distanza di visuale** (Impostazioni → Tomorrow): Corta, Media o Lunga, cioè quante caselle delle regioni vicine restano caricate intorno alla tua (24, 36 o 48). Più è lunga, più mondo vedi e più chiede al dispositivo. Sui telefoni parte da «Corta».
- **Borghi:** dove si incrociano i sentieri, al posto della radura, c'è un piccolo borgo. Ha da due a quattro case in cui si entra, il focolare o il pozzo, un orto con lo spaventapasseri e due o tre paesani. A volte passa anche un mercante.
- **Il campo resta dove l'hai montato,** anche se ti allontani: lo ritrovi quando torni, e la mappa lo segna.
- **Grafica nuova per chi era rimasto a quella vecchia,** con le animazioni:
  - il **Drago di Brina**: zampe, collo e coda a segmenti, ali che si aprono, fauci che si spalancano nell'attacco;
  - la **Sfinge Antica**: leone alato con il volto umano e il copricapo;
  - il **Leviatano**: una piovra con otto tentacoli che ondeggiano e si abbattono su di te;
  - **Lord Vexmoor**: uno spettro incoronato con la spada;
  - **Ignis**: il Signore della Fiamma, con corna, corona di fuoco e spadone;
  - il **Cavalcalupi**: un goblin in sella al suo lupo;
  - il **nido di mitragliatrice**, con i sacchi, il mitragliere, il rinculo e la fiammata;
  - gli **animali** (mucca, pecora, maiale, gatto, cavalli, gallina e gabbiano) camminano, brucano, scodinzolano, beccano e sbattono le ali.
- Il pavimento delle zone grandi si disegna a blocchi, solo dove guardi: più mondo con meno memoria.
- Corretto: iniziando un mondo di Tomorrow nuovo nella stessa sessione, a volte restavano nomi e luoghi del mondo di prima.

## 7.17.1 — Manutenzione di Tomorrow (22 ottobre 2026)

- **Assedi:** se cadevi durante la battaglia di una città, ti risvegliavi nella stessa città e la battaglia restava aperta senza nemici. All'ultima ondata compariva subito «Vittoria!» con oro, esperienza e un oggetto unico; prima dell'ultima, le ondate arrivavano senza soldati. Ora cadere fa perdere la battaglia. Un contratto «La battaglia di…» riparte quando rientri in città.
- **Difesa dei villaggi:** le ondate sono fatte dei mostri scritti nel contratto accettato. Prima arrivavano quelli dell'ultima offerta generata per quel villaggio e, dopo aver riaperto il gioco, quelli del villaggio.
- **Un mondo nuovo è davvero nuovo:** se tornavi al menu e cominciavi un eroe nuovo, o entravi in una stanza con il codice, le regioni già visitate tenevano nome, bioma, villaggi, dungeon e abitanti del mondo di prima, mentre il terreno era quello nuovo. Anche la mappa mostrava le terre vecchie. Ora, quando il mondo cambia, quello vecchio si dimentica.

---

## 7.17 — Tomorrow vivo (22 ottobre 2026)

- **Un mondo più grande:** ogni regione di Tomorrow è passata da 64×64 a 96×96 caselle. Il villaggio è più ampio, e ci sono più accampamenti, rovine, forzieri e raccolte.
- **Città:** lontano dalla partenza ci sono città con mura e torri, porte dove passano le strade, vie lastricate e una piazza con fontana, statue, lampioni, panchine e mercato. Hanno fino a 22 case, guardie che pattugliano e cittadini che vanno in giro. La prima città è sempre a due regioni dalla partenza.
- **Case in cui si entra:** in ogni casa di villaggi e città c'è un interno con i suoi abitanti. Ci sono la locanda, la bottega, la fucina, il tempio della guaritrice e, in alcune città, la casa del Custode delle Gemme.
- **Un mondo vivo:** recinti con mucche, pecore e maiali, orti e spaventapasseri. Sulle strade fra un villaggio e l'altro ci sono viandanti e mercanti, falò con i ceppi intorno e santuari. Un santuario cura e dà difesa +25% per 5 minuti, una volta al giorno.
- **Battaglie epiche:** le città possono essere assediate. Si combatte a ondate insieme a 13–21 soldati alleati, e l'ultima ondata porta un signore della guerra. Gli assedi capitano da soli (dal livello 3) o arrivano come contratto «La battaglia di…». Le guardie e i soldati hanno la loro barra della vita.
- **Accamparsi** (tasto **T** o pulsante ⛺, fuori dai villaggi e senza nemici vicini): si monta la tenda e si accende il fuoco. Il campo è una zona sicura: i nemici non entrano, la vita torna in fretta e le pozioni si ricaricano prima. Puoi riposare (cura completa, passano due ore), dormire fino all'alba, cucinare un pasto (forza +25% per 3 minuti) o smontare il campo. Il campo compare sulla mappa.
- **Gemme del teletrasporto:** in alcune città il Custode delle Gemme vende la gemma della sua città. Il prezzo cresce con il livello della regione. Con il tasto **G** o il pulsante 💎 si sceglie la gemma, si attiva con una colonna di luce e parte il filmato del volo sulla mappa fino alla città.
- **La nuova mappa del mondo** (tasto **M**):
  - è dipinta dal terreno vero (boschi, fiumi e laghi, sabbia, neve, cenere) e ha la rete delle strade, città con mura, villaggi, dungeon, rosa dei venti e cornice;
  - si trascina con il mouse o il dito e si avvicina con la rotellina o i pulsanti ＋ − ◎;
  - le terre mai viste sono velate;
  - un clic su una regione apre la sua scheda: nome, livello, pericolo, luoghi, contratti, direzione e distanza;
  - nella scheda puoi impostare la regione come **destinazione**: la bandierina compare sulla mappa e nel resoconto, con la direzione, e si toglie quando arrivi.
- **Finestre dei contratti nuove:** la Bacheca è fatta di schede di pergamena con lo stemma e il colore della fazione, le stelle, la citazione del committente, le tappe con le icone (quella in corso evidenziata, quelle fatte barrate), gli imprevisti e le ricompense in evidenza. La reputazione ha le sue schede per fazione, e i reperti hanno una griglia. Anche il pannello J e il resoconto in alto a destra sono rifatti.
- **Schermate di caricamento:** ogni modalità ha la sua, dipinta e animata dal vivo:
  - la Storia: il castello di Aldoria di notte e i sei frammenti della Corona che si riuniscono;
  - Tomorrow: l'alba su colline senza fine con un viandante sul crinale;
  - Voxelia Dimension: la cabina che precipita nel vortice del tempo;
  - Voxelia Studio: una casetta che si costruisce cubo per cubo su un progetto;
  - i Mondi della community: un pianeta con le isole volanti.
  
  Ognuna ha una barra di avanzamento, le fasi e i consigli. Si salta con un tocco o un tasto. Con le cinematiche spente non compare.

---

## 7.16 — Tomorrow (22 ottobre 2026)

- **Il Mondo aperto diventa Tomorrow,** con una terra tutta nuova oltre i confini del regno, che si genera mentre cammini e non finisce mai. Ha un eroe e un salvataggio suoi; un eroe del vecchio Mondo aperto ci passa con livello, oggetti, reperti e reputazione.
- **Regioni senza fine:** il mondo è fatto di regioni di 64×64 caselle. Cammini oltre il bordo e sei nella regione accanto. Fiumi, laghi, boschi, dune e pareti di roccia continuano da una regione all'altra, e i sentieri si incontrano sempre sul bordo comune. Con un codice stanza tutti giocano nello stesso mondo.
- **Cinque biomi:** prati fioriti, boschi, deserti con mese e oasi, vette innevate e lande di cenere.
- **Villaggi** con case, abitanti con nome, mercante, fabbro, erborista, guaritrice, locanda e la Bacheca dei Contratti. Si rinasce nell'ultimo villaggio visitato.
- **Dungeon unici:** ognuno ha un nome proprio, un tema, da 2 a 5 piani, mostri suoi e un boss con nome e abilità mescolate.
- **Mostri che non si ripetono:** ogni zona del mondo ha le sue specie, varianti dei mostri del regno con colori, taglia, forza, velocità e nome propri («Lupo delle Ceneri», «Scheletro d'Ambra»...). Alcune colpiscono a distanza. In 169 regioni intorno alla partenza ci sono circa 500 specie diverse.
- **Livello senza limite:** più ti allontani dal villaggio di partenza, più mostri e bottino crescono.
- Accampamenti con un Campione, rovine con un forziere e raccolte del bioma. I forzieri aperti restano aperti.
- **Contratti fatti da zero:** sei fazioni nuove (Lega dei Villaggi, Compagnia dei Cartografi, Ordine della Fiamma, Mercanti di Strada, Custodi delle Rovine, Clan dei Cacciatori) e otto tipi: taglie, infestazioni, spedizioni nei dungeon, reliquie, assedi al villaggio, commissioni, messaggi da portare in villaggi lontani ed esplorazioni. Ogni tappa dice in che direzione andare.
- **Mappa del mondo** (tasto M): le regioni intorno con biomi, villaggi, dungeon, livello e i luoghi dei contratti.
- **In vista 3D** l'orizzonte mostra il mondo vero intorno alla regione: quello che vedi in lontananza è dove puoi camminare.

---

## 7.15 — La vista 3D (22 ottobre 2026)

- **Vista 3D.** Il mondo di Voxelia si può guardare in vero 3D. Si passa dalla vista classica alla vista 3D in qualsiasi momento: tasto **B**, pulsante **3D** in alto o menu di pausa. La partita continua uguale, nella Modalità Storia, nel Mondo aperto, in Voxelia Dimension e nei mondi di Voxelia Studio.
- **Telecamera:** segue l'eroe da dietro. Si gira con il tasto destro del mouse, con due dita sul telefono o con i pulsanti ⟲ ⟳, e si avvicina con la rotellina o con il pizzico. WASD e la levetta si muovono rispetto alla telecamera. Il clic funziona come sempre. Muri e alberi fra la telecamera e l'eroe diventano trasparenti.
- **Luce vera:** il sole segue l'ora del giorno e proietta le ombre. Il tramonto è arancione e di notte ci sono le stelle. Lampioni, torce e bracieri illuminano le strade, le taverne e i sotterranei, e nei dungeon l'eroe porta una lanterna.
- **Modelli più realistici:** sono quelli del gioco, ma resi come oggetti veri. Hanno spigoli arrotondati e la grana del loro materiale (erba, pietra, legno, sabbia, neve, metallo che brilla al sole). L'acqua si muove e riflette il cielo, la lava pulsa e i fili d'erba si piegano al vento.
- **Un mondo che non finisce ai confini:** attorno a ogni zona all'aperto il paesaggio continua fino all'orizzonte, partendo da quello che c'è sul bordo della mappa: campi e casolari, boschi, dune, laghi, coste e catene di montagne innevate, sfumati dalla foschia.
- **Opzioni della vista 3D** (Impostazioni → Vista 3D, o il menu di pausa): dettaglio Basso, Medio o Alto, ombre, erba, orizzonte lontano, velocità della telecamera e asse invertito. Se il gioco rallenta, la vista 3D abbassa da sola la risoluzione e poi il dettaglio; sui telefoni parte dal dettaglio Basso.
- Nei filmati, durante la pesca, la navigazione, le battaglie navali e nell'editor il gioco torna da solo alla vista classica, e riprende il 3D subito dopo.
- **Menu di pausa:** un ingranaggio sempre in vista in alto (o Esc quando non c'è niente di aperto) apre la pausa. Da lì si riprende, si sceglie la vista classica o 3D con le sue opzioni, si aprono impostazioni, aspetto dell'eroe e comandi, si salva o si torna al menu principale.

---

## 7.14 — Il Mondo aperto e la nuova musica di Aldoria (22 ottobre 2026)

- **La nuova musica della città: «Le vie di Aldoria».** Il tema della città è riscritto da capo e cresce come una giornata in piazza: un'apertura d'arpa, il tema al flauto con il ritmo puntato delle danze, il tema ripreso con il violino che risponde, un ponte più pensoso allo zufolo e il ritornello di festa agli ottoni, un tono sopra, con l'armonia e i tamburi pieni. Sostituisce il vecchio tema ovunque si sentiva: in città, nei quartieri, nei sei filmati girati ad Aldoria (prologo, giuramento, campione, verità, finale vero, ricordo) e nelle mappe di Voxelia Studio.
- **Il motore dei brani scritti** impara tre cose, valide per qualsiasi brano: ogni sezione può cambiare strumento solista, accompagnamento, basso, batteria, volume e tonalità; una seconda voce suona insieme alla melodia; un'armonia raddoppia la melodia una terza sotto.
- **Nuova modalità: Mondo aperto (anteprima).** Dal menu, con un eroe e un salvataggio tutti suoi: la partita della storia non viene toccata. Il regno anni dopo la caduta di Malakar, tutto aperto (anche il Borgo delle Ceneri), senza trama da seguire. Si gioca anche in stanza con gli altri.
- **La Bacheca dei Contratti**, in piazza accanto all'arrivo: ogni giorno di gioco quattro contratti nuovi (da «Stimato» in su anche un contratto d'onore), fino a tre alla volta. Ogni contratto nasce da un seme ed è unico: un committente di una delle sei fazioni, uno dei sette tipi (Taglia, Infestazione, Reliquia perduta, Indagine, Assedio, Commissione rara, Spedizione) con le sue tappe, un luogo scelto secondo il tuo livello, un bersaglio con nome.
- **Bersagli che si studiano:** sono Campioni con da 1 a 3 tratti (corazzato, furioso, rapido, rigenerante, evocatore, spinato, scudato), e i testimoni te li raccontano prima dello scontro. Gli assedi arrivano a ondate, l'ultima guidata da un capo, anche nei Campi, al Porto e nel Quartiere Nobile. Le reliquie sono custodite. Una colonna di luce indica bersagli, reliquie, testimoni e luoghi da difendere.
- **Patti e stelle:** tempo limitato, niente pozioni, scorta di Campioni, orda. Da 1 a 5 stelle; le ricompense crescono con le stelle: oro, esperienza, un oggetto unico (con 5 stelle sempre leggendario), un reperto e la reputazione con la fazione, su cinque gradi.
- **Oggetti unici.** Nel Mondo aperto bottino, forzieri, fabbro e bottega danno solo oggetti unici. Ogni oggetto nasce da un seme che decide forma, rarità, qualità, da 1 a 3 poteri fra 19 (fuoco, gelo, fulmine, veleno, vampiro, spine, schivata, rigenerazione, alchimia...), nome, una riga di storia e numero di serie. I leggendari hanno un nome proprio e un potere firmato: Eco, Sete di sangue, Tempesta, Baluardo, Seconda pelle o Fenice. La scheda dello zaino mostra tutto, compresa la provenienza. Nel salvataggio e negli scambi viaggia solo il seme e il gioco ricalcola il resto, così nessuno può gonfiare un oggetto a mano.
- **Scambi:** gli oggetti unici passano di mano con poteri e provenienza in vista, e chi li riceve li ritrova identici. Si scambiano anche i **reperti** (i trofei dei contratti, che si collezionano o si vendono alla bacheca) e le **pozioni**.
- **Server:** accetta negli scambi gli oggetti unici (con il seme controllato), i reperti e le pozioni.
- **Plugin:** il Guardiano (2.6) riconosce oggetti unici e reperti e non li scambia più per trucchi. Mercatino (1.3) e Case (1.6) conservano il seme degli unici.

---

## 7.13.3 — Manutenzione: il comando del plugin di esempio (21 ottobre 2026)

- **Plugin di esempio:** il suo comando `/boss` (quanti boss dei dungeon hai sconfitto) aveva lo stesso nome del comando del plugin Boss del mondo. Il server lo scartava a ogni avvio, con l'avviso «il comando /boss esiste già» nel registro, e il conteggio non si poteva vedere. Ora il comando si chiama `/vittorie`; i conteggi già salvati restano. `/boss` continua a mostrare il boss del mondo. Lo stesso vale per il plugin di esempio che il server crea in una cartella dei plugin vuota.
- **README:** versione attuale aggiornata; aggiunti i plugin Emote e fumetti, Il Sindaco di Aldoria e Speedrun dei dungeon e i file della realtà virtuale `8zg_xrui.js` e `8zh_xr3d.js`, che mancavano dagli elenchi.

---

## 7.13.2 — Contorni al loro posto e asce dritte in VR (21 ottobre 2026)

- **Realtà virtuale:** i contorni gialli del pulsante puntato finivano spostati (di molto nelle finestre appena aperte, come lo zaino). Nel visore il browser non disegna la pagina e le animazioni d'apertura delle finestre restavano ferme a metà, con i pulsanti veri rimpiccioliti e spostati rispetto alla foto mostrata nel pannello. Durante la VR le animazioni dell'interfaccia sono ora già concluse anche nella pagina, così contorni e clic cadono esattamente sui pulsanti che si vedono.
- **Prima persona:** asce e falci in mano avevano la lama girata di lato. Ora il filo guarda in avanti, verso il nemico, quando si alza l'arma per colpire (come il filo della spada).
- I lampi colorati nella vista del visore si spengono da soli anche se la pagina è ferma, e le icone che volano verso l'HUD non restano più immobili nel pannello.

---

## 7.13.1 — Le porte si attraversano anche negli occhi (21 ottobre 2026)

- **Realtà virtuale, prima persona:** passando da una porta o da un portale, la chiusura a nero si vedeva solo nel pannello dell'interfaccia sotto lo sguardo. Ora è una dissolvenza al nero davanti agli occhi, e il nuovo luogo compare quando si riapre.
- Anche i lampi colorati (colpi subiti, fulmini, crolli) ora si vedono nella vista del visore.

---

## 7.13 — Voxelia nella realtà virtuale: Meta Quest 3 (20 ottobre 2026)

### Entrare in VR
Nel browser del Meta Quest compare il pulsante **Entra in VR**, nel menu e in basso a destra durante la partita. Il gioco usa gli stessi modelli, gli stessi colori e la stessa interfaccia: non ci sono grafiche nuove fatte apposta per la VR. Serve un indirizzo **https** (il server pubblicato va già bene) oppure `localhost`. Dal menu si entra direttamente nella partita salvata.

### Prima persona
- Vedi il mondo con gli occhi dell'eroe, a grandezza naturale. Nella mano destra hai l'arma equipaggiata, nella sinistra lo scudo, e muovendo i controller vedi entrambi gli avambracci.
- **Combattimento con il movimento:** un fendente con il controller destro attacca, una stoccata in avanti è l'affondo, le due mani giù insieme fanno il colpo ad area. Restano anche i tasti: grilletto destro, impugnature, B per la schivata.
- **Camminare:** la levetta sinistra va dove guardi; puoi anche camminare davvero nella stanza. La levetta destra gira a scatti o in modo continuo.
- **Interagire:** punta una persona, una porta o un oggetto e premi il grilletto (o A); se è lontano l'eroe ci va da solo. A da solo usa quello che hai davanti. Sopra la cosa più vicina compare il suggerimento «A · Parla», «A · Entra»…
- Il raggio del controller compare solo quando punta qualcosa con cui interagire.
- L'interfaccia del gioco è un pannello sotto lo sguardo. Zaino, dialoghi, negozi, impostazioni e mappa si aprono su un pannello davanti a te.
- Durante filmati, visita guidata, navigazione e minigiochi si torna da soli allo schermo sospeso.

### Menu della VR
Grilletto sinistro puntato nel vuoto. Contiene i pulsanti della barra e le impostazioni del visore, che restano salvate:
- prima persona sì/no;
- rotazione a scatti di 30° o 45°, oppure continua;
- **vignetta** contro il mal di movimento: nessuna, leggera (la nuova scelta di base), media o forte;
- **distanza di visuale**: vicina, media, lontana o massima;
- velocità di camminata e altezza degli occhi.

### Finestre e menu nel visore
- Pulsanti, schede, tendine e cursori si usano con il raggio e il grilletto. Il pulsante puntato ha un **contorno giallo**, esattamente dove arriva il clic.
- Puntando una finestra, la **levetta destra su e giù la scorre**.
- I dialoghi si scrivono fino in fondo e le porte si aprono con A anche nel visore, dove il browser del Quest ferma le animazioni della pagina.

### Schermo sospeso e diorama
- Senza prima persona il gioco è un grande schermo sospeso: il raggio fa da mouse, la levetta sinistra muove l'eroe, la destra fa lo zoom. Premendo la levetta destra lo schermo torna davanti a te.
- Tenendo premuta la levetta destra per un secondo il mondo compare in 3D su un tavolo rotondo davanti a te.

### Correzioni dalle prime prove sul Quest
- I personaggi girati in diagonale sparivano dalla vista in prima persona: ora si vedono da ogni angolo.
- Il tasto A apriva i menu dell'interfaccia invece di interagire.
- I menu e le impostazioni non rispondevano ai clic.
- Le finestre aperte facevano rallentare il gioco: l'interfaccia ora si ridisegna molto meno spesso.
- I contorni dei pulsanti uscivano un po' dai bordi degli elementi: la foto dell'interfaccia usa le misure vere della pagina.
- Il server con https (`TLS_CERT` / `TLS_KEY`) si fermava all'avvio.

---

## 7.12.1 — Raccolte di nuovo in vista (20 ottobre 2026)

- **Picchi Gelidi:** uno dei Fiori di ghiaccio vicino al rifugio dell'Esploratrice Ilva finiva dentro una roccia e quasi non si vedeva. Ora sotto il fiore c'è il terreno; il resto della zona resta identico.
- **Quartiere Nobile:** due rose del Roseto erano coperte da un albero del viale e da un'aiuola. L'arredo sopra una raccolta ora si toglie, così tutte e dieci le rose si vedono.
- Il controllo vale per tutte le raccolte dei quartieri e dei biomi, non solo per queste.

---

## 7.12 — Biomi più grandi, il Colosseo vero, la mappa della zona e il ricordo di Aldoria Vecchia (15 ottobre 2026)

### Foresta, deserto e picchi rifatti
Le tre zone fuori dalle mura passano da 40×40 a **64×64 caselle** e hanno una pianta fissa: i luoghi restano al loro posto da una visita all'altra (cambiano solo nemici e forzieri). Dalla porta della città partono i sentieri che portano ai luoghi da visitare, con ponti di legno sull'acqua.
- **Foresta di Elmwood:** la radura delle lucciole, il cerchio di pietre con l'altare, la capanna del cacciatore, la torre di guardia in rovina, il lago con il ruscello, l'accampamento dei goblin con la palizzata davanti alla Tana, il cerchio delle fate e la **Grande Quercia** dove si nasconde il Troll. Querce, pini, betulle, cespugli, funghi e tronchi caduti.
- **Deserto di Khem:** l'oasi con le palme, l'accampamento della carovana con i cammelli, la **Piramide a gradoni** con la cima d'oro e la **Sfinge** di guardia, la città sepolta, la necropoli del Faraone con obelischi e sarcofagi, le ossa di una bestia gigante. Rupi di arenaria a terrazze, saguari, fichi d'india e alberi secchi.
- **Picchi Gelidi:** il rifugio degli esploratori, il **villaggio congelato dal Drago** con gli abitanti diventati statue di ghiaccio, il lago ghiacciato, le grotte di cristallo, la bocca della Fucina tra le rocce vulcaniche, il santuario con le bandierine e il covo del Drago di Brina con il suo tesoro. Pareti di roccia con la neve, abeti innevati e punte di ghiaccio che brillano di notte.
- **Tre interni nuovi con personaggi nuovi:** la capanna del **Cacciatore Ulrico** e la tenda del **Mercante Amir** (comprano i raccolti), il rifugio dell'**Esploratrice Ilva** (cura gratis).
- **Sei missioni nuove** e **tre raccolte nuove:** Erba Lunare, Scarabei dorati e Fiori di ghiaccio.
- Sotto alberi, cactus e rocce ora c'è il terreno (prima si vedevano caselle vuote), in tutte le zone aperte e nei muri «aperti» di Voxelia Studio.

### Il Colosseo
- **Fuori** è un vero anfiteatro: un'ellisse con tre ordini di arcate, le lesene, l'attico e le antenne con le bandiere, la piazza con le statue e i bracieri. Dall'alto si vedono le gradinate piene di spettatori e due gladiatori nella sabbia.
- **Dentro** è più grande (40×40): la sala d'ingresso con il Maestro Kael, il banditore, il tabellone e i gladiatori, il tunnel, la fossa dell'arena con le gradinate, la tribuna e le torce.

### La mappa della zona (tasto M)
- Fuori dalla città il tasto M apre la **pianta della zona in cui ti trovi**, con uscite, porte, personaggi, boss, forzieri e raccolte, e una legenda. Dentro una capanna o una tenda mostra la zona intorno con l'edificio evidenziato. In città resta la mappa di Aldoria.
- Anche la minimappa dei biomi mostra alberi, rocce e sentieri con i loro colori.

### Il ricordo del Moreau
La prima volta che entri in **Aldoria Vecchia** il Moreau ricorda il suo quartiere com'era **prima della nebbia**, in un filmato color seppia: il mercato del mattino, la piazza del pozzo, il campanile con la campana, la bottega del fabbricante di candele e gli incappucciati, la nebbia verde che sale dal pozzo, il fuoco e la fuga. Il quartiere intatto ha la stessa pianta delle rovine. Si rivede dalle Scene della storia.

### Il Borgo delle Ceneri e il Porto
- La porta rossa ovest della città è diventata un **cancello di ferro** come quelli degli altri lati, annerito dal fuoco, con le catene finché il Moreau non lo apre.
- Il **pozzo dell'Abisso Sommerso** è sulla banchina del Porto, in fondo alla strada che scende dalla città: più grande, con la luce verde-azzurra, la tettoia, le lanterne e un cartello.

### Filmati
- **La Corona di Voxel** è una corona vera: la fascia d'oro, le punte a giglio con le perle, il velluto rosso con il globo e la croce e le sei gemme incastonate.
- **Sotto la città** (prologo) è rifatta da zero: gli strati della terra, le cantine, il pozzo, il cerchio delle rune e l'Occhio.
- I personaggi **non affondano più nell'erba**: prima si disegna il pavimento, poi i personaggi.
- I capelli **non spuntano più dai cappelli**, anche nel gioco.
- Chi sta fermo è **girato dritto** e non più in diagonale.
- La Corona sta **sopra il piedistallo** e non dentro.
- Quando il Re si posa sul capo la Corona di Voxel non ha più la sua coroncina sotto, e gli occhi rossi si accendono sul suo viso.
- Davanti alla porta ovest il muro di mattoni **sale fila dopo fila** mentre i muratori lavorano.

### Pannello sviluppatore
- **Prova delle boss fight:** nella scheda «👑 Boss» si può affrontare qualsiasi boss del gioco, anche l'Abominio segreto, al livello e con la difficoltà che vuoi. È una partita a parte: niente viene salvato e niente arriva al server o alle classifiche.

### Correzioni
- **Camminata:** andando verso l'alto o in diagonale le gambe si muovevano al rallentatore. Ora il passo dipende dal tempo e non dalla posizione.
- Dal menu, i filmati girati nei dungeon a volte non partivano.
- L'immagine Docker del server prende il nome dal proprietario del repository e la versione dal gioco.

---

## 7.11.1 — Link cliccabili nella chat (14 ottobre 2026)

- **I link nella chat si aprono con un clic.** Gli indirizzi che iniziano con `http://`, `https://` o `www.` diventano link sottolineati e si aprono in una nuova finestra del browser, senza lasciare il gioco. Passando sopra con il mouse si vede l'indirizzo completo.
- Funziona per i messaggi dei giocatori e per gli avvisi del server e dei plugin.
- Un messaggio con un link può essere lungo fino a 200 caratteri (gli altri restano a 60), così gli indirizzi lunghi non vengono tagliati. Il fumetto sopra l'eroe mostra sempre solo l'inizio del messaggio.
- Per sicurezza diventano link solo gli indirizzi web: nient'altro viene trasformato, e la pagina aperta non può controllare la finestra del gioco.

---

## 7.11 — Un regno più difficile, l'Abominio in cinque fasi e tutti i filmati rifatti (14 ottobre 2026)

### Il regno è più difficile
Nella Modalità Storia l'eroe con l'equipaggiamento migliore non è più quasi intoccabile. I mondi di Voxelia Studio tengono l'equilibrio scelto dal loro autore.
- **Nemici più forti.** Nei dungeon vita e danni crescono del 10% a Facile, del 20% a Normale e del 30% a Difficile e Incubo. Fuori dai dungeon l'aumento è di tre quarti. I boss hanno un altro 15% di vita, e tutti i nemici ti notano da un po' più lontano.
- **Il branco.** Quando un nemico ti vede o viene colpito, chiama quelli che gli stanno vicino. Entrare in una stanza piena non vuol dire più affrontarli uno alla volta.
- **I Campioni.** Ogni tanto un nemico è un Campione: più grosso, con quasi il doppio della vita, danni più alti, più veloce e con attacchi più frequenti. Si riconosce dall'alone dorato ai piedi e dalla scritta «★ Campione» sopra la testa. Nei dungeon se ne incontrano di più a ogni ciclo (dall'8% dei nemici fino al 20%), fuori città sono rari, in città mai. Un Campione vinto lascia sempre un oggetto, più oro e due volte e mezzo l'esperienza.
- **Boss più aggressivi.** Usano le abilità più spesso. Quando sono già furiosi e scendono sotto un quarto della vita entrano nell'**ultima furia**: diventano più veloci, attaccano di più e usano un'abilità ogni tre o quattro secondi.
- **Pozioni.** Curano il 35% della vita (prima il 40%) e tra un sorso e l'altro passano 2,5 secondi (prima 1): in battaglia non si può più bere a raffica. Se premi troppo presto, sopra l'eroe compare quanto manca. Dai nemici cadono un po' meno spesso.
- **Armatura e falò.** L'armatura protegge un po' meno, e i falò dei dungeon curano più piano (3% della vita al secondo invece del 5%).
- **Cadere costa di più.** Si perde il 15% dell'oro a Normale e il 25% a Difficile (prima il 10%).
- La guida di Aldoria (nella mappa) avvisa dei Campioni e del branco.

### Il vero finale: l'Abominio in cinque fasi
La battaglia contro l'Abominio, sotto Aldoria Vecchia, ora è lunga e molto difficile. È divisa in cinque fasi, ognuna con il suo bersaglio, i suoi attacchi e un consiglio del fantasma di Malakar. I cerchi rossi a terra dicono sempre dove arriverà il colpo.
1. **Le braccia.** Quattro braccia schiacciano il punto dove sei e spazzano la stanza da un lato all'altro. Quando ne restano due colpiscono due volte di fila: dove sei e dove stai andando.
2. **Il ventre.** Piove acido che lascia pozze velenose, arrivano ondate di vomito a ventaglio, e ogni dieci secondi il ventre si chiude (non si può colpire) e libera le anime.
3. **L'eco della Regina.** Dal ventre squarciato esce l'ombra della Regina Elara, presa dall'Abominio la notte della nebbia. Si teletrasporta intorno a te, piange un anello di colpi (il Lamento) e chiama le anime, mentre l'Abominio continua a colpire. Non va uccisa ma liberata: quando la sconfiggi se ne va in pace e ti lascia la sua benedizione, +20% ai danni fino alla fine della battaglia.
4. **L'Occhio.** La testa si abbassa. Raggi dritti verso di te, anelli di colpi, anime e lo **sguardo che ruota** per la stanza: bisogna corrergli dietro, non davanti.
5. **Il cuore.** La nebbia si stringe verso il centro della stanza e fa male a chi resta fuori, e arrivano tutti gli attacchi insieme. Il fantasma di Malakar ti protegge con uno scudo ogni 14 secondi. Dopo 75 secondi l'Abominio impazzisce e ogni colpo fa più male.
- A Normale, al livello 17-18 con l'equipaggiamento epico, la battaglia dura sei o sette minuti e servono parecchie pozioni.
- Anche il dialogo con il fantasma di Malakar prima della battaglia racconta tutte le fasi.

### Tutti i filmati rifatti
- **Girati nei luoghi veri del gioco.** La sala del trono, la piazza della fontana, la porta ovest, il porto, Aldoria Vecchia, la stanza del culto, la cappella, le prigioni, la fucina di Borin, i dungeon dei frammenti, la Cittadella e la stanza dell'Occhio, con gli stessi edifici, arredi, luci e abitanti che vedi giocando. I ricordi e le visioni hanno scene disegnate apposta.
- **Personaggi nuovi per la storia.** Aldric il Primo, Aldric e Malakar da giovani e da bambini, i muratori che chiudono la porta ovest, bambini e abitanti in fuga, la Regina Elara. L'eroe compare con il suo equipaggiamento vero.
- **Niente più scatti.** I personaggi camminano lungo le strade, mai nell'acqua o dentro i muri. Partono e si fermano con dolcezza, si girano verso dove vanno o verso chi parla, ed entrano in scena camminando o con una dissolvenza: nessuno compare o sparisce di colpo, e nemmeno gli oggetti.
- **Come al cinema.** Bande nere, sottotitoli con il nome di chi parla, musica e suoni per ogni inquadratura. Si salta con «Salta». Sui telefoni in verticale l'inquadratura si avvicina un po', così i personaggi non diventano minuscoli.
- **Il prologo** racconta la storia della Corona dall'inizio: la fondazione di Aldoria, la forgia della Corona, ciò che dorme sotto la città, i due fratelli da bambini, il Re Lich, la notte della nebbia, i sei frammenti e i loro signori, la porta ovest murata, e l'eroe che attraversa la piazza.
- **Scene nuove:**
  - **Il settimo cuore**: l'eroe trova il frammento nel pozzo prosciugato della vecchia piazza;
  - **La notte della nebbia**: quando trovi l'ultimo pezzo della verità, vedi come sono andate davvero le cose ad Aldoria Vecchia;
  - nel **vero finale**: l'arresto di Aldric nella sala del trono, i fiori di Malakar davanti alla porta ovest, l'incoronazione in piazza e Borin che distrugge la Corona sull'incudine;
  - nella **festa del Campione**: la piazza in festa con il Re, Ryan, Stefano, Dino, Gilda, Borin e Mira, il bardo che suona e i bambini che ballano.
- **I ricordi dei frammenti** (uno per frammento, nell'ordine in cui li trovi) partono dalla stanza del signore appena sconfitto.
- Anche **la battaglia navale** (la tempesta, l'arrembaggio, il tesoro del Capitano Scarlatto) e **Voxelia Dimension** (la cabina blu che si materializza nella Foresta di Elmwood e il ritorno a casa all'alba) hanno filmati veri.
- Ogni filmato si vede **una volta sola** durante la partita e poi si rivede dal menu, in **Scene della storia**.
- Durante un filmato i banner, il nome della zona e i messaggi aspettano la fine invece di comparire sopra le immagini, e la ruota delle azioni resta nascosta.

### Correzioni
- **Battaglie di Ryan il Pelato:** alcune truppe nascevano dentro la base centrale e restavano bloccate lì per tutta la battaglia. Ora nascono sulla casella libera più vicina, verso il nemico, e se restano incastrate cercano da sole la strada intorno agli ostacoli.
- I messaggi in basso compaiono sopra la ruota delle azioni: prima finivano mezzi coperti.

---

## 7.10 — Armi vere in mano, una musica per ogni edificio e caccia ai bug (13 ottobre 2026)

### L'equipaggiamento si vede davvero
- **L'arma in mano non è più una barra colorata accanto al braccio.** Ogni tipo ha il suo modello voxel, preso dalle icone dello zaino: spada con guardia e pomo d'oro, pugnale, ascia con la lama di fianco, martello, lancia, tridente, bastone con la sfera e falce. La parte in metallo ha il colore della rarità, impugnatura e finiture sono in legno e oro.
- **Anche elmo, corazza e scudo hanno il loro modello**, semplice ma riconoscibile:
  - **elmi:** elmo con paranaso e cresta d'oro, corona con le gemme, cappuccio che scende sulle spalle, maschera del faraone con il copricapo a strisce;
  - **corazze:** armatura a piastre con spallacci e cintura, cotta di maglia con le maniche corte e gli anelli, tunica lunga con la fascia d'oro;
  - **scudi:** scudo a goccia con la croce, brocchiere rotondo e pavese alto, portati sul braccio sinistro e rivolti in avanti.
- Arma e scudo seguono il braccio in tutte le animazioni: fendente, affondo, colpo ad area, Palmo del Drago e Respiro della Tigre.
- **Gli altri giocatori ti vedono con il tuo equipaggiamento vero**, nel mondo e nel ritratto del profilo. Lo vedi anche nell'anteprima dell'aspetto (tasto C) e nelle scene.
- **Gli oggetti a terra mostrano il loro modello**, piccolo e fluttuante, invece di un cubetto colorato.
- Il **Pavese** ha la sua icona, uno scudo alto e rettangolare. Prima usava quella dello scudo normale.

### Una canzone per ogni edificio
Prima quasi tutti gli interni suonavano lo stesso valzer. Ora **41 edifici hanno ognuno il suo brano**, scritto a tema con il nome:
- la **Taverna del Drago Ubriaco** suona una giga con violino e battimani;
- la **Fucina di Borin** batte sull'incudine, e il **Cantiere Navale** martella le chiglie;
- il **Tempio della Luce** ha un inno per coro;
- la **Cappella in rovina** ha un organo triste;
- la **Biblioteca Arcana** suona un tema lidio misterioso;
- il **Faro di Aldoria** ha campane lontane sopra il rumore delle onde;
- il **Casinò** balla un tango per fisarmonica;
- il **Palazzo del Conte** e la **Sartoria di Ottavia** hanno minuetti per clavicembalo;
- la **Casa di Rosa** ha un valzer da carillon;
- la **Caserma** marcia con piffero e tamburi;
- la **Scuderia** galoppa;
- il **Mulino** gira in tondo;
- la **Segheria** canta con il respiro della sega;
- la **Banca** ticchetta come un orologio;
- l'**Osservatorio** suona note lunghe come le stelle;
- e così via per ogni casa, villa, bottega e magazzino.

Le stanze di uno stesso edificio, cioè i piani, l'archivio, le camere e la cupola, tengono la stessa musica, così salendo le scale il brano non ricomincia.

Per scriverle sono arrivati **11 strumenti nuovi**: arpa celtica, organo, carillon, liuto, clavicembalo, fisarmonica, zufolo, coro, marimba, violino e banjo. Sono arrivati anche suoni nuovi (incudine, legnetto, sega, onda del mare), la scala misolidia e il basso del tango. **In Voxelia Studio** si possono usare nell'editor dei brani, e le 41 musiche compaiono nell'elenco delle musiche delle mappe.

### Corretto: la caccia ai bug
Un lungo playtest automatico di tutto il gioco ha controllato tutte le zone, i dialoghi, i dungeon giocati dall'inizio alla fine, le missioni, le porte, i tasti, il salvataggio, il multigiocatore, il telefono e il tablet. Ecco cosa ha trovato:
- **Il tasto C apriva l'aspetto dell'eroe ma non lo chiudeva**: bisognava premere Esc. Ora C apre e chiude.
- **Le finestre finivano una sopra l'altra.** Aprendo zaino, missioni, diario, classifica, giocatori, aspetto, opzioni o mappa (con i tasti, dalla barra o dal menu touch) si chiudono le altre. Uno scambio in corso non viene toccato.
- **Nei dungeon un falò poteva nascere sopra un forziere**, una pagina di diario o un oggetto, e lo chiudeva dentro il fuoco e i ceppi. Ora i falò lasciano libere quelle caselle.
- **Il bottino del boss e i premi dei forzieri potevano cadere dentro un muro** o un arredo, se il boss moriva contro una parete. Succedeva in quasi tutti i dungeon. Ora cadono sulla casella libera più vicina e si raccolgono sempre.
- **«Togli» sul pugnale di base regalava un pugnale nuovo ogni volta**, riempiendo lo zaino di pugnali. Ora il pugnale di base non si toglie: per cambiarlo si equipaggia un'altra arma.
- **Tre armi uniche facevano l'affondo sbagliato.** Ora il Tridente dei Mille Duelli fa la stoccata della lancia, la Mannaia di Grugnak il fendente dell'ascia e il Pungiglione Regale l'affondo di stocco. Prima facevano tutte l'affondo della spada, anche se il modello diceva altro.
- **La barra della vita poteva mostrare 0 con l'eroe ancora vivo** (con meno di un punto di vita). Ora il numero si arrotonda per eccesso.
- **L'esperienza per salire di livello aveva i decimali**, per esempio «XP 0/31.5». Ora è sempre un numero intero.
- Armi, elmi e scudi con nomi diversi da quelli classici vengono riconosciuti, anche negli oggetti creati con Voxelia Studio: mazza, daga, coltello, scettro, bacchetta, alabarda, picca, tiara e rotella.
- Il gioco ha la sua icona nella scheda del browser. Prima, giocando con il server, la console segnalava un errore 404 per l'icona mancante.

---

## 7.9.4 — Battaglie di Ryan: si esce di nuovo (12 ottobre 2026)

- **Corretto:** alla fine di una battaglia di Ryan il pulsante **«Torna in caserma da Ryan»** non rispondeva al tocco o al click, e non si riusciva a uscire. Ora funziona sia dopo una vittoria sia dopo una sconfitta.
- Il pannello della battaglia non si ricostruisce più a ogni istante: i pulsanti restano fermi mentre li tocchi, anche durante la battaglia.

---

## 7.9.3 — Comandi touch adattati a ogni dispositivo (11 ottobre 2026)

- Joystick e pulsanti **si adattano da soli** al dispositivo e si riadattano quando giri lo schermo o cambi la grandezza della finestra:
  - **telefoni piccoli** (come l'iPhone SE): pulsanti più compatti;
  - **telefoni** normali e grandi: grandezza piena;
  - **pieghevoli aperti e tablet piccoli** (come l'iPad mini): pulsanti più grandi;
  - **tablet** e **tablet grandi** (come l'iPad Pro): pulsanti ancora più grandi, ma meno di quanto cresce lo schermo, perché il pollice resta lo stesso.
- **Telefono in orizzontale:** pulsanti un po' più piccoli, perché lo schermo è basso, e le abilità vanno in fila accanto ai pulsanti invece che in colonna, così non finiscono sopra la minimappa. Sugli schermi molto allungati i comandi sono un filo più piccoli.
- I pulsanti piccoli non scendono mai sotto i 40 pixel, così restano comodi da toccare.
- Sui tablet anche la chat è più larga e mostra più messaggi, e il menu a griglia è più grande.
- **Impostazioni → Comandi**:
  - nuova opzione **Adatta da solo i comandi al dispositivo**, attiva di base;
  - la scritta **Rilevato** dice che dispositivo il gioco ha riconosciuto e che grandezza ha scelto;
  - la **Grandezza dei pulsanti** si aggiunge a quella automatica, per farli un po' più grandi o più piccoli.
- Le posizioni scelte con l'editor dell'HUD restano valide anche quando cambia la grandezza.

---

## 7.9.2 — Joystick allineato al dito (11 ottobre 2026)

- **Corretto:** se il joystick veniva ingrandito o rimpicciolito con l'editor dell'HUD, la levetta non stava più sotto il dito. La base compariva spostata, tanto più quanto più era ingrandita, e la levetta si muoveva meno del dito. Ora base e levetta seguono il dito esattamente a qualsiasi grandezza, in verticale e in orizzontale.
- **Corretto:** quando alzavi il dito, la base del joystick non tornava al suo posto ma restava nell'angolo in alto della zona.
- Il raggio del joystick ora corrisponde a quello che si vede, anche con il telefono in orizzontale, dove i pulsanti sono un po' più piccoli.

---

## 7.9.1 — Comandi touch personalizzabili (11 ottobre 2026)

- Joystick e pulsanti touch si **spostano e si ridimensionano** con l'editor dell'HUD (Impostazioni → Interfaccia → Personalizza l'HUD, oppure Impostazioni → Comandi → **Personalizza i comandi**). Ogni pulsante è indipendente: joystick, Colpo, Affondo, Schiva, Pozione, il pulsante verde «usa», le abilità e il Menu.
- Sul telefono l'editor dell'HUD è più comodo:
  - Si tocca un elemento per sceglierlo, che si illumina di azzurro, e lo si trascina dove si vuole.
  - Una sola barra in alto contiene nome e grandezza dell'elemento scelto, con i pulsanti **−**, **+** e **↺ Al suo posto**.
  - La barra si sposta in basso con **⇅** e si fa trasparente mentre trascini.
- Con il telefono **in verticale** e **in orizzontale** si possono avere due disposizioni diverse: ognuna si ricorda la sua.
- Anche la **chat** si può spostare sul telefono, e nell'editor si vede anche quando è vuota.
- Il pulsante «usa» e le abilità si vedono nell'editor anche quando non sono attivi, così si possono sistemare in anticipo.
- Su computer ogni elemento dell'HUD ha anche il pulsante **↺** per rimetterlo al suo posto, oltre al doppio clic.

---

## 7.9 — Comandi per telefoni e tablet (11 ottobre 2026)

Sui telefoni e sui tablet Voxelia si gioca con **joystick e pulsanti sullo schermo**, come un gioco per cellulare. Su computer non cambia niente.

### Muoversi
- **Joystick** in basso a sinistra: si tocca un punto qualsiasi di quella zona e il joystick parte da lì. L'eroe va nella direzione del dito, anche in diagonale, e si ferma quando lo alzi.
- Si può ancora **toccare un punto della mappa** per andarci, toccare un nemico per attaccarlo e un personaggio per parlarci.
- **Due dita** sulla mappa per lo zoom. Un tocco sulla **minimappa** apre la mappa grande.

### Combattere
- A destra c'è il grande pulsante rosso **Colpo**, con intorno **Affondo**, **Schiva** e **Pozione** (con il numero di pozioni rimaste). Durante la ricarica il pulsante si scurisce come un orologio e mostra i secondi che mancano.
- Le **abilità** imparate dal Maestro Dino compaiono sopra, una per pulsante, ognuna con la sua ricarica.
- Pesca, scavo, duelli e battaglia navale continuano a usare i loro pulsanti grandi, già fatti per il tocco.
- Un pulsante verde compare quando hai vicino qualcosa da usare e dice cosa fa: **Parla · Capitano Marcus**, **Apri**, **Raccogli**, **Entra**, **Leggi**, **Pesca**, **Dormi**...

### Menu e chat
- Il pulsante **Menu** sostituisce la ruota delle azioni e apre una griglia con zaino, missioni, diario, mappa, aspetto dell'eroe, classifica, giocatori, chat e opzioni.
- La **chat** resta nascosta finché non la apri dal menu e si richiude da sola dopo l'invio. I messaggi si vedono comunque sopra il joystick.
- I comandi si fanno da parte da soli quando apri una finestra, parli con qualcuno o parte una scena, e durante il giro della città e le battaglie sul campo.
- I testi di benvenuto e del giro della città spiegano i comandi touch invece dei tasti.

### Impostazioni → Comandi
- **Joystick e pulsanti sullo schermo**: automatici (solo su telefoni e tablet), sempre (anche su computer con lo schermo touch) oppure mai.
- **Grandezza dei pulsanti**: dal 70% al 140%.
- **Mancini**: joystick a destra e pulsanti a sinistra.
- **Vibrazione** quando premi un pulsante, sui telefoni che la supportano.
- Funziona sia in verticale sia in orizzontale e tiene conto dei bordi arrotondati e della tacca dello schermo.

---

## 7.8.2 — Messaggi del server più lunghi (10 ottobre 2026)

- I messaggi del server e dei plugin nella chat **non vengono più tagliati**. Prima ogni riga si fermava a 200 caratteri e si vedevano al massimo 12 righe. Ora le righe lunghe vanno a capo da sole, su una virgola o uno spazio, e un messaggio può arrivare a 60 righe. Se un messaggio è ancora più lungo, l'ultima riga dice quante righe mancano.
- **/plugin** elenca un plugin per riga, in ordine alfabetico, con versione e descrizione, e dice quanti sono.
- Anche **api.say** dei plugin manda i testi lunghi su più righe invece di tagliarli. **api.announce** arriva fino a 300 caratteri, prima erano 160.
- I nomi dei plugin possono essere lunghi fino a 60 caratteri (prima 40) e le descrizioni fino a 300 (prima 200).

---

## 7.8.1 — Portale dopo il boss, risposte nei dialoghi e un'icona sola per ogni cosa (10 ottobre 2026)

### Il portale dopo il boss
- Sconfitto il boss di un dungeon, il **portale per tornare in città** non compare più sotto i piedi dell'eroe, sopra il bottino. Si apre a qualche passo di distanza, in un punto libero e raggiungibile, lontano dagli oggetti lasciati dal boss, dal forziere e dal Frammento della Corona: un clic sbagliato mentre raccogli non ti porta più fuori.
- Se entri nel portale lasciando a terra il **Frammento**, degli **oggetti** o il **forziere ricco** ancora chiuso, il gioco ti chiede prima se vuoi davvero uscire (**Resta e raccogli** o **Esci comunque**).

### Le risposte nei dialoghi
- Quando fai una domanda a un personaggio (il Re Aldric, Malakar, il Moreau...), la **risposta la dice lui, nella battuta in alto** accanto al ritratto, con sopra la domanda che hai fatto. Prima finiva in fondo alla finestra e bisognava scorrere per leggerla.
- A ogni nuova battuta la finestra torna in cima, e riaprendo il dialogo il personaggio ti saluta di nuovo invece di ripetere l'ultima risposta.

### Un'icona sola per ogni cosa
- La **moneta d'oro** è la stessa dell'HUD ovunque: ricompense delle missioni, prezzi nei negozi, casinò, forziere, oro che vola sopra l'eroe, editor, Mondi della community.
- Lo stesso vale per tutte le cose che avevano due icone diverse: ora si usa sempre quella dell'HUD per cuore, esperienza e gemme, pozioni (anche quelle verdi e viola), spada, spade incrociate, scudo, mirino, trofeo, zaino, gruppo, esplosione, portale, pugnale, ingranaggio, pergamena, libro, stella, forza, pietra, corona, sole, luna, spunta, forziere, gioca, teschio, nota, schermo, fulmine, ciak, gamepad, mappa e freccia del cursore. Le icone doppie sono state tolte dal gioco.

---

## 7.8 — Icone voxel ovunque e Mondi della community in stile Voxelia (10 ottobre 2026)

### Icone voxel in tutto il gioco
- Le **icone a cubetti** di Voxelia Studio ora sono le icone di **tutto il gioco**: menu, Modalità Storia, impostazioni, dialoghi con gli abitanti, missioni, negozi, fucina, erborista, casinò, pesca, zaino, diario, mappa, pannello sviluppatore, scene della storia e Mondi della community. Non si vedono più emoji del sistema, che cambiavano aspetto da un computer all'altro.
- **70 icone nuove** disegnate nello stesso stile: cuore e cuore vuoto, trofeo, medaglie d'oro, d'argento e di bronzo, fotocamera, registrazione, videocamera, attrezzi, barca, ancora, profilo e gruppo, esplosione, portale, sole, alba e tramonto, croce di cura, zaino, clessidra, stretta di mano, bersaglio, etichetta, bandiera a scacchi e bandiera bianca, cappello da cowboy e cilindro, corazza, catene, castello, schermo, gamepad, nebbia, nuvola e pioggia, ciliegie, limone, campana, sette e slot machine, roulette, carte, pistola, corno, borse, galassia, transenna, rovina, abete, deserto, montagna, tronco, pugnale, lucchetto aperto, tridente, arco, cavallo, boccale, quadro, festa, piccone, braccio forte, occhio sbarrato e altre.
- Anche i **numeri che volano** sopra l'eroe (oro raccolto, colpi critici, cure) usano le icone voxel.
- La **roulette** del casinò e la **ruota delle azioni** nelle impostazioni hanno un'icona tutta loro, non più quella del Parco giochi.
- Le icone già fatte apposta per il gioco (quelle dell'HUD, della ruota e delle impostazioni) restano com'erano.

### Mondi della community in stile Voxelia
- Il browser dei mondi ora sembra una **bacheca del gioco**: barra di legno con il titolo dorato, schede con il bordo a cubetti e l'ombra sotto, pannelli come quelli dei dialoghi (chiari o scuri secondo il tema del gioco), nastro rosso «In evidenza», stelle dorate, pulsanti come quelli del resto di Voxelia. Dietro si vede il mondo del menu, leggermente sfocato.
- Anche la **finestra di pubblicazione** e le finestre di conferma hanno lo stesso aspetto, con l'anteprima della scheda uguale a quella vera.
- La ricerca ha la sua icona dentro il campo, e mentre il browser è aperto il menu dietro non si vede più in trasparenza.

### Correzioni
- **Menu**: le schede e la barra in basso non compaiono più due volte all'avvio. Il menu veniva mostrato prima che il gioco fosse pronto e poi ripartiva con la sua animazione; ora compare una volta sola, già animato. Anche la barra in basso non si ripete più dopo tre secondi.
- **Voxelia Studio**: la barra di stato in basso occupa tutta la larghezza dello schermo, senza i due angoli vuoti sotto gli strumenti a sinistra e sotto il pannello a destra.

---

## 7.7 — Mondi della community, scene della storia e modalità sviluppatore (9 ottobre 2026)

Questa versione **unisce le due 7.6** uscite in parallelo: «Voxelia Studio più professionale» (qui sotto, tutta intera) e «Mondi della community» (descritta in questa pagina). Le modifiche di tutte e due sono state messe insieme riga per riga: l'editor ha i nuovi strumenti, le icone voxel e tutti gli asset del gioco **e** il pulsante **Pubblica**; anche i timbri e le decorazioni dei mondi pubblicati passano dai controlli di sicurezza.

### Il menu
- La **Voxelia Dimension** è nascosta dal menu per ora (resta raggiungibile dal pannello sviluppatore).
- Il racconto della Corona spezzata non sta più sotto il titolo: è all'inizio della **Modalità Storia**, sopra la scelta dell'eroe.
- Nella Modalità Storia, accanto al **Prologo**, c'è **🎬 Scene della storia**: i filmati già visti si possono rivedere quando si vuole (quelli non ancora scoperti restano coperti).
- Corretta l'icona del **Parco giochi** nel menu, che appariva come una macchia arancione.

### Il prologo rinnovato
- Ogni scena del prologo ha la **sua musica**, presa dalle colonne sonore del gioco: il castello, la città in festa, Aldoria Vecchia, la cittadella del Re Lich, i dungeon, la notte del sigillo.
- I personaggi sono quelli **veri del gioco**, con le loro animazioni: Re Aldric che cammina nella sala del trono, gli abitanti di Aldoria al mercato (il banditore, il giardiniere, il pescatore, l'attore, lo stalliere), **Malakar con l'aspetto del Re Lich** e la Corona che gli si spezza sopra la testa, la sentinella, il carceriere e il re davanti al quartiere murato.

### Scene della storia
Dieci nuove **scene come in un film**, con inquadrature, telecamera che si muove, bande nere, cartelli del titolo, nomi di chi parla e musica, che raccontano la lore tra un capitolo e l'altro:
- **Il giuramento** (quando il Re ti affida la missione): Aldric racconta di Malakar, suo fratello, cresciuto con lui nel cortile del castello e cacciato per le arti proibite.
- **Sei ricordi dei frammenti**: ogni frammento della Corona, appena raccolto, mostra un ricordo diverso. Chi l'aveva custodito (Grugnak il Re Goblin, la Necromante Velka, la Sfinge Antica, la Regina dei Ragni, Ignis Signore della Fiamma, il Leviatano) e, nell'ordine in cui li trovi, i pezzi della verità su Malakar: la notte della tempesta, la voce sotto Aldoria Vecchia, i due fratelli sulle mura, la città in fiamme, la fuga verso il Vuoto e l'ultimo segreto.
- **La Corona di Voxel**: il Re ricompone la Corona... e per un attimo i suoi occhi si accendono di rosso.
- **La caduta di Malakar**: le ultime parole del Re Lich nel Vuoto, subito dopo la vittoria.
- **Il Campione di Aldoria**: la città in festa, le campane, i coriandoli, e la fine del primo atto.
- Le scene si saltano con **Salta ▸** e ognuna si vede una volta sola giocando. In **Impostazioni → Animazioni** c'è l'interruttore **Scene della storia** per spegnerle.

### Pannello sviluppatore
- In basso a destra nel menu c'è un piccolo pulsante **🛠**: chiede un **codice**. Con il codice giusto si attiva la **modalità sviluppatore**, che resta attiva su quel dispositivo finché non la si disattiva (in gioco si apre con il pulsante 🛠 o con **F9**).
- **Filmati**: si possono guardare tutti, dal prologo alle scene della storia, gli arrivi nei luoghi, i finali, la caccia al tesoro, i filmati dei dungeon.
- **Luoghi**: **tutte le zone del gioco**, anche quelle che normalmente non si possono visitare o che si aprono solo più avanti: la città e i dintorni, tutti gli interni, **ogni piano di ogni dungeon**, il mare e le battaglie navali, i luoghi della Voxelia Dimension e le zone speciali e segrete. Un clic e ci si è dentro.
- **Strumenti**: partita di prova ad Aldoria (eroe già forte, oro e pozioni), livelli, oro, pozioni, cura, tutti i frammenti, un'arma leggendaria, ora del giorno, **invincibilità**, **velocità ×2 / ×4**, riavvio del tour della città.
- Le partite fatte in modalità sviluppatore **non vengono salvate**: una scritta in alto lo ricorda, e i salvataggi veri restano intatti.

### Mondi della community
I mondi creati con Voxelia Studio si possono **pubblicare sul server** e trovare in un **browser dei mondi** dentro il gioco: chi gioca su quel server li gioca, dà le stelle, scrive recensioni e commenti. I mondi che ricevono tante partite e recensioni in poco tempo finiscono **in evidenza** nella prima pagina.

#### Il browser dei mondi
- Si apre dal menu principale (**🌐 Mondi della community**) e dal Parco giochi.
- **Prima pagina**: in alto i mondi **in evidenza** (con il video di anteprima che parte da solo, e il motivo: per esempio «🔥 12 partite e 4 recensioni nelle ultime 48 ore»), poi le file **Di tendenza**, **Appena pubblicati**, **I più votati**, **I più giocati** e i generi.
- **Esplora**: tutti i mondi, con ricerca per titolo, autore e descrizione, filtro per genere e ordine a scelta (di tendenza, i più nuovi, aggiornati di recente, i più votati, i più giocati, i più amati).
- Ogni mondo ha la sua **copertina**; passando sopra con il mouse parte il video di anteprima.
- **La scheda del mondo**: galleria con immagini e video, titolo, **nome dell'autore** (si clicca per vedere tutti i suoi mondi), generi, data di pubblicazione e di aggiornamento, numero di mappe, personaggi e missioni.
- **Statistiche**: visualizzazioni, partite, giocatori diversi, quanti l'hanno finito, preferiti. Visite e partite si contano una volta sola per persona in poco tempo, e quelle dell'autore non contano.
- **Recensioni a stelle**: media delle stelle, numero di recensioni e grafico con quante ne ha di ogni voto. Ognuno lascia una recensione (da 1 a 5 stelle, con un testo facoltativo) e può cambiarla o toglierla. Non si può recensire un proprio mondo.
- **Commenti**: per parlare con l'autore e con gli altri giocatori, con «Rispondi»; i commenti dell'autore sono evidenziati. Ognuno può eliminare i suoi, e l'autore anche quelli sul suo mondo.
- **❤ Preferiti**, **🚩 Segnala** (all'admin del server) e, se l'autore lo permette, **📥 Copia nel Parco giochi** per studiare il mondo nell'editor.
- **Gioca** scarica il mondo e lo fa partire con un salvataggio tutto suo: la volta dopo compare **Continua**. Se l'autore ha aggiornato il mondo dopo la tua ultima partita, la scheda te lo dice. Uscendo dal mondo si torna alla sua scheda, e alla fine il gioco ti invita a lasciare una recensione.

#### Pubblicare dall'editor
- Nuovo pulsante **🌐 Pubblica** in alto nell'editor (e 🌐 accanto a ogni mondo nel Parco giochi). La finestra mostra a destra **come apparirà la scheda** nel browser.
- **Titolo, descrizione, generi** (fino a 4 tra Avventura, Storia, Dungeon, Esplorazione, Rompicapo, Combattimento, Arena, Mistero, Horror, Divertente, Rilassante, Breve, Lungo, Per tutti) e la scelta se permettere ad altri di copiarlo.
- **Anteprime**: fino a 8 immagini e un video, da ordinare a piacere, con la **copertina** a scelta.
  - **📷 Inquadra e scatta**: l'editor si fa da parte, compare un riquadro 16:9 e si muove la vista per inquadrare. La foto esce senza griglia, cartelli e aiuti dell'editor.
  - **🖼 Carica immagini** dal computer (ridotte da sole a 1280×720).
  - **🎬 Registra un video** fino a 20 secondi muovendo la vista, oppure **🎥 Video con giro automatico**: la telecamera passa da sola per i punti più belli della mappa (partenza, edifici, personaggi, porte, forzieri).
  - Anche **durante ▶ Prova** ci sono i pulsanti **⏺ Video** e **📷 Foto**: si registra mentre si gioca e l'anteprima aspetta nella finestra di pubblicazione.
- Il **controllo del mondo** avvisa se ci sono problemi gravi prima di pubblicare.
- Dopo la pubblicazione si può **aggiornare il mondo e l'anteprima** o **solo l'anteprima** (titolo, descrizione, generi, immagini, video) senza toccare il mondo; anche dalla scheda nel browser con **✏ Modifica l'anteprima**.
- **👤 Il mio profilo**: il **nome da autore** (sul server è solo tuo), il **codice personale** per usare i tuoi mondi anche da un altro computer o telefono, l'elenco dei mondi pubblicati con tutte le statistiche, e i pulsanti per aprirli nell'editor, **nasconderli** o **ritirarli**.

#### Server e pannello admin
- Il server salva tutto nella cartella **mondi/** accanto a server.js (o in MONDI_DIR): l'indice con schede, recensioni e commenti, i file dei mondi e le anteprime. Controlla il vero formato di immagini e video, limita i caricamenti troppo grandi o troppo frequenti e rispetta i ban.
- Nel pannello admin c'è la nuova pagina **🌐 Mondi**: elenco dei mondi con partite, stelle e segnalazioni; **⭐ Metti in evidenza** a mano; **nascondi**, **elimina**, **blocca un autore**; segnalazioni, commenti e recensioni da controllare ed eliminare; un interruttore per chiudere pubblicazioni, recensioni e commenti.

#### Sicurezza
- I testi dei mondi che arrivano da fuori (pubblicati o importati da file) restano sempre testo: nomi, battute e descrizioni non possono far eseguire codice a chi gioca o apre il mondo nell'editor, e identificativi, colori e decorazioni vengono controllati prima di caricare il mondo.

---

## 7.6 — Voxelia Studio più professionale (9 ottobre 2026)

### Corretto
- **Le decorazioni messe nell'editor non si vedevano.** Il disegno veloce introdotto nella 7.4 ricordava le caselle d'erba vuote come «niente da disegnare» e non le ricontrollava più: alberi, arredi e anche i muri dipinti su una casella vuota restavano invisibili finché non si cambiava mappa. Ora ogni casella modificata (e quelle accanto) viene ridisegnata subito.

### Tutti gli asset del gioco nell'editor
- **69 terreni nuovi** presi dai luoghi del gioco: i prati di ogni quartiere di Aldoria, Dusty Creek, Londra, Parigi, il fronte, la stiva, Aldoria Vecchia, le battaglie, le strade di ogni luogo e i pavimenti di tutti gli interni (taverna, biblioteca, ville, teatro, motel, caserma, osservatorio, castello...), più la Piramide, la Fucina Infernale e l'Abisso. Ora i terreni sono 98.
- **30 muri nuovi**: i muri dei sette dungeon con i loro ornamenti (cristalli della Tana, nicchie della Cripta, fregi d'oro della Piramide, ghiaccio, lava, coralli dell'Abisso, rune del Vuoto), le mura di ogni luogo del gioco (anche le rovine), la torre delle mura, le gradinate del Colosseo con gli spettatori, la cancellata di ferro e la staccionata alta. I muri ora sono 49, divisi per categoria.
- **25 arredi nuovi**: le reti stese ad asciugare del porto e la nuova categoria **Oggetti speciali** con i modelli delle stanze segrete e delle missioni: bacheca degli avvisi, lavagna dei lavori, vaso, lumino, libro che fluttua, libro, foglio, scatolina, scrigni dorati, forzieri aperti, scrigno segreto, piedistallo con gemma, reliquie, frammento di stella, Cuore della Corona, indizio luminoso, botola, i due grandi portali, la console della Cabina e la figura d'ombra.
- **I personaggi del gioco**: nello strumento Personaggi c'è «Dal gioco»: scegli uno dei 140 abitanti di Aldoria e lo trovi nel tuo mondo con nome, aspetto e mestiere, pronto da mettere nella mappa.
- Anche le **conchiglie** tra le risorse e le musiche **Viaggio nel tempo** e **Ritorno dal viaggio**.

### Nuovi strumenti
- **Area (R)**: trascina per selezionare un rettangolo, poi copia (Ctrl+C), taglia (Ctrl+X), incolla (Ctrl+V, anche in un'altra mappa), svuota (Canc), ruota di 90°, specchia, capovolgi, riempi col terreno scelto. Trascinando dentro la selezione la sposti. Puoi scegliere cosa prendere: terreno e muri, decorazioni, oggetti e personaggi, edifici. Ctrl+A seleziona tutta la mappa. Mentre incolli, R ruota e F specchia.
- **Timbri (U)**: un pezzo di mappa selezionato si salva come timbro nel mondo (va anche nell'esportazione) e si stampa con un clic. Ci sono anche **15 modelli pronti**: piazza con fontana, mercato, orto recintato, campo di grano, accampamento, boschetto, laghetto, molo, cimitero, altare oscuro, stanza del tesoro, rovine, trincea, taverna, sala del trono.
- **Ispettore della casella**: con Seleziona (V) clicca una casella senza oggetti per cambiarne il tipo (terreno, muro, acqua, vuoto), il terreno, lo stile del muro e la decorazione, e per decidere se ci si cammina sopra.
- **Sostituisci in tutta la mappa**: dall'ispettore cambi in un colpo tutte le caselle con lo stesso terreno, muro o decorazione (per esempio tutte le querce in abeti).
- **Pennello misto**: Maiusc+clic su più arredi e il pennello li mescola a caso. **Terreno mescolato**: un secondo terreno con la percentuale che vuoi (prato con un po' di fiori, strada con un po' di fango).
- **Usati di recente** e **ricerca** per terreni, muri e arredi.
- **Cronologia delle modifiche**: ogni modifica ha un nome, l'ora e lo strumento; si torna a un punto qualsiasi con un clic.
- **Trasforma la mappa**: ruota, specchia, capovolgi o sposta tutta la mappa insieme a edifici, oggetti, zone evento, arrivo e inizio.
- **Controlli della vista** nella barra in basso: zoom, «tutta la mappa» (tasto 0), vai all'inizio, e i livelli da mostrare o nascondere (etichette, personaggi e oggetti, zone evento). Tab nasconde i pannelli.
- Maiusc+frecce sposta di una casella l'oggetto o l'edificio selezionato.

### Aspetto
- **Icone voxel** al posto delle emoji in tutto l'editor: 106 icone disegnate a cubetti come i blocchi del gioco, nella barra degli strumenti, nelle finestre, nei pulsanti, nel menu del Parco giochi e anche sulla mappa (porte, boss, forzieri chiusi, zone evento).
- Interfaccia ridisegnata: pulsanti, schede, campi e finestre più ordinati, strumenti divisi in gruppi, la barra in alto sta su una riga sola e sul telefono la barra di stato con lo zoom resta sopra il pannello.

---

## 7.5 — Voxelia Studio (9 ottobre 2026)

Il **Parco giochi** diventa **Voxelia Studio**: un editor completo per creare le proprie avventure con gli stessi blocchi, arredi, personaggi, nemici e musiche del gioco, provarle al volo e poi giocarle dall'inizio alla fine come una vera storia.

### Il menu del Parco giochi
- Elenco dei mondi salvati sul dispositivo con anteprima, numero di mappe, personaggi e missioni: **Gioca**, **Continua**, **Modifica**, **Duplica**, **Esporta**, **Elimina**.
- **Nuovo mondo** (con nome, modello e dimensioni della prima mappa) e **Importa un mondo** da file: un mondo esportato si può regalare a un amico.
- **Mondo di esempio «La Valle di Pratofiorito»**: tre mappe, sette personaggi, tre missioni collegate, cinematiche, un boss, una leva e un finale. Si può giocare subito o aprire nell'editor per vedere come è fatto.

### Mappe
- Più mappe per mondo, da 16×16 a 96×96, collegate da porte e passaggi.
- **14 modelli di partenza**: vuota, prato con alberi, bosco fitto, isola nel mare, valle con lago e fiume, grotta naturale, dungeon a stanze, villaggio, stanza interna, deserto, montagna innevata, labirinto di siepi, arena, isola nel cielo. Il generatore collega da solo tutte le parti di terreno al punto di arrivo, così niente resta chiuso tra alberi e rocce.
- Per ogni mappa: cielo, luce (sempre giorno, giorno e notte, sempre notte, interno, buio, tenebre con solo torce), liquido (acqua, mare, palude, acqua gelida, lava, vuoto viola, sangue), particelle (foglie, petali, polvere, neve, pioggia, lucciole, braci, bolle, scintille, coriandoli), musica, livello dei nemici, colore di sfondo, nome mostrato all'ingresso e azioni all'ingresso.
- Mappe ridimensionabili, duplicabili e rinominabili; minimappa colorata nel pannello.

### Strumenti dell'editor
- **16 strumenti** con scorciatoie da tastiera: seleziona e sposta, muovi la vista, terreno (29 materiali), muri (19 stili), acqua e lava, vuoto, decorazioni e arredi (156, con categorie e ricerca), edifici (case, castello, tempio, arena, osservatorio e altri, con colori di muri e tetto), personaggi, nemici (65 tipi), oggetti e forzieri, porte e passaggi (11 stili), zone evento, punto di partenza, gomma, contagocce.
- Pennello da 1 a 7 caselle e forme: pennello, rettangolo, linea, riempimento.
- **Annulla e rifai** (Ctrl+Z / Ctrl+Y), duplica (Ctrl+D), elimina (Canc), salvataggio automatico e manuale (Ctrl+S), griglia, anteprima notte, anteprima musica.
- Gli edifici possono avere **un interno creato con un clic**, già collegato alla porta.
- Pannello delle proprietà per ogni cosa messa nella mappa: si modifica tutto senza aprire altre finestre.

### Personaggi
- Si può partire da un personaggio del gioco e cambiarlo a piacere. Aspetto completo con anteprima animata: corpo, pelle, capelli e colore, barba, cappello, vestiti e accessori, oggetto in mano, modo di muoversi; oppure un animale (mucca, pecora, maiale, gallina, cavalli, gabbiano).
- **Dialoghi a nodi** con risposte, condizioni per ogni battuta e risposta, battuta alternativa se la condizione non vale, e azioni quando si sceglie una risposta. Frasi a caso per il saluto.
- **Mestieri**: mercante con il proprio negozio (oggetti, quantità, pozioni), fabbro, erborista, guaritore, locandiere, bardo, casinò, pescatore, compratori di pesce e di raccolti.
- Comportamento sulla mappa: fermo, passeggia, fa la ronda tra punti, oppure **segue l'eroe come compagno**. Ogni personaggio può comparire solo se valgono certe condizioni.

### Missioni
- 9 tipi di passo: sconfiggi nemici (di un tipo o qualsiasi, anche in una mappa precisa), raccogli oggetti, parla con qualcuno, consegna oggetti, raggiungi un luogo, entra in una zona evento, una variabile raggiunge un valore, raccogli gemme, sconfiggi un nemico preciso (boss).
- Chi la affida e a chi si consegna (anche automatica), livello minimo, condizioni, ripetibili, testi di attesa e di fine, ricompense in oro, esperienza, oggetti e azioni. Punti esclamativi e interrogativi sopra i personaggi e diario delle missioni.

### Oggetti e armi
- Pozioni, cibo, chiavi, oggetti di missione, lettere e libri, materiali, gemme, tesori, con prezzo, colore e azioni quando si usano.
- **Armi e armature** su tutte le basi del gioco (spade, pugnali, stocchi, asce, martelli, lance, tridenti, bastoni, falci; elmi, corazze, scudi...) con rarità, valore, critico e **effetti speciali**: fuoco, gelo, vampiro, fulmine, veleno, spinta. Equipaggiamento iniziale dell'eroe a scelta.

### Oggetti nel mondo
- Forzieri (anche a chiave, ricchi, con bottino a caso), oggetti a terra, cartelli, note e pagine di diario, gemme da collezionare, torce, luci colorate, letti (riposo e salvataggio), **leve** con azioni di accensione e spegnimento, risorse da raccogliere che ricrescono, punti di pesca.
- Nemici con livello, punti vita e attacco personalizzati, boss con barra, bottino, ricomparsa dopo un tempo, guardiani che sbarrano un passaggio, condizioni e azioni alla sconfitta.
- Porte e passaggi verso altre mappe con punto d'arrivo preciso, chiave richiesta, condizioni e messaggio quando sono chiusi.

### Eventi, variabili e azioni
- **Zone evento** che scattano entrando, uscendo o premendo «usa», una volta sola o sempre, con condizioni.
- **Variabili** del mondo e 9 tipi di condizione (variabile, ha / non ha un oggetto, missione, livello, oro, gemme, momento del giorno, probabilità).
- **26 azioni**: messaggi, battute, finestre di testo, titoli, oro, esperienza, dare e togliere oggetti, pozioni, cure e ferite, variabili, avviare, far avanzare e completare missioni, teletrasporto, cinematiche, musica, suoni, far comparire nemici, cambiare una casella della mappa, aprire un negozio, terremoto, lampo, **vittoria** e **sconfitta**.

### Musica
- **Compositore di brani**: tempo, tonalità e 6 scale, melodia scritta a note o generata, 8 strumenti, 9 tipi di basso, 9 accompagnamenti, 11 ritmi di batteria più una batteria a griglia tutta propria. I brani si usano come musica delle mappe, nelle cinematiche e nelle azioni; si possono usare anche tutte le musiche del gioco.

### Cinematiche
- 20 tipi di passo: telecamera su un punto o su qualcuno con zoom, battute con ritratto, narrazione, titoli, personaggi che camminano, si girano, cambiano animazione o mostrano un fumetto, far comparire e sparire personaggi, attese, dissolvenze, lampi, terremoti, musica, suoni, spostare l'eroe, azioni. Bande nere, interfaccia nascosta e «Salta» a scelta; cinematica d'apertura e di finale del mondo.

### Il mondo
- Nome, autore e descrizione; l'eroe all'inizio (livello, oro, pozioni, posti nello zaino, arma, elmo, corazza e scudo); difficoltà, moltiplicatori di esperienza e oro, ora di partenza, gemme per vincere, obiettivo mostrato in alto a destra, cinematica d'apertura e testo finale.

### Provare e giocare
- **Prova** dall'inizio o **da qui** (dal punto della mappa che stai guardando) e ritorno all'editor con un tasto.
- **Controllo del mondo**: trova riferimenti rotti, mappe irraggiungibili, missioni impossibili, porte senza destinazione e altro, con un clic porta al problema.
- Le partite ai mondi creati hanno un salvataggio separato da quello della storia; schermata di vittoria e di sconfitta con le statistiche.

### Correzioni
- Le cinematiche non tolgono più dalla mappa un personaggio già presente quando ne fanno sparire uno con lo stesso aspetto: spariscono prima quelli fatti comparire dalla cinematica.
- I passi «raggiungi un luogo» e le variabili delle missioni si controllano più spesso, così la missione avanza appena arrivi.

---

## 7.4.1 — Linee guida nell'HUD (9 ottobre 2026)

- **Linee guida mentre personalizzi l'HUD.** Trascinando un elemento compaiono delle linee che mostrano a cosa è allineato: i bordi dello schermo (anche a 12 px dal bordo), il centro dello schermo e i bordi e il centro degli altri elementi. Le linee azzurre sono i bordi, quelle rosa i centri.
- **Aggancio alle linee guida**: vicino a una linea l'elemento ci si attacca da solo, così è facile mettere tutto in fila o al centro. Si può spegnere con la casella «Aggancio alle linee guida» nella finestra di personalizzazione; tenendo premuto Alt mentre trascini lo sposti liberamente anche con l'aggancio acceso. Ad aggancio spento le linee compaiono solo quando l'elemento è già allineato esattamente.

---

## 7.4 — Grafica più leggera (9 ottobre 2026)

Il mondo è lo stesso, ma per disegnarlo il gioco fa molta meno fatica: nelle zone grandi e con lo zoom lontano va fino a 3 volte più veloce, anche sui portatili con la scheda grafica integrata.

Nelle nostre prove (finestra 1366×768, camminando per la zona, su uno schermo a 60 Hz):
- **Città, zoom al minimo**: da 17 a 51 FPS con la qualità Bassa, da 13 a 35 FPS con la qualità Alta
- **Città, zoom al massimo**: da 42 a 60 FPS (Bassa), da 28 a 59 FPS (Alta)
- **Porto, zoom al minimo**: da 25 a 60 FPS (Bassa), da 20 a 42 FPS (Alta)

### Modificato
- **Muri, case, alberi e arredi che non si muovono si disegnano una volta sola.** Ogni casella ferma viene preparata come una piccola immagine e poi soltanto copiata, invece di essere ridisegnata faccia per faccia a ogni fotogramma. Il gioco riconosce da solo le cose che si muovono davvero (pale dei mulini, fontane, fuochi, galleggianti...) e le lascia animate; se qualcosa cambia (una porta, una bancarella che chiude, le finestre che si accendono la sera), l'immagine si rifà da sola.
- **L'acqua si disegna tutta insieme**, raggruppata per tonalità, invece di una casella alla volta.
- **Ogni faccia dei blocchi si disegna con un solo riempimento** invece di riempimento più bordo: stessa immagine, metà del lavoro.
- **Nomi, fumetti e punti esclamativi sopra i personaggi** si preparano una volta come immagine e poi si copiano: scrivere il testo con il contorno a ogni fotogramma era una delle operazioni più lente.
- **Vignettature, nebbie e luci** (interni, segrete, cantine e prigioni buie, Aldoria Vecchia e altre zone speciali) e le ombre morbide Ultra sotto i personaggi sono preparate in anticipo invece di essere ricalcolate a ogni fotogramma.
- **La minimappa** si aggiorna a metà frequenza.
- **Con la qualità Bassa** il leggero ondeggiare del grano e delle chiome degli alberi si ferma, così anche quelle caselle diventano immagini pronte. Pale, fontane e fuochi restano animati.
- **Impostazioni → Prestazioni**: nuova opzione «⚡ Rendering veloce (consigliato)», attiva di base. Spegnendola si torna al disegno di prima; serve solo se noti qualcosa disegnato in modo strano.

### Corretto
- **Disattivando il V-Sync o alzando gli FPS massimi il gioco andava più lento invece che più veloce.** Senza V-Sync il gioco provava a disegnare più fotogrammi di quanti lo schermo ne possa mostrare: quelli in più non si vedevano, ma tenevano occupato il browser, che alla fine ne mostrava meno. Ora il gioco è sempre sincronizzato con lo schermo e l'opzione V-Sync non c'è più: in un browser non serve, perché non si possono comunque mostrare più immagini di quante lo schermo ne aggiorni. Il limite degli FPS resta, per far scaldare meno portatili e telefoni.

---

## 7.3.2 — Personaggi interi e cripta sbloccata (9 ottobre 2026)

- **Personaggi che si "rompevano" camminando**: in alcune direzioni i pezzi di PNG, nemici ed eroe venivano disegnati nell'ordine sbagliato (braccia sopra il busto, gambe che sparivano, teste "tagliate"). L'ordine di disegno ora segue le regole della prospettiva isometrica pezzo per pezzo, in tutte le 8 direzioni e in ogni fotogramma della camminata.
- **Capelli che uscivano dagli elmi**: sotto elmi, cappucci, veli e turbanti i capelli non spuntano più.
- **Uscita dalla cripta del castello**: tornando dal Passaggio segreto alla Galleria, l'eroe finiva nell'angolo della stanza sopra un mobile e non poteva più muoversi. Ora ricompare davanti all'arazzo da cui è passato.
- In generale, dopo ogni cambio di zona l'eroe non può più ritrovarsi su una casella non percorribile.
- **Scale della cripta**: le scale e i passaggi alti diventano trasparenti quando l'eroe ci passa dietro, così non sparisce più alla vista.

---

## 7.3.1 — Grande controllo dei bug (9 ottobre 2026)

Un controllo completo del gioco:
- un'analisi automatica di tutto il codice;
- tutte le 116 zone e i piani dei dungeon caricati e controllati uno per uno: personaggi, porte, forzieri e risorse raggiungibili;
- tutte le 124 missioni portate a termine;
- 89 porte attraversate avanti e indietro;
- più di 700 pulsanti dei dialoghi premuti;
- le giornate dei cittadini, le partite automatiche e le prove su telefono.

### Corretto
- **Gli arredi di 17 interni erano sbagliati.** Usavano gli stessi simboli degli oggetti dei dungeon, così al posto di letti, rastrelliere, mangiatoie, forni, scaffali e mobili comparivano cristalli, gabbie, altari e portali viola. Succedeva nella Caserma, nella Scuderia, nella Panetteria, nella Sartoria, nell'Osservatorio, nel Municipio, nelle sei ville del Quartiere Nobile, in tre case del Porto e nel Magazzino. Ora ogni stanza ha i suoi mobili.
- **I nemici non restano più incastrati** dietro alberi, rocce, muri e angoli: se si bloccano, cercano la strada per raggiungerti.
- **Cliccando su un albero, un muro, l'acqua o un oggetto ingombrante l'eroe restava fermo.** Ora va alla casella libera più vicina. In battaglia ora puoi attaccare l'accampamento nemico cliccandolo.
- **Al Motel, scendendo dalla scala di destra ti ritrovavi su quella di sinistra.** Ora arrivi sempre alla scala da cui sei passato, e lo stesso vale per tutte le zone con più passaggi verso lo stesso posto.
- **Alcuni personaggi stavano in piedi sopra un lampione o una staccionata** (la pescivendola Nella al Porto, lo sceriffo e Marianne in Voxelia Dimension): ora si spostano sulla casella libera più vicina.
- **Manuel stava sopra le scale per le camere** della taverna: ora siede al suo tavolo.
- **Le guardie di ronda avevano due torce**, una ferma a mezz'aria.
- **Dalla barca di Stefano, un lancio debole faceva cadere il galleggiante sul ponte**: ora finisce sempre in acqua.
- **Aprire il Diario dal riquadro della pesca chiudeva la pesca**: ora «Torna a pescare» riprende dallo stesso posto.
- **Durante un dialogo il personaggio finiva dietro la finestra**: la telecamera ora lo tiene più in alto.
- **Con il tema chiaro i nomi degli oggetti comuni non si leggevano** (grigio chiaro su fondo chiaro), e quelli leggendari si leggevano a fatica.
- **Sul telefono, la barra della battaglia copriva la vita dell'eroe**: ora sta più in basso.
- **L'elmo di Ryan entrava nello zaino anche se era pieno**: ora, se non c'è posto, cade a terra ai tuoi piedi.

---

## 7.3 — Personaggi unici, la Puledra e i campi di battaglia (9 ottobre 2026)

### Personaggi
- **Ogni personaggio ha un aspetto tutto suo.** Più di 140 modelli nuovi, fatti a mano uno per uno: capelli, barba e baffi, cappelli (corone, cilindri, cappelli di paglia, cerate da pescatore, berretti da marinaio, cappelli da cuoco e da mago, veli, bicorni), grembiuli, mantelli, armature, occhiali, bende sull'occhio, pipe e gli attrezzi del mestiere in mano. Anche guardie, marinai e cittadini qualsiasi sono tutti diversi tra loro.
- **Ognuno si muove a modo suo.** Il fabbro batte il martello, il bardo suona il liuto, l'oste pulisce il bancone, l'ubriaco barcolla e beve, i bambini saltellano, i vecchi stanno curvi, i nobili si fanno aria col ventaglio, le guardie stanno sull'attenti, gli scrivani scrivono, i mercanti richiamano i clienti, il maggiordomo fa l'inchino, il Maestro Dino tira pugni all'aria. Il Mugnaio Pietro è triste finché il mulino è rotto.
- **Si girano verso di te** quando parli con loro o passi vicino, e mentre parlano gesticolano. Nella finestra del dialogo il ritratto si muove con loro.
- **I pescatori del porto** tengono la canna verso l'acqua, con la lenza e il galleggiante.

### Stefano «il Cavallo Pazzo» e la Puledra
- **Un pescatore nuovo** sul molo ovest del Porto. Ride come un cavallo e racconta di aver inseguito un tonno al galoppo. Se non hai una canna, te la presta lui.
- **Ti porta in mare con la sua barca, la Puledra**: si sale a bordo e si pesca dalle murate. I mari sono cinque, e si aprono uno dopo l'altro:
  - la **Scogliera dei Gabbiani**, con scogli e gabbiani;
  - il **Banco dei Tonni**, con i tonni che saltano;
  - la **Fossa Profonda**, con acqua nera e nebbia;
  - la **Grotta Marina**, buia, con le rocce che brillano;
  - la **Punta del Naufragio**, tra relitti e tempesta.
- **Undici pesci nuovi** del mare aperto e **cinque pesci leggendari**, uno per ogni mare: il Re Spada, il Tonno Rosso Gigante, la Murena degli Abissi, la Luna d'Argento e il Vecchio Testardo.
- **Sei missioni di Stefano**, dal battesimo del mare fino al Vecchio Testardo che lo sfida da trent'anni. Alla terza ti regala la **Canna del Cavallo Pazzo**, la migliore del regno.
- Una musica nuova per il mare.

### La pesca, rifatta
- **Il lancio**: tieni premuto per caricare. Sull'acqua vedi dove cadrà l'amo; nella zona dorata il lancio è perfetto.
- **L'attesa**: il riquadro mostra l'acqua vista di lato, con le ombre dei pesci che girano attorno all'amo. Le ombre grosse o dorate sono i pesci rari. Prima di abboccare davvero il pesce assaggia l'esca: se ferri troppo presto lo spaventi.
- **La lotta**: il pesce corre avanti e indietro, e tu devi tenerlo dentro la zona dorata. Tieni premuto per spingerla a destra, lascia e torna a sinistra. Più resta dentro, più si riempie l'anello. I pesci grossi scattano all'improvviso, saltano fuori dall'acqua (si vede anche sul molo) e i leggendari vanno a fondo, stringendo la zona.
- **La canna si piega e trema**, la lenza si tende, e il pesce preso vola fuori dall'acqua fino a te.
- **La cartolina del pescato**: il pesce in 3D, la rarità, il peso, quanto vale, e i segnali «nuova specie» e «nuovo record».
- **Il Diario del pescatore**: tutte le specie, quante ne hai prese e il tuo pesce più grosso.

### Gabriele «Ryan il Pelato» e le battaglie
- **Un soldato nuovo** nella Caserma della Guardia, calvo, lucido e molto motivato. Ti porta sul campo di battaglia e ti dà il comando di un esercito.
- **Cinque battaglie**, una dopo l'altra:
  - il **Guado dei Salici**, contro i banditi;
  - il **Ponte di Pietra**, contro i goblin, dove il fiume si passa solo sui tre ponti;
  - il **Colle dei Corvi**, contro la Legione delle Ossa;
  - l'**assedio del Forte Nero**, con le torri robuste e la palizzata;
  - la **Piana delle Spade**, contro la Legione Nera e il Generale Varg.
- **Come si combatte**: ogni campo ha tre corsie, due accampamenti e tre torri per parte. Con i rifornimenti mandi le squadre nella corsia che scegli: fanti, lancieri, arcieri, cavalieri e catapulte. Ognuna è forte contro un'altra: lancieri contro cavalieri, cavalieri contro arcieri, arcieri contro fanti, fanti contro lancieri. Le catapulte demoliscono le torri.
- **Gli ordini**: «Avanza», «Difendi» e «Ritirata». Le abilità di Ryan sono la Carica, la Pioggia di frecce e i Rinforzi.
- **Il nemico ragiona**: risponde alle tue truppe con quelle che le battono e attacca dove sei più forte.
- **Anche tu combatti**: puoi colpire le truppe e le torri nemiche. Se cadi in battaglia, i tuoi soldati ti riportano al sicuro.
- **Si vince** distruggendo l'accampamento nemico. Le battaglie già vinte si possono rigiocare, con un premio più piccolo. Ryan ha cinque missioni, e all'ultima ti regala il suo elmo.
- Una marcia nuova per le battaglie, e tasti rapidi: da 1 a 5 per le truppe, da 6 a 8 per le abilità.
- **Sulla mappa** ci sono due posti nuovi: il mare di Stefano e i campi di battaglia.

### Manuel
- **Il cliente più scontroso della Taverna del Drago Ubriaco.** Puoi chiedergli tutto quello che vuoi: risponde sempre di cattivo umore. Se insisti si arrabbia ancora di più. Se gli offri da bere abbastanza volte, forse ti dirà qualcosa di utile. Forse.

### Corretto
- Parlando con il Re Aldric compariva solo «...» al posto delle sue parole.

---

## 7.2 — Animazioni, nemici nuovi e un regno più duro (8 ottobre 2026)

### Animazioni
- **Ogni abilità ha la sua animazione**, diversa da tutte le altre:
  - **colpo ad area:** l'eroe salta e schianta l'arma a terra, con un'onda d'urto e il terreno che si crepa;
  - **schivata:** una capriola con la scia e la polvere;
  - **affondo:** cambia con l'arma. Il pugnale colpisce tre volte, la spada taglia di traverso, lo stocco infila una stoccata sottile, la lancia spinge in avanti, l'ascia gira su se stessa, il martello si schianta dall'alto, il bastone libera un'onda magica e la falce disegna una mezzaluna;
  - **arti marziali:** il Palmo del Drago spinge un'onda di fuoco, il Calcio del Tornado fa girare l'eroe in un vortice, il Passo dell'Ombra lascia una sagoma scura dove eri, il Respiro della Tigre accende un'aura con i graffi.
- **I nemici si muovono davvero.** Fermi respirano e si guardano intorno, quando corrono muovono gambe e braccia, e prima di attaccare caricano il colpo e poi colpiscono. Si girano verso di te.
- **Nuovi modelli per quasi sessanta nemici**: goblin, troll, scheletri, mummie, golem, demoni, pirati, cavalieri, maghi, lupi, ragni, scorpioni, granchi, slime, spettri, meduse e tutti gli altri, ognuno con il suo aspetto, le sue armi e il suo modo di muoversi.
- **I nemici sconfitti** cadono a terra con il loro modello, girati come quando li hai colpiti.

### Il mondo
- **La Cripta Dimenticata si è spostata** nel cimitero del Borgo delle Ceneri, tra due statue. In città non c'è più l'ingresso.
- **Cancelli nuovi** per entrare e uscire dal Quartiere Nobile (nord) e dai Campi e Mestieri (est): uno elegante, di pietra chiara con stemmi e lanterne, e uno rustico, di legno con i covoni.
- **Le recinzioni** seguono la loro direzione: le assi collegano solo i pali vicini, anche agli angoli.
- **Il Porto rifatto nei dettagli:**
  - le assi del pontile corrono nel verso giusto, con le travi sui bordi e i pali;
  - sul pontile ci sono casse di pesce, ceste, reti stese, corde con secchi, lanterne e ancore;
  - sul marciapiede meno casse e più mercato: banchi del pesce, cassette di frutta e verdura, rastrelliere per il pesce e reti appese.
- **Il pozzo verso l'Abisso Sommerso** è stato spostato sull'isolotto del faro, più nascosto, tra scogli, alghe, una vecchia ancora e una lanterna.
- **Il mulino a vento dei Campi è distrutto.** La tempesta ha spezzato le pale e il Mugnaio Pietro chiede il tuo aiuto con due missioni nuove: *Le pale spezzate* e *Gli ingranaggi rubati*. Quando il mulino torna a girare, Pietro ha di nuovo lavoro per te.

### Un regno più duro
- **La progressione è un po' più lenta.** Servono più punti esperienza per salire di livello, e le missioni che pagavano molto ora sono più equilibrate. Le ricompense crescono con il tuo livello.
- **I prezzi** crescono con il livello e con l'avanzare della storia. Le armi e le armature rare, epiche e leggendarie costano molto più di quelle comuni, e anche la forgia costa di più.
- **I nemici e i boss si rafforzano** man mano che la storia va avanti: più vita e colpi più forti.

### Filmati
- **Benvenuto ad Aldoria.** La prima volta che inizi una partita, una visita guidata con la telecamera mostra la piazza, il castello, l'alchimista, il fabbro, la caserma e la porta nord, e spiega le basi del gioco e dove andare per cominciare. Si può saltare in ogni momento.
- **Un filmato prima dell'ultimo scontro del vero finale**, con la telecamera che scende nella nebbia, il boss che si sveglia, scosse, lampi e il titolo. Durante la battaglia ci sono altri momenti di cinema quando cambia la fase e quando il boss cade.
- **La sua stanza è tutta nuova**: colonne spezzate, bracieri, catene, gabbie, ossa, rune che pulsano sul pavimento e vene che si muovono.

### Dialoghi
- **Nuova finestra dei dialoghi**, in basso: il ritratto del personaggio che parla e si muove, il nome con il mestiere, un'etichetta se ha una missione per te, la battuta che si scrive lettera per lettera (clic o Invio per vederla subito) e le risposte numerate, da scegliere anche con i tasti da 1 a 9.

### Corretto
- Il registro delle modifiche non svela più la storia: i segreti di Aldoria si scoprono solo giocando.
- Un effetto ad anello poteva bloccare il disegno del gioco quando il tempo di un fotogramma andava all'indietro.
- Se lasci una zona nel mezzo di un filmato, l'interfaccia torna subito com'era.

---

## 7.1 — Il vero finale (8 ottobre 2026)

Questa versione unisce la 7.0 con un nuovo capitolo della storia, nato in parallelo in un altro ramo. Della 7.0 restano tutte le novità: impostazioni per categoria, mappa con zoom e tema scuro, ruota delle azioni personalizzabile.

### La storia
- **La storia di Aldoria si fa più profonda.** Il diario di Malakar (le 14 pagine nei dungeon), il prologo, le parole del Re e alcuni segreti del castello sono stati riscritti. Cosa sia successo davvero, lo scoprirai solo giocando.

### Il finale principale
- Consegnata la Corona e sconfitto Malakar nella Cittadella, il Re ti nomina **Campione di Aldoria** e ti ricompensa con doni degni di un campione.

### Il vero finale
- **Nuovi segreti** sparsi per Aldoria (27 in tutto) da trovare e leggere nel diario (K).
- Chi li trova tutti apre **un nuovo capitolo della storia**: luoghi nuovi, un boss nuovo con una musica tutta sua, un finale diverso e ricompense uniche.
- **Domande nuove** da fare ad alcuni personaggi, prima e dopo il finale.

### Corretto
- Di notte, in città, la musica non salta più tra il notturno e il tema del giorno.
- I nomi delle stanze nuove del castello e degli altri edifici (per esempio «Castello · Galleria dei Ritratti») mostrano di nuovo il punto al posto di un simbolo sbagliato.
- "Dove sono" sulla mappa funziona anche nelle prigioni e nelle stanze nascoste.

---

## 7.0 — La città viva, i segreti del castello e le musiche nuove (8 ottobre 2026)

Questa versione unisce due rami di Voxelia: tutte le novità dalla 6.8 alla 6.10 (impostazioni divise per categoria, mappa con zoom e tema scuro, ruota delle azioni sistemata) e le novità qui sotto, nate in parallelo nella 6.8 di un altro ramo.

### Aggiunto
- **Musiche nuove, scritte nota per nota.** Un nuovo motore musicale con temi che ritornano, basso, accordi, batteria e riverbero. Brani nuovi per:
  - il menu (il tema di Voxelia) e il prologo;
  - Aldoria di giorno (una danza popolare) e di notte (un notturno con le campane);
  - la Foresta di Elmwood, il Deserto di Khem e i Picchi Gelidi;
  - gli interni (un valzer da taverna) e il castello (una marcia reale);
  - i dungeon, i boss, il Colosseo e la battaglia navale (una canzone da marinai).

  Le musiche di Voxelia Dimension e quelle proprie dei singoli dungeon restano quelle di prima.
- **La giornata dei cittadini** in città, nel Quartiere Nobile, nei Campi e al Porto.
  - **Di giorno** la gente è in giro.
  - **La sera** ognuno torna a casa camminando ed entra dalla porta più vicina.
  - **Di notte** in strada restano solo le guardie, più quattro ronde con le torce che girano intorno alla piazza. Nelle case, chi ci abita dorme.
  - **Al mattino** tutti escono di nuovo e tornano al loro posto.
  - **I mercanti** della piazza e il Mercante Ugo seguono gli orari del mercato, dalle 7 alle 19.
- **Grande fontana al centro della piazza.**
  - **La vasca:** di pietra, con fiori sul bordo e lanterne agli angoli.
  - **Il centro:** due vasche sovrapposte e la statua di Aldric il Primo, con la corona e un'anfora.
  - **L'acqua:** trabocca da una vasca all'altra, con quattro getti, increspature e monete sul fondo. Di notte si illumina.
- **Mercato della piazza.** Dodici bancarelle decorative (frutta, pesce, pane, vasi, stoffe e fiori) e quattro mercanti che richiamano i passanti. Dalle 19 alle 7 le bancarelle sono coperte dai teloni, anche quelle del mercato a est della piazza.
- **Il castello si allarga.** Dalla sala del trono si raggiungono la Galleria dei Ritratti, l'Armeria Reale, le Prigioni, la Sala del Consiglio, l'Archivio Reale, le Cucine e gli Appartamenti Reali. E qualcosa di nascosto, più in basso.
- **Nuove stanze negli edifici grandi:**
  - l'archivio sotterraneo della Biblioteca;
  - le camere e la cantina della Taverna;
  - la cripta del Tempio;
  - il piano superiore del Municipio;
  - il dormitorio della Caserma;
  - la sala privata del Casinò;
  - la cupola dell'Osservatorio.
- **21 segreti di Aldoria** nelle stanze nuove: lettere, registri, diari e iscrizioni che raccontano la storia di Aldoria.
  - Si notano solo da vicino, da un piccolo luccichio.
  - Ogni segreto trovato finisce nel diario.
  - C'è una ricompensa per chi trova tutti quelli del castello, e un'altra per chi li trova tutti.
- **13 nuovi personaggi** nelle stanze nuove.

### Modificato
- **Menu principale molto più fluido.** Il paesaggio di sfondo si disegna una volta sola e poi scorre. In prova, disegnare un fotogramma del menu è passato da 8,8 a 0,2 millisecondi. Tolta anche la sfocatura dietro i pannelli, che costava molto.
- **Menu più animato:**
  - il cielo passa lentamente dal tramonto al crepuscolo;
  - lo sfondo segue un poco il mouse;
  - le lettere del titolo saltellano;
  - le schede si sollevano con un riflesso di luce e i pulsanti fanno un'onda al clic;
  - le schermate entrano con un'animazione a cascata.
- **Prologo nuovo.**
  - **Più storia:** da 6 a 11 scene, con la fondazione di Aldoria, la Corona, ciò che dorme sotto la città, la notte della nebbia e il quartiere murato.
  - **Animazioni più fluide:** movimenti di camera morbidi, dissolvenze incrociate tra una scena e l'altra e bande nere da film.

### Corretto
- Nel menu, aprendo la Modalità Storia o Voxelia Dimension, le tre schede delle modalità restavano visibili sopra la schermata nuova.
- **Mappa e unione dei due rami:**
  - la fontana grande e il mercato della piazza compaiono anche sulla mappa;
  - "Dove sono" e l'edificio evidenziato funzionano anche nelle stanze nuove del castello e degli altri edifici grandi;
  - il pannello admin riconosce le stanze nuove.

---

## 6.10 — Mappa nuova, zoom e tema scuro (8 ottobre 2026)

### Modificato
- **La mappa di Aldoria (tasto M) è stata rifatta.**
  - **Zoom:** si ingrandisce fino a 14 volte con la rotellina, con i pulsanti − e + o con i tasti + e −. Sul telefono si allarga con due dita, e un doppio clic ingrandisce il punto scelto. Il tasto 0 o "Tutta" mostra di nuovo tutta la mappa.
  - **Spostamento:** si trascina con il mouse o con un dito.
  - **"Dove sono"** porta la mappa su di te: in città sul segnalino rosso che pulsa, dentro un edificio sull'edificio evidenziato, fuori città sul quartiere in cui ti trovi.
  - **Nomi degli edifici:** più ingrandisci, più nomi compaiono, senza sovrapporsi. Passando il mouse su un edificio vedi il suo nome, e il bordo si illumina.
  - **Guida:** il pulsante "Guida" la mostra o la nasconde, così la mappa può occupare tutta la finestra. Cliccando un quartiere la guida si riapre sulla sua pagina.
- **Tema scuro per la mappa e la guida.** Di base la mappa segue il tema del gioco; il pulsante "Tema" passa da automatico a scuro a chiaro. La stessa scelta è anche nelle impostazioni, in Interfaccia → Mappa.
- **Mappa più leggera:** la città viene disegnata una volta sola in un'immagine pronta, e la mappa si ridisegna solo quando cambia qualcosa. Ridisegnarla richiede meno di un millisecondo.
- **Sul telefono** la mappa sta sopra la guida, e i cartellini dei quartieri si rimpiccioliscono per non coprirsi.
- **Nuova icona della mappa** nella ruota delle azioni e nella barra: una carta piegata in tre, con un sentiero e la croce rossa, disegnata come le altre icone del gioco.

---

## 6.9 — Impostazioni divise per categoria (8 ottobre 2026)

### Modificato
- **La finestra delle impostazioni è stata rifatta** ed è più grande. A sinistra c'è l'elenco delle categorie, ognuna con la sua icona e una breve descrizione; a destra le opzioni della categoria scelta, raccolte in riquadri.
  - **Generale:** lingua, aspetto dell'eroe e novità.
  - **Audio:** volume generale ed effetti, musica e il suo volume, "Prova suono".
  - **Grafica:** preimpostazione e risoluzione, effetti (particelle, ombre, luci, cielo) ed effetti Ultra.
  - **Prestazioni:** FPS massimi, V-Sync e contatore FPS.
  - **Animazioni:** scene e inquadrature.
  - **Interfaccia:** personalizzazione dell'HUD, ruota delle azioni, numeri dei danni, nomi e minimappa.
  - **Comandi:** movimento con WASD e tasto della ruota.
  - **Cursore:** stile, colore, grandezza e cursore contestuale (non compare sui dispositivi touch).
- La finestra si ricorda l'ultima categoria aperta. Sul telefono le categorie diventano una fila di schede in alto, che si scorre di lato.
- **Ripristina questa sezione** rimette come all'inizio solo le opzioni della categoria aperta.
- **Ripristina tutto** non cambia più la lingua del gioco, e rimette a posto anche l'HUD e la ruota delle azioni.
- Le categorie e i nuovi testi sono tradotti anche in inglese ed eldoriano.

### Aggiunto
- Nella categoria Interfaccia un'opzione **Mostra la ruota delle azioni**, oltre al tasto per mostrarla o nasconderla.

---

## 6.8.1 — L'ingranaggio si ferma (8 ottobre 2026)

### Corretto
- **L'ingranaggio giallo al centro della ruota delle azioni ora si ferma con il mouse sopra**, come il resto della ruota. Si ferma anche quando il mouse è sopra un pulsante, e riparte insieme all'anello quando il mouse si allontana.

---

## 6.8 — Ritocchi alla ruota delle azioni (8 ottobre 2026)

### Aggiunto
- **La ruota delle azioni si può personalizzare come il resto dell'HUD:** in "Personalizza l'HUD" si sposta trascinandola e si ingrandisce o rimpicciolisce con − e + (o la rotellina del mouse). Con un doppio clic torna al suo posto.

### Corretto
- **L'ingranaggio al centro della ruota è centrato nel cerchio giallo.** Ora è un'icona disegnata come le altre e non più un simbolo di testo, che risultava spostato.
- **La ruota passa dietro le finestre:** mercato, dialoghi con i personaggi, zaino e gli altri pannelli ora la coprono, invece di averla sopra.
- **Le icone della ruota restano sempre dritte**, anche con il mouse sopra un pulsante. Prima, quando un pulsante cambiava (per esempio per il tempo di ricarica di un'abilità), le icone si ritrovavano storte. Ora anello e pulsanti girano insieme, e la rotazione si ferma quando passi il mouse sulla ruota.
- **Il doppio clic per rimettere un elemento dell'HUD al suo posto funziona di nuovo:** il primo clic ridisegnava le cornici e il secondo andava perso.

---

## 6.7 — Plugin per il server (8 ottobre 2026)

### Aggiunto
- **Plugin del server.** All'avvio, `node server.js` carica i plugin della cartella `plugins/`, accanto a server.js. Se la cartella non c'è la crea, con dentro le istruzioni (`LEGGIMI.md`) e un plugin di esempio spento (`_esempio.js`).
  - Un plugin è un file `nome.js` oppure una cartella `nome/` con `index.js`. Basta metterlo nella cartella: niente da installare.
  - I nomi che iniziano con `_` restano spenti.
  - Un plugin che va in errore viene segnato nel registro e non ferma il server; gli altri continuano a funzionare.
  - Cosa può fare un plugin:
    - reagire agli eventi del server: ingresso e uscita, cambio di zona, chat, vittorie nell'arena, boss dei dungeon, oggetti a terra, scambi;
    - aggiungere **comandi di chat** come `/dado`, e filtrare o bloccare i messaggi;
    - dare oro, esperienza, pozioni, livelli e oggetti, curare, riportare in città o disconnettere un giocatore;
    - mandare messaggi privati, in chat e annunci;
    - salvare dati che restano tra un riavvio e l'altro, e leggere una configurazione modificabile (`nome.config.json`);
    - usare timer, aggiungere pagine web su `/plugins/<nome>/` (anche riservate all'admin) e cambiare le impostazioni del server;
    - aggiungere codice al gioco e scambiare messaggi con esso.
- **Comandi di chat:** in multigiocatore, un messaggio che inizia con `/` va al server e non compare sopra l'eroe. `/aiuto` elenca i comandi dei plugin e `/plugin` mostra i plugin attivi.
- **Pannello admin, pagina Plugin:** ogni plugin con stato, versione, comandi, pagine ed errori. Ogni plugin si può spegnere e riaccendere, e il pulsante **Ricarica** carica subito plugin nuovi o modificati, senza riavviare il server. Nel registro c'è il filtro "Plugin".

### Modificato
- I regali che arrivano da un plugin dicono da quale plugin vengono ("Da Esempio: +50 oro").
- Il cookie del pannello admin vale anche per le pagine dei plugin riservate all'admin.
- Il titolo della scheda del browser mostra di nuovo la versione giusta.

### Corretto
- I comandi dei plugin non funzionano più con la chat disattivata o per un giocatore silenziato: prima un giocatore silenziato poteva ancora scrivere agli altri con comandi come `/dado`. `/aiuto` e `/plugin` restano sempre disponibili.
- Un plugin non può più registrare `/comandi` o `/plugins`: il server li gestisce già da sé, quindi quei comandi non sarebbero mai partiti. Ora il registro lo segnala al caricamento.

---

## 6.6 — Aldoria Vecchia (8 ottobre 2026)

### Aggiunto
- **Aldoria Vecchia, tutta nuova e molto più grande** (96×96 caselle).
  - **Le rovine:** il vecchio cuore della città, abbandonato. Case medievali distrutte, alcune ancora in fiamme e altre ridotte a macerie, travi carbonizzate, sentieri invasi dalle erbacce, alberi e cespugli che si riprendono le strade, e grandi crateri.
  - **Il silenzio:** niente nemici e nessuno in giro, solo nebbia. Ogni tanto si sente in lontananza qualcosa che somiglia a un urlo.
  - **Oggetti del passato** sparsi tra le rovine, che si rinnovano ogni giorno. Possono essere borse di monete annerite, cimeli di famiglia, armi e armature, oppure lettere e diari di chi c'era, che finiscono nel diario.
  - **Qualcosa di nascosto** tra le macerie, per chi cerca bene.
- **Un nuovo ingresso: il buco nel muro.** Il Moreau chiede aiuto e paga bene: *Il buco nel muro*, poi *Ciò che resta là fuori*.
  - **Dove:** dietro la vecchia casa vicino al porto, tra le casse, il muro sud-ovest della città è marcio.
  - **Cosa serve:** un piccone (lo vende il Fabbro Borin) e 6 assi di legna.
  - **Come si scava:** colpisci quando il segno è sulla crepa. Più scavi, più il segno corre veloce e la crepa si stringe. Se manchi, le pietre crollano: perdi un po' di scavo e un po' di vita. Al 30%, 60% e 90% devi puntellare il passaggio con le assi.
  - **I progressi** dello scavo si salvano.
- **Domande al Moreau** su cosa è successo ad Aldoria Vecchia, dove sono finiti gli abitanti, perché il cancello è sbarrato e se esiste un'altra strada. Più avanti, il Moreau avrà altro da raccontare.
- **Guardie del Re** ai lati di ogni porta della città.
- **Edifici più dettagliati** nella città e nei quartieri:
  - travi a vista e zoccolo di pietra;
  - fioriere con fiori sotto le finestre;
  - una lanterna accanto alla porta, che si accende col buio;
  - fumo che esce dai camini.

### Modificato
- **Sonno:** si può dormire ogni volta che fuori è buio, senza un orario fisso.
- **Il vecchio quartiere oltre il cancello ovest** ora si chiama **Borgo delle Ceneri**: è la periferia bruciata di Aldoria Vecchia, con banditi, spettri, ghoul e Lord Vexmoor. Le missioni che lo riguardano funzionano come prima, con i testi aggiornati.
- **Il Moreau ora racconta** che nessuno sa cosa sia successo quella notte: Vexmoor è solo una delle voci.
- **La mappa e la guida** hanno una pagina su Aldoria Vecchia e una aggiornata sul Borgo delle Ceneri.

---

## 6.5 — La mappa di Aldoria, i sogni e le lingue (8 ottobre 2026)

### Aggiunto
- **Mappa di Aldoria con guida turistica** (tasto M o il pulsante 🗺).
  - **Mappa:** la pianta vera della città, con edifici, strade, fontana e porto. Ogni edificio ha il suo nome, e un punto rosso segna dove sei.
  - **Quartieri e zone:** tutt'intorno ci sono i sette, collegati alle porte, ciascuno con il livello consigliato. La zona in cui ti trovi è evidenziata.
  - **Guida:** a fianco c'è la brochure «Benvenuti ad Aldoria». Per ogni zona dice come arrivarci, cosa si trova, quali creature e boss la abitano, e c'è una sezione sui sette dungeon. Cliccando una zona sulla mappa, la guida salta alla sua pagina.
- **Sonno al Motel.** Nella tua stanza c'è un letto: dopo le 19:00 puoi dormire fino alle 7:00 del mattino e ti risvegli con la vita piena. Nel mondo condiviso del server la notte scorre per tutti: ti riposi e recuperi la vita, ma l'ora non cambia.
- **Il mondo dei sogni.** Molto di rado, dormendo, il sonno non è quello di sempre.
  - **Il luogo:** un mondo di ruggine e cenere, con grate, reti metalliche, tubi, macchie scure e una sirena lontana.
  - **La figura:** una figura informe si avvicina e parla, poi svanisce e lascia un messaggio inciso nella ruggine: «turmsi lahig uoi».
  - **Il diario:** il messaggio finisce nel diario, e il bibliotecario della Biblioteca Arcana sa tradurlo.
- **Ruota delle azioni.** Le icone in basso sono sostituite da una ruota che gira molto lentamente e si ferma quando ci passi sopra.
  - Il tasto V la mostra o la nasconde, e nelle impostazioni puoi sceglierne un altro.
  - Sempre nelle impostazioni puoi tornare alla vecchia barra.
- **Lingua del gioco** nelle impostazioni: italiano, inglese o eldoriano.
  - **Inglese:** traduce menu, comandi, impostazioni, la barra e la maggior parte dei pulsanti. Dialoghi e missioni restano in italiano.
  - **Eldoriano:** la lingua antica del regno. Trasforma tutti i testi, sempre allo stesso modo: «re» è sempre «turmsi», «sotto» è sempre «uoi».
- **Animazioni nuove:** l'eroe respira da fermo e fa un vero fendente quando attacca (alza il braccio e affonda in avanti). Le gambe camminano anche nelle direzioni in diagonale. I nemici alzano le braccia prima di colpire.

---

## 6.4 — Tempesta, stiva e arti marziali (8 ottobre 2026)

### Aggiunto
- **Lo zaino si vede sulla schiena dell'eroe**, e cambia con quello che compri. Quello di tela è semplice. Il Zaino da viaggio ha una coperta arrotolata, quello da esploratore anche una lanterna. Quello del Mercante Reale è viola, con finiture d'oro.
- **Pesca tutta nuova.** Prima si **lancia**: tieni premuto Lancia, e se rilasci nella zona dorata l'amo va più lontano e abboccano pesci più rari. Quando il galleggiante va giù devi **ferrare** in tempo. Poi si **gira il mulinello**: tieni premuto Gira quando il pesce è stanco e lascia andare quando tira. Se la tensione del filo arriva in fondo il filo si spezza; se aspetti troppo il pesce scappa al largo. Mentre peschi vedi la canna in mano all'eroe, la lenza e il galleggiante sull'acqua. Il pannello della pesca ora sta di lato e non copre la scena.
- **I nemici parano.** Di tanto in tanto alzano le braccia e un tuo colpo fa solo il 20% del danno ("Parata!"). I boss parano più di rado.
- **Il Maestro Dino.** La Recluta Dino della caserma è diventato un maestro di arti marziali che spiega tutto urlando, con una voce fortissima. Insegna quattro tecniche, da usare con i tasti 1, 2, 3 e 4:
  - **Palmo del Drago:** un'onda d'urto davanti a te che scaraventa via i nemici.
  - **Calcio del Tornado:** colpisce tutti intorno e per un istante ti rende intoccabile.
  - **Passo dell'Ombra:** ricompari alle spalle del nemico con un colpo critico.
  - **Respiro della Tigre:** cura un terzo della vita e aumenta il danno per otto secondi.
  
  Le tecniche apprese compaiono nella barra in basso, con il tempo di ricarica.
- **Battaglia navale più ricca:**
  - **Cinematica iniziale:** il mare è calmo, poi arriva una tempesta, le onde trascinano la Sfida contro la Vedova Nera e tutti corrono ai cannoni.
  - **In battaglia** cade la pioggia, i fulmini colpiscono a caso una delle due navi, la telecamera trema quando vieni colpito e i gabbiani attraversano il cielo.
  - **Barili di rum** galleggiano tra le navi: colpiscili per riparare lo scafo.
  - **Palla incatenata:** dopo tre colpi a segno si carica e spezza gli alberi nemici, così i pirati per un po' non possono sparare.
  - **Arrembaggio:** una cinematica con i rampini e il salto a bordo. Sul ponte combatti la ciurma, poi si apre la botola della **stiva**, dove il Capitano Scarlatto ti aspetta tra amache, cannoni, lanterne e mucchi d'oro.
  - **Bottino:** sconfitto il Capitano, una cinematica mostra il bottino e compaiono **due casse con 100 monete ciascuna**.
- **Easter egg:** da qualche parte nella stiva della Vedova Nera c'è un vaso di terra...
- **Decorazioni nella battaglia navale:** timone, lanterne appese, bandiere pirata, barili e casse lungo le murate, cime arrotolate ai piedi degli alberi, scialuppe e boe in mare.

### Modificato
- **Corretto il difetto del busto** che si vedeva attraverso l'eroe. I pezzi del modello ora si disegnano nell'ordine giusto in tutte le direzioni, e le gambe non entrano più nel busto mentre cammini.
- **L'eroe si muove un po' più lentamente:** circa l'11% in meno.

---

## 6.3 — Voxelia Dimension (7 ottobre 2026)

### Aggiunto
- **Voxelia Dimension, una nuova modalità** con gameplay più d'azione, salvata separatamente dalla storia.
  - **Inizio:** una cinematica racconta come, una notte, nella Foresta di Elmwood, una cabina blu appare dal nulla e ti risucchia dentro.
  - **La Cabina:** dentro è immensa. Dalla console al centro scegli l'epoca in cui viaggiare; in ogni epoca c'è una cabina per tornare indietro.
  - **Selvaggio West (Dusty Creek, 1878):** ripulisci la città dai fuorilegge e sfida Black Jack a **duello**. Devi sparare appena compare "FUOCO!": né prima né dopo.
  - **Londra Vittoriana (1888):** la nebbia non si alza da quando è stato rubato l'Orologio del Tempo. **Indaga:** cerca cinque indizi nei vicoli e accusa uno dei tre sospettati, poi affronta il Dottor Corvus e i suoi scagnozzi.
  - **Rivoluzione (Parigi, 1789):** **difendi la barricata** da tre ondate di guardie reali e granatieri, usando le casse come copertura.
  - **Epoca delle Guerre (il fronte, 1917):** **avanza da una copertura all'altra** tra sacchi di sabbia, filo spinato e crateri. Elimina i soldati e distruggi tre nidi di mitragliatrice.
  - **Combattimento a distanza:** clicchi su un nemico per sparargli. Ogni epoca ha la sua arma: revolver, pistola a tamburo, moschetto lento ma potente, fucile rapido. Muri, casse e sacchi di sabbia fermano i proiettili, i tuoi e quelli nemici.
  - **Scelte e finali:** ogni epoca si chiude con una decisione che cambia il corso della storia. Il finale dipende da tutte e quattro: «La Linea Perfetta», «La Storia Incrinata» o «Il Tempo Spezzato».
  - **Ritorno a casa:** completate le quattro epoche, la console ti riporta nella dimensione originale con una cinematica finale.
  - **Musiche proprie** per la Cabina, il West, Londra, Parigi, il fronte e le due cinematiche.
- **Il server accetta il file del gioco anche con la versione nel nome** (per esempio `voxelia_v6.3.html`) e usa il più recente nella cartella.

### Modificato
- **Il menu principale si apre con la scelta della modalità: Storia, Voxelia Dimension e Parco giochi** (ancora in lavorazione). Creazione dell'eroe, difficoltà, continua e prologo sono ora dentro la Modalità Storia.

---

## 6.2 — Armi che crescono, boss con poteri, dungeon con i falò (7 ottobre 2026)

### Aggiunto
- **Maestria delle armi.** L'arma che usi si potenzia combattendo: ogni colpo le dà esperienza e a ogni livello di maestria (fino a ★10) fa il 4% di danno in più. Il livello compare accanto al nome dell'arma.
- **Zaini più capienti.** Li vendono Ugo e Borin, a caro prezzo:
  - Zaino da viaggio, 32 posti.
  - Zaino da esploratore, 40 posti.
  - Zaino del Mercante Reale, 48 posti.
- **Ogni boss ha il suo stile di combattimento e abilità uniche,** a rotazione e più rapide quando si infuria:
  - **Carica:** il boss si lancia contro di te.
  - **Terremoto:** tre onde d'urto in fila verso di te.
  - **Pioggia di colpi:** cerchi rossi intorno a te che esplodono.
  - **Esplosione:** una raffica di proiettili in tutte le direzioni.
  - **Teletrasporto:** il boss ricompare alle tue spalle.
  - **Rigenerazione:** il boss recupera parte della vita.
  - **Scudo:** il boss diventa immune per qualche secondo.
  - **Rinforzi:** il boss evoca alleati.
  
  Il Troll carica e fa tremare la terra. Il Necromante evoca scheletri, si teletrasporta e si cura. Il Re Lich usa quasi tutto. Il Capitano Scarlatto carica, spara raffiche ed evoca pirati.
- **Falò nei dungeon.** Due o tre per piano, con ceppi intorno: stando vicino al fuoco, senza nemici all'attacco nei paraggi, la vita torna piano piano.
- **Due nuove modalità nel menu**, ancora in lavorazione: **Voxelia Dimension** e **Parco giochi**.

### Modificato
- **I dungeon sono più grandi**, con più stanze e corridoi: da 34-40 caselle di lato a 48-60, e più nemici per piano.
- **Sotto i cancelli e le porte delle mura non si vede più il cielo**: c'è la strada lastricata.
- **Il Porto di Aldoria ha il suo cancello**, sia in città sia all'arrivo, in stile marinaro bianco e blu con borchie d'oro.
  - In città il molo verso il Porto è più largo, con lampioni e stendardi.
  - Arrivando al Porto c'è una piazzetta d'ingresso con statue, lampioni, stendardi e aiuole.
- **Il pontile vuoto accanto al molo del Porto è stato tolto.**
- **I cancelli di Foresta, Deserto e Picchi sono collegati al bordo della mappa**: entrando in una zona ci si trova all'ingresso, davanti al cancello nelle mura.
- **Le porte sono sulla faccia giusta del muro**, anche nei corridoi e ai lati delle stanze. Le uscite degli interni ora sono porte nel muro e non più portali.
- **Il Motel** ha due scalinate, a sinistra e a destra della reception. Portano a un unico corridoio con tutte e sei le stanze in affitto, tre per lato.

---

## 6.1 — Cancelli che si aprono e il pozzo delle alghe (7 ottobre 2026)

### Modificato
- **Foresta di Elmwood, Deserto di Khem e Picchi Gelidi non hanno più portali luminosi, ma cancelli veri.** I battenti si spalancano cigolando quando ti avvicini e si richiudono quando ti allontani. Valgono sia in città, sulle porte nord, est e ovest, sia nelle tre zone per tornare ad Aldoria. Ogni cancello ha il suo stile:
  - Foresta: battenti di legno, pilastri di pietra coperti d'edera.
  - Deserto: arenaria e borchie d'oro.
  - Picchi: ferro scuro e capitelli innevati.
- **L'Abisso Sommerso si raggiunge dal Porto**, scendendo da un vecchio **pozzo pieno di alghe** sulla banchina, con le bolle che salgono dall'acqua verde. Uscendo dall'Abisso si riemerge accanto al pozzo. Il vecchio portale sul molo della città non c'è più.
- La Guardia della Porta, il Pescatore Nino e il Saggio indicano la nuova strada per l'Abisso.

---

## 6.0 — Dungeon unici, battaglie navali e il prologo (7 ottobre 2026)

### Aggiunto
- **Prologo animato.** Una cinematica in sei scene racconta la storia: Aldoria e la Corona di Voxel, la caduta di Malakar, la Corona che si spezza, i sei luoghi dei frammenti, la Cittadella del Vuoto e l'arrivo dell'eroe. Parte da sola alla prima partita nuova; si rivede dal pulsante **Prologo** nel menu e si può saltare.
- **Battaglia navale.** L'Ammiraglio Corvo, sul molo del Porto, ti fa salpare con la Sfida (dal livello 4).
  - **Cannoni:** tieni premuto Fuoco (o Spazio) e rilascia quando il segno è nella zona verde, che cambia con la distanza dalla Vedova Nera. Un tiro preciso fa danno extra.
  - **Bordate nemiche:** quando arriva il colpo dei pirati, premi Manovra (Shift o E) all'ultimo momento per schivarlo.
  - **Arrembaggio:** affondata la nave nemica, salti sul suo ponte e affronti la ciurma (pirati e pirati con pistola) e il **Capitano Scarlatto**.
  - **Ricompense:** oro, esperienza e la **Sciabola di Scarlatto**. Ci sono anche due missioni dell'Ammiraglio.
- **Motel della Rosa dei Venti**, a sud della piazza, su due piani. Al piano terra c'è la reception; al primo piano un corridoio con sei stanze. Dalla Portiera Rosalba si affitta una stanza una volta per tutte. Nella stanza c'è un **baule personale da 40 posti** per custodire gli oggetti.
- **Vetrine dei mercanti.**
  - Ugo mostra sei pezzi del giorno.
  - Borin espone due set completi (arma, elmo, corazza e scudo): uno raro e uno epico, ciascuno con il suo nome, come "Set del Grifone".
  - La merce si rinnova a ogni giorno di gioco, con il conto alla rovescia accanto. Ogni pezzo si compra una volta sola e mostra il confronto con quello che indossi.
- **I personaggi parlano con dei versi** quando apri un dialogo: ogni personaggio ha la sua voce. Gli animali fanno il loro verso: mucche, pecore, maiali, galline, gabbiani, gatti e cavalli.
- **Undici musiche nuove:** una per ciascuno dei sette dungeon, più la battaglia navale, l'arrembaggio, il prologo e il motel.

### Modificato
- **Ogni dungeon ha uno stile unico, legato alla storia:**
  - Arredi propri: totem, funghi luminosi e gabbie nella Tana; sarcofagi e candele nella Cripta; obelischi e urne d'oro nella Piramide; cristalli e stalagmiti di ghiaccio nelle Caverne; bracieri e catene nella Fucina; coralli e alghe che ondeggiano nell'Abisso; cristalli del Vuoto fluttuanti e cerchi di rune nella Cittadella.
  - Muri propri: nicchie con teschi, fasce di geroglifici d'oro, punte di ghiaccio, crepe di lava, coralli e schegge che galleggiano.
  - Entrando al primo piano compare il racconto di come quel frammento è finito lì.
- **Due nemici nuovi per ogni dungeon:**
  - Tana: Sciamano Goblin e Cavalcalupi.
  - Cripta: Banshee e Cavaliere d'Ossa.
  - Piramide: Guardiano Anubi e Scorpione Reale.
  - Caverne: Spettro di Cristallo e Lupo di Cristallo.
  - Fucina: Fabbro Demone e Salamandra.
  - Abisso: Sirena e Anguilla Abissale.
  - Cittadella: Cavaliere del Vuoto e Occhio del Vuoto.
- **Animazioni ovunque:**
  - Eroi, personaggi e nemici muovono gambe e braccia quando camminano.
  - I nemici scattano in avanti quando attaccano e svaniscono affondando quando muoiono.
  - I personaggi respirano da fermi e gesticolano mentre ti parlano.
  - Gli alberi ondeggiano al vento.
- **Menu più vivo:** il titolo brilla, i pannelli entrano in dissolvenza e i pulsanti si sollevano al passaggio. In più ci sono scintille, uccelli in volo, stelle cadenti e i sei frammenti che orbitano sullo sfondo.
- **Ottimizzazione:** le entità fuori dallo schermo non vengono più ordinate né disegnate, e il rumore delle caselle si calcola una volta per zona invece che a ogni fotogramma.

---

## 5.3 — Plugin per il server (8 ottobre 2026)

### Aggiunto
- **Plugin del server.** All'avvio, `node server.js` carica i plugin della cartella `plugins/`, accanto a server.js. Se la cartella non c'è la crea, con dentro le istruzioni (`LEGGIMI.md`) e un plugin di esempio spento (`_esempio.js`).
  - Un plugin è un file `nome.js` oppure una cartella `nome/` con `index.js`. Basta metterlo nella cartella: niente da installare.
  - I nomi che iniziano con `_` restano spenti.
  - Un plugin che va in errore viene segnato nel registro e non ferma il server; gli altri continuano a funzionare.
  - Cosa può fare un plugin:
    - reagire agli eventi del server: ingresso e uscita, cambio di zona, chat, vittorie nell'arena, boss dei dungeon, oggetti a terra, scambi;
    - aggiungere **comandi di chat** come `/dado`, e filtrare o bloccare i messaggi;
    - dare oro, esperienza, pozioni, livelli e oggetti, curare, riportare in città o disconnettere un giocatore;
    - mandare messaggi privati, in chat e annunci;
    - salvare dati che restano tra un riavvio e l'altro, e leggere una configurazione modificabile (`nome.config.json`);
    - usare timer, aggiungere pagine web su `/plugins/<nome>/` (anche riservate all'admin) e cambiare le impostazioni del server;
    - aggiungere codice al gioco e scambiare messaggi con esso.
- **Comandi di chat:** in multigiocatore, un messaggio che inizia con `/` va al server e non compare sopra l'eroe. `/aiuto` elenca i comandi dei plugin e `/plugin` mostra i plugin attivi.
- **Pannello admin, pagina Plugin:** ogni plugin con stato, versione, comandi, pagine ed errori. Ogni plugin si può spegnere e riaccendere, e il pulsante **Ricarica** carica subito plugin nuovi o modificati, senza riavviare il server. Nel registro c'è il filtro "Plugin".

### Modificato
- I regali che arrivano da un plugin dicono da quale plugin vengono ("Da Esempio: +50 oro").
- Il cookie del pannello admin vale anche per le pagine dei plugin riservate all'admin.

---

## 5.2 — Aldoria più grande, eroe che si gira, arredi unici (7 ottobre 2026)

### Aggiunto
- **L'eroe si gira nella direzione in cui cammina**, in 8 direzioni, all'istante e senza animazione. Vale con WASD, con il clic sulla mappa, negli affondi e quando attacchi o parli con qualcuno, che guardi in faccia. Se lasci due tasti non nello stesso istante, l'eroe resta girato nella direzione diagonale. Gli altri giocatori ti vedono girato allo stesso modo.
- **Sei edifici nuovi ad Aldoria**, tutti con interno, abitanti e missioni:
  - **Panetteria di Gemma**, con forni accesi e rastrelliere del pane.
  - **Sartoria di Ottavia**, con manichini, telai e armadi.
  - **Caserma della Guardia**, con letti a castello, armature, rastrelliere e fantocci per l'addestramento.
  - **Scuderia**, con i box e tre cavalli: Saetta, Biscotto e Tempesta. Un altro cavallo pascola nel recinto fuori.
  - **Osservatorio**, con cupola e cannocchiale sul tetto.
  - **Municipio**, con torre dell'orologio e sala del consiglio.
- **12 personaggi nuovi e 8 missioni nuove**, tra cui il Capitano Ruggero, l'Astronomo Tolomeo, il Sindaco Bernardo e la Recluta Pino, che fa la ronda per le strade.
- **18 arredi nuovi:** forno, rastrelliera del pane, manichino, telaio, cannocchiale, mappamondo, armatura, letto a castello, box della stalla, scrivania, stendardo, pianoforte, candelabro, cavalletto da pittore, armadio, vasca da bagno, pendolo e cassettiera.

### Modificato
- **Aldoria è più del doppio di prima:** 72×72 caselle invece di 48×48.
  - Due viali larghi che si incrociano nella piazza della fontana, e strade di cerchia.
  - Sette porte nelle mura, con torri ai lati.
  - Mercato vicino alla piazza, un parco con statua e pozzo, e il giardino del municipio.
  - Un lungomare con casse, reti e ancore, e due moli: quello dell'Abisso e quello per il Porto.
  - Cimitero più grande, cortile del castello e otto abitanti che passeggiano.
- **Ogni interno ha il suo arredo.** Prima alcuni edifici usavano la stessa disposizione, ora no:
  - **Le sei ville del Quartiere Nobile:**
    - Villa Aurora: sala da ballo con pianoforte e candelabri.
    - Villa Smeraldo: studio del mercante di spezie, con mappamondi, casse e sacchi.
    - Villa Iris: atelier con cavalletti, manichini e statue.
    - Villa Rossa: sala delle armi con armature, stendardi e tavolo da guerra.
    - Villa Ponente: casa dell'armatore, con ancore, cime, cannocchiali e mappamondi.
    - Villa Grigia: salotto in lutto con camino, pendolo e candelabri.
  - **Le quattro case del Porto:**
    - La cucina di Teresa e Lucia.
    - La casa del vecchio pescatore Marino, con reti e ancora.
    - La bottega del retaio, con telai e reti stese.
    - La casa degli sposi, con letto matrimoniale e vasca.
  - **I due magazzini:** uno ordinato in corsie, l'altro un deposito disordinato con un baule nascosto.
- Il pannello admin riconosce i sei interni nuovi.

### Corretto
- **La figura dell'eroe non si sdoppia più nella finestra "Aspetto dell'eroe".** Ogni fotogramma ora cancella del tutto quello precedente. Nell'anteprima i pulsanti di rotazione girano l'eroe di 45° alla volta.

---

## 5.1 — Ogni edificio si può esplorare, il Porto rifatto (7 ottobre 2026)

### Aggiunto
- **Tutti gli edifici dei nuovi quartieri hanno una porta e un interno arredato**, con chi ci vive o ci lavora. Diciannove interni nuovi:
  - **Quartiere Nobile:** le sei ville (Aurora, Smeraldo, Iris, Rossa, Ponente, Grigia) e il Teatro dell'Opera, con palco, platea, attori e impresario.
  - **Campi e Mestieri:** il Mulino, con macine e sacchi di farina, e il Fienile, con balle di fieno, mucche e una pecora.
  - **Porto:** le quattro case dei pescatori, i due magazzini, la Pescheria, il Cantiere Navale, il Faro e la stiva del galeone **La Rondine**, con amache e cannoni.
- **31 personaggi nuovi** e **21 missioni nuove**, tra cui la Duchessa Aurora, il Generale Arturo, l'Impresario Vittorio, il Guardiano del Faro Anselmo e il Capitano Ferro della Rondine.
- **Conchiglie**, una risorsa nuova da raccogliere sull'isolotto del faro.
- La **Pescivendola Ida**, nella Pescheria, compra il pesce come Nella.

### Modificato
- **Il Porto è stato rifatto da capo:**
  - Sei moli e due pontili a T.
  - Un **galeone a tre alberi** e una **caravella** ormeggiati, quattro barche a vela e quattro gozzi che dondolano sull'acqua, più boe e barchette. Le navi hanno le lanterne accese di notte.
  - Dal molo centrale una passerella sale sulla Rondine.
  - **Sette pescatori** pescano dai moli con canna e lenza, e i gabbiani camminano sulla banchina.
  - Banchina con ancore, rotoli di cima, casse di pesce, reti stese, bancarelle e il cantiere con il legname.
  - Quattordici punti di pesca per il giocatore.
- **Il faro è alto quasi il doppio**, a strisce bianche e rosse, con finestre, lanterna e cupola: la sua luce si vede da lontano di notte.
- **Il mulino è più alto e più grande**, con pale più lunghe: le estremità sono di tela chiara e la parte vicina al centro è di legno.
- **Più dettagli in tutti i quartieri:**
  - Quartiere Nobile: carrozze, vasi sulla piazza, panchine lungo il viale e aiuole davanti alle ville.
  - Campi: alveari, abbeveratoi, carretti, sacchi di farina, un pozzo e un recinto lungo le vigne.
  - Aldoria Vecchia: l'accampamento dei banditi con tende e falò, ossa sparse, una fontana spezzata e due pozzi.

---

## 5.0 — I quartieri di Aldoria (7 ottobre 2026)

### Aggiunto
- **Quattro quartieri nuovi**, grandi (56×56 caselle), collegati alla città da quattro porte nuove nelle mura.
  - **Aldoria Nord · Quartiere Nobile** (porta nord-ovest): Palazzo del Conte, Banca di Aldoria, teatro, sei ville, piazza con fontana e statue, due giardini all'italiana con siepi, aiuole e panchine, il Roseto e viali alberati con lampioni.
  - **Aldoria Est · Campi e Mestieri** (porta est, in alto): campi di grano con spaventapasseri, mulino a vento con le pale che girano, bosco dei taglialegna con ceppi e cataste, segheria, fattoria, fienile, pollaio, pascolo con mucche e pecore, recinto dei maiali, frutteto di meli, vigne e orti.
  - **Aldoria Vecchia · Quartiere Abbandonato** (porta ovest, in basso): case bruciate e crollate, macerie, alberi secchi, uno stagno torbido, il cimitero, la cappella in rovina e la villa di Lord Vexmoor. Il cancello è sbarrato: si apre con la missione del **Moreau**, che aspetta accanto alla porta.
  - **Porto di Aldoria** (porta sud, dal nuovo molo in città): banchina, moli di legno, barche ormeggiate, faro su un isolotto, mercato del pesce, magazzini, cantiere navale, Locanda del Gabbiano e Capitaneria di Porto.
- **Sette interni nuovi**: Palazzo del Conte, Banca di Aldoria, Casa della Fattoria, Segheria, Cappella in rovina, Locanda del Gabbiano e Capitaneria di Porto.
- **43 personaggi nuovi** e **47 missioni nuove**, tra principali e secondarie: caccia, raccolta, pesca e consegne. In più ci sono gli animali della fattoria, che si muovono nei recinti.
- **Nemici nuovi** in Aldoria Vecchia: banditi, spettri e ghoul, oltre ai ratti giganti. Boss: **Lord Vexmoor, lo Spettro**.
- **Raccolta.** Grano, legna, mele, uova, rose e cimeli antichi si raccolgono con un clic e ricrescono dopo poco. Si vendono al Fattore Giacomo e al Mercante di Raccolti, ai prezzi del giorno.
- **Pesca.**
  - La canna si compra dal Pescatore Gino; poi c'è la Canna di quercia, che allarga la zona di presa e attira più pesci rari.
  - Si pesca dai galleggianti rossi sui moli: quando il pesce abbocca, premi Tira! con il segno bianco nella zona verde.
  - Nove prede, dalla sardina al pesce spada. Calamari e trote dorate abboccano solo di notte.
  - Il pescato si vende alla Pescivendola Nella, ai prezzi del giorno.

### Modificato
- Aldoria ha quattro porte in più nelle mura e un nuovo molo verso il Porto.
- Il messaggio di benvenuto e la Guardia della Porta indicano i nuovi quartieri.
- Il server e il pannello admin riconoscono le nuove zone.

---

## 4.7.2 — Menu iniziale nuovo (7 ottobre 2026)

### Modificato
- Il menu non è più una sola colonna: sotto il titolo (rimasto com'è) ci sono due riquadri affiancati e una barra in basso.
  - **Il tuo eroe:** ritratto dell'eroe con il suo aspetto, nome, codice stanza, pulsante Aspetto dell'eroe e, se c'è un salvataggio, Continua.
  - **Nuova partita:** le quattro difficoltà in una griglia 2×2, ognuna con la sua icona e un colore (verde Facile, blu Normale, arancione Difficile, rosso Incubo).
  - **In basso:** Impostazioni, Novità (con l'etichetta NUOVO) e Comandi, che mostra o nasconde l'elenco di tasti e mouse.
- Icone del menu in pixel art come quelle del gioco, al posto delle emoji.
- Animazione d'apertura: il paesaggio esce dal buio mentre la camera si allontana, il titolo cade al suo posto, poi entrano la descrizione, i due riquadri dai lati, le difficoltà una dopo l'altra e la barra in basso. L'animazione parte all'avvio del gioco, non quando si torna al menu da una partita.
- Su telefono i riquadri si dispongono uno sotto l'altro.

---

## 4.7.1 — Limite degli FPS e V-Sync (7 ottobre 2026)

### Aggiunto
- **FPS massimi** (Impostazioni → Fotogrammi): come lo schermo (o illimitati senza V-Sync), oppure 30, 45, 60, 75, 90, 120, 144, 165 o 240. Il limite è preciso anche quando non divide la frequenza dello schermo (per esempio 45 su uno schermo a 60 Hz).
- **V-Sync** attivabile e disattivabile:
  - attivo (predefinito): il gioco disegna al ritmo dello schermo, senza superarlo, con il movimento più regolare;
  - disattivato: il gioco calcola fotogrammi indipendentemente dallo schermo, fino al limite scelto (al massimo 400), e risponde un po' prima ai comandi. Il browser mostra comunque al massimo un'immagine per ogni aggiornamento dello schermo, e il consumo di batteria sale.
- Le impostazioni mostrano la frequenza misurata del tuo schermo (per esempio "circa 144 Hz").

### Note
- Un limite basso (30 o 60) fa scaldare e consumare meno portatili e telefoni.
- Il contatore FPS (Impostazioni → Interfaccia) mostra i fotogrammi davvero disegnati.

---

## 4.7 — Giorno e notte, orologio, bussola, icone nuove, scene, aspetto dell'eroe e HUD su misura (7 ottobre 2026)

### Aggiunto
- **Ciclo del giorno e della notte.** Un giorno di gioco dura 24 minuti reali (un minuto di gioco ogni secondo); il primo giorno comincia alle 8:00.
  - All'aperto la luce cambia con l'ora: alba arancione tra le 5 e le 7, pieno giorno, tramonto tra le 18:30 e le 21, notte fonda dalle 21 alle 5.
  - Il sole attraversa il cielo da est a ovest e i raggi di sole (in Ultra) partono da dove si trova; di notte compaiono la luna e le stelle.
  - Di notte si accendono lampioni, fucine, candele e finestre delle case, che fanno luce intorno a sé; l'eroe, gli altri giocatori, le torce e i portali illuminano lo spazio vicino. Nella foresta e in città volano lucciole.
  - Di notte, all'aperto, i nemici danno il 20% di esperienza in più (l'HUD lo ricorda con la luna).
  - Interni e dungeon non cambiano: lì è sempre la stessa luce.
  - Da soli l'ora si salva con l'eroe. In una stanza c'è un orologio del mondo tenuto dal server, uguale per tutti i giocatori e per tutte le stanze, che continua a scorrere anche quando nessuno gioca.
- **Prezzi dei mercanti legati al giorno del gioco:** Ugo, Borin e Mira cambiano i prezzi a ogni mezzanotte del gioco, non più a ogni giorno reale. A mezzanotte compare lo stendardo "Giorno N" e i negozi aperti si aggiornano. Nel negozio il riquadro dei prezzi mostra giorno e ora.
- **Orologio nell'HUD**, sotto la minimappa: una striscia delle 24 ore con il sole o la luna che si sposta, l'ora (per esempio 14:25), il momento del giorno (Alba, Mattina, Pomeriggio, Tramonto, Notte) e quanti giorni sono passati.
- **Bussola nella minimappa:** N (in rosso), E, S e O sui bordi; il nord è verso la porta della foresta. L'eroe sulla minimappa è una freccia che indica dove sta guardando.
- **Icone dell'HUD in pixel art** al posto delle emoji, nello stile del gioco e dei cursori: cuore, esperienza, oro, pozione, attacco, difesa, critico, punti arena, zaino, giocatori, colpo ad area, schivata, affondo, elisir, evento, fossa PvP, storia e missioni (spunta quando sono pronte). Anche i pulsanti della barra in basso hanno le nuove icone. Sugli schermi ad alta densità restano nitide.
- **Animazioni sceniche** per le interazioni:
  - parlando con un personaggio la camera si avvicina e inquadra entrambi, con bande nere sopra e sotto; si allontana quando chiudi il dialogo o te ne vai;
  - le finestre si aprono con una piccola animazione;
  - porte e portali hanno una transizione a iride (lo schermo si chiude in un cerchio sull'eroe e si riapre nella nuova zona) e un cartello con il nome della zona, il momento del giorno o il ciclo del dungeon;
  - i forzieri si aprono davvero: il coperchio si alza, esce una colonna di luce, saltano fuori monete e gli oggetti volano fuori e atterrano intorno; il forziere resta aperto;
  - gli oggetti raccolti o comprati volano verso il pulsante dello zaino, le monete guadagnate (nemici, forzieri, missioni, vendite) volano verso l'oro dell'HUD;
  - salendo di livello: colonna di luce, anelli, scintille e lo stendardo "Livello N!";
  - frammento della Corona: lampo, rallentatore, colonna di luce e primo piano sull'eroe;
  - quando un boss ti vede: stendardo con il suo nome, rallentatore e inquadratura su di lui; quando cade: lampo, esplosione di voxel e stendardo "Vittoria!";
  - stendardi per missione accettata e completata, vittoria e sconfitta nella fossa, scambio completato, nuovo giorno;
  - pozione (scintille verdi), equipaggiamento (lampo sull'eroe), forgia e potenziamento (scintille dell'incudine), pagina di diario (vola nello zaino), oggetto gettato a terra (vola dalle mani al suolo);
  - morte: lampo rosso, stendardo "Sei caduto" e risveglio ad Aldoria con la transizione;
  - casinò: pioggia di monete per le vincite di almeno 5 volte la puntata.
  - Nelle Impostazioni, sezione Animazioni, si spengono tutte le animazioni sceniche oppure solo le inquadrature (zoom e bande nere).
- **Aspetto dell'eroe** (pulsante nel menu, tasto C, oppure dalle Impostazioni): pelle (6 tonalità), capelli (rasati, corti, lunghi, coda, cresta, ricci) e 9 colori, occhi (6 colori), barba (nessuna, corta, lunga, baffi), tunica (8 colori, si vede quando non indossi una corazza), pantaloni (6), mantello (nessuno o 6 colori), corporatura (minuta, normale, robusta) ed elmo visibile o nascosto. Anteprima che si può ruotare e pulsante Casuale.
  - L'aspetto si salva con l'eroe; quello scelto nel menu vale anche per le partite nuove e per l'eroe salvato.
  - Gli altri giocatori ti vedono con il tuo aspetto, e il loro profilo (doppio clic) mostra il ritratto dell'eroe.
  - Anche l'eroe del menu animato ha il tuo aspetto.
- **HUD personalizzabile** (Impostazioni → HUD → Personalizza l'HUD): si possono trascinare e ingrandire o rimpicciolire (dal 60% al 180%, con − e + o la rotellina) il riquadro dell'eroe, la minimappa con la bussola, l'orologio, le missioni, la barra delle azioni, la chat e il nome della zona. Doppio clic su un elemento lo rimette al suo posto; "Ripristina tutto" o "Rimetti l'HUD com'era" tornano alla disposizione di partenza. La disposizione si salva e si adatta quando cambia la grandezza della finestra.

### Modificato
- La rotellina del mouse cambia lo zoom come prima; le inquadrature sceniche si sommano al tuo zoom e poi tornano indietro.
- La lista delle missioni sotto la minimappa è un po' più in basso per fare posto all'orologio.
- Il tasto C apre l'aspetto dell'eroe; la riga d'aiuto del menu lo ricorda.

### Server e pannello admin
- Il server tiene l'orologio del mondo (salvato in `voxelia-data.json`) e lo manda ai giocatori all'ingresso e ogni 2 secondi.
- Nel pannello admin la Panoramica mostra l'ora del mondo; in Impostazioni c'è la scheda "Ora del mondo" con alba, mezzogiorno, tramonto, mezzanotte e giorno dopo. L'ora va solo avanti, così i giorni e i prezzi non tornano mai indietro.

---

## 4.6 — Zaino nuovo, WASD, cursore, cielo e grafica Ultra (7 ottobre 2026)

### Aggiunto
- **Novità nel menu:** il pulsante 📜 Novità del menu principale apre questo changelog dentro il gioco, una versione per riquadro (la più recente è già aperta). L'etichetta NUOVO resta accesa finché non leggi le novità della versione attuale. Le Novità si aprono anche dalle Impostazioni.
- **Zaino rinnovato** (tasto I):
  - Ogni oggetto ha un'icona voxel disegnata dal gioco, diversa per tipo (spada, pugnale, ascia, martello, lancia, tridente, bastone, falce, elmo, corona, cappuccio, maschera, armatura a piastre, cotta di maglia, tunica, scudo rotondo e scudo a goccia) e colorata secondo la rarità.
  - Griglia di 24 caselle con il bordo del colore della rarità, il potenziamento (+1, +2…), il lucchetto degli oggetti bloccati e una freccia ▲ verde o ▼ rossa se l'oggetto è migliore o peggiore di quello che indossi.
  - In alto le quattro caselle dell'equipaggiamento (arma, elmo, corazza, scudo) con il riepilogo di attacco, difesa, critico e vita.
  - Barra di riempimento: verde, gialla quando restano 4 posti, rossa quando lo zaino è pieno.
  - Filtri (Tutti, Armi, Elmi, Corazze, Scudi) e ordinamento (Più recenti, Rarità, Potenza, Valore, Tipo); il gioco se li ricorda.
  - Cliccando un oggetto si apre la sua scheda: statistiche, affondo dell'arma con portata e ricarica, prezzo di vendita e confronto con l'oggetto equipaggiato.
  - Azioni: Equipaggia o Togli, 🔒 Blocca (un oggetto bloccato non si vende, non si getta e non si distrugge; "Vendi tutto" lo salta), 📦 Getta a terra, 🗑 Distruggi (serve un secondo clic su "Conferma" entro 4 secondi).
  - Pulsante ✨ Equipaggia i migliori: indossa in un colpo l'oggetto più forte di ogni tipo.
- **Oggetti gettati a terra visibili agli altri:** in multigiocatore l'oggetto compare a terra, in un sacchetto con il nome di chi l'ha gettato, per tutti gli eroi della stessa stanza nella stessa zona; nella chat compare "Nome ha gettato a terra Oggetto". Il primo che lo raccoglie lo prende. Gli oggetti restano a terra 10 minuti, anche se chi li ha gettati cambia zona o esce. Giocando da soli l'oggetto resta lì per te per 10 minuti, anche se ricarichi la pagina.
- Gli oggetti dell'arena sono vincolati: non si possono gettare, solo distruggere.
- **Movimento con WASD e frecce**, insieme ai comandi del mouse che restano tutti. W porta verso l'alto dello schermo, S verso il basso, A a sinistra, D a destra (anche in diagonale). La schivata va nella direzione dei tasti premuti.
- **Tasto R per interagire** con la cosa più vicina: parlare, aprire forzieri, porte e passaggi, raccogliere oggetti, leggere pagine e bacheche. Sopra ciò con cui puoi interagire compare un tasto R.
- **Cursore personalizzato** quando il mouse è nella finestra del gioco, in pixel art con contorno e ombra. Nelle Impostazioni si sceglie lo stile (Spada, Freccia, Guanto, Mirino o il cursore del sistema), il colore (oro, argento, rubino, smeraldo, zaffiro, ametista) e la dimensione (piccolo, medio, grande). Il cursore contestuale diventa una spada rossa sui nemici, un fumetto sui personaggi e un guanto su porte e oggetti. Sugli schermi ad alta densità il cursore usa un'immagine doppia e resta nitido. Su telefoni e tablet senza mouse la sezione del cursore non compare.
- **Cielo con nuvole** nelle zone all'aperto (città, Colosseo, foresta, deserto, picchi): cielo sfumato con il sole e nuvole voxel in rilievo che scorrono a velocità diverse, con colori propri per ogni zona. Si attiva e disattiva nelle Impostazioni (è acceso da Media in su).
- **Grafica Ultra** (nuova preimpostazione, oppure l'interruttore "Effetti Ultra"):
  - riflessi e scintillii sull'acqua e sulla lava;
  - bagliori luminosi intorno a lampioni, torce, fucine, candele, slot machine, portali, lava, frammenti della corona e oggetti rari;
  - raggi di sole e ombre delle nuvole che scorrono sul terreno;
  - dettagli del terreno: ciuffi d'erba e fiori in città e nella foresta, sassi e piccoli cactus nel deserto, chiazze di neve sui picchi, crepe nei dungeon;
  - riflessi di luce che passano sulle finestre;
  - lucciole nella foresta e polline nella città; scintille sugli oggetti rari;
  - ombre morbide sotto i personaggi, colori più vivi e una vignettatura calda ai bordi dello schermo.
- **Indicatore di ricarica sui pulsanti** della barra (pozione, colpo ad area, schivata e affondo): il pulsante si scurisce e mostra i secondi che mancano. Il pulsante della pozione diventa grigio quando le pozioni sono finite.
- Nell'HUD compare 🎒 20/24 quando lo zaino si sta riempiendo, in rosso con "zaino pieno" quando è pieno.

### Modificato
- **Ricariche più lunghe:** schivata 3 secondi (prima 1,1). Affondo: Pugnale 4,5 s (prima 2,2), Spada e Stocco 6 s (prima 3), Bastone 6 s (prima 3), Lancia 7 s (prima 3,4), Falce 7 s (prima 3,6), Ascia 8 s (prima 4,2), Martello e Clava 9,5 s (prima 5).
- **Zaino pieno:** gli oggetti trovati non vengono più venduti automaticamente; restano a terra accanto a te e li raccogli quando liberi un posto. Con lo zaino pieno non si possono comprare oggetti a sorpresa, forgiare o comprare nel negozio dell'arena.
- Il pulsante "Vendi" non compare sugli oggetti bloccati.
- La riga d'aiuto del menu e il messaggio di benvenuto citano WASD e il tasto R.

### Server e pannello admin
- Il server tiene gli oggetti a terra di ogni stanza e zona (al massimo 60 per zona: oltre, sparisce il più vecchio), controlla che chi raccoglie sia nella stessa zona a meno di 3 caselle, accetta al massimo un oggetto gettato ogni 0,3 secondi per giocatore e li toglie dopo 10 minuti.
- Il pannello admin mostra quanti oggetti ci sono a terra (in Panoramica e in Server), ha il pulsante "📦 Togli gli oggetti a terra" nella pagina Server e registra oggetti gettati e raccolti (tipo "Oggetti a terra" nel registro).

---

## 4.5 — Schivata, affondo, casinò e prezzi del giorno (7 ottobre 2026)

Funzioni create da un amico su una copia della 4.0 e unite alla versione attuale, senza perdere nulla di quanto aggiunto dopo (chat, profili, lista giocatori, pannello admin).

### Aggiunto
- **Schivata** (Shift o E, pulsante 🌀): scatto rapido di circa 2,6 caselle. Per 0,4 secondi si è invulnerabili; ricarica 1,1 secondi. Se schivi un colpo compare "Schivata!" e il tuo prossimo attacco nei 3 secondi successivi è un critico garantito. Funziona anche contro i colpi degli altri eroi nell'arena.
- **Affondo** (F, pulsante 🗡): scatto in avanti verso il bersaglio (o il nemico più vicino entro 7 caselle) che colpisce tutti i nemici attraversati e li spinge indietro. Cambia con l'arma:
  - Pugnale: Fendente rapido (portata 2,4, danno ×1,3, ricarica 2,2 s)
  - Spada: Affondo (2,8, ×1,6, 3 s) · Stocco: Affondo di stocco (3,4, ×1,7, 3 s)
  - Lancia: Stoccata (4, ×1,8, 3,4 s) · Bastone: Colpo di bastone (3, ×1,5, 3 s)
  - Ascia: Fendente (2,2, ×2,1, 4,2 s) · Falce: Falciata (2,6, ×1,8, 3,6 s)
  - Martello: Schianto (2,2, ×2,3, 5 s)
- Scia luminosa per schivata e affondo; ricariche visibili nell'HUD (🌀 e 🗡).
- **Casinò Fortuna d'Oro**: nuovo edificio nel sud della città, vicino al porto, con slot machine, tavoli verdi e tre personaggi (Croupier Lucien, Giocatore incallito, Dama fortunata). Dal croupier si gioca con puntate da 10, 50, 100 o 500 monete:
  - Slot machine: tris di 🍒×5, 🍋×8, 🔔×12, ⭐×20, 7️⃣×50, 💎×100; con una coppia la puntata torna indietro.
  - Dadi: sotto 7 o sopra 7 ×2,2, esattamente 7 ×5.
  - Roulette: rosso o nero ×2, zero ×36.
  - Blackjack: il blackjack paga 3:2, il banco si ferma a 17, si può raddoppiare con le prime due carte.
- **Prezzi del giorno**: i prezzi di Mercante Ugo, Fabbro Borin ed Erborista Mira cambiano ogni giorno (da circa −25% a +35% sul prezzo base). Ogni articolo può essere in 🔥 OFFERTA (−35%); alcuni giorni ci sono i saldi di stagione (−20% su tutto) o il mercato in rialzo (+20%). Accanto a ogni prezzo una freccia mostra quanto è cambiato rispetto a ieri. I prezzi sono uguali per tutti i giocatori nello stesso giorno.

### Modificato
- La barra dei pulsanti ha due tasti in più; sugli schermi più stretti di 1520 px mostra solo icone e tasti, per non coprire la chat.
- Il casinò compare anche nella lista giocatori (tasto P) e nel pannello admin.

---

## 4.4 — Pannello admin (7 ottobre 2026)

### Aggiunto
- Pannello admin per chi ospita il server, all'indirizzo `/admin` (per esempio `http://localhost:3000/admin`), nello stile grafico di Voxelia con il paesaggio voxel animato sullo sfondo.
- All'avvio `node server.js` chiede di scegliere la password del pannello (almeno 6 caratteri, da ripetere due volte; i caratteri compaiono come asterischi). Su un hosting senza terminale la password si imposta con la variabile `ADMIN_PASSWORD`; se manca, il server ne genera una casuale e la stampa nel registro.
- **Panoramica:** giocatori online e picco, stanze attive, tempo online, ping medio, connessioni totali, memoria e CPU; annuncio a tutti; interruttori rapidi per manutenzione, PvP, scambi e chat; salvataggio e backup; indirizzi da condividere; attività recente.
- **Giocatori:** tabella con stanza, posizione, livello, vita, difficoltà, oro, ping, IP e tempo di connessione, con ricerca. Per ogni giocatore: dare oro, esperienza, pozioni, livelli o un oggetto della rarità scelta; cura completa; teletrasporto ad Aldoria; silenzio in chat; espulsione e ban (solo nome o nome e IP) con motivo.
- **Stanze:** giocatori di ogni stanza, cicli dei dungeon modificabili o azzerabili, annuncio alla singola stanza.
- **Chat:** tutti i messaggi delle stanze con filtro, possibilità di scrivere come Admin o come annuncio.
- **Classifica:** modifica di vittorie, sconfitte, punti e punti da spendere; rimozione di un giocatore; azzeramento totale con conferma scritta.
- **Ban e silenzi:** elenco con revoca, ban per nome anche di giocatori offline.
- **Impostazioni:** giocatori massimi, modalità manutenzione, messaggio di benvenuto, PvP, scambi, chat, eventi con esperienza e oro moltiplicati (×1,5, ×2, ×3).
- **Registro:** ingressi, uscite, espulsioni, ban, azioni dell'admin, vittorie in arena, scambi e dungeon completati, con filtro per tipo.
- **Server:** informazioni tecniche, salvataggio manuale, download del backup, cambio password, disconnessione di tutti i giocatori e arresto del server con conferma scritta.

### Nel gioco
- Chi viene espulso o bandito vede una finestra con il motivo e torna al menu; il gioco non prova a riconnettersi da solo.
- Annunci e messaggi dell'admin compaiono in arancione nel registro della chat.
- Durante un evento l'HUD mostra "✨ Evento: XP ×2" (o oro).
- La presenza inviata al server include difficoltà e oro, per mostrarli nel pannello.

### Sicurezza
- La password non viene salvata su disco: il server ne tiene solo un'impronta (scrypt) in memoria.
- Sessione con cookie HttpOnly e SameSite=Strict, valida 12 ore; ogni comando richiede un'intestazione dedicata.
- Dopo 5 password sbagliate dallo stesso indirizzo l'accesso viene bloccato per almeno un minuto.
- Cambiando la password dal pannello si chiudono tutte le altre sessioni.

### File
- Nuovo file `admin.html`, da tenere nella stessa cartella di `server.js` e `voxelia.html`.
- `voxelia-data.json` ora contiene anche impostazioni, ban e giocatori silenziati.

---

## 4.3 — Lista giocatori e ping (7 ottobre 2026)

### Aggiunto
- Tasto P (e pulsante 👥 Giocatori): lista di tutti i giocatori della stanza, in qualunque zona siano, aggiornata ogni secondo.
- Per ogni giocatore: nome, livello, vita in percentuale, zona e posizione. In città dice vicino a quale luogo si trova (castello, mercato, porto…), nelle zone aperte e nei dungeon la direzione (nord-est, centro…), nel Colosseo se è nella fossa o nella sala d'attesa. Tra parentesi le coordinate.
- Segnalino del ping per ogni giocatore, con tacche colorate e millisecondi: verde sotto 80 ms, giallo sotto 150, arancione sotto 300, rosso oltre.
- Il proprio ping compare anche nell'HUD, accanto al numero di giocatori.
- Dalla lista si apre il profilo di qualsiasi giocatore, anche se è in un'altra zona.

### Modificato
- La barra dei pulsanti in basso è spostata a destra per non coprire la chat; sugli schermi più stretti di 1250 px mostra solo icone e tasti.
- Se provi a scambiare con un giocatore di un'altra zona, il messaggio ora spiega che dovete essere nella stessa zona.
- Il segnalino del ping usa quattro barrette sottili (2 px) di altezza crescente, al posto dei blocchi di testo più spessi.

### Server
- Il server misura il ping di ogni giocatore ogni 2 secondi (messaggi `pi` e `po`).
- Nuovo messaggio `who` con la lista dei giocatori della stanza.

---

## 4.2 — Profilo dei giocatori (7 ottobre 2026)

### Aggiunto
- Con un doppio clic su un altro eroe, fuori dalla fossa dell'arena, si apre il suo profilo: livello, vita, esperienza, difficoltà, attacco, difesa, critico, oro, zona, frammenti, missioni fatte, dungeon vinti, nemici sconfitti, progresso della storia ed equipaggiamento completo.
- Nel profilo compaiono vittorie, sconfitte e punti arena, presi direttamente dal server.
- Dal profilo si propone lo scambio, come prima.

### Modificato
- Un clic singolo su un altro eroe non apre più nessuna finestra: si cammina o si attacca il nemico che c'è sotto, così non si aprono finestre per sbaglio durante i combattimenti. Il doppio clic deve arrivare entro mezzo secondo.
- Nella fossa dell'arena il clic singolo continua ad attaccare l'avversario.

### Server
- Nuovi messaggi `prof` e `profr` per chiedere e inviare il profilo, solo tra giocatori della stessa stanza.

---

## 4.1 — Registro della chat (7 ottobre 2026)

### Aggiunto
- Registro della chat in basso a sinistra, sopra la casella di testo. Mostra ora, nome e messaggio; i tuoi messaggi hanno il nome in verde, quelli degli altri in azzurro.
- I messaggi in chat arrivano a tutta la stanza (stesso codice), anche a chi è in un'altra zona. Accanto al nome compare tra parentesi la zona di chi scrive.
- Avvisi del gioco nel registro, in giallo: giocatori che entrano o escono dalla stanza, vittorie e punti arena, scambi completati, missioni consegnate, boss sconfitti.
- Il registro tiene gli ultimi 80 messaggi, si scorre con la rotella e diventa semitrasparente quando non arrivano messaggi.

### Modificato
- La casella della chat è più larga (260 px) e su telefono si adatta allo schermo senza coprire i pulsanti.
- Il fumetto sopra la testa resta visibile solo a chi è nella tua stessa zona.

### Server
- Nuovo messaggio `chat` inoltrato a tutta la stanza, con limite di un messaggio ogni 0,4 secondi per giocatore.
- Nuovi avvisi di entrata e uscita dalla stanza.
- I simboli `<` e `>` vengono rimossi dai messaggi.

---

## 4.0 — Arena, dungeon, città e storia (7 ottobre 2026)

### Arena PvP e classifica
- Nuovo Colosseo di Aldoria (nord-est della città) con sala d'attesa sicura e fossa di sabbia per i duelli tra giocatori.
- Ogni vittoria vale da 10 a 30 punti arena (10 + 2 per ogni livello di differenza a favore dell'avversario).
- Il server verifica le vittorie; battere lo stesso avversario entro 30 secondi non conta.
- Negozio dell'arena del Maestro Kael con 8 oggetti esclusivi di rarità "Arena" (potenza ×3,2 e ×3,9), vincolati: non si vendono né si scambiano.
- Classifica dei giocatori per punti o per vittorie (tasto L, tabellone in piazza e nel Colosseo), salvata dal server in `voxelia-data.json`.

### Dungeon
- Sette dungeon: Tana dei Goblin, Cripta Dimenticata, Piramide di Khem, Caverne di Cristallo, Fucina Infernale, Abisso Sommerso, Cittadella del Vuoto. Da 2 a 4 piani ciascuno.
- Quando il boss cade, il dungeon passa al ciclo successivo: nuova mappa, nemici di 3 livelli più forti, 25% di oro in più. Il ciclo è condiviso da tutta la stanza.
- Torce, colonne, pozze di lava, acqua o vuoto, e illuminazione dinamica.
- Dopo il boss compaiono uscita, forziere ricco e frammento della Corona.

### Storia e lore
- Nuova trama: il Re Lich Malakar ha spezzato la Corona di Voxel in sei frammenti. Si recuperano nei sei dungeon, si consegnano al Re Aldric e si apre la Cittadella del Vuoto per lo scontro finale.
- 14 pagine del diario di Malakar sparse nei dungeon.
- Nuovo Diario (tasto K) con frammenti, stato dei dungeon e pagine raccolte.

### Nemici, boss e oggetti
- Nuova zona aperta: Picchi Gelidi (livello 7), con Lupo del Gelo, Yeti, Elementale di Ghiaccio e il Drago di Brina.
- 19 nuovi nemici, tra cui nemici a distanza con proiettili schivabili. L'Orco è stato rimosso.
- 7 nuovi boss: Re Goblin Grugnak, Necromante Velka, Sfinge Antica, Regina dei Ragni, Drago di Brina, Signore della Fiamma Ignis, Leviatano. Il Re Lich è diventato il boss finale della Cittadella.
- Meccaniche dei boss: colpo devastante annunciato da un cerchio rosso, furia sotto metà vita, evocazione di rinforzi.
- 10 oggetti unici leggendari, uno per boss.
- Colpi critici, bonus di vita sugli oggetti epici e leggendari, nuovi tipi di arma e armatura.
- Zaino portato da 18 a 24 posti, con confronto ▲▼ rispetto all'oggetto indossato.

### Città di Aldoria
- Città quattro volte più grande (48×48): strade, piazza con fontana, porto con pontile, cimitero, mercato, giardini e lampioni.
- 9 edifici esplorabili: Castello, Biblioteca Arcana, Taverna del Drago Ubriaco, Fucina di Borin, Bottega dell'Erborista, Tempio della Luce e tre case.
- Oltre 20 personaggi con dialoghi, tra cui sei cittadini che passeggiano.
- Fabbro Borin: forgia di oggetti rari ed epici e potenziamento fino a +5.
- Erborista Mira: pozioni ed elisir di forza e di pietra.

### Missioni
- 31 missioni da 9 personaggi, con ricompense in monete ed esperienza: cacce, raccolta di materiali, consegne e boss.
- Segni ! e ? sopra i personaggi, pannello Missioni (tasto J) ed elenco a destra dello schermo.

### Scambi
- Scambio di oggetti e monete tra giocatori: si propone cliccando un altro eroe, avviene solo quando confermano entrambi. Il server controlla le offerte.

### Impostazioni e audio
- Nuovo menu Impostazioni (tasto O): volumi di musica ed effetti, preimpostazioni grafiche, risoluzione di rendering, particelle, ombre, luci, numeri dei danni, nomi, minimappa, contatore FPS.
- Musiche di sottofondo generate dal gioco per menu, città, foresta, deserto, picchi, interni, dungeon, arena e boss.
- Particelle per ogni zona: foglie, sabbia, neve, braci, bolle, petali, coriandoli.

### Altro
- Salvataggio automatico nel browser e pulsante "Continua" nel menu.
- Pulsanti in basso per zaino, missioni, diario, classifica, pozione, colpo e opzioni.
- Disegno più veloce: pavimento e minimappa vengono disegnati una sola volta per zona.

---

## 3.0 — Server per giocare da wifi diverse

### Aggiunto
- `server.js`: server Node.js senza dipendenze che serve il gioco e collega i giocatori via WebSocket.
- Possibilità di giocare con amici su reti diverse tramite un tunnel (cloudflared o ngrok).

---

## 2.1 — Correzione del multigiocatore

### Corretto
- Le altre schede e gli altri dispositivi dello stesso account non venivano mostrati.
- Rimosse le stanze con nome, che potevano rifiutare l'ingresso senza errori visibili.

### Aggiunto
- Riga di stato della connessione sotto le statistiche.

---

## 2.0 — Multigiocatore e menu animato

### Aggiunto
- Multigiocatore con codice stanza: stesso mondo e stessi nemici per chi usa lo stesso codice.
- Altri eroi visibili con nome, livello, vita ed equipaggiamento; puntini sulla minimappa.
- Chat con fumetto sopra la testa (tasto Invio).
- Menu con paesaggio voxel che scorre in loop, titolo e pulsanti animati.

---

## 1.0 — Prima versione

### Aggiunto
- RPG punta e clicca in grafica voxel isometrica.
- Quattro difficoltà: Facile, Normale, Difficile, Incubo (morte permanente).
- Città di Aldoria con mercante e guaritore, Foresta di Elmwood, Deserto di Khem e Cripta a tre piani.
- Nove nemici e tre boss: Troll, Faraone e Re Lich.
- Armi, elmi, corazze e scudi in quattro rarità.
- Livelli, esperienza, pozioni, colpo ad area e minimappa.
