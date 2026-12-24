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
- **I JSON stanno in una cartella con `.gdignore`**: 17 MB che Godot non deve importare. Il gioco userà le risorse in `resources/`.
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
