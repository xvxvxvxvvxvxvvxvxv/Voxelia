# Atto I · Le voci di Aldoria — piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** sette capitoli di missioni principali prima del Re Lich, che aprono i dungeon uno alla volta. Dentro ci
sono le tre leggende, il Culto dell'Occhio, il Palazzo di Tolomino, la fase segreta del Ciambellano e il giornale di
Aldoria nel vero finale.

**Architecture:** un file nuovo, `src/storia/8zzzzzu_atto1.js`, con il suo stato `P.a1x`. Si aggancia alle funzioni di
oggi con il sistema "avvolgi la funzione", come fa l'Atto II: `npcHTML`, `npcMarks`, `storyObj`, `act`, `loadPost`,
`bossDown`, `story`, `begin`, `trueEnding`, `upd`, `abPhase`. Le parti grosse stanno in file a parte: il Palazzo e la
battaglia. `P.st` resta com'è.

**Tech Stack:** JavaScript del gioco (nessuna libreria), `build.sh`, Playwright per le prove (`tools/prova_atto1.js`).

**Spec:** `docs/superpowers/specs/2026-12-01-atto1-voci-di-aldoria-design.md`

## Global Constraints

- Ogni testo nuovo passa da `T88(italiano, inglese)`, definita in `storia/8zzzzs_atto2.js`, che si carica prima.
  Nessun testo senza inglese.
- Nessuna dipendenza esterna. Commenti in italiano.
- I file si uniscono in ordine alfabetico del nome:
  - `8zzzzzu_atto1.js` viene dopo `8zzzzzs_filmati814.js` e prima di `8zzzzzzt_telemetria.js`;
  - `8zzzzzv_tolomino.js` e `8zzzzzw_ciambellano.js` vengono subito dopo.
- Tutto vale solo nella Storia giocata da soli: `th86Mode()` vero e `!NET.tm`. Nel mondo condiviso i dungeon restano
  aperti e il capitolo non compare.
- Salvataggi: le partite della Storia senza `P.a1x` (cioè di prima della 8.18) non si aprono più. Restano le chiavi
  globali: `voxelia_crown80`, `voxelia_unl55`, Tomorrow (`OWK`) e Studio.
- Versione **8.18.0** in `GAME_VER`, `<title>`, `<sup id="ver">`, `VER` e la prima riga di `server.js`.
- Prima di ogni prova: `sh build.sh` (deve finire con «sintassi a posto»).

## Review Focus

1. **Dungeon già fatti in un ciclo successivo.** Un dungeon vinto si rigenera. Il blocco deve valere solo per entrare
   la prima volta, finché il capitolo non è finito; dopo resta aperto per sempre. Prova `ciclo dopo il frammento`
   nel Task 2.
2. **Capitolo a metà e pagina ricaricata.** Salvare a metà di un passo e ricaricare deve riportare allo stesso passo,
   con lo stesso «!» sul personaggio. Prova `salva e ricarica a metà capitolo` nel Task 2.
3. **Apparizioni di notte e di giorno.** Un'apparizione legata alla notte non deve bloccare il capitolo se il
   giocatore ci arriva di giorno: il passo va avanti lo stesso. Prova `apparizione non blocca` nel Task 4.
4. **Morire nella fase segreta.** Si rinasce in città come oggi. Rientrando, la battaglia riparte dalla fase 1, ma
   l'Abominio non divora un Ciambellano già divorato in una partita salvata: lo stato della battaglia non si salva.
   Prova `morte nella fase segreta` nel Task 6.
5. **Il giornale rivisto dal Diario.** Rileggere il giornale dopo il finale non rifà partire il finale e non ridà i
   premi. Prova `giornale dal diario` nel Task 7.

---

### Task 1: Lo stato del capitolo e i vecchi salvataggi

**Files:**
- Create: `src/storia/8zzzzzu_atto1.js`
- Create: `tools/prova_atto1.js` (prove con Playwright: `node tools/prova_atto1.js [nome]`; senza nome le fa tutte;
  ogni prova è `[nome, codiceNellaPagina]`; usa lo stesso schema di avvio di `tools/prova.js`)

**Interfaces:**
- Produces:
  - `a1On(): boolean`, vero se `th86Mode() && !NET.tm`;
  - `a1Fix(): {s:number, ch:object, cu:object, leg:object, tol:object, np:number}`, cioè passo, capitoli finiti,
    apparizioni viste, leggende ascoltate, segreti di Tolomino e giornale letto;
  - `P.a1x` aggiunto a `XSV`;
  - `newP()` avvolta: un eroe nuovo ha `a1x = {s:0, ...}`;
  - `begin(d,s)` avvolta: se `s && s.p && !s.p.a1x`, mostra l'avviso `A1OLD` e comincia una partita nuova.

- [ ] **Step 1: Write the failing tests** in `tools/prova_atto1.js`:
  - `stato nuovo`: dopo `begin(1,null)`, `a1Fix().s===0` e `'a1x' in` il salvataggio dopo `save()`;
  - `vecchio salvataggio`: `LS.set(SAVEK,{v:4,df:1,p:{st:1,sh:['tana'],lv:9}})`, poi
    `begin(1,LS.get(SAVEK,null))`. Si aspetta `P.lv===1`, `P.sh.length===0`, `$('a1old')` visibile e
    `voxelia_crown80` uguale a prima.
- [ ] **Step 2:** `sh build.sh && node tools/prova_atto1.js stato` → FAIL (`a1Fix is not defined`).
- [ ] **Step 3:** implementa `a1On`, `a1Fix`, `XSV.add('a1x')`, l'avvolgimento di `newP` e di `begin`. Il testo
  `A1OLD` è fisso: «Voxelia 8.18 ha una Storia nuova dall'inizio: le partite della Storia di prima non si possono
  continuare. Le schegge della Corona, Tomorrow e i tuoi mondi restano.»
- [ ] **Step 4:** `sh build.sh && node tools/prova_atto1.js` → PASS (2 prove).
- [ ] **Step 5:** commit `8.18: Atto I, lo stato del capitolo e i vecchi salvataggi`.

### Task 2: Il motore dei capitoli e i dungeon chiusi

**Files:**
- Modify: `src/storia/8zzzzzu_atto1.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: `a1Fix`, `a1On` (Task 1).
- Produces:
  - `A1C`: array di 7 capitoli, `{id, ti, dg, passi:[Passo]}`. `dg` è `'tana' | 'cripta' | 'piramide' | 'cristallo'
    | 'fucina' | 'abisso' | 'cittadella'`.
  - `Passo = {who:npcId, t:'talk'|'kill'|'col'|'go'|'notte', z?:zona, e?:[nemici], n?:numero, it?:oggetto,
    ob:testoObiettivo, tx:testoDialogo, fine?:()=>void}`.
  - `a1Cur(): {c:numero, p:numero} | null`: il capitolo e il passo attuali, calcolati da `a1Fix().s` come indice
    piatto su tutti i passi.
  - `a1Adv(): void`: va al passo dopo. Alla fine di un capitolo segna `ch[id]=1`, mostra il banner e sblocca il dungeon.
  - `a1Open(dg): boolean`: vero se il capitolo con quel `dg` è finito, o se `!a1On()`.
  - `a1Obj(): string`: il testo del passo attuale.
  - Gli avvolgimenti:
    - `storyObj`: se `a1On()` e c'è un passo attuale, mostra `T88('Atto I · {0}')`;
    - `npcMarks`: «!» sul `who` del passo;
    - `npcHTML`: il dialogo del passo, con il pulsante «Continua» che chiama `a1Adv`;
    - `act`: un portale (`po`) verso `dg@1` (o verso `cittadella`) con `!a1Open(dg)` mostra il messaggio
      `A1LOCK[dg]` e non entra;
    - `questKill`/`dropRoll` per i passi `kill` e `col` (usa le funzioni di oggi che contano le uccisioni:
      `questKill` in `base/5_game.js`);
    - `story(s)`: per `s===3`, la forgia aspetta la fine del capitolo 7.
  - Il capitolo nel Diario (K) e nella Cronaca: avvolgi `X43P.cro48` come fa l'Atto II, con la sezione «Atto I · Le
    voci di Aldoria», i capitoli finiti e il passo attuale.

- [ ] **Step 1: Write the failing tests:**
  - `tana chiusa`: con la partita nuova e `P.st=1`, entrando nel portale della Tana nella foresta resta
    `Zk==='forest'`;
  - `capitolo 1`: si fanno tutti i passi del capitolo 1 chiamando le loro azioni (dialoghi, uccisioni), poi
    `a1Open('tana')===true` e l'ingresso porta in `tana@1`;
  - `ciclo dopo il frammento`: con `ch` finito per la Tana, `load('tana@3','forest')` funziona;
  - `salva e ricarica a metà capitolo`: con `a1Fix().s=2`, `save()`, ricarica, `begin(...)`, poi `a1Fix().s===2` e
    il «!» sullo stesso personaggio;
  - `mondo condiviso`: con `NET.tm=1`, `a1Open('abisso')===true`.
- [ ] **Step 2:** run → FAIL.
- [ ] **Step 3:** implementa il motore. In `A1C` per ora c'è solo il capitolo 1, con i passi della tabella della
  spec (Araldo → Re → Ciambellano → Marcus → tracce sulla strada di Elmwood, `go` alla foresta → `kill` 6 goblin).
  `A1LOCK` ha una frase per ogni dungeon, per esempio «Il Capitano Marcus non ti lascia passare: prima parla con lui,
  alla porta nord.».
- [ ] **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: Atto I, il motore dei capitoli e i dungeon chiusi`.

### Task 3: I capitoli dal 2 al 7 e le tre leggende

**Files:**
- Modify: `src/storia/8zzzzzu_atto1.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: `A1C`, `Passo`, `a1Adv` (Task 2).
- Produces:
  - `A1C` completo (7 capitoli, come nella tabella della spec, con i personaggi di oggi: `lia`, `ada`, `moreau`,
    `astronomo`, `archivista`, `veterano`, `ilva`, `borin`, `ettore`, `cantastorie`, `anselmo`, `ammiraglio`,
    `ciambellano`, `re`). Il figlio di Bruno è un personaggio nuovo, `a1_figlio` («Livio, il figlio del veterano»).
  - `QA1 = {re:[...], moreau:[...], cantastorie:[...], astronomo:[...], ada:[...], archivista:[...]}`: le domande
    sulle tre leggende.
  - Le domande si aprono con il capitolo: il culto dal capitolo 2, i Fondatori dal 3, il Vuoto dal 4.
  - Ascoltarle segna `leg[k]=1`.
  - Le risposte di Aldric seguono le frasi della spec («voci di strada per rovinare la reputazione di Orsino, ormai
    parte della famiglia reale», «Sciocchezze, giusto?», «vecchi libri dicono che nasconde qualcosa di peggiore»).
  - Le tre leggende sono queste: il culto dell'Occhio del Ciambellano, il Vuoto e la guerra dei Fondatori.
  - Nelle risposte dei Fondatori: i Fondatori fecero le sei gemme, e Brunilde, mille anni fa, le fuse nei sette cuori
    (va detto solo come dubbio dagli studiosi: Oreste, Tolomeo).

- [ ] **Step 1: Write the failing tests:**
  - `tutta la catena`: con l'eroe a livello 20 e invincibile, ogni passo dei 7 capitoli si completa con le sue azioni
    (`dv_a1Do()` del Task 8 non c'è ancora: la prova chiama `a1Adv` dopo aver controllato che il `who` del passo esista
    nella sua zona). Alla fine `a1Open('cittadella')` è vero e `P.st===3` dopo la forgia;
  - `leggende`: dopo il capitolo 4, `qaHTML('re')` contiene le tre domande nuove;
  - `inglese`: nessun testo di `L88` aggiunto da questo file resta uguale in inglese (stesso controllo di
    `tools/prova.js`, riga «testi dell'Atto II senza inglese»).
- [ ] **Step 2:** run → FAIL.
- [ ] **Step 3:** scrivi i capitoli 2–7 e `QA1`; avvolgi `qaHTML` per aggiungere `QA1[id]`. Registra il filmato
  `a1_arrivo` (in `FILMS` e in `FLIST`): l'eroe entra in piazza, l'Araldo, il Ciambellano lo guarda dal castello.
  Parte una volta, all'inizio del capitolo 1.
- [ ] **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: Atto I, sette capitoli e tre leggende`.

### Task 4: Le apparizioni del culto

**Files:**
- Modify: `src/storia/8zzzzzu_atto1.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: `a1Fix().cu`, `A1C` (Task 2–3).
- Produces:
  - `A1CU`: array, uno o due per capitolo, `{id, cap, z:zona, quando:'giorno'|'notte'|'sempre', x, y, tipo:'figura'|
    'oggetto', tx}`;
  - `a1CuTick(dt)` dentro l'avvolgimento di `upd`.
  - La figura usa il modello `npcModel('incappucciato')`. Si vede da lontano; sotto le 4 caselle sparisce con le
    scintille nere (`sparks`, colori `['#1a0a0a','#3a2a2a']`) e segna `cu[id]=1`.
  - Gli oggetti sono la candela nera e il biglietto «Ti vediamo»: si leggono con `act` e segnano `cu[id]=1`.
  - Le apparizioni non bloccano mai un passo.

- [ ] **Step 1: Write the failing tests:**
  - `apparizione`: con il capitolo 1 attivo e l'ora del tramonto, in città c'è un'entità `a1cu`; avvicinando l'eroe
    sparisce e `cu` ha la chiave;
  - `apparizione non blocca`: il capitolo 2 si finisce di giorno senza aver visto la candela.
- [ ] **Step 2:** run → FAIL. **Step 3:** implementa. **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: Atto I, il culto ti osserva`.

### Task 5: Il Palazzo di Tolomino

**Files:**
- Create: `src/storia/8zzzzzv_tolomino.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: `a1Fix().tol`, `T88`.
- Produces:
  - La zona `tolomino` (`Z.tolomino`, interno a più stanze: laboratorio, biblioteca, osservatorio crollato, sala del
    portale spento; usa le casse e gli arredi di oggi). Ha un portale verso `vecchia`.
  - In `vecchia`, l'ingresso del palazzo (avvolgi `loadPost`, come `truthLoad`).
  - `TOL1`: 6 segreti `{id, x, y, ti, tx}`, cioè Tolomino, la tecnologia eldoriana (magia più scienza), gli appunti
    sul portale, il culto che «ha trovato il modo di cambiare la storia», l'uomo senza nome, e l'ultima pagina
    strappata.
  - I segreti sono un elenco a parte: **non** vanno in `SECD`, perché `truthDone()` deve restare legato ai 27 segreti.
  - Trovarli tutti dà il banner «I segreti di Tolomino» e 800 oro.
  - Nel Diario c'è la sezione «🜂 Il Palazzo di Tolomino».

- [ ] **Step 1: Write the failing tests:**
  - `palazzo`: `load('vecchia','town')` ha il portale `po` verso `tolomino`; `load('tolomino','vecchia')` funziona;
    `dv3Check().bad` è vuoto; ogni segreto si raggiunge (stesso controllo `bfs` della prova di Eldora);
  - `verità invariata`: dopo aver letto tutti i segreti di Tolomino, `truthDone()` resta falso.
- [ ] **Step 2:** run → FAIL. **Step 3:** implementa. **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: il Palazzo di Tolomino ad Aldoria Vecchia`.

### Task 6: Il Ciambellano e il culto nella battaglia finale

**Files:**
- Create: `src/storia/8zzzzzw_ciambellano.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: `OCC`, `abPhase`, `abPart`, `abSay`, `partAt` (in `storia/8v_abominio.js`).
- Produces:
  - I nemici nuovi in `E`:
    - `cult_adepto` (adepto del culto, mischia);
    - `cult_veggente` (a distanza);
    - `ciamb_occ`, «Orsino, il Ciambellano»: combatte, poi viene divorato;
    - `abo_orsino`, «Il Ciambellano dell'Occhio»: boss della fase segreta, con tre attacchi, cioè la sua voce
      (cerchi annunciati), le catene (linee) e le anime del culto (evoca `cult_adepto`).
  - `abPhase` avvolta: con `n===4` entrano `ciamb_occ` e 5 membri del culto.
  - Quando i membri del culto sono a terra, parte `ciambDevour()`: scena breve (filmato `ciamb_divorato` registrato in
    `FILMS` e in `FLIST`). Il Ciambellano viene tolto.
  - La vittoria: dove oggi la fase 5 mette `O.win`, si mette invece `abPhase(6)`, che fa comparire `abo_orsino`.
    La vittoria arriva quando cade lui. Nella stanza resta l'oggetto «La veste del Ciambellano» (`k:'a1veste'`), che
    si legge.
  - Lo stato della battaglia non si salva (`OCC` resta com'è oggi).

- [ ] **Step 1: Write the failing tests:**
  - `fase segreta`: con `P.te=1`, `load('occhio','culto')`, le parti uccise con `kill`, poi `OCC.ph` arriva a 4, ci
    sono 5 `cult_*` e un `ciamb_occ`; uccisi i 5 si vede `ciamb_occ` tolto; finita la fase 5 c'è `OCC.ph===6` con un
    `abo_orsino`; ucciso lui, dopo 3 s `P.te===2`;
  - `morte nella fase segreta`: alla fase 6 chiami `die()`, rientri, e `OCC.ph===1` con un `ciamb_occ` che ricompare
    alla fase 4.
- [ ] **Step 2:** run → FAIL. **Step 3:** implementa; bilancia `abo_orsino` con `node tools/bilancia.js storia` (vita
  vicina al cuore dell'Abominio). **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: il Ciambellano dell'Occhio, la fase segreta`.

### Task 7: Il vero finale riscritto e il giornale di Aldoria

**Files:**
- Modify: `src/storia/8zzzzzw_ciambellano.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: `ENDC`, `trueEnding`, `QA.malakar`, `QA.aldric_p`, i testi dell'Atto II.
- Produces:
  - `ENDC[2].tx` riscritto: Aldric arrestato da solo, «il Ciambellano non fu mai trovato: della sua veste nessuno sa
    dire come sia arrivata fin laggiù».
  - Le altre righe che dicono che il Ciambellano è stato arrestato vanno corrette. Cerca `Ciambellano` in `src/` (non
    in `src/lingua/` e nel changelog) e cambia solo quelle frasi.
  - `newsShow(rivedi:boolean)`: il giornale **«La Gazzetta di Aldoria»**, una pagina HTML a tutto schermo che si legge
    (non è un filmato del motore). Ha la testata, la data del giorno di gioco e questi pezzi:
    - il titolo: «ARRESTATO IL RE ALDRIC»;
    - le accuse: i cancelli chiusi con la gente dentro, più di mille scomparsi, la verità nascosta, il silenzio
      comprato, il fratello incolpato;
    - altri articoli: «Il Ciambellano Orsino è sparito», «La Cripta di nuovo tranquilla», il mercato del pesce e il
      prezzo del pane, il ritorno della Capitana Marina;
    - un trafiletto: «Strane candele nere nel Borgo delle Ceneri».
  - Il giornale parte dentro la scena dell'arresto, fra `ENDC[2]` e `ENDC[3]`. Si rivede dal Diario («📰 La Gazzetta»):
    `newsShow(true)` non tocca `P` e non dà premi.

- [ ] **Step 1: Write the failing tests:**
  - `giornale nel finale`: `trueEnding()` mostra `$('a1news')` con il titolo e almeno 4 articoli; chiuso, il finale
    continua e `P.te===2`;
  - `giornale dal diario`: dopo il finale, con `P.g` salvato, `newsShow(true)`; chiuso, `P.g` è uguale e `P.te===2`;
  - `nessun arresto`: in `QA.malakar`, `QA.aldric_p` e `ENDC` nessuna frase dice che il Ciambellano è stato arrestato.
- [ ] **Step 2:** run → FAIL. **Step 3:** implementa. **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: il vero finale riscritto e la Gazzetta di Aldoria`.

### Task 8: Il pannello sviluppatore

**Files:**
- Create: `src/sistemi/8zzzzzx_dev118.js`
- Test: `tools/prova_atto1.js`

**Interfaces:**
- Consumes: tutto quello che c'è sopra; `devBody`, `devRender` (come in `sistemi/8zzzzt_dev86.js`).
- Produces: la scheda «📖 Atto I», con questi comandi:
  - un passo scelto da un elenco (`a1Fix().s`);
  - «Finisci il passo» (`dv_a1Do()`);
  - «Apri tutti i dungeon» e «Chiudi tutti»;
  - ogni apparizione;
  - «Vai al Palazzo di Tolomino»;
  - «Battaglia finale dalla fase 6»;
  - «Mostra la Gazzetta».

- [ ] **Step 1: Write the failing test** `pannello`: con `DEV.on=true`, `DEV.tab='a1'` e `devRender()`, la scheda c'è e
  ogni pulsante funziona senza errori nella pagina.
- [ ] **Step 2:** run → FAIL. **Step 3:** implementa. **Step 4:** run → PASS.
- [ ] **Step 5:** commit `8.18: la scheda Atto I del pannello sviluppatore`.

### Task 9: Versione 8.18.0, documenti e verifica completa

**Files:**
- Modify: `src/base/1_core.js` (`GAME_VER`), `src/head.html`, `server.js`, `CHANGELOG.md`, `CHANGELOG.it.md`,
  `README.md`, `README.it.md`, `docs/STORIA.md`, `releases/LEGGIMI.md`
- Modify: `tools/prova.js`
- Create: `releases/voxelia_v8.18.0.html`
- Correggi anche le etichette sbagliate in `DV3V` (`s7` = «Settimo cuore (0 no · 1 trovato · 2 mostrato al Re)»,
  `tru` = «Verità su Aldoria Vecchia») e il numero di scene del prologo nel README (11).

- [ ] **Step 1:** aggiungi a `PASSI` di `tools/prova.js` il passo `'Atto I: le voci di Aldoria (8.18)'`. Fa il
  capitolo 1, controlla che la Cripta sia chiusa ed entra nel Palazzo di Tolomino. Run `node tools/prova.js veloce`:
  FAIL finché la versione non c'è.
- [ ] **Step 2:** aggiorna la versione, i changelog (la voce dice chiaramente che la Storia ricomincia da zero), i README
  (sezione Modalità Storia e tabella dei file), `docs/STORIA.md` (i capitoli A1, il culto, Tolomino, la fase segreta,
  il giornale) e la release.
- [ ] **Step 3:** run `sh tools/verifica.sh` → «Tutto a posto»; `node tools/prova.js veloce` → «Tutto a posto»;
  `node tools/prova_atto1.js` → tutte PASS.
- [ ] **Step 4:** commit `8.18.0: Atto I · Le voci di Aldoria`.
