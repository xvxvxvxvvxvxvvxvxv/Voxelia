# Indice dei dati

Generato da `tools/estrai/estrai.mjs`: non si modifica a mano. Il formato è spiegato in `tools/estrai/LEGGIMI.md`, quello che
manca (e perché) in `RAPPORTO.md`.

| Che cosa | Quanti |
|---|---|
| zone | 138 |
| dungeon | 12 |
| personaggi | 216 |
| tipi di nemici | 113 (25 boss) |
| missioni | 130 |
| filmati | 55 (192 scene) |
| brani | 112 |
| tipi di arma | 20 |
| testi in inglese | 14835 |
| tabelle | 611 |
| modelli | 2367 (43033 blocchi) |
| entità nelle zone | 1808 |
| momenti della storia | 134 (627 stati di zona diversi) |

- `world/index.json`: le zone con nome, misura e livello. `world/zones/`: una zona per file. `world/geometry/`: com'è disegnata nell'originale.
- `world/new_game.json`: la partita appena cominciata. `world/variants.json`: i momenti della storia; `world/variants/`: che cosa cambia in ogni zona.
- `models/`: i modelli a blocchi, un file per categoria.
- `tables/`: le tabelle del gioco, con il loro nome originale.
- `../i18n/game.en.po`: i testi in inglese.

## `../i18n/game.en.po`

| Tabella | Che cos'è |
|---|---|
| `EN` | traduzione inglese (non c'è un dominio «lingua») |
| `ENX` | traduzione inglese (non c'è un dominio «lingua») |

## `tables/aspetto.json`

| Tabella | Che cos'è |
|---|---|
| `APD` | aspetto dell'eroe: parti, scelte, partenza e ordine |
| `APK` | aspetto dell'eroe: parti, scelte, partenza e ordine |
| `APO` | aspetto dell'eroe: parti, scelte, partenza e ordine |
| `EQD` | forme dell'equipaggiamento e quella di partenza |
| `EQFACE` | colori delle divise e copricapi che coprono capelli o viso |
| `EQG` | colori base dei metalli e del legno |
| `EQHAT` | colori delle divise e copricapi che coprono capelli o viso |
| `EQK` | colori base dei metalli e del legno |
| `EQN` | colori base dei metalli e del legno |
| `EQT` | forme dell'equipaggiamento e quella di partenza |
| `EQTU` | colori delle divise e copricapi che coprono capelli o viso |
| `EQW` | colori base dei metalli e del legno |
| `SKIN` | aspetto dell'eroe: parti, scelte, partenza e ordine |

## `tables/attivita.json`

| Tabella | Che cos'è |
|---|---|
| `ABL` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |
| `ANI47` | animali da compagnia: prezzo, colori, aiuto |
| `BACR` | risorse richieste dalla bacheca |
| `BATS` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |
| `CARDV` | casinò: carte, semi, simboli e premi della slot, rossi della roulette |
| `CAV46` | cavalli: razze, prezzi e manti |
| `CAVC` | cavalli: razze, prezzi e manti |
| `CHOPD` | taglio della legna: alberi, colpi, resa e giorni |
| `CHOPN` | taglio della legna: alberi, colpi, resa e giorni |
| `CHOPW` | taglio della legna: alberi, colpi, resa e giorni |
| `CLSM` | classifiche settimanali: categorie, titoli e mantelli |
| `CLSM0` | classifiche settimanali: categorie, titoli e mantelli |
| `CLSN` | classifiche settimanali: categorie, titoli e mantelli |
| `CLST` | classifiche settimanali: categorie, titoli e mantelli |
| `CRTA` | gioco di carte: elementi, mazzo, speciali, avversari, puntate |
| `CRTB` | gioco di carte: elementi, mazzo, speciali, avversari, puntate |
| `CRTD` | gioco di carte: elementi, mazzo, speciali, avversari, puntate |
| `CRTE` | gioco di carte: elementi, mazzo, speciali, avversari, puntate |
| `CRTI` | gioco di carte: elementi, mazzo, speciali, avversari, puntate |
| `CRTS` | gioco di carte: elementi, mazzo, speciali, avversari, puntate |
| `EV46` | eventi del mondo: tipi, cadenza e durata (sp e ann di EV46 sono stato) |
| `EV_DUR` | eventi del mondo: tipi, cadenza e durata (sp e ann di EV46 sono stato) |
| `EV_SLOT` | eventi del mondo: tipi, cadenza e durata (sp e ann di EV46 sono stato) |
| `FACC` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |
| `FGR` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `FISHI` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `FISHT` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `FRC` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `FRN` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `FTFIL` | foto: pose e filtri |
| `FTPOSE` | foto: pose e filtri |
| `FX73` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `MSRC47` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `MSTD` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `MSTM` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `MSTN47` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `MSTP` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `MSTW` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `MST_MET` | mestieri: banchi, ingredienti, ricette, metalli, durata e prezzi |
| `REDS` | casinò: carte, semi, simboli e premi della slot, rossi della roulette |
| `ROD` | pesca: pesci, pesi, prezzi, rarità, luoghi, canne |
| `SEAG` | mare di Stefano: luoghi e colori |
| `SEAZ` | mare di Stefano: luoghi e colori |
| `SLS` | casinò: carte, semi, simboli e premi della slot, rossi della roulette |
| `SUITS` | casinò: carte, semi, simboli e premi della slot, rossi della roulette |
| `TRE` | taglio della legna: alberi, colpi, resa e giorni |
| `UT` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |
| `UTK` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |
| `WA` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |
| `WE` | battaglie campali: luoghi, truppe, abilità, fazioni e basi |

## `tables/atto1.json`

| Tabella | Che cos'è |
|---|---|
| `A1C` | capitoli, passi, testi e sbarramenti dell'Atto I |
| `A1CU` | leggende, voci di città e finali dei capitoli |
| `A1DG` | capitoli, passi, testi e sbarramenti dell'Atto I |
| `A1LEG` | leggende, voci di città e finali dei capitoli |
| `A1LOCK` | capitoli, passi, testi e sbarramenti dell'Atto I |
| `A1MK` | leggende, voci di città e finali dei capitoli |
| `A1OLD` | capitoli, passi, testi e sbarramenti dell'Atto I |
| `GZ` | Gazzetta: numeri, illustrazioni, edicole e arredi |
| `GZD` | Gazzetta: numeri, illustrazioni, edicole e arredi |
| `GZL` | Gazzetta: numeri, illustrazioni, edicole e arredi |
| `GZP` | Gazzetta: numeri, illustrazioni, edicole e arredi |
| `GZS` | Gazzetta: numeri, illustrazioni, edicole e arredi |
| `NEWS1` | edizione speciale della Gazzetta sull'arresto |
| `TOL1` | torre di Tolomino: posto, oggetti, testi e arredi |
| `TOLB` | torre di Tolomino: posto, oggetti, testi e arredi |
| `TOLC` | torre di Tolomino: posto, oggetti, testi e arredi |
| `TOLD` | torre di Tolomino: posto, oggetti, testi e arredi |

## `tables/atto2.json`

| Tabella | Che cos'è |
|---|---|
| `A88C` | Custodi, dungeon, posti e iscrizioni di Eldora |
| `A88D` | Custodi, dungeon, posti e iscrizioni di Eldora |
| `A88P` | Custodi, dungeon, posti e iscrizioni di Eldora |
| `A88PR` | arredi 3D di Eldora come funzioni |
| `A88S` | obiettivi, interlocutori, dialoghi e domande dell'Atto II |
| `A88T` | obiettivi, interlocutori, dialoghi e domande dell'Atto II |
| `A88WHO` | obiettivi, interlocutori, dialoghi e domande dell'Atto II |
| `B88` | battute dei boss e boss dell'Atto II |
| `BOSS88` | battute dei boss e boss dell'Atto II |
| `INS88` | Custodi, dungeon, posti e iscrizioni di Eldora |
| `QA88` | obiettivi, interlocutori, dialoghi e domande dell'Atto II |

## `tables/atto3.json`

| Tabella | Che cos'è |
|---|---|
| `A3CADUTI` | dopo la guerra: assenti, caduti, lettere e voci |
| `A3COMP` | compagni di battaglia: danno, portata, velocità, grida |
| `A3CR` | l'ombra: colore e fasi con testi |
| `A3FASI` | l'ombra: colore e fasi con testi |
| `A3FF` | filmati dell'Atto III: chi parla, fuochi, ordine |
| `A3FILM` | filmati dell'Atto III: chi parla, fuochi, ordine |
| `A3GRIDO` | compagni di battaglia: danno, portata, velocità, grida |
| `A3NOALD` | dopo la guerra: assenti, caduti, lettere e voci |
| `A3PHCD` | potere di Phobes: raggio e ricarica |
| `A3PHR` | potere di Phobes: raggio e ricarica |
| `A3PORTA` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3ROSA` | dopo la guerra: assenti, caduti, lettere e voci |
| `A3S` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3SP` | compagni di battaglia: danno, portata, velocità, grida |
| `A3VOCI` | dopo la guerra: assenti, caduti, lettere e voci |
| `A3W1` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3W2` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3W3` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3W4` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3WHO` | filmati dell'Atto III: chi parla, fuochi, ordine |
| `A3Z` | zone, ondate, porta, passi e nomi dell'Atto III |
| `A3ZN` | zone, ondate, porta, passi e nomi dell'Atto III |

## `tables/combattimento.json`

| Tabella | Che cos'è |
|---|---|
| `ATK` | ricarica della capriola, durata del colpo, abilità del Maestro |
| `BIL81` | bilanciamento di campagna, difesa e prezzi |
| `CBN` | combo di ogni arma e nomi delle armi |
| `CBW` | combo di ogni arma e nomi delle armi |
| `DFS` | difficoltà e moltiplicatori |
| `DIF83` | bilanciamento di campagna, difesa e prezzi |
| `DODGE_CD` | ricarica della capriola, durata del colpo, abilità del Maestro |
| `EL55` | elementi: effetti, debolezze, temi e parole che li assegnano |
| `ELK55` | elementi: effetti, debolezze, temi e parole che li assegnano |
| `ELRX55` | elementi: effetti, debolezze, temi e parole che li assegnano |
| `ELTH55` | elementi: effetti, debolezze, temi e parole che li assegnano |
| `ELW55` | elementi: effetti, debolezze, temi e parole che li assegnano |
| `HARD` | difficoltà e moltiplicatori |
| `LG` | affondi per tipo d'arma, parole che li scelgono |
| `LGA` | affondi per tipo d'arma, parole che li scelgono |
| `MER83` | bilanciamento di campagna, difesa e prezzi |
| `SKL` | ricarica della capriola, durata del colpo, abilità del Maestro |
| `STW` | costo in resistenza delle armi e soglia di ripresa |
| `ST_OK` | costo in resistenza delle armi e soglia di ripresa |
| `WPN43` | tecniche speciali delle armi |
| `WPN43N` | tecniche speciali delle armi |
| `WPN43T` | tecniche speciali delle armi |

## `tables/compagni.json`

| Tabella | Che cos'è |
|---|---|
| `DOMEV` | domatura: soglia, famiglie e nomi evoluti |
| `DOMF` | domatura: soglia, famiglie e nomi evoluti |
| `DOMSEAL` | domatura: soglia, famiglie e nomi evoluti |
| `EGG55C` | uova e incroci: tempi e costo |
| `EGG55T` | uova e incroci: tempi e costo |
| `EGGT` | uova e incroci: tempi e costo |
| `PVR` | rarità e varianti dei compagni (con filtro di colore) |
| `PVT` | rarità e varianti dei compagni (con filtro di colore) |
| `SRMAX` | serraglio: capienza, recinti, potenziamenti, taglie |
| `SRPEN` | serraglio: capienza, recinti, potenziamenti, taglie |
| `SZ55` | serraglio: capienza, recinti, potenziamenti, taglie |
| `UP55` | serraglio: capienza, recinti, potenziamenti, taglie |

## `tables/corona.json`

| Tabella | Che cos'è |
|---|---|
| `AME9` | enigmi delle sei stanze del Cuore |
| `C9` | Cuore della Corona: stanze, nomi, posti |
| `C9R` | Cuore della Corona: stanze, nomi, posti |
| `CRGEM` | menu a Corona: gemme, descrizioni, giro e misure |
| `CRGY` | menu a Corona: gemme, descrizioni, giro e misure |
| `CRR` | menu a Corona: gemme, descrizioni, giro e misure |
| `CU9G` | Cuore della Corona: stanze, nomi, posti |
| `CU9K` | Cuore della Corona: stanze, nomi, posti |
| `CU9N` | Cuore della Corona: stanze, nomi, posti |
| `DIA9` | enigmi delle sei stanze del Cuore |
| `ECO9` | testi degli echi delle sei stanze |
| `GEM80` | sei gemme da ottenere e come |
| `NG80` | sei gemme da ottenere e come |
| `RUB9S` | enigmi delle sei stanze del Cuore |
| `TOP9` | enigmi delle sei stanze del Cuore |
| `UNL55T` | avviso per Tomorrow chiuso |
| `W80` | ondate dell'arena del Cuore; alla fine arrivava l'Eco della Corona (E.eco80), che oggi nessuno crea più (tolto dal gioco: Vecchia arena del Cuore: dalla 8.9 al suo posto ci sono le sei stanze) |
| `ZAF9` | enigmi delle sei stanze del Cuore |

## `tables/dialoghi.json`

| Tabella | Che cos'è |
|---|---|
| `MANQ` | domande e risposte dei personaggi |
| `MQ` | domande e risposte dei personaggi |
| `QA` | domande e risposte dei personaggi |
| `VLINES` | battute casuali dei paesani |

## `tables/dungeon.json`

| Tabella | Che cos'è |
|---|---|
| `DG` | i dodici dungeon: livello, piani, nemici, boss, ingresso, tema |
| `DGH` | indicazioni per trovare i dungeon |
| `DGX` | nemici aggiunti ai dungeon |
| `DLORE` | testo d'ingresso di sette dungeon; gli altri cinque (tempio48, fonderia88, giardini88, archivio88, trono88) non ce l'hanno |
| `DPROP` | arredi per tema del dungeon |
| `DS55` | arredi per tema del dungeon |
| `FL55` | colori dei pavimenti speciali come funzioni |
| `LVR_T` | secondi per tirare la seconda leva |
| `MAL43` | maledizioni a scelta e loro premio |
| `PR55` | arredi 3D dei dungeon come funzioni di disegno |
| `RN55` | nomi delle stanze generate |
| `SHARDS` | ordine dei sei frammenti |
| `TORB` | Torre: piani, potenziamenti, forme, regole e colori |
| `TORC` | Torre: piani, potenziamenti, forme, regole e colori |
| `TORL` | Torre: piani, potenziamenti, forme, regole e colori |
| `TORT` | Torre: piani, potenziamenti, forme, regole e colori |
| `TOR_N` | Torre: piani, potenziamenti, forme, regole e colori |

## `tables/editor.json`

| Tabella | Che cos'è |
|---|---|
| `B62` | alfabeto della compressione delle mappe: serve per leggere i file .voxelia.json e VVMAP |
| `EACT` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `EANIM` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EANIMAL` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EBASE` | editor degli oggetti: basi per tipo |
| `EBASS` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `EBEARD` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EBLD` | edifici, porte, liquidi, cieli, luci e particelle |
| `EBLDI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `EBODY` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `ECHN` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `ECOMP` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `ECOND` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `ECST` | passi dei filmati fatti nell'editor |
| `EDEC` | arredi con categoria, lettera e nome |
| `EDECI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `EDECK` | arredi con categoria, lettera e nome |
| `EDFREE` | campi di testo libero ammessi nei file dei mondi (serve per leggerli) |
| `EDHL` | nomi delle operazioni annullabili |
| `EDICO` | icone a pixel dell'editor e loro colori |
| `EDIL` | modelli degli oggetti dell'editor |
| `EDIP` | icone a pixel dell'editor e loro colori |
| `EDOBJ` | strumenti e oggetti da piazzare |
| `EDOBJI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `EDOPS` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `EDRK` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `EDROLE` | strumenti e oggetti da piazzare |
| `EDRUM` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `EDTI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `EDTOOLS` | strumenti e oggetti da piazzare |
| `EFX` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `EFXN` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `EGEN` | generatori di mappe e zone già pronte |
| `EHAIR` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EHAT` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EINS` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `EITK` | strumenti e oggetti da piazzare |
| `ELIGHT` | edifici, porte, liquidi, cieli, luci e particelle |
| `ELIQ` | edifici, porte, liquidi, cieli, luci e particelle |
| `EMAT` | materiali del terreno |
| `EMATI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `ENOTE` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `EPART` | edifici, porte, liquidi, cieli, luci e particelle |
| `EPOR` | edifici, porte, liquidi, cieli, luci e particelle |
| `EPORI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `EPREF` | generatori di mappe e zone già pronte |
| `EPROP` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EPROPN` | nomi degli arredi speciali |
| `ERES` | nomi dei brani e delle risorse |
| `ESCL` | editor musicale: strumenti, scale, bassi, accompagnamenti, batterie, note |
| `ESKIN` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `ESKY` | edifici, porte, liquidi, cieli, luci e particelle |
| `ESND` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `ESTEP` | effetti, condizioni, azioni, operatori, suoni e passi delle missioni |
| `ETRKN` | nomi dei brani e delle risorse |
| `EWAL` | stili di muro con la loro funzione di disegno |
| `EWALI` | indice ricostruibile dalla tabella con lo stesso nome senza la I finale |
| `EXS` | editor dei personaggi: capelli, barbe, cappelli, accessori, pose, corpi, pelle |
| `EZFI` | generatori di mappe e zone già pronte |
| `EZFO` | generatori di mappe e zone già pronte |
| `EZFR` | generatori di mappe e zone già pronte |
| `EZW` | generatori di mappe e zone già pronte |

## `tables/eldoriano.json`

| Tabella | Che cos'è |
|---|---|
| `ELS` | lingua eldoriana: vocabolario e sillabe di ripiego |
| `ELX` | lingua eldoriana: vocabolario e sillabe di ripiego |

## `tables/filmati.json`

| Tabella | Che cos'è |
|---|---|
| `ABI` | didascalie dei filmati di prima versione |
| `ARRC` | didascalie dei filmati di prima versione |
| `BOARDC` | didascalie dei filmati di prima versione |
| `DCF` | didascalie dei filmati di prima versione |
| `DCI` | didascalie dei filmati di prima versione |
| `ENDC` | didascalie dei filmati di prima versione |
| `ERAC` | colori e punti fissi dei filmati |
| `F9CELL` | 97 pezzi della stanza che si scompone (nati dal seme 'scomponi89') |
| `FACE` | colori e punti fissi dei filmati |
| `FCOL` | colori e punti fissi dei filmati |
| `FILMS` | tutti i filmati: scene, battute, telecamere, attori, effetti |
| `FKEEP` | arredi e scene da non togliere durante i filmati |
| `FLC` | colori e punti fissi dei filmati |
| `FRBOSS` | ricordi dei frammenti e boss di ogni ricordo |
| `FRMEM` | ricordi dei frammenti e boss di ogni ricordo |
| `FSET` | scenografie dei filmati come funzioni |
| `ICAM` | introduzione: scene, colori e telecamere (tolto dal gioco: Vecchio prologo: dalla 8.14 si vede il filmato `prologo`) |
| `IGR` | introduzione: scene, colori e telecamere (tolto dal gioco: Vecchio prologo: dalla 8.14 si vede il filmato `prologo`) |
| `ISC2` | introduzione: scene, colori e telecamere (tolto dal gioco: Vecchio prologo: dalla 8.14 si vede il filmato `prologo`) |
| `RECZ` | colori e punti fissi dei filmati |
| `SOT` | sottosuolo del filmato dell'Occhio: misure e strati |
| `SOTS` | sottosuolo del filmato dell'Occhio: misure e strati |
| `STORMC` | didascalie dei filmati di prima versione |
| `TCF` | arredi e scene da non togliere durante i filmati |
| `TREASC` | didascalie dei filmati di prima versione |
| `TRONO` | colori e punti fissi dei filmati |

## `tables/interfaccia.json`

| Tabella | Che cos'è |
|---|---|
| `ICOS` | icone vettoriali con i loro colori: riferimento per rifarle |
| `INA` | le azioni con nome, tasto e gruppo; `kb` solo tastiera, `pad` solo controller |
| `INAG` | nomi dei gruppi di azioni |
| `ITK` | tipi di entità che si usano con il tasto dell'interazione |
| `SETCAT` | categorie delle impostazioni e che cosa contengono |
| `SETD` | le impostazioni con il valore di partenza |
| `XSV` | campi dell'eroe aggiunti al salvataggio: servono per importare i vecchi eroi |

## `tables/missioni.json`

| Tabella | Che cos'è |
|---|---|
| `MSDG` | riconoscimento delle missioni di altre versioni e dungeon richiesti (MSDG si riempie al primo uso) |
| `MSOLD` | riconoscimento delle missioni di altre versioni e dungeon richiesti (MSDG si riempie al primo uso) |
| `QT` | missioni secondarie: tipo, bersaglio, testi, premi |

## `tables/modelli.json`

| Tabella | Che cos'è |
|---|---|
| `AM718` | modelli voxel di raccolti, animali, armi e cappelli dati da funzioni |
| `ANM` | modelli voxel di raccolti, animali, armi e cappelli dati da funzioni |
| `ARM8` | modelli voxel di raccolti, animali, armi e cappelli dati da funzioni |
| `HT` | modelli voxel di raccolti, animali, armi e cappelli dati da funzioni |
| `RESM` | modelli voxel di raccolti, animali, armi e cappelli dati da funzioni |
| `SFORMA` | modello a pose dell'uomo senza forma |
| `SHK` | navi: misure e colori |
| `WP` | modelli voxel di raccolti, animali, armi e cappelli dati da funzioni |
| `XGIFT` | modelli voxel del Natale |
| `XHATL` | modelli voxel del Natale |
| `XPUPAZZO` | modelli voxel del Natale |
| `XRENNA` | modelli voxel del Natale |
| `XTREE` | modelli voxel del Natale |

## `tables/musica.json`

| Tabella | Che cos'è |
|---|---|
| `BASS` | scale, strumenti, bassi, batterie e accompagnamenti |
| `BMUS` | brano di ogni interno |
| `COMP` | scale, strumenti, bassi, batterie e accompagnamenti |
| `DRUMS` | scale, strumenti, bassi, batterie e accompagnamenti |
| `INS` | scale, strumenti, bassi, batterie e accompagnamenti |
| `MPN` | elenco dei brani nel lettore |
| `SCL` | scale, strumenti, bassi, batterie e accompagnamenti |
| `SGV` | scale, strumenti, bassi, batterie e accompagnamenti |
| `SONG_PART_KEYS` | parti di un brano che si possono scambiare |
| `TRK` | brani: tempo, tonalità, melodia, accompagnamento, forma |
| `XMBASE` | brani natalizi e brano da cui derivano |

## `tables/nemici.json`

| Tabella | Che cos'è |
|---|---|
| `ABS` | Abominio: danni, centro, posizioni, braccia e ventose |
| `ABT` | Abominio: danni, centro, posizioni, braccia e ventose |
| `AB_C` | Abominio: danni, centro, posizioni, braccia e ventose |
| `AB_D` | Abominio: danni, centro, posizioni, braccia e ventose |
| `AF86` | livelli di minaccia: nomi, colori, descrizioni e doti dei nemici |
| `ARMS` | Abominio: danni, centro, posizioni, braccia e ventose |
| `B43` | mosse che i boss aggiungono nella seconda e terza fase (sotto il 66% e il 33% della vita) e quanto si accorcia l'attesa fra una e l'altra; `seen` è solo un promemoria |
| `BAB` | mosse dei boss e loro nomi |
| `BABN` | mosse dei boss e loro nomi |
| `BX` | Abominio: danni, centro, posizioni, braccia e ventose |
| `BY` | Abominio: danni, centro, posizioni, braccia e ventose |
| `E` | tutti i nemici: vita, attacco, esperienza, velocità, modello |
| `IVP86` | invasioni notturne: zone colpite e nemici per livello |
| `IVZ86` | invasioni notturne: zone colpite e nemici per livello |
| `NTZ86` | invasioni notturne: zone colpite e nemici per livello |
| `THC86` | livelli di minaccia: nomi, colori, descrizioni e doti dei nemici |
| `THD86` | livelli di minaccia: nomi, colori, descrizioni e doti dei nemici |
| `THN86` | livelli di minaccia: nomi, colori, descrizioni e doti dei nemici |

## `tables/oggetti.json`

| Tabella | Che cos'è |
|---|---|
| `AR` | oggetti unici dei boss e dell'arena |
| `ARM8F` | armi e armature nuove: nomi e forme |
| `ARM8N` | armi e armature nuove: nomi e forme |
| `BAGS` | zaini: posti e prezzo |
| `MX55C` | armi chimera: forme, nomi, colori e lunghezze |
| `MX55E` | armi chimera: forme, nomi, colori e lunghezze |
| `MX55N` | armi chimera: forme, nomi, colori e lunghezze |
| `MX55T` | armi chimera: forme, nomi, colori e lunghezze |
| `MX55Z` | armi chimera: forme, nomi, colori e lunghezze |
| `RC` | rarità: nomi, colori, moltiplicatori di valore e prezzo |
| `RESN` | risorse: nomi e prezzi |
| `RESP` | risorse: nomi e prezzi |
| `RM` | rarità: nomi, colori, moltiplicatori di valore e prezzo |
| `RMP` | rarità: nomi, colori, moltiplicatori di valore e prezzo |
| `RN` | rarità: nomi, colori, moltiplicatori di valore e prezzo |
| `RNU` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `RS` | nomi degli oggetti per tipo e suffissi di rarità |
| `SETN` | nomi degli oggetti per tipo e suffissi di rarità |
| `SL` | nomi degli oggetti per tipo e suffissi di rarità |
| `SLOTN` | nomi degli oggetti per tipo e suffissi di rarità |
| `SN` | nomi degli oggetti per tipo e suffissi di rarità |
| `UQ` | oggetti unici dei boss e dell'arena |
| `UQA` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQB` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQCAP` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQL1` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQL2` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQL3` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQMAT` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQP1` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQP2` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQP3` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQRP` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQSG` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |
| `UQ_GV` | generatore degli Unici: basi, affissi, limiti, poteri, sillabe e frasi |

## `tables/personaggi.json`

| Tabella | Che cos'è |
|---|---|
| `ANIMN` | personaggi che sono animali |
| `CROWD49` | personaggi tra la folla del finale |
| `DROLE` | nome mostrato per ogni mestiere |
| `HAIRC` | colori di pelle e capelli e degli spettatori del Colosseo |
| `NPCS` | personaggi: nome, ruolo, colori, battute, commercio |
| `NPS` | aspetto e posa dei personaggi in codice compatto |
| `SKN` | colori di pelle e capelli e degli spettatori del Colosseo |
| `SKT` | colori di pelle e capelli e degli spettatori del Colosseo |
| `SPC` | colori di pelle e capelli e degli spettatori del Colosseo |
| `VILL` | nomi dei paesani |

## `tables/segreti.json`

| Tabella | Che cos'è |
|---|---|
| `A502` | libro della Dimensione A502 e suo posto |
| `ALLIB` | libro della Dimensione A502 e suo posto |
| `DIGP` | soglie dello scavo di Aldoria Vecchia |
| `SECC` | segreti: zona, casella, testo e premio |
| `SECD` | segreti: zona, casella, testo e premio |
| `SECL` | modelli degli oggetti segreti |
| `SECN` | segreti: zona, casella, testo e premio |
| `VNOTES` | biglietti di Aldoria Vecchia |

## `tables/storia.json`

| Tabella | Che cos'è |
|---|---|
| `ALCAMP` | Aldoria che cambia: personaggi, battute per fase e storie di Remo |
| `ALDANXY` | Aldoria che cambia: arredi e posti fissi |
| `ALLN` | Aldoria che cambia: personaggi, battute per fase e storie di Remo |
| `ALMANIF` | Aldoria che cambia: arredi e posti fissi |
| `ALMOD` | Aldoria che cambia: arredi e posti fissi |
| `ALNOMI` | Aldoria che cambia: arredi e posti fissi |
| `ALNPC` | Aldoria che cambia: personaggi, battute per fase e storie di Remo |
| `ALORO` | Aldoria che cambia: arredi e posti fissi |
| `ALRIF` | Aldoria che cambia: arredi e posti fissi |
| `ALST` | Aldoria che cambia: personaggi, battute per fase e storie di Remo |
| `ALSTEND` | Aldoria che cambia: arredi e posti fissi |
| `DIL48` | vie della Voce: descrizioni, dilemmi, epiloghi |
| `DLINES` | battute del sogno |
| `EPI48` | vie della Voce: descrizioni, dilemmi, epiloghi |
| `ERA` | modalità Dimensioni: epoche con armi, nemici, testi; ordine (tolto dal gioco: Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4) |
| `ERAK` | modalità Dimensioni: epoche con armi, nemici, testi; ordine (tolto dal gioco: Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4) |
| `KDBARCHE` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDEDI` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDI` | Killer Dragon: indizi, luoghi e testi |
| `KDLOOK` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDP` | Killer Dragon: indizi, luoghi e testi |
| `KDPALM` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDPANNI` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDPL` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDR` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDRP` | Killer Dragon: posti e modelli di Montalbo e della stanza |
| `KDTEO` | Killer Dragon: indizi, luoghi e testi |
| `KDVOCE` | Killer Dragon: indizi, luoghi e testi |
| `LORE` | diario di Malakar |
| `SHT` | testi portanti della storia |
| `STN` | testi portanti della storia |
| `STORY` | testi portanti della storia |
| `STP` | vie della Voce: descrizioni, dilemmi, epiloghi |
| `TRUTHT` | testi portanti della storia |

## `tables/thalassa.json`

| Tabella | Che cos'è |
|---|---|
| `OLS` | passi del viaggio a Thalassa |
| `PERS` | indagine sulla Perla: obiettivi |
| `TAV48` | sei tavolette con testo e luogo |

## `tables/tomorrow.json`

| Tabella | Che cos'è |
|---|---|
| `ACQUA_BORGO` | acqua condivisa: borgo, capienza, consumo |
| `ACQUA_CAP` | acqua condivisa: borgo, capienza, consumo |
| `ACQUA_CONSUMO` | acqua condivisa: borgo, capienza, consumo |
| `ALCAT` | esercito e allevamento: costi e creature |
| `ARMYC` | esercito e allevamento: costi e creature |
| `BLKC` | blocchi da costruzione |
| `BLKI` | blocchi da costruzione |
| `CARDEM` | carovane: merci e richiesta per bioma |
| `CARR` | carovane: merci e richiesta per bioma |
| `CIM` | cimeli dei re: oggetti, storie e poteri |
| `CITDEC` | cittadini: lavoro, tasse, felicità, decori e proteste |
| `CITJ` | cittadini: lavoro, tasse, felicità, decori e proteste |
| `CITMOD` | cittadini: lavoro, tasse, felicità, decori e proteste |
| `CITPS` | cittadini: lavoro, tasse, felicità, decori e proteste |
| `CITTX` | cittadini: lavoro, tasse, felicità, decori e proteste |
| `CRCOL` | stemmi del regno: forme, partizioni, simboli, colori |
| `CRDV` | stemmi del regno: forme, partizioni, simboli, colori |
| `CRSH` | stemmi del regno: forme, partizioni, simboli, colori |
| `CRSHP` | stemmi del regno: forme, partizioni, simboli, colori |
| `CRSY` | stemmi del regno: forme, partizioni, simboli, colori |
| `CRSYP` | stemmi del regno: forme, partizioni, simboli, colori |
| `CSDEP` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `CSMAX` | limiti e prezzi della città e della legna |
| `CSMW` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `CSRP` | limiti e prezzi della città e della legna |
| `FZKP` | fazioni: permessi e ruoli |
| `FZPN` | fazioni: permessi e ruoli |
| `FZRN` | fazioni: permessi e ruoli |
| `HFAV` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `HMOD` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `HMU` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `HMUS` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `HPV` | casa del giocatore: modelli, muri, pavimenti, musiche, arredi, cauzione |
| `LEGX` | limiti e prezzi della città e della legna |
| `MINC` | miniera: minerali, misure, colori, tempi e reperti |
| `MINE0` | miniera: minerali, misure, colori, tempi e reperti |
| `MINN` | miniera: minerali, misure, colori, tempi e reperti |
| `MINR` | miniera: minerali, misure, colori, tempi e reperti |
| `MINREL` | miniera: minerali, misure, colori, tempi e reperti |
| `MINTM` | miniera: minerali, misure, colori, tempi e reperti |
| `OWB1` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWB2` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWCIV` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWCR` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWDG` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWEN` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWF` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWFK` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWMOD` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWMY` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWNM` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWOUT` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWPLACE` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWREL1` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWREL2` | nomi dei reperti da scavare: seconda parte (OWREL1 è la prima) |
| `OWRES` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWRT` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWSN` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWTR` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWTRK` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWTRO` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `OWW` | contratti: fazioni, nomi, tratti, nemici, luoghi, frasi e modificatori |
| `PLG` | pianta ordinata del borgo: passo delle strade e precedenza |
| `PLPRI` | pianta ordinata del borgo: passo delle strade e precedenza |
| `SEDC` | editor del borgo: costi, arredi, elenchi di edifici |
| `SEDD` | editor del borgo: costi, arredi, elenchi di edifici |
| `SEDDN` | editor del borgo: costi, arredi, elenchi di edifici |
| `SEDFO` | editor del borgo: costi, arredi, elenchi di edifici |
| `SEDK` | editor del borgo: costi, arredi, elenchi di edifici |
| `SEDKN` | editor del borgo: costi, arredi, elenchi di edifici |
| `SEDND` | editor del borgo: costi, arredi, elenchi di edifici |
| `SETBA` | editor del borgo: costi, arredi, elenchi di edifici |
| `SETBC` | edifici del borgo: costi in materiali, colori, cibo, simboli |
| `SETCO` | edifici del borgo: costi in materiali, colori, cibo, simboli |
| `SETFD` | edifici del borgo: costi in materiali, colori, cibo, simboli |
| `SETMAT` | edifici del borgo: costi in materiali, colori, cibo, simboli |
| `SETMI` | edifici del borgo: costi in materiali, colori, cibo, simboli |
| `SSN` | stagioni e tempo atmosferico: effetti e probabilità |
| `TWAB` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWBN` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWBP` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWBT` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWBT2` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWCR` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `TWDIR` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWEP` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWFC` | simboli e nomi nella mappa di Tomorrow |
| `TWFC0` | colori dei terreni nel filmato di Tomorrow |
| `TWFCR` | stemmi del regno: forme, partizioni, simboli, colori |
| `TWFK` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWGD` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `TWIK` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `TWLR` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `TWLW` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `TWMC` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWNM` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWNM0` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWP1` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWP2` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWP3` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWR` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWRAR` | simboli e nomi nella mappa di Tomorrow |
| `TWRES` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWRESP` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `TWROLE` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWSB` | edifici del borgo: livelli, costi in oro e legna, decori, stili |
| `TWSD` | edifici del borgo: livelli, costi in oro e legna, decori, stili |
| `TWSI` | simboli e nomi nella mappa di Tomorrow |
| `TWSTH` | edifici del borgo: livelli, costi in oro e legna, decori, stili |
| `TWTP` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWV1` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWV2` | regioni: misura, biomi, nomi, nemici, boss, risorse, mestieri |
| `TWVEN` | borghi: insegne, raggio di riposo, ritorno dei nemici, colori, giardini, venditori |
| `WXT` | stagioni e tempo atmosferico: effetti e probabilità |
| `WXTAB` | stagioni e tempo atmosferico: effetti e probabilità |

## `tables/varie.json`

| Tabella | Che cos'è |
|---|---|
| `ENR` | traduzione inglese (non c'è un dominio «lingua») (tolto dal gioco: Vecchia traduzione: la usa solo una versione di trText poi sostituita) |
| `FRASI43` | frasi casuali del menu |
| `HX` | file dell'eroe da esportare: nomi e versione (serve per importare i vecchi eroi) |
| `L88` | traduzione inglese (non c'è un dominio «lingua») |
| `LDSD` | disegni animati delle schermate di caricamento |
| `LDSK` | testi e consigli delle schermate di caricamento |
| `TOURS` | visita guidata del regno nel menu |
| `XGC` | Natale: zone con neve, colori delle luci, personaggi senza cappello, oggetti |
| `XLC` | Natale: zone con neve, colori delle luci, personaggi senza cappello, oggetti |
| `XMPROPS` | Natale: zone con neve, colori delle luci, personaggi senza cappello, oggetti |
| `XNOHAT` | Natale: zone con neve, colori delle luci, personaggi senza cappello, oggetti |
| `XSNOWZ` | Natale: zone con neve, colori delle luci, personaggi senza cappello, oggetti |

## `tables/voxeliaverse.json`

| Tabella | Che cos'è |
|---|---|
| `VVCHI` | testi del Senzaforma e delle realtà |
| `VVFILM` | isole, ponti e filmati della guerra delle realtà |
| `VVFIN` | testi del Senzaforma e delle realtà |
| `VVGEN` | testi del Senzaforma e delle realtà |
| `VVGUERRA` | testi del Senzaforma e delle realtà |
| `VVISOLE` | isole, ponti e filmati della guerra delle realtà |
| `VVMAP` | mappe delle quattro realtà, compresse |
| `VVMURO` | testi del Senzaforma e delle realtà |
| `VVOLDNPC` | passi delle quattro storie e posti dei personaggi |
| `VVOLTRE` | testi del Senzaforma e delle realtà |
| `VVPONTI` | isole, ponti e filmati della guerra delle realtà |
| `VVPORTE` | porte, posti e ordine della Riva |
| `VVPOS` | porte, posti e ordine della Riva |
| `VVPOSTO` | passi delle quattro storie e posti dei personaggi |
| `VVR` | porte, posti e ordine della Riva |
| `VVRM` | mappe delle quattro realtà, compresse |
| `VVS` | passi delle quattro storie e posti dei personaggi |
| `VVSF` | testi del Senzaforma e delle realtà |
| `VVSFN` | testi del Senzaforma e delle realtà |
| `VVTETTI` | colori e tetti delle realtà |
| `VVTINTA` | colori e tetti delle realtà |

## `tables/zone.json`

| Tabella | Che cos'è |
|---|---|
| `ARC` | ellisse del Colosseo |
| `BFL` | colori dei terreni, dei fiori e dei muri dei biomi |
| `BIO` | biomi scritti a mano: bordo, sentieri, costruzione e riempimento |
| `BIOK` | biomi scritti a mano: bordo, sentieri, costruzione e riempimento |
| `BMW` | colori dei terreni, dei fiori e dei muri dei biomi |
| `BPC` | biomi scritti a mano: bordo, sentieri, costruzione e riempimento |
| `BST` | costruzioni dei biomi: baita, tenda, casa ghiacciata |
| `CDK` | colori di pavimento e pareti di una famiglia di stanze |
| `CRM` | colori di pavimento e pareti di una famiglia di stanze |
| `CRMC` | colori di pavimento e pareti di una famiglia di stanze |
| `DARKZ` | zone con ciclo di notte, buie o da non segnare come casa |
| `DAYM` | durata del giorno di gioco in secondi (1440) |
| `DN` | carattere che marca una casella decorata da un bioma |
| `DUP52` | arredi con una resa diversa negli interni |
| `FLW` | colori dei terreni, dei fiori e dei muri dei biomi |
| `GSTY` | stili dei cancelli e degli archi con ornamenti |
| `HOMEZ` | zone con ciclo di notte, buie o da non segnare come casa |
| `IN` | interni: nome, colori, pianta e personaggi |
| `IN5` | interni: nome, colori, pianta e personaggi |
| `IN6` | interni: nome, colori, pianta e personaggi |
| `IN7` | interni: nome, colori, pianta e personaggi |
| `INB` | interni: nome, colori, pianta e personaggi |
| `INM` | interni: nome, colori, pianta e personaggi |
| `INSF` | lettere a blocchi delle insegne sugli edifici |
| `LAY` | piante degli interni in caratteri |
| `LNP` | posizioni dei personaggi negli interni |
| `MAPSUB` | zona madre degli interni per la mappa |
| `MNAME` | nomi dei gruppi di zone |
| `MNODE` | posizione delle zone nella mappa del mondo |
| `MSTALL` | bancarelle del mercato: merci, posti e venditori |
| `MVEND` | bancarelle del mercato: merci, posti e venditori |
| `NIGHTZ` | zone con ciclo di notte, buie o da non segnare come casa |
| `PTC` | colori e particelle dei temi |
| `PYH` | seme e misure della generazione di una zona |
| `ROOMS` | interni: nome, colori, pianta e personaggi |
| `ROOMT` | piante degli interni in caratteri |
| `SKD` | i tre colori del crepuscolo, dall'alto in basso: il cielo di ogni zona (SKY) ci si mescola secondo l'ora |
| `SKY` | colori e particelle dei temi |
| `STALLG` | bancarelle del mercato: merci, posti e venditori |
| `TH` | colori e particelle dei temi |
| `TOWNL` | cartelli e luoghi di Aldoria con le coordinate |
| `TPL` | piante degli interni in caratteri |
| `VV_SEED` | seme e misure della generazione di una zona |
| `WELL` | posizione del pozzo di Aldoria Vecchia |
| `ZB` | descrizioni delle zone nella mappa del mondo |

## `world/zones/*.json, campo definition`

| Tabella | Che cos'è |
|---|---|
| `Z` | tutte le zone: nome, livello, misura, colori, musica, nemici e generatore (il risultato si esporta caricando la zona) |
