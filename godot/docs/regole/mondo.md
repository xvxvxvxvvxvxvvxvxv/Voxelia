# Mondo vivo: Aldoria, orari, zone, negozi

Regole dell'originale (cartella `src/`) per la fetta verticale: Storia, da soli, Aldoria, castello, Foresta, Tana dei Goblin.

- **[V]** verificato sul gioco in esecuzione · **[L]** letto nel codice e non provato · **[?]** non capito.
- `file:riga` è l'ultima definizione valida; i file `8z…` stanno nelle sottocartelle di `src/`.
- Unità: caselle (1 casella = 64×32 px sullo schermo), secondi, pixel. Le caselle si contano da 0; il centro è `x+0,5`.
- Le piante non si copiano qui: `godot/data/world/zones/<id>.json` (`terrain`, `decor`, `entities`), nomi e battute in `godot/data/tables/`.
- Combattimento, nemici, oggetti e missioni sono negli altri documenti: qui solo quello che tocca il mondo.

## 1. Basi

**Codici del terreno** (`M`): 0 terreno, 1 muro o albero, 2 acqua, 3 edificio, 4 strada o ponte, 6 arredo che blocca, 8 tappeto, 9 vuoto.
Si cammina solo su **0, 4, 8** (`WK`). Un arredo può anche stare su terreno 0: si vede ma non blocca.

**Sorte ripetibile** (`base/1_core.js:8-9`, `6_ui.js:149`), tutto a 32 bit; `imul` è il prodotto a 32 bit:

```
hs(s):  h=2166136261; per ogni carattere: h=imul(h XOR c,16777619)            -> intero senza segno
sd(a):  a+=0x6D2B79F5; t=imul(a^(a>>>15),1|a); t=(t+imul(t^(t>>>7),61|t))^t; -> (t^(t>>>14))/2^32
h01(s): come hs, poi h^=h>>>13; h=imul(h,0x5bd1e995); h^=h>>>15;             -> h/2^32
```

**Ordine di ogni passo** (`upd`, `base/5_game.js:139`; `dt` al massimo 0,05 s) [L]: orologio, cancelli, boss, falò, orari degli abitanti,
sonno nelle case, segreti, movimento dell'eroe, oggetto vicino (`IT`), bersaglio del clic, abitanti a passeggio, nemici.
Salvataggio ogni 20 s e a ogni cambio di zona.

## 2. Orologio, luce, meteo

`base/75_tempo.js`. **1 secondo vero = 1 minuto di gioco**; un giorno = 1440 minuti = 24 minuti veri [V].

- `P.gt` = minuti di gioco dall'inizio. Partita nuova: 480, cioè **giorno 1, ore 8:00** [V]. Giorno = `floor(gt/1440)+1`.
- L'orologio **non si ferma** con pannelli, dialoghi o negozi aperti [V]. In dungeon e interni il tempo scorre, ma la luce è fissa [L].
- Si ferma solo durante i filmati e nel menu (`upd` non gira) [L].
- A mezzanotte: stendardo «Giorno N», «Un nuovo giorno ad Aldoria: i mercanti hanno cambiato i prezzi» [V].

| Ore | Fase (`phase`, r.13) |
|---|---|
| 0–5 | Notte |
| 5–7 | Alba |
| 7–12 | Mattina |
| 12–18 | Pomeriggio |
| 18–21 | Tramonto |
| 21–24 | Notte |

**Buio** `NK` (r.10), con `h` in ore decimali [V]:
1 se `h<5` o `h>=21`; `1-(h-5)/2` fra 5 e 7; `(h-18,5)/2,5` da 18,5 a 21; altrimenti 0.

**Arancio di alba e tramonto** `DK` (r.12) = `max(0, 1-|h-6,2|/1,3, 1-|h-19,3|/1,5)` [V].

È «notte» per le regole quando `NK>0,5`: dalle **19:45 alle 6:00**, solo all'aperto.

| Effetto della notte | Valore | Dove |
|---|---|---|
| Esperienza dei nemici all'aperto | ×1,2, arrotondata [V] | `75_tempo.js` |
| Si può dormire a letto | `NK>=0,5` [V] | `4_render.js:1395` |
| Musica `town` ↔ `notte` in città | `NK>0,55` [L] | `8_main.js:324` |
| Lampade sul bordo della fontana | `NK>0,3` [L] | `4_render.js` |
| Creature della notte nella Foresta | solo da Minaccia 2 [L] | `8zzzzr_notti.js:18` |

**Disegno della luce** (`nightDraw`, r.25) [L]:

- velo `rgba(5,8,30, 0,78·NK)` su tutto; sopra, velo arancio `rgba(255,120,40, 0,14·DK·(1-NK/2))`;
- buchi di luce nel velo (raggio in px a zoom 1): eroe 210 (forza 0,95), torce 180, portali non porta 130, proiettili 60;
- altre luci (lampioni, finestre, ronda): al massimo 70, entro 22 caselle in distanza Manhattan. Torcia della ronda 130 px, `255,170,80`;
- 110 stelle; il sole va da est (6:00) a ovest (19:00), la luna parte alle 19:00 e dura 11 ore.

Colori del cielo sull'orologio, per ora (interpolare):
`0 #0b1230 · 4,6 #16204a · 5,6 #5a3a6a · 6,3 #e88a4a · 7,5 #7ab8e8 · 12 #a8d8f8 · 17,6 #7ab8e8 · 19,3 #e8804a · 20,4 #4a2a5a · 21,5 #16204a`.
Icona del sole fra le 6 e le 19:30, altrimenti luna.

**Meteo: in Storia non c'è.** Pioggia, neve e temporali valgono solo in Tomorrow (`8zzzb_meteo.js:25`) [L].
Ci sono solo particelle fisse per zona (`pt`): foglie nella Foresta, petali in città, polvere nei dungeon.

## 3. Movimento e collisioni

| Cosa | Valore | Prova |
|---|---|---|
| Passo dell'eroe | **3,9 caselle/s**, uguale in diagonale | [V] |
| Corsa (Maiusc tenuto ≥0,24 s, in movimento: premendolo parte prima una capriola) | +1,95 → **5,85 caselle/s** | [V] |
| Stamina massima | `100 + min(60, livello)` | [V] a livello 1: 101 |
| Consumo della corsa | 16/s | [V] |
| Ricarica | dopo 0,65 s: 30/s camminando, 42/s da fermi | [V] / [L] |
| Stamina a 0 | niente corsa finché non torna al 30% | [V] |
| Capriola (Maiusc o E, in movimento) | 7,6 caselle/s per 0,34 s, costa 20 | [V] |
| Capriola da fermi | passo indietro di 1,26 caselle (7/s × 0,18 s), costa 12 | [V] |
| Durante un colpo / una carica | passo ×0,35 / ×0,45 | [L] |

- **Direzioni dei tasti** rispetto allo schermo, in caselle (`keyDir`, `5_game.js:57`), poi normalizzate [V]:
  W `(-1,-1)`, S `(+1,+1)`, D `(+1,-1)`, A `(-1,+1)`. In vista 3D si ruotano dell'angolo `yaw-45°` (`8zm_3d.js:369`).
- **Collisione** (`blk`, `5_game.js:18`): un asse alla volta, prima x poi y. Il passo su un asse vale solo se la casella che contiene
  `posizione + passo + segno·0,24` è calpestabile. Quindi si scivola lungo i muri e ci si ferma a 0,24 dal bordo [V].
- L'eroe **non** urta abitanti, nemici, forzieri né cartelli: bloccano solo le caselle [L].
- **Clic**: percorso a 8 direzioni in ampiezza, senza tagliare gli angoli (`path`, `3_world.js:16`), alla stessa velocità e senza collisioni.
  Se la casella è bloccata si va alla calpestabile più vicina entro 4 (`pathTo`, `8_main0_attivita.js:605`) [V].
- Con una finestra aperta i tasti non muovono l'eroe; aprirla azzera percorso, bersaglio e corsa. Un clic fuori la chiude soltanto
  (`8zzzza_fermo.js`) [L].
- Il cavallo (tasto H) si compra ai Campi: fuori dalla fetta. Il cavallo Saetta in città è solo un abitante.

## 4. Interazione

- **Tasto R** (rimappabile, azione `use`). **E non interagisce: è la schivata**, come Maiusc.
- Si sceglie l'entità interattiva **più vicina entro 1,7 caselle** (minore stretto: a 1,70 niente) [V]. Nessuna precedenza fra tipi [V]:
  solo gli animali da compagnia passano per ultimi [L] (`8zzzzj_intralcio.js`).
- Sopra l'oggetto scelto appare il tasto (altezza 26 px per un personaggio, 22 per un passaggio, 12 per il resto).
- **Clic** (`nearAt`, `8_main2_avvio.js`): bersaglio entro 26 px dal cursore (44 per i boss), distanza `hypot(dx, dy·0,8)`.
  L'eroe cammina e agisce quando è a **≤1,25 caselle** [V]; il percorso si ricalcola ogni 0,25 s.

Tipi raggiungibili nella fetta (`act`, `5_game.js:92` e agganci successivi):

| `k` | Cosa | Effetto |
|---|---|---|
| `npc` | abitante | chi passeggia si ferma 6 s; pannello di dialogo; voce; telecamera ×1,25 a metà strada |
| `po` | porta, cancello, scala | cambio di zona (§7), se non è chiuso |
| `ch` | forziere | §9 |
| `dr` | oggetto a terra | nello zaino; pieno (24 posti) → «Zaino pieno (24/24): …» e resta lì [V] |
| `res` | Erba Lunare (Foresta) | +1, sparisce e ritorna dopo **75 s** [V] |
| `dig` | terra smossa | §9 |
| `lev` | leva della Tana | §10 |
| `lore` | pagina di diario | si raccoglie una volta sola (`P.lore`), apre il testo |
| `shard` | frammento della Corona | `P.sh` + testo; al sesto `P.st` 1→2 |
| `secret`, `portac` | segreto degli interni | §8 |
| `letto`, `stash` | letto e baule del Motel | §8 |
| `board` | Tabellone dell'Arena | classifica (serve il server) |
| `alg` | manifesti e fiori di Aldoria | testo |
| `mest47` | Bottega dei mestieri | mestieri |
| `ani47s`, `dil48`, `al48`, `torre43` | animali, scelta del giorno, alleati, Torre | pannelli fuori dalla fetta |
| `cls48b`, `carte47`, `srv55`, `a1gz` | albo, carte, serraglio, giornali | pannelli fuori dalla fetta |

Non sono interattivi: insegne (`ins50`, `a1sign`), torce (`tc`), forzieri già aperti (`cho`).
Tasti: Q pozione, F affondo, Spazio colpo ad area, 1–4 abilità, I zaino, J missioni, K diario, M mappa, Tab blocca il bersaglio, Esc chiude.

## 5. Aldoria: chi c'è e quando

Pianta 72×72, si parte in **(35,5; 43,5)** [V]. In Storia da soli gli oggetti e le persone nascono sempre negli stessi punti [V].
Nella fetta (`P.st<3`) la città è nella fase 0: fiume pieno, stendardi blu, manifesti «RICERCATO» (`8zzzzzz_aldoria_fasi.js:7`).

**Regola degli orari** (`8_main.js:295-325`; solo città, Quartiere Nobile, Campi, Porto). Ogni abitante ha un ritardo fisso
`o = (hs(nid+nome) mod 1000)/1000`, dove `nome` è quello mostrato. È fuori quando:

| Chi | Fuori se |
|---|---|
| abitanti normali | `h >= 6,4+0,9·o` e `h < 19,7+0,9·o` |
| mercato: i quattro banchi e Ugo | `h >= 6,6+0,4·o` e `h < 19+0,3·o` |
| ronda notturna | `h >= 20+0,6·o` oppure `h < 6,2+0,4·o` |
| sempre: nome o id con guardia, sentinella, capitano, recluta, ronda (di giorno); animali; guardie ai cancelli | — |

Orari misurati (minuto di uscita e di rientro) [V]:

| Abitante | id | Posto | Esce | Rientra |
|---|---|---|---|---|
| Piccolo Tommaso | `tommaso` | 32,5; 27,5 | 07:03 | 20:21 |
| Araldo della Piazza | `araldo` | 39,5; 39,5 | 06:43 | 20:01 |
| Mercante Ugo | `ugo` | 47,5; 30,5 | 06:53 | 19:13 |
| Pescatore Nino | `nino` | 37,5; 61,5 | 07:18 | 20:36 |
| Il Moreau | `moreau` | 3,5; 51,5 | 06:32 | 19:50 |
| Nonno Remo | `remo` | 28,5; 38,5 | 06:50 | 20:08 |
| Fruttivendola Nora | `mv_frutta` | 31,5; 31,5 | 06:56 | 19:15 |
| Pescivendolo Tano | `mv_pesce` | 40,5; 31,5 | 06:54 | 19:14 |
| Fornaio Beppe | `mv_pane` | 31,5; 40,5 | 06:49 | 19:10 |
| Fioraia Viola | `mv_fiori` | 40,5; 40,5 | 06:58 | 19:17 |
| Anna (passeggia) | `v0` | 55,5; 20,5 | 06:44 | 20:02 |
| Bruno (passeggia) | `v1` | 17,5; 9,5 | 06:34 | 19:52 |
| Carla (passeggia) | `v2` | 51,5; 35,5 | 07:14 | 20:32 |
| Dario (passeggia) | `v3` | 56,5; 34,5 | 07:07 | 20:25 |
| Elsa (passeggia) | `v4` | 44,5; 35,5 | 06:52 | 20:10 |
| Fosco (passeggia) | `v5` | 38,5; 32,5 | 07:07 | 20:25 |
| Greta (passeggia) | `v6` | 13,5; 36,5 | 07:07 | 20:25 |
| Ivo (passeggia) | `v7` | 22,5; 53,5 | 06:44 | 20:02 |

Sempre presenti [V]: Capitano Marcus (37,5; 3,5), Guardia della Porta (33,5; 3,5), Guardia del Castello (8,5; 14,5),
Recluta di ronda (10,5; 34,5, passeggia), cavallo Saetta (63,5; 49,5) e dieci Guardie del Re ai cancelli:
(68,5; 33,5 e 37,5), (3,5; 33,5 e 37,5), (14,5 e 18,5; 3,5), (68,5; 14,5 e 18,5), (3,5; 50,5 e 54,5).
**33 persone di giorno, 19 di notte** [V]. La ronda sono 4 guardie con la torcia: (33,5; 31,5), (38,5; 40,5), (35,5; 32,5), (30,5; 36,5).

**Come rientrano** [V con Ugo]: ogni 0,4 s si controlla l'ora. Finito il turno l'abitante cammina fino alla **porta non chiusa più vicina
al suo posto** (in linea d'aria) e sparisce lì, con un rumore se l'eroe è entro 8. La mattina compare a quella porta e torna al suo posto.
La ronda appare e sparisce al proprio posto. Se si parlava con chi rientra, il dialogo si chiude. Entrando in zona fuori orario,
l'abitante semplicemente non c'è.

**Passeggio** (`5_game.js`, `wd`): velocità **1,6 caselle/s** [V]. Finito il percorso aspetta `2+5·caso` s, poi sceglie una casella a caso
entro ±6 **da dove si trova**, che sia strada (codice 4), con un percorso di al massimo 14 passi [L]. Non torna verso casa: in 5 minuti Anna
si è allontanata di 15 caselle [V]. Non c'è un giro prestabilito, neanche per la ronda.

**Mercato** aperto se `7 <= h < 19` [V]: fuori orario i banchi si disegnano coperti. I banchi non hanno un negozio: si parla soltanto.
Entro **10 caselle** ogni venditore grida una delle sue tre frasi (`sh`) ogni `7+7·caso` s,
testo che sale color `#fff6d8` [V: fra 7,2 e 13,6 s; niente da lontano].
Nessun altro parla da solo quando si passa: non ci sono fumetti di strada.

**Animazioni** (`8_main.js:1540`) [L]: camminata con gambe e braccia opposte a 10 rad/s; da fermi respiro `sin(2,2·t)·0,45` px e un gesto proprio
(`an`, tabella `ANIMN` in `personaggi.json`); parlando il braccio destro gesticola a 5 rad/s; chi dorme respira piano a testa bassa.
Chi non ha un modello con le ossa usa pose più semplici. Lo sguardo va verso l'eroe quando si parla.

**Oggetti in città** [V]: tabellone (44,5; 14,5); manifesti (31,5; 28,5), (43,5; 29,5), (20,5; 51,5), (58,5; 18,5); fiori (2,5; 50,5);
Torre (60,5; 14,5); Bottega dei mestieri (34,5; 39,5); animali (40,5; 36,5); Viandante (32,5; 34,5); alleati (24,5; 42,5); albo (42,5; 13,5).
Bottega e simili cercano la casella libera più vicina a un punto fisso: se una persona manca possono spostarsi di qualche casella.

## 6. Interni

Nessuna porta ha un orario: **i negozi sono sempre aperti** e chi sta negli interni non se ne va mai [V con la Fucina].
Eccezione, il sonno: negli id `in_house*`, `in_villa*`, `in_casa_p*`, se `h>=21,5` o `h<6`, tutti tranne il gatto dormono (`z z Z` ogni 2,2 s) e
parlare dà solo «Zzz... dorme profondamente. Meglio tornare di giorno.» [V]

Porte sulla città (posizione della porta → id), abitanti e passaggi interni [V]:

| Id | Porta | Chi c'è (ruolo) | Porta anche a |
|---|---|---|---|
| `in_castle` | 8,5; 12,5 | Re Aldric 7,5; 2,5 · 2 Guardie Reali · Ciambellano Orsino 12,5; 13,5 | galleria, consiglio, cucine, appartamenti |
| `in_library` | 23,5; 9,5 | Saggio Elandor | `lib_archivio` |
| `in_tavern` | 6,5; 26,5 | Oste Gilda (locanda), Bardo Lino, Vera, Manuel, avventore | `tav_camere`, `tav_cantina` |
| `in_house1` | 20,5; 23,5 | Mamma Rosa, 1 forziere | |
| `in_alch` | 26,5; 23,5 | Erborista Mira (pozioni) | |
| `in_smith` | 41,5; 24,5 | Fabbro Borin (fucina) | |
| `in_temple` | 50,5; 26,5 | Sacerdotessa Lia (cura) | `tem_cripta` |
| `in_house2` | 20,5; 43,5 | gatto Briciola, 1 forziere | |
| `in_house3` | 26,5; 30,5 | Vecchio Gerald, 1 forziere | |
| `in_panetteria` | 21,5; 30,5 | Gemma, Lillo | |
| `in_sartoria` | 27,5; 43,5 | Ottavia, cliente | |
| `in_caserma` | 8,5; 33,5 | Ruggero, Maestro Dino (abilità), Ryan, 1 forziere | `bar_dorm` |
| `in_scuderia` | 62,5; 45,5 | Aldo, 3 cavalli | |
| `in_osservatorio` | 63,5; 9,5 | Tolomeo | `oss_cupola` |
| `in_municipio` | 61,5; 26,5 | Bernardo, Fulvio, Livia | `mun_piano` |
| `in_motel` | 30,5; 61,5 | Rosalba (stanze), viaggiatore | `in_motel2` → `in_stanza1…6` |
| `in_serraglio` | 63,5; 59,5 | Selene | |
| `in_gazzetta` | 7,5; 59,5 | Tito, Ispettore Carlo | |
| `in_casino`, `arena` | 23,5; 50,5 · 46,5; 13,5 | fuori dalla fetta | |

**Castello** [V]: sala del trono (16×16) → `cas_galleria` (1,5; 8,5), `cas_consiglio` (14,5; 8,5), `cas_cucine` (1,5; 13,5),
`cas_appartamenti` (14,5; 13,5). Galleria → `cas_armeria` → `cas_prigioni`. Galleria → **arazzo** (1,25; 10,5) → `cas_passaggio` → `cas_cripta`.
Consiglio → `cas_archivio`. La prima volta R sull'arazzo scopre il segreto `c2` e non fa passare; dalla seconda si passa [V].

Il Re ha posizione e battute per stato (`P.st`). Con `P.st=0` il pulsante «Accetta la missione del Re» porta a `P.st=1` (`6_ui.js:138`).

## 7. Collegamenti fra zone

Non c'è **nessun viaggio rapido** in Storia, né niente da sbloccare [L]: la mappa del regno è solo una guida. Si passa dai cancelli.

**Dove si arriva** (`load(a,da)`, `3_world.js:22` e agganci): accanto al passaggio di arrivo che porta indietro alla zona `da`.
`nearFree` guarda gli anelli di raggio 1…5 da in alto a sinistra (prima dy poi dx, da -r) e prende la prima casella calpestabile
senza passaggi né persone. Quindi di solito si arriva **in diagonale in alto a sinistra** della porta. Senza `da`: punto di partenza.

| Da → a | Arrivo [V] | Da → a | Arrivo [V] |
|---|---|---|---|
| città → castello | 6,5; 14,5 | castello → città | 7,5; 12,5 |
| castello → galleria | 11,5; 6,5 | galleria → castello | 2,5; 7,5 |
| castello → consiglio | 1,5; 6,5 | consiglio → castello | 13,5; 7,5 |
| città → taverna | 5,5; 12,5 | taverna → città | 5,5; 26,5 |
| città → fucina | 3,5; 9,5 | fucina → città | 40,5; 24,5 |
| città → erborista | 3,5; 8,5 | erborista → città | 25,5; 23,5 |
| città → tempio | 5,5; 11,5 | tempio → città | 49,5; 26,5 |
| città → Foresta | 31,5; 61,5 | Foresta → città | 34,5; 1,5 |
| Foresta → capanna | 3,5; 7,5 | capanna → Foresta | 45,5; 40,5 |
| Foresta → `tana@1` | 5,5; 36,5 | `tana@1` → Foresta | 53,5; 51,5 |
| `tana@1` → `tana@2` | 8,5; 19,5 | `tana@2` → `tana@1` | 41,5; 11,5 |

**Cancelli della città** [V]: Foresta (35,5; 1,5), Deserto (70,5; 35,5), Picchi (1,5; 35,5), Quartiere Nobile (16,5; 1,5), Campi (70,5; 16,5),
Porto (54,5; 70,5), Borgo delle Ceneri (1,5; 52,5, chiuso). Tutti i cancelli non chiusi sono aperti da subito, a ogni livello.
Il cancello si apre da solo quando l'eroe è a meno di **3,6 caselle**: `apertura += (1-apertura)·min(1, 2,4·dt)`
(`gateTick`, `4_render.js:839`) [V]. È solo un disegno: si passa premendo R o col clic, mai camminandoci dentro.

**Passaggio**: iride nera centrata sull'eroe, chiusura 330 ms, pausa 90 ms, apertura 520 ms (`77_scene.js:28`) [L]. Poi il cartello della zona:
nome e «fase · ora», «Interno», «Dungeon» oppure «Piano del boss».

**Passaggi chiusi**, messaggi [V]:

- **Tana** (54,5; 52,5), si apre col capitolo 1 dell'Atto I:
  «Un'ombra ti sbarra la strada: non sai ancora dove portano i carri. Parla con il Capitano Marcus, alla porta nord.»
- **Borgo delle Ceneri**, con la missione del Moreau (fuori dalla fetta):
  «Il cancello del Borgo delle Ceneri è sbarrato da catene arrugginite. Il Moreau, qui accanto, sa come aprirlo.»
- **Stanze del Motel**, con l'affitto: «La stanza N non è tua: affitta una stanza alla reception, al piano terra.»
- **Scala della Tana**, con due leve (§10): «Una grata di ferro chiude la scala. Tira le due leve del piano nello stesso momento.»

Capitolo 1 [V], parte solo con `P.st=1` (missione del Re accettata): parla con Orsino (castello) → parla con Marcus (città) →
entra nella Foresta → sconfiggi 6 goblin o arcieri nella Foresta → parla con Marcus. Solo allora la Tana si apre (`8zzzzzu_atto1.js`).

**Soglia della Tana**: entrando da fuori al piano 1 compare sempre il pannello delle Maledizioni (`8zzw_maledizioni.js:29`) [V]:
«Entra senza maledizioni», «Entra maledetto», «Resta fuori» e una casella per non farselo più chiedere. Aumento del bottino:
nemici veloci 20%, furia 30%, orda 25%, gola secca 35%, fragile 30%, che si sommano.

**Foresta di Elmwood** (64×64) [V]: ingresso (32,5; 62,5), capanna di Ulrico (46,5; 40,5), Tana (54,5; 52,5), troll boss (30,5; 9,5),
6 Erbe Lunari (45,5 e 49,5; 12,5 e 16,5 · 47,5; 11,5 e 17,5), 4 forzieri fissi: (49,5; 41,5), (58,5; 22,5) e, ricchi, (11,5; 46,5), (32,5; 5,5).
La pianta è fissa (seme `bioma|forest|7.12`); **46 nemici e altri 4 forzieri cambiano posto a ogni ingresso** [V].

**Livello della zona** (`8zzzzk_bilancio.js:29`) [V]: `b = livello base + 2`; se l'eroe supera `b`: `round(b + (livello-b)·0,6)`.
Basi: Foresta 1, Tana piano 1 → 2, piano 2 → 3, più 3 per ogni ciclo già vinto. La città ha livello 0.

| Livello eroe | 1 | 3 | 5 | 6 | 10 | 20 |
|---|---|---|---|---|---|---|
| Foresta | 3 | 3 | 4 | 5 | 7 | 13 |
| Tana 1 | 4 | 4 | 5 | 5 | 8 | 14 |
| Tana 2 | 5 | 5 | 5 | 6 | 8 | 14 |

**Rientro in una zona**: si rigenera tutto (nemici, forzieri, erbe). Restano: oggetti a terra per 10 minuti veri, forzieri delle case (§9),
pagine già lette, terra già scavata, grata già aperta (solo nella sessione).

**Morte** (`5_game.js:48`) [V]: città (35,5; 43,5), vita piena, oro -15% a Normale (-25% Difficile, 0 a Facile).

## 8. Letto, baule, segreti

- **Letto** (stanza affittata) [V]: solo se `NK>=0,5`, altrimenti «Non hai sonno: si può dormire solo quando fuori è buio.».
  Vita piena e sveglia alle **7:00**: del giorno dopo se è mezzogiorno passato, dello stesso giorno se è già oltre mezzanotte.
  Sogno nel 3% dei casi, certo alla ventesima dormita se non è mai uscito; poi 2% [L].
- **Motel**: stanza `px('motel',250)`, una volta sola. Numero `1 + hs(nome) mod 6`. Baule da 40 posti.
- **Segreti** (`8_main.js:386`): nome visibile entro 2,6 caselle, luccichio entro 3,6 se non trovato. La prima volta **+25 esperienza** [V].
  Tutti i 14 del castello (`c1…c14`): +400 oro. Tutti e 27: +1000 oro, ma 5 stanno in zone fuori dalla fetta, quindi qui non si può.
  Posizioni e testi in `tables/segreti.json` (`SECD`).

## 9. Forzieri, terra smossa, bottino

**Forziere** (`5_game.js:103`), `L` = livello della zona, o `max(1, livello eroe - 1)` dove la zona ha livello 0 (case):

- normale: 1 o 2 oggetti di livello `L+1`; oro `round(caso(10…30)·(1+L))`;
- ricco: 3 oggetti di livello `L+1`, almeno Rari; oro `round(caso(10…30)·(1+L)·3)`.
- Tana piano 1 a livello 1 (`L=4`): 50–150 oro, ricco 150–450 [V]. Gli oggetti cadono accanto e vanno raccolti.
- Il forziere delle case ritorna dopo **600 s veri** (`P.hc`) [V].

**Un oggetto che cadrebbe in un muro** va alla casella libera più vicina (`dropOk`).

**Terra smossa** (`8zzz_scavo.js`): 3 punti per zona all'aperto, **per giorno di calendario vero**, seme `scavo|giorno|codice|zona`.
Si vede solo entro 5 caselle; suggerimento la prima volta entro 3,2. Dopo 0,65 s esce, secondo un numero già deciso `r` [V per la pozione]:

| `r` | Cosa |
|---|---|
| < 0,07 | scala per la Grotta segreta `cava43` (24×24, 3 forzieri di cui il primo ricco, 4 nemici) |
| < 0,15 | oggetto Leggendario, livello `L+3` |
| < 0,35 | oggetto di livello `L+1`: minimo Epico sotto 0,22, Raro sotto 0,29, poi Comune |
| < 0,55 | 1 pozione (2 da 0,45) |
| altrimenti | `round((15+45·r)·(1+0,3·L))` oro |

**Cespugli, casse, barili non si rompono e non si perquisiscono**, né in città né nella Tana: sono solo arredi [L].

## 10. La Tana dei Goblin

Generata da un seme fisso `solo` + `tana@N` + `#` + ciclo: **sempre uguale**, nemici compresi, finché non si batte il boss [V].
Lato `44+4·piano`: 48 e 52. Il generatore è già in `godot/scripts/world/dungeon_generator.gd`; valori da ritrovare [V]:

| | Piano 1 | Piano 2 |
|---|---|---|
| Stanze (x,y l×a) | ingresso 4,36 9×8 · tana 21,30 10×12 · miniera 13,3 9×6 | ingresso 7,19 10×6 · fungaia 2,38 6×8 · tana 19,37 10×9 |
| | deposito 25,10 12×11 · deposito 10,18 9×8 | miniera 34,29 6×10 · **boss 38,3 12×7** · fungaia 23,7 11×10 |
| | tana 36,23 8×11 · scala 39,7 6×11 | accampamento 9,7 12×10 · accampamento 38,15 6×10 |
| | fungaia 37,36 8×7 · miniera 4,8 6×8 | deposito 19,19 9×10 · fungaia 10,38 7×9 · tana 10,27 7×6 |
| Uscita / discesa | 4,5; 36,5 / 42,5; 12,5 | salita 7,5; 19,5 |
| Nemici | 22: 5 goblin, 4 arcieri, 6 sciamani, 4 cavalcalupi, 3 ratti | 26 + Re Goblin Grugnak 44,5; 6,5 |
| Forzieri (tutti normali) | 41,5; 22,5 · 43,5; 38,5 · 7,5; 33,5 · 4,5; 10,5 | 44,5; 28,5 · 22,5; 37,5 · 19,5; 24,5 · 34,5; 13,5 · 21,5; 43,5 |
| Pagina di diario | 15,5; 23,5 | 48,5; 9,5 |

- **Nome della stanza** che sale sopra l'eroe entrando (`✦ La vecchia miniera`), tranne ingresso e sala del boss [L].
- **Arredi per stanza** (`8zzzze_dungeon.js:70-128`); `k = max(1, round(caselle/22))`. Bloccano tutti, tranne cristalli sospesi e cerchio magico:
  accampamento 1+k tende, falò spento, k ossa, k casse · fungaia 2+2k funghi · deposito casse e barili lungo i muri e un tesoro finto ·
  tana 2+k ossa, k travi · miniera 1+k travi, carrello, cristallo · ingresso 2 bracieri · boss 8 colonne in cerchio e altare.
- Un arredo che blocca non va mai vicino a un varco, né sulla riga o colonna centrale della stanza: resta sempre un passaggio.
- **Non ci sono trappole** nella Tana (la piastra con le punte è solo nella Piramide, ed è solo un disegno) [L].

**Leve e grata** (`8zzv_leve.js`), solo sul piano 1 [V]:

- la scala nasce chiusa; dopo 2,6 s: «La scala per il piano di sotto è chiusa da una grata: cerca le due leve e tirale insieme.»;
- ogni leva resta giù **18 s**. Quando sono giù entrambe la grata si apre, e resta aperta per tutta la sessione di gioco;
- tirare una leva fa uscire **3 guardiani** già in allarme a 3 caselle (se i nemici sono meno di 40);
- posizioni: 25–55% e 50–95% della distanza massima dall'ingresso, a più di 6 dalla scala, a 12 o più fra loro:
  entrando dalla Foresta (17,5; 25,5) e (33,5; 16,5).

**Falò accesi** (`4_render.js:880-895`) [V]: vita **+3% del massimo al secondo** a meno di **1,9** caselle dal centro.
Solo se non c'è un nemico in allarme entro 7 caselle [L].
Fino a 3 per piano, a distanza di passi 3–9, 40–60% e 70–85% del massimo **dal punto in cui si entra**. Se un falò taglia il piano non si accende.
La posizione cambia quindi con l'ingresso: `tana@1` dalla Foresta (41,31) e (5,39); da sotto solo (41,15); `tana@2` da sopra solo (13,23).
Il falò blocca la casella, con due ceppi in diagonale.

**Sala del boss** (santuario, la stanza più lontana dall'ingresso): boss al centro, nessuna porta che si chiuda. Alla morte (`dungeonClear`):
forziere ricco, frammento se manca, portale d'uscita ad almeno 3 caselle. Il portale chiede **sempre** conferma e dice che cosa resta a terra.
Il ciclo aumenta: la Tana si rimescola e vale 3 livelli in più (misurato: 7 e 8) [V].

## 11. Negozi

**Prezzo del giorno** (`6_ui.js:150-153`), cambia a mezzanotte, uguale per tutti [V]:

```
evento(d):  u=h01("ev"+d);  u<0,14 saldi ×0,8;  u>0,88 rialzo ×1,2
offerta(k,d): h01("of"+k+d) < 0,2  ->  ×0,65
pf(k,d) = (0,75 + 0,6·h01(k+":"+d)) · evento · offerta
px(k,base) = max(1, round(base · pf(k,oggi) · M))
M = (1 + 0,08·P.st) · (1 + 0,012·livello) · (1 + 0,02·max(0, livello-5)) · scelta(pace 0,9; spada 1,1) · (1,1 se invasione persa)
```

`M` misurato: livello 1 → 1,012 prima del giuramento e **1,093 dopo**; livello 5 → 1,1448; livello 6 → 1,1809; livello 10 → 1,3306 [V].

| Voce | `k` | Base | Dove |
|---|---|---|---|
| Pozione | `pot` | 25 | Ugo, Mira |
| 5 pozioni | `pot5` | 110 | Mira |
| Equipaggiamento a sorpresa, livello +2 | `rnd` | 60 + 20·livello | Ugo |
| Elisir di forza / di pietra: +25% attacco / difesa, 90 s | `ela` / `eld` | 120 | Mira |
| Forgia Rara (minimo Raro, livello +1, pezzo a scelta) | `fr1` | 100 + 32·livello | Borin |
| Forgia Epica (minimo Epico, livello +1) | `fr2` | 300 + 85·livello | Borin |
| Potenziamento +1…+5 | `upg` | `round((40+3·valore)·(1+0,8·potenziamenti))` | Borin |
| Piccone | `pick` | 250 | Borin |
| Stanza | `motel` | 250 | Rosalba |

Borsa più grande (Ugo e Borin): 1500, 5000, 15000 per +8, +16, +24 posti [L].
Raccolti: li compra Ulrico nella capanna, a `px('s_'+id, prezzo)`; l'Erba Lunare vale 14 [L].

**Merce del giorno** (`stockOf`, `4_render.js:658`): seme `hs("vetrina"+id+"#"+giorno+"#"+floor(livello/3)+"#"+P.st)`; rifatta quindi anche salendo
di 3 livelli o cambiando `P.st`. Ugo: 6 pezzi di livello +1 (il primo almeno Raro), nell'ordine arma, elmo, corazza, scudo, arma, elmo.
Borin: due set da 4, uno di livello +3 (minimo Raro) e uno di livello +4 (minimo Epico); nomi `SETN[giorno mod 9]` e `SETN[(giorno+3) mod 9]`.
Prezzo di un pezzo `= max(10, round(p · 2,2 · pf("st_"+id+i) · R · M · (1+min(0,6, v/800))))`,
con R per rarità (Comune, Raro, Epico, Leggendario, Arena) 1 · 1,15 · 1,45 · 1,9 · 2,4. Un pezzo comprato resta «Venduto» fino al giorno dopo.

- **Vendere** rende `it.p` intero, senza legami con il giorno [V]; bloccati e d'arena non si vendono. Ci sono «Vendi tutti i comuni» e «Vendi tutto».
- **Potenziare** alza anche `it.p`: `round(p·1,15)` ogni volta [V].
- **Locanda** (Gilda): **10 oro fissi**, vita piena, il tempo non passa [V]. **Tempio** (Lia): cura completa gratis.
- Soldi insufficienti «Oro insufficiente»; zaino pieno «Zaino pieno: libera un posto prima di comprare».

## 12. Telecamera e trasparenze

**Classica** (predefinita) [L]: `X=(x-y)·32`, `Y=(x+y)·16 - quota`. Segue l'eroe: ogni fotogramma si sposta del 12% della distanza.
Rotellina: `zoom ·(1-0,001·delta)`, fra **0,55 e 1,9**. In dialogo zoom ×1,25 (avvicinamento 4/s), centro a metà fra eroe e personaggio
e spostato di 110 px perché il pannello non copra (`8_main0_attivita.js:604`).

**3D** (tasto B, spenta all'inizio; `8zm_3d.js:296`) [L, valori iniziali V]: da dietro l'eroe, campo visivo **57°**, inclinazione **0,62 rad (35,5°)**
fra 0,1 e 1,35, direzione 45°. 1 casella = 1,6 m, 1 px di quota = 5 cm. Distanza `13/zoom`, fra 4,5 e 30 m. Mira a 1,25 m da terra e
recupera il 18% a fotogramma; oltre 9 m di salto si riposiziona di colpo. Tasto destro gira: 0,0065 rad per px, in verticale ×0,7.

**Davanti all'eroe** (solo vista classica, `4_render.js:174`) [V]: con `d=(x+y)-(Px+Py)` e `s=(x-y)-(Px-Py)`, un oggetto diventa
opaco al **35%** se `0<d<5,5` e `|s|<3,5`. Vale per muri, edifici e solo gli arredi alti `r l S s W w F K`.
Scale e arazzi: 38% se `0<d<2,6` e `|s|<1,6` (`poFade`). In 3D non c'è nessuna trasparenza.

## 13. Mappa e minimappa

**Minimappa** (`4_render.js:1730`) [L]: 130×130 px, tutta la zona, nord in alto e mai ruotata; ridisegnata un fotogramma sì e uno no.
Eroe freccia bianca, nemici `#ff4444`, boss `#ff00ff` (4 px), passaggi `#44eeff` (4 px), forzieri `#ffaa33`, abitanti `#eeee99`
o `#ffd84a` se hanno `!`/`?`, frammenti e pagine bianchi, resto `#dddddd` (3 px). **Mostra subito tutto**: non esiste nebbia da esplorare.

**Mappa (M)** (`8zb_mappa.js`, `4_render.js:1311`) [L]: in città e nei suoi interni la mappa di Aldoria e del regno; altrove quella della zona,
con un pulsante per cambiare. Zoom 0,7–14, «Dove sono» ×2,4 (×6 in città). Segni: uscite, porte, persone con missione, boss, forzieri, risorse.
Nella scheda: livello consigliato, uscite, creature. Il gioco sotto continua, orologio compreso.

## 14. Altri sistemi che toccano il mondo

- **Minaccia** (`8zzzzq_minaccia.js:51`) [V la crescita dei giorni]: parte intera di `storia + min(4, 0,25·giorni)`;
  con `P.st=1` la storia vale `min(2,3; 0,5+0,3·frammenti)`; a Facile ×0,6.
  Livello 1 dopo 2 giorni di gioco, 2 dopo 6. Agisce solo in Foresta e dungeon.
- **Creature della notte** nella Foresta da Minaccia 2 [L]: una ogni `max(16, 40-2,4·liv)+8·caso` s, al massimo `2+floor(liv/3)`,
  a 8–13 caselle dall'eroe, già in allarme.
- **Invasioni** (Porto, Campi, Quartiere Nobile) da Minaccia 3: fuori dalla fetta; se si perdono, prezzi +10% per un giorno.
- **Eventi** (`8zzzh_eventi.js`) [L]: ogni mezz'ora **vera**, per 12 minuti. Fra questi un mercante in piazza, con prezzi ×3.
- Entrano in città ma sono fuori dalla fetta: Arena, Casinò, pesca, Torre, Serraglio, Gazzetta, animali.

## 15. Contraddizioni

1. Per l'interazione la richiesta del remake dice «E/R»: nell'originale è solo **R**; E è la capriola.
2. Il codice sceglie tre falò per piano, ma può saltarne (posto mancante o passaggio tagliato): nella Tana ne ho visti sempre uno o due.
3. La Guardia di ronda dice «Facciamo il giro della piazza ogni ora», ma va a caso entro 6 caselle.
4. Il mercato apre alle 7:00 e chiude alle 19:00, ma i venditori arrivano dalle 6:49 e restano fino alle 19:17: dieci minuti a banco coperto.
5. Un set di Borin si chiama «(epico)» perché quello è il minimo: può contenere pezzi Leggendari (visto l'elmo il giorno 1).
6. Terra smossa ed eventi usano il calendario vero, tutto il resto l'orologio di gioco.
7. Dormire a letto fa passare la notte; «dormire» alla locanda no.
8. Il pannello dice che i prezzi cambiano a mezzanotte, ma cambiano anche con il livello e con la missione del Re:
   accettarla alza tutto dell'8% e rifà la vetrina.
9. In città il livello di zona è 0: forzieri e scavi usano allora il livello dell'eroe, con formule diverse fra loro.

## 16. Non capito o non provato

- Le luci della notte, i colori del cielo, la minimappa e la vista 3D sono letti: non li ho confrontati con immagini.
- Il motivo per cui l'eroe parte con una capriola quando si preme Maiusc prima di correre: è così, sembra voluto, ma nessun commento lo dice.
- Le tappe esatte del passeggio dipendono dal caso non ripetibile: si può verificare solo velocità, raggio e terreno.

## 17. Casi di prova

40 casi misurati sul gioco in esecuzione (seme 1, orologio fermo al 15 giugno 2026, Normale). Stessi casi in
`godot/uscite/regole/mondo.json`; fra parentesi lo script `godot/uscite/regole/m*.mjs` che li misura.

1. **orologio** (m5) · 8:00, passano 10 s
   → 8:10; gt 480 -> 490
2. **orologio-pannello** (m5) · zaino aperto per 1 s
   → l'orologio avanza di 1 minuto
3. **buio** (m2) · NK alle 5:00, 6:00, 7:00, 18:30, 19:18, 20:00, 21:00
   → 1; 0,5; 0; 0; 0,32; 0,6; 1
4. **arancio** (m2) · DK alle 6:12, 7:00, 12:00, 18:30, 19:18, 20:00
   → 1; 0,385; 0; 0,467; 1; 0,533
5. **abitanti-ore** (m7) · persone in città alle 8:00, 18:54, 19:36, 20:42, 2:00, 6:42, 7:24
   → 33; 33; 28; 19; 19; 17; 33
6. **grida** (m14) · eroe in piazza (35,5; 43,5) per 120 s alle 10:00; poi a (60,5; 55,5) per 30 s
   → Fornaio e Fioraia (entro 10) gridano 12 volte l'uno, ogni 7,15–13,55 s; Nora (12,65) e Tano (13,0) mai; da lontano nessuno
7. **mercato** (m11) · mercato alle 6:54, 7:00, 18:59, 19:00
   → chiuso; aperto; aperto; chiuso
8. **ugo-rientra** (m7) · Ugo (47,5; 30,5) dalle 19:09
   → parte alle 19:13 e sparisce alla porta del Tempio (50,5; 26,5) alle 19:16
9. **passeggio** (m7) · Elsa per 30 s alle 10:00
   → velocità massima 1,6 caselle/s
10. **passo** (m5) · tasto S per 1 s da (36,5; 43,5)
   → (39,258; 46,258): 3,9 caselle
11. **corsa** (m5) · Maiusc + S, dopo la capriola iniziale
   → 5,85 caselle/s; stamina -16 al secondo
12. **capriola-ferma** (m8) · capriola da fermo guardando a sud (35,5; 43,5)
   → (35,5; 42,24); stamina 101 -> 89
13. **muro** (m5) · sala del trono, tasto A contro il muro ovest
   → x si ferma a 1,259 (mai sotto 1,24) e si scivola in y
14. **raggio** (m5) · R vicino a Marcus a 1,60, 1,69, 1,70, 1,75
   → sì; sì; no; no
15. **precedenza** (m13) · personaggio a 1,4 e forziere a 1,2; poi personaggio a 1,2 e forziere a 1,4
   → forziere; personaggio: vince sempre il più vicino
16. **clic-parla** (m10) · clic su Remo da (35,5; 43,5)
   → il dialogo si apre dopo 2,45 s, a 1,219 caselle
17. **arrivi** (m3) · città -> castello; castello -> città; città -> Foresta; Foresta -> tana@1
   → (6,5; 14,5); (7,5; 12,5); (31,5; 61,5); (5,5; 36,5)
18. **tana-chiusa** (m5) · R sulla Tana con P.st = 0
   → resta nella Foresta, messaggio «Un'ombra ti sbarra la strada…»
19. **tana-aperta** (m5) · capitolo 1 finito, R, «Entra senza maledizioni»
   → prima il pannello mal43, poi tana@1 in (5,5; 36,5)
20. **cancello** (m7) · eroe a 5 caselle dal cancello nord per 1 s, poi a 3,5 per 1 s (dt 0,05)
   → apertura 0; 0,922
21. **livelli** (m6) · livello eroe 1, 5, 6, 10, 20: Foresta / Tana 1 / Tana 2
   → 3/4/5; 4/5/5; 5/5/6; 7/8/8; 13/14/14
22. **ciclo** (m11) · Tana dopo una vittoria, eroe a livello 1
   → piano 1 livello 7, piano 2 livello 8; lati 48 e 52
23. **leve** (m6) · L1, dopo 18,1 s L2; poi subito L1
   → ancora chiusa; aperta; al rientro resta aperta. 3 guardiani per leva
24. **falo** (m9) · vita 10/100, per 1 s a 1,50, 1,85, 1,95, 2,20 dal falò
   → +3; +3; 0; 0
25. **falo-ingresso** (m10) · falò di tana@1 dalla Foresta e da tana@2
   → (41,31) e (5,39); solo (41,15)
26. **forziere** (m6) · 300 forzieri normali e 300 ricchi in tana@1, livello 4
   → oro 50–150, 1–2 oggetti; oro 150–450, 3 oggetti mai Comuni (su 900: 792 Rari, 88 Epici, 20 Leggendari)
27. **trasparenza** (m13) · muro con (d; s) = (0; 0), (0,1; 0), (5,4; 0), (5,5; 0), (3; 3,4), (3; 3,5)
   → pieno; 35%; 35%; pieno; 35%; pieno
28. **scavo** (m11) · terra smossa con r = 0,364
   → dopo 0,65 s: +1 pozione, il punto sparisce
29. **notte-xp** (m9) · goblin della Foresta ucciso alle 12:00 e alle 23:00
   → 19; 23 esperienza
30. **letto** (m6) · letto alle 8:00; alle 19:42 (NK 0,48); giorno 2 alle 20:00
   → rifiutato; rifiutato; giorno 3 ore 7:00, vita piena
31. **casa-notte** (m9) · parlare con Rosa alle 23:00; con Borin alle 23:00
   → «Zzz... dorme profondamente…»; dialogo e negozio normali
32. **prezzi-giorno-1** (m2) · livello 1, P.st 0, giorno 1: pot, pot5, rnd, ela, eld, fr1, fr2, pick, motel
   → 31, 65, 106, 108, 74, 105, 345, 243, 278
33. **prezzo-pozione** (m2) · stesso eroe, pozione nei giorni 1…8
   → 31, 33, 24, 34, 13, 25, 26, 22
34. **prezzo-giuramento** (m2, m10) · pozione e motel il giorno 1 con P.st 0 e 1
   → 31 -> 33; 278 -> 301
35. **merce-ugo** (m7) · giorno 1, livello 1, P.st 0: prezzi in vetrina
   → 179, 68, 56, 71, 145, 56
36. **merce-borin** (m7) · stesso giorno, set del Grifone e dell'Aquila
   → 246, 172, 168, 176; 484, 637, 438, 355
37. **potenziamento** (m6) · arma con valore 5 e p 100, giorno 1, P.st 1: cinque volte
   → costa 77, 145, 211, 289, 357; p finale 201; valore 5 -> 8
38. **locanda** (m6) · 100 oro, vita 1, «Riposa»
   → 90 oro, vita piena, orologio fermo
39. **morte** (m6) · 1000 oro a Normale, morte nella Foresta
   → Aldoria (35,5; 43,5), 850 oro, vita piena
40. **forziere-casa** (m13) · forziere di Casa di Rosa, si rientra dopo 590 s e dopo 610 s veri
   → non c'è; è tornato
