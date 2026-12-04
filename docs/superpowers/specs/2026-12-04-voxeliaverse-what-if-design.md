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
