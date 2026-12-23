# Rapporto dell'estrazione

Generato da `tools/estrai/estrai.mjs`: non si modifica a mano. La versione per le macchine è `report.json`.

Tutto quello che nel gioco è un **dato** sta nei JSON. Qui c'è, riga per riga, quello che dato non è: funzioni, stato del
momento, cose che il gioco genera mentre si gioca. Per ognuna c'è scritto che cos'è e dove finisce nel remake.

- **697 campi con una funzione**: di 313 il risultato (un modello, un disegno, un valore) è già nei dati; di 47
  c'è un momento solo, perché si muovono; 337 sono codice da riscrivere.
- **270 contenuti che vivono solo dentro le funzioni**: 110 fra regole, generatori e modelli, e 160 gruppi di testi. Qui c'è scritto
  dove stanno e che cosa fanno; i valori completi si leggono nel sorgente quando si arriva alla loro tappa.
- **241 funzioni che cambiano vita, forza, oro o esperienza**, trovate cercando nei sorgenti: 21 sono spiegate qui sotto, le
  altre sono solo elencate, per non dimenticarle.
- **21 cose tolte dal gioco** ma ancora nel codice e nei dati: fuori dal conto delle tappe, da decidere con l'autore.
- **55 campi vuoti o fuori mappa** anche nell'originale.
- **549 tabelle globali non estratte** perché non sono contenuti, ognuna con il motivo.

| Tappa | Funzioni da riscrivere | Da rianimare | Regole e modelli nel codice | Gruppi di testi |
|---|---|---|---|---|
| 2 · direzione artistica | 0 | 0 | 0 | 1 |
| 3 · fetta verticale | 97 | 2 | 78 | 34 |
| 4 · storia | 173 | 37 | 15 | 56 |
| 5 · attività | 14 | 0 | 8 | 23 |
| 6 · multigiocatore | 0 | 0 | 0 | 5 |
| 7 · Tomorrow | 46 | 8 | 9 | 31 |
| 8 · Studio ed esportazioni | 7 | 0 | 0 | 10 |

## Generato mentre si gioca

Di queste cose si porta l'**algoritmo**, non una fotografia.

- **Piani dei dungeon** (`genDungeon` e i suoi strati): riscritto in `scripts/world/dungeon_generator.gd` e confrontato con
  l'originale casella per casella (vedi `tests/data/`).
- **Mondo di Tomorrow**: tappa 7, che comincia solo dopo un piano approvato. Le sue tabelle ci sono già tutte
  (`tables/tomorrow.json`); le funzioni da riscrivere sono qui sotto, con tappa 7.
- **Zone rimescolate a ogni ingresso**: la tabella qui sotto dice quali sono, provate entrando due volte con un caso diverso. Il loro
  file è un esemplare: la regola che mette nemici e forzieri è `genBiome`, quella della Torre `torStart` e `genWild`.
- **Eventi del mondo, terra smossa, prezzi del giorno**: dipendono dalla data vera. L'estrazione ferma l'orologio al 15 giugno
  2026, ore 10; i casi importanti sono fra i momenti della storia (`world/variants.json`).
- **Forza dei nemici**: vita, attacco ed esperienza nelle zone sono quelli di un eroe di livello 1 a difficoltà normale. Nei
  momenti della storia questi campi non si confrontano, perché li dà una catena di regole: `hp`, `mx`, `at`, `xp`, `sp`, `cd`, `r`, `ag`, `bar86`, `bmx86`, `bt86`, `brf86`, `th86`.
  Anche `definition.lv` è già alzato: il livello della zona è `lv0`, quello dei nemici per un eroe di livello 1 è `lv`.
  Un goblin della Foresta (35 di vita, `lv0` 1) a difficoltà Normale ha 59 di vita con un eroe di livello 1, 83 al 10, 118 al 20, 155 al 30.
- **Arredi invisibili dei dungeon**: l'originale li mette ma non li disegna. È un suo difetto, nato con le stanze del Cuore (8.9): i modelli
  ci sono, con una nota. Se mostrarli o toglierli si decide con l'autore. `ⓐ`: non si vede, ma blocca il passo (12 dungeon); `ⓓ`: non si vede (12 dungeon).

| Zona rimescolata | Cambia la mappa | Che cosa si sposta (fra due ingressi) |
|---|---|---|
| `forest` | no | 45 nemici, 4 forzieri, 3 mucchi di terra smossa |
| `desert` | no | 46 nemici, 4 forzieri, 2 mucchi di terra smossa |
| `peaks` | no | 46 nemici, 4 forzieri, 2 mucchi di terra smossa |
| `torre1` | sì | 11 torce, 5 nemici |
| `torre2` | sì | 11 torce, 6 nemici |
| `torre3` | sì | 11 torce, 8 nemici |
| `torre4` | sì | 6 torce, 6 nemici |
| `torre5` | sì | 12 torce, 4 nemici |
| `torre6` | sì | 9 torce, 11 nemici |
| `torre7` | sì | 2 torce, 12 nemici |
| `torre8` | sì | 9 torce, 14 nemici |
| `torre9` | sì | 12 torce, 15 nemici |
| `torre10` | sì | 4 torce, 6 nemici |
| `giungla48` | no | 7 pappagalli, 10 farfalle, 22 lucciole |

## Funzioni dentro le tabelle

| Dove | Che cos'è | Nel remake | Tappa |
|---|---|---|---|
| `A1C[1].passi[0].req` | Condizione per cominciare il capitolo: aver preso il frammento del dungeon del capitolo prima (l'ultimo: tutti e sei) | Scrivere nei dati «richiede_frammento: dungeon», valore dal campo dg del capitolo precedente | 4 |
| `A1C[1].passi[2].fine` | Alla fine del passo sblocca la zona delle Rovine (P.unl.rovine) | Effetto nei dati: «sblocca: rovine» | 4 |
| `A1C[2].passi[0].req` | Condizione per cominciare il capitolo: aver preso il frammento del dungeon del capitolo prima (l'ultimo: tutti e sei) | Scrivere nei dati «richiede_frammento: dungeon», valore dal campo dg del capitolo precedente | 4 |
| `A1C[3].passi[0].req` | Condizione per cominciare il capitolo: aver preso il frammento del dungeon del capitolo prima (l'ultimo: tutti e sei) | Scrivere nei dati «richiede_frammento: dungeon», valore dal campo dg del capitolo precedente | 4 |
| `A1C[3].passi[2].fine` | Alla fine del passo toglie dalla zona il personaggio a1_figlio | Effetto nei dati: «togli_personaggio: a1_figlio» | 4 |
| `A1C[4].passi[0].req` | Condizione per cominciare il capitolo: aver preso il frammento del dungeon del capitolo prima (l'ultimo: tutti e sei) | Scrivere nei dati «richiede_frammento: dungeon», valore dal campo dg del capitolo precedente | 4 |
| `A1C[5].passi[0].req` | Condizione per cominciare il capitolo: aver preso il frammento del dungeon del capitolo prima (l'ultimo: tutti e sei) | Scrivere nei dati «richiede_frammento: dungeon», valore dal campo dg del capitolo precedente | 4 |
| `A1C[6].passi[0].req` | Condizione per cominciare il capitolo: aver preso il frammento del dungeon del capitolo prima (l'ultimo: tutti e sei) | Scrivere nei dati «richiede_frammento: dungeon», valore dal campo dg del capitolo precedente | 4 |
| `A88PR.Ꞩ` | Arredo 3D di Eldora: funghi luminosi | Un momento è nei dati (modello `tabella/A88PR.Ꞩ`). Registrare i blocchi | 4 |
| `A88PR.Ꞓ` | Arredo 3D di Eldora: colonna spezzata | Già nei dati: modello `tabella/A88PR.Ꞓ`. Registrare i blocchi | 4 |
| `A88PR.Ꞷ` | Arredo 3D di Eldora: radice | Già nei dati: modello `tabella/A88PR.Ꞷ`. Registrare i blocchi | 4 |
| `A88PR.Ꞹ` | Arredo 3D di Eldora: campana | Già nei dati: modello `tabella/A88PR.Ꞹ`. Registrare i blocchi | 4 |
| `A88PR.Ꞻ` | Arredo 3D di Eldora: incudine | Già nei dati: modello `tabella/A88PR.Ꞻ`. Registrare i blocchi | 4 |
| `A88PR.Ꞿ` | Arredo 3D di Eldora: stele con iscrizione | Già nei dati: modello `tabella/A88PR.Ꞿ`. Registrare i blocchi | 4 |
| `A88PR.Ꞔ` | Arredo 3D di Eldora: scaffale dell'Archivio | Già nei dati: modello `tabella/A88PR.Ꞔ`. Registrare i blocchi | 4 |
| `A88PR.Ꞗ` | Arredo 3D di Eldora: macerie | Già nei dati: modello `tabella/A88PR.Ꞗ`. Registrare i blocchi | 4 |
| `A88PR.Ꟁ` | Arredo 3D di Eldora: braciere blu | Un momento è nei dati (modello `tabella/A88PR.Ꟁ`). Registrare i blocchi | 4 |
| `A88PR.Ꟃ` | Arredo 3D di Eldora: statua del Primo Re (la gemma si accende dal passo 7 dell'Atto II) (legge a2Fix(), che crea lo stato dell'Atto II se manca) | Già nei dati: modello `tabella/A88PR.Ꟃ`. Registrare i blocchi nei due stati, prima e dopo il passo 7 | 4 |
| `A88PR.Ꞽ` | Arredo 3D di Eldora: mura del palazzo | Già nei dati: modello `tabella/A88PR.Ꞽ`. Registrare i blocchi | 4 |
| `A88PR.Ꞛ` | Arredo 3D di Eldora: torre con la fiamma | Un momento è nei dati (modello `tabella/A88PR.Ꞛ`). Registrare i blocchi | 4 |
| `A88PR.Ꞝ` | Arredo 3D di Eldora: fuoco da campo | Un momento è nei dati (modello `tabella/A88PR.Ꞝ`). Registrare i blocchi | 4 |
| `A88PR.Ꞟ` | Arredo 3D di Eldora: tenda | Già nei dati: modello `tabella/A88PR.Ꞟ`. Registrare i blocchi | 4 |
| `ALMOD.stA` | Stendardo di Aldoria in una delle versioni: Aldric (blu e oro), Malakar (viola e argento), strappato | Esportare i tre modelli | 3 |
| `ALMOD.stM` | Stendardo di Aldoria in una delle versioni: Aldric (blu e oro), Malakar (viola e argento), strappato | Esportare i tre modelli | 3 |
| `ALMOD.stS` | Stendardo di Aldoria in una delle versioni: Aldric (blu e oro), Malakar (viola e argento), strappato | Esportare i tre modelli | 3 |
| `ALMOD.manifesto` | Oggetti di Aldoria appesi o scritti: manifesto, occhio dipinto, memoriale, nomi dei caduti; specchiati lungo y, alcuni cambiano con la fase alF() | Esportare un modello per ogni fase della storia | 4 |
| `ALMOD.fiori` | Fiori, candele, macerie, carro e torre rotta: il modello di base allungato in altezza (fiori e torre rotta per 3, carro per 2,4, candele e macerie per 2,2); fiori e candele secondo e.tanti | Esportare per i valori di «tanti» usati da alDeco e non riapplicare la scala | 4 |
| `ALMOD.oro` | Drappo dorato, palco, statua in piazza, libro del fiume (che respira con t) | Esportare i modelli; il libro con t=0 | 4 |
| `ALMOD.palco` | Drappo dorato, palco, statua in piazza, libro del fiume (che respira con t) | Esportare i modelli; il libro con t=0 | 4 |
| `ALMOD.candele` | Fiori, candele, macerie, carro e torre rotta: il modello di base allungato in altezza (fiori e torre rotta per 3, carro per 2,4, candele e macerie per 2,2); fiori e candele secondo e.tanti | Esportare per i valori di «tanti» usati da alDeco e non riapplicare la scala | 4 |
| `ALMOD.occhio` | Oggetti di Aldoria appesi o scritti: manifesto, occhio dipinto, memoriale, nomi dei caduti; specchiati lungo y, alcuni cambiano con la fase alF() | Esportare un modello per ogni fase della storia | 4 |
| `ALMOD.statua` | Drappo dorato, palco, statua in piazza, libro del fiume (che respira con t) | Esportare i modelli; il libro con t=0 | 4 |
| `ALMOD.memoriale` | Oggetti di Aldoria appesi o scritti: manifesto, occhio dipinto, memoriale, nomi dei caduti; specchiati lungo y, alcuni cambiano con la fase alF() | Esportare un modello per ogni fase della storia | 4 |
| `ALMOD.nomi` | Oggetti di Aldoria appesi o scritti: manifesto, occhio dipinto, memoriale, nomi dei caduti; specchiati lungo y, alcuni cambiano con la fase alF() | Esportare un modello per ogni fase della storia | 4 |
| `ALMOD.impalcatura` | Impalcatura del cantiere: pali e tavole costruiti sulle misure w e h dell'edificio | Rifare come funzione in GDScript sulle misure dell'edificio | 4 |
| `ALMOD.maceria` | Fiori, candele, macerie, carro e torre rotta: il modello di base allungato in altezza (fiori e torre rotta per 3, carro per 2,4, candele e macerie per 2,2); fiori e candele secondo e.tanti | Esportare per i valori di «tanti» usati da alDeco e non riapplicare la scala | 4 |
| `ALMOD.carro` | Fiori, candele, macerie, carro e torre rotta: il modello di base allungato in altezza (fiori e torre rotta per 3, carro per 2,4, candele e macerie per 2,2); fiori e candele secondo e.tanti | Esportare per i valori di «tanti» usati da alDeco e non riapplicare la scala | 4 |
| `ALMOD.torre_rotta` | Fiori, candele, macerie, carro e torre rotta: il modello di base allungato in altezza (fiori e torre rotta per 3, carro per 2,4, candele e macerie per 2,2); fiori e candele secondo e.tanti | Esportare per i valori di «tanti» usati da alDeco e non riapplicare la scala | 4 |
| `ALMOD.crepa` | Crepa grigio scura nel terreno: cinque segmenti sottili a zigzag; e.r (caso) sposta lo zigzag e oltre 0,5 aggiunge un ramo di traverso | Esportare per r 0; 0,5; 1 | 4 |
| `ALMOD.libro` | Drappo dorato, palco, statua in piazza, libro del fiume (che respira con t) | Esportare i modelli; il libro con t=0 | 4 |
| `AM718.mucca` | Animale fatto da mBeast o mBird: il colore è facoltativo (cavallo: colore e criniera) (funziona anche senza argomenti; la lista ha anche le proprietà g, rg, kind, top) | Chiamare senza argomenti per il modello base; il colore diventa un parametro del materiale | 3 |
| `AM718.pecora` | Animale fatto da mBeast o mBird: il colore è facoltativo (cavallo: colore e criniera) (funziona anche senza argomenti; la lista ha anche le proprietà g, rg, kind, top) | Chiamare senza argomenti per il modello base; il colore diventa un parametro del materiale | 3 |
| `AM718.maiale` | Animale fatto da mBeast o mBird: il colore è facoltativo (cavallo: colore e criniera) (funziona anche senza argomenti; la lista ha anche le proprietà g, rg, kind, top) | Chiamare senza argomenti per il modello base; il colore diventa un parametro del materiale | 3 |
| `AM718.gatto` | Animale fatto da mBeast o mBird: il colore è facoltativo (cavallo: colore e criniera) (funziona anche senza argomenti; la lista ha anche le proprietà g, rg, kind, top) | Chiamare senza argomenti per il modello base; il colore diventa un parametro del materiale | 3 |
| `AM718.cavallo` | Animale fatto da mBeast o mBird: il colore è facoltativo (cavallo: colore e criniera) (funziona anche senza argomenti; la lista ha anche le proprietà g, rg, kind, top) | Chiamare senza argomenti per il modello base; il colore diventa un parametro del materiale | 3 |
| `AM718.gallina` | Animale fatto da mBeast o mBird: il colore è facoltativo (cavallo: colore e criniera) (funziona anche senza argomenti; la lista ha anche le proprietà g, rg, kind, top) | Chiamare senza argomenti per il modello base; il colore diventa un parametro del materiale | 3 |
| `AM718.gabbiano` | Gabbiano fatto da mBird (la lista ha anche le proprietà g, rg, kind, top) | Già nei dati: modello `personaggio/gabbiano`. Esportare blocchi e gruppi di pose | 4 |
| `ANM.mucca` | Modello dell'animale con i suoi colori di partenza (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/mucca`. Esportare blocchi e gruppi di pose; scheletro semplice in Godot | 3 |
| `ANM.pecora` | Modello dell'animale con i suoi colori di partenza (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/pecora`. Esportare blocchi e gruppi di pose; scheletro semplice in Godot | 3 |
| `ANM.maiale` | Modello dell'animale con i suoi colori di partenza (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/maiale`. Esportare blocchi e gruppi di pose; scheletro semplice in Godot | 3 |
| `ANM.gabbiano` | Modello dell'animale con i suoi colori di partenza (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/gabbiano`. Esportare blocchi e gruppi di pose; scheletro semplice in Godot | 3 |
| `ANM.cavallo` | Cavallo marrone, e altri due mantelli (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/cavallo`. Un modello solo con tre colori | 5 |
| `ANM.cavallo2` | Cavallo marrone, e altri due mantelli (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/cavallo2`. Un modello solo con tre colori | 5 |
| `ANM.cavallo3` | Cavallo marrone, e altri due mantelli (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `personaggio/cavallo3`. Un modello solo con tre colori | 5 |
| `ANM.gallina` | Modello dell'animale con i suoi colori di partenza (la lista ha anche le proprietà g (perni), rg, kind, top: JSON.stringify le perde) | Già nei dati: modello `tabella/ANM.gallina()`. Esportare blocchi e gruppi di pose; scheletro semplice in Godot | 3 |
| `ARM8.w.kat` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.sci` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.mzc` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.fla` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.hal` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.gsw` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.stc` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.bip` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.wrh` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.run` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.drl` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.w.gla` | Modello di una delle dodici armi nuove; l'argomento è il colore della rarità | Chiamare con un colore segnaposto e trasformarlo in un materiale «rarità» | 3 |
| `ARM8.c.cgua` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.cgil` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.ccol` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.ctem` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.ccam` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.cpor` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.cocc` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.c.cleg` | Modello di una delle otto corazze di divisa (guardia, gilda, collegio, tempio, campagna, porto, occhio, legione) | Come sopra, sull'osso del busto | 3 |
| `ARM8.h.hgua` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.hgil` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.hcol` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.htem` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.hcam` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.hpor` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.hocc` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.h.hleg` | Modello di uno degli otto copricapi di divisa | Come sopra, sull'osso della testa | 3 |
| `ARM8.s.tor` | Modello di uno dei sei scudi (torre, rotondo, chiodato, araldico, drago, cristallo) | Come sopra, sull'osso della mano sinistra | 3 |
| `ARM8.s.rot` | Modello di uno dei sei scudi (torre, rotondo, chiodato, araldico, drago, cristallo) | Come sopra, sull'osso della mano sinistra | 3 |
| `ARM8.s.chi` | Modello di uno dei sei scudi (torre, rotondo, chiodato, araldico, drago, cristallo) | Come sopra, sull'osso della mano sinistra | 3 |
| `ARM8.s.ara` | Modello di uno dei sei scudi (torre, rotondo, chiodato, araldico, drago, cristallo) | Come sopra, sull'osso della mano sinistra | 3 |
| `ARM8.s.dra` | Modello di uno dei sei scudi (torre, rotondo, chiodato, araldico, drago, cristallo) | Come sopra, sull'osso della mano sinistra | 3 |
| `ARM8.s.cri` | Modello di uno dei sei scudi (torre, rotondo, chiodato, araldico, drago, cristallo) | Come sopra, sull'osso della mano sinistra | 3 |
| `BIO.forest.build` | Mette i luoghi fatti a mano: Elmwood: lago e ruscello col ponte, radura, cerchio di pietre, capanna del cacciatore, accampamento goblin, tana del Troll, cerchio delle fate | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare la mappa già generata dal gioco (il seme è fisso, «bioma\|zona\|7.12») | 3 |
| `BIO.forest.fill` | Riempie ogni casella libera: sceglie albero, cespuglio, roccia o prato con due strati di rumore | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Compreso nella mappa esportata | 3 |
| `BIO.desert.build` | Mette i luoghi fatti a mano: Deserto: oasi con tenda, carovana, Piramide di Khem, città sepolta, necropoli, ossa giganti | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare la mappa già generata dal gioco (il seme è fisso, «bioma\|zona\|7.12») | 4 |
| `BIO.desert.fill` | Riempie ogni casella libera: dune, cactus e rocce dove il rumore è alto | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Compreso nella mappa esportata | 4 |
| `BIO.peaks.build` | Mette i luoghi fatti a mano: Picchi Gelidi: lago ghiacciato, baita, villaggio di ghiaccio, grotte di cristallo, bocca della Fucina, santuario, tana del drago | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare la mappa già generata dal gioco (il seme è fisso, «bioma\|zona\|7.12») | 4 |
| `BIO.peaks.fill` | Riempie ogni casella libera: rocce, abeti innevati e ghiaccio secondo il rumore | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Compreso nella mappa esportata | 4 |
| `BST.baita` | Disegna una casella di un edificio dei biomi: baita di tronchi, tenda a strisce, casa di ghiaccio (x, y, caso h, edificio b) | Già nei dati: le case intere sono in `world/geometry/`. Registrare i blocchi per ogni casella dell'edificio e farne un modello | 4 |
| `BST.tenda` | Disegna una casella di un edificio dei biomi: baita di tronchi, tenda a strisce, casa di ghiaccio (x, y, caso h, edificio b) | Già nei dati: le case intere sono in `world/geometry/`. Registrare i blocchi per ogni casella dell'edificio e farne un modello | 4 |
| `BST.gelo` | Disegna una casella di un edificio dei biomi: baita di tronchi, tenda a strisce, casa di ghiaccio (x, y, caso h, edificio b) | Già nei dati: le case intere sono in `world/geometry/`. Registrare i blocchi per ogni casella dell'edificio e farne un modello | 4 |
| `CITMOD[0]` | Felicità dei cittadini data da stagione e tempo (stagione f, tempo f, +3 con il sereno) e la frase di lamentela | Regola in GDScript; numeri da SSN e WXT, due frasi da portare | 7 |
| `CITMOD[1]` | Festa d'autunno: +10 di felicità la domenica (ora UTC) | Regola in GDScript | 7 |
| `CRGEM[0].go` | La gemma Rubino avvia la Modalità Storia | Voce del menu principale | 3 |
| `CRGEM[1].go` | La gemma di Tomorrow: avvia la modalità; è chiusa finché non si è finita la Storia (unl55) | Voce del menu, con lo sblocco letto dal salvataggio | 7 |
| `CRGEM[1].lock` | La gemma di Tomorrow: avvia la modalità; è chiusa finché non si è finita la Storia (unl55) | Voce del menu, con lo sblocco letto dal salvataggio | 7 |
| `CRGEM[2].go` | Gemma riservata: non fa niente ed è sempre chiusa | Da decidere se mostrarla ancora | 3 |
| `CRGEM[2].lock` | Gemma riservata: non fa niente ed è sempre chiusa | Da decidere se mostrarla ancora | 3 |
| `CRGEM[3].go` | Avvia la modalità «parco» (Voxelia Studio) | Voce del menu | 8 |
| `CRGEM[4].go` | Apre Voxelia Mondi, i mondi della community | Voce del menu | 8 |
| `CRGEM[5].go` | Rivede l'introduzione oppure apre l'elenco dei filmati | Voce del menu: galleria dei filmati | 4 |
| `CRGEM[5].alt[0][1]` | Rivede l'introduzione oppure apre l'elenco dei filmati | Voce del menu: galleria dei filmati | 4 |
| `CRGEM[5].alt[1][1]` | Rivede l'introduzione oppure apre l'elenco dei filmati | Voce del menu: galleria dei filmati | 4 |
| `EDIL.sign` | Modello fisso di un oggetto dell'editor: cartello, letto, punto di partenza | Già nei dati: modello `studio-oggetto/sign`. Esportare i blocchi | 8 |
| `EDIL.note` | Foglio che galleggia (altezza sin(t·3)·2) (il risultato cambia con t) | Già nei dati: modello `studio-oggetto/note`. Esportare con t=0, movimento rifatto | 8 |
| `EDIL.gem` | Gemma e luce colorate che galleggiano | Esportare con un colore segnaposto e t=0 | 8 |
| `EDIL.bed` | Modello fisso di un oggetto dell'editor: cartello, letto, punto di partenza | Già nei dati: modello `studio-oggetto/bed`. Esportare i blocchi | 8 |
| `EDIL.light` | Gemma e luce colorate che galleggiano | Esportare con un colore segnaposto e t=0 | 8 |
| `EDIL.lever` | Leva: la posizione dell'asta dipende da accesa o spenta | Esportare i due stati | 8 |
| `EDIL.trig` | Zona invisibile che fa scattare un evento: lista vuota | Già nei dati: una lista vuota. Area3D senza modello | 8 |
| `EDIL.spawn` | Modello fisso di un oggetto dell'editor: cartello, letto, punto di partenza | Già nei dati: modello `studio-oggetto/spawn`. Esportare i blocchi | 8 |
| `EWAL[0].f` | Disegna una casella di muro dello stile «pietra a muschio» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[0].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[1].f` | Disegna una casella di muro dello stile «mura merlate» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[1].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[2].f` | Disegna una casella di muro dello stile «mattoni» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[2].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[3].f` | Disegna una casella di muro dello stile «assi di legno» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[3].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[4].f` | Disegna una casella di muro dello stile «parete d'interno» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[4].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[5].f` | Disegna una casella di muro dello stile «roccia irregolare» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[5].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[6].f` | Disegna una casella di muro dello stile «pietra di cripta» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[6].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[7].f` | Disegna una casella di muro dello stile «siepe» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[7].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[8].f` | Disegna una casella di muro dello stile «alberi fitti» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[8].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[9].f` | Disegna una casella di muro dello stile «abeti innevati» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `studio-muro/abeti`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[10].f` | Disegna una casella di muro dello stile «cactus e dune» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[10].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[11].f` | Disegna una casella di muro dello stile «scogliera» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[11].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[12].f` | Disegna una casella di muro dello stile «ghiaccio» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[12].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[13].f` | Disegna una casella di muro dello stile «cristalli» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[13].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[14].f` | Disegna una casella di muro dello stile «palizzata» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `studio-muro/palizzata`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[15].f` | Disegna una casella di muro dello stile «ossidiana» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[15].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[16].f` | Disegna una casella di muro dello stile «oro» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[16].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[17].f` | Disegna una casella di muro dello stile «roccia lavica» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[17].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[18].f` | Disegna una casella di muro dello stile «muretto basso» (x, y, caso h da 0 a 1, colore c) | Già nei dati: modello `tabella/EWAL[18].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[19].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[19].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[20].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[20].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[21].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[21].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[22].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[22].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[23].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[23].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[24].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[24].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[25].f` | Muro dei dungeon con gli ornamenti del tema (funzione wallOrn); il tema è un valore catturato, diverso per ognuno dei sette stili (cattura il tema th) | Già nei dati: modello `tabella/EWAL[25].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata, il testo della funzione da solo non dice il tema | 4 |
| `EWAL[26].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[26].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[27].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[27].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[28].f` | Muro in rovina: altezza irregolare, con una pietra in più sopra i muri alti (h oltre 0,6) | Già nei dati: modello `tabella/EWAL[28].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 4 |
| `EWAL[29].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[29].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[30].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[30].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[31].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[31].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[32].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[32].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[33].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[33].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[34].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[34].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[35].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[35].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[36].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[36].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[37].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[37].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[38].f` | Muro in rovina: altezza irregolare, con una pietra in più sopra i muri alti (h oltre 0,6) | Già nei dati: modello `tabella/EWAL[38].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 4 |
| `EWAL[39].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[39].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[40].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[40].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[41].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[41].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[42].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[42].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[43].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[43].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[44].f` | Mura di zona ed edifici: stesso muro con altezza diversa, catturata per ogni stile (cattura l'altezza wh) | Già nei dati: modello `tabella/EWAL[44].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary; va chiamata per avere l'altezza | 8 |
| `EWAL[45].f` | Torre angolare, più larga della casella, con merli | Già nei dati: modello `tabella/EWAL[45].f`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 3 |
| `EWAL[46].f` | Tribuna del Colosseo a gradoni con gli spettatori | Un momento è nei dati (modello `tabella/EWAL[46].f`). Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 4 |
| `EWAL[47].f` | Cancellata di ferro | Già nei dati: modello `studio-muro/cancellata`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `EWAL[48].f` | Staccionata di legno | Già nei dati: modello `studio-muro/staccionata`. Le forme che il caso può dare sono in `$variants`: farne le varianti in MeshLibrary | 8 |
| `FILMS.giuramento.L[2].fx` | Scintille viola attorno a Malakar quando compare (legge la posizione dell'attore) | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.forgia.L[0].fx` | Forgia della Corona: sei gemme in spirale che si uniscono, occhi rossi con bagliore per un attimo, portale viola che si apre | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.forgia.L[0].flash` | Lampo quando le gemme si toccano (6,4 s) e velo rosso mentre compaiono gli occhi (3,6-4,8 s) | Tracce di animazione | 4 |
| `FILMS.forgia.L[1].act[1].L` | Due occhi rossi che si accendono un attimo sul volto del Re con la Corona | Già nei dati: modello `filmato/attore_occhi_forgia1`. Esportare i due blocchi luminosi | 4 |
| `FILMS.forgia.L[1].act[1].al` | Gli occhi si vedono solo tra 3,6 e 4,8 secondi | Traccia di visibilità | 4 |
| `FILMS.forgia.L[1].act[2].L` | La Corona che gira e scende sulla testa del Re (altezza da 70 a RECZ) | Modello della Corona con animazione di posizione | 4 |
| `FILMS.forgia.L[1].tint` | Lampo quando le gemme si toccano (6,4 s) e velo rosso mentre compaiono gli occhi (3,6-4,8 s) | Tracce di animazione | 4 |
| `FILMS.forgia.L[1].fx` | Forgia della Corona: sei gemme in spirale che si uniscono, occhi rossi con bagliore per un attimo, portale viola che si apre | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.forgia.L[2].fx` | Forgia della Corona: sei gemme in spirale che si uniscono, occhi rossi con bagliore per un attimo, portale viola che si apre | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.caduta.L[0].flash` | Lampi regolari e scossa nei primi 4 secondi | Tracce di animazione | 4 |
| `FILMS.caduta.L[0].shake` | Lampi regolari e scossa nei primi 4 secondi | Tracce di animazione | 4 |
| `FILMS.caduta.L[0].act[0].zf` | Malakar sprofonda di 6 dal terzo secondo | Traccia di altezza | 4 |
| `FILMS.caduta.L[1].fx` | Fumo nero e scintille viola che escono dal corpo di Malakar mentre si dissolve | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.caduta.L[2].fx` | Fumo nero e scintille viola che escono dal corpo di Malakar mentre si dissolve | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.campione.L[0].over` | Coriandoli della festa | Particelle a schermo | 4 |
| `FILMS.campione.L[1].over` | Coriandoli della festa | Particelle a schermo | 4 |
| `FILMS.campione.L[2].act[1].L` | La Corona con una luce rossa | Modello della Corona, materiale rosso | 4 |
| `FILMS.campione.L[2].fx` | Bagliore rosso che pulsa dietro il Re e una scossa leggera (2,6-5,5 s): qualcosa sotto si muove | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.campione.L[3].shake` | Bagliore rosso che pulsa dietro il Re e una scossa leggera (2,6-5,5 s): qualcosa sotto si muove | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.settimo.L[0].act[0].kneel` | L'eroe si inginocchia dopo 3,4 secondi | Cambio di animazione a tempo | 4 |
| `FILMS.settimo.L[0].act[1].L` | Il settimo frammento che si alza da terra (f7L) | Modello del frammento con altezza animata | 4 |
| `FILMS.settimo.L[0].act[2].L` | Il panno nero aperto da cui esce il frammento | Già nei dati: modello `filmato/attore_panno_settimo0`. Esportare i blocchi | 4 |
| `FILMS.settimo.L[0].fx` | Bagliore rosso attorno al settimo frammento e scossa a 5,5 s | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.settimo.L[0].shake` | Bagliore rosso attorno al settimo frammento e scossa a 5,5 s | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.verita.L[3].flash` | Piccoli lampi a tempo con i colpi sui cancelli chiusi, velo rosso che pulsa, lampo e scossa quando la Corona si spezza (4,5 s) | Tracce di animazione | 4 |
| `FILMS.verita.L[4].tint` | Piccoli lampi a tempo con i colpi sui cancelli chiusi, velo rosso che pulsa, lampo e scossa quando la Corona si spezza (4,5 s) | Tracce di animazione | 4 |
| `FILMS.verita.L[4].flash` | Piccoli lampi a tempo con i colpi sui cancelli chiusi, velo rosso che pulsa, lampo e scossa quando la Corona si spezza (4,5 s) | Tracce di animazione | 4 |
| `FILMS.verita.L[4].shake` | Piccoli lampi a tempo con i colpi sui cancelli chiusi, velo rosso che pulsa, lampo e scossa quando la Corona si spezza (4,5 s) | Tracce di animazione | 4 |
| `FILMS.verita.L[4].act[2].L` | La Corona fino a 4,6 s, poi niente | Modello nascosto all'esplosione | 4 |
| `FILMS.verita.L[4].fx` | La Corona va in pezzi: bagliore, poi sei schegge che volano via | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.arresto.L[0].act[2].L` | Il settimo frammento che oscilla in aria | Modello del frammento animato | 4 |
| `FILMS.arresto.L[0].fx` | Bagliore rosso dietro il Re | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.verofinale.L[0].flash` | Lampo e scossa che si spengono nei primi 3,5 secondi | Tracce di animazione | 4 |
| `FILMS.verofinale.L[0].shake` | Lampo e scossa che si spengono nei primi 3,5 secondi | Tracce di animazione | 4 |
| `FILMS.verofinale.L[0].fx` | Vero finale: crollo dell'Abominio (fAboFall), Corona che scende sulla testa di Malakar buono, scintille e luce calda della fucina | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.verofinale.L[3].act[1].L` | Mazzo di fiori che Malakar lascia davanti al cancello di Aldoria Vecchia | Già nei dati: modello `filmato/attore_fi_verofinale3`. Esportare i blocchi | 4 |
| `FILMS.verofinale.L[4].fx` | Vero finale: crollo dell'Abominio (fAboFall), Corona che scende sulla testa di Malakar buono, scintille e luce calda della fucina | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.verofinale.L[4].over` | Coriandoli dopo l'incoronazione (4,2 s) | Particelle a schermo | 4 |
| `FILMS.verofinale.L[5].act[1].L` | La Corona sull'incudine che perde una gemma ogni 0,7 secondi | Sei gemme staccate una alla volta | 4 |
| `FILMS.verofinale.L[5].fx` | Vero finale: crollo dell'Abominio (fAboFall), Corona che scende sulla testa di Malakar buono, scintille e luce calda della fucina | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.tempesta.L[1].flash` | Lampi e avvicinamento delle due navi (mex: da 0 a 3,2 caselle); un lampo usa un inizio e una durata catturati | Tracce di animazione delle navi; chiamare per campionare il lampo | 4 |
| `FILMS.tempesta.L[2].mex` | Lampi e avvicinamento delle due navi (mex: da 0 a 3,2 caselle); un lampo usa un inizio e una durata catturati | Tracce di animazione delle navi; chiamare per campionare il lampo | 4 |
| `FILMS.tempesta.L[2].flash` | Lampi e avvicinamento delle due navi (mex: da 0 a 3,2 caselle); un lampo usa un inizio e una durata catturati | Tracce di animazione delle navi; chiamare per campionare il lampo | 4 |
| `FILMS.tempesta.L[3].mex` | Lampi e avvicinamento delle due navi (mex: da 0 a 3,2 caselle); un lampo usa un inizio e una durata catturati | Tracce di animazione delle navi; chiamare per campionare il lampo | 4 |
| `FILMS.arrembaggio.L[0].mex` | Navi affiancate (3,2 caselle) e corda che segue l'eroe nel salto | Corda come linea tra due punti | 4 |
| `FILMS.arrembaggio.L[0].act[0].p` | Volo dell'eroe da una nave all'altra: posizione e altezza a parabola tra 1,4 e 4 s | Animazione di traiettoria | 4 |
| `FILMS.arrembaggio.L[0].act[0].zf` | Volo dell'eroe da una nave all'altra: posizione e altezza a parabola tra 1,4 e 4 s | Animazione di traiettoria | 4 |
| `FILMS.arrembaggio.L[0].fx` | Navi affiancate (3,2 caselle) e corda che segue l'eroe nel salto | Corda come linea tra due punti | 4 |
| `FILMS.tesoro.L[0].fx` | Scintille d'oro a spirale e luce sul tesoro nella stiva | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.ricordo.L[0].sfx` | Suoni a comando: rintocchi della campana (3, 4 e 7) e grido finale (effetto collaterale: suona) | Traccia audio nell'AnimationPlayer | 4 |
| `FILMS.ricordo.L[0].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.ricordo.L[1].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.ricordo.L[2].sfx` | Suoni a comando: rintocchi della campana (3, 4 e 7) e grido finale (effetto collaterale: suona) | Traccia audio nell'AnimationPlayer | 4 |
| `FILMS.ricordo.L[2].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.ricordo.L[3].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.ricordo.L[4].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.ricordo.L[5].shake` | Scossa tra 1,5 e 6 secondi durante l'incendio | Traccia di animazione | 4 |
| `FILMS.ricordo.L[5].sfx` | Suoni a comando: rintocchi della campana (3, 4 e 7) e grido finale (effetto collaterale: suona) | Traccia audio nell'AnimationPlayer | 4 |
| `FILMS.ricordo.L[5].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.ricordo.L[6].fx` | Il ricordo di Aldoria Vecchia: nebbia verde dal pozzo, campana che suona, incendio; regola le variabili VVFOG e VVBELL | Nebbia volumetrica, fuoco e campana animata | 4 |
| `FILMS.tw_intro.L[0].fx` | Corona di Tomorrow (twCrownFx) e mondo che si dissolve in blocchi (twDissolveFx) | Particelle e luci di Godot con gli stessi tempi | 7 |
| `FILMS.tw_intro.L[1].shake` | Esplosione a 2,5 s, sbiancamento lento e luce dell'alba a tutto schermo nell'ultima scena | Tracce di animazione e cielo all'alba | 7 |
| `FILMS.tw_intro.L[1].flash` | Esplosione a 2,5 s, sbiancamento lento e luce dell'alba a tutto schermo nell'ultima scena | Tracce di animazione e cielo all'alba | 7 |
| `FILMS.tw_intro.L[2].tint` | Esplosione a 2,5 s, sbiancamento lento e luce dell'alba a tutto schermo nell'ultima scena | Tracce di animazione e cielo all'alba | 7 |
| `FILMS.tw_intro.L[2].fx` | Corona di Tomorrow (twCrownFx) e mondo che si dissolve in blocchi (twDissolveFx) | Particelle e luci di Godot con gli stessi tempi | 7 |
| `FILMS.tw_intro.L[4].flash` | Esplosione a 2,5 s, sbiancamento lento e luce dell'alba a tutto schermo nell'ultima scena | Tracce di animazione e cielo all'alba | 7 |
| `FILMS.tw_intro.L[9].tint` | Esplosione a 2,5 s, sbiancamento lento e luce dell'alba a tutto schermo nell'ultima scena | Tracce di animazione e cielo all'alba | 7 |
| `FILMS.tw_intro.L[9].over` | Esplosione a 2,5 s, sbiancamento lento e luce dell'alba a tutto schermo nell'ultima scena | Tracce di animazione e cielo all'alba | 7 |
| `FILMS.f7_scomponi.L[2].act[0].zf` | L'eroe galleggia (altezza 8 più o meno 3) | Traccia di altezza | 4 |
| `FILMS.vv_prologo.L[0].act[1].L` | L'uomo senza forma: sceglie una delle dodici pose di SFORMA cinque volte al secondo | Dodici pose da SFORMA a 5 al secondo | 4 |
| `FILMS.vv_prologo.L[1].fx` | Guerra delle realtà (vvWarFx): isole, soldati, poi armi, infine spegnimento e ombra | Scena con le isole di VVISOLE | 4 |
| `FILMS.vv_prologo.L[2].fx` | Guerra delle realtà (vvWarFx): isole, soldati, poi armi, infine spegnimento e ombra | Scena con le isole di VVISOLE | 4 |
| `FILMS.vv_prologo.L[3].fx` | Guerra delle realtà (vvWarFx): isole, soldati, poi armi, infine spegnimento e ombra | Scena con le isole di VVISOLE | 4 |
| `FILMS.vv_prologo.L[4].act[1].L` | L'uomo senza forma: sceglie una delle dodici pose di SFORMA cinque volte al secondo | Dodici pose da SFORMA a 5 al secondo | 4 |
| `FILMS.prologo.L[1].fx` | Corona e schegge del prologo: Corona che gira (scene 1-3, nell'ultima con scintille viola) e tre schegge che cadono a terra con il colore della gemma | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.prologo.L[2].fx` | Corona e schegge del prologo: Corona che gira (scene 1-3, nell'ultima con scintille viola) e tre schegge che cadono a terra con il colore della gemma | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.prologo.L[3].fx` | Corona e schegge del prologo: Corona che gira (scene 1-3, nell'ultima con scintille viola) e tre schegge che cadono a terra con il colore della gemma | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.prologo.L[4].shake` | Scosse e lampo del prologo: crollo (secondi 2-3), esplosione della Corona (2,4-3,6) e impatto delle schegge (1,5-1,9) | Tracce di animazione della telecamera e della luce | 3 |
| `FILMS.prologo.L[5].shake` | Scosse e lampo del prologo: crollo (secondi 2-3), esplosione della Corona (2,4-3,6) e impatto delle schegge (1,5-1,9) | Tracce di animazione della telecamera e della luce | 3 |
| `FILMS.prologo.L[5].flash` | Scosse e lampo del prologo: crollo (secondi 2-3), esplosione della Corona (2,4-3,6) e impatto delle schegge (1,5-1,9) | Tracce di animazione della telecamera e della luce | 3 |
| `FILMS.prologo.L[5].over` | Cielo che si squarcia sopra la scena dal secondo 2,5 (f814Sky) | Effetto a schermo intero | 3 |
| `FILMS.prologo.L[6].fx` | Corona e schegge del prologo: Corona che gira (scene 1-3, nell'ultima con scintille viola) e tre schegge che cadono a terra con il colore della gemma | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.prologo.L[6].shake` | Scosse e lampo del prologo: crollo (secondi 2-3), esplosione della Corona (2,4-3,6) e impatto delle schegge (1,5-1,9) | Tracce di animazione della telecamera e della luce | 3 |
| `FILMS.prologo.L[7].fx` | Corona e schegge del prologo: Corona che gira (scene 1-3, nell'ultima con scintille viola) e tre schegge che cadono a terra con il colore della gemma | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.prologo.L[7].shake` | Scosse e lampo del prologo: crollo (secondi 2-3), esplosione della Corona (2,4-3,6) e impatto delle schegge (1,5-1,9) | Tracce di animazione della telecamera e della luce | 3 |
| `FILMS.prologo.L[8].fx` | Corona e schegge del prologo: Corona che gira (scene 1-3, nell'ultima con scintille viola) e tre schegge che cadono a terra con il colore della gemma | Particelle e luci di Godot con gli stessi tempi | 3 |
| `FILMS.prologo.L[8].shake` | Scosse e lampo del prologo: crollo (secondi 2-3), esplosione della Corona (2,4-3,6) e impatto delle schegge (1,5-1,9) | Tracce di animazione della telecamera e della luce | 3 |
| `FILMS.prologo.L[9].act[4].L` | Muro che si alza blocco dopo blocco (fWallUp) | Muro animato dal basso | 3 |
| `FILMS.a1_mk1.L[0].fx` | Scintille viola o azzurre nel punto dove compare Malakar, nei tre incontri dell'Atto I | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a1_mk1.L[1].fx` | Scintille viola o azzurre nel punto dove compare Malakar, nei tre incontri dell'Atto I | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a1_mk2.L[1].fx` | Scintille viola o azzurre nel punto dove compare Malakar, nei tre incontri dell'Atto I | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a1_mk3.L[1].fx` | Scintille viola o azzurre nel punto dove compare Malakar, nei tre incontri dell'Atto I | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.ciamb_divorato.L[1].shake` | Scossa mentre l'Abominio divora il Ciambellano | Traccia di animazione | 4 |
| `FILMS.verofinale_a.L[0].flash` | Lampo e scossa che si spengono nei primi 3,5 secondi | Tracce di animazione | 4 |
| `FILMS.verofinale_a.L[0].shake` | Lampo e scossa che si spengono nei primi 3,5 secondi | Tracce di animazione | 4 |
| `FILMS.verofinale_a.L[0].fx` | Vero finale: crollo dell'Abominio (fAboFall), Corona che scende sulla testa di Malakar buono, scintille e luce calda della fucina | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.verofinale_b.L[0].act[1].L` | Mazzo di fiori che Malakar lascia davanti al cancello di Aldoria Vecchia | Già nei dati: modello `filmato/attore_fi_verofinale3`. Esportare i blocchi | 4 |
| `FILMS.verofinale_b.L[1].fx` | Vero finale: crollo dell'Abominio (fAboFall), Corona che scende sulla testa di Malakar buono, scintille e luce calda della fucina | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.verofinale_b.L[1].over` | Coriandoli dopo l'incoronazione (4,2 s) | Particelle a schermo | 4 |
| `FILMS.verofinale_b.L[2].act[1].L` | La Corona sull'incudine che perde una gemma ogni 0,7 secondi | Sei gemme staccate una alla volta | 4 |
| `FILMS.verofinale_b.L[2].fx` | Vero finale: crollo dell'Abominio (fAboFall), Corona che scende sulla testa di Malakar buono, scintille e luce calda della fucina | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.kd_scoperto.L[0].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[0].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[0].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[0].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[1].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[1].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[1].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[1].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[1].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_scoperto.L[2].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[2].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[2].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[2].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[2].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_scoperto.L[3].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[3].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[3].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[3].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[3].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_scoperto.L[4].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[4].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[4].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[4].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_scoperto.L[4].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_arresto.L[0].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[0].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[0].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[0].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[0].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_arresto.L[1].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[1].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[1].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[1].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[1].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_arresto.L[1].act[6].L` | Carlo, l'investigatore che dà la caccia al Killer Dragon (carloL) (la lista ha la proprietà rg) | Già nei dati: modello `personaggio/carlo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_arresto.L[2].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[2].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[2].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[2].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_arresto.L[2].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_arresto.L[2].act[6].L` | Carlo, l'investigatore che dà la caccia al Killer Dragon (carloL) (la lista ha la proprietà rg) | Già nei dati: modello `personaggio/carlo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_libero.L[0].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[0].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[0].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[0].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[0].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_libero.L[1].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[1].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[1].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[1].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[1].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_libero.L[2].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[2].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[2].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_libero.L[2].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[0].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[0].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[0].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[0].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[0].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.kd_ko.L[1].act[0].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr0_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[1].act[1].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr1_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[1].act[2].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr2_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[1].act[3].L` | Arredi della stanza del Killer Dragon presi da KDR (tavolo, vassoio, lampada, foto); quale arredo è un valore catturato (cattura il nome dell'arredo; la lista ha la proprietà __iso) | Già nei dati: modello `filmato/attore_kdr3_kd_scoperto0`. Esportare chiamando la funzione; bastano i modelli di KDR ai posti dell'attore | 4 |
| `FILMS.kd_ko.L[1].act[5].L` | Teo, il Killer Dragon, con il giaccone chiaro (teoL) (la lista ha le proprietà cf e rg) | Già nei dati: modello `personaggio/teo`. Esportare i blocchi come personaggio | 4 |
| `FILMS.a3_crepa.L[0].fx` | Aldoria intera e poi rotta (a3FilmRotta), crollo e crepa viola in piazza | Due versioni della piazza e uno squarcio animato | 4 |
| `FILMS.a3_crepa.L[1].fx` | Aldoria intera e poi rotta (a3FilmRotta), crollo e crepa viola in piazza | Due versioni della piazza e uno squarcio animato | 4 |
| `FILMS.a3_crepa.L[2].fx` | Aldoria intera e poi rotta (a3FilmRotta), crollo e crepa viola in piazza | Due versioni della piazza e uno squarcio animato | 4 |
| `FILMS.a3_crepa.L[3].act[1].L` | L'uomo senza forma: sceglie una delle dodici pose di SFORMA cinque volte al secondo | Dodici pose da SFORMA a 5 al secondo | 4 |
| `FILMS.a3_crepa.L[3].fx` | Aldoria intera e poi rotta (a3FilmRotta), crollo e crepa viola in piazza | Due versioni della piazza e uno squarcio animato | 4 |
| `FILMS.a3_raduno.L[0].fx` | Piazza rotta con la crepa e, alla fine, le ombre che escono | Come a3_crepa, più le ombre | 4 |
| `FILMS.a3_raduno.L[1].fx` | Piazza rotta con la crepa e, alla fine, le ombre che escono | Come a3_crepa, più le ombre | 4 |
| `FILMS.a3_raduno.L[2].act[2].L` | La spada di legno di Tommaso a terra | Già nei dati: modello `filmato/attore_sl_a3_raduno2`. Esportare i blocchi | 4 |
| `FILMS.a3_raduno.L[2].fx` | Piazza rotta con la crepa e, alla fine, le ombre che escono | Come a3_crepa, più le ombre | 4 |
| `FILMS.a3_raduno.L[3].fx` | Piazza rotta con la crepa e, alla fine, le ombre che escono | Come a3_crepa, più le ombre | 4 |
| `FILMS.a3_tommaso.L[0].fx` | Mostra la piazza rotta (cambia la scena, non disegna) | Stessa piazza | 4 |
| `FILMS.a3_tommaso.L[1].act[3].L` | La spada di legno di Tommaso a terra | Già nei dati: modello `filmato/attore_sl_a3_raduno2`. Esportare i blocchi | 4 |
| `FILMS.a3_tommaso.L[1].fx` | Mostra la piazza rotta (cambia la scena, non disegna) | Stessa piazza | 4 |
| `FILMS.a3_tommaso.L[2].fx` | Mostra la piazza rotta (cambia la scena, non disegna) | Stessa piazza | 4 |
| `FILMS.a3_aldric.L[0].fx` | Piazza rotta con sei fuochi (A3FF) e il lampo del colpo ad Aldric (1,6 s) | Fuochi e lampo | 4 |
| `FILMS.a3_aldric.L[1].fx` | Piazza rotta con sei fuochi (A3FF) e il lampo del colpo ad Aldric (1,6 s) | Fuochi e lampo | 4 |
| `FILMS.a3_aldric.L[2].fx` | Piazza rotta con sei fuochi (A3FF) e il lampo del colpo ad Aldric (1,6 s) | Fuochi e lampo | 4 |
| `FILMS.a3_aldric.L[3].fx` | Piazza rotta con sei fuochi (A3FF) e il lampo del colpo ad Aldric (1,6 s) | Fuochi e lampo | 4 |
| `FILMS.a3_ponti.L[0].fx` | Isole in guerra con le armi, e otto luci colorate che si allargano dalla Riva | Scena delle isole e otto luci | 4 |
| `FILMS.a3_ponti.L[1].act[1].L` | L'uomo senza forma: sceglie una delle dodici pose di SFORMA cinque volte al secondo | Dodici pose da SFORMA a 5 al secondo | 4 |
| `FILMS.a3_ponti.L[2].act[1].L` | L'uomo senza forma: sceglie una delle dodici pose di SFORMA cinque volte al secondo | Dodici pose da SFORMA a 5 al secondo | 4 |
| `FILMS.a3_ponti.L[2].fx` | Isole in guerra con le armi, e otto luci colorate che si allargano dalla Riva | Scena delle isole e otto luci | 4 |
| `FILMS.a3_ugo.L[1].fx` | Raggio dell'ombra che colpisce Ugo e lampo | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_vuoto.L[1].fx` | Linea rossa che pulsa in alto dopo 3 s: l'occhio dell'ombra | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_rivela.L[4].fx` | Lampi viola e rosso e anello di 24 frammenti scuri attorno all'arena | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_rivela.L[6].fx` | Lampi viola e rosso e anello di 24 frammenti scuri attorno all'arena | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_rivela.L[7].fx` | Lampi viola e rosso e anello di 24 frammenti scuri attorno all'arena | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_malakar.L[0].fx` | Il colpo di Malakar: la crepa di luce sul petto del Viandante, il bastone che si alza e a 0,5 s scende, schegge, lampo, luce che si spegne e corpo che diventa polvere | Animazione del bastone e particelle | 4 |
| `FILMS.a3_malakar.L[1].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_malakar.L[1].fx` | Il colpo di Malakar: la crepa di luce sul petto del Viandante, il bastone che si alza e a 0,5 s scende, schegge, lampo, luce che si spegne e corpo che diventa polvere | Animazione del bastone e particelle | 4 |
| `FILMS.a3_malakar.L[2].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_malakar.L[2].fx` | Il colpo di Malakar: la crepa di luce sul petto del Viandante, il bastone che si alza e a 0,5 s scende, schegge, lampo, luce che si spegne e corpo che diventa polvere | Animazione del bastone e particelle | 4 |
| `FILMS.a3_malakar.L[3].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_malakar.L[3].fx` | Il colpo di Malakar: la crepa di luce sul petto del Viandante, il bastone che si alza e a 0,5 s scende, schegge, lampo, luce che si spegne e corpo che diventa polvere | Animazione del bastone e particelle | 4 |
| `FILMS.a3_malakar.L[4].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_malakar.L[4].fx` | Il colpo di Malakar: la crepa di luce sul petto del Viandante, il bastone che si alza e a 0,5 s scende, schegge, lampo, luce che si spegne e corpo che diventa polvere | Animazione del bastone e particelle | 4 |
| `FILMS.a3_malakar.L[5].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_malakar.L[5].fx` | Il colpo di Malakar: la crepa di luce sul petto del Viandante, il bastone che si alza e a 0,5 s scende, schegge, lampo, luce che si spegne e corpo che diventa polvere | Animazione del bastone e particelle | 4 |
| `FILMS.a3_giuramento.L[0].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_giuramento.L[0].act[6].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so1_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[0].act[7].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so2_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[0].act[8].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so3_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[0].act[9].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so4_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[0].fx` | Il bastone piantato nella pietra e, nell'ultima scena, le armi alzate verso il Re | Oggetti in scena e luce | 4 |
| `FILMS.a3_giuramento.L[1].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_giuramento.L[1].act[6].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so1_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[1].act[7].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so2_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[1].act[8].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so3_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[1].act[9].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so4_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[2].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_giuramento.L[2].act[6].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so1_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[2].act[7].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so2_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[2].act[8].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so3_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[2].act[9].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so4_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[3].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_giuramento.L[3].act[6].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so1_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[3].act[7].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so2_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[3].act[8].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so3_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[3].act[9].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so4_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[4].act[0].filt` | Filtro che toglie dal modello di Malakar i blocchi del bastone (legno a destra e gemma viola) | Modello di Malakar con il bastone come oggetto separato | 4 |
| `FILMS.a3_giuramento.L[4].act[6].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so1_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[4].act[7].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so2_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[4].act[8].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so3_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[4].act[9].L` | I quattro soldati in ginocchio: stesso modello con il colore della divisa catturato (cattura il colore c) | Già nei dati: modello `filmato/attore_so4_a3_giuramento0`. Un modello con quattro colori; va chiamata per avere il colore | 4 |
| `FILMS.a3_giuramento.L[4].fx` | Il bastone piantato nella pietra e, nell'ultima scena, le armi alzate verso il Re | Oggetti in scena e luce | 4 |
| `FILMS.a3_phobes.L[0].fx` | Nasce Phobes: otto luci, poi sette gemme che si stringono, lampo e cristallo che gira | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_phobes.L[1].fx` | Nasce Phobes: otto luci, poi sette gemme che si stringono, lampo e cristallo che gira | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_phobes.L[2].fx` | Nasce Phobes: otto luci, poi sette gemme che si stringono, lampo e cristallo che gira | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_dopo.L[0].act[0].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[0].act[1].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[0].act[2].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[0].fx` | Piazza rotta con colori spenti (filtro sul canvas) (cambia il filtro dello schermo) | Environment con saturazione 0,3-0,38 | 4 |
| `FILMS.a3_dopo.L[1].act[1].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[1].fx` | Piazza rotta con colori spenti (filtro sul canvas) (cambia il filtro dello schermo) | Environment con saturazione 0,3-0,38 | 4 |
| `FILMS.a3_dopo.L[2].act[0].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo2`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[2].act[1].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b3_a3_dopo2`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[2].fx` | Piazza rotta con colori spenti (filtro sul canvas) (cambia il filtro dello schermo) | Environment con saturazione 0,3-0,38 | 4 |
| `FILMS.a3_dopo.L[3].act[0].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[3].act[1].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[3].act[2].L` | Le tre bare con fascia d'oro e fiore; in una scena quella di Ugo ha sopra una moneta e la più piccola una spada di legno (oggetti catturati) (cattura l'oggetto L) | Già nei dati: modello `filmato/attore_b1_a3_dopo0`. Esportare chiamando la funzione: gli oggetti cambiano da scena a scena | 4 |
| `FILMS.a3_dopo.L[3].fx` | Piazza rotta con colori spenti (filtro sul canvas) (cambia il filtro dello schermo) | Environment con saturazione 0,3-0,38 | 4 |
| `FILMS.a3_trono.L[0].act[0].L` | Trono nero dell'ombra | Già nei dati: modello `filmato/attore_tr_a3_trono0`. Esportare i blocchi | 4 |
| `FILMS.a3_trono.L[1].act[0].L` | Trono nero dell'ombra | Già nei dati: modello `filmato/attore_tr_a3_trono0`. Esportare i blocchi | 4 |
| `FILMS.a3_trono.L[1].fx` | Cristallo che rimbalza nella mano dell'ombra e dissolvenza al nero dopo 5 s | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FILMS.a3_trono.L[2].act[0].L` | Trono nero dell'ombra | Già nei dati: modello `filmato/attore_tr_a3_trono0`. Esportare i blocchi | 4 |
| `FILMS.a3_trono.L[2].fx` | Cristallo che rimbalza nella mano dell'ombra e dissolvenza al nero dopo 5 s | Particelle e luci di Godot con gli stessi tempi | 4 |
| `FL55.dirt` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.straw` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.rail` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.moss` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.slab` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.carpet` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.hier` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.gold` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.frost` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.basalt` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.sand` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.plank` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.stars` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.mirror` | Colore di una casella di pavimento speciale: scacchiera, righe o caso secondo il tipo | Campionare 4x4 caselle con k 0 e 1 e farne una tabella di colori | 3 |
| `FL55.rune` | Pavimento di rune: restituisce null, cioè lascia il colore normale (le rune si disegnano altrove) | Segnare «colore normale» e rifare le rune come decalcomania | 4 |
| `FRMEM[0].flash` | Lampi del temporale nel primo ricordo dei frammenti | Traccia di animazione della luce | 4 |
| `FRMEM[0].act[1].L` | Piedistallo della Corona nel primo e nell'ultimo ricordo | Già nei dati: modello `tabella/FRMEM[0].act[1].L()`. Esportare i blocchi | 4 |
| `FRMEM[0].act[2].L` | La Corona con le sei gemme (fCrownL) che gira piano | Un modello di Corona solo, con rotazione animata | 4 |
| `FRMEM[0].fx` | Bagliore rosso che pulsa nella sala del trono | OmniLight3D animata | 4 |
| `FRMEM[1].tint` | Velo rosso che pulsa e scossa dopo 5 secondi | Tracce di animazione | 4 |
| `FRMEM[1].shake` | Velo rosso che pulsa e scossa dopo 5 secondi | Tracce di animazione | 4 |
| `FRMEM[4].fx` | Le sei schegge lanciate lontano una dopo l'altra | Sei nodi con traiettoria a parabola | 4 |
| `FRMEM[5].act[1].L` | Piedistallo della Corona nel primo e nell'ultimo ricordo | Già nei dati: modello `tabella/FRMEM[0].act[1].L()`. Esportare i blocchi | 4 |
| `FRMEM[5].act[2].L` | La Corona con le sei gemme (fCrownL) che gira piano | Un modello di Corona solo, con rotazione animata | 4 |
| `FRMEM[5].fx` | Bagliore rosso che pulsa nella sala del trono | OmniLight3D animata | 4 |
| `FSET.altare` | Scenografia dei filmati: pavimento di pietra e cerchio di 16 rune che si accendono mentre arrivano le gemme (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_altare`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.mappa` | Scenografia dei filmati: sei isole, una per terra, che spuntano con il loro colore (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_mappa`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.vuoto` | Scenografia dei filmati: nove lastre viola che ondeggiano e frammenti in orbita (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_vuoto`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.schegge` | Scenografia dei filmati: le sei schegge che partono in cerchio con la scia (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_schegge`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.signori` | Scenografia dei filmati: i sei signori dei dungeon che compaiono in cerchio (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_signori`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.mare` | Scenografia dei filmati: mare a blocchi con le onde e la nave inclinata; calmo, mosso o arrembaggio secondo S2 (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_mare`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.vortice` | Scenografia dei filmati: tunnel del tempo di anelli colorati, con le epoche (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_vortice`). Rifare come shader o particelle: gli anelli sono linee sul canvas, non blocchi | 4 |
| `FSET.sotto` | Scenografia dei filmati: spaccato del sottosuolo di Aldoria fino all'Occhio, che si apre con S2.apre (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_sotto`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.tw_rotta` | Scenografia dei filmati: la Corona trema, si crepa ed esplode (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_rotta`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_vuoto` | Scenografia dei filmati: galassia di 260 blocchi a quattro bracci (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_vuoto`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_rinascita` | Scenografia dei filmati: terra che ricresce casella per casella fino a raggio 8 (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_rinascita`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_rovine` | Scenografia dei filmati: colonne in rovina e nemici (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_rovine`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_ricostruire` | Scenografia dei filmati: quattro case che si costruiscono (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_ricostruire`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_fazioni` | Scenografia dei filmati: cortile murato con gli stendardi delle fazioni (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_fazioni`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_reperti` | Scenografia dei filmati: spaccato di cinque strati con i reperti sepolti (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_reperti`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.tw_alba` | Scenografia dei filmati: colline e mulini all'alba (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_tw_alba`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 7 |
| `FSET.cuore9` | Scenografia dei filmati: stanza del Cuore con i 97 pezzi F9CELL e gli anelli d'oro (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_cuore9`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.scomp9` | Scenografia dei filmati: la stanza si scompone pezzo per pezzo dal bordo al centro (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_scomp9`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.stelle9` | Scenografia dei filmati: sei gemme che girano tra le stelle (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_stelle9`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `FSET.stanza9` | Scenografia dei filmati: la stanza del Cuore si ricompone (f9Room) (S2 scena, lt secondi dall'inizio della scena) | Un momento è nei dati (modello `filmato/scena_stanza9`). Rifare come scena animata; la registrazione dei blocchi a più tempi serve da riferimento | 4 |
| `GSTY.nobile.ex` | Ornamenti del cancello di quel quartiere: pinnacoli, stemma, fioriere o bracieri; disegna con le funzioni Q e G passate da chi chiama | Registrare le chiamate a Q, G.D e G.F e salvarle come blocchi del cancello | 4 |
| `GSTY.campi.ex` | Ornamenti del cancello di quel quartiere: pinnacoli, stemma, fioriere o bracieri; disegna con le funzioni Q e G passate da chi chiama | Registrare le chiamate a Q, G.D e G.F e salvarle come blocchi del cancello | 4 |
| `GSTY.ceneri.ex` | Ornamenti del cancello di quel quartiere: pinnacoli, stemma, fioriere o bracieri; disegna con le funzioni Q e G passate da chi chiama | Registrare le chiamate a Q, G.D e G.F e salvarle come blocchi del cancello | 4 |
| `GSTY.thalassa.ex` | Ornamenti del cancello di quel quartiere: pinnacoli, stemma, fioriere o bracieri; disegna con le funzioni Q e G passate da chi chiama | Registrare le chiamate a Q, G.D e G.F e salvarle come blocchi del cancello | 4 |
| `GSTY.giada.ex` | Ornamenti del cancello di quel quartiere: pinnacoli, stemma, fioriere o bracieri; disegna con le funzioni Q e G passate da chi chiama | Registrare le chiamate a Q, G.D e G.F e salvarle come blocchi del cancello | 4 |
| `GZL.stampa` | Modelli della Gazzetta: torchio, pila di giornali, giornale a terra | Già nei dati: modello `tabella/GZL.stampa()`. Esportare i blocchi | 4 |
| `GZL.pila` | Modelli della Gazzetta: torchio, pila di giornali, giornale a terra | Già nei dati: modello `tabella/GZL.pila()`. Esportare i blocchi | 4 |
| `GZL.giornale` | Modelli della Gazzetta: torchio, pila di giornali, giornale a terra | Già nei dati: modello `tabella/GZL.giornale()`. Esportare i blocchi | 4 |
| `GZS.mulino.fx` | Dettagli aggiunti all'illustrazione della Gazzetta: le quattro pale del mulino (l'argomento cx non è usato) | Già nei dati: modello `tabella/GZS.mulino.fx`. Registrare i blocchi e aggiungerli alla scena dell'illustrazione, resa in bianco e nero | 4 |
| `GZS.faro.fx` | Fascio di luce del faro nell'illustrazione, tracciato sul canvas | Un triangolo di luce nella scena dell'illustrazione | 4 |
| `GZS.stelle.fx` | Cielo stellato e cometa nell'illustrazione, tracciati sul canvas | Sfondo di stelle nella scena dell'illustrazione | 4 |
| `GZS.macchina.fx` | Dettagli aggiunti all'illustrazione della Gazzetta: tre ingranaggi con i denti | Già nei dati: modello `tabella/GZS.macchina.fx`. Registrare i blocchi e aggiungerli alla scena dell'illustrazione, resa in bianco e nero | 4 |
| `GZS.palazzo.fx` | Dettagli aggiunti all'illustrazione della Gazzetta: quattro finestre nere | Già nei dati: modello `tabella/GZS.palazzo.fx`. Registrare i blocchi e aggiungerli alla scena dell'illustrazione, resa in bianco e nero | 4 |
| `GZS.corona.fx` | Dettagli aggiunti all'illustrazione della Gazzetta: la corona con sei punte | Già nei dati: modello `tabella/GZS.corona.fx`. Registrare i blocchi e aggiungerli alla scena dell'illustrazione, resa in bianco e nero | 4 |
| `GZS.fiamme.fx` | Dettagli aggiunti all'illustrazione della Gazzetta: tre fuochi sulle case | Già nei dati: modello `tabella/GZS.fiamme.fx`. Registrare i blocchi e aggiungerli alla scena dell'illustrazione, resa in bianco e nero | 4 |
| `GZS.cubi.fx` | Dettagli aggiunti all'illustrazione della Gazzetta: 26 cubi sospesi | Già nei dati: modello `tabella/GZS.cubi.fx`. Registrare i blocchi e aggiungerli alla scena dell'illustrazione, resa in bianco e nero | 4 |
| `HT.crown` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.hood` | Cappuccio e orecchie: il colore è obbligatorio, senza resta vuoto | Chiamare con un colore e segnare i blocchi che lo usano | 3 |
| `HT.horns` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.ears` | Cappuccio e orecchie: il colore è obbligatorio, senza resta vuoto | Chiamare con un colore e segnare i blocchi che lo usano | 3 |
| `HT.tricorn` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.cowboy` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.bowler` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.bearskin` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.helmet` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.bandana` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.mask` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `HT.nemes` | Copricapo di un personaggio: blocchi legati alla testa («hd»), con colore di partenza (argomenti facoltativi: colore; per horns anche la forma grande, per helmet il pennacchio) | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della testa | 3 |
| `LDSD.storia` | Disegna sul canvas la schermata di caricamento: cielo notturno con le torce di Aldoria che si accendono (q contesto, misure, tempo, avanzamento p, scena S) | Scena animata rifatta nel nuovo stile, non copiata | 3 |
| `LDSD.tomorrow` | Disegna sul canvas la schermata di caricamento: alba su un mondo che si forma (q contesto, misure, tempo, avanzamento p, scena S) | Scena animata rifatta nel nuovo stile, non copiata | 7 |
| `LDSD.dim` | Disegna sul canvas la schermata di caricamento: viaggio tra le epoche con strisce di luce (q contesto, misure, tempo, avanzamento p, scena S) | Scena animata rifatta nel nuovo stile, non copiata | 4 |
| `LDSD.studio` | Disegna sul canvas la schermata di caricamento: foglio da progetto azzurro con la griglia (q contesto, misure, tempo, avanzamento p, scena S) | Scena animata rifatta nel nuovo stile, non copiata | 8 |
| `LDSD.mondi` | Disegna sul canvas la schermata di caricamento: mondi della community che girano nello spazio (q contesto, misure, tempo, avanzamento p, scena S) | Scena animata rifatta nel nuovo stile, non copiata | 8 |
| `LDSD.viaggio` | Disegna sul canvas la schermata di caricamento: mappa di carta con la rotta dal punto di partenza a quello di arrivo (q contesto, misure, tempo, avanzamento p, scena S) | Scena animata rifatta nel nuovo stile, non copiata | 7 |
| `PR55.ⓐ` | Arredo 3D dei dungeon: colonna con i colori del tema; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓐ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓑ` | Arredo 3D dei dungeon: fiammelle che galleggiano; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓑ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓒ` | Arredo 3D dei dungeon: cerchio magico a terra; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓒ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓓ` | Arredo 3D dei dungeon: isola fluttuante; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓓ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓔ` | Arredo 3D dei dungeon: portale; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓔ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓕ` | Arredo 3D dei dungeon: braciere; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓕ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓖ` | Arredo 3D dei dungeon: capanna goblin; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓖ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 3 |
| `PR55.ⓗ` | Arredo 3D dei dungeon: fuoco con lo spiedo; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓗ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 3 |
| `PR55.ⓘ` | Arredo 3D dei dungeon: mucchio di ossa; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓘ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 3 |
| `PR55.ⓙ` | Arredo 3D dei dungeon: funghi; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓙ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 3 |
| `PR55.ⓚ` | Arredo 3D dei dungeon: carrello da miniera; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓚ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 3 |
| `PR55.ⓛ` | Arredo 3D dei dungeon: stalagmite; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓛ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 3 |
| `PR55.ⓜ` | Arredo 3D dei dungeon: sarcofago; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓜ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓝ` | Arredo 3D dei dungeon: loculi nel muro; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓝ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓞ` | Arredo 3D dei dungeon: panca; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓞ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓟ` | Arredo 3D dei dungeon: altare; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓟ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓠ` | Arredo 3D dei dungeon: candelabro; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓠ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓡ` | Arredo 3D dei dungeon: libreria con un libro che vola; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.ⓡ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓢ` | Arredo 3D dei dungeon: gabbia; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓢ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓣ` | Arredo 3D dei dungeon: statua di Anubi; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓣ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓤ` | Arredo 3D dei dungeon: obelisco; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓤ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓥ` | Arredo 3D dei dungeon: mucchio d'oro; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓥ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓦ` | Arredo 3D dei dungeon: vaso; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓦ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓧ` | Arredo 3D dei dungeon: trappola a punte; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓧ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓨ` | Arredo 3D dei dungeon: sarcofago d'oro del faraone; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓨ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.ⓩ` | Arredo 3D dei dungeon: cristalli; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.ⓩ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓐ` | Arredo 3D dei dungeon: cristallo di ghiaccio; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓐ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓑ` | Arredo 3D dei dungeon: avventuriero congelato; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓑ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓒ` | Arredo 3D dei dungeon: ragnatela con bozzoli; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓒ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓓ` | Arredo 3D dei dungeon: incudine; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓓ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓔ` | Arredo 3D dei dungeon: catena con gancio; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓔ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓕ` | Arredo 3D dei dungeon: roccia di ossidiana; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓕ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓖ` | Arredo 3D dei dungeon: forgia; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓖ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓗ` | Arredo 3D dei dungeon: coralli; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓗ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓘ` | Arredo 3D dei dungeon: relitto; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓘ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓙ` | Arredo 3D dei dungeon: colonna sommersa; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓙ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓚ` | Arredo 3D dei dungeon: ostrica con la perla; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓚ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓛ` | Arredo 3D dei dungeon: alghe; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓛ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓜ` | Arredo 3D dei dungeon: medusa; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓜ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓝ` | Arredo 3D dei dungeon: libreria fluttuante; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓝ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓞ` | Arredo 3D dei dungeon: stele di rune; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓞ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓟ` | Arredo 3D dei dungeon: specchio; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓟ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓠ` | Arredo 3D dei dungeon: scoglio fluttuante; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓠ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓡ` | Arredo 3D dei dungeon: statua del serpente di giada; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓡ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓢ` | Arredo 3D dei dungeon: colonna con le liane; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Già nei dati: modello `tabella/PR55.Ⓢ`. I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓣ` | Arredo 3D dei dungeon: lanterna di giada; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓣ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PR55.Ⓤ` | Arredo 3D dei dungeon: vasca; usa i colori del tema del dungeon (DGC) e in parte il tempo t (i colori dipendono dal tema della zona caricata) | Un momento è nei dati (modello `tabella/PR55.Ⓤ`). I pezzi con i colori di ogni dungeon sono in `world/dungeons.json` (qui c'è quello con i colori di riserva); rifare il movimento | 4 |
| `PVR.cromatica.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.perla.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.corallo.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.smeraldo.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.ghiaccio.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.ombra.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.neon.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.tempesta.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.magma.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.spettro.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.oro.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.stellare.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.diamante.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `PVR.rgb.f` | Filtro di colore della variante di un compagno: cambia tinta, saturazione e luce di ogni blocco (rgb usa anche il numero del blocco, cromatica una tinta casuale vh, magma ha due casi) | Riscrivere le 14 formule in GDScript o in uno shader; esportare qualche colore di prova per controllarle | 5 |
| `QA88.oriana88[5][3]` | La domanda a Oriana compare dopo aver letto le dodici iscrizioni di Eldora | Condizione nei dati: iscrizioni >= 12 | 4 |
| `QA88.vael88[3][3]` | Le domande a Vael su Brunilde, Ysolde e Orsolo compaiono quando quel Custode è libero (b[0], b[1], b[2]) | Condizione nei dati: custode liberato | 4 |
| `QA88.vael88[4][3]` | Le domande a Vael su Brunilde, Ysolde e Orsolo compaiono quando quel Custode è libero (b[0], b[1], b[2]) | Condizione nei dati: custode liberato | 4 |
| `QA88.vael88[5][3]` | Le domande a Vael su Brunilde, Ysolde e Orsolo compaiono quando quel Custode è libero (b[0], b[1], b[2]) | Condizione nei dati: custode liberato | 4 |
| `RESM.grano` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `tabella/RESM.grano()`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.legna` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `entita-extra/risorsa_legna`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.mela` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `entita-extra/risorsa_mela`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.uova` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `entita-extra/risorsa_uova`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.rosa` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `entita-extra/risorsa_rosa`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.cimelio` | Modello voxel della risorsa, animato: galleggia, pulsa o trema secondo il tempo t (il risultato cambia con t) | Già nei dati: modello `entita-extra/risorsa_cimelio`. Esportare con t=0; il movimento si rifà con un AnimationPlayer (sin(t·3)·2, sin(t·2), sin(t·4)·0,02) | 4 |
| `RESM.conchiglia` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `entita-extra/risorsa_conchiglia`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.lunare` | Modello voxel della risorsa, animato: galleggia, pulsa o trema secondo il tempo t (il risultato cambia con t) | Già nei dati: modello `tabella/RESM.lunare()`. Esportare con t=0; il movimento si rifà con un AnimationPlayer (sin(t·3)·2, sin(t·2), sin(t·4)·0,02) | 4 |
| `RESM.scarab` | Modello voxel della risorsa, animato: galleggia, pulsa o trema secondo il tempo t (il risultato cambia con t) | Già nei dati: modello `tabella/RESM.scarab()`. Esportare con t=0; il movimento si rifà con un AnimationPlayer (sin(t·3)·2, sin(t·2), sin(t·4)·0,02) | 4 |
| `RESM.ghiaccio` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `tabella/RESM.ghiaccio()`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.pietra` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `tabella/RESM.pietra()`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.argilla` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `tabella/RESM.argilla()`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `RESM.ferro` | Modello voxel fisso della risorsa da raccogliere | Già nei dati: modello `tabella/RESM.ferro()`. Esportare la lista di blocchi e convertirla in mesh | 2 |
| `SETCO.casa` | Costo in materiali al livello l, con aggiunte oltre un certo livello (ferro e marmo, rame, carbone e rame, marmo) | Tabella dei costi per livello presa da setCostOf(k,l), che triplica anche la legna (LEGX) | 7 |
| `SETCO.mercato` | Costo in materiali al livello l, con aggiunte oltre un certo livello (ferro e marmo, rame, carbone e rame, marmo) | Tabella dei costi per livello presa da setCostOf(k,l), che triplica anche la legna (LEGX) | 7 |
| `SETCO.fucina` | Costo in materiali al livello l, con aggiunte oltre un certo livello (ferro e marmo, rame, carbone e rame, marmo) | Tabella dei costi per livello presa da setCostOf(k,l), che triplica anche la legna (LEGX) | 7 |
| `SETCO.tempio` | Costo in materiali al livello l, con aggiunte oltre un certo livello (ferro e marmo, rame, carbone e rame, marmo) | Tabella dei costi per livello presa da setCostOf(k,l), che triplica anche la legna (LEGX) | 7 |
| `SETCO.locanda` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.stalla` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.granaio` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.mura` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.torre` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.pozzo` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.fattoria` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.segheria` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.cava` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.caserma` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.miniera` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `SETCO.allev` | Costo in materiali al livello l, proporzionale al livello | Tabella dei costi per livello presa da setCostOf(k,l), che triplica la legna o la mette se manca | 7 |
| `STALLG[0][2]` | Merce sul banco del mercato: frutta, pesci, pane, vasi, stoffe, fiori | Già nei dati: modello `tabella/STALLG[0][2]`. Registrare i blocchi: sei modelli di merce | 3 |
| `STALLG[1][2]` | Merce sul banco del mercato: frutta, pesci, pane, vasi, stoffe, fiori | Già nei dati: modello `tabella/STALLG[1][2]`. Registrare i blocchi: sei modelli di merce | 3 |
| `STALLG[2][2]` | Merce sul banco del mercato: frutta, pesci, pane, vasi, stoffe, fiori | Già nei dati: modello `tabella/STALLG[2][2]`. Registrare i blocchi: sei modelli di merce | 3 |
| `STALLG[3][2]` | Merce sul banco del mercato: frutta, pesci, pane, vasi, stoffe, fiori | Già nei dati: modello `tabella/STALLG[3][2]`. Registrare i blocchi: sei modelli di merce | 3 |
| `STALLG[4][2]` | Merce sul banco del mercato: frutta, pesci, pane, vasi, stoffe, fiori | Già nei dati: modello `tabella/STALLG[4][2]`. Registrare i blocchi: sei modelli di merce | 3 |
| `STALLG[5][2]` | Merce sul banco del mercato: frutta, pesci, pane, vasi, stoffe, fiori | Già nei dati: modello `tabella/STALLG[5][2]`. Registrare i blocchi: sei modelli di merce | 3 |
| `TOLD.macchina` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.macchina()`. Esportare i blocchi | 4 |
| `TOLD.ingranaggi` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.ingranaggi()`. Esportare i blocchi | 4 |
| `TOLD.macerie` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.macerie()`. Esportare i blocchi | 4 |
| `TOLD.portale` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.portale()`. Esportare i blocchi | 4 |
| `TOLD.telescopio` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.telescopio()`. Esportare i blocchi | 4 |
| `TOLD.ragnatela` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.ragnatela()`. Esportare i blocchi | 4 |
| `TOLD.carte` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.carte()`. Esportare i blocchi | 4 |
| `TOLD.polvere` | Modello fisso di un arredo della torre di Tolomino | Già nei dati: modello `tabella/TOLD.polvere()`. Esportare i blocchi | 4 |
| `TOLD.gz_stampa` | Torchio da stampa e pila di giornali: gli stessi di GZL.stampa e GZL.pila | Già nei dati: modello `tabella/GZL.stampa()`. Esportare una volta sola | 4 |
| `TOLD.gz_pila` | Torchio da stampa e pila di giornali: gli stessi di GZL.stampa e GZL.pila | Già nei dati: modello `tabella/GZL.pila()`. Esportare una volta sola | 4 |
| `TWSB.casa.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.mercato.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.fucina.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.tempio.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.locanda.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.stalla.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.granaio.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.mura.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.torre.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.pozzo.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.fattoria.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.segheria.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.cava.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.caserma.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.miniera.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `TWSB.allev.cost` | Costo di prima dell'edificio al livello l: [oro, legna], lineare. Superato: la finestra attiva usa setCostOf e SETCO | Non portare come costo vero; solo riferimento | 7 |
| `UQA.fuoco.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.gelo.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.fulmine.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.veleno.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.vampiro.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.feroce.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.precisa.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.caccia.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.rapida.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.mietitura.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.saggia.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.avida.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.robusta.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.spine.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.agile.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.rigen.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.alchimia.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.guardia.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `UQA.fortuna.d` | Frase che descrive l'affisso degli Unici con il valore v dentro | Chiamare con un segnaposto e salvare il testo con {v}, nelle due lingue | 3 |
| `WP.club` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.sword` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.big` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.spear` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.trident` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.staff` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.bow` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.shield` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.dagger` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.pistol` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.rifle` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.hammer` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.axe` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.cleaver` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.scythe` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.cutlass` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `WP.claws` | Arma tenuta da un personaggio: blocchi legati al gruppo della mano (primo valore, «ar» o «al») | Già nei dati: valore accanto al segno `$code`. Esportare i blocchi e agganciarli all'osso della mano | 3 |
| `Z.nord.gen` | Costruisce il Quartiere Nobile: palazzo del Conte, banca, teatro, sei ville con porta, giardini e personaggi (giardiniere, Beatrice, Lorenzo, guardie, nobile) | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.campi.gen` | Costruisce Campi e Mestieri: mulino, segheria, fattoria, fienile, cinque campi di grano, animali e raccolti | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.rovine.gen` | Costruisce il Borgo delle Ceneri: cappella, case crollate, cimitero, ingresso della Cripta, nemici e boss Vexmoor | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.porto.gen` | Costruisce il Porto: moli, faro, locanda, capitaneria, magazzini, pescheria, cantiere, punti di pesca | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.mare.gen` | Mare aperto con le due navi (Sfida e pirata) per la battaglia navale | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.arrembaggio.gen` | Ponte della nave pirata con almeno otto pirati da sconfiggere | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.dim_hub.gen` | Interno della Cabina del tempo con la console, partenza della modalità Dimensioni | Tolto dal gioco: vedi in fondo | 4 |
| `Z.dim_west.gen` | Dusty Creek 1878: strada e otto edifici del West | Tolto dal gioco: vedi in fondo | 4 |
| `Z.dim_vit.gen` | Londra 1888: isolati di case e vie; scrive in Z.dim_vit.clues i cinque posti degli indizi | Tolto dal gioco: vedi in fondo | 4 |
| `Z.dim_riv.gen` | Parigi 1789: case e barricata; scrive i punti di comparsa dei nemici (sps) | Tolto dal gioco: vedi in fondo | 4 |
| `Z.dim_war.gen` | Il fronte del 1917: trincee, crateri, mitragliatrici; scrive mg e sps | Tolto dal gioco: vedi in fondo | 4 |
| `Z.stiva.gen` | Stiva della nave pirata: casse, botti, Capitano Scarlatto e il vaso di terra | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.sogno.gen` | Il sogno: file di scaffali scheletrici e, in fondo, la figura che parla eldoriano | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.vecchia.gen` | Aldoria Vecchia in rovina; l'involucro finale aggiunge la torre di Tolomino al posto TOLB | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.culto.gen` | Covo del culto: cerchio di simboli, quattro pilastri, porta sigillata | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.occhio.gen` | Stanza dell'Occhio dove dorme l'Abominio, con gli ornamenti aggiunti dalla versione 2 | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.cella.gen` | Cella delle prigioni del castello, 9x9: giaciglio e sbarre; si parte da (4,5) | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.mare_scogliera.gen` | Stesso generatore per le cinque uscite in barca con Stefano: acqua, barca Puledra (caselle in BOATA e BOATD), punti di pesca; la grotta se SEAZ[gr].cave | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da SEAZ e SEAG | 5 |
| `Z.mare_banco.gen` | Stesso generatore per le cinque uscite in barca con Stefano: acqua, barca Puledra (caselle in BOATA e BOATD), punti di pesca; la grotta se SEAZ[gr].cave | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da SEAZ e SEAG | 5 |
| `Z.mare_fossa.gen` | Stesso generatore per le cinque uscite in barca con Stefano: acqua, barca Puledra (caselle in BOATA e BOATD), punti di pesca; la grotta se SEAZ[gr].cave | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da SEAZ e SEAG | 5 |
| `Z.mare_grotta.gen` | Stesso generatore per le cinque uscite in barca con Stefano: acqua, barca Puledra (caselle in BOATA e BOATD), punti di pesca; la grotta se SEAZ[gr].cave | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da SEAZ e SEAG | 5 |
| `Z.mare_naufragio.gen` | Stesso generatore per le cinque uscite in barca con Stefano: acqua, barca Puledra (caselle in BOATA e BOATD), punti di pesca; la grotta se SEAZ[gr].cave | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da SEAZ e SEAG | 5 |
| `Z.bat_guado.gen` | Stesso generatore per i cinque campi di battaglia: tre corsie (lanePts), basi WA e WE, fiume, ponte, colle o forte secondo ZZ.war | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da BATS | 5 |
| `Z.bat_ponte.gen` | Stesso generatore per i cinque campi di battaglia: tre corsie (lanePts), basi WA e WE, fiume, ponte, colle o forte secondo ZZ.war | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da BATS | 5 |
| `Z.bat_colle.gen` | Stesso generatore per i cinque campi di battaglia: tre corsie (lanePts), basi WA e WE, fiume, ponte, colle o forte secondo ZZ.war | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da BATS | 5 |
| `Z.bat_forte.gen` | Stesso generatore per i cinque campi di battaglia: tre corsie (lanePts), basi WA e WE, fiume, ponte, colle o forte secondo ZZ.war | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da BATS | 5 |
| `Z.bat_spade.gen` | Stesso generatore per i cinque campi di battaglia: tre corsie (lanePts), basi WA e WE, fiume, ponte, colle o forte secondo ZZ.war | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Una scena con cinque varianti prese da BATS | 5 |
| `Z.vecchia_viva.gen` | Aldoria Vecchia com'era prima dell'incendio: stesse vie delle rovine (seme VV_SEED) ma con case intere e personaggi; serve al filmato «ricordo» | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.thal48.gen` | Thalassa, città 56x56: moli, piazza, palazzo, mercato, tavolette e personaggi | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.giungla48.gen` | Giungla di Smeraldo: sentieri, accampamento, capanne, cinque forzieri, nemici della giungla, Ilva, ingresso del Tempio di Giada | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.cuore80.gen` | Cuore della Corona: sala centrale e sei stanze collegate da corridoi secondo C9R, con gli enigmi delle gemme | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.eldora88.gen` | Eldora, la città sepolta (seme fisso eldora88): strade, piazza, palazzo, tre ingressi dei dungeon, dodici iscrizioni | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.vvriva.gen` | La Riva nel letto del fiume: quattro porte ai posti VVPOS e il Senzaforma | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.vv_ciamb.gen` | Stesso generatore per le quattro realtà: legge la mappa compressa VVMAP[VVRM[r]] (terreno, arredi, edifici) e i colori di VVTINTA | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Convertire VVMAP in quattro mappe come le altre | 4 |
| `Z.vv_pietra.gen` | Stesso generatore per le quattro realtà: legge la mappa compressa VVMAP[VVRM[r]] (terreno, arredi, edifici) e i colori di VVTINTA | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Convertire VVMAP in quattro mappe come le altre | 4 |
| `Z.vv_thal.gen` | Stesso generatore per le quattro realtà: legge la mappa compressa VVMAP[VVRM[r]] (terreno, arredi, edifici) e i colori di VVTINTA | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Convertire VVMAP in quattro mappe come le altre | 4 |
| `Z.vv_occhi.gen` | Stesso generatore per le quattro realtà: legge la mappa compressa VVMAP[VVRM[r]] (terreno, arredi, edifici) e i colori di VVTINTA | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Convertire VVMAP in quattro mappe come le altre | 4 |
| `Z.vvguerra.gen` | Vuoto con una sola casella: fa da palco al filmato della guerra delle realtà | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.montalbo.gen` | Montalbo, il paese di mare del Killer Dragon: moli, palazzine, spiaggia con palme, casa blu di Teo | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.a3ponti.gen` | Isole sospese VVISOLE unite dai ponti di luce VVPONTI, più tre ponti in più, per l'Atto III | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.a3vuoto.gen` | Disco di raggio 11,5 nel vuoto, arena dello scontro finale dell'Atto III | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |
| `Z.a3rovine.gen` | Aldoria bruciata: genera la città normale e trasforma lampioni, banchi, panchine e alberi in macerie, tenendo solo i nemici | Già nei dati: il risultato è in `world/zones/` e `world/geometry/`. Esportare il risultato: mappa, arredi, edifici, entità e punto d'arrivo dopo aver caricato la zona con il caso fissato; poi TileMap/MeshInstance da JSON | 4 |

## Contenuti che vivono solo dentro il codice

Regole, generatori e modelli:

| Dove | Che cos'è | Tappa |
|---|---|---|
| `src/base/2_data.js:20` | Generatore degli oggetti comuni: rarità tirata in tre passi (3% leggendario, poi 12% epico, poi 35% raro), valore, critico e vita | 3 |
| `src/base/2_data.js:22` | Valore di un oggetto con potenziamenti (+12% l'uno) e maestria (+4%) | 3 |
| `src/base/3_world.js:13` | Forza di un nemico, primo passo: vita = base · (1 + 0,15 · livello) · difficoltà · storia; attacco (riga dopo) = base · (1 + 0,1 · livello) · difficoltà · storia; esperienza = base · (1 + 0,3 · livello). Poi passano, in quest'ordine, Campioni, maledizioni, chimere, Tomorrow e Minaccia: le righe con mk qui sotto | 3 |
| `src/base/5_game.js:7` | Esperienza per salire di livello: 20 + lv² · 11,5 | 3 |
| `src/base/5_game.js:3` | Attacco dell'eroe: 4 + 2 per livello + arma, +25% con l'elisir | 3 |
| `src/base/5_game.js:23` | Danno subìto = attacco · (0,8–1,2) · 100 / (100 + 2 · difesa), con 2,5 fuori dalla Storia; sei involucri: Studio, controller, Abominio, prova, Unici e Torre | 3 |
| `src/base/5_game.js:20` | Danno ai nemici; dodici versioni una sopra l'altra (elementi, armature, compagni, boss, minaccia) | 3 |
| `src/base/5_game.js:24` | Oro, esperienza e bottino alla morte di un nemico; 26 involucri aggiungono missioni, contratti, eventi, mestieri | 3 |
| `src/base/5_game.js:110` | Contenuto dei forzieri: numero di oggetti, livello e oro | 3 |
| `src/base/5_game.js:80` | Premio delle missioni secondo il livello | 3 |
| `src/base/5_game.js:82` | Consegna delle missioni con sblocchi e premi speciali | 3 |
| `src/base/5_game.js:36` | Premi di fine dungeon: forziere ricco, frammento, portale, ciclo più forte | 3 |
| `src/base/5_game.js:48` | Prezzo della sconfitta: oro perso per difficoltà, salvataggio cancellato a Incubo | 3 |
| `src/base/5_game.js:71` | Cura della pozione (35%) e attesa (2,5 s) | 3 |
| `src/base/6_ui.js:184` | Costo del potenziamento della fucina | 3 |
| `src/base/8_main.js:1059` | Prezzi delle botteghe secondo storia, livello e giorno; altri tre involucri (scelte della Voce, MER83, invasioni) | 3 |
| `src/base/4_render.js:658` | Vetrine del giorno di Ugo e Borin, generate dal giorno e dal livello | 3 |
| `src/base/4_render.js:852` | Maestria delle armi: colpi per livello | 3 |
| `src/storia/8v_sfida.js:13` | Un Campione: modello · 1,14, vita · 1,9, attacco · 1,3, velocità · 1,1, ricarica · 0,92, esperienza · 2,5 | 3 |
| `src/combattimento/8zzzzk_bilancio.js:13` | Tabella locale con vita e attacco corretti di molti nemici: cambia la tabella E dopo il caricamento | 4 |
| `src/combattimento/8zzu_boss.js:9` | Comportamento dei boss nelle tre fasi: scelta e ritmo delle mosse | 4 |
| `src/storia/8v_abominio.js:32` | Fasi dello scontro con l'Abominio e battute | 4 |
| `src/base/3_world.js:5` | Piano di dungeon: livello = quello del dungeon + 3 per ciclo + 1 per piano; lato 44 + 4 per piano; nemici 18 + 4 per piano + 1 per ciclo (al massimo 6); il boss solo all'ultimo | 3 |
| `src/combattimento/8zzzzk_bilancio.js:29` | Livello dei nemici nella Storia: quello della zona o del piano (`lv0`) + 2 e, se l'eroe è più in alto, il 60% della distanza. Non vale in città, nell'arena, nel Cuore, negli interni e in battaglia | 3 |
| `src/storia/8v_sfida.js:15` | Forza di un nemico, secondo passo (solo Storia): vita e attacco · HARD (1,1 Facile, 1,2 Normale, 1,3 Difficile e Incubo); fuori dai dungeon vale il 75% dell'aumento; vita dei boss · 1,15 ancora; raggio di allerta · 1,15 nei dungeon e · 1,08 fuori; poi si estrae se è un Campione | 3 |
| `src/base/8_main.js:1064` | Quanto la storia rinforza i nemici: vita +7% e attacco (riga dopo) +5% per ogni passo della storia principale; i boss +13% e +9% | 3 |
| `src/storia/8v_sfida.js:12` | Probabilità che un nemico sia un Campione: nei dungeon 8% + 2,5% per ciclo + 2% al piano del boss (al massimo 20%); 4% nelle zone selvagge; mai in città, interni, arena e battaglie | 3 |
| `src/combattimento/8zzzzk_bilancio.js:35` | Nella Storia la probabilità dei Campioni cresce dello 0,4% per livello dell'eroe oltre il quinto (al massimo +12%, in tutto 32%) | 3 |
| `src/combattimento/8zzzzk_bilancio.js:30` | Quanti Campioni per piano: 2 + 1 ogni 10 livelli dell'eroe, + 1 dove c'è il boss; quelli in più tornano nemici normali (bilCamp81) | 3 |
| `src/combattimento/8zzw_maledizioni.js:29` | Maledizioni sui nemici: `veloci` velocità · 1,3 e ricarica · 0,85, `furia` attacco · 1,3. Nelle righe dopo: `orda` nemici · 1,5, `secco` niente pozioni, `fragile` vita dell'eroe · 0,7 | 4 |
| `src/combattimento/8zzzzc_chimere.js:111` | Nei dungeon 7 nemici su 100 sono chimere: vita · 1,3, esperienza · 1,5, mai insieme a un Campione | 4 |
| `src/combattimento/8zzzzk_bilancio.js:16` | Tomorrow: vita e attacco dei nemici +3% per livello della regione oltre l'ottavo | 7 |
| `src/combattimento/8zzzzq_minaccia.js:93` | Minaccia: per ogni livello vita +2% e attacco +1,5% (l'attacco non dei boss); dal quarto si accorcia la ricarica, fino a · 0,88 | 4 |
| `src/combattimento/8zzzzq_minaccia.js:51` | Livello della Minaccia: punti della storia (fino a 4, più la verità e l'Atto II) + 0,25 al giorno (al massimo 4) − quanto la si è abbassata; · 0,6 a Facile; da 0 a 10 | 4 |
| `src/base/5_game.js:5` | Critico: 5% più quello degli oggetti | 3 |
| `src/base/5_game.js:6` | Vita massima dell'eroe: 60 + 15 per livello + oggetti | 3 |
| `src/base/5_game.js:4` | Difesa: la somma di elmo, corazza e scudo, +25% con l'elisir | 3 |
| `src/base/5_game.js:13` | Tiro del colpo: attacco · mossa · (0,8–1,2); critico · 1,8, sicuro dopo una schivata a tempo | 3 |
| `src/base/5_game.js:139` | Il giro di gioco (righe dopo): eroe 3,9 caselle al secondo, abitanti 1,6; un nemico allertato insegue fino a 2,5 volte il suo raggio; un boss a metà vita si infuria una volta: velocità · 1,3, ricarica · 0,7, tre rinforzi se ne ha; colpo a terra ogni 7 s (5 da infuriato), raggio 2,6, 1,1 s di avviso, danno · 1,5 | 3 |
| `src/base/4_render.js:864` | I numeri delle mosse dei boss (righe dopo): carica 10 caselle al secondo e danno · 1,4; terremoto tre cerchi raggio 2 e · 1,3; pioggia 5 colpi (8 da infuriato) raggio 1,3; esplosione 12 proiettili (16) e · 0,8; teletrasporto a 2,6 caselle; cura 15% una volta sola sotto il 60%; scudo 2,4 s; tre rinforzi | 3 |
| `src/storia/8v_sfida.js:10` | Attesa fra due mosse di un boss, nella Storia: 5,4 s, 3,8 da infuriato, 3,1 nell'ultima furia, più un caso fino a 1,1 s | 3 |
| `src/combattimento/8zzu_boss.js:6` | Fasi dei boss: seconda sotto il 66% della vita, terza sotto il 33%. Al cambio 1,4 s di scudo; nella terza due rinforzi; ogni 8–10 s il punto debole si apre per 3 s | 3 |
| `src/combattimento/8zzu_boss.js:22` | Danno ai boss: · 2 sul punto debole, e quattro colpi lì lo stordiscono 3 s; · 1,5 da stordito | 3 |
| `src/storia/8v_sfida.js:20` | Branco: chi si accorge dell'eroe chiama i vicini (4,5 caselle nei dungeon, 3,2 fuori). Ultima furia: sotto il 25% della vita il boss ha velocità · 1,12 e ricarica · 0,85 | 3 |
| `src/base/4_render.js:1147` | Parata dei nemici: 18% (boss 12%), al massimo ogni 1,6 s; passa un quinto del danno | 3 |
| `src/base/4_render.js:1153` | Le quattro tecniche del Maestro: Palmo · 2,2 nel cono fino a 3,2 caselle, con spinta; Calcio · 1,6 intorno fino a 2,3 e 0,6 s senza danni; Ombra fino a 7 caselle, · 2,5 e sempre critico; Tigre cura il 30% e dà l'elisir di forza per 8 s | 3 |
| `src/base/4_render.js:891` | Riposo al falò nei dungeon: 3% della vita al secondo (5% fuori dalla Storia) entro 1,9 caselle, se nessun nemico allertato è entro 7 | 3 |
| `src/combattimento/8zu_combattimento.js:52` | Effetti di una mossa (righe dopo): stordimento e rallentamento durano il 35% sui boss; il sanguinamento fa il 12% del colpo a ogni battito; il furto di vita rende una parte del danno | 3 |
| `src/combattimento/8zu_combattimento.js:64` | Colpo a tempo («Perfetto!») · 1,3; la catena di fulmini fa il 70% dal secondo bersaglio, che dev'essere entro 3,6 caselle | 3 |
| `src/combattimento/8zu_combattimento.js:79` | Colpo caricato: danno · (0,65 + 0,85 · carica, da 0 a 1) | 3 |
| `src/combattimento/8zzg_azione.js:17` | Stamina massima: 100 + il livello (al massimo + 60). Il costo dei colpi è nella tabella STW, · 1,3 per il terzo della catena | 3 |
| `src/combattimento/8zzg_azione.js:24` | A zero si resta senza fiato finché la stamina non torna al 30%: niente corsa, schivate e colpi | 3 |
| `src/combattimento/8zzg_azione.js:41` | Il colpo caricato costa 26 di stamina + 14 per la carica | 3 |
| `src/combattimento/8zzg_azione.js:43` | Capriola (righe dopo): 0,34 s a 7,6 caselle al secondo, 0,36 s senza danni, 20 di stamina. Da fermo un passo indietro: 0,18 s a 7, 0,22 s senza danni, 12 di stamina. Mezzo secondo scarso (0,42) fra una e l'altra | 3 |
| `src/combattimento/8zzg_azione.js:80` | Corsa (righe dopo): + 1,95 caselle al secondo per 16 di stamina al secondo. La stamina torna dopo 0,65 s: 42 al secondo da fermo, 30 camminando | 3 |
| `src/combattimento/8zzzzzr_reattivo.js:90` | Prima di colpire i nemici avvisano per 0,5 s (i boss 0,42) e stanno fermi; il colpo arriva se l'eroe è ancora a portata. Schivare negli ultimi 0,3 s è una schivata perfetta | 3 |
| `src/combattimento/8zzzzzr_reattivo.js:39` | Contrattacco: per 1,6 s dopo una schivata perfetta il colpo fa danno doppio | 3 |
| `src/storia/8zd_biomi.js:76` | genBiome, a ogni ingresso: i nemici e quattro forzieri in più finiscono in caselle a caso, a più di 11 passi dall'entrata e a più di 5 caselle dal boss | 3 |
| `src/combattimento/8zzy_torre.js:20` | Torre: ogni salita ha un seme nuovo e quindi sale, nemici e leggi nuove; il livello è quello dell'eroe + 1,4 per piano | 5 |
| `src/corona/8zzzzu_cuore89.js:196` | Le colonne ⓐ e le isole ⓓ non si disegnano. La riga serve alle stanze del Cuore ma vale ovunque: nei dungeon le colonne restano ostacoli invisibili e le isole mancano | 3 |
| `src/base/8_main.js:1482` | Tabella locale degli oggetti in mano ai personaggi (scettro, libro, cesto…), 4627 caratteri, dentro npcModel | 3 |
| `src/base/8_main.js:1374` | Costruzione del personaggio dal codice compatto di NPS: capelli, barbe, cappelli, accessori e pose sono istruzioni, non dati | 3 |
| `src/base/8_main.js:726` | Corpo umano voxel con i gruppi delle pose; misure nel codice | 3 |
| `src/storia/8zs_modelli.js:55` | Corpo degli animali e delle bestie, misure nel codice; mBird per gli uccelli | 3 |
| `src/base/78_aspetto.js:68` | Modello dell'eroe da aspetto ed equipaggiamento (avvolto dal Natale) | 3 |
| `src/base/4_render.js:1849` | Modelli delle armi e delle armature in mano e nelle icone | 3 |
| `src/base/4_render.js:46` | Arredi 2D per lettera: un grande switch (più di cento casi) e altre dieci versioni; ogni caso è un modello fatto di box() | 3 |
| `src/base/8_main.js:424` | Arredi delle stanze del castello, delle case e dei segreti, per lettera | 3 |
| `src/base/8_main0_attivita.js:577` | Arredi degli interni con lettera uguale a quella dei dungeon | 3 |
| `src/base/4_render.js:30` | Aspetto degli edifici per stile (castello, tempio, faro, mulino, osservatorio…): circa venti stili, nove versioni | 3 |
| `src/base/4_render.js:1624` | Disegno di ogni tipo di entità (circa cento tipi, circa 60 involucri): molti modelli sono scritti qui | 3 |
| `src/base/4_render.js:522` | Modello delle navi con vele e cannoni, costruito sulle misure di SHK | 4 |
| `src/base/4_render.js:626` | Ornamenti dei muri per tema del dungeon | 3 |
| `src/base/3_world.js:35` | Mappa di Aldoria scritta a mano nel codice: strade, edifici, arredi, entità (sei involucri la modificano) | 3 |
| `src/base/3_world.js:110` | Mappa del Colosseo e delle gradinate | 4 |
| `src/base/3_world.js:123` | Trasforma le piante degli interni in stanze e aggiunge oggetti e uscite | 3 |
| `src/combattimento/8zzzze_dungeon.js:40` | Generatore dei dungeon attuale: stanze, corridoi, arredi, segreti, leve (sostituisce genDungeon) | 3 |
| `src/base/8_main.js:298` | Orari degli abitanti: chi dorme, chi lavora, ronda, mercato aperto | 3 |
| `src/base/75_tempo.js:62` | Colori del cielo ora per ora nell'orologio | 3 |
| `src/base/1_core.js:106` | Effetti sonori: 407 chiamate a tone() con frequenza, durata e onda scritte sul posto, più 9 nei plugin | 3 |
| `src/base/1_core.js:107` | Piccole melodie di premio e avviso: circa 135 chiamate a jingle() con le note sul posto | 3 |
| `src/base/1_core.js:76` | Rumori filtrati (passi, vento, colpi): 17 chiamate a nz() | 3 |
| `src/base/1_core.js:93` | Esecutore dei brani: come si combinano melodia, bassi, batteria e forma | 3 |
| `src/base/8_main.js:32` | Suoni della batteria, sintetizzati nel codice | 3 |
| `src/base/4_render.js:644` | Voce dei personaggi: altezza e ritmo ricavati dal nome | 3 |
| `src/base/4_render.js:1572` | Grido, ringhio (growl) e campana (vvBell): suoni speciali nel codice | 4 |
| `src/tomorrow/8zk_unici.js:63` | Generatore degli Unici da un seme: affissi, valori, nome, leggenda | 3 |
| `src/tomorrow/8zl_aperto.js:74` | Generatore dei contratti: tipo, bersaglio, frasi, premi | 7 |
| `src/tomorrow/8zo_tomorrow.js:232` | Generatore dei contratti di Tomorrow | 7 |
| `src/tomorrow/8zo_tomorrow.js:94` | Regioni del mondo infinito da un seme: bioma, livello, nome, musica, nemici | 7 |
| `src/tomorrow/8zz_borghi.js:14` | Pianta dei borghi: strade, lotti, piazza | 7 |
| `src/tomorrow/8zz_borghi.js:147` | Edifici speciali delle città con posto e colori | 7 |
| `src/tomorrow/8zzc_gestione.js:49` | Bilancio del borgo: abitanti, cibo, felicità, tasse, produzione | 7 |
| `src/tomorrow/8zzj_legna.js:30` | La legna di ogni edificio costa il triplo (o 8 per livello se manca): SETCO da sola non dà il costo vero | 7 |
| `src/tomorrow/8zzzc_carovane.js:14` | Prezzo delle merci nelle città, cambia ogni settimana | 7 |
| `src/base/8_main0_attivita.js:70` | Quale pesce abbocca, forza e combattimento della canna | 5 |
| `src/base/8_main0_attivita.js:369` | Partenza delle battaglie campali: risorse, basi, Generale Varg | 5 |
| `src/base/8_main0_attivita.js:451` | Comandi delle battaglie: costi, ordini, abilità | 5 |
| `src/sistemi/8zzzh_eventi.js:14` | Quale evento capita e dove, dal numero della mezz'ora | 5 |
| `src/sistemi/8zzzh_eventi.js:48` | Merce del mercante delle terre lontane | 5 |
| `src/combattimento/8zzy_torre.js:17` | Torre: dal giorno dipendono solo le tre benedizioni offerte e la classifica | 5 |
| `src/storia/8zzzx_thalassa3.js:208` | Modelli scritti nel disegno delle entità di Thalassa | 4 |
| `src/storia/8zzzzzz_killerdragon.js:33` | Modello di Teo; subito sotto quello di Carlo | 4 |
| `src/atto3/8zzzzzzz_a3_stato.js:147` | Modelli dei portali dell'Atto III | 4 |
| `src/atto3/8zzzzzzz_a3e_dopo.js:51` | Modello del memoriale in piazza | 4 |
| `src/voxeliaverse/8zzzzw_riva.js:42` | Modello delle porte della Riva | 4 |
| `src/storia/8zd_biomi2.js:286` | Descrizioni delle zone selvagge nella mappa (tabella locale) | 3 |
| `src/storia/8zd_biomi.js:31` | Generatore dei biomi: bordo, sentieri, risorse. Il terreno esce da un seme fisso, nemici e forzieri no: vedi la regola con genBiome più sotto | 3 |
| `src/combattimento/8zzzzd_serraglio.js:50` | Posti e nomi delle stazioni del Serraglio | 5 |
| `src/head.html:179` | Pagina iniziale: scelta della modalità, racconto, nome, difficoltà, codice stanza (46 KB con lo stile; 15 testi lunghi) | 3 |

Testi:

| Dove | Che cos'è | Tappa |
|---|---|---|
| `src/base/6_ui.js:4` | Obiettivo della storia per ogni fase (7 testi, 329 caratteri; storyObj) | 3 |
| `src/base/6_ui.js:119` | Dialoghi del Re, del Saggio, della gatta e bottoni delle botteghe (45 testi, 2603 caratteri; npcHTML) | 3 |
| `src/base/6_ui.js:33` | Finestre di Ugo, Borin, Mira, arena, casinò, diario, classifica, baule, duello: testi, prezzi e quote di vincita (110 testi, 5968 caratteri; pn) | 3 |
| `src/base/6_ui.js:214` | Nomi e spiegazioni delle impostazioni (69 testi, 5108 caratteri; setBody) | 3 |
| `src/base/6_ui.js:6` | Zaino, profilo, dettagli degli oggetti, blackjack, slot, scambi (151 testi, 6493 caratteri, nel resto del file) | 3 |
| `src/base/5_game.js:98` | Frasi quando si usa qualcosa: forzieri, vaso di terra (sorpresa), frammenti, canna mancante (13 testi, 550 caratteri; act) | 3 |
| `src/base/5_game.js:12` | Messaggi di storia, missioni e dungeon completato (20 testi, 564 caratteri, nel resto del file) | 3 |
| `src/base/4_render.js:1507` | Il professor Moreau e lo scavo (6 testi, 356 caratteri; moreauHTML) | 4 |
| `src/base/4_render.js:1414` | Il sogno in eldoriano e la sua traduzione (6 testi, 418 caratteri; dreamTick, dreamTranslate, dreamStart) | 4 |
| `src/base/4_render.js:1515` | Scavo per entrare ad Aldoria Vecchia (14 testi, 898 caratteri; digHTML, digDone, digOpen) | 4 |
| `src/base/4_render.js:1568` | Reliquie e porta del covo del culto (9 testi, 469 caratteri; reliqTake, cultDoor) | 4 |
| `src/base/4_render.js:689` | Battaglia navale e premi (Sciabola di Scarlatto) (9 testi, 267 caratteri; navWin, navStart, navEnd) | 4 |
| `src/base/4_render.js:1165` | Il Maestro delle tecniche (5 testi, 240 caratteri; masterHTML, buySkill) | 4 |
| `src/base/4_render.js:320` | Resto delle finestre e dei messaggi: Gino, zaini, vetrine, cancelli, mappa e locandina, Porto (154 testi, 7275 caratteri, nel resto del file) | 4 |
| `src/base/8_main.js:503` | La verità su Malakar, il settimo frammento, il vero finale e i premi (21 testi, 1277 caratteri; truthHTML, shard7, trueEnding) | 4 |
| `src/base/8_main.js:412` | Segreti trovati e premi (1000 monete al completamento) (10 testi, 346 caratteri; secretFind, secretsHTML) | 4 |
| `src/base/8_main.js:9` | Doni del Re, arresto, chiave della cella, mulino riparato, finestra di dialogo, guida iniziale (59 testi, 3442 caratteri, nel resto del file) | 4 |
| `src/base/8_main0_attivita.js:371` | Battaglie campali: ordini, avvisi, esito (34 testi, 1307 caratteri; warUI, warSetup, warGen, warCmd, warEnd, warGo) | 5 |
| `src/base/8_main0_attivita.js:71` | Pesca: abbocco, lotta, cattura, diario dei pesci (42 testi, 1454 caratteri; fishStart, fishTick, fishLand, fishHTML, fdiaHTML, fishPanel) | 5 |
| `src/base/8_main0_attivita.js:554` | Manuel: risposte scontrose e cosa succede se insisti (9 testi, 610 caratteri; manAsk) | 5 |
| `src/base/8_main0_attivita.js:76` | Uscite in barca con Stefano e altri messaggi (50 testi, 1998 caratteri, nel resto del file) | 5 |
| `src/base/3_world.js:29` | Nomi di portali e cartelli messi dal generatore delle mappe (10 testi, 273 caratteri, nel resto del file) | 3 |
| `src/base/7_net.js:12` | Messaggi della rete, scambi, comandi dell'amministratore (60 testi, 1777 caratteri, nel resto del file) | 6 |
| `src/base/78_aspetto.js:109` | Finestra dell'aspetto (9 testi, 698 caratteri, nel resto del file) | 3 |
| `src/base/79_hudedit.js:17` | Personalizzazione dell'HUD (24 testi, 1891 caratteri, nel resto del file) | 3 |
| `src/base/8_main2_avvio.js:13` | Messaggi di benvenuto della prima partita e cursori (8 testi, 895 caratteri, nel resto del file) | 3 |
| `src/base/77_scene.js:30` | Titoli delle scene: livello, sconfitta, boss, zona (9 testi, 175 caratteri, nel resto del file) | 3 |
| `src/base/2_data.js:24` | Riga degli oggetti (2 testi, 43 caratteri, nel resto del file) | 3 |
| `src/base/75_tempo.js:19` | Avviso del nuovo giorno (1 testi, 62 caratteri, nel resto del file) | 3 |
| `src/combattimento/8zu_combattimento.js:55` | Descrizione delle mosse delle armi e colpo caricato (26 testi, 644 caratteri, nel resto del file) | 3 |
| `src/combattimento/8zzg_azione.js:24` | Resistenza, corsa, bersaglio bloccato (8 testi, 561 caratteri, nel resto del file) | 3 |
| `src/combattimento/8zzzzzr_reattivo.js:99` | Schivata perfetta e contrattacco (2 testi, 34 caratteri, nel resto del file) | 3 |
| `src/combattimento/8zzzzk_bilancio.js:37` | Avvisi del bilanciamento (8 testi, 211 caratteri, nel resto del file) | 3 |
| `src/combattimento/8zv_domare.js:24` | Domatura: sigilli, legame, compagni in campo (34 testi, 1400 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzzz_compagni.js:34` | Compagni: rarità, varianti, scambi (25 testi, 1158 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzzzd_serraglio.js:50` | Serraglio: mutazioni, potenziamenti, recinti, uova (82 testi, 3773 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzzn_animali.js:84` | Animali da compagnia: acquisto e nome (19 testi, 608 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzzzc_chimere.js:45` | Fusione delle armi chimera (20 testi, 988 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzy_torre.js:57` | Torre della Corona: piani, benedizioni, fine salita (33 testi, 1570 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzz_scavo.js:12` | Scavi e cave segrete (11 testi, 325 caratteri, nel resto del file) | 5 |
| `src/combattimento/8zzu_boss.js:13` | Frasi dei boss al cambio di fase (5 testi, 150 caratteri, nel resto del file) | 4 |
| `src/combattimento/8zzv_leve.js:18` | Leve doppie dei dungeon (10 testi, 389 caratteri, nel resto del file) | 4 |
| `src/combattimento/8zzw_maledizioni.js:17` | Maledizioni dei dungeon (10 testi, 651 caratteri, nel resto del file) | 4 |
| `src/combattimento/8zzx_armi.js:20` | Armi leggendarie che crescono e tecniche (7 testi, 187 caratteri, nel resto del file) | 4 |
| `src/combattimento/8zzzzb_elementi.js:39` | Elementi: infusione ed essenze (14 testi, 508 caratteri, nel resto del file) | 4 |
| `src/combattimento/8zzzze_dungeon.js:43` | Nomi delle stanze e avvisi dei dungeon (5 testi, 72 caratteri, nel resto del file) | 3 |
| `src/combattimento/8zzzzq_minaccia.js:63` | Minaccia del regno (24 testi, 1126 caratteri, nel resto del file) | 4 |
| `src/combattimento/8zzzzr_notti.js:14` | Notti di nebbia e invasioni (11 testi, 512 caratteri, nel resto del file) | 4 |
| `src/controller/1c_tasti.js:81` | Cambio dei tasti (2 testi, 96 caratteri, nel resto del file) | 3 |
| `src/controller/8tz_controller.js:45` | Impostazioni e prova del controller (52 testi, 3278 caratteri, nel resto del file) | 3 |
| `src/controller/9i_tasti_vista.js:42` | Nomi dei tasti nei testi (10 testi, 234 caratteri, nel resto del file) | 3 |
| `src/grafica/8zf_xr.js:25` | Avvio della VR (4 testi, 201 caratteri, nel resto del file) | 8 |
| `src/grafica/8zg_xrui.js:65` | Pannelli VR (6 testi, 199 caratteri, nel resto del file) | 8 |
| `src/grafica/8zh_xr3d.js:99` | Diorama VR (1 testi, 53 caratteri, nel resto del file) | 8 |
| `src/grafica/8zi_xrfp.js:71` | Menu della VR in prima persona (15 testi, 1531 caratteri, nel resto del file) | 8 |
| `src/grafica/8zm_3d.js:37` | Avvisi del vecchio 3D (12 testi, 490 caratteri, nel resto del file) | 2 |
| `src/grafica/8zn_pausa.js:7` | Menu di pausa e opzioni 3D (31 testi, 2705 caratteri, nel resto del file) | 3 |
| `src/grafica/8zzl_grafica.js:29` | Impostazioni grafiche (31 testi, 1559 caratteri, nel resto del file) | 3 |
| `src/corona/8zzr_corona.js:104` | Schede delle gemme nel menu a Corona (13 testi, 922 caratteri, nel resto del file) | 3 |
| `src/corona/8zzzzf_zaffiro.js:16` | Sblocco di Tomorrow (2 testi, 90 caratteri, nel resto del file) | 4 |
| `src/corona/8zzzzh_corona80.js:31` | Album delle sei gemme e arena del Cuore (52 testi, 3155 caratteri, nel resto del file) (l'album è vivo; l'arena e le sue ondate sono state tolte nella 8.9) | 4 |
| `src/corona/8zzzzu_cuore89.js:67` | Enigmi delle sei stanze del Cuore: spiegazioni e soluzioni (28 testi, 865 caratteri; cu9Room, cu9Solve, zaf9Press, act) | 4 |
| `src/corona/8zzzzu_cuore89.js:105` | Gemme prese, ingresso e uscita dal Cuore (37 testi, 1273 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzz_aldoria_fasi.js:106` | Tabella di testi di Aldoria che cambia con la storia: fiume, manifesti, memoriale, cantieri (6121 caratteri, IT ed EN insieme) (51 testi, 5592 caratteri; alTesto) | 4 |
| `src/storia/8zzzzzz_aldoria_fasi.js:241` | Il libro della Dimensione A502 e lo scavo nel fiume (12 testi, 1323 caratteri; a502Show, alScava) | 4 |
| `src/storia/8zzzzzz_aldoria_fasi.js:16` | Arredi, personaggi e segreti delle fasi di Aldoria (32 testi, 589 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzz_killerdragon.js:226` | Killer Dragon: dialoghi di Carlo, Marisol e Teo (39 testi, 2348 caratteri; npcHTML) | 4 |
| `src/storia/8zzzzzz_killerdragon.js:184` | Killer Dragon: cattura, tavolo e accuse costruite su quello che ha fatto il giocatore (54 testi, 4134 caratteri; kdArresta, kdTavoloFilm, kdCrimini) | 4 |
| `src/storia/8zzzzzz_killerdragon.js:24` | Killer Dragon: obiettivi e indizi (54 testi, 1822 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzs_atto2.js:231` | Premi dell'Atto II (10 testi, 342 caratteri; a2Reward) | 4 |
| `src/storia/8zzzzs_atto2.js:143` | Atto II: iscrizioni, arrivi, boss, passi (62 testi, 2351 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzu_atto1.js:22` | Atto I: capitoli, voci, blocchi delle vecchie partite (20 testi, 591 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzv_tolomino.js:43` | Torre di Tolomino (10 testi, 279 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzw_ciambellano.js:22` | Il Ciambellano divorato: battute, premio e Gazzetta dell'arresto (37 testi, 1966 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzy_gazzetta.js:43` | Edicola e lettura della Gazzetta (18 testi, 465 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzzzz_carlo.js:45` | Carlo prima dell'indagine (4 testi, 90 caratteri, nel resto del file) | 4 |
| `src/storia/8v_abominio.js:33` | Scontro con l'Abominio, Elara, fantasma di Malakar (23 testi, 1435 caratteri, nel resto del file) | 4 |
| `src/storia/8v_sfida.js:23` | Campioni (3 testi, 82 caratteri, nel resto del file) | 4 |
| `src/storia/8zd_biomi2.js:286` | Descrizioni dei biomi e degli interni selvaggi (18 testi, 992 caratteri, nel resto del file) | 3 |
| `src/storia/8zzzs_oltremare.js:112` | Thalassa: dialoghi dell'Oracolo, della Regina Nerea e della Capitana Marina (22 testi, 2576 caratteri; X43P.ore48, X43P.ner48, X43P.mar48) | 4 |
| `src/storia/8zzzs_oltremare.js:104` | Santuari della giungla e premio (Corona di Corallo) (13 testi, 444 caratteri; olShrine, olReward) | 4 |
| `src/storia/8zzzs_oltremare.js:62` | Thalassa: Zefiro, viaggio, passi (16 testi, 558 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzu_thalassa2.js:47` | Indagine sulla Perla di Giada: dialoghi e indizi (22 testi, 2134 caratteri; X43P.ner48, act) | 4 |
| `src/storia/8zzzu_thalassa2.js:37` | Tavolette e premio della Perla (Scudo della Perla) (16 testi, 985 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzx_thalassa3.js:73` | Nomi dei luoghi di Thalassa e della giungla (18 testi, 414 caratteri, nel resto del file) | 4 |
| `src/storia/8zzzq_scelte.js:22` | Resa dei boss, dilemma del giorno, alleati, titoli della Voce (50 testi, 2726 caratteri, nel resto del file) | 4 |
| `src/storia/8y_film2.js:113` | Titolo e frasi dei ricordi dei frammenti: i film nascono da una funzione (2 testi, 59 caratteri; frFilm) | 4 |
| `src/storia/8y_film2.js:75` | Galleria dei filmati (8 testi, 543 caratteri, nel resto del file) | 4 |
| `src/storia/8y_film.js:201` | Comandi durante i filmati (2 testi, 32 caratteri, nel resto del file) | 3 |
| `src/storia/8zb_mappa.js:15` | Mappa di zona e legenda (24 testi, 690 caratteri, nel resto del file) | 3 |
| `src/storia/8zr_caricamento.js:43` | Passi del caricamento e riassunto della partita (37 testi, 1052 caratteri, nel resto del file) | 3 |
| `src/storia/8t_touch.js:6` | Pulsanti del tocco (16 testi, 737 caratteri, nel resto del file) | 3 |
| `src/atto3/8zzzzzzz_a3f_filmati.js:180` | Titoli di coda dell'Atto III (34 testi, 656 caratteri; A3TIT) | 4 |
| `src/atto3/8zzzzzzz_a3f_filmati.js:188` | Galleria e fine dell'Atto III (13 testi, 299 caratteri, nel resto del file) | 4 |
| `src/atto3/8zzzzzzz_a3_stato.js:81` | Atto III: portali, obiettivi, dialoghi (32 testi, 833 caratteri, nel resto del file) | 4 |
| `src/atto3/8zzzzzzz_a3b_compagni.js:18` | Compagni di battaglia (4 testi, 52 caratteri, nel resto del file) | 4 |
| `src/atto3/8zzzzzzz_a3c_nemici.js:54` | Scontro finale (1 testi, 8 caratteri, nel resto del file) | 4 |
| `src/atto3/8zzzzzzz_a3d_zone.js:30` | Oggetti delle zone dell'Atto III (3 testi, 24 caratteri, nel resto del file) | 4 |
| `src/atto3/8zzzzzzz_a3e_dopo.js:46` | Memoriale e città dopo la guerra (14 testi, 467 caratteri, nel resto del file) | 4 |
| `src/atto3/8zzzzzzz_a3g_phobes.js:14` | Il cristallo Phobes (17 testi, 723 caratteri, nel resto del file) | 4 |
| `src/voxeliaverse/8zzzzw_riva.js:34` | Riva: dialoghi del Senzaforma, porte, pagine (59 testi, 2677 caratteri, nel resto del file) | 4 |
| `src/voxeliaverse/8zzzzx_realta.js:26` | Le quattro realtà: arrivi, sconfitte, pagine (15 testi, 727 caratteri, nel resto del file) | 4 |
| `src/voxeliaverse/8zzzzy_filmati.js:83` | Galleria dei filmati delle realtà (6 testi, 136 caratteri, nel resto del file) | 4 |
| `src/sistemi/8zzzk_mestieri.js:68` | Mestieri: finestra, qualità, fusione, tempra, Lama del drago (46 testi, 1894 caratteri; X43P.mest47, mstMake) | 5 |
| `src/sistemi/8zzzk_mestieri.js:60` | Mestieri: assaggi, livelli, cibo attivo (15 testi, 427 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzf_cavalli.js:15` | Cavalli: stallo, corsa, tempi (28 testi, 1186 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzh_eventi.js:23` | Eventi del mondo: annunci e mercante (20 testi, 559 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzi_scoperte.js:19` | Diario delle scoperte: categorie, traguardi, premi (13 testi, 459 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzl_casa.js:29` | Lavagna e mensola dei trofei (27 testi, 1291 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzm_foto.js:24` | Modalità foto e galleria (28 testi, 1501 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzo_carte.js:45` | Gioco di carte: regole, partite, premi (46 testi, 1582 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzp_incroci.js:17` | Incroci e mutazioni (21 testi, 942 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzt_classifiche.js:18` | Classifiche settimanali (22 testi, 1180 caratteri, nel resto del file) | 6 |
| `src/sistemi/8zzm_novita.js:14` | Allevamento, scelta della musica, novità (46 testi, 2458 caratteri, nel resto del file) | 7 |
| `src/sistemi/8zzta_frasi.js:116` | Frasi del menu nei giorni di festa (7 testi, 119 caratteri, nel resto del file) | 3 |
| `src/sistemi/8zzt_versioni.js:11` | Elenco delle versioni (10 testi, 1012 caratteri, nel resto del file) | 8 |
| `src/sistemi/8zzzv_sovrascrivi.js:13` | Conferma prima di cancellare una partita (42 testi, 1939 caratteri, nel resto del file) | 3 |
| `src/sistemi/8zzzw_correzioni.js:21` | Benedizioni fuori dalla Torre (1 testi, 128 caratteri, nel resto del file) | 5 |
| `src/sistemi/8zzzy_eroe.js:22` | Esporta e importa l'eroe (43 testi, 1989 caratteri, nel resto del file) | 8 |
| `src/sistemi/8zzzzi_avvisi.js:26` | Avvisi a schermo (1 testi, 15 caratteri, nel resto del file) | 3 |
| `src/natale/8zzzzzzzz_natale.js:57` | Natale: regali del giorno, pupazzi, renna, titoli (55 testi, 2356 caratteri, nel resto del file) | 5 |
| `src/tomorrow/8zo_tomorrow.js:182` | Tomorrow: battute degli abitanti e frasi dei contratti (tabella locale) (48 testi, 1891 caratteri; twNpc, twGenC) | 7 |
| `src/tomorrow/8zl_aperto.js:89` | Contratti: titoli, racconti e obiettivi composti a pezzi (36 testi, 1433 caratteri; owGen) | 7 |
| `src/tomorrow/8zo_tomorrow.js:99` | Tomorrow: arrivo, dungeon, mappa (20 testi, 1480 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zl_aperto.js:130` | Contratti: lista, consegna, fama (69 testi, 3082 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zk_unici.js:22` | Unici: descrizioni degli affissi, scheda, scambi (51 testi, 1829 caratteri, nel resto del file) | 3 |
| `src/tomorrow/8zp_vivo.js:26` | Accampamenti, abitanti, viandanti, gemme (75 testi, 3116 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zq_mappa.js:36` | Mappa di Tomorrow (71 testi, 3958 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zt_mondo.js:49` | Accampamenti (2 testi, 83 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zw_regno.js:21` | Regno: conquista, fondazione, stemma, edifici (126 testi, 5022 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zx_guerre.js:14` | Assedi tra giocatori (45 testi, 1403 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zy_tw_film.js:134` | Cimeli dei re (11 testi, 552 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zz_borghi.js:94` | Venditori dei borghi (5 testi, 226 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzb_editborgo.js:83` | Editor del borgo (54 testi, 2647 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzc_gestione.js:57` | Gestione del borgo e diario dei giorni (53 testi, 2221 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzd_editor2.js:13` | Editor del borgo, seconda versione (58 testi, 3068 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zze_esercito.js:20` | Esercito (45 testi, 1319 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzf_miniere.js:61` | Miniera e reperti (18 testi, 697 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzh_casa.js:42` | Casa del giocatore: modelli, arredo, cauzione (100 testi, 5364 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzi_citta.js:23` | Città: materiali, prezzi (31 testi, 1189 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzj_legna.js:12` | Taglio della legna (1 testi, 20 caratteri, nel resto del file) | 5 |
| `src/tomorrow/8zzk_viaggio.js:13` | Viaggio tra le gemme (18 testi, 740 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzn_fazione.js:19` | Fazioni dei giocatori: ruoli, permessi, tesoro (74 testi, 4720 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzq_ordine.js:38` | Riordino del borgo e mura (18 testi, 1185 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzza_cittadini.js:19` | Cittadini: felicità, proteste, tasse (24 testi, 751 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzb_meteo.js:29` | Stagioni e tempo (15 testi, 489 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzc_carovane.js:19` | Carovane e imboscate (54 testi, 1777 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzd_blocchi.js:22` | Blocchi da costruzione (9 testi, 427 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzze_assedi.js:19` | Assedi tra fazioni (40 testi, 1408 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzr_bacheca.js:16` | Bacheca delle missioni tra giocatori (36 testi, 1914 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzs_acqua.js:46` | Acqua condivisa del borgo (24 testi, 1304 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzt_stagione.js:15` | Stagioni a tempo (20 testi, 871 caratteri, nel resto del file) | 7 |
| `src/tomorrow/8zzzu_azioni.js:16` | Azioni rapide del regno (23 testi, 796 caratteri, nel resto del file) | 7 |
| `src/studio/8_main1_studio.js:1526` | Mondo d'esempio completo dello Studio: mappe, personaggi, dialoghi, missioni, filmati (103 testi, 4726 caratteri; edSampleWorld) | 8 |
| `src/studio/8_main1_studio.js:1286` | Controllo del mondo: elenco degli errori spiegati (50 testi, 1688 caratteri; edCheck) | 8 |
| `src/studio/8_main1_studio.js:139` | Editor dei mondi: pannelli di mappe, personaggi, oggetti, missioni, musica, filmati (838 testi, 54499 caratteri, nel resto del file) | 8 |
| `src/studio/8z_mondi.js:12` | Voxelia Mondi: pubblicazione, voti, commenti, registrazione (287 testi, 15123 caratteri, nel resto del file) | 8 |
| `server.js:80` | Server: costi dell'arena, punti dei duelli, limiti e messaggi (circa 300 testi, 12.000 caratteri) | 6 |
| `plugins/tesoro.config.json:2` | Caccia al tesoro: nascondigli e indizi nel file di configurazione (circa 80 testi, 3700 caratteri) | 6 |
| `plugins/housing.js:1` | Plugin del server: 29 file (albo, bacheca, boss, classifiche, discoteca, emote, esempio, fazioni, foto, giornaliero, gruppi, guardiano, guardieladri, housing, hub, lavagna, mercato, notti, pesca, posta, sindaco, speedrun, stress, taglie, territori, tesoro, torneo, torre, tpa) con testi, regole e premi propri; il più grande è housing (circa 255 testi, 15.000 caratteri) | 6 |

## Funzioni che cambiano i numeri

Trovate da `tools/estrai/regole.mjs` cercando nei sorgenti chi tocca vita, forza dei nemici, oro o esperienza. Prima di dire finita una
tappa si controlla che le sue siano state guardate tutte.

| Dove | Funzione | Che cosa tocca | Spiegata sopra |
|---|---|---|---|
| `src/base/2_data.js:20` | `item` | vita, a sorte | sì |
| `src/base/2_data.js:27` | `uniq` | vita |  |
| `src/base/2_data.js:31` | `arItem` | vita |  |
| `src/base/4_render.js:576` | `buyRod` | oro |  |
| `src/base/4_render.js:577` | `sellR` | oro |  |
| `src/base/4_render.js:666` | `buyStk` | oro |  |
| `src/base/4_render.js:677` | `rentRoom` | oro |  |
| `src/base/4_render.js:694` | `navTick` | vita, a sorte |  |
| `src/base/4_render.js:858` | `buyBag` | oro |  |
| `src/base/4_render.js:864` | `bossAI` | vita | sì |
| `src/base/4_render.js:891` | `campTick` | vita, a sorte | sì |
| `src/base/4_render.js:1002` | `dimTick` | vita |  |
| `src/base/4_render.js:1010` | `duelTick` | vita |  |
| `src/base/4_render.js:1012` | `duelShoot` | vita |  |
| `src/base/4_render.js:1056` | `beginDim` | vita |  |
| `src/base/4_render.js:1068` | `dimDie` | vita |  |
| `src/base/4_render.js:1153` | `useSkill` | vita | sì |
| `src/base/4_render.js:1163` | `learnSkill` | oro |  |
| `src/base/4_render.js:1179` | `navExtra` | vita, a sorte |  |
| `src/base/4_render.js:1208` | `navWin` | oro, esperienza |  |
| `src/base/4_render.js:1395` | `sleepBed` | vita, a sorte |  |
| `src/base/4_render.js:1514` | `buyPick` | oro |  |
| `src/base/4_render.js:1520` | `digHit` | vita |  |
| `src/base/4_render.js:1567` | `reliqTake` | oro, a sorte |  |
| `src/base/5_game.js:9` | `recalc` | vita |  |
| `src/base/5_game.js:12` | `gainXP` | vita, esperienza |  |
| `src/base/5_game.js:20` | `hurtE` | vita | sì |
| `src/base/5_game.js:23` | `hurtP` | vita | sì |
| `src/base/5_game.js:24` | `kill` | oro, esperienza, a sorte | sì |
| `src/base/5_game.js:48` | `die` | vita | sì |
| `src/base/5_game.js:67` | `area` | vita |  |
| `src/base/5_game.js:72` | `pot` | vita |  |
| `src/base/5_game.js:82` | `qTurn` | oro, esperienza | sì |
| `src/base/5_game.js:92` | `act` | oro, a sorte | sì |
| `src/base/5_game.js:139` | `upd` | vita, forza dei nemici | sì |
| `src/base/6_ui.js:138` | `story` | oro, esperienza |  |
| `src/base/6_ui.js:160` | `bjDeal` | oro |  |
| `src/base/6_ui.js:161` | `bjEnd` | oro |  |
| `src/base/6_ui.js:170` | `bjDouble` | oro |  |
| `src/base/6_ui.js:173` | `cplay` | oro |  |
| `src/base/6_ui.js:180` | `pay` | oro |  |
| `src/base/6_ui.js:181` | `buy` | oro |  |
| `src/base/6_ui.js:183` | `forge` | oro |  |
| `src/base/6_ui.js:185` | `upg` | oro |  |
| `src/base/6_ui.js:186` | `sell` | oro |  |
| `src/base/6_ui.js:187` | `sellAll` | oro |  |
| `src/base/6_ui.js:188` | `heal` | vita |  |
| `src/base/6_ui.js:189` | `rest` | vita, oro |  |
| `src/base/7_net.js:64` | `netTick` | vita |  |
| `src/base/7_net.js:96` | `admCmd` | vita, oro, esperienza |  |
| `src/base/7_net.js:104` | `pvpHurt` | vita |  |
| `src/base/7_net.js:129` | `trDone` | oro |  |
| `src/base/8_main.js:411` | `secretFind` | oro, esperienza |  |
| `src/base/8_main.js:570` | `occTick` | vita, a sorte |  |
| `src/base/8_main.js:636` | `trueEnding` | vita, oro, esperienza |  |
| `src/base/8_main.js:679` | `kingGifts` | vita |  |
| `src/base/8_main0_attivita.js:387` | `warTick` | vita, a sorte |  |
| `src/base/8_main0_attivita.js:432` | `warHit` | vita, a sorte |  |
| `src/base/8_main0_attivita.js:434` | `kill` | esperienza |  |
| `src/base/8_main0_attivita.js:440` | `warEnd` | vita, oro, esperienza |  |
| `src/base/8_main0_attivita.js:540` | `die` | vita |  |
| `src/base/8_main0_attivita.js:553` | `manAsk` | oro, a sorte |  |
| `src/base/8_main2_avvio.js:10` | `begin` | vita |  |
| `src/combattimento/8zu_combattimento.js:52` | `cbHurt` | vita | sì |
| `src/combattimento/8zu_combattimento.js:115` | `upd` | vita, a sorte |  |
| `src/combattimento/8zv_domare.js:31` | `domTick` | vita, a sorte |  |
| `src/combattimento/8zv_domare.js:43` | `domSummon` | vita |  |
| `src/combattimento/8zv_domare.js:47` | `domDismiss` | vita |  |
| `src/combattimento/8zv_domare.js:48` | `domPetTick` | vita |  |
| `src/combattimento/8zv_domare.js:68` | `domXP` | vita, esperienza |  |
| `src/combattimento/8zv_domare.js:91` | `domBuy` | oro |  |
| `src/combattimento/8zv_domare.js:93` | `domRest` | vita |  |
| `src/combattimento/8zv_domare.js:122` | `save` | vita |  |
| `src/combattimento/8zzw_maledizioni.js:26` | `act` | oro |  |
| `src/combattimento/8zzw_maledizioni.js:29` | `mk` | forza dei nemici | sì |
| `src/combattimento/8zzw_maledizioni.js:32` | `recalc` | vita |  |
| `src/combattimento/8zzw_maledizioni.js:34` | `kill` | oro, a sorte |  |
| `src/combattimento/8zzx_armi.js:25` | `wpnSpecial` | vita |  |
| `src/combattimento/8zzy_torre.js:20` | `torStart` | vita | sì |
| `src/combattimento/8zzy_torre.js:44` | `genWild` | vita, forza dei nemici, a sorte |  |
| `src/combattimento/8zzy_torre.js:73` | `torWave` | vita, forza dei nemici |  |
| `src/combattimento/8zzy_torre.js:85` | `torBless` | vita |  |
| `src/combattimento/8zzy_torre.js:88` | `torEnd` | vita, oro, esperienza |  |
| `src/combattimento/8zzy_torre.js:95` | `upd` | vita |  |
| `src/combattimento/8zzy_torre.js:98` | `recalc` | vita |  |
| `src/combattimento/8zzy_torre.js:99` | `hurtE` | vita |  |
| `src/combattimento/8zzy_torre.js:101` | `kill` | vita, oro |  |
| `src/combattimento/8zzy_torre.js:106` | `die` | vita |  |
| `src/combattimento/8zzz_scavo.js:16` | `digDo` | oro |  |
| `src/combattimento/8zzzn_animali.js:73` | `aniFind` | oro, a sorte |  |
| `src/combattimento/8zzzn_animali.js:87` | `aniBuy` | oro |  |
| `src/combattimento/8zzzz_compagni.js:68` | `pvRemote` | vita |  |
| `src/combattimento/8zzzz_compagni.js:130` | `pvTrDone` | vita |  |
| `src/combattimento/8zzzzb_elementi.js:49` | `elProc` | vita |  |
| `src/combattimento/8zzzzb_elementi.js:88` | `infDo` | oro |  |
| `src/combattimento/8zzzzc_chimere.js:50` | `mxMake` | vita, a sorte |  |
| `src/combattimento/8zzzzc_chimere.js:69` | `fuDo` | vita, oro |  |
| `src/combattimento/8zzzzc_chimere.js:111` | `mk` | vita | sì |
| `src/combattimento/8zzzzd_serraglio.js:72` | `petApply55` | vita |  |
| `src/combattimento/8zzzzd_serraglio.js:97` | `srUp` | oro |  |
| `src/combattimento/8zzzzd_serraglio.js:109` | `srEl` | oro |  |
| `src/combattimento/8zzzzd_serraglio.js:111` | `srSz` | oro |  |
| `src/combattimento/8zzzzd_serraglio.js:122` | `srForm` | oro |  |
| `src/combattimento/8zzzzd_serraglio.js:127` | `srTrain` | vita |  |
| `src/combattimento/8zzzzd_serraglio.js:143` | `srEgg` | oro |  |
| `src/combattimento/8zzzzd_serraglio.js:145` | `srHatch` | vita |  |
| `src/combattimento/8zzzzk_bilancio.js:16` | `mk` | vita, forza dei nemici | sì |
| `src/combattimento/8zzzzk_bilancio.js:17` | `bilCamp81` | vita, forza dei nemici, esperienza |  |
| `src/combattimento/8zzzzq_minaccia.js:93` | `mk` | vita, forza dei nemici | sì |
| `src/combattimento/8zzzzq_minaccia.js:98` | `af86Give` | vita, forza dei nemici |  |
| `src/combattimento/8zzzzq_minaccia.js:159` | `af86Tick` | vita |  |
| `src/combattimento/8zzzzq_minaccia.js:172` | `kill` | forza dei nemici |  |
| `src/combattimento/8zzzzr_notti.js:13` | `nt86Tick` | forza dei nemici |  |
| `src/combattimento/8zzzzr_notti.js:45` | `iv86Win` | oro, esperienza |  |
| `src/combattimento/8zzzzzr_reattivo.js:92` | `upd` | vita |  |
| `src/storia/8v_abominio.js:50` | `occTick` | vita, forza dei nemici, a sorte |  |
| `src/storia/8v_sfida.js:13` | `eliteMk` | vita, forza dei nemici, esperienza | sì |
| `src/storia/8v_sfida.js:15` | `mk` | vita, forza dei nemici | sì |
| `src/storia/8v_sfida.js:20` | `upd` | forza dei nemici | sì |
| `src/storia/8v_sfida.js:29` | `kill` | oro, a sorte |  |
| `src/storia/8x_dev.js:61` | `devBody` | vita, oro |  |
| `src/storia/8x_dev.js:82` | `devStart` | vita, oro |  |
| `src/storia/8x_dev.js:91` | `devLv` | vita |  |
| `src/storia/8x_dev.js:96` | `die` | vita |  |
| `src/storia/8x_dev.js:97` | `upd` | vita |  |
| `src/storia/8zc_prova.js:40` | `btStart` | vita |  |
| `src/storia/8zc_prova.js:59` | `btEnd` | vita |  |
| `src/storia/8zc_prova.js:77` | `die` | vita |  |
| `src/storia/8zzzq_scelte.js:28` | `recalc` | vita |  |
| `src/storia/8zzzq_scelte.js:32` | `kill` | vita |  |
| `src/storia/8zzzq_scelte.js:56` | `dilPick` | oro, esperienza |  |
| `src/storia/8zzzq_scelte.js:67` | `alGift` | oro |  |
| `src/storia/8zzzs_oltremare.js:104` | `olShrine` | vita |  |
| `src/storia/8zzzs_oltremare.js:127` | `olReward` | vita, oro, esperienza |  |
| `src/storia/8zzzs_oltremare.js:132` | `olBuy` | oro |  |
| `src/storia/8zzzu_thalassa2.js:37` | `tavRead` | oro, esperienza |  |
| `src/storia/8zzzu_thalassa2.js:50` | `perReward` | vita, oro, esperienza |  |
| `src/storia/8zzzu_thalassa2.js:69` | `recalc` | vita |  |
| `src/storia/8zzzzs_atto2.js:193` | `ins88Read` | oro, esperienza |  |
| `src/storia/8zzzzs_atto2.js:231` | `a2Reward` | vita, oro, esperienza |  |
| `src/storia/8zzzzs_atto2.js:301` | `boss88Tick` | forza dei nemici |  |
| `src/storia/8zzzzs_atto2.js:323` | `ys88Mirror` | vita |  |
| `src/storia/8zzzzs_atto2.js:326` | `hurtE` | vita |  |
| `src/storia/8zzzzzs_filmati814.js:87` | `dvtStart` | vita |  |
| `src/storia/8zzzzzs_filmati814.js:93` | `dvtBody` | vita |  |
| `src/storia/8zzzzzv_tolomino.js:43` | `tolRead` | oro, esperienza |  |
| `src/storia/8zzzzzy_gazzetta.js:127` | `gzShow` | oro, esperienza |  |
| `src/storia/8zzzzzz_aldoria_fasi.js:241` | `alScava` | esperienza |  |
| `src/storia/8zzzzzz_killerdragon.js:138` | `kdRead` | esperienza |  |
| `src/storia/8zzzzzz_killerdragon.js:144` | `act` | esperienza |  |
| `src/storia/8zzzzzz_killerdragon.js:200` | `kdArresta` | oro, esperienza |  |
| `src/storia/8zzzzzz_killerdragon.js:208` | `kdLibera` | esperienza |  |
| `src/storia/8zzzzzz_killerdragon.js:210` | `kdSveglia` | vita |  |
| `src/sistemi/8zzm_novita.js:143` | `alBuy` | vita, oro |  |
| `src/sistemi/8zzm_novita.js:146` | `alTrain` | vita |  |
| `src/sistemi/8zzo_dev2.js:17` | `dvSetLv` | vita |  |
| `src/sistemi/8zzo_dev2.js:22` | `dvPet` | vita |  |
| `src/sistemi/8zzo_dev2.js:29` | `dvGiveHTML` | oro, esperienza |  |
| `src/sistemi/8zzo_dev2.js:52` | `dvFound` | oro |  |
| `src/sistemi/8zzp_sync.js:30` | `syncTick` | vita |  |
| `src/sistemi/8zzzf_cavalli.js:50` | `cavBuy` | oro |  |
| `src/sistemi/8zzzh_eventi.js:21` | `evSpawn` | vita, forza dei nemici, esperienza |  |
| `src/sistemi/8zzzh_eventi.js:43` | `kill` | oro, esperienza |  |
| `src/sistemi/8zzzh_eventi.js:51` | `evBuy` | oro |  |
| `src/sistemi/8zzzi_scoperte.js:18` | `dscCheck` | oro, esperienza |  |
| `src/sistemi/8zzzk_mestieri.js:79` | `mstEat` | vita |  |
| `src/sistemi/8zzzk_mestieri.js:92` | `recalc` | vita |  |
| `src/sistemi/8zzzk_mestieri.js:93` | `kill` | oro |  |
| `src/sistemi/8zzzk_mestieri.js:95` | `upd` | vita |  |
| `src/sistemi/8zzzk_mestieri.js:113` | `mstBuy` | oro |  |
| `src/sistemi/8zzzo_carte.js:45` | `crtStart` | oro |  |
| `src/sistemi/8zzzo_carte.js:54` | `crtEnd` | oro, esperienza, a sorte |  |
| `src/sistemi/8zzzo_carte.js:60` | `crtBuy` | oro |  |
| `src/sistemi/8zzzp_incroci.js:17` | `incStart` | oro |  |
| `src/sistemi/8zzzp_incroci.js:20` | `incHatch` | vita, a sorte |  |
| `src/sistemi/8zzzzn_dev3.js:77` | `dv3Gear` | vita |  |
| `src/sistemi/8zzzzn_dev3.js:79` | `dv3Cheat` | vita |  |
| `src/sistemi/8zzzzn_dev3.js:113` | `dv3Console` | oro |  |
| `src/atto3/8zzzzzzz_a3_stato.js:126` | `die` | vita |  |
| `src/atto3/8zzzzzzz_a3b_compagni.js:26` | `a3Colpo` | vita |  |
| `src/atto3/8zzzzzzz_a3g_phobes.js:13` | `a3Phobes` | vita |  |
| `src/atto3/8zzzzzzz_a3g_phobes.js:17` | `recalc` | vita |  |
| `src/atto3/8zzzzzzz_a3g_phobes.js:20` | `a3PhobesUsa` | vita |  |
| `src/corona/8zzzzh_corona80.js:70` | `cuoreEnter` | vita |  |
| `src/corona/8zzzzh_corona80.js:72` | `cuoreTick` | vita |  |
| `src/corona/8zzzzh_corona80.js:80` | `cuoreWin` | vita, oro, esperienza |  |
| `src/corona/8zzzzu_cuore89.js:177` | `cu9Take` | vita, oro, esperienza |  |
| `src/corona/8zzzzu_cuore89.js:183` | `cuoreEnter` | vita |  |
| `src/corona/8zzzzu_cuore89.js:305` | `cu9Take` | vita, oro, esperienza |  |
| `src/voxeliaverse/8zzzzw_riva.js:55` | `vvEnter` | vita |  |
| `src/voxeliaverse/8zzzzw_riva.js:83` | `vvFinale` | oro, esperienza |  |
| `src/voxeliaverse/8zzzzx_realta.js:38` | `die` | vita |  |
| `src/voxeliaverse/8zzzzx_realta.js:169` | `vvPagina` | oro, esperienza |  |
| `src/tomorrow/8zk_unici.js:63` | `uqBuild` | vita | sì |
| `src/tomorrow/8zk_unici.js:84` | `uqFix` | vita |  |
| `src/tomorrow/8zk_unici.js:102` | `hurtE` | vita |  |
| `src/tomorrow/8zk_unici.js:119` | `die` | vita |  |
| `src/tomorrow/8zk_unici.js:121` | `pot` | vita |  |
| `src/tomorrow/8zk_unici.js:123` | `kill` | vita, oro |  |
| `src/tomorrow/8zk_unici.js:136` | `upd` | vita, a sorte |  |
| `src/tomorrow/8zl_aperto.js:144` | `owTurn` | oro, esperienza |  |
| `src/tomorrow/8zl_aperto.js:169` | `owNamed` | vita, forza dei nemici |  |
| `src/tomorrow/8zl_aperto.js:206` | `hurtE` | vita |  |
| `src/tomorrow/8zl_aperto.js:207` | `upd` | vita |  |
| `src/tomorrow/8zl_aperto.js:260` | `owSellRep` | oro |  |
| `src/tomorrow/8zp_vivo.js:73` | `twShrine` | vita |  |
| `src/tomorrow/8zp_vivo.js:94` | `twCampRest` | vita |  |
| `src/tomorrow/8zp_vivo.js:96` | `twCampCook` | vita |  |
| `src/tomorrow/8zp_vivo.js:100` | `twCampTick` | vita, a sorte |  |
| `src/tomorrow/8zp_vivo.js:110` | `twGemBuy` | oro |  |
| `src/tomorrow/8zp_vivo.js:129` | `twBatStart` | vita |  |
| `src/tomorrow/8zp_vivo.js:138` | `twBatWave` | vita |  |
| `src/tomorrow/8zp_vivo.js:146` | `twBatTick` | vita, a sorte |  |
| `src/tomorrow/8zp_vivo.js:163` | `twBatEnd` | oro, esperienza |  |
| `src/tomorrow/8zw_regno.js:39` | `twConqStart` | oro |  |
| `src/tomorrow/8zw_regno.js:47` | `twConqDone` | esperienza |  |
| `src/tomorrow/8zw_regno.js:51` | `twGarTick` | vita |  |
| `src/tomorrow/8zw_regno.js:99` | `twSetFound` | oro |  |
| `src/tomorrow/8zw_regno.js:103` | `setBuy` | oro |  |
| `src/tomorrow/8zw_regno.js:105` | `setDec` | oro |  |
| `src/tomorrow/8zw_regno.js:108` | `setCollect` | oro |  |
| `src/tomorrow/8zw_regno.js:112` | `setTemple` | vita |  |
| `src/tomorrow/8zw_regno.js:117` | `facNew` | oro |  |
| `src/tomorrow/8zw_regno.js:167` | `owTurn` | oro |  |
| `src/tomorrow/8zx_guerre.js:28` | `asStart` | vita |  |
| `src/tomorrow/8zx_guerre.js:30` | `asTick` | vita, forza dei nemici |  |
| `src/tomorrow/8zx_guerre.js:42` | `asWin` | oro, esperienza |  |
| `src/tomorrow/8zx_guerre.js:55` | `twConqStart` | oro |  |
| `src/tomorrow/8zx_guerre.js:62` | `raidTick` | oro, esperienza |  |
| `src/tomorrow/8zzb_editborgo.js:109` | `sedClick` | oro |  |
| `src/tomorrow/8zzc_gestione.js:67` | `setCollect` | oro |  |
| `src/tomorrow/8zzc_gestione.js:77` | `setPay` | oro |  |
| `src/tomorrow/8zze_esercito.js:42` | `armyField` | vita |  |
| `src/tomorrow/8zze_esercito.js:51` | `armyTick` | vita |  |
| `src/tomorrow/8zze_esercito.js:66` | `twGarTick` | vita, forza dei nemici |  |
| `src/tomorrow/8zzh_casa.js:67` | `csGold` | oro |  |
| `src/tomorrow/8zzi_citta.js:49` | `csBuyMat` | oro |  |
| `src/tomorrow/8zzk_viaggio.js:20` | `twGemBuy` | oro |  |
| `src/tomorrow/8zzzc_carovane.js:28` | `carGo` | oro |  |
| `src/tomorrow/8zzzc_carovane.js:50` | `carFight` | oro |  |
| `src/natale/8zzzzzzzz_natale.js:171` | `xmGift` | oro, esperienza |  |

## Tolto dal gioco

Nessuna strada porta più a queste cose. I dati ci sono, ma non sono lavoro da fare finché l'autore non chiede di recuperarle.

| Che cosa | Descrizione | Perché non c'è più |
|---|---|---|
| `DIM` | modalità Dimensioni e duello in corso | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `DIMK` | chiave di salvataggio nel browser | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `ENR` | traduzione inglese (non c'è un dominio «lingua») | Vecchia traduzione: la usa solo una versione di trText poi sostituita |
| `ERA` | modalità Dimensioni: epoche con armi, nemici, testi; ordine | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `ERAK` | modalità Dimensioni: epoche con armi, nemici, testi; ordine | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `ICAM` | introduzione: scene, colori e telecamere | Vecchio prologo: dalla 8.14 si vede il filmato `prologo` |
| `IGR` | introduzione: scene, colori e telecamere | Vecchio prologo: dalla 8.14 si vede il filmato `prologo` |
| `ISC2` | introduzione: scene, colori e telecamere | Vecchio prologo: dalla 8.14 si vede il filmato `prologo` |
| `W80` | ondate dell'arena del Cuore; alla fine arrivava l'Eco della Corona (E.eco80), che oggi nessuno crea più | Vecchia arena del Cuore: dalla 8.9 al suo posto ci sono le sei stanze |
| `Z.dim_hub.gen` | Interno della Cabina del tempo con la console, partenza della modalità Dimensioni | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `Z.dim_west.gen` | Dusty Creek 1878: strada e otto edifici del West | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `Z.dim_vit.gen` | Londra 1888: isolati di case e vie; scrive in Z.dim_vit.clues i cinque posti degli indizi | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `Z.dim_riv.gen` | Parigi 1789: case e barricata; scrive i punti di comparsa dei nemici (sps) | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `Z.dim_war.gen` | Il fronte del 1917: trincee, crateri, mitragliatrici; scrive mg e sps | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `src/base/8_main.js:202` | Case della scena `found` del vecchio prologo | Vecchio prologo: dalla 8.14 si vede il filmato `prologo` |
| `src/base/4_render.js:994` | Modalità Dimensioni: dialoghi, arrivi e finale (13 testi, 1163 caratteri; dimNpcHTML, dimHome, beginDim) | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `dimension-passo-0` | Voxel Dimension · le quattro epoche al passo 0 | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `dimension-passo-1` | Voxel Dimension · le quattro epoche al passo 1 | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `dimension-passo-2` | Voxel Dimension · le quattro epoche al passo 2 | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `dimension-passo-3` | Voxel Dimension · le quattro epoche al passo 3 | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |
| `dimension-passo-4` | Voxel Dimension · le quattro epoche al passo 4 | Modalità Dimensioni: tolta nella 7.55, tornata nella 7.57 dentro Aldoria 3026, tolta con lei nella 8.4 |

## Campi vuoti o fuori mappa

| Dove | Spiegazione |
|---|---|
| `QT.mo1.lv` | Campo dichiarato ma senza valore anche nell'originale |
| `Z.dim_riv` | Un edificio sporge oltre il bordo della mappa: quelle caselle il gioco non le guarda mai |
| `vv_ciamb:edificio[0].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[0].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[1].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[1].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[2].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[2].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[3].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_ciamb:edificio[3].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[1].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[3].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[4].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[5].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[6].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[8].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[8].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[9].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_pietra:edificio[10].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[1].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[3].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[4].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[5].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[6].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[8].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[8].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[9].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[10].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_thal:edificio[11].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[1].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[3].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[4].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[5].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[6].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[8].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[8].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[9].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[10].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[11].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[12].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[13].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[14].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[15].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[18].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[18].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[19].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[19].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[20].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[20].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[21].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[21].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[22].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[22].to` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[23].st` | Campo dichiarato ma senza valore anche nell'originale |
| `vv_occhi:edificio[23].to` | Campo dichiarato ma senza valore anche nell'originale |

## Campi lasciati fuori di proposito

Nelle entità delle zone:

| Campo | Motivo |
|---|---|
| `wt` | attesa a caso prima del prossimo passo |
| `nsh` | a caso: quando griderà la prossima volta |
| `so` | a caso: sfasa le battute |
| `t0` | istante di nascita |
| `slt` | contatore interno del bersaglio |
| `cdt` | ricarica che manca al primo colpo |
| `fl` | lampo bianco quando viene colpito: parte da zero |
| `ns` | prossimo passo: parte da zero |
| `al` | allarme: parte da zero |
| `hx` | posto di partenza, uguale a px |
| `hy` | posto di partenza, uguale a py |
| `path` | strada che sta facendo: all'inizio vuota |

Nei modelli:

| Proprietà | Motivo |
|---|---|
| `rg` | dice solo che il modello ha i gruppi: basta "groups" |
| `cf` | segna il modello come già rivolto alla telecamera |
| `__iso` | copia di servizio per l'ordine di disegno 2D |
| `HEAD` | da quale blocco comincia la testa della renna di Natale |

## Testi senza traduzione

Nessuno: tutti i testi dei dizionari hanno il loro inglese.

## Tabelle globali non estratte

### Motore: la pagina, il disegno, i dispositivi. Lo fa Godot.

| Tabella | Motivo |
|---|---|
| `ACQUA_RETE` | collegamento al server e dati ricevuti (il protocollo va rifatto in tappa 6) |
| `AU` | motore audio WebAudio (nodi, tempo, traccia in corso) |
| `CRK80` | chiave di salvataggio nel browser |
| `CRW` | memorie e stato del motore 3D WebGL |
| `CR_FS` | shader del motore 3D WebGL |
| `CR_VS` | shader del motore 3D WebGL |
| `D3` | memorie e stato del motore 3D WebGL |
| `D3B` | memorie e stato del motore 3D WebGL |
| `D3BUF` | memorie e stato del motore 3D WebGL |
| `D3CS` | misure e geometria tecnica del motore 3D (scala dei blocchi, pezzi di mappa, facce del cubo) |
| `D3CTX` | memorie e stato del motore 3D WebGL |
| `D3E` | memorie e stato del motore 3D WebGL |
| `D3FC` | misure e geometria tecnica del motore 3D (scala dei blocchi, pezzi di mappa, facce del cubo) |
| `D3FS` | shader del motore 3D WebGL |
| `D3G` | memorie e stato del motore 3D WebGL |
| `D3NOISE` | shader del motore 3D WebGL |
| `D3ROT` | memorie e stato del motore 3D WebGL |
| `D3SH_FS` | shader del motore 3D WebGL |
| `D3SH_VS` | shader del motore 3D WebGL |
| `D3SKY_FS` | shader del motore 3D WebGL |
| `D3SKY_VS` | shader del motore 3D WebGL |
| `D3TS` | misure e geometria tecnica del motore 3D (scala dei blocchi, pezzi di mappa, facce del cubo) |
| `D3UP_FS` | shader del motore 3D WebGL |
| `D3UP_VS` | shader del motore 3D WebGL |
| `D3VS` | shader del motore 3D WebGL |
| `D3ZS` | misure e geometria tecnica del motore 3D (scala dei blocchi, pezzi di mappa, facce del cubo) |
| `DPR` | misure dello schermo e della finestra |
| `DYN` | misura dei fotogrammi e della frequenza dello schermo |
| `EDEMR` | osservatori e fogli di stile che sostituiscono le emoji con icone |
| `EDICS` | osservatori e fogli di stile che sostituiscono le emoji con icone |
| `EDIX` | chiave di salvataggio nel browser |
| `EDOBB` | osservatori e fogli di stile che sostituiscono le emoji con icone |
| `EDOBR` | osservatori e fogli di stile che sostituiscono le emoji con icone |
| `EDOBS` | osservatori e fogli di stile che sostituiscono le emoji con icone |
| `EDSK` | chiave di salvataggio nel browser |
| `EDWK` | chiave di salvataggio nel browser |
| `ENTC` | contatori per numerare entità e oggetti |
| `ENTN` | contatori per numerare entità e oggetti |
| `FP` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPB` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPI` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPL` | misura dei fotogrammi e della frequenza dello schermo |
| `FPR` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPS` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPSA` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPVL` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPWA` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPWK` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPWR` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPWT` | VR in prima persona: matrici, memorie e misure tecniche |
| `FPZ` | VR in prima persona: matrici, memorie e misure tecniche |
| `FSEEN_K` | chiave di salvataggio nel browser |
| `FTK` | chiave di salvataggio nel browser |
| `G0` | elemento DOM o contesto canvas della pagina |
| `GAME_VER` | versione del gioco originale |
| `H` | misure dello schermo e della finestra |
| `HZ` | misura dei fotogrammi e della frequenza dello schermo |
| `HZL` | misura dei fotogrammi e della frequenza dello schermo |
| `HZS` | misura dei fotogrammi e della frequenza dello schermo |
| `I18` | motore di traduzione: indice, espressioni regolari e attributi da tradurre |
| `I18A` | motore di traduzione: indice, espressioni regolari e attributi da tradurre |
| `I18B` | motore di traduzione: indice, espressioni regolari e attributi da tradurre |
| `KCODE` | codici fisici dei tasti per la tastiera |
| `KHA` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KHART` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KHFIX` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KHT` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KHV` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KHVOC` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KH_EXCL` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `KH_KEXCL` | traduzione dei tasti scritti nei testi (espressioni regolari e selettori) |
| `L88S` | motore di traduzione: indice, espressioni regolari e attributi da tradurre |
| `LINKRX` | riconoscimento dei collegamenti nella chat |
| `LS` | salvataggio su localStorage (get, set, del) |
| `MAPI` | indirizzo dell'API del server |
| `MPUB_K` | chiave di salvataggio nel browser |
| `MSRV` | indicatore: la pagina è servita dal server di gioco |
| `NET` | collegamento al server e dati ricevuti (il protocollo va rifatto in tappa 6) |
| `OWID` | contatori per numerare entità e oggetti |
| `OWK` | chiave di salvataggio nel browser |
| `PAD_GEN` | corrispondenza tra comandi e pulsanti fisici del controller |
| `PAD_SEL` | selettori CSS e mappe tecniche per navigare i menu con il controller |
| `PAD_STD` | corrispondenza tra comandi e pulsanti fisici del controller |
| `RWRM` | misure dello schermo e della finestra |
| `S` | misure dello schermo e della finestra |
| `SAVEK` | chiave di salvataggio nel browser |
| `STAGIONE_API` | indirizzo dell'API del server |
| `TOUCH` | misure dello schermo e della finestra |
| `TWFK0` | chiave di salvataggio nel browser |
| `UNL55K` | chiave di salvataggio nel browser |
| `VSRV` | indicatore: la pagina è servita dal server di gioco |
| `VXP` | bus dei messaggi dei plugin: registro dei gestori, on, send, emit |
| `W` | misure dello schermo e della finestra |
| `X3` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3B` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3C` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3CS` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3F` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3G` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3Q` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3TR` | VR: diorama 3D sul tavolo, pezzi e facce |
| `X3Z` | VR: diorama 3D sul tavolo, pezzi e facce |
| `XR` | VR: sessione, pannelli e code WebXR |
| `XRCK` | VR: sessione, pannelli e code WebXR |
| `XRQ` | VR: sessione, pannelli e code WebXR |
| `XRQN` | VR: sessione, pannelli e code WebXR |
| `XU` | VR: resa dell'interfaccia HTML su un pannello |
| `XUEND` | VR: resa dell'interfaccia HTML su un pannello |
| `XUFIN` | VR: resa dell'interfaccia HTML su un pannello |
| `XUNP` | VR: resa dell'interfaccia HTML su un pannello |
| `_xrHookFP` | VR in prima persona: matrici, memorie e misure tecniche |
| `acc` | misura dei fotogrammi e della frequenza dello schermo |
| `cv` | elemento DOM o contesto canvas della pagina |
| `d3M` | memorie e stato del motore 3D WebGL |
| `eid` | contatori per numerare entità e oggetti |
| `fpsN` | misura dei fotogrammi e della frequenza dello schermo |
| `fpsT` | misura dei fotogrammi e della frequenza dello schermo |
| `g` | elemento DOM o contesto canvas della pagina |
| `last` | misura dei fotogrammi e della frequenza dello schermo |
| `lidN` | contatori per numerare entità e oggetti |
| `mm` | elemento DOM o contesto canvas della pagina |
| `mmc` | elemento DOM o contesto canvas della pagina |

### Stato della partita in corso: cambia giocando, non è un contenuto. La partita nuova è in `world/new_game.json`.

| Tabella | Motivo |
|---|---|
| `A1CUT` | filmato in corso |
| `A1GJ` | filmato in corso |
| `A1QS` | dialoghi, sogno e domande in corso |
| `A1SAY` | dialoghi, sogno e domande in corso |
| `A3BD` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `A3CCB` | filmato in corso |
| `A3CCB_T` | filmato in corso |
| `A3FP` | filmato in corso |
| `A3RUB` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `A3RUBMAP` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `A3SAY` | dialoghi, sogno e domande in corso |
| `A3TCB` | filmato in corso |
| `A3TCB_T` | filmato in corso |
| `ACT` | boss e combattimento in corso |
| `ALDAN` | danni e lavori di Aldoria calcolati dalla fase della storia |
| `ALDANSET` | danni e lavori di Aldoria calcolati dalla fase della storia |
| `ALRV` | danni e lavori di Aldoria calcolati dalla fase della storia |
| `ANI` | domatura e compagni in corso |
| `APM` | selezione e filtri aperti nelle finestre |
| `ARMY` | esercito, fazione, assedio e carovana in corso |
| `ARRW` | navigazione, viaggi e battaglie navali in corso |
| `ASCK` | mondo Tomorrow in corso: regione, contratti, guerre |
| `BAC` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `BB` | rallentatore, lampo, scossa ed effetti di scena |
| `BCUR` | filmato in corso |
| `BJ` | gioco d'azzardo in corso |
| `BLK` | editor del borgo e della casa in corso |
| `BM` | mappa caricata e sue griglie |
| `BOATA` | navigazione, viaggi e battaglie navali in corso |
| `BOATD` | navigazione, viaggi e battaglie navali in corso |
| `BQ` | rallentatore, lampo, scossa ed effetti di scena |
| `CAM` | inquadratura e movimento della telecamera |
| `CAMPM` | se l'avviso del riposo al falò è già comparso |
| `CAR` | esercito, fazione, assedio e carovana in corso |
| `CAVA` | scavo in corso |
| `CAVR` | corsa dei cavalli in corso |
| `CB` | gioco d'azzardo in corso |
| `CHOP` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `CLS` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `CMB` | boss e combattimento in corso |
| `CN` | modalità Dimensioni e duello in corso |
| `CNE` | inquadratura e movimento della telecamera |
| `CR` | gioco d'azzardo in corso |
| `CRD` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `CRT` | rallentatore, lampo, scossa ed effetti di scena |
| `CSE` | editor del borgo e della casa in corso |
| `CSW` | editor del borgo e della casa in corso |
| `CU80` | Cuore della Corona in corso |
| `CU9D` | Cuore della Corona in corso |
| `CU9O` | Cuore della Corona in corso |
| `CU9S` | Cuore della Corona in corso |
| `CZ` | inquadratura e movimento della telecamera |
| `DEC` | mappa caricata e sue griglie |
| `DF` | partita e finestra correnti |
| `DIG` | scavo in corso |
| `DIG43` | scavo in corso |
| `DIGT` | scavo in corso |
| `DK` | ora del giorno e buio |
| `DLG` | dialoghi, sogno e domande in corso |
| `DOM` | domatura e compagni in corso |
| `DREAM` | dialoghi, sogno e domande in corso |
| `DSC` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `DU` | modalità Dimensioni e duello in corso |
| `DUT` | modalità Dimensioni e duello in corso |
| `ECOM` | Cuore della Corona in corso |
| `EDCK` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDDL` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDF` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDG` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDIT` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDMC` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDMK` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDMT` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDPLAY` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDPV` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDQTh` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDRG` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDRR` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDS` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDSG` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDSP` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDTH` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDTK` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDTR` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDTT` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDTZ` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EDWR` | Voxelia Studio: mondo aperto, strumento e selezione |
| `EL55B` | boss e combattimento in corso |
| `ELM` | modello dell'ombra di Elara già pronto (elaraShade, una copia trasparente del personaggio) |
| `EM` | Voxelia Studio: mondo aperto, strumento e selezione |
| `ESC0` | selezione e filtri aperti nelle finestre |
| `EW` | Voxelia Studio: mondo aperto, strumento e selezione |
| `FF` | lucciole sullo schermo |
| `FLS` | rallentatore, lampo, scossa ed effetti di scena |
| `FLYN` | rallentatore, lampo, scossa ed effetti di scena |
| `FMSG` | filmato in corso |
| `FOG9` | filmato in corso |
| `FQ` | filmato in corso |
| `FSH` | attività di pesca in corso |
| `FSPOT` | attività di pesca in corso |
| `FST` | attività di pesca in corso |
| `FSTFC` | filmato in corso |
| `FT` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `FU55` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `FZ` | esercito, fazione, assedio e carovana in corso |
| `FZG` | esercito, fazione, assedio e carovana in corso |
| `FZU` | esercito, fazione, assedio e carovana in corso |
| `GFK` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `GND` | oggetti lasciati a terra |
| `GOPN` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `GPIL` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `GT` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `GZSIGN` | giorno corrente dell'edicola |
| `HA` | rallentatore, lampo, scossa ed effetti di scena |
| `IFD` | filmato in corso |
| `IGC` | filmato in corso |
| `INC` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `INP` | tasti e puntatore premuti in questo momento |
| `INTRO` | filmato in corso |
| `INV` | capienza dello zaino del momento (parte da 24 e cresce con le borse BAGS) |
| `IRB` | rallentatore, lampo, scossa ed effetti di scena |
| `IT` | partita e finestra correnti |
| `IVDEL` | selezione e filtri aperti nelle finestre |
| `IVSEL` | selezione e filtri aperti nelle finestre |
| `KDQ` | dialoghi, sogno e domande in corso |
| `KDV` | dialoghi, sogno e domande in corso |
| `KEYS` | tasti e puntatore premuti in questo momento |
| `KH` | tasti e puntatore premuti in questo momento |
| `LAV` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `LDS` | schermata di caricamento in corso |
| `LDSmb` | parole e pannello di presentazione del menu |
| `LF` | chi va dove e a che ora nei borghi di Tomorrow, in questo momento |
| `LFROM` | da quale zona si arriva |
| `LKA` | selezione e filtri aperti nelle finestre |
| `LKR` | selezione e filtri aperti nelle finestre |
| `LKT` | selezione e filtri aperti nelle finestre |
| `LORET` | dialoghi, sogno e domande in corso |
| `LT55` | dungeon generato in questo momento (stanze, leggi, segreti) |
| `LVR` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `M` | mappa caricata e sue griglie |
| `MALFR` | selezione e filtri aperti nelle finestre |
| `MALSEL` | selezione e filtri aperti nelle finestre |
| `MAN` | dialoghi, sogno e domande in corso |
| `MAPBM` | mappa del mondo aperta (zoom, bersagli) |
| `MAPHIT` | mappa del mondo aperta (zoom, bersagli) |
| `MAPLAB` | mappa del mondo aperta (zoom, bersagli) |
| `MB` | Voxelia Mondi: pagina, voti in attesa, registrazione |
| `MB80` | se il mondo che si sta giocando è della comunità: decide quale gemma si vince finendolo (topazio o ametista) |
| `MBP80` | se il mondo che si sta giocando è della comunità: decide quale gemma si vince finendolo (topazio o ametista) |
| `MET` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `MINQ` | scavo in corso |
| `MINT` | parole e pannello di presentazione del menu |
| `MKO` | bancarelle, routine e porte della zona nel momento |
| `MODE` | partita e finestra correnti |
| `MP` | Voxelia Mondi: pagina, voti in attesa, registrazione |
| `MPEND` | Voxelia Mondi: pagina, voti in attesa, registrazione |
| `MPL` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `MPST` | Voxelia Mondi: pagina, voti in attesa, registrazione |
| `MPX` | parole e pannello di presentazione del menu |
| `MPXt` | parole e pannello di presentazione del menu |
| `MPY` | parole e pannello di presentazione del menu |
| `MPYt` | parole e pannello di presentazione del menu |
| `MQA` | dialoghi, sogno e domande in corso |
| `MREC` | Voxelia Mondi: pagina, voti in attesa, registrazione |
| `MST47` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `MSTR` | parole e pannello di presentazione del menu |
| `MSTV` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `MV` | mappa del mondo aperta (zoom, bersagli) |
| `MX` | tasti e puntatore premuti in questo momento |
| `MY` | tasti e puntatore premuti in questo momento |
| `N` | mappa caricata e sue griglie |
| `NAV` | navigazione, viaggi e battaglie navali in corso |
| `NK` | ora del giorno e buio |
| `NT86` | boss e combattimento in corso |
| `OCC` | boss e combattimento in corso |
| `OCCK` | boss e combattimento in corso |
| `OCCZ` | boss e combattimento in corso |
| `OL` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `OVR` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `OW` | mondo Tomorrow in corso: regione, contratti, guerre |
| `OWQh` | mondo Tomorrow in corso: regione, contratti, guerre |
| `P` | entità, eroe, effetti e proiettili in corso |
| `PA` | partita e finestra correnti |
| `PAD` | tasti e puntatore premuti in questo momento |
| `PIERD` | caselle disegnate come assi di molo: sono nella zona `porto`, campo `pier` |
| `PJ` | entità, eroe, effetti e proiettili in corso |
| `PM` | partita e finestra correnti |
| `PPJ` | entità, eroe, effetti e proiettili in corso |
| `PSV` | selezione e filtri aperti nelle finestre |
| `PV` | domatura e compagni in corso |
| `Q88` | dialoghi, sogno e domande in corso |
| `QAS` | dialoghi, sogno e domande in corso |
| `RDF` | caselle calcolate per tetti, porte e cancelli della zona caricata |
| `RDOORS` | bancarelle, routine e porte della zona nel momento |
| `RG` | editor del borgo e della casa in corso |
| `RGEAR` | parole e pannello di presentazione del menu |
| `RGF` | editor del borgo e della casa in corso |
| `RKW` | parole e pannello di presentazione del menu |
| `RM55` | dungeon generato in questo momento (stanze, leggi, segreti) |
| `RMO` | parole e pannello di presentazione del menu |
| `RS55` | dungeon generato in questo momento (stanze, leggi, segreti) |
| `RSL` | bancarelle, routine e porte della zona nel momento |
| `RT55` | dungeon generato in questo momento (stanze, leggi, segreti) |
| `RTN` | bancarelle, routine e porte della zona nel momento |
| `RUND` | boss e combattimento in corso |
| `RUOT` | parole e pannello di presentazione del menu |
| `RWL` | parole e pannello di presentazione del menu |
| `RX` | boss e combattimento in corso |
| `SAN55` | dungeon generato in questo momento (stanze, leggi, segreti) |
| `SED` | editor del borgo e della casa in corso |
| `SET` | impostazioni scelte dal giocatore |
| `SETC` | selezione e filtri aperti nelle finestre |
| `SETHT` | mondo Tomorrow in corso: regione, contratti, guerre |
| `SFX` | rallentatore, lampo, scossa ed effetti di scena |
| `SOTL` | filmato in corso |
| `SR55` | domatura e compagni in corso |
| `SRT` | domatura e compagni in corso |
| `ST48` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `STAGIONE` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `STC` | bancarelle, routine e porte della zona nel momento |
| `SYNC` | sincronizzazione tra giocatori |
| `SZ` | inquadratura e movimento della telecamera |
| `TB` | mappa caricata e sue griglie |
| `TCH` | tasti e puntatore premuti in questo momento |
| `TH86` | boss e combattimento in corso |
| `TH86h` | testo della minaccia già scritto sullo schermo |
| `TOR` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `TOUR` | parole e pannello di presentazione del menu |
| `TOWNMAP` | gettata delle mappe già generate (si ricalcolano) |
| `TRP` | battaglia campale in corso |
| `TS` | inquadratura e movimento della telecamera |
| `TSt` | inquadratura e movimento della telecamera |
| `TWC1` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWC1S` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWFH` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWFHS` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWM` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWMD` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWNL` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWQh` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWW` | mondo Tomorrow in corso: regione, contratti, guerre |
| `TWX` | mondo Tomorrow in corso: regione, contratti, guerre |
| `UNST` | quante cose sono state spostate perché stavano una sull'altra |
| `UQF` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `UQK` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `UQST` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `UQT` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `VER_ST` | finestra aperta di un'attività (scheda, scelte, richieste in attesa) |
| `VF` | entità, eroe, effetti e proiettili in corso |
| `VSCR` | scavo in corso |
| `VSCR2` | scavo in corso |
| `VSHK` | rallentatore, lampo, scossa ed effetti di scena |
| `VVBELL` | filmato in corso |
| `VVFOG` | filmato in corso |
| `VVSAY` | dialoghi, sogno e domande in corso |
| `VVWAR` | guerra delle realtà in corso |
| `WAR` | battaglia campale in corso |
| `XCUR` | neve, slitta e cappelli del Natale in corso |
| `XFL` | neve, slitta e cappelli del Natale in corso |
| `XSL0` | neve, slitta e cappelli del Natale in corso |
| `XSLT` | neve, slitta e cappelli del Natale in corso |
| `XSN` | neve, slitta e cappelli del Natale in corso |
| `ZMAPS` | gettata delle mappe già generate (si ricalcolano) |
| `ZMBM` | mappa del mondo aperta (zoom, bersagli) |
| `ZMHIT` | mappa del mondo aperta (zoom, bersagli) |
| `ZZ` | mappa caricata e sue griglie |
| `ZZT` | mappa caricata e sue griglie |
| `Zk` | mappa caricata e sue griglie |
| `bossT` | partita e finestra correnti |
| `camX` | inquadratura e movimento della telecamera |
| `camY` | inquadratura e movimento della telecamera |
| `clT` | partita e finestra correnti |
| `ents` | entità, eroe, effetti e proiettili in corso |
| `fx` | entità, eroe, effetti e proiettili in corso |
| `inMenu` | partita e finestra correnti |
| `lastDay` | ora del giorno e buio |
| `lastPl` | partita e finestra correnti |
| `lc` | partita e finestra correnti |
| `mt0` | partita e finestra correnti |
| `mtm` | selezione e filtri aperti nelle finestre |
| `padT0` | tasti e puntatore premuti in questo momento |
| `parts` | entità, eroe, effetti e proiettili in corso |
| `plHint` | partita e finestra correnti |
| `pop` | entità, eroe, effetti e proiettili in corso |
| `saveT` | partita e finestra correnti |
| `started` | partita e finestra correnti |
| `t` | partita e finestra correnti |
| `twRiprendiContratti` | mondo Tomorrow in corso: regione, contratti, guerre |
| `xmApplied` | neve, slitta e cappelli del Natale in corso |

### Servizio della vecchia grafica: immagini già pronte, ordinamento, ombre. In Godot non serve.

| Tabella | Motivo |
|---|---|
| `ASM` | modelli già composti di personaggi e scenografie |
| `BLD_LABS` | insegne e cartelli raccolti durante il disegno |
| `BSP` | nuvole, cielo e bagliori già disegnati |
| `CFM` | modelli già composti di personaggi e scenografie |
| `CLD` | nuvole, cielo e bagliori già disegnati |
| `CLKk` | nuvole, cielo e bagliori già disegnati |
| `CRIMG` | miniature già disegnate della mappa di Tomorrow |
| `CRTPIC` | icone disegnate e memorizzate |
| `CSH` | nuvole, cielo e bagliori già disegnati |
| `DRC` | icone disegnate e memorizzate |
| `EDIC` | icone disegnate e memorizzate |
| `ELFL` | modelli già composti di personaggi e scenografie |
| `FAST` | disegno veloce a pagine: memoria, misure e registratore di prova |
| `FC` | memorie dei colori ombreggiati e delle immagini pronte |
| `FCB` | disegno veloce a pagine: memoria, misure e registratore di prova |
| `FMAXPG` | disegno veloce a pagine: memoria, misure e registratore di prova |
| `FMC` | modelli già composti di personaggi e scenografie |
| `FPAGE` | disegno veloce a pagine: memoria, misure e registratore di prova |
| `FPE` | modelli già composti di personaggi e scenografie |
| `GLOW` | memorie dei colori ombreggiati e delle immagini pronte |
| `GSP` | nuvole, cielo e bagliori già disegnati |
| `GZI` | icone disegnate e memorizzate |
| `HHc` | altezze già calcolate per il disegno del terreno |
| `ICC` | icone disegnate e memorizzate |
| `ICO` | icone disegnate e memorizzate |
| `ISOA` | ordinamento isometrico e pezzi già pronti |
| `ISOC` | ordinamento isometrico e pezzi già pronti |
| `ISOCYC` | ordinamento isometrico e pezzi già pronti |
| `ISOCYCL` | ordinamento isometrico e pezzi già pronti |
| `LBC` | memorie dei colori ombreggiati e delle immagini pronte |
| `LBk` | memorie dei colori ombreggiati e delle immagini pronte |
| `LBt` | memorie dei colori ombreggiati e delle immagini pronte |
| `LFP` | ordinamento isometrico e pezzi già pronti |
| `MC` | memorie dei colori ombreggiati e delle immagini pronte |
| `MGM` | modelli già composti di personaggi e scenografie |
| `MINIF` | memorie dei colori ombreggiati e delle immagini pronte |
| `MKGL` | modelli già composti di personaggi e scenografie |
| `NLS` | nuvole, cielo e bagliori già disegnati |
| `NLc` | nuvole, cielo e bagliori già disegnati |
| `PM55` | icone disegnate e memorizzate |
| `PXB` | memorie dei colori ombreggiati e delle immagini pronte |
| `QP` | qualità del vecchio disegno 2D (scala, particelle, ombre, luci) |
| `REC` | disegno veloce a pagine: memoria, misure e registratore di prova |
| `SCRV` | nuvole, cielo e bagliori già disegnati |
| `SHM` | memorie dei colori ombreggiati e delle immagini pronte |
| `SHS` | ordinamento isometrico e pezzi già pronti |
| `SKC` | nuvole, cielo e bagliori già disegnati |
| `STARS` | nuvole, cielo e bagliori già disegnati |
| `STG` | modelli già composti di personaggi e scenografie |
| `TWCH` | miniature già disegnate della mappa di Tomorrow |
| `TWDT` | miniature già disegnate della mappa di Tomorrow |
| `TWRC` | miniature già disegnate della mappa di Tomorrow |
| `TWRI` | miniature già disegnate della mappa di Tomorrow |
| `TWTH` | miniature già disegnate della mappa di Tomorrow |
| `VAELM` | modelli già composti di personaggi e scenografie |
| `VEIL` | nuvole, cielo e bagliori già disegnati |
| `VIQ` | icone disegnate e memorizzate |
| `WCL` | ordinamento isometrico e pezzi già pronti |
| `WMODE` | memorie dei colori ombreggiati e delle immagini pronte |
| `WPH` | ordinamento isometrico e pezzi già pronti |
| `XIMG` | icone disegnate e memorizzate |
| `cc` | memorie dei colori ombreggiati e delle immagini pronte |

### Interfaccia HTML: si rifà da zero (tappe 2 e 3).

| Tabella | Motivo |
|---|---|
| `AVV` | posizione degli avvisi e tipi che non devono coprire il pulsante d'uso |
| `CDB` | pulsanti che mostrano il tempo di ricarica |
| `CHANGELOG_IT` | registro delle modifiche, già presente nel repository come file .md |
| `CHANGELOG_MD` | registro delle modifiche, già presente nel repository come file .md |
| `CURC` | cursori: colori, nomi e immagini |
| `CURN` | cursori: colori, nomi e immagini |
| `CURU` | cursori: colori, nomi e immagini |
| `D3Q` | nomi delle qualità grafiche 3D |
| `EDEM` | sostituzione delle emoji con le icone del gioco |
| `FPROT` | nomi delle opzioni della VR in prima persona |
| `FPSPD` | nomi delle opzioni della VR in prima persona |
| `FPVD` | nomi delle opzioni della VR in prima persona |
| `FPVERB` | nomi delle opzioni della VR in prima persona |
| `FPVIG` | nomi delle opzioni della VR in prima persona |
| `HBOT` | riquadri spostabili dell'HUD, aggancio e margini |
| `HED` | riquadri spostabili dell'HUD, aggancio e margini |
| `HMARG` | riquadri spostabili dell'HUD, aggancio e margini |
| `HSEL` | riquadri spostabili dell'HUD, aggancio e margini |
| `HSNAP` | riquadri spostabili dell'HUD, aggancio e margini |
| `HUDE` | riquadri spostabili dell'HUD, aggancio e margini |
| `HUDh` | testo già scritto nel riquadro dell'eroe o delle missioni |
| `IB` | icone vettoriali dell'interfaccia e loro colori (riferimento per rifarle) |
| `IG` | icone vettoriali dell'interfaccia e loro colori (riferimento per rifarle) |
| `IGd` | icone vettoriali dell'interfaccia e loro colori (riferimento per rifarle) |
| `INAI` | elenco dei comandi, gruppi e tasti (nomi delle azioni da riusare) |
| `INKB` | elenco dei comandi, gruppi e tasti (nomi delle azioni da riusare) |
| `IS` | icone vettoriali dell'interfaccia e loro colori (riferimento per rifarle) |
| `IVF` | filtri e ordinamenti dell'inventario |
| `IVS` | filtri e ordinamenti dell'inventario |
| `KBC` | rimappatura dei tasti in corso |
| `KBT` | rimappatura dei tasti in corso |
| `MBORD` | ordinamenti della pagina dei mondi |
| `MFIT` | misure per far stare i menu nello schermo |
| `MOVEK` | tasti di movimento |
| `MPAL` | colori e simboli delle mappe |
| `MSKY` | cieli dello sfondo del menu |
| `OVR_LOCK` | durata della conferma quando la partita è aperta altrove |
| `OVR_T` | durata della conferma quando la partita è aperta altrove |
| `PADA` | nomi delle azioni e simboli del controller |
| `PADC` | nomi delle azioni e simboli del controller |
| `PADG` | nomi delle azioni e simboli del controller |
| `PADTN` | nomi delle azioni e simboli del controller |
| `PAD_MINI` | nomi delle azioni e simboli del controller |
| `PAD_TOUCH` | nomi delle azioni e simboli del controller |
| `PETK` | posizione degli avvisi e tipi che non devono coprire il pulsante d'uso |
| `QTh` | testo già scritto nel riquadro dell'eroe o delle missioni |
| `SEDCI` | sostituzione delle emoji con le icone del gioco |
| `TDEVN` | comandi e menu del tocco |
| `TMENU` | comandi e menu del tocco |
| `TUSE` | comandi e menu del tocco |
| `VXA` | sostituzione delle emoji con le icone del gioco |
| `X43P` | funzioni che scrivono le finestre HTML. Merci, prezzi e frasi restano nel codice: nascosti.json dice solo dove |
| `ZMDC` | colori e simboli delle mappe |
| `ZMICO` | colori e simboli delle mappe |
| `curK` | cursori: colori, nomi e immagini |
| `curT` | cursori: colori, nomi e immagini |

### Strumenti di prova dello sviluppatore. Il remake ha i suoi.

| Tabella | Motivo |
|---|---|
| `BT` | prova delle battaglie: elenco boss, zona e livello, opzioni, stato |
| `BTL` | prova delle battaglie: elenco boss, zona e livello, opzioni, stato |
| `BTO` | prova delle battaglie: elenco boss, zona e livello, opzioni, stato |
| `DEV` | modalità sviluppatore: chiave, sessione e stato |
| `DEVH` | modalità sviluppatore: chiave, sessione e stato |
| `DEVSPEC` | nomi delle zone speciali nel menu dello sviluppatore |
| `DEVSRV` | modalità sviluppatore: chiave, sessione e stato |
| `DV2` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DV3` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DV3C` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DV3SK` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DV3V` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DV86` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DVT` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `DVTP` | pannelli dello sviluppatore (stato, colori, voci, chiavi) |
| `FQA` | coda di prova dei filmati |
| `XFORZA` | forza il tema natalizio per le prove |

### Invio di statistiche. Non si porta.

| Tabella | Motivo |
|---|---|
| `GL` | invio delle statistiche a Glitchless |

