# Il Voxeliaverse rifatto: le Aldorie del "e se..." — progetto

## Perché

Il Voxeliaverse di oggi è staccato dalla storia: la stanza dietro la Corona e le realtà fatte a caso (nomi inventati,
isole nel vuoto, creature generiche) non raccontano niente di Voxelia. Il giocatore vuole che sia la continuazione della
trama principale: un "e se..." dove esplorare le Aldorie in cui la storia è andata in un altro modo, costruite con le
mappe vere delle versioni vecchie del gioco, così che ogni realtà sia un'Aldoria "di un'altra epoca".

## Obiettivi

- Togliere tutto il Voxeliaverse di prima (la stanza dietro la Corona e le realtà a caso).
- Un posto di partenza nuovo, **la Riva secca**, con l'uomo senza forma come guida e quattro porte, una per pagina del
  libro A502.
- **Quattro realtà "e se..."**, ognuna su una mappa di Aldoria presa da una versione vecchia del gioco, con un capitolo
  breve (15–20 minuti): persone che conosci con scelte diverse, indizi, un boss, una pagina da riportare.
- **Un finale, «L'ultima pagina»**, che spiega perché solo nella nostra Aldoria il fiume si è seccato e apre l'Atto III.

## Non obiettivi

- Il prequel all'epoca dei Fondatori: si farà più avanti, a parte.
- L'Atto III stesso: qui solo l'aggancio.
- Il Cuore della Corona, la Corona Riunita e il filmato del settimo frammento restano come sono.

## Anti-obiettivi

- Realtà che sembrano livelli a caso: ogni realtà deve far riconoscere Aldoria e la storia giocata.
- Mappe vecchie "rotte": strade bloccate, porte che non vanno da nessuna parte, decorazioni che non si disegnano.
- Il gioco che diventa più pesante di parecchi MB per tenere le mappe vecchie.

## Come si entra

- Come oggi: subito dopo il filmato del settimo frammento, oppure girando la Corona del menu fino alla settima gemma
  (serve un eroe della Storia). Le due entrate portano ora alla **Riva secca** invece che alla stanza.
- La settima gemma cambia testo: «Il Voxeliaverse: le Aldorie del "e se..."».

## La Riva secca (il posto di partenza)

- Il letto asciutto del fiume di Aldoria (fango crepato, sassi, canne, lo stesso stile della fase 4 di Aldoria) che
  continua nel vuoto viola, con la nebbia.
- **L'uomo senza forma** (il personaggio che già esiste, `senzaforma`, con il modello che cambia) aspetta al centro.
- **Quattro porte di fango**, ognuna con il titolo di una pagina del libro A502. Una porta fatta si illumina.
- Se l'eroe non ha ancora il libro A502 (`P.alc.lib`), l'uomo senza forma lo manda a cercarlo nel fiume di Aldoria e le
  porte restano chiuse.
- Una quinta porta, al fondo, riporta al menu (come la porta della stanza di prima).

## Le quattro realtà

Ogni realtà è una zona con la mappa di Aldoria di una versione vecchia. I personaggi che c'erano in quella versione
stanno ai loro posti, con battute del "e se...". L'eroe ha il suo equipaggiamento e il combattimento di oggi.

| Realtà (pagina A502) | Mappa | Cosa è cambiato | Il boss |
|---|---|---|---|
| **Il trono del Ciambellano** (e se l'eroe non fosse mai arrivato?) | il villaggio della **2.0** | nessuno ti conosce; il culto ha il tempio nella piazza della fontana; il Ciambellano Orsino ha un occhio solo | il Ciambellano dell'Occhio |
| **La Regina di Pietra** (e se Elara non fosse scesa nella nebbia?) | la città della **4.0** | Elara regna da sola, i pozzi sono murati, Aldric e Malakar sono in esilio; sotto la città l'Abominio non è mai stato fermato | l'Abominio |
| **Thalassa sommersa** (e se Aldric avesse ascoltato il fratello?) | la città con il fiume della **5.1** | Aldoria è felice e i due fratelli regnano insieme, ma dal mare arrivano i relitti di Thalassa, affondata in una notte | la bocca dell'Occhio, dal mare |
| **La città degli occhi chiusi** (e se Malakar non avesse spezzato la Corona?) | la prima città grande della **6.0** | la gente cammina con le palpebre cucite; Malakar è vivo, in cella, e ti aiuta; il Re sorride sempre | Aldric con l'Occhio aperto |

Il capitolo di ogni realtà ha la stessa forma:
1. Arrivo: una frase dell'uomo senza forma e un'occhiata alla città cambiata.
2. Due o tre persone che conosci, cambiate, da cui farsi raccontare (Marcus, Lia, Gilda, il Moreau...).
3. Due o tre indizi da guardare (stesso schema degli oggetti di Aldoria della 9.0).
4. Il boss.
5. La pagina: si riporta alla Riva secca e la porta si illumina.

Chi muore in una realtà si risveglia alla Riva secca senza perdere niente (come prima).

## Il finale, «L'ultima pagina»

Con le quattro pagine, alla Riva secca, l'uomo senza forma parla (un dialogo a pagine, e un breve filmato):
- in ogni Aldoria che ha visto, il fiume non si è mai seccato: il fiume è il confine fra le realtà;
- solo nella nostra il sigillo di Eldora si è slegato, il fiume si è seccato, e il confine si è aperto;
- il letto del fiume è la sua strada per arrivare: «Ora sai dove aspettarmi.»

Ricompensa (monete, esperienza, un oggetto ricordo), e l'aggancio all'Atto III nel Diario.

## Le mappe vecchie

- Uno strumento (`tools/mappe_vecchie.js`) apre le versioni 2.0, 4.0, 5.1 e 6.0 dalla cartella `releases/`, genera la
  città e ne copia: le caselle (terreno, muro, acqua, edificio, strada, decorazione), le decorazioni, gli edifici (posto,
  misure, colori, porte), i posti dei personaggi e il punto di partenza.
- Le copie si salvano come dati in un file del gioco (`src/voxeliaverse/8zzzzw_mappe.js`), compressi.
- Il gioco nuovo ricostruisce ogni mappa con il disegno di oggi. Le decorazioni o i tipi di edificio che oggi non
  esistono più si traducono nel più vicino che esiste.
- Le porte degli edifici delle mappe vecchie non portano negli interni (che sono di un'altra epoca): sono chiuse, con
  un messaggio («In questa realtà la porta è murata»), tranne quelle che servono al capitolo.

## Come si costruisce

- Si tolgono `src/voxeliaverse/8zzzzw_stanza.js` e `8zzzzx_realta.js`, e i riferimenti nelle traduzioni e nella
  telemetria. I salvataggi delle realtà di prima (`cr80().vxv`) si ignorano.
- File nuovi in `src/voxeliaverse/`: le mappe vecchie (dati), la Riva secca e l'entrata (la settima gemma e il dopo-film
  spostati qui), le quattro realtà, il finale.
- Salvataggio: `P.vv` sull'eroe della Storia (pagine prese, realtà fatte, finale visto).
- Testi con `T88(it,en)`, inglese sempre registrato.
- Prova nuova `tools/prova_voxeliaverse.js`: il vecchio Voxeliaverse non c'è più; le due entrate portano alla Riva
  secca; senza libro le porte sono chiuse; ogni mappa vecchia si carica, si disegna senza errori, ha strade che portano
  a tutti i personaggi e agli indizi; ogni capitolo si completa fino alla pagina; il finale si apre solo con quattro
  pagine; tutto si salva; tutto è tradotto.

## Lasciato a chi costruisce

- Le battute e i testi degli indizi, nel tono della storia.
- Quali personaggi vecchi usare in ogni realtà e dove mettere indizi e boss sulla mappa.
- I modelli dei boss, partendo dai nemici che esistono (colori e nomi nuovi), nello stile del gioco.

## Mie scelte (da confermare)

- Esce come **9.1.0**: è una modalità rifatta.
- L'ordine delle realtà è libero; il finale si apre con quattro pagine.

---

# Seconda versione (dopo la prova della 9.1.0)

Il giocatore ha provato la 9.1.0: «non c'è nulla da fare, mancano obiettivi, la storia è grezza». Ogni realtà era solo
«parla con 2–3 persone, guarda 3 leggii, batti il boss». Questa seconda versione rifà i capitoli e aggiunge filmati,
musiche e la guerra fra le realtà.

## Per tutte le realtà

- **Obiettivo sempre scritto** in alto (come nell'Atto I) e voce nel pannello Missioni; un «!» sopra la persona o il
  posto da raggiungere.
- **Dialoghi a pagine con i ritratti**, come nell'Atto I.
- **Un filmato all'inizio e uno alla fine** di ogni realtà, sulla mappa vecchia, con i personaggi.
- **Una musica nuova per ogni realtà**, più una per la Riva secca e una per il prologo (brani nuovi scritti con il
  sistema di musiche del gioco).

## Il prologo del Voxeliaverse (filmato)

La prima volta che si arriva alla Riva secca: un filmato che fa capire che oltre la nostra realtà ce ne sono centinaia,
forse di più, sospese nel vuoto come isole, e che **stanno combattendo una guerra contro un nemico comune**: eserciti
sui ponti fra le isole, lampi, isole che si spengono. Il nemico non si vede mai bene: è un'ombra enorme ai margini. Alla
fine l'uomo senza forma si volta verso l'eroe.

## L'uomo senza forma: la guerra

Alla Riva secca, oltre alle battute di prima, un dialogo sulla guerra nelle altre realtà:
- racconta delle Aldorie che combattono, di quelle già cadute;
- «Per te è ancora presto. Prima devo mostrarti alcune cose. Poi ci uniremo agli altri per sconfiggerlo.»
- una domanda che il giocatore può fare: **«Sconfiggere chi?»**, e la risposta: **«Non ancora. Scoprire chi è sarà una
  rivelazione pesante, e non so se tu sarai pronto a riceverla.»**
- dopo ogni pagina svela un pezzo in più (di sé e della guerra); il finale «L'ultima pagina» resta, con l'aggancio alla
  guerra.

## I quattro capitoli rifatti (6–7 passi ciascuno)

| Realtà | Passi |
|---|---|
| Il trono del Ciambellano (2.0) | Ugo ti prende per un pellegrino → Lia ti chiede le 3 candele bianche della Luce, nascoste nel villaggio → 8 guardiani del culto davanti al tempio → nel tempio, il registro del culto: il vecchio Re è stato avvelenato → di notte, alla fontana, il Ciambellano parla all'Occhio → boss → il villaggio vede un eroe per la prima volta (filmato) |
| La Regina di Pietra (4.0) | Marcus ti arresta (filmato) → Tommaso ti fa uscire dalla cella → le voci nei 3 pozzi murati → udienza da Elara, che ti vieta di aprirli → col piccone di Nino apri il pozzo grande e combatti ciò che esce → boss l'Abominio → gli spiriti dei bambini escono e la statua di Elara apre gli occhi (filmato) |
| Thalassa sommersa (5.1) | L'Araldo ti porta al balcone dei due Re, Aldric e Malakar insieme (filmato) → 5 relitti sulla riva → il Moreau e la lettera mai spedita → difendi il molo dagli uomini-pesce → Malakar ti dà la campana di giada, da suonare al molo → boss la bocca dell'Occhio → i due Re partono insieme per Thalassa (filmato) |
| La città degli occhi chiusi (6.0) | Marcus ti prende per un fantasma (filmato) → il Moreau: un uomo in cella ci vede ancora → la chiave dalle guardie cieche → liberi Malakar → spegni i 4 lumi dell'Occhio → boss Aldric → Malakar spezza la Corona, la gente apre gli occhi (filmato) |

## Lasciato a chi costruisce

- I testi dei dialoghi e dei filmati, nel tono della storia; le melodie dei brani nuovi.
- Dove stanno candele, relitti, pozzi, lumi e i posti dei combattimenti sulle mappe vecchie.
- I nemici delle ondate (dai nemici che esistono, con nomi e colori nuovi).

## Mie scelte (da confermare)

- Esce come **9.2.0** sopra la 9.1.0.
- Lo stato dei capitoli della 9.1.0 (`P.vv.c`) si rimette a zero: chi aveva già fatto una realtà la rifà con i passi
  nuovi, ma tiene la pagina già presa.
