# Piano di ottimizzazione di Voxelia

## Primo intervento

Il renderer isometrico scarta intere diagonali di caselle fuori dal margine verticale. Il filtro orizzontale, i margini di disegno e l’ordine delle entità seguono gli stessi criteri. In un confronto sintetico a 1280 × 720, con zoom 1 e telecamera al centro, ciascuna scansione del terreno passa da 5.184 a 3.501 caselle candidate ad Aldoria (−32%) e da 9.216 a 4.989 ad Aldoria Vecchia (−46%). Il conteggio misura il lavoro della scansione del terreno. Per quantificare il guadagno sul tempo di un fotogramma serve un profilo nel browser.

Il server raggruppa i giocatori per stanza e zona una volta a ogni aggiornamento di presenza. Ogni giocatore continua a ricevere lo stato degli altri giocatori del proprio gruppo a 10 Hz. Il costo di costruzione degli aggiornamenti passa dalle scansioni di tutte le connessioni per ogni giocatore a una scansione iniziale più il lavoro di ciascun gruppo. Una zona affollata richiede ancora uno stato per destinatario.

## Secondo intervento

Il passaggio al 3D costruisce i chunk su più fotogrammi, con una finestra di 5 ms controllata tra un chunk e il successivo. Un singolo chunk può richiedere più tempo. Lo sfondo viene costruito in un fotogramma dedicato. Durante la preparazione si continua a giocare in 2D e la vista 3D compare quando la scena è completa.

Il server prepara gzip e Brotli in background. Le richieste compresse condividono la preparazione della stessa versione della pagina. In cinque misure locali sulla build corrente su Node.js 26, il lavoro sincrono di preparazione è sceso da 102,5 a 5,8 ms mediani. Il tempo mediano per ottenere gzip, senza concorrenza HTTP, è passato da 102,5 a 154,7 ms. Il download a freddo può quindi attendere la compressione mentre il server resta disponibile per gli altri giocatori.

## Costo dei vertici e della presenza

La costruzione dei vertici 3D riusa gli array di lavoro per gli angoli e le coordinate delle texture. In un confronto locale senza GPU, la conversione in vertici e indici è scesa da 6,84 a 4,39 ms mediani per lo sfondo di Aldoria simulato e da 19,60 a 12,20 ms per quello della foresta simulata. I buffer di vertici e indici risultano identici nelle scene confrontate.

La presenza riusa la rappresentazione JSON di ogni giocatore per tutti i destinatari nella stessa zona. Con 24 client simulati in una zona, costruzione e codifica delle risposte in memoria sono scese da 0,356 a 0,153 ms mediani per aggiornamento. Il confronto include l’intero frame WebSocket. La frequenza e il numero di byte inviati seguono il protocollo esistente.

## Misurazioni ripetibili

| Comando | Scenario | Misure |
| --- | --- | --- |
| `node tools/profilo.js gioco [file HTML]` | Playwright con Chromium a 1280 × 720, con una sessione per vista. Visita Aldoria, Cripta e due regioni di Tomorrow, passando per il confine del mondo. | Tempo di caricamento sincrono, picco al cambio zona, tempo fino alla vista pronta e 95° percentile del tempo del fotogramma. Registra le chiamate di generazione o riuso delle regioni e il costo della preparazione dello sfondo 3D. |
| `node tools/profilo.js server [giocatori]` | Node.js 22+ con un server su localhost e dati temporanei. Confronta gruppi da quattro con una sola zona durante il gioco, un download gzip a freddo e il salvataggio di una modifica dal pannello admin. Il valore predefinito è 24. | Ritardo dell’event loop, memoria, traffico di presenza, durata del download e del salvataggio su disco dalla scrittura alla rinomina. |

Prima del rilascio eseguire `sh tools/verifica.sh` e `node tools/prova.js`, quindi ripetere le misurazioni sulle due build nello stesso ambiente. Per Tomorrow aggiungere le prove di Sassofosca, stagione e acqua online e verificare le transizioni in 3D su un profilo separato con un salvataggio esistente.

Le misure nel browser e in multigiocatore potranno indicare se suddividere anche la generazione dello sfondo o intervenire sulla frequenza della presenza nelle zone affollate. Per le scritture su disco, ripetere il confronto con una copia rappresentativa dei dati prima di cambiare il salvataggio.
