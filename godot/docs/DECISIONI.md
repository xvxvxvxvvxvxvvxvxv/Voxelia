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
