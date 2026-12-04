# I tasti giusti per il dispositivo — piano

**Spec:** docs/superpowers/specs/2026-12-04-tasti-controller-design.md
**Goal:** scritte dei tasti che seguono il dispositivo usato (tastiera/mouse o controller).
**Architettura:** un file nuovo `src/controller/9i_tasti_vista.js` (dopo la lingua): `khConv(testo)` converte le frasi, `khWalk(radice)` la applica ai nodi di testo dopo la traduzione (avvolge `trNode` + un osservatore per l'italiano), `khKbd(el)` aggiorna i `<kbd>`. Tutto si ricalcola quando cambia dispositivo, tipo di controller o tasti.

## Global Constraints
- Nessun testo sorgente cambia; le traduzioni inglesi restano valide.
- Esclusi: Studio, `#set`, novità, VR/prima persona, `kbd.pgk`.
- Con la tastiera e i tasti di sempre non cambia niente.

## Review Focus
1. Falsi positivi nel parlato («E per questo», «5 per la Banca», «A to Z»).
2. Il traduttore inglese che ritraduce un testo già convertito (ciclo o testo rovinato).
3. Cloni della ruota: devono ricordare il tasto originale (attributo, non proprietà).
4. Testi che cambiano dopo (messaggi, abilità con il conto alla rovescia) col controller.
5. Riassegnazioni: il tasto mostrato è quello nuovo.

### Task 1: prove (tools/prova_tasti.js) e conversione
- [ ] Scrivere le prove: barra Xbox/PS, ritorno alla tastiera con un tasto vero, cavallo, tasto riassegnato, inglese, falsi positivi, ruota per azioni senza pulsante, WASD, abilità, Impostazioni intatte, tastiera invariata.
- [ ] Eseguirle: falliscono (khConv non esiste).
- [ ] Scrivere `9i_tasti_vista.js`; `sh build.sh && node tools/prova_tasti.js` → tutte verdi.
- [ ] Tutte le altre prove verdi; commit.

### Task 2: versione 9.2.1
- [ ] Versione nei 4 posti, changelog it/en, README, releases, LEGGIMI, `sh tools/verifica.sh` → «Tutto a posto»; commit.
