# Decisioni

Una riga per decisione, con il motivo. Le più recenti in fondo.

## Tappa 0 · Fondamenta
- **Corridore di prove nostro** (`tests/support/`), senza addon: 150 righe bastano, e ascolta gli errori del motore, così una prova che «passa» stampando errori non passa.
- **Un solo comando** (`tools/prova.mjs`) per importazione, prove GDScript, prove degli strumenti, avvio del gioco e apertura di una copia pulita: le parti indipendenti girano insieme.
- **Avvisi che diventano errori**: `untyped_declaration`, `unsafe_method_access`, `unsafe_property_access` (e `inference_on_variant`, che lo è già di base).
- **Cartella utente propria** (`%APPDATA%/Voxelia`): decisa subito, perché cambiarla dopo farebbe perdere i salvataggi.
- **Interfacce disegnate su 1920×1080** con stretch `canvas_items` ed `expand`: a 1280×720 una scritta da 20 diventa 13 pixel, ancora leggibile, e sul 4K i font restano nitidi.
- **Font come risorse `.res`** generate da `tools/importa_font.gd`: un font da importare farebbe fallire il tema alla prima apertura di una copia pulita.
- **La dimensione del testo** cambia il tema (`ThemeScaler`), non la scala della finestra: ingrandisce le scritte e lascia in pace il resto.
- **Lingua di riserva: italiano** nel motore, ma **inglese predefinito** nelle impostazioni: con la riserva in inglese, un giocatore italiano vedrebbe in inglese le frasi che non hanno bisogno di traduzione.
- **Tasti per posizione** (`physical_keycode`): WASD resta al suo posto anche su una tastiera francese.
- **Schivata e corsa sullo stesso comando**, come nell'originale: premuto schiva, tenuto corre.
- **Controller: R3 blocca il bersaglio.** Nell'originale il blocco non aveva un pulsante e R3 cambiava vista; il cambio di vista passa nella ruota delle azioni (croce giù).
- **Direct3D 12 su Windows**, come nei progetti nuovi di Godot 4.8.
- **Il plugin Godot AI sta nel repository**: `project.godot` ne registra l'autoload, e senza la cartella una copia pulita si aprirebbe con un errore.
- **Foto con la finestra fuori dallo schermo**: Godot disegna lo stesso e chi lavora al PC non viene disturbato.

## Tappa 1 · Dati
- **Si estrae dal gioco in esecuzione**, non dai sorgenti: molte tabelle vengono corrette all'avvio e da file successivi, e il valore giusto è quello che il giocatore vede.
- **Data ferma (15 giugno 2026, ore 10), caso con seme fisso, niente Natale**: l'estrazione lanciata due volte dà gli stessi file, quindi una differenza è sempre un cambiamento vero.
- **I JSON di `data/` li legge il gioco**: niente `.gdignore`, altrimenti nel gioco esportato non ci sarebbero né zone né tabelle. Fuori dal pacchetto solo `data/models` e i rapporti.
- **I contenuti scritti dentro le funzioni non spariscono**: il campo resta con un segno (`$code`) e una riga nel rapporto. Se manca la spiegazione l'estrazione si ferma.
- **Dungeon: algoritmo portato identico**, compreso l'ordine dei numeri casuali. Così lo stesso seme dà la stessa mappa dell'originale e le stanze a codice restano condivisibili. Una prova confronta 36 piani casella per casella e altri 180 con un'impronta.
- **La generazione usa numeri a 64 bit**, mai `Vector2`: i 32 bit di `Vector2` bastano a cambiare un piano.
- **Il generatore di riserva dell'originale non è stato portato**: in 8.640 piani provati non è mai entrato in funzione.
- **I piani dei dungeon non cambiano più quando si torna indietro**: nell'originale falò e arredi dipendevano dalla scala da cui si arriva; qui vale sempre l'arrivo dall'alto.
- **Le chiavi delle traduzioni dell'originale sono le frasi italiane** (`i18n/game.en.po`), quelle nuove hanno un nome: ricopiare 14.835 chiavi inventate non aggiungerebbe niente.
- **La forza dei nemici parte da `lv0`**, il livello della zona: `lv` nei dati è già alzato dal gioco per un eroe di livello 1. La catena completa è in `data/RAPPORTO.md`.
- **Il rapporto distingue** ciò che è già un dato, ciò di cui c'è un momento solo (scene che si muovono) e ciò che è stato tolto dal gioco: senza, si sarebbe rifatta la modalità Dimensioni, tolta nella 8.4.
- **Le funzioni che cambiano i numeri si elencano da sole** (`tools/estrai/regole.mjs`): 241, e a ogni tappa si controlla che le sue siano state guardate.
- **Il lanciatore salta le cartelle di `tests/` con `.gdignore`**: contengono dati di confronto, non prove.

## Tappa 2 · Direzione artistica
### Modelli e mondo
- **I modelli si scolpiscono in Node e si cuociono in mesh** (`tools/voxel/`): sono testo, si rifanno in pochi secondi e si provano senza motore. Nel gioco arrivano come risorse `VoxelModel`.
- **Le mesh cotte (39 MB) non stanno nel repository**: dopo averlo scaricato si lancia `node godot/tools/prepara.mjs`.
- **Un voxel appartiene a un solo pezzo**, vince l'ultimo messo: così due facce sullo stesso piano e pezzi che si attraversano non possono esistere, invece di doverli cercare.
- **Personaggi e oggetti partono dai blocchi dell'originale** e ricevono materia, bordi e particolari: la sagoma resta riconoscibile. Edifici, natura e terreno sono rifatti da zero.
- **Gli edifici sono più alti dell'originale**: visti da una camera più bassa sembravano capanne. Le piante non cambiano.
- **Terreni con doppia griglia**: le tessere guardano i quattro angoli della casella, così sentieri ed erba hanno bordi curvi senza centinaia di varianti.
- **Il taglio della roccia è un materiale a parte** (19): ogni direzione, e domani ogni regione, decide che cosa si vede nella sezione.
- **Le colonne che l'originale mette nei dungeon ma non disegna si mostrano** (l'autore ha lasciato decidere): bloccano già il passo, quindi i percorsi restano quelli e il giocatore capisce perché si ferma. Lo stesso per le isole sospese.
### Renderer
- **Nel renderer leggero i colori sono già in sRGB**: gli shader chiedono `OUTPUT_IS_SRGB` prima di convertirli. Senza, tutto era scuro e troppo contrastato.
- **Nel renderer leggero le luci con ombra si sommano in sRGB**: `ArtDirection.lit()` abbassa quelle del mondo, e fuochi e lanterne lì non fanno ombra.
  Le piccole scene delle interfacce lì sono senza ombre: con un legno chiaro nessuna intensità andava bene.
- **24 luci per oggetto** nel renderer leggero invece di 8: con 8 i pavimenti mostravano chiazze dai bordi netti.
### Interfacce
- **Che cosa fa l'interfaccia sta in `ArtInterface` e `scripts/ui/`, com'è fatta sta in `WorkshopInterface`**: filtro, ordine, confronto e comandi si provano senza guardare la materia.
- **Zaino e confronto si provano su un eroe fatto dal gioco originale** (`world/sample_hero.json`): i numeri che si vedono sono i suoi.
- **Gli oggetti nello zaino sono i modelli veri**, fotografati da `ItemStudio`: niente icone da ridisegnare quando cambia un modello.
- **Pittogrammi 16×16 nostri** al posto delle emoji, e i tasti disegnati per il dispositivo in uso.
- **Le misure si disegnano su 1920×1080 e si attaccano a un punto della finestra** (`ArtInterface.pin`): con 21:9 o 16:10 i pezzi seguono il loro bordo
  senza una seconda disposizione. Banco, telo e fregio si allungano fino in fondo.
- **La telecamera tiene l'altezza del 16:9**: una finestra più larga mostra più mondo ai lati, invece di tagliare i piedi all'eroe.
- **I bottoni che cambiano la scheda non si ricreano**, cambiano scritta: prima «Equipaggia» spariva mentre lo si premeva e il controller restava
  senza focus.
- **Dentro lo zaino la croce del controller serve solo a muoversi**: si chiude con B o Esc. Prima, arrivati al bordo sinistro, si chiudeva da solo.
- **Le interfacce si provano con tasti e clic veri** (`tests/scenes/gallery_test.gd`): chiamando le funzioni a mano questi difetti non si vedevano.
- **Il mouse conta come «in uso» solo se si sposta di 2 pixel**: Godot manda movimenti nulli, e i simboli del controller sparivano da soli.
- **La rarità Arena ha due spade incrociate**: lo scudetto di prima sembrava un cuore.
- **L'HUD è un piccolo mondo 3D** con camera senza prospettiva; le scritte restano sempre a piena risoluzione.
- **Le foto della direzione stanno in `docs/arte/`** in formato leggero; quelle delle due scartate restano nel commit `339eb76`.
- **Scelta la Bottega**, su delega dell'autore («Decidi tu»). Della Vetrata resta la luce per i filmati e il Cuore della Corona; l'Arazzo per la mappa del mondo no: un secondo linguaggio con i suoi font per una schermata sola.

## Tappa 3 · Fetta verticale
### Corpi e gesti
- **I gesti sono dati** (`FigureMotions`): poche pose chiave su un tempo in battute, dove 1 è l'impatto. La durata la decidono le regole del combattimento, così il disegno non può
  arrivare prima o dopo il danno.
- **Il passo segue la strada fatta**, non un orologio: i piedi non scivolano a nessuna velocità. Una prova lo misura.
- **Quello che si impugna è una parte del modello** (`wp`, `wl`) con il perno nella mano: fusa col braccio, un'arma alzata puntava all'indietro.
- **Niente scheletro né AnimationPlayer**: sei parti rigide non hanno bisogno di pelle, e lo stesso gesto va bene per un goblin e per il loro re.
- **Le animazioni si guardano su un foglio di pose** (`foto.mjs pose --gesto=…`): sei battute una accanto all'altra.
### Foresta di Elmwood
- **Chiome e rocce stanno su una griglia grossa** (`Clumps`, celle da 3–5 voxel) e la grana da 5 cm la disegna lo shader: un albero passa da 15.000 facce a meno di 1.800.
  La sagoma è la stessa, e un tetto alle facce è una prova automatica.
- **L'erba cambia tinta casella per casella** con una piccola mappa di colori sfumata: muschio, fiori e riva si leggono senza nuove mattonelle.
- **Un costruttore per tipo di zona** (`TownBuilder`, `ForestBuilder`) sopra una base comune: la zona dice quale vuole, chi la chiede non lo sa.
- **Le zampe davanti del lupo si chiamano come le braccia**: il passo dei bipedi diventa un trotto senza scrivere altri gesti.
- **Nel fitto del bosco, dove non si arriva, gli alberi sono diradati**: da fuori si vede una massa uguale e si disegna la metà.
- **Ogni casella che ferma il passo ha sopra qualcosa che si vede**: lo controlla una prova su tutta la mappa.
### Regole
- **Le regole dell'originale stanno in `docs/regole/`**, misurate sul gioco in esecuzione; i loro casi diventano prove in `tests/data/`.
### Combattimento
- **La battaglia è logica pura a passo fisso di 1/60** (`Battle`) e racconta quello che succede con eventi: chi disegna e chi suona ascolta soltanto.
- **Quando un colpo ferma il tempo si usa `Engine.time_scale`**; camera, numeri e scosse contano il tempo vero, altrimenti si fermerebbero anche loro.
- **Con lo zaino aperto il gioco si ferma.** Nell'originale l'orologio andava avanti.
- **Impatto tardivo di 12 armi recenti lasciato com'è**: nell'originale non seguono la regola delle altre (`max(0,26; h·0,62)`). Sembra una svista; decide l'autore.
- **I nemici si tengono a distanza fra loro** con una spinta leggera: nell'originale finivano uno dentro l'altro.
- **Chi è a tiro si gira verso l'eroe anche mentre aspetta**, ma non quando ha già cominciato a caricare il colpo.
- **La carica del boss è annunciata** da una corsia rossa e non parte mai a metà di un altro colpo.
- **Chi tira da lontano non ha il cerchio rosso, ma tende l'arco 0,45 s prima**: l'avviso è nel corpo.
- **Colpire Grugnak dopo che si è arreso non dà niente**, e si muore una volta sola.
- **Chi combatte ha un materiale a parte**: può lampeggiare senza cambiare il mondo. Il lampo schiarisce ma non cancella la figura.
- **Il cerchio rosso sta sotto i corpi e sopra l'erba bassa**, spostando solo la profondità: disegnato sopra a tutto tingeva i personaggi.
- **Chiome e muri davanti all'eroe si aprono con un foro a voxel interi**, e le ombre restano: il bosco è ancora lì.
- **Il lupo è disegnato mezzo metro indietro** rispetto al suo cerchio nelle regole: è lungo, e il muso entrava nell'eroe. Ha i suoi gesti per dolore e morte.
- **La stessa parola non si ripete entro 0,7 s** (due parate insieme sono una parata).
- **Nella visuale da dietro il mouse è catturato** e gira lo sguardo; nel diorama mira.
### Una visita: premi, bauli, leve, resa
- Outing è una visita sola: per cambiare zona se ne crea un'altra e si passa la stessa Memory, così non resta stato vecchio in giro.
- Chi nasce entro 6 passi dall'arrivo in un dungeon passa nel posto più vicino da cui non vede l'eroe: l'originale misurava dal centro della stanza e lasciava uno sciamano accanto alla scala. Nessun nemico viene tolto.
- In Foresta i nemici non nascono sopra le altre cose né entro 6 passi da dove compare l'eroe: nell'originale poteva succedere uscendo dalla Tana.
- La terra smossa non dipende dai nemici sparsi a caso e una buca scavata tiene il suo posto: così i punti restano fermi tutto il giorno.
- La terra smossa segue il giorno vero, come nell'originale; data e ora si passano da fuori per poterle provare.
- Le grate aperte valgono per la sessione e per quella corsa, non si salvano: come nell'originale.
- Un oggetto che cadrebbe in un muro passa nella casella libera accanto: altrimenti nessuno potrebbe raccoglierlo.
- Il boss arreso diventa una cosa con cui parlare: chi chiude la domanda senza rispondere può riaprirla.
- L'uscita dopo il boss chiede sempre conferma e si apre ad almeno 3 caselle, fuori dal bottino: un tasto premuto per sbaglio non fa perdere il frammento.
- La caduta si racconta una volta con l'oro che costerà; oro e vita cambiano solo con wake(), così la scena può finire prima.
- L'elemento di un'arma sta nel suo campo e non come emoji nel nome: le interfacce non usano emoji.
- Le frasi su uscita e terra smossa sono riscritte con chiavi nuove: quelle dell'originale contenevano un'emoji o un tasto scritto a mano.
- Le maledizioni stanno in curse.gd, con numeri presi dalla tabella MAL43: servono sia ai premi sia al pannello d'ingresso.
### Aldoria viva: orologio, abitanti, negozi
- Le caselle si prenotano: chi cammina occupa quella dove mette il piede, così due abitanti non si sovrappongono mai (nell'originale si attraversavano).
- Al massimo una ricerca di strada per passo: nessun fotogramma ne paga dieci insieme al cambio di turno.
- Gli abitanti a passeggio non si fermano davanti a porte e cancelli, sui posti degli altri, sugli arredi o sull'eroe: non devono dare intralcio.
- La ronda esce e rientra dalla Caserma invece di comparire in piazza: nessuno appare o sparisce in mezzo alla strada.
- Chi non ha una porta raggiungibile resta fuori anche di notte: meglio che sparire per strada.
- Chi sta parlando finisce il discorso prima di rientrare: l'originale chiudeva il dialogo in faccia al giocatore.
- I cancelli si aprono con la stessa velocità a ogni frequenza di fotogrammi: nell'originale dipendeva dal passo.
- Il raggio per usare una cosa è 1,7 meno un centomillesimo: i Vector2 a 32 bit facevano passare la distanza di 1,70 esatta, che nell'originale non basta.
- La Callable gear riceve anche i dadi: la vetrina di un giorno deve rinascere uguale dal suo seme.
- I prezzi stanno in Market, separati da Shop: li usano anche fabbro e motel.
- I pezzi in vetrina restano quelli del livello che si aveva al primo sguardo, e il livello si salva: ricaricando la partita la merce non cambia.
- Se passa la mezzanotte col negozio aperto la vecchia offerta viene rifiutata con un avviso: nell'originale si comprava il pezzo nuovo nello stesso posto.
- I pezzi dei set di Borin non sono mai chimere: nome e sagoma devono dire la stessa cosa.
- I venduti usano le sigle dell'originale (st#giorno#ugo0): un solo elenco va bene per tutti i mercanti e per il salvataggio.
- Il numero della stanza del motel dipende solo dal nome dell'eroe: l'originale ci aggiungeva l'identificativo di rete, che da soli è vuoto.
- I segni della mappa sono dati divisi in quattro gruppi: i passaggi si rifanno di rado, chi si muove più spesso.
- ZoneData.Entity tiene la voce grezza dei dati in source: ogni sistema ci legge i campi suoi senza allungare ZoneData.

### Menu, impostazioni, qualità
- **Il menu è il banco della Bottega**: la Corona gira su un piatto, il titolo è in cubetti e il foglio è legato alla gemma con il filo rosso dello zaino. Così il menu e il gioco sono lo stesso posto.
- **Le gemme non ancora pronte lo dicono** («arriva con una prossima tappa») invece di aprire una pagina vuota.
- **Impostazioni e comandi sono fogli** (`MenuPage`) che userà anche la pausa. Ogni riga prende il focus intera: su e giù cambiano riga, sinistra e destra il valore, uguale con tastiera e controller.
- **Tre livelli di qualità** (`QualityLevel`): cambiano risoluzione del 3D, ombre, SSAO, SSIL e sfocatura; materia e colori restano. Al primo avvio una scheda integrata parte da «Bassa», le altre da «Alta».
- **Il filtro per i daltonici** sta sopra a tutto (livello 120) e sposta le tinte che si confondono, interfaccia compresa. Le informazioni importanti hanno comunque anche una forma.
- **Il sole del menu ha il bordo dell'ombra netto** (`light_angular_distance = 0`): da vicino la penombra larga si sgranava in puntini.
- **Mai una costante `Dictionary[..., PackedStringArray]` con liste scritte dentro**: in Godot 4.8 chiude il motore (segnale 11). Si usano frasi da dividere con `split("/")`.
- **Un'entità di zona ha un solo dizionario di dati, `Entity.data`**: due agenti lo avevano chiamato in due modi.
- *Provvisorio*: i tasti non si cambiano ancora; il touch non ha una pagina.

### Storia, missioni, salvataggi
- **Salvare**: file nuovo, rilettura, poi scambio con copia di riserva e impronta SHA-256. Un computer spento a metà non fa perdere la partita.
- **Mai sopra il salvataggio di un gioco più nuovo** (`ERR_ALREADY_EXISTS`): altrimenti il salvataggio automatico lo distruggerebbe in silenzio.
- **I testi viaggiano come `Phrase`** (chiave più parti) e si traducono quando si leggono: cambiando lingua cambia anche quello che è già a schermo.
- **`Conversation` fa storia, domande e missioni; i mestieri li chiede fuori** (`service_wanted`): negozi e cure sono di altri.
- **Un solo orologio**: l'ora sta sulla scheda dell'eroe (`HeroSheet.clock_minutes`), `WorldClock` la legge e la scrive.
- **Stanza, baule, notti dormite, scavi stanno nella partita** (`Journey`): locanda e zone ci lavorano sopra, ma si salva in un posto solo.
- **Gli oggetti si scrivono solo con `GearRecord`**, per il remake e per il file dell'originale (chimere comprese, `mx55`).
- **Un eroe importato si ripulisce sempre**, anche con il codice di controllo giusto: quel codice lo può calcolare chiunque.
- **I campi dell'originale che il remake non usa restano in `Journey.carried`**, con un limite di grandezza: si riesporta senza perdere niente.
- **Nel file dell'originale non passano** stamina, secondi giocati, bauli delle case e oggetti a terra (questi due durano dieci minuti).
- *Provvisorio*: premio finale del Re, settimo cuore, Serraglio, Ryan e gli eroi di Tomorrow arrivano con le loro tappe.

### Interni di Aldoria
- **Case di bambola**: muri alti a nord e a ovest, bassi a sud e a est, perché la camera guarda da lì (28°).
- **Il guscio di ogni stanza è un modello solo e gli arredi si posano dai codici dell'originale**: pianta e collisioni restano quelle dei dati. Caselle vicine con lo stesso codice diventano un mobile solo.
- **Fra casella e muro ci sono 4 voxel riservati** a zoccoli, tende e mensole; ci entrano solo i pezzi murati, e lì il muro fa posto. Così nessun arredo si attraversa.
- **Lo stesso zerbino davanti a ogni passaggio**, tranne quelli nascosti: una porta si riconosce anche nel muro basso.
- **Chi abita una stanza non si gira più di 42° dalla camera**: oltre, la faccia non si vede.
- **Le gemme di re e ciambellano non brillano più** come nei dati: il bagliore è di magia e fuoco.
- **Orsino ha un bastone di corte e un collare** che nell'originale non ci sono: senza, non si capiva che è il ciambellano.
- *Provvisorio*: la luce delle stanze non segue l'ora; velocità misurata solo nella sala del trono.

### L'eroe vestito
- **`HeroFigure` segue lo zaino da solo**: ogni pezzo è uno strato con la sua mesh. Cambiare vestito non crea nodi e non tocca le regole.
- **I colori (pelle, capelli, tunica, rarità) sono tinte per istanza** nello shader, scelte dai tre bit alti della materia: un materiale solo per tutto il mondo e niente modelli doppi.
- **Una tinta troppo chiara va verso il bianco**, non verso un altro colore.
- **Pugno, lama, scudo e vesti non attraversano il corpo**: lo calcola `HeroFigure` a ogni fotogramma (spalla in avanti, polso guidato, falde scostate), così vale per ogni gesto con ogni arma. Le gambe seguono l'85% del busto.
- **Con lo zaino sulla schiena si cade in avanti.**
- **I corpi usano il materiale dei corpi, vestiti compresi**: il foro che apre muri e chiome davanti all'eroe non deve bucarlo.
- **La scia di un colpo nasce dalla lama vera** (`weapon_line`): un pugnale lascia un segno corto, una lancia lungo.
- **Le armi dei capi si riconoscono dal nome** (`GearItem.shape`), nello zaino e in mano.
- *Provvisorio*: in ginocchio l'arma passa dietro la schiena; nella capriola alabarda, falcione e katana sfiorano il pavimento.

### Musica e suoni (campione)
- Campioni solo CC0 (VSCO 2 CE, VCSL e otto raccolte di OpenGameArt): uso commerciale senza obblighi; gli autori sono citati lo stesso in audio/LICENZE.md.
- I campioni grezzi (circa 740 MB) restano in godot/uscite/campioni, fuori dal repository; nel repository vanno elenco, impronte sha256, spartiti e OGG finiti (14 MB).
- OGG scritti con wasm-media-encoders 0.7.0 (MIT): su questo PC ffmpeg non c'è, e così basta npm ci.
- Brani calcolati su un anello: la coda del riverbero della fine è già sommata all'inizio, quindi il giro si chiude senza vuoto.
- Un solo limitatore per tutti gli strati di un brano, calcolato sullo stato più forte: nessuna combinazione supera il limite e gli strati restano uguali in ogni stato.
- I cambi di strato aspettano l'inizio della battuta e durano una battuta: la musica non si taglia mai.
- Volumi voluti: -16 LUFS per menu, Aldoria di giorno e Grugnak in fase 2; un decibel sotto per notte e fase 1, mezzo sopra per la fase 3, così l'intensità cresce.
- avviso_nemico, schivata_perfetta e colpo_perfetto tengono l'altezza ferma e stanno in zone lontane dello spettro (circa 300, 2400 e 4900 Hz), perché si possano distinguere a occhi chiusi.
- Il colpo cambia col materiale del nemico (carne, legno e ossa, metallo): nell'originale era uguale su tutti.
- Nel confronto i volumi sono pareggiati: l'originale registrato è oltre 21 dB più piano e vincerebbe sempre il più forte.
- La musica originale non ha strati: con «Musica: originale» resta uguale fra giorno e notte e fra le fasi.
- Chi spara con armi da fuoco resta muto finché non c'è il suo suono: una freccia al posto di uno sparo sarebbe sbagliata.
- Accanto alle note del canto trovate c'è il controllo con le note sbagliate di un semitono, perché si veda quanto vale quella misura.
- *Provvisorio*: tre brani e venti suoni da far giudicare all'autore; il resto si rifà dopo il suo giudizio.

### Avvisi, mappa, pausa, missioni e diario
- La minimappa gira con la telecamera (nell'originale è fissa e mostra tutta la zona): «su» è sempre dove porta la levetta; il nord è segnato da una lettera, come sulla bussola.
- La minimappa sta nell'angolo in alto a destra e la bussola resta a sinistra: così l'angolo dell'obiettivo non si affolla.
- La minimappa si ridisegna un fotogramma sì e uno no, come nell'originale: a occhio non si nota e costa la metà.
- Nessuna nebbia da esplorare, dungeon compresi: l'originale mostra subito tutto (mondo.md §13).
- Sulla mappa grande il nord è sempre in alto; i nomi delle uscite stanno fuori dalla zona, sul legno, per non coprire case e persone.
- Le uscite sul bordo hanno la freccia verso l'esterno: si capisce da che parte si va senza leggere.
- Ogni segno della mappa ha una forma sua oltre al colore: si distingue anche senza vedere bene i colori.
- Chi ha una missione resta visibile sul bordo della minimappa anche da lontano: è quello che si cerca più spesso.
- L'abbandono di una missione chiede conferma sul cartellino stesso, con il focus su «Tienila»: due Invio per sbaglio non buttano via niente.
- I passi futuri della storia e le pagine mancanti si vedono come posti vuoti, senza titolo: si capisce quanto manca senza anticipare niente.
- La Corona del diario è un modello in sei spicchi: quelli mancanti sono sagome di legno grezzo al loro posto.
- Il cartellino dell'obiettivo cresce solo in altezza, e con le scritte grandi l'insegna scende sotto: prima si coprivano.
- Con una finestra aperta l'HUD sparisce e le insegne aspettano: a pezzi dietro i fogli sarebbe solo confusione.
- Un avviso ripetuto si conta («×3») e un conto che avanza («3/8») aggiorna il suo cartellino, invece di impilarne altri.
- *Provvisorio*: manca la mappa del regno; il diario dal controller si apre solo dalla pausa; touch non provato.

### Dialoghi e botteghe
- Botteghe, forgia e baule sono la stessa finestra (`StallWindow`): un banco 3D a destra, il negoziante e il mondo a sinistra, così si impara una volta sola.
- Borin ha due scelte separate, «Guarda la merce» e «Potenzia il tuo equipaggiamento», perché nell'originale stavano in un pannello solo troppo lungo.
- Le otto forge di Borin diventano due (rara, epica) e il pezzo si sceglie dopo, perché le quattro di una rarità costano uguale.
- Dopo aver comprato un pezzo il focus va su «Equipaggia», perché scendendo con le frecce si passerebbe su altra merce e la scheda cambierebbe.
- Vendere tutto lo zaino chiede conferma e parte dalla risposta prudente, perché quello che si vende non si ricompra.
- Col mouse un clic guarda e due comprano; da tastiera e controller si compra premendo, perché lì ci si è già sopra.
- Un prezzo che non ci si può permettere è rosso con la moneta vuota, e non sbarrato: una riga sopra sembra uno sconto. La scheda dice quante monete mancano.
- Un'opzione a pagamento senza abbastanza monete (locanda, stanza, lezione) si vede spenta con quante ne mancano, invece di rifiutare dopo.
- Da Ulrico un prezzo salito è verde e l'offerta del giorno non si segna, perché lì è chi gioca a incassare.
- Quello che il gioco non sa ancora fare non compare, e lo decide solo `ServiceDesk`: così si accende in un punto.
- La risposta a un mestiere la dà chi parla, sul foglio; `told` serve solo dove non c'è una conversazione, per non dire due volte la stessa cosa.
- `Journey.shops` tiene solo giorno e livello della vetrina: la merce si rigenera uguale dal seme e i pezzi venduti stanno già in `sold`.
- Il piccone resta in `carried.pick`, così un eroe esportato lo ha ancora anche nell'originale.
- La locanda costa sempre 10 monete e la stanza segue il prezzo del giorno, come le regole misurate.
- Con le scritte ingrandite il titolo del banco si ferma a 60 e si restringe se serve: è l'unica dimensione calcolata, ed è già la scritta più grande.
- Gli occhi chiusi si ottengono ricolorando la riga alta degli occhi nella mesh già cotta: funziona con le teste cotte da `blocchi.mjs` senza rifare i modelli.
- Le finestre col banco dichiarano `ASIDE`, lo spostamento della telecamera, perché altrimenti il negoziante finirebbe dietro il banco.
- *Provvisorio*: elisir di Mira nascosti e lezioni di Maestro Dino spente finché il combattimento non li conosce; niente suoni nelle finestre.

### Menu, nuovo eroe, caricamento e filmati
- Nome dal controller: cassetta delle lettere a schermo invece di un elenco di nomi, perché chi gioca deve poter scrivere il suo; maiuscola automatica a inizio parola e tastiera vera sempre attiva.
- Nome dalla tastiera: con la riga scelta basta cominciare a battere, per non dover prima entrare nella casella.
- Difficoltà subito sotto il nome, prima dell'aspetto: più in basso resterebbe fuori vista e si comincerebbe senza averla letta.
- Effetti della difficoltà letti da DFS e da `HeroSheet.GOLD_KEPT`, non scritti a mano: se cambia la tabella cambia la pagina.
- Spiegazioni delle difficoltà riscritte con chiavi nuove: le frasi originali ripetevano i numeri che ora sono nella striscia.
- La doppia conferma arriva a «Comincia» e non a «Nuovo eroe»: annullando, l'eroe appena preparato resta lì.
- Il menu salva la partita nuova prima di `journey_chosen`: quella vecchia si perde solo se la nuova è davvero sul disco.
- Senza partite la gemma della Storia apre subito «Nuovo eroe», con l'importazione in fondo: un foglio con un bottone solo sarebbe un passaggio inutile.
- Dopo un'importazione si mostra la scheda dell'eroe arrivato invece di entrare in gioco: si vede chi è prima di partire.
- Un eroe importato arriva con `is_new` falso: continua la sua storia e non rivede il prologo.
- Durante la conferma sul piatto c'è l'eroe che si sta per perdere: si capisce più che da un testo.
- Cappellino di Natale solo a dicembre, come nell'originale, e senza il disegnino accanto a «Sì»: niente emoji.
- I fogli del menu stanno in un `WindowStack`, come le finestre di gioco: focus e Esc funzionano allo stesso modo ovunque.
- Nelle righe delle impostazioni i pezzi scendono sotto il nome se non ci stanno: con le scritte al 160% uscivano dal foglio.
- La gemma dei filmati mostra il prologo: prima il bottone era acceso e non faceva niente.
- Regia dei filmati ad altezza di strada con stacchi (`FilmShots`), invece della telecamera alta dell'originale: si vedono le facce.
- I materiali del mondo si salvano prima di un filmato e si rimettono dopo: sono condivisi e altrimenti cambierebbero le tinte del gioco.
- Sottotitoli divisi in righe di lunghezza simile: si leggono prima e non resta una parola sola in fondo.
- Il titolo VOXELIA non si salta con un tocco breve, solo tenendo premuto: è il momento a cui porta il prologo.
- Caricamento: il castello si monta in proporzione ai lavori fatti e la barra è di cubetti, perché non deve esserci una barra finta.
- Aggiunta l'opzione `--scritte=` alle foto: serve a controllare ogni schermata con il testo ingrandito.
- *Provvisorio*: file di sistema dell'importazione mai provato a mano; quinte apposta per quartiere vecchio, deserto e ghiacci; filmati muti finché non ci sono le loro musiche.

### La partita intera
- `Game` tiene insieme partita, zona, finestre e filmati; ogni zona è una `Expedition` nuova. Così il gioco da solo non sa niente di rete e le prove possono aprire una zona qualunque.
- Fra una zona e l'altra si chiude un'iride sull'eroe: è l'obiettivo di chi fotografa il plastico, e copre il primo fotogramma, che è il più lento.
- Filmati e pagine aspettano in fila (`Herald`): un frammento, il suo ricordo e la sua pagina non si coprono mai.
- La figura incappucciata è reale nella zona, si allontana se ci si avvicina e non si può raggiungere. Per ora c'è solo quella che «guarda»; gli oggetti del culto arrivano con la tappa 4.
- I numeri dell'eroe esportato hanno 15 cifre: con 17, tra l'1 e il 4% dei file era rifiutato dall'originale, che ricalcola il codice di controllo con le cifre di JavaScript. Su 60.000 numeri riscritti da JavaScript, zero differenze.
- Il Pugnale con cui si comincia non si toglie e torna in mano a chi toglie un'altra arma, come nell'originale: senza arma l'attacco non ha senso.
- Se la vita massima scende (si toglie un pezzo) scende anche quella che si ha; curarsi non può mai toglierne.
- A mezzanotte la finestra di una bottega aperta si aggiorna: prezzi e merce sono quelli del giorno nuovo.
- Il punto esclamativo sopra la testa sparisce mentre si parla: si sta già facendo quello che chiede.
- Chi dorme ha gli occhi chiusi, anche nel ritratto.
- Zaino più grande del vassoio: si scorre una fila alla volta, come nelle botteghe, invece di rimpicciolire le vaschette.
- «Distruggi» è un segno piccolo accanto a «Getta» e chiede conferma sullo stesso bottone; cambiando oggetto o spostandosi ricomincia da capo.
- Nello zaino le scritte si adattano al loro riquadro: con i nomi delle armi fuse («Cotta di maglia-corazza del Gemello Storto +5») uscivano anche al 100%. Dove non basta sparisce la figurina, perché il pezzo si vede già addosso all'eroe.
- Sostituire una partita di un gioco più nuovo la mette da parte finché quella nuova non è sul disco.
- `tools/giocata.mjs` gioca la fetta con un controller simulato: legge dove sono le cose e preme i pulsanti, senza toccare lo stato. Un fotogramma vale sempre un sessantesimo di secondo, quindi un quarto d'ora di gioco si prova in un minuto e mezzo.
- Il frammento prende il tasto prima di tutto il resto: con lo zaino pieno, un oggetto caduto lì accanto lo rendeva irraggiungibile. L'ha trovato la giocata automatica.
- Nei dungeon il foro intorno all'eroe arriva fino al suolo: le rocce dentro sono vuote e lo zoccolo si vedeva come un guscio. All'aperto resta il ceppo degli alberi.
- Le sale antiche della Tana hanno lastre incise, non un cerchio luminoso per casella: si confondeva con i cerchi degli attacchi.
- La finestra di `giocata.mjs` non prende tastiera e mouse, e la giocata è riuscita solo se lo scrive lei: chiusa a mano usciva senza errori e sembrava finita bene.

### Copia da provare
- `tools/esporta.mjs` fa lo zip per Windows; con `--verifica` la fetta si gioca dentro il gioco esportato, con i file del pacchetto. Quello che manca lì nell'editor non si vede.
- Chi prova riceve la copia «debug»: un errore in uno script finisce nel registro con la riga, invece di passare in silenzio.
- Eseguibile e pacchetto separati: un solo file che contiene tutto insospettisce di più gli antivirus, e non è firmato.
- La memoria per le tinte e le ombre di ogni figura (`global_shader_variables/buffer_size`) è quattro volte quella di partenza: con Aldoria intera non bastava, e il motore riempiva il registro di errori.
- Mai rimandare una lambda (`(func…).call_deferred()`, `CONNECT_DEFERRED`): Godot tiene un puntatore nudo a chi l'ha creata e, se intanto se n'è andato, il gioco si chiude di colpo. Si rimanda un metodo. Lo controlla una prova.
- Gli shader non si preparano nell'esportazione: si guadagnano 2 secondi al primo avvio e basta, ma servirebbe aprire la finestra dell'editor a ogni copia.
- Se la finestra perde il primo piano si apre la pausa. Nelle foto e nelle giocate automatiche no.
- La qualità del primo avvio guarda il nome della scheda: con Direct3D 12 le grafiche integrate si dichiarano dedicate e partivano in alta, a 17 fotogrammi al secondo.
- La finestra all'avvio si misura sullo schermo: 1600×900 usciva dai portatili piccoli e sul 4K era un francobollo.
