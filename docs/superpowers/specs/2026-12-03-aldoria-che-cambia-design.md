# Aldoria che cambia con la storia — progetto

## Perché

Aldoria è la città dove il giocatore passa più tempo, ma resta identica dall'inizio alla fine: la trama cambia il
regno e la città non se ne accorge. Con questo aggiornamento Aldoria mostra quello che è successo: chi comanda, cosa
sa la gente, che cosa hanno lasciato la nebbia, la Corona e i terremoti. E il fiume a sud, calando, porta alla luce
un libro su un'altra dimensione, la A502, che apre i "e se..." della trama e prepara l'uomo senza forma.

## Obiettivi

- La città ha **cinque fasi**, una per ogni tappa della trama principale. Ogni fase aggiunge decorazioni, personaggi,
  storie da ascoltare e oggetti da guardare collegati a quella tappa.
- **Il fiume a sud cala a tappe** fino a restare asciutto (fango secco, sassi, immondizia, erba), con uno scarico
  fognario chiuso dove nasce.
- **Dopo l'Atto II i terremoti hanno fatto danni**: parti di case crollate, macerie, impalcature, lavoratori che
  ricostruiscono.
- **Il libro della dimensione A502** è sepolto nel letto asciutto e si legge pagina per pagina.

## Non obiettivi

- Nessuna mappa nuova di Aldoria e nessuna zona nuova: strade, edifici e porte restano dove sono.
- Il Porto di Aldoria (zona `porto`) non cambia.
- Le missioni esistenti non cambiano.

## Anti-obiettivi (sarebbe un fallimento anche se funziona)

- Una fase che si "vede" solo leggendo un cartello: ogni fase deve notarsi camminando.
- Personaggi o oggetti che bloccano strade, porte o il molo.
- Un giocatore all'inizio che vede cose del finale (niente anticipazioni).

## Le cinque fasi

La fase si calcola dal salvataggio ogni volta che si entra in città (`alF()`, da 0 a 4):

| Fase | Quando | Variabile |
|---|---|---|
| 0 · Inizio | sempre | — |
| 1 · Corona riforgiata | il Re ha rimesso la Corona | `P.st >= 3` |
| 2 · Campione | l'eroe è Campione di Aldoria | `P.st >= 5` |
| 3 · Vero finale | Aldric arrestato, Malakar re | `P.te >= 2` |
| 4 · Dopo l'Atto II | l'alba di Eldora | `P.a88.s >= 7` |

Ogni fase tiene le cose della precedente che hanno ancora senso (la statua resta, gli stendardi di Aldric no).

### Fase 0 · Inizio

- Stendardi azzurri con lo stemma di Aldric sui viali e al castello.
- Manifesti "Ricercato: il Re Lich" sui muri (si possono leggere: la versione ufficiale).
- **Nonno Remo**, il cantastorie di piazza (nuovo, su una panchina vicino alla fontana): racconta la notte della
  nebbia come la racconta il Re (l'incendio, il mago traditore).
- Oggetto da guardare: il muro di Aldoria Vecchia, con i fiori lasciati ai piedi.

### Fase 1 · Corona riforgiata

- Festa in piazza: bandiere d'oro, ghirlande, un palco.
- Il doppio delle guardie sui viali.
- **Il banditore** in piazza: annuncia la Corona e le nuove leggi del Re.
- Nonno Remo racconta della Corona di Voxel e di Aldric il Primo.
- Oggetti: candele nere del culto in un vicolo, un occhio rosso dipinto su un muro (Nonno Remo non ne vuole parlare).
- Il fiume si abbassa: barche in secca sulla riva.

### Fase 2 · Campione

- La statua dell'eroe in costruzione in piazza (impalcatura, blocchi), con doni ai piedi.
- I passanti salutano l'eroe per nome ("Campione!").
- Nonno Remo racconta la caduta di Malakar, come la racconta il Re.
- Oggetto: la statua, con la targa ("Al Campione di Aldoria, che ha riportato la Corona").

### Fase 3 · Vero finale

- Gli stendardi di Aldric sono strappati; arrivano quelli viola di Re Malakar.
- La statua dell'eroe è finita.
- **I sopravvissuti di Aldoria Vecchia** (tre personaggi nuovi) sono tornati e raccontano quella notte.
- Nonno Remo dice la verità, e chiede scusa per le storie di prima.
- Oggetto: **il memoriale** di Elara e dei 312 "trasferiti", con le candele.
- Il fiume è fango e pozze, con pesci morti.
- Se l'Atto II è cominciato (`P.a88`), le prime crepe nelle strade.

### Fase 4 · Dopo l'Atto II

- **I danni dei terremoti**: quattro edifici con una parte crollata (macerie, travi, un pezzo di tetto mancante),
  crepe nelle strade, una torre delle mura rotta.
- **I lavoratori ricostruiscono**: impalcature sui quattro edifici, muratori che martellano, un carro di pietre, un
  capomastro con cui parlare.
- Le mura con i nomi di Eldora incisi (si leggono alcuni nomi).
- **Gli scribi di Eldora** in visita (due personaggi): parlano della città sepolta e dei nomi.
- Nonno Remo racconta di Eldora, e del libro che "il fiume ha restituito".
- Il fiume è asciutto, e c'è il libro A502.

## Il fiume

Il fiume è la striscia d'acqua delle righe 64–70 (lato sud), con il molo del Porto al centro (colonne 53–56).

| Fase | Il fiume |
|---|---|
| 0 | Pieno, come adesso. |
| 1–2 | Più basso: le prime due righe sono riva di sabbia e fango, con le barche in secca. |
| 3 | Fango con pozze d'acqua sparse e pesci morti. Si cammina sul fango. |
| 4 | Asciutto: fango secco crepato, sassi, immondizia (bottiglie, barili rotti, uno stivale, una ruota), ciuffi d'erba e canne. |

- **Lo scarico fognario**: all'estremità ovest, nel muro, un grosso tubo di pietra chiuso da una grata arrugginita.
  Si vede in tutte le fasi; nella fase 0 l'acqua esce dalla grata, nella fase 4 è asciutto e chiuso. Guardarlo dice
  che le fogne del castello sono state chiuse (aggancio per il "terzo piano delle prigioni" dell'Atto III).
- Il molo resta, e diventa una passerella sopra il letto asciutto. Il Pescatore Nino resta e cambia battute a ogni
  fase (si lamenta dell'acqua, poi del fango, poi diventa raccoglitore di cose trovate nel fiume).

## Il libro della dimensione A502

- Nella fase 4, nel letto asciutto, spunta l'angolo di una copertina. Col piccone (`P.pick`) si scava e si trova il
  libro; senza piccone: "Ti serve un piccone".
- Il libro si apre in una finestra a forma di libro, pagina per pagina, e si rilegge dal Diario.
- Si salva in `P.alc.lib`.
- Le pagine (testo da scrivere nell'implementazione, tono di cronaca di un altro mondo):
  1. **A502**: "In questa dimensione la storia di Aldoria è andata in un altro modo."
  2. *E se Malakar non avesse spezzato la Corona?* L'Occhio si apre del tutto, e Aldoria diventa la città degli occhi
     chiusi.
  3. *E se Aldric avesse ascoltato il fratello?* Aldoria Vecchia viene svuotata, nessuno muore; ma l'Occhio trova
     un'altra porta, oltre il mare.
  4. *E se Elara non fosse scesa nella nebbia?* La regina governa da sola, e i due fratelli finiscono in esilio.
  5. *E se l'eroe non fosse mai arrivato?* Il Ciambellano dell'Occhio siede sul trono.
  6. *Futuri sconosciuti*: la settima luce portata in mano, una Tomorrow che non comincia, un eroe che parla.
  7. L'ultima pagina, firmata "un viandante senza forma": "Ho visto mille Aldorie. Questa è l'unica in cui il fiume
     si è seccato." (aggancio per l'Atto III).

## Come si costruisce

- Un file nuovo, `src/storia/8zzzzzz_aldoria_fasi.js`, che avvolge `genTown` (come fanno già `8za_mondo.js` e il
  serraglio): dopo la città normale, legge `alF()` e cambia acqua, decorazioni, personaggi e oggetti.
- I personaggi nuovi sono `NPCS` con le battute per fase; gli oggetti da guardare usano lo stesso schema degli indizi
  del Killer Dragon (entità con un `look` e un testo).
- Le parti crollate e le impalcature si disegnano come entità sopra gli edifici esistenti, senza toccare le case.
- Testi italiani con `T88(it,en)` (inglese registrato); salvataggio con `XSV.add('alc')`.
- Prova automatica nuova, `tools/prova_aldoria.js`: per ogni fase, il fiume giusto, i personaggi giusti, nessuna
  porta o strada bloccata, il molo raggiungibile, il libro solo nella fase 4, nessun errore, tutto tradotto.

## Lasciato a chi costruisce

- Le posizioni esatte di stendardi, personaggi e oggetti (purché non blocchino niente).
- Quali quattro edifici sono danneggiati (non quelli con missioni attive).
- Le battute dei personaggi, dentro il tono dei testi esistenti.

## Mie scelte (da confermare)

- Il cantastorie di piazza è un personaggio nuovo (Nonno Remo), così Viola resta alla Locanda con le sue ballate.
- Esce come **8.21.0**; se vuoi che sia la 9.0 si cambia solo il numero.
