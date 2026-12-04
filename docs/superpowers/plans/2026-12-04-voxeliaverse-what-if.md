# Il Voxeliaverse rifatto: le Aldorie del "e se..." · piano

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Sostituire il Voxeliaverse di prima (stanza dietro la Corona e realtà a caso) con la Riva secca e quattro
Aldorie del "e se...", costruite con le mappe vere delle versioni 2.0, 4.0, 5.1 e 6.0, con un capitolo ciascuna e un
finale che apre l'Atto III.

**Architecture:** Uno strumento estrae le mappe dalle build vecchie in `releases/` e le scrive come dati in
`src/voxeliaverse/8zzzzv_mappe.js`. Le zone nuove (`vvriva`, `vv_ciamb`, `vv_pietra`, `vv_thal`, `vv_occhi`) le
ricostruiscono con `genDist` (`dist:1`) e il disegno di oggi. I capitoli usano gli schemi già nel gioco: personaggi
`NPCS`, oggetti da guardare (`k:'alg'`-like), boss da `ET`, testi `T88`.

**Tech Stack:** JavaScript nel file unico `voxelia.html` (`sh build.sh`), Playwright per strumento e prove.

**Spec:** `docs/superpowers/specs/2026-12-04-voxeliaverse-what-if-design.md`

## Global Constraints

- Testi `T88(it,en)`; nessun testo senza inglese.
- Salvataggio sull'eroe: `P.vv` (`XSV.add('vv')`): `{p:{ciamb,pietra,thal,occhi}, fin}`.
- Stile voxeliano; pezzi davanti verso +y (come le edicole di Montalbo).
- Le mappe vecchie: caselle 0 terreno, 1 muro, 2 acqua, 3 edificio, 4 strada, 6 decorazione; `TB` con
  `x,y,w,h,st,wall,ht,to,dx`; le decorazioni vecchie sono tutte caratteri che il gioco di oggi sa disegnare.
- Versione **9.1.0**.

## Review Focus

1. Un eroe senza libro A502: la Riva secca si apre, ma le porte delle realtà restano chiuse con un messaggio.
2. Morire in una realtà: si torna alla Riva secca senza perdere niente.
3. Porte e cancelli delle mappe vecchie: nessuno porta in un interno o in una zona di un'altra epoca.
4. Rientrare in una realtà già fatta: niente boss doppio, niente pagina doppia.
5. Salvataggi con realtà del Voxeliaverse di prima (`cr80().vxv`): il gioco parte senza errori.

---

### Task 1: Le mappe vecchie come dati

**Files:** Create `tools/mappe_vecchie.js`, `src/voxeliaverse/8zzzzv_mappe.js`, `tools/prova_voxeliaverse.js`

**Interfaces:** Produces `VVMAP` = `{v20,v40,v51,v60}`, ognuna `{v,N,M:[stringhe],D:[stringhe],TB:[...],np:[[id,x,y]],sp:[x,y],gt:[[x,y]],col:{a,b,o,bg}}`
(in `M` una cifra per casella; in `D` un carattere per casella, `' '` per vuoto).

- [ ] Prova «mappe vecchie»: le quattro mappe ci sono, `N` 24/48/48/72, righe della misura giusta, edifici (0/11/12/25),
  personaggi, punto di partenza su una casella camminabile. → FAIL.
- [ ] Strumento: apre ogni build vecchia con Playwright, avvia una partita (`begin(1,null)` o `start(1)` nella 2.0),
  `load('town')`, legge `N,M,DEC,TB,ents,Z.town` e scrive il file dei dati. Nella 2.0 gli edifici (blocchi di caselle 3)
  diventano voci di `TB`.
- [ ] Prova → PASS. Commit.

### Task 2: Via il Voxeliaverse di prima, la Riva secca

**Files:** Delete `src/voxeliaverse/8zzzzw_stanza.js`, `8zzzzx_realta.js`; Create `src/voxeliaverse/8zzzzw_riva.js`

**Interfaces:** Produces `Z.vvriva`, `vvEnter()` (dal menu e dopo il filmato), `vvO()` → `P.vv`, porte `k:'vvp'` con `r`
(ciamb/pietra/thal/occhi/menu), l'uomo senza forma nella Riva.

- [ ] Prove: «il Voxeliaverse di prima non c'è più» (nessuna `Z.vx2stanza`, nessuna funzione `vx2Room`), «dalla settima
  gemma alla Riva secca», «dopo il filmato alla Riva secca», «senza libro le porte sono chiuse», «col libro le porte si
  aprono», «la porta del menu». → FAIL.
- [ ] Riva secca: zona piccola, letto del fiume asciutto nel vuoto viola, quattro porte di fango con il titolo della
  pagina, una porta che si illumina quando la realtà è fatta, l'uomo senza forma al centro con le battute giuste.
- [ ] Entrate: la settima gemma (`cr7Sync`, testi nuovi) e `f9After` portano a `vvEnter()`.
- [ ] Prove → PASS; tutte le prove di prima verdi. Commit.

### Task 3: Le realtà dalle mappe vecchie

**Files:** Create `src/voxeliaverse/8zzzzx_realta.js`

**Interfaces:** Produces `Z.vv_ciamb` (2.0), `Z.vv_pietra` (4.0), `Z.vv_thal` (5.1), `Z.vv_occhi` (6.0) con `gen` che
ricostruisce la mappa, porte delle case chiuse (`lock`), cancelli chiusi, una porta viola di ritorno vicino al
punto di partenza.

- [ ] Prove: ogni realtà si carica e si disegna senza errori; caselle uguali alla mappa vecchia; nessuna porta verso
  un'altra zona tranne il ritorno; i personaggi raggiungibili dal punto di partenza; morire riporta alla Riva. → FAIL.
- [ ] Generatore, porte, ritorno, morte. → PASS. Commit.

### Task 4: I quattro capitoli

**Files:** Modify `src/voxeliaverse/8zzzzx_realta.js`

**Interfaces:** Produces `VVC[r]` (passi del capitolo), `vvStep(r)`, personaggi del "e se..." per realtà, indizi
`k:'vvi'`, boss (`ET` nuovi: `vv_ciambellano`, `vv_abominio`, `vv_bocca`, `vv_aldric`), la pagina `k:'vvpag'`.

- [ ] Prove: per ogni realtà il capitolo si fa dall'inizio alla pagina (parla, guarda gli indizi, il boss compare solo
  dopo, sconfitto lascia la pagina, la pagina va in `P.vv.p`); rientrando niente boss né pagina doppi; testi tradotti.
  → FAIL.
- [ ] Capitoli secondo la tabella della spec. → PASS. Commit.

### Task 5: Il finale e il salvataggio

**Files:** Modify `src/voxeliaverse/8zzzzw_riva.js`

- [ ] Prove: il finale solo con quattro pagine; dialogo a pagine dell'uomo senza forma, ricompensa, `P.vv.fin`, voce nel
  Diario; si salva e si ricarica; un salvataggio con `cr80().vxv` parte senza errori. → FAIL → codice → PASS. Commit.

### Task 6: Rilascio 9.1.0

- [ ] Versione, changelog, LEGGIMI, README (file, prove), STORIA (il Voxeliaverse nella trama). Verifica e tutte le prove
  (`verifica`, `prova_voxeliaverse`, `prova_aldoria`, `prova_atto1`, `prova_missioni`, `prova_armeria`, `prova_killer`,
  `prova_modelli`, `prova.js veloce`). Commit locale.
