# Nemici, boss e bottino

Regole dell'originale (cartella `src/`) per la fetta verticale: Storia, da soli, Foresta di Elmwood, Tana dei Goblin fino a Re Goblin Grugnak.

- **[V]** verificato sul gioco in esecuzione · **[L]** letto nel codice e non provato · **[?]** non capito.
- `file:riga` è l'ultima definizione valida. I file `8z…` stanno in `src/combattimento/` se non è scritto altro.
- Unità: caselle, secondi, caselle al secondo. `rnd` = numero a caso 0–1; `ri(a,b)` = intero a caso da a a b compresi. `arr` = arrotonda all'intero
  più vicino (0,5 va in su). `hs`, `sd` (sorte ripetibile): vedi `mondo.md`.
- Attacco, armi e capriola dell'eroe stanno nel documento del combattimento: qui solo quello che cambia il nemico.
- Le tabelle complete sono in `godot/data/tables/` (`nemici.json`, `combattimento.json`, `dungeon.json`, `oggetti.json`).

## 1. Dai dati ai numeri

### 1.1 Valori di base [V]

`2_data.js:37-51` in `src/base/`; sciamano e cavalcalupi in `src/base/4_render.js:602-603`.

| codice | nome | vita | att | xp | vel | portata | ricarica | vista | elemento | ruolo (§4) |
|---|---|---|---|---|---|---|---|---|---|---|
| `slime` | Slime | 22 | 4 | 6 | 1,4 | 1,1 | 1,3 | 6 | acqua | semplice |
| `lupo` | Lupo | 28 | 6 | 8 | 2,8 | 1,1 | 1 | 8 | vento | agile |
| `goblin` | Goblin | 35 | 8 | 10 | 2 | 1,1 | 1,1 | 7 | terra | guardia |
| `arciere` | Goblin Arciere | 30 | 9 | 11 | 1,8 | 4,5 tira | 1,8 | 8 | terra | tiratore |
| `ratto` | Ratto Gigante | 18 | 5 | 5 | 3,2 | 1 | 0,8 | 7 | terra | agile |
| `sciamano_goblin` | Sciamano Goblin | 40 | 12 | 16 | 1,6 | 5 tira | 2,2 | 8 | fuoco | tiratore |
| `cavalcalupi` | Cavalcalupi | 60 | 13 | 18 | 3 | 1,2 | 1 | 9 | terra | agile |
| `troll` | Troll della Foresta (boss) | 300 | 16 | 120 | 1,6 | 1,8 | 1,5 | 9 | terra | nessuno |
| `re_goblin` | Re Goblin Grugnak (boss) | 380 | 15 | 180 | 1,8 | 1,8 | 1,3 | 10 | terra | nessuno |

L'elemento viene dal nome, poi dal colore del proiettile, poi dalla zona (`8zzzzb_elementi.js:29-34`).

### 1.2 Dove si incontrano

| zona | lato | nemici | tipi (stessa probabilità) | boss | livello di partenza |
|---|---|---|---|---|---|
| Foresta `forest` | 64 | 46 | slime, lupo, goblin | Troll | 1 |
| Tana piano 1 `tana@1` | 48 | 22 | goblin, arciere, ratto, sciamano, cavalcalupi | nessuno | 2 |
| Tana piano 2 `tana@2` | 52 | 26 | gli stessi | Re Goblin | 3 |

[V] Dungeon: lato `44+4*piano`, nemici `18+4*piano+min(6,corsa)`, livello di partenza `2+3*corsa+(piano-1)` (`base/3_world.js:5-6`). **corsa** =
quante volte quel dungeon è già stato finito (`P.runs.tana`), 0 la prima.

### 1.3 Livello della zona [V]

`8zzzzk_bilancio.js:29-32`. L = livello dell'eroe quando si entra:

```
b = livello di partenza + 2
livello = L > b ? arr(b + (L-b)*0.6) : b
```

| eroe | 1–3 | 5 | 6 | 8 | 10 | 15 | 20 |
|---|---|---|---|---|---|---|---|
| Foresta | 3 | 4 | 5 | 6 | 7 | 10 | 13 |
| Tana 1 | 4 | 5 | 5 | 6 | 8 | 11 | 14 |
| Tana 2 | 5 | 5 | 6 | 7 | 8 | 11 | 14 |

Il livello si decide all'ingresso: salire di livello dentro la zona non cambia i nemici già nati [L]. Nei dungeon, dopo 3,2 s, cartello «Nemici di
livello X» con «Livello consigliato» = livello di partenza + 3 (`8zzzzk:36`) [L].

### 1.4 Vita, attacco, esperienza di un nemico che nasce [V]

In quest'ordine (`base/3_world.js:13`, `base/8_main.js:1064-1065`, `storia/8v_sfida.js:15`). `lv` = livello della zona, `st` = tappa della storia (0
prima del Giuramento, **1 dopo**: è il caso normale della fetta).

```
vita = arr( base * (1+0.15*lv) * (1 + 0.07*st + (boss ? 0.06*st : 0)) * D.vita )
vita = arr( vita * q(H) * (boss ? 1.15 : 1) )
att  = base * (1+0.10*lv) * D.danno * (1 + 0.05*st + (boss ? 0.04*st : 0)) * q(H)      non si arrotonda
xp   = base * (1+0.30*lv)                                                             non si arrotonda
vista = base * (dungeon ? 1.15 : 1.08)
q(H) = dungeon ? H : 1 + (H-1)*0.75
```

| difficoltà | D.vita | D.danno | D.bottino | D.xp | H | oro perso morendo |
|---|---|---|---|---|---|---|
| Facile | 0,7 | 0,6 | 1,4 | 1,25 | 1,1 | 0 |
| Normale | 1 | 1 | 1 | 1 | 1,2 | 15% |
| Difficile | 1,5 | 1,4 | 0,9 | 1,2 | 1,3 | 25% |
| Incubo | 2,2 | 2 | 0,8 | 1,5 | 1,3 | la partita finisce e si cancella [L] |

Tabella `DFS` in `base/2_data.js:77`, `H` in `storia/8v_sfida.js:6`, morte in `base/5_game.js:48-50`. Velocità, portata e ricarica non dipendono da
livello e difficoltà.

**Numeri veri dopo il Giuramento** (st 1, eroe di livello basso, Minaccia 0), vita / attacco [V]:

| | Facile | Normale | Difficile | Incubo | xp |
|---|---|---|---|---|---|
| **Foresta, livello 3** | | | | | |
| Slime | 26 / 3,5 | 39 / 6,3 | 62 / 9,4 | 92 / 13,4 | 11,4 |
| Lupo | 32 / 5,3 | 49 / 9,4 | 80 / 14,0 | 118 / 20,1 | 15,2 |
| Goblin | 41 / 7,0 | 62 / 12,6 | 99 / 18,7 | 146 / 26,8 | 19 |
| Troll | 425 / 14,6 | 651 / 26,1 | 1038 / 38,9 | 1523 / 55,5 | 228 |
| **Tana piano 1, livello 4** | | | | | |
| Goblin | 46 / 7,8 | 72 / 14,1 | 117 / 21,4 | 172 / 30,6 | 22 |
| Arciere | 40 / 8,7 | 61 / 15,9 | 100 / 24,1 | 147 / 34,4 | 24,2 |
| Ratto | 24 / 4,9 | 37 / 8,8 | 60 / 13,4 | 88 / 19,1 | 11 |
| Sciamano | 53 / 11,6 | 82 / 21,2 | 134 / 32,1 | 196 / 45,9 | 35,2 |
| Cavalcalupi | 79 / 12,6 | 124 / 22,9 | 200 / 34,8 | 294 / 49,7 | 39,6 |
| **Tana piano 2, livello 5** | | | | | |
| Goblin | 51 / 8,3 | 79 / 15,1 | 127 / 22,9 | 187 / 32,8 | 25 |
| Arciere | 43 / 9,4 | 67 / 17,0 | 109 / 25,8 | 161 / 36,9 | 27,5 |
| Ratto | 26 / 5,2 | 41 / 9,5 | 66 / 14,3 | 96 / 20,5 | 12,5 |
| Sciamano | 57 / 12,5 | 90 / 22,7 | 146 / 34,4 | 215 / 49,1 | 40 |
| Cavalcalupi | 87 / 13,5 | 134 / 24,6 | 220 / 37,3 | 321 / 53,2 | 45 |
| Re Goblin | 665 / 16,2 | 1036 / 29,4 | 1685 / 44,6 | 2471 / 63,8 | 450 |

### 1.5 Campioni [V]

Un nemico normale nasce Campione se `(hs(zona+'|'+corsa+'|'+numero+'|'+tipo) % 1000)/1000 < p`. Mai i boss, mai i goblin chiamati con Evoca o con la
furia; quelli chiamati in fase 3 e i guardiani delle leve sì. `numero` è l'ordine di nascita nella zona, da 0 (il boss, che nasce per primo, prende
lo 0).

```
p = Foresta 0.04 ; dungeon min(0.2, 0.08 + 0.025*corsa + (piano del boss ? 0.02 : 0))
p = min(0.32, p + min(0.12, max(0, L-5)*0.004))          L = livello dell'eroe
p = min(0.30, p + (dungeon ? 0.003 : 0.002)*Minaccia)     solo se p > 0 e Minaccia > 0
```

`8v_sfida.js:12,17`, `8zzzzk:35`, `8zzzzq_minaccia.js:95`. Un Campione ha: vita `arr(×1,9)`, attacco ×1,3, velocità ×1,1, ricarica ×0,92, xp ×2,5,
modello ×1,14, nome «Campione · …», alone dorato, scritta «★ Campione» (`8v_sfida.js:13`).

Nei dungeon, finita la generazione, se ne tengono al massimo `2 + floor(L/10)`, +1 sul piano del boss; gli altri tornano normali (`8zzzzk:17-19`) [V,
corse 0–3]. Tolti così, restano però ingranditi [L]. Nella Foresta non c'è tetto: in media 0,7 per ingresso.

### 1.6 Chimere dei dungeon [V]

`8zzzzc_chimere.js:111-112`. `h = hs('ch55|'+zona+'|'+corsa+'|'+x+'|'+y+'|'+tipo)`; se `h%100 < 7`: vita `arr(×1,3)`, xp `arr(×1,5)`, attacco uguale,
aspetto misto e nome «Chimera <nome>-<prima parola dell'altro>». Mai i boss; una chimera non è mai Campione. Alla prima corsa della Tana non ce ne
sono.

## 2. Come si comporta un nemico

Giro principale `base/5_game.js:163-171`, movimento `base/8_main0_attivita.js:600`.

### 2.1 Stati

| stato | quando | che cosa fa |
|---|---|---|
| **fermo** | all'inizio | immobile. Non pattuglia, non torna mai a casa [V] |
| **in allarme** | distanza < vista, oppure è stato colpito, oppure lo chiama un compagno | insegue |
| **colpisce** | distanza ≤ portata × 0,9 e ricarica finita | §2.3 (mischia) o §2.4 (tiro) |
| **perde** | distanza ≥ vista × 2,5 | si ferma dov'è; riparte se l'eroe rientra nella vista [V] |

- La vista è solo una distanza: **vedono attraverso i muri** [V]. Non girano intorno all'eroe e possono stare uno sull'altro [L].
- **Branco** (`8v_sfida.js:20-21`) [V]: la prima volta che un nemico va in allarme, chiama quelli fermi entro 4,5 caselle (dungeon) o 3,2 (Foresta).
  I chiamati non ne chiamano altri.
- La ricarica nasce **piena** (lo dicono i tempi del caso 23: arciere 1,8 s + volo, sciamano 2,2 s + volo) e scende sempre, anche da fermi: chi arriva
  da lontano colpisce appena è a portata.

### 2.2 Movimento [L dove non segnato]

Va dritto verso l'eroe alla sua velocità [V], provando prima un asse e poi l'altro contro i muri. Se per più di 0,3 s fa meno del 55% del passo,
cerca una strada: al massimo 24 caselle, vale 9 s, una ricerca ogni 0,8 s, si lascia quando l'eroe è a meno di 1,2. L'eroe corre a 3,9: è più veloce
di tutti.

### 2.3 Colpo da vicino, con avviso rosso [V]

`8zzzzzr_reattivo.js:90-101` (combattimento d'azione, quello normale):

1. Ricarica azzerata al suo valore pieno. Compaiono «!» e un cerchio rosso che si riempie. Dura **0,5 s, i boss 0,42 s**, uguale per tutti i tipi.
2. Il nemico resta inchiodato dov'è. Se viene stordito il colpo si annulla («Interrotto»); la ricarica resta spesa.
3. Alla fine, se l'eroe è entro `portata × 1,05 + 0,3` prende il danno; se no il colpo va a vuoto.

| | slime, lupo, goblin | ratto | cavalcalupi | boss |
|---|---|---|---|---|
| parte a | 0,99 | 0,90 | 1,08 | 1,62 |
| arriva fino a | 1,455 | 1,35 | 1,56 | 2,19 |

Il tempo fra due colpi è la ricarica del tipo (l'avviso è compreso): ratto 0,8 s, slime 1,3 s, Troll 1,5 s.

**Schivata perfetta** (riga 98): capriola cominciata da **meno di 0,3 s** quando il colpo arriva, da entro portata utile + 0,2, ed eroe intoccabile o
già fuori. Dà 1,6 s in cui il prossimo colpo fa ×2 («Contrattacco!») e rallenta il gioco a 0,3 per 0,5 s [L]. Con una finestra aperta (zaino, mappa)
**il gioco non si ferma**: i nemici si muovono e tirano, ma i colpi da vicino in preparazione si annullano [L] (`base/8_main2_avvio.js:68`,
`8zzzzzr:94`).

**Danno all'eroe** (`base/5_game.js:23`) [V]: `max(1, arr(att × (0,8+0,4*rnd) × 100/(100 + 2*difesa)))`. Con l'eroe intoccabile: «Schivata!», danno
0.

### 2.4 Tiro (arciere, sciamano) [V]

Nessun avviso. Un proiettile verso dove sta l'eroe adesso: velocità 7, vita 1,6 s (circa 11 caselle), si ferma sui muri, colpisce entro 0,45, danno =
attacco. Si ferma e tira da portata × 0,9 (arciere 4,05; sciamano 4,5) (`base/5_game.js:74,172`).

### 2.5 Quando viene colpito

- **Parata** (`base/4_render.js:1147`) [V]: 18% (boss 12%), non più di una ogni 1,6 s: il colpo fa solo il 20%. Vale per i colpi diretti, non per
  bruciature e simili.
- **Stordito** `cbs`: fermo, non attacca, colpo in preparazione annullato. Il terzo colpo della catena stordisce 0,32 s, mai i boss (`8zzzzzr:43`).
  Gli stordimenti delle armi sui boss durano ×0,35 (`8zu_combattimento.js:55`) [L].
- **Rallentato** `cbl`: si muove al 45%. **Corazza spezzata** `cbv`: prende ×1,3. **Sanguina** `cbb`: 12% del colpo ogni 0,5 s [L].
- **Spinta**: scivola in 0,17 s; i boss non si spostano [L].
- **Elemento dell'arma**: ×1,3 contro il debole, ×0,7 contro lo stesso, ×0,85 contro chi lo batte (`8zzzzb:36`) [L].

**Non esiste una barra dell'equilibrio.** `bar86`, `bmx86`, `brf86` sono lo **scudo dei Campioni** (§4.3); `th86` è il livello di Minaccia.

## 3. Boss

### 3.1 Regole comuni

Entrano in scena quando ti vedono: cartello, telecamera, gioco a 0,4 per 1,2 s (`base/77_scene.js:78`) [L]. Poi **cinque sistemi insieme**, ognuno
col suo orologio:

| sistema | regola | dove |
|---|---|---|
| colpo normale | come §2.3, avviso 0,42 s | |
| **Schianto** | cerchio attorno a sé, raggio 2,6, scoppia dopo 1,1 s, att × 1,5; vedi sotto | `5_game.js:169` [V] |
| **mosse** | lista in ordine, vedi sotto | `4_render.js:860-878` [V] |
| **fasi** | 1 sopra il 66% di vita, 2 sopra il 33%, 3 sotto | `8zzu_boss.js:6,9-15` [V] |
| **nucleo** | punto debole, vedi sotto | `8zzu_boss.js:17-25` [V] |

**Schianto**: parte se l'eroe è entro 5 caselle, ogni 7 s (5 da infuriato); il primo non prima di 4 s dalla nascita.

**Soglie della vita**, nell'ordine in cui scattano (una volta sola ciascuna):

| vita | che cosa cambia |
|---|---|
| ≤ 66% | fase 2: immune 1,4 s, prossima mossa fra almeno 1,6 s, nucleo chiuso, lista mosse più lunga |
| < 50% | **si infuria**: velocità ×1,3, ricarica ×0,7; Grugnak chiama 3 goblin attorno a sé, già in allarme |
| ≤ 33% | fase 3: come sopra; Grugnak chiama altri 2 goblin se i nemici del piano sono meno di 16 |
| ≤ 25% | **ultima furia**: velocità ×1,12, ricarica ×0,85, prossima mossa entro 1,2 s (`8v_sfida.js:22`) |

**Tempo fra una mossa e l'altra** (contato da quando la mossa parte) [V]: `(5,4 · 3,8 infuriato · 3,1 ultima furia) + 1,1*rnd`, poi ×1 / ×0,85 /
×0,68 nelle fasi 1/2/3. La prima dopo 4 s di allarme. Se l'eroe è oltre 14 caselle l'orologio si ferma [L].

**Mosse** (danni in multipli dell'attacco):

| mossa | che cosa fa [V] |
|---|---|
| Carica | scatta verso l'eroe a 10 caselle/s per `min(0,7, distanza/10 + 0,15)` s. Tocca entro 1,3, una volta, ×1,4. Nessun cerchio di avviso |
| Terremoto | 3 cerchi in fila dal boss all'eroe, raggio 2, a 1 / 1,25 / 1,5 s, ×1,3 |
| Pioggia | 5 cerchi (8 da infuriato) raggio 1,3 a caso entro 3 caselle dall'eroe, fra 1 e 1,8 s, più uno sull'eroe a 1,2 s; ×1 |
| Esplosione | 12 proiettili a raggiera (16 da infuriato), velocità 6, vita 2 s, ×0,8 |
| Evoca | 3 goblin a circa 1,8 caselle, già in allarme; con più di 18 nemici sul piano la mossa va persa [L] |

I cerchi che si sovrappongono fanno danno ognuno per conto suo.

**Ordine**: la lista gira, ma **si parte dalla seconda voce**.

| | fase 1 | in fase 2 si aggiungono | in fase 3 invece |
|---|---|---|---|
| Troll | Carica, Terremoto | Pioggia, Carica | Esplosione, Carica, Pioggia |
| Re Goblin | Evoca, Carica | Pioggia, Carica | Esplosione, Carica, Pioggia |

Il contatore non si azzera al cambio di fase: la voce è `contatore % lunghezza della lista di adesso`.

**Carica annullata** [V]: se la Carica parte mentre il boss prepara un colpo da vicino, resta inchiodato finché il colpo non arriva e lo scatto si
perde in tutto o in parte. Succede spesso, perché vicino all'eroe il boss è quasi sempre in preparazione.

**Nucleo** [V]: si apre 4 s dopo l'allarme per 3 s, poi ogni `11 + 2*rnd` s da apertura ad apertura. Colpi ×2; al quarto il boss è **stordito 3 s**:
fermo, senza attacchi, colpi ×1,5. I cerchi già a terra esplodono lo stesso. Durante l'immunità non si apre.

### 3.2 Troll della Foresta

Sta in (30,9), sotto la Grande Quercia della Foresta. È il bersaglio della missione `c3`. Non si arrende e **rinasce a ogni ingresso nella Foresta**
[V]. Lascia la Clava del Troll (arma leggendaria, critico +4%) e un oggetto epico o meglio.

### 3.3 Re Goblin Grugnak

Sta al centro della stanza più lontana dall'ingresso del secondo piano (nella prima corsa in 44,6; si arriva in 8,19). La stanza ha un anello di 8
colonne e un arco [L]. Nessuna porta si chiude: si può uscire, e a circa 29 caselle smette di inseguire [L]. Tutti i goblin vivi del piano restano
dove sono.

**Alla vita zero si arrende** (`storia/8zzzq_scelte.js:32-52`) [V]:

1. Resta a 1 di vita, immobile e innocuo. Dopo 0,5 s finestra «si arrende»: **Risparmialo** (karma +1, diventa un alleato in città) o **Finiscilo**
   (karma −1).
2. Dopo la scelta muore davvero. Il bottino è lo stesso: xp, oro ×6, Mannaia di Grugnak (critico +6%), un oggetto epico o meglio, essenze.
3. `dungeonClear` (`base/5_game.js:36-46`): accanto a lui un **baule ricco** e il **Frammento della Corona** (solo se non lo si ha già); portale
   d'uscita per la Foresta ad almeno 3 caselle da boss ed eroe; corsa +1; partita salvata; dopo 2,9 s il messaggio «si rigenererà, più forte».
4. I goblin rimasti restano vivi. Dalla volta dopo il dungeon ha **3 livelli in più** di partenza, mappa e nemici nuovi.

## 4. Minaccia del Regno

`8zzzzq_minaccia.js`. Vale nei dungeon e nelle zone aperte, non in città e negli interni.

### 4.1 Livello [V]

```
storia = st 0 -> 0 ; st 1 -> min(2.3, 0.5 + 0.3*frammenti) ; st 2 -> 2.5 ; st 3 -> 3 ; st 4 -> 3.5 ; st 5+ -> 4
valore = storia + min(4, 0.25*giorni giocati) ; a Facile *0.6 ; tra 0 e 10 ; il livello è la parte intera
```

Un giorno è 24 minuti veri e si conta dall'inizio della partita. **Dopo il Giuramento è 0 finché non si sono giocati 2 giorni (48 minuti), poi 1**;
con il primo frammento bastano 0,8 giorni. Restando a lungo sale ancora (2 a 6 giorni, 4 a 14 giorni). I livelli 5–10 servono dopo: sono riassunti in
§4.4.

A ogni nascita, dopo tutto il resto (riga 93) [V]: vita `arr(×(1+0,02*M))`; non boss: attacco ×(1+0,015*M), e da M 4 ricarica ×max(0,88,
1−0,02*(M−3)).

### 4.2 Mosse per ruolo

Il ruolo (riga 87) [V]: tira → tiratore; vita base ≥ 110 e velocità ≤ 1,7 → pesante; velocità ≥ 2,4 → agile; corpo umano e vita base ≥ 30 → guardia.

| da M | ruolo | mossa [V] |
|---|---|---|
| 1 | guardia (goblin) | In guardia |
| 1 | tiratore | Indietreggia |
| 2 | agile | Schiva di lato |
| 3 | agile, guardia, semplice | Carica |
| 3 | boss, dalla fase 2 | Croce |

- **In guardia**: entro 3,2 caselle, prova ogni `max(3,2, 6,5−0,3M) + 2*rnd` s e riesce il 65%; al massimo 2 nemici insieme. Dura 1,7 s: si muove al
  35% e non attacca. Il primo colpo diretto fa ×0,2; il secondo rompe la guardia: ×1,25, fermo 1,3 s e corazza spezzata per 2,5 s (che dà già ×1,3 a
  quel colpo).
- **Indietreggia**: se l'eroe è entro 2,3 si allontana per 0,9 s a velocità ×0,95 senza tirare, poi 2,6 s di pausa.
- **Schiva di lato**: 12% dei colpi diretti (+2% per ogni M oltre 2, massimo 24%) entro 3,2 caselle, una volta ogni 4 s; si sposta di circa 1
  casella.
- **Carica**: fra 2,6 e 6,2 caselle, prova ogni `max(4,5, 9,5−0,45M) + 2*rnd` s e riesce il 55%. Fermo 0,7 s, poi scatto a 9 caselle/s lungo
  `min(distanza+1,2, 6,6)`. Il danno viene dai cerchi: raggio 0,62, uno ogni 0,7 caselle, att × 1,05, tutti insieme dopo `0,7 + lunghezza/9*0,6` s.
  Chi sta fermo ne prende **due**.
- **Croce**: 4 file di cerchi lunghe 7, raggio 0,62, dopo 1,05 s, att × 1,1. La prima dopo 3 s, poi ogni `max(5, 9−0,35M) + 2*rnd` s.

### 4.3 Poteri dei Campioni (da M 1) [V]

Assegnati a fine caricamento solo ai Campioni già nella zona (riga 98): uno da M 1, due da M 5, tre da M 9. Scelta fissa: si mescola la lista [scudo,
veloce, vampiro, esplosivo, evocatore] con `sd(hs('af86|'+zona+'|'+numero+'|'+tipo))`. In cambio vita ×0,88 e attacco ×0,94 (con due o più: ×0,8 e
×0,88).

| potere | effetto |
|---|---|
| Scudo | `bar86 = bmx86 = arr(vita*0,2)`: assorbe prima della vita. Rotto, torna pieno **una volta sola** dopo 7 s dall'ultimo colpo (`brf86`) |
| Veloce | velocità ×1,25, ricarica ×0,82 |
| Vampiro | entro 1,9 caselle, ogni 1,2 s, morde per att × 0,25 e si cura dell'80% del danno fatto |
| Esplosivo | morendo lascia un cerchio raggio 2,2 che scoppia dopo 1,1 s, att × 1,8 |
| Evocatore | sotto metà vita chiama 2 nemici della zona (se sono meno di 18) |

Con M 1, prima corsa: piano 1 Ratto vampiro e Arciere evocatore; piano 2 Sciamano vampiro, Ratto vampiro, Cavalcalupi evocatore [V].

### 4.4 Oltre la fetta [L]

M 5 tiro a ventaglio (45%, due colpi in più a ±0,26 rad, metà danno) e Anello dei boss in fase 3; M 6 guardia da tre colpi; M 7 furia del branco
(alla morte di uno, quelli entro 3,5: velocità e attacco ×1,15 per 5 s); M 8 ultimo respiro dei boss al 12%.

## 5. Generazione e ricomparsa

### 5.1 Foresta [V]

`storia/8zd_biomi.js:58-79`. La mappa è sempre la stessa; **nemici e quattro bauli si rimescolano a ogni ingresso**.

- Si arriva in (31,61); Troll in (30,9); ingresso della Tana in (54,52); capanna in (46,40).
- 46 nemici su caselle a caso: più di 11 passi dall'arrivo, più di 5 caselle dal Troll, almeno 1,5 da ogni altra cosa. Tipo a caso.
- 4 bauli fissi: (49,41), (58,22) normali; (11,46), (32,5) **ricchi**; più 4 normali in posti a caso.
- Finché si resta non ricompare niente; uscendo e rientrando torna tutto, Troll e bauli compresi. Gli oggetti a terra si perdono.
- La Tana è chiusa finché non finisce il primo capitolo dell'Atto I (`storia/8zzzzzu_atto1.js:49,93`) [L].

### 5.2 Tana [V]

`8zzzze_dungeon.js:40-75` (generatore), già rifatto in Godot. Sorte fissa `sd(hs('solo'+zona+'#'+corsa))`: **stessa mappa, stessi nemici, stessi
bauli a ogni ingresso e per ogni giocatore**, finché non si batte il boss.

- Nemici: caselle libere a più di 6 passi dal **centro** della prima stanza e fuori dal quadrato 5×5 attorno al boss (o alla scala). Tipo a caso.
- Bauli normali: `3 + piano` (4 e 5), più una pagina di diario.
- Rientrando ricompaiono tutti i nemici e tutti i bauli: 22 → 5 uccisi → 22.
- Prima corsa, piano 1: 6 sciamani, 5 goblin, 4 arcieri, 4 cavalcalupi, 3 ratti (Campioni: un Ratto, un Arciere). Piano 2: 10 ratti, 9 sciamani, 4
  cavalcalupi, 2 goblin, 1 arciere (Campioni: Sciamano, Ratto, Cavalcalupi).

**Leve del piano 1** (`8zzv_leve.js`) [V]: la scala è chiusa da una grata. Due leve, in (17,25) e (33,16) nella prima corsa, da avere giù insieme:
ognuna resta giù 18 s. Ogni leva fa uscire 3 guardiani già in allarme (goblin, arciere, ratto), se i nemici sono meno di 40. Aperta, resta aperta per
la sessione [L].

**Falò** (`base/4_render.js:880-893`): fino a 3 per piano. Entro 1,9 caselle curano il 3% della vita massima al secondo [V], ma non con un nemico in
allarme entro 7 [L].

**Maledizioni** (`8zzw_maledizioni.js`): entrando al piano 1 dalla Foresta si apre una finestra per sceglierne quante si vuole (si può rifiutare).

| | effetto | premio |
|---|---|---|
| veloci | velocità ×1,3, ricarica ×0,85 [V] | +0,2 |
| furia | attacco ×1,3 [V] | +0,3 |
| orda | numero di nemici ×1,5 (22 → 33) [V] | +0,25 |
| gola secca | niente pozioni [L] | +0,35 |
| fragile | vita massima dell'eroe ×0,7 [L] | +0,3 |

Con somma `b`: oro (anche dei bauli) ed xp ×(1+b); ogni nemico lascia un oggetto in più con probabilità 0,35*b; con b ≥ 0,6 anche uno dal boss [L].
Finiscono uscendo dal dungeon.

## 6. Bottino

### 6.1 Da un nemico (`base/5_game.js:24-30`) [V]

| | quanto |
|---|---|
| esperienza | `arr(xp × D.xp × 1,2 se è notte all'aperto)` |
| oro | `arr(ri(2, 6+3*lv) × (boss ? 6 : 1) × (1 + 0,25*corsa))`, subito in tasca |
| oggetto | nemico: probabilità `0,4 × D.bottino` (Facile 56%, Normale 40%, Difficile 36%, Incubo 32%) di un `oggetto(lv+1)`; cade a terra |
| oggetto, boss | sempre due: l'unico del boss e `oggetto(lv+1, almeno epico)` |
| pozione | 8% per tutti, subito in tasca |
| essenze | dell'elemento del mostro: 28% di averne 1; Campione 60%; boss da 4 a 7 (`8zzzzb:77-78`) |
| Campione, in più | `arr(ri(10, 20+4*lv))` d'oro e `oggetto(lv+1, almeno raro)` sicuro (`8v_sfida.js:29-31`) |

Per salire dal livello L servono `arr(20 + 11,5*L²)` xp (`base/5_game.js:7`): 32, 66, 124, 204…; ogni livello riempie la vita. Il diario delle
scoperte dà altro oro ed xp ogni 10 cose nuove (`8zzzi`) [L]: può sommarsi alla prima uccisione di una specie.

### 6.2 Bauli (`base/5_game.js:110-111`) [V]

| | oggetti | oro |
|---|---|---|
| normale | 1 o 2 `oggetto(lv+1)` | `arr(ri(10,30) × (1+lv))`: Foresta 40–120, Tana 50–150 e 60–180 |
| ricco | 3 `oggetto(lv+1, almeno raro)` | il triplo |

### 6.3 Come nasce un oggetto: `oggetto(lv, almeno, tipo)`

`base/2_data.js:17-22`, poi `78b_armeria.js:76`, `8zzzzb:74`, `8zzzzc:55` [V]. Nell'ordine:

1. **Tipo**: arma, elmo, corazza, scudo; 25% ciascuno.
2. **Rarità**, con tre tiri separati: `rnd<0,03` leggendario; se no `rnd<0,12` epico; se no `rnd<0,35` raro; se no comune. Poi non meno di `almeno`.
3. **Valore** `arr(B × M × (0,85 + 0,3*rnd))`. B: arma `5+2*lv`, corazza `4+1,4*lv`, elmo e scudo `2,5+1,4*lv`.
4. **Nome** a caso da `SL` (`oggetti.json`) più il finale della rarità. I pezzi delle fazioni e quelli draconici non lo prendono.
5. **Prezzo** `valore × 5`.
6. **Extra** (solo da epico in su, 60%): arma critico `ri(2, 4+2*rar)`%; gli altri vita `arr(ri(5,12)*(rar-1) + 2*lv)`.
7. **Elemento** (solo armi): probabilità 0 / 18 / 45 / 70% per rarità; livello `1 + (leggendario ? 1 : 0) + (20% ? 1 : 0)`; prezzo `arr(p*1,2 +
   20*livello)`; simbolo nel nome.
8. **Chimera**: 9% dei pezzi da raro in su, se il nome è di un tipo classico: valore `arr(×1,08)`, prezzo `arr(×1,25)`, nome fatto di due tipi.

| rarità | numero | probabilità vera | M | finale |
|---|---|---|---|---|
| Comune | 0 | 55,5% | 1 | |
| Raro | 1 | 29,9% | 1,4 | d'Acciaio |
| Epico | 2 | 11,6% | 1,9 | delle Rune |
| Leggendario | 3 | 3% | 2,8 | del Drago |

Esempio, `oggetto(4)` (nemici della Foresta): arma comune 11–15, rara 15–21, epica 21–28, leggendaria 31–42; elmo comune 7–9. Con «almeno epico»
resta 3% di leggendario; il finale del nome segue la rarità finale.

**Unici dei boss** (`base/2_data.js:27`) [V]: valore `arr((B a lv+1) × 2,8 × 1,15)`, prezzo ×6, sempre leggendari, sempre uguali a parità di livello.
Clava del Troll a livello 3: 42. Mannaia di Grugnak a livello 5: 55, a livello 7: 68.

### 6.4 A terra e in tasca [L dove non segnato]

- Gli oggetti di nemici e bauli restano a terra finché li si raccoglie; cambiando zona spariscono [V]. Solo quelli buttati dall'eroe restano 10
  minuti.
- Un oggetto che cadrebbe in un muro va nella casella libera più vicina.
- Una pozione cura il 35% della vita massima, una ogni 2,5 s (`base/5_game.js:71`).
- Alla morte si torna ad Aldoria con la vita piena e si perde oro (§1.4) [V]; il dungeon si ritrova intero.

## 7. Notte ed eventi

- **Notte** = buio sopra 0,5: dalle 19:45 circa alle 6:00, solo all'aperto (`base/75_tempo.js:14-16`). Nemici della Foresta: **xp ×1,2**; vita e
  attacco uguali [V].
- **Creature della notte** (`8zzzzr_notti.js:13-20`) solo da **Minaccia 2**, di notte, in Foresta [V]: la prima subito, poi ogni `max(16, 40−2,4M) +
  8*rnd` s, fra 8 e 13 caselle dall'eroe, già in allarme, vista ×1,6, attacco ×1,1, nome «… della notte». Al massimo `2 + floor(M/3)` vive insieme.
- **Invasioni**: solo da Minaccia 3 e nei quartieri di Aldoria, mai in Foresta (`8zzzzr:23-52`) [L].
- **Eventi del mondo** (`sistemi/8zzzh_eventi.js`) [L]: secondo l'**ora vera del computer**, ogni mezz'ora per 12 minuti. 40% drago (una zona fra
  quattro, anche la Foresta): vita ×2,5, attacco ×1,15, xp ×3; premio oro `300+60*lv`, xp `200+40*lv`, un leggendario. 35% meteora: baule ricco, 2
  pozioni, un epico, 3 creature.
- **Terra smossa** (`8zzz_scavo.js`) [L]: 3 punti al giorno vero per zona. `rl<0,07` grotta segreta, `<0,15` leggendario, `<0,35` oggetto, `<0,55`
  1–2 pozioni, se no oro `arr((15+45*rl)*(1+0,3*lv))`.
- **Missioni** su questi nemici (`base/2_data.js:160-178`) [L]: c1 8 lupi, c2 10 goblin o arcieri, c3 il Troll, m1 6 gelatine di slime, b1 6 pellicce
  di lupo, g1 8 ratti (solo nella Tana). Le condizioni di caduta stanno nel documento della storia.

## 8. Contraddizioni

1. **«Barra dell'equilibrio»**: non c'è. `bar86` è lo scudo dei Campioni.
2. Il commento dice «un nemico su dodici» Campione; in realtà 8% e 10% nella Tana, con tetto a 2 e 3, e 4% in Foresta.
3. `c2` conta goblin e arcieri «nella Foresta o nella loro Tana», ma in Foresta gli arcieri non nascono mai.
4. Rarità: per premi e invasioni il testo dice «oggetto epico» / «oggetto raro», ma dà rispettivamente un **leggendario** (3) e un **epico** (2).
5. Il commento del nucleo dice «ogni 8–10 secondi»: da un'apertura all'altra passano 11–13 s (8–10 dalla chiusura).
6. I boss hanno tre conti diversi sulla vita (66/33, 50, 25): con un colpo grosso scattano insieme, e Grugnak chiama 5 goblin in un istante [V].
7. La missione `c3` chiede di abbattere «Il Troll di Elmwood», ma il Troll è di nuovo lì al rientro [V].
8. **Difetti da non copiare**:
   - colpire ancora Grugnak arreso dà ogni volta 4–7 essenze, all'infinito, e le essenze della resa si sommano a quelle della morte [V];
   - la Carica dei boss annullata dalla preparazione del colpo (§3.1) [V];
   - nella Tana, piano 2, prima e seconda corsa, uno sciamano è **a 1 casella dal punto di arrivo**: la distanza si misura dal centro della stanza,
     non dalla scala, che sta nell'angolo [V].

## 9. Casi di prova

Tutti misurati sul gioco in esecuzione. Gli stessi in `godot/uscite/regole/nemici.json`; gli script sono `nemici_*.mjs` nella stessa cartella.
Dove non è scritto: Normale, eroe di livello 1, Minaccia 0. Vista, colpi, mosse dei boss e Minaccia sono misurati in un'arena vuota ricavata dentro la
zona, un passo ogni 1/60 di secondo, senza scene né rallentatore; nelle prove dei boss l'eroe sta fermo a 4 caselle.
I conteggi a caso (parate, oggetti,
rarità) sono campioni: il numero da rispettare è la probabilità scritta sopra.

1. **livello-zona** — Livello della zona con eroe di livello 1.
   Atteso: forest 3; tana@1 4; tana@2 5.
2. **livello-zona-10** — Livello della zona con eroe di livello 10.
   Atteso: forest 7; tana@1 8; tana@2 8.
3. **goblin-foresta-st0** — Goblin in Foresta prima del Giuramento.
   Atteso: vita 59; attacco 11,96; xp 19; vista 7,56.
4. **goblin-foresta-st1** — Goblin in Foresta dopo il Giuramento.
   Atteso: vita 62; attacco 12,558; xp 19.
5. **slime-incubo** — Slime in Foresta, Incubo, dopo il Giuramento.
   Atteso: vita 92; attacco 13,377.
6. **arciere-tana** — Arciere al piano 1, dopo il Giuramento.
   Atteso: vita 61; attacco 15,876; xp 24,2.
7. **re-goblin** — Re Goblin dopo il Giuramento, vita/attacco per difficoltà.
   Atteso: facile 665 · 16,187; normale 1036 · 29,43; difficile 1685 · 44,636; incubo 2471 · 63,765.
8. **troll** — Troll prima e dopo il Giuramento, vita/attacco.
   Atteso: st0 575 · 23,92; st1 651 · 26,073.
9. **campione** — Goblin della Tana 1 (st 1) che diventa Campione.
   Atteso: vita 137; attacco 18,346; xp 55; velocita 2,2; ricarica 1,012.
10. **chimera** — Goblin della Tana 1 (st 1) che nasce chimera.
   Atteso: vita 94; xp 33; attacco 14,112.
11. **tana-prima-corsa** — Nemici dei due piani, corsa 0.
   Atteso: tana@1 (cavalcalupi 4; sciamano goblin 6; arciere 4; goblin 5; ratto 3); tana@2 (ratto 10; sciamano goblin 9; goblin 2; cavalcalupi 4;
   arciere 1; re goblin 1); campioni 2 · 3; chimere 0 · 0.
12. **vista-goblin** — Goblin in Foresta fermo: si allarma a 7,5 caselle, non a 7,6.
   Atteso: allarme sì · no.
13. **muro** — Goblin a 5 caselle con un muro in mezzo.
   Atteso: allarme sì.
14. **abbandono** — Goblin in Foresta in allarme: smette oltre 18,9 caselle e resta fermo.
   Atteso: allarme sì · no.
15. **branco** — Un goblin vede l'eroe; altri a 3, 3,3 e 6 caselle da lui (Foresta). Nella Tana: a 4,4 e 4,6.
   Atteso: foresta sì · sì · no · no; tana sì · sì · no.
16. **velocita** — Strada fatta in 1 s inseguendo.
   Atteso: slime 1,4; lupo 2,8; goblin 2.
17. **avviso** — Tempo fra «!» e danno; tempo fra due danni.
   Atteso: goblin 0,517 · 1,1; ratto 0,517 · 0,8; troll 0,433 · 1,517; re goblin 0,433 · 1,3.
18. **portata** — Eroe spostato alla distanza d mentre il colpo si prepara: preso / mancato.
   Atteso: goblin (preso 1,45; mancato 1,5); ratto (preso 1,3; mancato 1,35); troll (preso 2,15; mancato 2,2).
19. **schivata-perfetta** — Capriola X s prima che arrivi il colpo del goblin.
   Atteso: perfetta sì · sì · sì · sì · no · no; danno 0.
20. **interrotto** — Goblin stordito 0,3 s durante la preparazione.
   Atteso: danno 0.
21. **danno-eroe** — Attacco 20 su 4000 colpi: minimo e massimo per difesa.
   Atteso: difesa0 16 · 24; difesa10 13 · 20; difesa30 10 · 15.
22. **parata** — Colpi diretti da 100 parati, su 4000 distanziati.
   Atteso: goblin 748; re goblin 487; danno parato 20.
23. **primo-danno** — Nemico a 7 caselle, eroe fermo, Tana 1: secondi fino al primo danno.
   Atteso: goblin 3,55; ratto 2,45; cavalcalupi 2,5; arciere 2,317; sciamano goblin 2,783.
24. **freccia** — Proiettile dell'arciere.
   Atteso: velocita 7; gittata 11,083; preavviso no.
25. **boss-fase1** — Re Goblin vicino all'eroe: secondi delle prime mosse.
   Atteso: schianto 4,017 · 11,033 · 18,05; carica1 4,033; evoca3 10,65; nucleo 4,05 · 16,333; attacco schianto 40,5.
26. **boss-soglie** — Re Goblin portato di colpo al 45% e al 20%.
   Atteso: 45% (goblin chiamati 3; velocita 2,34; ricarica 0,91); 20% (goblin chiamati 5; velocita 2,621; ricarica 0,774).
27. **nucleo** — Cinque colpi da 10 sul nucleo aperto del Re Goblin.
   Atteso: danni 20 · 20 · 20 · 20 · 15; stordito dopo 4; durata 3.
28. **resa** — Re Goblin a zero, eroe 8, st 1.
   Atteso: vita 1; finestra aperta a 0,7; xp 558; frammento sì; baule ricco sì; corsa 1; livello tana1 dopo 8; mannaia 68.
29. **oro** — Oro di un nemico, minimo–massimo.
   Atteso: goblin foresta 2 · 15; goblin tana@1 2 · 18; goblin tana@2 2 · 21; campione tana@1 12 · 54; troll 12 · 90.
30. **oggetti-difficolta** — Oggetti per goblin, 4000 uccisioni; attesi 0,56 / 0,40 / 0,36 / 0,32.
   Atteso: facile 0,545; normale 0,412; difficile 0,368; incubo 0,33.
31. **rarita** — 100000 oggetti(4): percentuali comune, raro, epico, leggendario.
   Atteso: almeno0 55,433 · 30,072 · 11,513 · 2,982; almeno1 0 · 85,18 · 11,814 · 3,006; almeno2 0 · 0 · 96,919 · 3,081.
32. **valori** — oggetto(4), minimo–massimo del valore (chimere escluse).
   Atteso: arma 11–15 · 15–21 · 21–28 · 31–42; elmo 7–9 · 10–13 · 13–18 · 19–26; corazza 8–11 · 11–15 · 16–21 · 23–31.
33. **bauli** — Oro dei bauli, minimo–massimo; normale 1–2 oggetti, ricco 3.
   Atteso: forest 40 · 120; forest ricco 120 · 360; tana@1 50 · 150; tana@2 60 · 180; tana@2 ricco 180 · 540.
34. **notte** — Moltiplicatore xp secondo il minuto del giorno.
   Atteso: foresta 1,2 · 1 · 1 · 1,2; tana@1 a 1400 1.
35. **minaccia** — Livello di Minaccia nella Tana, st 1, giorni 0, 1, 2, 4, 16; Facile a 4 giorni.
   Atteso: normale 0 · 0 · 1 · 1 · 4; facile 4 giorni 0.
36. **guardia** — Goblin in guardia (Minaccia 1): tre colpi da 20.
   Atteso: danni 4 · 33 · 26; fermo 1,3; durata guardia 1,7.
37. **scudo** — Campione con Scudo, 136 di vita: colpi da 10 e da 100.
   Atteso: scudo 27 · 17 · 0; vita 136 · 136 · 53; ricarica dopo 7; ricariche 1.
38. **leve** — Prima leva; seconda dopo 17 s.
   Atteso: guardiani goblin · arciere · ratto; grata aperta sì.
39. **rientro** — Tana 1: 5 nemici uccisi, uscita e rientro. Oggetto a terra in Foresta, uscita e rientro.
   Atteso: nemici 22 · 17 · 22; oggetti a terra 1 · 0; troll ricompare sì.
40. **morte** — Morte con 1000 monete.
   Atteso: facile 1000; normale 850; difficile 750; zona town.
