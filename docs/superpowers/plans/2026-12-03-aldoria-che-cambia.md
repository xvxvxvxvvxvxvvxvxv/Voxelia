# Aldoria che cambia con la storia · piano

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Aldoria mostra in cinque fasi quello che è successo nella trama: il fiume a sud cala fino a seccarsi, la città
cambia (decorazioni, personaggi, storie, oggetti), dopo l'Atto II ci sono i danni dei terremoti con i lavoratori, e
nel letto asciutto si trova il libro della dimensione A502.

**Architecture:** Un file nuovo, `src/storia/8zzzzzz_aldoria_fasi.js`, che avvolge `genTown`, `loadPost`, `floor`,
`ent`, `act`, `npcHTML` e `secretsHTML` (lo schema già usato da Montalbo e dal Killer Dragon). Niente zone nuove: la
città si rigenera a ogni ingresso e il file aggiunge le cose della fase calcolata dal salvataggio.

**Tech Stack:** JavaScript nel file unico `voxelia.html` (costruito da `sh build.sh`), Playwright per le prove.

**Spec:** `docs/superpowers/specs/2026-12-03-aldoria-che-cambia-design.md`

## Global Constraints

- Testi in italiano con `T88(it,en)` (inglese sempre registrato); nessun testo nuovo senza inglese.
- Salvataggio nuovo solo in `P.alc` (`XSV.add('alc')`).
- Le estensioni avvolgono le funzioni (`{const x0=fn;fn=function(...){...}}`), non modificano i file vecchi, tranne
  versione, changelog, README e STORIA.
- Stile voxeliano: modelli a blocchi `[x,y,z,w,d,h,colore(,luce)]`; modelli con più di qualche pezzo passano da
  `isoOrder`.
- Il molo (colonne 53–56, righe 64–70) e il cancello del Porto restano raggiungibili in tutte le fasi.
- Versione **8.21.0**.

## Review Focus

1. Un salvataggio vecchio senza `P.a88` o `P.alc`: la città si carica in fase giusta senza errori.
2. Tornare in città più volte nella stessa fase: niente entità doppie.
3. Passare di fase mentre si è già in città (finale visto, poi si rientra): la fase nuova appare al rientro.
4. Nessuna entità nuova su una porta, su un viale o sul molo; l'eroe arriva a ogni personaggio e oggetto nuovo.
5. La modalità multigiocatore (`OW.on`) e Tomorrow non vedono le fasi della Storia.

---

### Task 1: Le fasi e il fiume

**Files:**
- Create: `src/storia/8zzzzzz_aldoria_fasi.js`
- Create: `tools/prova_aldoria.js`

**Interfaces:**
- Produces: `alF() -> 0..4` (fase dal salvataggio: `P.st>=3`→1, `P.st>=5`→2, `P.te>=2`→3, `P.a88&&P.a88.s>=7`→4;
  0 se non è la Storia o se `OW&&OW.on`); `alO() -> P.alc` (crea `{lib:0}`); `ALRV` (Map indice casella → `'sab'`,
  `'fan'`, `'sec'`) riempita da `alFiume(f)`; entità `k:'alv'` con `t` (tipo) per i pezzi da disegnare.

- [ ] **Step 1: Scrivere le prove del fiume** in `tools/prova_aldoria.js` (stesso schema di `prova_killer.js`: una pagina
  per prova, `NUOVA`, filtro dal nome). Prove: «fase 0: fiume pieno» (righe 64–70 tutte `M===2` fuori dal molo),
  «fase 1: riva in secca» (righe 64–65 `M===0` con `ALRV` `'sab'`, almeno 3 barche `t:'barca'`), «fase 3: fango e pozze»
  (nessuna riga intera d'acqua, almeno 4 caselle `M===2`, almeno 3 `t:'pesce'`), «fase 4: asciutto» (nessuna `M===2`
  nelle righe 64–70, almeno 8 entità fra `sasso`/`rifiuto`/`erba`), «lo scarico c'è sempre» (`t:'scarico'` in ogni fase),
  «il molo si raggiunge» (percorso da (35,40) a (54,69) in ogni fase con la funzione di percorso del gioco).
- [ ] **Step 2: Lanciarle.** `sh build.sh && node tools/prova_aldoria.js fiume` → FAIL «alF is not defined».
- [ ] **Step 3: Scrivere `alF`, `alO`, `alFiume(f)`** e l'avvolgimento di `genTown` (dopo `g0()`, se `alF()` lo
  permette) e di `floor` (in città, le caselle in `ALRV` si disegnano come sabbia bagnata `'sab'`, fango `'fan'` o
  fango secco crepato `'sec'`). Entità `alv` disegnate in `ent`: `barca` (in secca, inclinata), `pesce`, `sasso`,
  `rifiuto` (bottiglia, barile rotto, stivale, ruota: varia con la posizione), `erba` (ciuffi e canne), `scarico` (tubo
  di pietra nel muro ovest, riga 67, con grata; nella fase 0 l'acqua esce dalla grata). `ITK.add('alv')` solo per i tipi
  da guardare (vedi Task 2).
- [ ] **Step 4: Lanciarle.** → PASS (6/6).
- [ ] **Step 5: Commit** `git commit -m "Aldoria: le fasi e il fiume che cala"`.

### Task 2: Decorazioni e oggetti da guardare

**Files:** Modify: `src/storia/8zzzzzz_aldoria_fasi.js`, `tools/prova_aldoria.js`

**Interfaces:**
- Consumes: `alF`, entità `alv`.
- Produces: `ALLOOK` (id → `{ti,tx,f:[fasi]}`), `alLook(e)` (apre il testo come `kdRead`, `pn('txt')`), `alPlace()`
  (chiamata da `loadPost('town')`, aggiunge solo ciò che manca).

- [ ] **Step 1: Prove** «decorazioni per fase»: fase 0 stendardi `t:'stA'` e manifesti `t:'manifesto'`; fase 1 bandiere
  `t:'oro'`, palco, candele nere, occhio rosso; fase 2 statua `t:'statua'` con `cantiere:1`; fase 3 nessun `stA`,
  stendardi `t:'stM'`, statua finita, memoriale; fase 4 nomi sulle mura. «oggetti da guardare»: ogni entità con `look`
  apre un testo non vuoto e tradotto (`i18En(tx)!==tx`). «niente doppioni»: `load('town')` due volte → stesso numero di
  entità `alv`.
- [ ] **Step 2: Lanciarle.** → FAIL.
- [ ] **Step 3: Scrivere** le decorazioni della spec (sezione «Le cinque fasi») come entità `alv` e i testi `ALLOOK`:
  manifesto del Re Lich, muro di Aldoria Vecchia, candele nere, occhio rosso, targa della statua, memoriale, mura dei
  nomi, scarico fognario («le fogne del castello sono state chiuse»).
- [ ] **Step 4: Lanciarle.** → PASS.
- [ ] **Step 5: Commit** `"Aldoria: decorazioni e oggetti per fase"`.

### Task 3: Personaggi e storie

**Files:** Modify: `src/storia/8zzzzzz_aldoria_fasi.js`, `tools/prova_aldoria.js`

**Interfaces:**
- Produces: `NPCS.remo` (Nonno Remo, cantastorie di piazza), `NPCS.banditore`, `NPCS.al_sop1..3` (sopravvissuti di
  Aldoria Vecchia), `NPCS.al_scriba1..2`, `NPCS.capomastro`, `NPCS.muratore`; `ALST` (fase → storia di Remo, più
  paragrafi); battute di Nino per fase.

- [ ] **Step 1: Prove** «chi c'è in ogni fase» (Remo sempre; banditore da 1; sopravvissuti da 3; scribi, capomastro e
  almeno 3 muratori in 4), «Remo racconta la storia della fase» (testo di `ALST[f]` nel dialogo), «Nino cambia» (fase 0
  e fase 4 hanno battute diverse), «i passanti dicono Campione» (fase 2: almeno un cittadino ha "Campione" nel dialogo),
  «tutti raggiungibili».
- [ ] **Step 2: Lanciarle.** → FAIL.
- [ ] **Step 3: Scrivere** i personaggi (modelli NPC normali, colori propri), le storie di Remo (fase 0 versione del
  Re, 1 la Corona, 2 la caduta di Malakar secondo il Re, 3 la verità e le scuse, 4 Eldora e il libro restituito dal
  fiume) mostrate con un pulsante «Ascolta una storia» via `npcHTML`, e le battute di Nino.
- [ ] **Step 4: Lanciarle.** → PASS.
- [ ] **Step 5: Commit** `"Aldoria: personaggi e storie per fase"`.

### Task 4: I terremoti e la ricostruzione

**Files:** Modify: `src/storia/8zzzzzz_aldoria_fasi.js`, `tools/prova_aldoria.js`

**Interfaces:**
- Produces: `ALDAN` (quattro edifici danneggiati: indice in `TB` e lato crollato), avvolgimento di `bld` che abbassa e
  scoperchia la parte crollata nella fase 4; entità `alv` `maceria`, `impalcatura`, `carro`, `crepa`, `torre_rotta`.

- [ ] **Step 1: Prove** «danni nella fase 4» (4 edifici in `ALDAN`, impalcature e macerie accanto a ognuno, crepe ≥ 6),
  «nessun danno prima», «porte dei danneggiati ancora usabili» (ogni `po` di quegli edifici raggiungibile),
  «i muratori lavorano» (ogni muratore ha un'animazione: il braccio col martello si muove fra due disegni).
- [ ] **Step 2: Lanciarle.** → FAIL.
- [ ] **Step 3: Scrivere** la scelta dei quattro edifici (senza missioni attive: si escludono quelli con `NPCS` che
  hanno `qs`), il disegno del crollo, le impalcature, i muratori col martello, il carro di pietre, le crepe; le prime
  crepe anche nella fase 3 se `P.a88` esiste.
- [ ] **Step 4: Lanciarle.** → PASS.
- [ ] **Step 5: Commit** `"Aldoria: i danni dei terremoti e la ricostruzione"`.

### Task 5: Il libro A502

**Files:** Modify: `src/storia/8zzzzzz_aldoria_fasi.js`, `tools/prova_aldoria.js`

**Interfaces:**
- Produces: `A502` (7 pagine `{ti,tx}` come nella spec), entità `alv` `t:'libro'` (angolo di copertina nel fango),
  `alScava(e)`, `a502Show(pagina)` (finestra a forma di libro con «‹ ›» e «Chiudi»), pulsante nel Diario via
  `secretsHTML`.

- [ ] **Step 1: Prove** «il libro c'è solo nella fase 4», «senza piccone non si scava» (messaggio con "piccone",
  `P.alc.lib` resta 0), «col piccone si trova» (`P.pick=1` → `P.alc.lib===1`, si apre il libro, 7 pagine, l'ultima
  firmata "senza forma"), «resta nel Diario» (`secretsHTML()` ha il pulsante), «si salva» (`save()`, ricarica,
  `P.alc.lib===1` e niente libro nel fango).
- [ ] **Step 2: Lanciarle.** → FAIL.
- [ ] **Step 3: Scrivere** le pagine (tono da cronaca di un altro mondo), lo scavo, la finestra del libro e il Diario.
- [ ] **Step 4: Lanciarle.** → PASS.
- [ ] **Step 5: Commit** `"Aldoria: il libro della dimensione A502"`.

### Task 6: Rilascio 8.21.0

**Files:** Modify: `src/base/1_core.js`, `src/head.html`, `server.js`, `CHANGELOG.md`, `CHANGELOG.it.md`,
`releases/LEGGIMI.md`, `README.md`, `README.it.md`, `docs/STORIA.md`; Create: `releases/voxelia_v8.21.0.html`

- [ ] **Step 1:** Prova «tutto tradotto» in `prova_aldoria.js` (ogni testo nuovo ha l'inglese) e «nessun errore»
  (nessun `pageerror` girando le cinque fasi). Lanciarla → PASS.
- [ ] **Step 2:** Versione 8.21.0 nei quattro posti, voci nei due changelog, riga in `LEGGIMI.md` (conteggio
  aggiornato), righe nei README (file e prova), in `STORIA.md` le fasi della città (codici `AL-0`…`AL-4`) e il libro A502
  fra i fili aperti per l'Atto III.
- [ ] **Step 3:** `sh tools/verifica.sh` → «Tutto a posto»; `node tools/prova_aldoria.js`, `prova_killer.js`,
  `prova_atto1.js`, `prova_armeria.js` → tutte verdi; `node tools/prova.js veloce` → verde.
- [ ] **Step 4: Commit** `"8.21.0: Aldoria cambia con la storia"` (solo in locale, niente push).
