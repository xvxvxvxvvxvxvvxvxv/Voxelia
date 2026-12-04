# Il Voxeliaverse, seconda versione · piano

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Capitoli veri nelle quattro Aldorie (obiettivi, passi vari, dialoghi a pagine, filmati di inizio e fine),
il prologo della guerra fra le realtà, il dialogo «Sconfiggere chi?», sei brani nuovi. Versione 9.2.0.

**Architecture:** Un motore di passi (`VVS[r]`: talk, go, col, kill, look, boss, page) in
`src/voxeliaverse/8zzzzx_realta.js` al posto dei capitoli della 9.1, agganciato come l'Atto I (`storyObj`, `npcMarks`,
`npcHTML`, `questKill`/`kill`, `upd`). I filmati sono `FILMS` sulle zone delle realtà; il prologo ha un palco suo
(`Z.vvguerra`, caselle vuote 9) con le isole e la battaglia disegnate da `fx`. I brani sono voci di `TRK`.

**Spec:** `docs/superpowers/specs/2026-12-04-voxeliaverse-what-if-design.md` (seconda versione)

## Global Constraints

- `T88(it,en)` per ogni testo; stile voxeliano; dettagli verso +y.
- Stato: `P.vv.c[r]={s,kc,v:2}`; uno stato senza `v:2` (della 9.1) si azzera, le pagine `P.vv.p` restano; `P.vv.pr`
  (prologo visto), `P.vv.q` (passi del dialogo sulla guerra).

## Review Focus

1. Un capitolo a metà, uscendo e rientrando: si riprende dallo stesso passo, con i nemici e gli oggetti giusti.
2. Morire durante un'ondata: alla Riva secca; rientrando l'ondata riparte intera.
3. Filmati con i palchi delle realtà: nessun errore, l'eroe in scena.
4. Una realtà già finita (pagina presa): niente passi, niente boss.
5. Musiche nuove: suonano senza errori (`TRK` valide).

---

### Task 1: Il motore dei passi e i quattro capitoli

**Files:** Modify `src/voxeliaverse/8zzzzx_realta.js`, `tools/prova_voxeliaverse.js`

- [ ] Prove: «obiettivo in alto» (`storyObj()` dice il passo della realtà), «il "!" sul bersaglio», «ogni capitolo si fa
  dall'inizio alla pagina seguendo i passi» (talk con pagine, go, col, kill con ondata, look, boss, page), «si riprende
  dal passo giusto», «i capitoli della 9.1 si azzerano tenendo le pagine», «tradotti». → FAIL.
- [ ] Motore + contenuti della tabella della spec. → PASS. Commit.

### Task 2: I filmati

**Files:** Modify `src/voxeliaverse/8zzzzx_realta.js`, `8zzzzw_riva.js`

- [ ] Prove: ogni realtà ha `FILMS.vv_<r>_a` (inizio) e `_b` (fine) che si vedono senza errori; il prologo
  `FILMS.vv_prologo` parte la prima volta alla Riva secca e non più dopo; si rivedono da «Prologo e filmati». → FAIL.
- [ ] Filmati e palco della guerra. → PASS. Commit.

### Task 3: L'uomo senza forma e la guerra

- [ ] Prove: alla Riva il pulsante «La guerra» apre il dialogo a pagine; c'è la domanda «Sconfiggere chi?» con la
  risposta giusta; dopo ogni pagina presa una battuta nuova; tradotto. → FAIL → codice → PASS. Commit.

### Task 4: Le musiche

- [ ] Prove: `TRK.vv_riva, vv_guerra, vv_ciamb, vv_pietra, vv_thal, vv_occhi` esistono, valide come gli altri brani
  `sng`; le zone e i filmati le usano; `musPlay` di ognuna senza errori. → FAIL → brani → PASS. Commit.

### Task 5: Rilascio 9.2.0

- [ ] Versione, changelog, LEGGIMI, README, STORIA; tutte le prove; commit locale.
