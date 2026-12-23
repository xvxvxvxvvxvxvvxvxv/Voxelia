# Combattimento dell'eroe

Regole dell'originale (cartella `src/`, versione 10.1.2) per la fetta verticale: Storia, da soli, fino a Re Goblin Grugnak.

- **[V]** verificato sul gioco in esecuzione (passo fisso 1/60 s) · **[L]** letto nel codice e non provato · **[?]** non capito.
- `file:riga` è l'ultima definizione valida. I file `8z…` stanno nelle sottocartelle di `src/`; nomi abbreviati:
  `gioco` = `base/5_game.js`, `mosse` = `combattimento/8zu_combattimento.js`, `azione` = `combattimento/8zzg_azione.js`,
  `reattivo` = `combattimento/8zzzzzr_reattivo.js`, `render` = `base/4_render.js`, `dati` = `base/2_data.js`.
- Unità: caselle, secondi di gioco, gradi. `caso` = numero casuale in [0, 1). «Attacco 100» = livello 1 con arma di valore 94.
- `round` = arrotonda all'intero, il mezzo va in su (`Math.round`). Si arrotonda **solo** dove è scritto, e più volte di fila.
- Vale il «combattimento d'azione» (`SET.act=1`, di fabbrica). Il modo classico è in fondo al §13.
- Dati già estratti: `godot/data/tables/combattimento.json` (`CBW`, `STW`, `LG`, `LGA`, `SKL`, `EL55`).
- Nemici, oggetti, missioni: negli altri documenti. Qui solo ciò che entra nei conti dell'eroe.

## 1. Statistiche dell'eroe

| Voce | Formula | Dove | Stato |
|---|---|---|---|
| Attacco | `round((4 + 2·liv + iv(arma)) · (elisir di forza ? 1,25 : 1))` | `gioco:3` | [V] |
| Difesa | `round((iv(elmo)+iv(corazza)+iv(scudo)) · (elisir di difesa ? 1,25 : 1))` | `gioco:4` | [V] |
| Critico, in % | `5 + somma cr` dei pezzi indossati | `gioco:5` | [V] |
| Vita massima | `60 + 15·liv + somma hp` dei pezzi | `gioco:6` | [V] |
| Esperienza per il livello dopo | `round(20 + 11,5·liv²)` | `gioco:7` | [V] |
| Stamina massima | `100 + min(60, liv)` | `azione:17` | [V] |
| Valore di un pezzo `iv` | `round(v · (1 + 0,12·up) · (1 + 0,04·ml))`; vuoto = 0 | `dati:22` | [V] |

`up` = potenziamento del fabbro (0–5), `ml` = maestria (0–10, solo armi). **La difesa non cresce col livello.**
Velocità, critico base e moltiplicatori non dipendono dal livello. Non c'è rigenerazione naturale della vita.

| Livello | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 10 | 20 | 60 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Vita [V] | 75 | 90 | 105 | 120 | 135 | 150 | 165 | 180 | 210 | 360 | 960 |
| Attacco col Pugnale iniziale [V] | 9 | 11 | 13 | 15 | 17 | 19 | 21 | 23 | 27 | 47 | 127 |
| Esperienza per salire [V] | 32 | 66 | 124 | 204 | 308 | 434 | 584 | 756 | 1170 | 4620 | 41420 |
| Stamina [V] | 101 | 102 | 103 | 104 | 105 | 106 | 107 | 108 | 110 | 120 | 160 |

**Partenza** (`gioco:10`) [V]: livello 1, 75 vita, 30 oro, 3 pozioni, solo un Pugnale comune (`v` 3); nessuna armatura.

**Creazione** [L]: si scelgono nome (14 caratteri), difficoltà e aspetto. **Non esistono classi, talenti o punti**: l'aspetto è solo
estetico (`base/78_aspetto.js`). L'unica scelta che tocca i numeri è la difficoltà:

| Difficoltà (`dati:77`, `storia/8v_sfida.js:6`) | Vita nemici | Danno nemici | Bottino | Esperienza | Morte |
|---|---|---|---|---|---|
| Facile | ×0,7 ×1,1 | ×0,6 ×1,1 | ×1,4 | ×1,25 | nessuna perdita |
| Normale | ×1 ×1,2 | ×1 ×1,2 | ×1 | ×1 | −15% oro |
| Difficile | ×1,5 ×1,3 | ×1,4 ×1,3 | ×0,9 | ×1,2 | −25% oro |
| Incubo | ×2,2 ×1,3 | ×2 ×1,3 | ×0,8 | ×1,5 | definitiva |

Il secondo fattore vale intero nei dungeon; all'aperto solo per il 75% dell'aumento (Normale: ×1,15).

**Modificatori temporanei**
- Elisir di forza o di difesa: 90 s, +25%, 120 oro di base (`base/6_ui.js:182`). Il conto alla rovescia usa il tempo di gioco. [V] sui valori
- Pasti ed elisir dei mestieri: 600 s; vita ×1,15 o ×1,1, esperienza ×1,25 o ×1,5 (`sistemi/8zzzk_mestieri.js:70-92`). [L]
- Via della spada (karma ≤ −3): vita massima `round(×1,06)` (`storia/8zzzq_scelte.js:28`). [L]
- Maledizione «Fragile», a scelta entrando in un dungeon: −30% vita massima (`combattimento/8zzw_maledizioni.js:32`). [L]
- Falò nei dungeon: +3% della vita massima al secondo, entro 1,9 caselle e senza nemici allertati entro 7 (`render:891`). [L]
- Locanda 10 oro e tempio gratis: vita piena (`base/6_ui.js:188-189`). [L]

## 2. Esperienza e livello

- Uccisione: `round(e.xp · X · notte)`, con `X` della difficoltà e `notte` = 1,2 all'aperto fra 19:45 e 6:00 (`gioco:24`). [V]
- `e.xp = base · (1 + 0,3·livello zona)`; Campione ×2,5. Goblin (base 10) nella Foresta a livello 3 = 19. [V]
- Salita (`gioco:12`): finché `xp ≥ necessaria`, sottrae, `liv+1`, ricalcola, **vita piena**. Più livelli di fila se basta. [V]
- La stamina massima sale di 1 ma non si riempie; oro e pozioni restano. Stendardo «Livello N!». [L]
- **Maestria** (`render:852`): ogni colpo diretto andato a segno conta 1 per l'arma in mano, uno **per nemico colpito**, anche se parato.
  Per passare da `ml` a `ml+1` servono `round(20·(ml+1)^1,5)` colpi: 20, 57, 104, 160, 224, 294, 370, 453, 540, 632. [V]
  Sangue, fuoco, veleno e scosse non contano. [L]
- Traguardi (`combattimento/8zzx_armi.js:19`) [L]: 3 = l'arma prende un nome; 5 = mossa speciale insieme all'affondo (§7); 10 = leggendaria.

## 3. Movimento

| Regola | Valore | Dove | Stato |
|---|---|---|---|
| Camminare | 3,9 caselle/s, subito a regime, senza inerzia | `gioco:144-147` | [V] |
| Correre | 3,9 + 1,95 = 5,85 caselle/s | `azione:86` | [V] |
| Costo della corsa | 16 stamina/s | `azione:87` | [V] |
| Durante una mossa della catena | 35% della velocità | `mosse:125` | [V] |
| Mentre si carica il colpo | 45% (1,755 caselle/s) | `mosse:131` | [V] |
| A cavallo, solo all'aperto | ×1,45 / ×1,7 / ×2 | `sistemi/8zzzf_cavalli.js` | [L] |

- **Direzioni** (`gioco:57`) [V]: i tasti sono sullo schermo. Destra = `(1,−1)/√2`, giù = `(1,1)/√2`, su+destra = `(0,−1)`.
- **Correre**: Maiusc tenuto da almeno 0,24 s con una direzione premuta. La pressione fa partire subito la capriola (§8); poi si corre.
  Non si corre durante una mossa, una spinta, senza fiato o con una finestra aperta.
- **Muri** (`gioco:146`) [V]: si prova prima x, poi y, ognuno da solo: contro un muro si scivola.
  Si controlla **un solo punto**, 0,24 caselle avanti sull'asse mosso: non è un cerchio, gli spigoli si sfiorano.
  Si cammina sui codici di terreno 0, 4, 8.
- **Capriola, affondo e spinte usano il centro, raggio 0** (`gioco:19`) [V]: si finisce a filo del muro (21,887 contro 21,735).
- **Nessuna collisione con nemici e abitanti**: ci si passa attraverso. Solo il passo del colpo si ferma davanti al bersaglio. [V]
- **Clic**: percorso a 8 direzioni sui centri delle caselle, senza tagliare gli angoli, 3,9 caselle/s. [V]
- Con una finestra aperta i tasti non muovono più, **ma il gioco continua** (`sistemi/8zzzza_fermo.js`). [L]

## 4. Stamina

| Azione | Costo | Stato |
|---|---|---|
| Colpo della catena | 9–23 secondo l'arma (§5); il terzo ×1,3 | [V] |
| Colpo caricato | `26 + 14·carica` (26–40), più il colpo leggero che parte sempre prima | [V] |
| Capriola / passo indietro | 20 / 12 | [V] |
| Corsa | 16 al secondo | [V] |
| Affondo, pozione, abilità | **0** | [V] affondo, [L] gli altri |

- Per agire basta avere **più di 0**: si spende quello che c'è, senza andare sotto zero (`azione:23-24`). [V]
- Arrivati a 0: **senza fiato** finché non si torna al 30% del massimo. Niente colpi, caricati, capriole, corsa. [V]
- Ricarica dopo **0,65 s** dall'ultima spesa: **42/s** da fermi, **30/s** con una direzione premuta (`azione:89`). [V]
  Non ricarica durante mossa, carica, capriola, affondo e corsa.
- Da 0 al 30% (101 massimi): 83 fotogrammi da fermi, 99 camminando. [V]
- Cambiando zona la stamina torna piena e il blocco sparisce (`azione:103`). [L]

## 5. La catena di tre colpi

**Comandi** (`controller/1c_tasti.js:19`): Spazio o X, clic sinistro, pulsante basso del controller.

**Quale mossa parte** (`mosse:100-102`, `mosse:126`, `reattivo:33`, `reattivo:70-72`)
1. Se nessuna mossa è in corso: entro **0,65 s** dalla fine della precedente parte la successiva (1→2→3→1), altrimenti la prima. [V]
2. Durante una mossa la pressione **prenota** la successiva. Conta solo la prima pressione; la prenotazione dura 0,6 s. [V]
3. Con la prenotazione, la mossa dopo parte appena il colpo è arrivato **e** è passato il 64% della durata. [V]
4. Senza prenotazione, dal 70% una direzione premuta chiude la mossa e si cammina a velocità piena. [L]
5. Durante capriola, affondo o scatto del caricato la pressione è **persa**, non prenotata. [L]

**Impatto**: il colpo arriva al primo fotogramma con `tempo ≥ h · durata`; tutti i nemici nella forma sono presi insieme. [V]

**Colpo perfetto, ×1,3** (`reattivo:71`, `mosse:102`) [V]: la pressione cade dopo l'impatto (`≥ t0 + h·d − 0,01`) e meno di 0,22 s prima
dell'avvio della mossa dopo; oppure entro 0,20 s dalla fine della mossa. Vale per la mossa che parte. Finestra misurata in
fotogrammi dalla prima pressione: Pugnale 4–27, Spada 6–32, Katana 7–29, Martello 10–41, Spadone 15–40. Scritta «Perfetto!».

**Verso chi** (`azione:31-35`) [V] sul blocco, [L] il resto:
1. nemico bloccato, se entro `r+7`;
2. se no il nemico entro `r+1,3` con `cos(angolo) − 0,02·distanza` più alto; la soglia è 0,82 rispetto al cursore (se il clic
   è di meno di 0,7 s fa) o 0,7 rispetto allo sguardo;
3. se no dritto, verso cursore o sguardo.

**Passo avanti** (`reattivo:35-37`, `reattivo:63-64`) [V]: 0,38 caselle, 0,62 al terzo colpo, +0,1 se perfetto; mai oltre
`distanza − raggio nemico − 0,55`. Scorre con `1−(1−k)²` in `durata · max(0,3; h)`. Con bersaglio a 1 casella 0,1; da 1,4 in su 0,38.

**Forme** (`mosse:40`, `mosse:46-50`, `mosse:66-72`, `mosse:139`).
`rn` = raggio del nemico: **0,75** boss, **0,5** se il modello è più alto di 50 px, **0,35** gli altri.
Nella fetta: 0,75 Troll e Grugnak, 0,35 tutti gli altri [V].

| Forma | Colpisce se |
|---|---|
| arco | `dist ≤ r+rn` e (`dist < 0,7` oppure il **centro** del nemico è entro metà angolo) |
| cerchio | `dist ≤ r+rn` |
| linea | lungo l'asse fra −0,4 e `r+rn`, di lato `≤ largh/2 + rn` |
| dardo | parte a 0,4 davanti, 12 caselle/s, percorre `r`; primo nemico a `< 0,45 + rn/2`; si ferma ai muri |
| fulmine | primo bersaglio entro `r`, poi salti al più vicino entro 3,6 non ancora preso; dal secondo in poi ×0,7 |

I muri **non** fermano archi, cerchi, linee e fulmini. [L]

**Effetti** (`mosse:52-58`, `mosse:120-122`, `reattivo:39-44`): si applicano dopo il danno, solo se il nemico è vivo.

| Effetto | Regola | Stato |
|---|---|---|
| Spinta `s` | vettore `(0,6·via dall'eroe + 0,4·direzione del colpo)·s`, almeno 0,16; scorre in 0,17 s; boss no | [V] |
| Tira | verso l'eroe, al massimo `s`, fermandosi a 1 casella; boss no | [L] |
| Sangue `n` | per `n` s, ogni 0,5 s `max(1, round(12% del colpo))`; il colpo è quello tirato, prima di parate ed elementi | [V] |
| Stordisce `n` | fermo e senza attacchi; sui boss ×0,35 | [V] |
| Spezza `n` | «Corazza spezzata»: danno subìto ×1,3 (§9) | [V] |
| Rallenta `n` | movimento al 45%; sui boss durata ×0,35 | [L] |
| Ruba vita | `max(1, round(danno fatto · %))`, scritta verde | [L] |

- Un nuovo colpo che fa sanguinare **riparte da capo**: 3 s danno 5 battiti (il sesto cade oltre il termine). [V]
- **Terzo colpo della catena**: i nemici normali barcollano 0,32 s e **perdono l'attacco in preparazione** («Interrotto»). Boss no. [V]
- Anche i colpi normali spingono sempre almeno di 0,16. [V]

| Sigla | Arma | Stamina | Colpo | Forma | r | Ang./largh. | Danno × | Durata | h | Spinta | Effetti |
|---|---|---|---|---|---|---|---|---|---|---|---|
| dag | Pugnale | 10 | 1, 2 | arco | 1,5 | 110° | 0,85 | 0,24 | 0,279 | 0,1 | — |
|  |  |  | 3 | linea | 1,9 | 0,8 | 1,45 | 0,34 | 0,31 | 0,2 | sangue 3 |
| swd | Spada | 14 | 1 | arco | 1,75 | 140° | 1 | 0,34 | 0,298 | 0,25 | — |
|  |  |  | 2 | arco | 1,75 | 110° | 1,1 | 0,34 | 0,298 | 0,25 | — |
|  |  |  | 3 | linea | 2,2 | 1 | 1,6 | 0,42 | 0,31 | 1,1 | — |
| axe | Ascia | 18 | 1, 2 | arco | 1,7 | 130° | 1,3 | 0,42 | 0,341 | 0,4 | — |
|  |  |  | 3 | arco | 1,85 | 70° | 1,9 | 0,5 | 0,36 | 0,6 | spezza 6 |
| ham | Martello | 22 | 1 | arco | 1,6 | 120° | 1,45 | 0,48 | 0,36 | 0,8 | — |
|  |  |  | 2 | arco | 1,6 | 100° | 1,55 | 0,48 | 0,36 | 0,8 | — |
|  |  |  | 3 | cerchio | 2 | — | 2,1 | 0,6 | 0,372 | 0,9 | stordisce 1,2 |
| spr | Lancia | 14 | 1 | linea | 2,7 | 0,7 | 1 | 0,3 | 0,279 | 0,3 | — |
|  |  |  | 2 | linea | 2,7 | 0,7 | 1,1 | 0,3 | 0,279 | 0,3 | — |
|  |  |  | 3 | arco | 2,4 | 220° | 1,3 | 0,46 | 0,341 | 1,2 | — |
| tri | Tridente | 15 | 1 | linea | 2,4 | 0,8 | 1 | 0,32 | 0,279 | 0,2 | — |
|  |  |  | 2 | linea | 2,4 | 0,8 | 1,1 | 0,32 | 0,279 | 0,2 | — |
|  |  |  | 3 | arco | 2,5 | 80° | 1,35 | 0,44 | 0,322 | — | tira 0,9 |
| stf | Bastone | 10 | 1, 2 | dardo | 7 | — | 0,95 | 0,3 | 0,279 | — | — |
|  |  |  | 3 | fulmine | 6 | — | 1,25 | 0,44 | 0,31 | — | 2 salti |
| scy | Falce | 16 | 1, 2 | arco | 2,1 | 160° | 1,05 | 0,38 | 0,31 | 0,3 | — |
|  |  |  | 3 | cerchio | 2,3 | — | 1,45 | 0,5 | 0,341 | — | ruba vita 15% |
| kat | Katana | 12 | 1, 2 | arco | 1,9 | 120° | 1,05 | 0,28 | 0,45 | 0,15 | — |
|  |  |  | 3 | linea | 2,6 | 0,7 | 1,7 | 0,4 | 0,5 | 0,4 | sangue 3 |
| sci | Scimitarra | 12 | 1, 2 | arco | 1,7 | 160° | 0,95 | 0,3 | 0,46 | 0,2 | — |
|  |  |  | 3 | cerchio | 2 | — | 1,4 | 0,44 | 0,52 | 0,5 | — |
| mzc | Mazza chiodata | 20 | 1, 2 | arco | 1,6 | 110° | 1,35 | 0,44 | 0,56 | 0,6 | sangue 2 |
|  |  |  | 3 | arco | 1,8 | 80° | 1,9 | 0,52 | 0,58 | 0,8 | stordisce 1, spezza 4 |
| fla | Flagello | 17 | 1, 2 | arco | 2,2 | 150° | 1,2 | 0,42 | 0,55 | 0,5 | — |
|  |  |  | 3 | cerchio | 2,4 | — | 1,6 | 0,54 | 0,6 | 1 | — |
| hal | Alabarda | 16 | 1 | linea | 2,9 | 0,7 | 1,1 | 0,34 | 0,46 | 0,3 | — |
|  |  |  | 2 | arco | 2,5 | 140° | 1,25 | 0,42 | 0,52 | 0,5 | — |
|  |  |  | 3 | arco | 2,7 | 240° | 1,5 | 0,5 | 0,56 | 1,3 | — |
| gsw | Spadone | 20 | 1, 2 | arco | 2 | 150° | 1,4 | 0,46 | 0,55 | 0,6 | — |
|  |  |  | 3 | arco | 2,2 | 90° | 2,1 | 0,56 | 0,6 | 1,2 | stordisce 1 |
| stc | Stocco | 9 | 1 | linea | 2,3 | 0,6 | 0,95 | 0,24 | 0,42 | 0,1 | — |
|  |  |  | 2 | linea | 2,3 | 0,6 | 1 | 0,26 | 0,42 | 0,1 | — |
|  |  |  | 3 | linea | 2,8 | 0,6 | 1,8 | 0,36 | 0,48 | 0,4 | sangue 3 |
| bip | Ascia bipenne | 20 | 1, 2 | arco | 1,8 | 160° | 1,35 | 0,44 | 0,56 | 0,5 | — |
|  |  |  | 3 | cerchio | 2,1 | — | 1,8 | 0,56 | 0,6 | 0,8 | spezza 5 |
| wrh | Martello da guerra | 23 | 1 | arco | 1,7 | 100° | 1,5 | 0,5 | 0,58 | 0,9 | — |
|  |  |  | 2 | arco | 1,7 | 100° | 1,6 | 0,5 | 0,58 | 0,9 | — |
|  |  |  | 3 | cerchio | 2,2 | — | 2,3 | 0,64 | 0,62 | 1 | stordisce 1,5 |
| run | Bastone runico | 10 | 1, 2 | dardo | 7,5 | — | 1 | 0,3 | 0,45 | — | — |
|  |  |  | 3 | fulmine | 6,5 | — | 1,3 | 0,46 | 0,5 | — | 3 salti |
| drl | Lancia draconica | 15 | 1 | linea | 2,9 | 0,7 | 1,05 | 0,32 | 0,46 | 0,3 | — |
|  |  |  | 2 | linea | 2,9 | 0,7 | 1,15 | 0,32 | 0,46 | 0,3 | — |
|  |  |  | 3 | arco | 2,6 | 240° | 1,4 | 0,48 | 0,55 | 1 | — |
| gla | Falcione | 16 | 1, 2 | arco | 2,4 | 150° | 1,2 | 0,42 | 0,52 | 0,4 | — |
|  |  |  | 3 | linea | 2,6 | 0,8 | 1,5 | 0,46 | 0,52 | — | tira 0,8 |

`h` = frazione della durata a cui arriva il colpo. Le ultime 12 armi hanno impatti **molto più tardi**: vedi §15.

**Tempi misurati** [V], attacco 100, caso 0,5, prenotando subito. Secondi dalla prima pressione.

| Arma | Avvio 2° / 3° / 1° dopo | Impatti | Danni | Stamina |
|---|---|---|---|---|
| Pugnale | 0,167 / 0,333 / 0,567 | 0,083 / 0,25 / 0,45 | 85 / 85 / 145 | 10 / 10 / 13 |
| Spada | 0,233 / 0,467 / 0,75 | 0,117 / 0,35 / 0,6 | 100 / 110 / 160 | 14 / 14 / 18,2 |
| Ascia | 0,283 / 0,567 / 0,9 | 0,15 / 0,433 / 0,75 | 130 / 130 / 190 | 18 / 18 / 23,4 |
| Martello | 0,317 / 0,633 / 1,033 | 0,183 / 0,5 / 0,867 | 145 / 155 / 210 | 22 / 22 / 28,6 |
| Lancia | 0,2 / 0,4 / 0,7 | 0,1 / 0,3 / 0,567 | 100 / 110 / 130 | 14 / 14 / 18,2 |
| Tridente | 0,217 / 0,433 / 0,717 | 0,1 / 0,317 / 0,583 | 100 / 110 / 135 | 15 / 15 / 19,5 |
| Bastone | 0,2 / 0,4 / 0,683 | 0,1 / 0,3 / 0,55 | 95 / 95 / 125 | 10 / 10 / 13 |
| Falce | 0,25 / 0,5 / 0,833 | 0,133 / 0,383 / 0,683 | 105 / 105 / 145 | 16 / 16 / 20,8 |
| Katana | 0,183 / 0,367 / 0,633 | 0,133 / 0,317 / 0,583 | 105 / 105 / 170 | 12 / 12 / 15,6 |
| Scimitarra | 0,2 / 0,4 / 0,683 | 0,15 / 0,35 / 0,633 | 95 / 95 / 140 | 12 / 12 / 15,6 |
| Mazza chiodata | 0,283 / 0,567 / 0,9 | 0,25 / 0,533 / 0,883 | 135 / 135 / 190 | 20 / 20 / 26 |
| Flagello | 0,283 / 0,567 / 0,917 | 0,233 / 0,517 / 0,9 | 120 / 120 / 160 | 17 / 17 / 22,1 |
| Alabarda | 0,233 / 0,517 / 0,85 | 0,167 / 0,467 / 0,8 | 110 / 125 / 150 | 16 / 16 / 20,8 |
| Spadone | 0,3 / 0,6 / 0,967 | 0,267 / 0,567 / 0,95 | 140 / 140 / 210 | 20 / 20 / 26 |
| Stocco | 0,167 / 0,333 / 0,567 | 0,117 / 0,283 / 0,517 | 95 / 100 / 180 | 9 / 9 / 11,7 |
| Ascia bipenne | 0,283 / 0,567 / 0,933 | 0,25 / 0,533 / 0,917 | 135 / 135 / 180 | 20 / 20 / 26 |
| Martello da guerra | 0,333 / 0,667 / 1,083 | 0,3 / 0,633 / 1,067 | 150 / 160 / 230 | 23 / 23 / 29,9 |
| Bastone runico | 0,2 / 0,4 / 0,7 | 0,15 / 0,35 / 0,633 | 100 / 100 / 130 | 10 / 10 / 13 |
| Lancia draconica | 0,217 / 0,433 / 0,75 | 0,15 / 0,367 / 0,7 | 105 / 115 / 140 | 15 / 15 / 19,5 |
| Falcione | 0,283 / 0,567 / 0,867 | 0,233 / 0,517 / 0,817 | 120 / 120 / 150 | 16 / 16 / 20,8 |

**Portata massima misurata** contro nemici piccoli = `r + 0,35`. [V]

**Tipo dal nome** (`base/78b_armeria.js:77`, poi `render:1844`): si cerca il testo nel nome, prima le 12 armi nuove, poi:
Pugnale, Pungiglione, Daga, Coltello → `dag`; Ascia, Mannaia → `axe`; Martello, Clava, Mazza, Randello, Maglio → `ham`;
Lancia, Picca → `spr`; Tridente → `tri`; Bastone, Scettro, Bacchetta, Verga → `stf`; Falce → `scy`; il resto → `swd`. [V]
Nel remake conviene salvare il tipo nell'oggetto: il nome serve solo a leggere i vecchi salvataggi.

## 6. Colpo caricato

1. Si **tiene premuto** lo stesso tasto. Alla pressione parte comunque un colpo leggero, che costa stamina. [V]
2. A **0,30 s** dalla pressione comincia la carica, se la ricarica è finita e non c'è uno scatto in corso (`mosse:130`). [V]
3. `carica = limita((secondi di carica − 0,25)/0,9; 0; 1)`: piena a **1,45 s** dalla pressione, scritta «Carico!». [V]
4. Parte **quando si lascia**, mai da solo; si può tenere quanto si vuole. Lasciare fra 0,30 e 0,55 s dà carica 0. [V]
5. Danno: `moltiplicatore · (0,65 + 0,85·carica)`, cioè da ×0,65 a ×1,5. Costa `26+14·carica`. [V]
6. La capriola annulla la carica senza spendere. Il caricato azzera la catena. [L]

| Sigla | Nome | Tipo | r | Danno × | Giri/raggio | Ricarica | Spinta | Effetti |
|---|---|---|---|---|---|---|---|---|
| dag | Danza delle lame | dash | 3,4 | 1,1 | — | 4,5 | — | sangue 4 |
| swd | Turbine | spin | 2,3 | 1,05 | 2 giri | 5 | — | — |
| axe | Salto del boia | leap | 3,6 | 2,3 | raggio 2,2 | 6,5 | — | spezza 6 |
| ham | Terremoto | slam | 3,3 | 2,3 | — | 7 | — | stordisce 1,8 |
| spr | Carica | dash | 4,4 | 1,9 | — | 5,5 | 1 | — |
| tri | Maremoto | wave | 4,3 | 1,6 | 75° | 6 | 1,3 | rallenta 3 |
| stf | Nova arcana | nova | 2,7 | 2,05 | — | 5,5 | — | rallenta 3 |
| scy | Danza della morte | spin | 2,6 | 1,3 | 2 giri | 6 | — | ruba vita 20% |
| kat | Passo fulmineo | dash | 4 | 1,6 | — | 5 | — | sangue 3 |
| sci | Vortice di sabbia | spin | 2,4 | 1,1 | 3 giri | 5,5 | — | rallenta 2 |
| mzc | Pioggia di chiodi | slam | 3 | 2 | — | 6,5 | — | sangue 4 |
| fla | Catena rotante | spin | 2,8 | 1,4 | 3 giri | 6,5 | — | stordisce 0,8 |
| hal | Colpo dall'alto | leap | 3,8 | 2,2 | raggio 2 | 6,5 | — | spezza 5 |
| gsw | Ruota d'acciaio | spin | 2,6 | 1,5 | 2 giri | 6,5 | — | — |
| stc | Flèche | dash | 4,2 | 1,7 | — | 4,5 | — | — |
| bip | Salto del berserker | leap | 3,8 | 2,4 | raggio 2,4 | 7 | — | spezza 6 |
| wrh | Scossa | slam | 3,6 | 2,5 | — | 7,5 | — | stordisce 2 |
| run | Cerchio runico | nova | 3 | 2,1 | — | 5,5 | — | spezza 4 |
| drl | Fiato di fuoco | wave | 4,5 | 1,8 | 70° | 6 | 0,8 | sangue 3 |
| gla | Mietitore | spin | 2,8 | 1,35 | 2 giri | 6 | — | ruba vita 10% |

| Tipo | Come colpisce (`mosse:79-95`, `mosse:135-137`) | Stato |
|---|---|---|
| dash | scatto di `min(r; distanza+1,2)` in 0,22 s, invulnerabile 0,32 s, prende chi passa a < 1,4, spinta 0,5 + la sua | [V] |
| leap | salto di 0,42 s (invulnerabile 0,57 s): ×0,35 a chi si attraversa, poi danno pieno nel raggio d'atterraggio | [V] |
| slam | cerchio `r` intorno all'eroe a 0,38 s | [V] |
| spin | cerchio `r` a 0,12 s, poi un giro ogni 0,27 s; il danno è **per giro** | [V] |
| wave | cono `r` subito | [V] |
| nova | cerchio `r` a 0,32 s, sul bersaglio se entro 6,5, altrimenti 3 caselle avanti | [V] |

Slam, spin, wave e nova non bloccano l'eroe: intanto cammina e può già colpire. [L]
Se la spinta non è scritta: 0,6 (slam, spin, leap, nova). Danni a carica piena, attacco 100 [V]: dag 165, swd 158×2, axe 35+345, ham 345,
spr 285, tri 240, stf 308, scy 195×2, kat 240, sci 165×3, mzc 300, fla 210×3, hal 35+330, gsw 225×2, stc 255, bip 35+360,
wrh 375, run 315, drl 270, gla 203×2.

## 7. Affondo e mosse speciali

**F** (`gioco:62-65`, `gioco:140-142`) [V]: scatto in linea retta di 0,16 s, **stamina 0**, **nessuna invulnerabilità**, ricarica propria.
- Bersaglio: quello del clic, altrimenti il nemico più vicino entro 7 (**ignora il blocco** [L]); se manca, lo sguardo.
- Colpisce una volta ogni nemico che passa a meno di 1,4 caselle; spinta 0,5. Non conta come colpo della catena.
- A 60 fotogrammi al secondo percorre circa il 4% in più di `r` (Spada 2,917): lo scatto dura 10 fotogrammi interi. [V]

| Famiglia (`gioco:53-55`) | r | Danno × | Ricarica | Vale per |
|---|---|---|---|---|
| Pugnale | 2,4 | 1,3 | 4,5 | dag |
| Spada | 2,8 | 1,6 | 6 | swd, kat, sci, gsw e ogni nome sconosciuto |
| Stocco | 3,4 | 1,7 | 6 | stc, e il Pungiglione (che per la catena è dag) |
| Lancia | 4 | 1,8 | 7 | spr, tri, hal, drl |
| Ascia | 2,2 | 2,1 | 8 | axe, bip |
| Martello | 2,2 | 2,3 | 9,5 | ham, mzc, fla, wrh |
| Bastone | 3 | 1,5 | 6 | stf, run |
| Falce | 2,6 | 1,8 | 7 | scy, gla |

**Mossa speciale** (maestria 5, `combattimento/8zzx_armi.js:25-32`) [L]: parte 0,14 s dopo l'affondo; a maestria 10 danno e portata ×1,35.

| Famiglia | Mossa |
|---|---|
| Pugnale, Spada, Stocco | striscia lunga 4,5, a meno di 1,1 dall'asse, ×1,4 |
| Ascia, Martello | cerchio 3, ×1,2; i nemici non boss aspettano almeno 1,2 s prima di attaccare |
| Lancia, Falce | cerchio 2,6, ×1,5, spinta 0,9 |
| Bastone | cerchio 4,5, ×1,1 |

## 8. Capriola, schivata, blocco

**Capriola** (`azione:43-48`, `reattivo:61`) [V]: Maiusc (alla pressione, dal fotogramma dopo), E, pulsante destro del controller.

| | Con una direzione | Senza (passo indietro) |
|---|---|---|
| Durata e velocità | 0,34 s a 7,6 caselle/s | 0,18 s a 7 caselle/s |
| Distanza a 60 fps | 2,66 | 1,28 |
| Invulnerabile dalla partenza | 0,36 s | 0,22 s |
| Stamina | 20 | 12 |
| Verso | tasti; se no il percorso del clic | via dal bersaglio bloccato; se no opposto allo sguardo |

- Ricarica **0,42 s dalla partenza**. Annulla mossa, prenotazione e carica. [V]
- Se rifiutata (ricarica, senza fiato) non si prenota; un Maiusc breve (< 0,24 s) riprova al rilascio. [L]
- **L'eroe non ha parata.** Sono i nemici a parare (§9).

**Attacco annunciato** (`reattivo:90-102`, `gioco:171`): un nemico in mischia a `distanza ≤ 0,9·portata` si ferma e avvisa per 0,5 s (boss
0,42), cerchio rosso che si riempie di raggio `1,05·portata + 0,3`. Alla fine colpisce chi è ancora dentro. A 60 fps: 0,517 e 0,433 s. [V]
L'attacco usato è quello di quando l'avviso è cominciato. Barcollare, morire o una **finestra aperta** lo cancellano. [V] il primo, [L] gli altri

**Schivata perfetta** [V]: allo scadere, la capriola è partita da **meno di 0,30 s**, da un punto entro `raggio del cerchio + 0,2`, ed eroe
invulnerabile o già fuori. Premi: niente danno, tempo a 0,3 per 0,5 s veri, **contrattacco** per 1,6 s.
In pratica: dagli 0,21 s dopo l'inizio dell'avviso in poi. Prima si è salvi senza premio. Solo contro gli attacchi annunciati in mischia.

**Contrattacco** (`reattivo:39`, `reattivo:47`, `reattivo:50`): ×2 sul moltiplicatore, prima del tiro.
- Colpo diretto: raddoppia **per tutti i nemici presi** e poi si spegne. [V]
- Dardi e caricati che arrivano dopo (slam, nova, spin): raddoppiano ma **non lo consumano**, fino a 1,6 s. [V]
- Affondo: non raddoppia e non consuma [V]; così anche lo scatto dei caricati dash [L].

**Schivata normale** (`gioco:23`) [V]: un colpo subìto da invulnerabili (anche proiettili e cerchi a terra) dà «Schivata!» e per 3 s il
**prossimo colpo è critico sicuro**. La schivata perfetta non dà il critico, la normale non dà il contrattacco.

**Bersaglio bloccato** (`azione:56-59`, `azione:91`) [V]
- Tab: nemici entro **12**, dal più vicino; ogni Tab passa al successivo dell'elenco rifatto in quel momento; dopo l'ultimo si libera.
- Si perde se muore o oltre **15** caselle, e cambiando zona. I nascosti non si bloccano. Sul telefono il tasto accende e spegne.
- Effetti: l'eroe lo guarda sempre, i colpi vanno verso di lui, il passo indietro si allontana da lui. Mirino rosso sul nemico.

**Sguardo senza blocco** (`reattivo:74-88`) [L]: ultimo nemico colpito o che ha attaccato (6 s, entro 6,5); bersaglio del clic entro 6;
il più vicino allertato entro 4,5. Durante la mossa guarda il colpo, in corsa e capriola dove va.

**Clic** (`azione:61-72`, `azione:82-84`) con un nemico visibile entro 10
- Clic: colpisce verso il cursore, non cammina. Su persone, porte e oggetti agisce come sempre. [V] il primo
- Clic su un nemico fuori portata: cammina e colpisce appena arriva a `r + rn − 0,05`; rinuncia dopo 20 s. [V]
  Quel primo colpo è «automatico»: niente stamina e niente passo avanti (`mosse:128`, `azione:38`). [V] automatico, [L] il costo
- Senza nemici entro 10 il clic cammina. [V]

## 9. Danno inflitto: ordine completo

**A. Tiro** (`gioco:13`), con `M` = moltiplicatore della mossa × 1,3 se perfetto × 2 se contrattacco [V]:

```
d = attacco · M · (0,8 + 0,4·caso)
se (critico sicuro) oppure caso2·100 < critico%:  d = d·1,8 ; critico sicuro spento
d = max(1, round(d))
```

**B. Passaggi sul nemico**, in quest'ordine; ogni riga riceve il risultato della precedente:

| # | Passaggio | Calcolo | Dove | Stato |
|---|---|---|---|---|
| 1 | Barriera del Campione, solo con Minaccia ≥ 1 | assorbe prima della vita | `combattimento/8zzzzq_minaccia.js:106` | [L] |
| 2 | In guardia, solo con Minaccia ≥ 1 | `max(1, round(d·0,2))`; quando si rompe `round(d·1,25)` | stesso | [L] |
| 3 | Elemento dell'arma contro quello del nemico | `max(1, round(d·f))`, f = 1,3 / 0,85 / 0,7 | `combattimento/8zzzzb_elementi.js:66` | [V] |
| 4 | Boss: punto debole aperto / stordito | `round(d·2)` / `round(d·1,5)` | `combattimento/8zzu_boss.js:22` | [V] |
| 5 | Corazza spezzata | `round(d·1,3)` | `mosse:144` | [V] |
| 6 | Boss immune (1,4 s a ogni cambio di fase) | 0, scritta «Immune»; niente maestria | `gioco:20` | [V] |
| 7 | Maestria +1, poi **parata del nemico** | `round(d·0,2)` | `gioco:20`, `render:1147` | [V] |

- **Parata**: 18% dei colpi diretti (boss 12%, soglia compresa), al massimo una ogni 1,6 s per nemico. Vale da ogni lato. [V]
- Gli affissi degli oggetti di Tomorrow entrano fra 5 e 6 (`tomorrow/8zk_unici.js:102`): nella fetta non esistono. [L]
- Sangue, bruciature, veleno e scosse saltano parata e maestria, ma non i passaggi 4 e 5. [L]
- A partita nuova la Minaccia è 0: i passaggi 1 e 2 non scattano. [V]
- Esempio [V]: 101 su boss col punto debole e corazza spezzata = 202, poi 262,6 → **263**.
- Boss (`combattimento/8zzu_boss.js`) [L]: fasi al 66% e 33% di vita; punto debole aperto 3 s, poi chiuso 8–10 s (il primo
  dopo 4 s); 4 colpi sul punto debole aperto lo stordiscono 3 s.
  **Grugnak a 0 si arrende**: non muore, si sceglie se risparmiarlo (`storia/8zzzq_scelte.js:32`).

**C. Dopo il danno**: spinta, stati, furto di vita; poi l'effetto dell'elemento.

**Elementi dell'arma** (`combattimento/8zzzzb_elementi.js:49-69`, `:74`, battiti `:140`).
Un'arma comune non ne ha; le altre 18/45/70/85% (Raro … Arena).
Scatta nel `18% + 6%·lv` dei colpi, `lv` 1–5. `d` = danno appena fatto. Forte ×1,3: fuoco→ghiaccio→vento→terra→fulmine→acqua→fuoco,
veleno→acqua, luce↔ombra. Contro chi è forte su di te ×0,85, stesso elemento ×0,7.

| Elemento | Effetto | Stato |
|---|---|---|
| fuoco | `2,5+0,5lv` s, ogni 0,5 s il 12% dell'attacco | [V] |
| veleno | `3+0,6lv` s, ogni 0,5 s il 7% dell'attacco | [V] |
| ghiaccio | velocità × `(0,6−0,04lv)` per `1,6+0,3lv` s; da lv 3 `25%+5%lv` di congelare 1 s, boss no | [V] il primo |
| terra | stordisce `0,6+0,12lv` s (boss 0,25) | [V] |
| vento | spinge `0,6+0,12lv` caselle, boss no | [V] |
| acqua | spinge 0,55, bagna 4 s, spegne il fuoco, cura `max(1, round(d·4%·lv))` | [V] |
| fulmine | 50% ai vicini (`1+lv/2` intero in giù, entro `3,4+0,3lv`); se bagnato +60% sul bersaglio, 100% sui bagnati vicini | [V] il +60% |
| ombra | cura `max(1, round(d·(6+2lv)%))` | [V] |
| luce | cura `max(1, round(vita massima·(1,2+0,6lv)%))`; +30% contro ombra | [V] la cura |

Nella fetta: Troll, goblin, arcieri, ratti, cavalcalupi, Grugnak = terra; lupo = vento; slime = acqua; sciamano = fuoco. [V]
**Nessun nemico della fetta mette stati sull'eroe**: gli elementi dei nemici contano solo in difesa. [L]

**Abilità del Maestro Dino** (`render:1149-1161`), tasti 1–4, niente stamina [L]:
Palmo (liv. 3, 300 oro): cono 3,2, ×2,2, spinta 1,5, 6 s · Calcio (5, 600): cerchio 2,3, ×1,6, invulnerabile 0,6 s, 8 s ·
Ombra (8, 1200): alle spalle entro 7, ×2,5 poi ×1,8 fisso, 10 s · Tigre (10, 2000): cura 30%, +25% attacco per 8 s, 25 s.

## 10. Danno subìto

`gioco:23` [V], nella Storia:

```
se invulnerabile: 0, critico sicuro per 3 s
danno = max(1, round( attacco nemico · (0,8 + 0,4·caso) · 100 / (100 + 2·difesa) ))
```

- Difesa 50 = danno dimezzato. **Non c'è tempo di grazia dopo un colpo**: due colpi nello stesso fotogramma contano entrambi. [L]
- Il colpo subìto non interrompe né spinge l'eroe. [L]
- Attacco del nemico (per la portata completa vedi il documento dei nemici): `base · (1+0,1·liv zona) · difficoltà · …`. Il livello di
  zona è quello di base +2; se l'eroe è più alto, `round(b + 0,6·(eroe − b))` (`combattimento/8zzzzk_bilancio.js:29`). [L]

| Nemico, eroe livello 1, Normale [V] | Zona | Vita | Attacco | Portata | Esperienza |
|---|---|---|---|---|---|
| Slime / Lupo / Goblin | Foresta, liv. 3 | 39 / 49 / 62 | 6,3 / 9,4 / 12,6 | 1,1 | 11,4 / 15,2 / 19 |
| Troll della Foresta (boss) | Foresta | 651 | 26,1 | 1,8 | 228 |
| Ratto / Goblin / Arciere | Tana 1, liv. 4 | 37 / 72 / 61 | 8,8 / 14,1 / 15,9 | 1 / 1,1 / 4,5 | 11 / 22 / 24,2 |
| Sciamano / Cavalcalupi | Tana 1 | 82 / 124 | 21,2 / 22,9 | 5 / 1,2 | 35,2 / 39,6 |
| Re Goblin Grugnak | Tana 2, liv. 5 | 1036 | 29,4 | 1,8 | 450 |

Proiettili dei nemici: 7 caselle/s, 1,6 s di vita, colpiscono a meno di 0,45; niente avviso rosso (`gioco:74`, `gioco:172`). [L]

## 11. Pozione

`gioco:71-73` [V]: tasto Q. Cura `round(35% della vita massima)`, senza superarla. Ricarica **2,5 s** («Pozione tra Ns»).
- **Immediata**: nessuna animazione, nessun blocco; si beve anche a metà di un colpo senza interromperlo. [V]
- A vita piena non succede nulla e non si consuma. [V]
- 25 oro di base, 110 per cinque; ogni uccisione ha l'8% di lasciarne una (`gioco:28`). [L]

## 12. Impatto e numeri

| Effetto | Valore | Dove | Stato |
|---|---|---|---|
| Fermo immagine | tempo a **0,04** per **0,05 s veri** | `reattivo:48` | [V] |
| … terzo colpo o moltiplicatore ≥ 1,4 | **0,085 s**; +0,02 se perfetto | `reattivo:47` | [V] |
| … caricato | 0,1 s, solo per il tipo wave (gli altri arrivano dopo) | `reattivo:50` | [L] |
| Strattone della visuale nella direzione | 4 px (7 se forte) su x, metà su y | `reattivo:48` | [V] |
| Tremolio | 0,12 se forte e `M ≥ 1,4`, altrimenti 0,09 sul terzo; cala di 2,2/s | `mosse:77`, `base/8_main.js:933` | [V] |
| Nemico bianco | 0,14 s | `reattivo:40` | [L] |
| Eroe colpito | lampo 0,15 s | `gioco:23` | [L] |

- Uno per attacco, non per nemico; se nessuno è preso, niente. Il dardo non dà fermo immagine [V], il fulmine sì [L].
- La visuale torna al suo posto da sola: 12% della distanza a ogni fotogramma (`render:1699`). [L]
- Rallentatore (`base/77_scene.js:8`): moltiplica il passo di tutto il gioco; la sua durata scorre in tempo vero. [L]

**Numeri** (`gioco:17-21`, `render:1723`) [V] i testi, [L] il disegno: durano 1 s, partono a 44 px da terra e salgono di 28 px a velocità
costante, pieni per 0,5 s e poi svaniscono; Georgia 15 px grassetto, bordo nero 3 px. Si spengono dalle Impostazioni.

| Caso | Testo | Colore |
|---|---|---|
| Danno al nemico / critico | `33` / `💥33` | `#ffffff` / `#ffd84a` |
| Danno all'eroe | `10` | `#ff6666` |
| Schivata, schivata perfetta, immune | parola | `#8ce7ff`, `#8ce7ff`, `#9adcff` |
| Perfetto / Contrattacco | parola | `#ffe28a` / `#ffd66e` |
| Pozione | `+26` | `#66ff66` |
| Parata del nemico / Interrotto | parola | `#d8e0ff` / `#c9b48a` |

## 13. Morte e ritorno; modo classico

`gioco:48-50` [V]
- **Facile, Normale, Difficile**: vita piena **subito**, oro × 1 / 0,85 / 0,75 troncato all'intero, poi si torna ad Aldoria (35,5; 43,5).
  Non si perdono esperienza, oggetti, pozioni o missioni. Schermo rosso, «Sei caduto · Ti risvegli ad Aldoria».
- Il passaggio dura 0,33 s di chiusura, poi il cambio, 0,09 s, 0,52 s di apertura (`base/77_scene.js:28`). [L]
- **Incubo**: il salvataggio è cancellato e compare la schermata finale.
- **Difetto da non copiare** [V]: durante la chiusura il gioco va avanti e l'eroe, di nuovo vivo, può morire ancora: 100 oro → 85 → 72.
- Il dungeon riparte dall'ingresso: vedi il documento sul mondo.

**Modo classico** (`SET.act=0`, `gioco:52`, `gioco:59-61`) [L]: capriola 0,26 s a 10 caselle/s, invulnerabile 0,4 s, ricarica 3 s, niente stamina,
niente avvisi dei nemici. Per il remake non serve.

## 14. Comandi

| Azione | Tastiera | Controller |
|---|---|---|
| Colpo (tenuto = caricato) | Spazio, X, clic sinistro | pulsante basso |
| Affondo | F | alto |
| Capriola / corsa | Maiusc breve / tenuto; E solo capriola | destro |
| Pozione | Q | croce su |
| Blocco | Tab | **nessuno di fabbrica** |
| Abilità 1–4 | 1–4 | dorsali e grilletti |

`controller/1c_tasti.js:15`, `controller/8tz_controller.js:18`. [L]

## 15. Contraddizioni

1. **Impatto delle 12 armi nuove.** Il commento in `reattivo:7` dice che ogni colpo arriva «a circa un terzo della mossa»; il codice (r. 31)
   accorcia `h` solo delle 8 armi caricate prima. Le altre stanno in `8zzzzzzb_mosse.js`, che viene **dopo**: impatto al 42–62%. [V]
   Sembra una svista. Con la regola generale sarebbe `h = max(0,26; h·0,62)`. **Da decidere** nel remake.
2. **Difesa e livello.** Lo stendardo dice «Attacco, difesa e vita aumentati» (`base/77_scene.js:75`): la difesa non cambia. [V]
3. **Aiuto iniziale.** Dice «Spazio: colpo ad area» (`base/8_main.js:1077`); oggi Spazio è la catena, tenuto è il caricato. [L]
4. **Ricarica della schivata sul pulsante.** Il cerchio è calcolato su 3 s (`base/6_ui.js:322`), quella vera è 0,42. Lo stesso
   per il caricato: su 6 s, quando va da 4,5 a 7,5. [L]
5. **Pungiglione.** Combatte come un pugnale nella catena e come uno stocco nell'affondo. [V]
6. **Difficoltà.** I moltiplicatori visibili nella scelta non sono tutti: `8v_sfida.js` ne aggiunge altri (§1). [L]

## 16. Sorprese per chi riscrive

- Affondo gratis, forte quanto un terzo colpo, senza invulnerabilità.
- Tenere premuto costa sempre anche un colpo leggero; lasciare presto spreca 26 di stamina per un colpo a ×0,65.
- Il caricato di Pugnale e Katana fa sanguinare di **1** a battito: lo stato passa con un colpo da 0 danni. [V] Pugnale
- La schivata «imperfetta» dà il critico sicuro (×1,8), quella perfetta il ×2: due premi diversi.
- Il Bastone con il contrattacco raddoppia ogni dardo per 1,6 s.
- I nemici parano il 18% dei colpi, da qualunque lato, senza preavviso.
- Due arrotondamenti di fila sono la norma (tiro, elemento, boss, corazza, parata).

## 17. Non capito o non provato

- [?] Se l'impatto tardivo delle 12 armi nuove sia voluto (§15.1).
- [?] Se il contrattacco non consumato da dardi e caricati ritardati sia voluto.
- [L] Mosse speciali della maestria, abilità di Dino, pasti, Campioni con poteri, barriere e guardie: letti, mai fatti girare.
- [L] Durate vere dell'iride, colori e disegno: le prove girano senza disegnare a schermo.
- Le misure sono a 60 passi al secondo. L'originale usa il passo vero (massimo 0,05 s): a passi più larghi cambiano di poco distanze
  di scatti e capriole. Nel remake: passo fisso 1/60.

## 18. Casi di prova

Misurati sul gioco vero con `godot/uscite/regole/casi_combattimento.mjs`; gli stessi in `godot/uscite/regole/combattimento.json`.
Attacco 100, passo 1/60 s, caso 0,5, nemico piccolo (`rn` 0,35), salvo detto. Tolleranza 0,005; i fotogrammi si contano dalla pressione.

| # | Caso | Ingresso | Atteso = misurato |
|---|---|---|---|
| 1 | Eroe nuovo | Partita nuova, Normale | vita 75, attacco 9, difesa 0, critico 5, xpPerLivello 32, stamina 101, oro 30, pozioni 3 |
| 2 | Eroe di livello 10 con il Pugnale iniziale | P.lv=10 | vita 210, attacco 27, xpPerLivello 1170, stamina 110 |
| 3 | Valore di un oggetto potenziato | [valore, +N, maestria]: [20,0,0] [20,1,1] [20,5,10] [3,5,0] | 20; 23; 45; 5 |
| 4 | Tiro del danno | attacco 100, moltiplicatore 1, caso 0,25 / 0,5 / 0,75, critico 5% | 90; 100; 110 |
| 5 | Tiro critico | attacco 100, primo caso 0,5 (danno), secondo 0,049 / 0,05 (critico) | 180; 100 |
| 6 | Catena della Spada | attacco 100, caso 0,5; [fotogramma, danno] | (7; 100) (21; 110) (36; 160) |
| 7 | Catena del Pugnale | come sopra | (5; 85) (15; 85) (27; 145) |
| 8 | Catena del Martello | come sopra | (11; 145) (30; 155) (52; 210) |
| 9 | Catena dello Spadone | come sopra | (16; 140) (34; 140) (57; 210) |
| 10 | Colpo perfetto | Spada: secondo clic al fotogramma 5 / 10 / 40 dal primo; danno del secondo colpo | 110; 143; 110 |
| 11 | La catena scade | Spada: secondo clic 0,6 s / 0,7 s dopo la fine della prima mossa; numero della mossa | 1; 0 |
| 12 | Stamina della catena | Spada, livello 1: stamina dopo il primo, secondo, terzo colpo | 87; 73; 54,8 |
| 13 | Portata della Spada | primo colpo, nemico piccolo a 2,09 e 2,11 caselle: colpito? | sì; no |
| 14 | Arco della Spada | primo colpo (140 gradi), nemico a 1,2 caselle, fuori asse di 69 / 71 gradi: colpito? | sì; no |
| 15 | Fulmine del Bastone | terzo colpo, quattro nemici in fila a 2, 4, 6, 8 caselle | 125; 88; 88; 0 |
| 16 | Sanguinamento del Pugnale | terzo colpo (145) su un nemico: [danno del battito, battiti] | 17; 5 |
| 17 | Corazza spezzata | Ascia: terzo colpo, poi un primo colpo | 190; 169 |
| 18 | Il terzo colpo interrompe | nemico con un attacco in preparazione, preso dal terzo colpo della Spada: attacco ancora vivo? | no |
| 19 | Tenere premuto | Spada: stamina spesa lasciando il tasto al fotogramma 17 / 20 / 90 | 14; 40; 54 |
| 20 | Caricato pieno della Spada | cbHeavy(1), nemico a 1,8 caselle: [fotogramma, danno] dei due giri | (8; 158) (25; 158) |
| 21 | Affondo della Spada | F, nemico a 2 caselle: [caselle percorse, danno, stamina spesa, ricarica] | 2,917; 160; 0; 6 |
| 22 | Camminare | 1 s verso destra dello schermo: spostamento (x, y) | 2,758; -2,758 |
| 23 | Correre | 1 s di corsa piena: [caselle, stamina spesa] | 5,85; 16 |
| 24 | Capriola | con la direzione premuta: [caselle in 21 fotogrammi, stamina, invulnerabilita, ricarica] | 2,66; 20; 0,36; 0,42 |
| 25 | Passo indietro | senza direzione, sguardo a +x: [spostamento x in 11 fotogrammi, stamina, invulnerabilita] | -1,283; 12; 0,22 |
| 26 | Senza fiato | stamina a 0, eroe fermo: secondi prima di poter agire di nuovo (30% di 101) | 1,383 |
| 27 | Muro | muro con il bordo a x=22: x finale camminando / con la capriola | 21,735; 21,887 |
| 28 | Danno subito | [attacco, difesa] a caso 0 / 0,5 / 0,999999: [10,0] [10,20] [25,50] [1,300] | (8; 10; 12) (6; 7; 9) (10; 13; 15) (1; 1; 1) |
| 29 | Attacco annunciato | goblin con attacco 10, difesa 0, eroe fermo: [secondi, danno, contrattacco] | 0,517; 10; no |
| 30 | Schivata perfetta | capriola 0,10 s / 0,25 s dopo l'inizio dell'avviso: [danno, contrattacco] | (0; no) (0; sì) |
| 31 | Contrattacco | Spada, due nemici nello stesso arco, contrattacco pronto: danni del primo colpo, poi ancora attivo? | 200; 200; no |
| 32 | Schivata normale | colpo subito con P.iv>0: [danno, secondi di critico sicuro, danno del colpo dopo] | 0; 3; 180 |
| 33 | Parata del nemico | colpo da 100; caso 0,17 / 0,19 su un nemico normale | 20; 100 |
| 34 | Boss e corazza spezzata | colpo da 101: nudo, punto debole, stordito, punto debole + corazza spezzata | 101; 202; 152; 263 |
| 35 | Pozione | vita 10 su 75: [vita dopo, ricarica in fotogrammi]; a vita piena si consuma? | 36; 151; no |
| 36 | Livello | xp 31, poi +1, poi +200: [livello, xp, vita] | (1; 31; 75) (2; 0; 90) (4; 10; 120) |
| 37 | Maestria | colpi per passare dal livello 0, 1, 2 e 9 al successivo | 20; 57; 104; 632 |
| 38 | Blocco del bersaglio | nemici A a 3, B a 5, C a 11,5, D a 12,5: cinque volte Tab; poi A portato a 14,9 e 15,1 | A; B; C; -; A; A; - |
| 39 | Morte | 101 di oro nella Foresta; Facile / Normale / Difficile: [oro, vita, zona] | (101; 75; town) (85; 75; town) (75; 75; town) |
| 40 | Morte con Incubo | salvataggio esistente, poi morte: [partita in corso, salvataggio presente, schermata] | 0; no; dead |
| 41 | Fermo immagine | colpo a segno: [ritmo, secondi] di Spada 1, Spada 3, Martello 1, dardo | (0,04; 0,05) (0,04; 0,085) (0,04; 0,085) (1; 0) |
