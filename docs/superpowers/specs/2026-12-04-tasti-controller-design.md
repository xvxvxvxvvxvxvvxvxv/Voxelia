# I tasti giusti per il dispositivo (9.2.1) — design

## Perché
Con il controller il gioco funziona, ma ogni scritta dei tasti resta della tastiera (barra «I», «␣», messaggi «R per interagire»…). Chi gioca col controller deve vedere i pulsanti del suo controller; chi gioca con tastiera e mouse i tasti.

## Obiettivi
- Cambio automatico e istantaneo: si usa il controller → pulsanti; si preme un tasto o si muove/clicca il mouse → tasti.
- Simboli del controller collegato (Xbox, PlayStation, Nintendo, generico) con i colori già usati in Impostazioni → Comandi.
- Rispetta i tasti riassegnati (tastiera e controller).
- Vale in italiano e in inglese.
- Dove: `<kbd>` della barra, della ruota e delle abilità; testi a schermo (messaggi, banner, finestre, consigli del caricamento, aiuto iniziale).

## Non obiettivi
- Voxelia Studio (editor), Impostazioni (la pagina Comandi mostra già entrambi), il registro delle novità, le modalità in realtà virtuale e prima persona (il controller lì non è letto da padLoop).
- I suggerimenti al passaggio del mouse (title): col controller non si vedono.

## Approcci
1. **Riscrivere ogni testo con un segnaposto** ({k:use}): preciso, ma tocca centinaia di testi e le loro traduzioni inglesi (chiavi del dizionario). Scartato: troppo invasivo e fragile.
2. **Conversione al momento della visualizzazione (scelto):** un passaggio dopo la traduzione riconosce i tasti nelle frasi con regole strette (contesto «tasto X», «X per <verbo>», «premi X», «X apre/chiude», elenchi «I tasti utili:», «·»), e li sostituisce. Nessun testo sorgente cambia.
3. Solo la barra: troppo poco, non è quello chiesto.

## Comportamento
- Dispositivo: `body.pad` già esiste (lo mette padLoop, lo toglie il mouse). Si aggiunge: un tasto vero premuto o un clic vero lo tolgono.
- Etichetta di un'azione: tastiera → il tasto (quello riassegnato, se cambiato); controller → il simbolo del pulsante; azione senza pulsante → «🎡» + pulsante che apre la ruota; dentro barra/ruota, quelle senza pulsante non mostrano niente.
- Col controller «tasto/tasti» → «pulsante/pulsanti», «key» → «button»; «WASD (o/e frecce)» → «levetta sinistra»/«left stick»; «X o X» uguali si fondono.
- Lettere W/A/S/D non si convertono da sole; le vocali solo davanti a un verbo («E per schivare» sì, «E per questo» no); i numeri solo dopo «tasto/tasti».
