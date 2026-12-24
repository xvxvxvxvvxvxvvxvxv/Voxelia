# Audio

Che cosa suonava nell'originale, che cosa è stato rifatto, come si usa e che cosa è stato misurato.
**Chi ha costruito questi file non li ha potuti ascoltare**: qui ci sono misure e scelte, non giudizi. Il giudizio lo dà l'autore
sul banco d'ascolto (`scenes/audio/confronto.tscn`).

- Come si rifanno: `tools/audio/LEGGIMI.md`. Da dove vengono i campioni: `audio/LICENZE.md`.
- Come si usano nel gioco: `scripts/core/audio_director.gd` (autoload `Audio`).

## Che cosa faceva l'originale

Tutto era sintetizzato al momento con Web Audio, senza un solo file: oscillatori e rumore filtrato (`src/base/1_core.js`). I 112 brani di `TRK`
sono spartiti (melodia, accordi, stile) suonati da un sequencer (`songStep` in `src/base/8_main.js`). La stessa nota aveva sempre la stessa forza, un colpo
suonava uguale su un lupo e su un golem, i passi erano muti e il suono non aveva una direzione. I volumi di partenza erano generale 0,8, musica 0,5, effetti 0,7.
`sfx` nel codice sono le particelle, non i suoni.

<!-- riassunto: inizio -->
708 chiamate in 395 funzioni.

| Gruppo | Funzioni | Chiamate | Nel remake |
|---|---|---|---|
| ricompensa | 65 | 97 | manca |
| interfaccia | 48 | 80 | manca |
| combattimento | 31 | 67 | 24 funzioni su 31 |
| studio | 23 | 47 | manca |
| mondo | 27 | 41 | manca |
| guerra | 26 | 41 | manca |
| motore | 7 | 40 | sostituito da tools/audio e dai file |
| musica | 36 | 39 | rifatti 3 brani su 112 |
| raccolta | 11 | 37 | manca |
| voce | 10 | 33 | manca |
| boss | 13 | 30 | manca (c'è solo la musica a fasi di Grugnak) |
| mistero | 17 | 28 | manca |
| moneta | 16 | 26 | manca |
| bestie | 11 | 20 | manca |
| rifiuto | 14 | 17 | manca |
| pesca | 5 | 17 | manca |
| lettura | 15 | 16 | manca |
| mestieri | 4 | 9 | manca |
| enigmi | 7 | 8 | manca |
| rete | 4 | 7 | manca |
| tempo | 3 | 4 | manca |
| non suona | 2 | 4 | — |
<!-- riassunto: fine -->

La tabella completa, funzione per funzione, è in fondo.

## Che cosa manca nel remake

- **109 brani su 112.** Ci sono il tema del menu, Aldoria e Grugnak.
- **Tutta l'interfaccia**: bottoni, focus, rifiuti, monete, oggetti spostati.
- **Tutte le fanfare**: livello, missione, forziere, scoperta, boss sconfitto.
- **Voci e versi**: animali, personaggi, urla di Vecchia Aldoria, Abominio, Cabina.
- **Ambienti**: vento, acqua, fuoco, folla, tuoni. Nell'originale c'erano solo i tuoni e la campana. Il canale `Ambience` è pronto e vuoto.
- **Nel combattimento**: affissi dei nemici, poteri degli oggetti unici, contrattacco, senza fiato, ruggiti e cambi di fase dei boss, spari di pistole e mitragliatrici
  (chi spara per ora è muto: una freccia al posto di uno sparo sarebbe sbagliata), nemico che si arrende, impatto di frecce e magie sul muro.
- **Attività**: pesca, scavo, taglialegna, mestieri, guerra, enigmi, nave.
- **Passi** su legno, sabbia, neve, acqua, e chi li fa partire: i due suoni ci sono, il corpo che cammina ancora non li chiama.

## Che cosa è stato costruito

### Tre brani

La melodia è quella dell'originale nota per nota: una prova la confronta con `TRK` (`spartiti.test.mjs`) e un'altra misura la ritrova nel file finito,
cercando in ogni nota lunga abbastanza la sua frequenza. Questa seconda misura da sola prova poco: le stesse note spostate di un semitono, che non dovrebbero
esserci, si «trovano» comunque in un terzo dei casi o più (ultima colonna), perché altri strumenti suonano note vicine. La prova forte è quella sullo spartito. Accordi, contrappunti, arrangiamento e forma sono nuovi.
Ogni nota ha forza, ritardo e altezza leggermente diversi, decisi da un seme: lo stesso spartito dà sempre lo stesso file.

- **Tema del menu** (menu): introduzione d'arpa e corno, tema al flauto, poi agli archi, poi all'orchestra; un interludio dove corno e flauto si rispondono; ritorno e congedo.
- **Aldoria** (aldoria): *esplorazione* ha flauto dolce, violino, oboe, corde pizzicate, tamburi a cornice e ottoni; *notte* le stesse note alla stessa andatura con
  flauto traverso, glockenspiel, corno e archi tenuti, senza tamburi. Arpa e contrabbasso sono comuni ai due.
- **Grugnak** (grugnak): la *fase 1* ha già tutto il tema (corno e trombone su ostinati gravi, fagotti, tamburi a fessura, ferraglia); la *fase 2* aggiunge archi veloci, tromba, tuba e
  rullante; la *fase 3* organo, timpani, campane, piatti, violini in tremolo.

Gli strati di un brano hanno lo stesso numero di campioni e partono insieme. Il cambio aspetta l'inizio della battuta e dura una battuta. La coda del riverbero della fine è
già sommata all'inizio del file, quindi il giro si chiude senza un vuoto. Un limitatore solo, calcolato sullo stato più forte, tiene tutti gli strati: spenti o accesi, la somma resta sotto il limite.

### Venti suoni

98 varianti. Quelle di uno stesso suono usano campioni, altezze e tempi diversi; nel gioco non esce mai due volte di fila la stessa, e altezza e volume cambiano ancora di poco.
I tre suoni che danno un'informazione tengono invece l'altezza ferma e stanno in zone lontane dello spettro, perché si distinguano a occhi chiusi:

| Suono | Fatto di | Centro dello spettro |
|---|---|---|
| `avviso_nemico` | due colpi di tamburo a fessura, il secondo più acuto, e il verso di una bestia | 277…384 Hz |
| `schivata_perfetta` | un soffio che scende, due note di glockenspiel e un albero di campanelle, con riverbero | 2299…2500 Hz |
| `colpo_perfetto` | incudine, cimbalini e un colpo secco, senza riverbero | 4859…5006 Hz |

Che siano davvero riconoscibili lo può dire solo chi ascolta.

### Nel gioco

- Sei canali: `Master` (con un limitatore a −1 dB), `Music`, `Effects`, `Ambience`, `Voices`, `Interface`. Ognuno ha il suo volume nelle preferenze.
- `Audio.play_music(brano, stato)`, `Audio.set_music_state(stato)`, `Audio.stop_music()`; `Audio.play_at(suono, punto)` nel mondo e `Audio.play(suono)` senza posto.
- `Audio.set_ducked(true)` abbassa la musica di 9 dB in 0,4 s mentre si parla.
- Preferenza **Musica: nuova / originale**: cambia al volo il brano che suona. L'originale non ha strati, quindi resta uguale fra giorno e notte e fra le fasi.
- `BattleSounds.new(battaglia, mondo, Audio)` fa sentire uno scontro: sceglie il colpo secondo il materiale del nemico e lo ritarda perché cada insieme al danno.

### Il banco d'ascolto

```
"$GODOT_BIN" --path godot res://scenes/audio/confronto.tscn
```

(oppure F6 dall'editor). Invio o clic fa sentire; Pag su e Pag giù (LB e RB sul controller) passano dall'originale al rifatto; Esc ferma. Ogni giudizio finisce subito in
`user://giudizi_audio.json` e in `user://giudizi_audio.txt` (su Windows `%APPDATA%\Voxelia`), da copiare anche col bottone.

## Misure

Prese dai file OGG finiti, riaperti. Volume secondo ITU-R BS.1770 (per i suoni il momento più forte, 400 ms); picco vero con sovracampionamento ×4; escursione secondo EBU 3342.
*Giunzione* è il salto fra l'ultimo e il primo campione, diviso il salto che nel brano supera solo un campione su mille: sotto 1 è un salto come tanti. Le prove di Godot rifanno il giro nel motore vero.

Obiettivi: −16 LUFS per il menu, Aldoria di giorno e Grugnak in fase 2; la notte e la fase 1 stanno apposta un decibel sotto, la fase 3 mezzo sopra. Picco sotto −1 dBTP, nessun
campione tagliato. Li controlla `catalogo.test.mjs`.

<!-- misure: inizio -->
### Brani

| Brano | Stato | Strati | Durata | LUFS | Picco (dBTP) | Escursione (LU) | Giunzione | Tagliati | Note del canto trovate | Le stesse, un semitono sopra |
|---|---|---|---|---|---|---|---|---|---|---|
| aldoria | esplorazione | comune + giorno | 99,4 s | −16,02 | −1,48 | 8,9 | 0,03 | 0 | 276 su 276 | 138 |
| aldoria | notte | comune + notte | 99,4 s | −16,99 | −3,52 | 5,4 | 0,49 | 0 | 276 su 276 | 138 |
| grugnak | fase1 | fase1 | 69,5 s | −17 | −3,04 | 5,6 | 0,43 | 0 | 156 su 156 | 111 |
| grugnak | fase2 | fase1 + fase2 | 69,5 s | −16,01 | −2,39 | 5,8 | 0,45 | 0 | 156 su 156 | 93 |
| grugnak | fase3 | fase1 + fase2 + fase3 | 69,5 s | −15,52 | −2,09 | 5,4 | 0,19 | 0 | 156 su 156 | 103 |
| menu | normale | brano | 94,9 s | −16,02 | −1,58 | 11,4 | 0,05 | 0 | 118 su 118 | 48 |

### Suoni

| Suono | Evento | Varianti | Durata (s) | Momento più forte (LUFS) | Picco (dBTP) | Colpo a (ms) | Centro dello spettro (Hz) | Tagliati |
|---|---|---|---|---|---|---|---|---|
| `fendente` | un colpo della catena che taglia l'aria | 6 | 0,24…0,29 | −25,3…−24,6 | −3,69 | 59…79 | 1044…1399 | 0 |
| `fendente_pesante` | il terzo colpo della catena e le armi grandi, a vuoto | 4 | 0,37…0,4 | −22,6…−21,5 | −3,68 | 137…147 | 488…578 | 0 |
| `colpo_carne` | un colpo che ferisce un corpo (goblin, lupi, banditi) | 6 | 0,26…0,37 | −20,4…−19,2 | −1,18 | 5…31 | 219…1021 | 0 |
| `colpo_legno` | un colpo su legno: treant, casse, scudi | 5 | 0,33…0,41 | −22,7…−22,1 | −1,76 | 6…20 | 552…3351 | 0 |
| `colpo_metallo` | un colpo su armature, golem e ferro | 5 | 0,34…0,65 | −20,6…−19,8 | −1,45 | 10…25 | 402…3010 | 0 |
| `critico` | colpo critico, sopra il suono del colpo | 4 | 0,32…0,5 | −19,1…−18,2 | −1,28 | 11…27 | 677…1246 | 0 |
| `colpo_caricato` | il colpo caricato che si abbatte a terra | 4 | 0,91…0,99 | −17,1…−16,3 | −1,55 | 182…217 | 352…796 | 0 |
| `affondo` | lo scatto in avanti con l'arma tesa | 4 | 0,37…0,41 | −21,7…−21,1 | −4,87 | 75…110 | 1320…1658 | 0 |
| `capriola` | la capriola: stoffa, cuoio e il corpo che tocca terra | 5 | 0,46…0,7 | −25,4…−24,6 | −5,09 | 81…219 | 398…744 | 0 |
| `avviso_nemico` | un nemico alza l'arma: fra mezzo secondo colpisce | 4 | 0,34…0,39 | −20,3…−19,9 | −3,27 | 115…119 | 277…384 | 0 |
| `schivata_perfetta` | schivata perfetta: il tempo rallenta e si apre il contrattacco | 3 | 1,6 | −18,8…−18,3 | −7,44 | 96…101 | 2299…2500 | 0 |
| `colpo_perfetto` | colpo della catena dato nell'istante giusto | 4 | 0,61…0,62 | −19,5…−19 | −1,6 | 5…6 | 4859…5006 | 0 |
| `parata` | un colpo fermato da un'arma o da uno scudo | 5 | 0,42…0,56 | −20,7…−19,7 | −1,27 | 5…16 | 1566…5531 | 0 |
| `eroe_colpito` | l'eroe perde vita | 5 | 0,33…0,6 | −19,1…−18,1 | −1,43 | 6…93 | 363…1227 | 0 |
| `pozione` | l'eroe beve una pozione e guarisce | 3 | 1,7 | −20,9…−20,6 | −1,28 | 6…18 | 540…701 | 0 |
| `passo_pietra` | un passo su pietra e selciato | 8 | 0,3…0,35 | −33,7…−32,4 | −9,32 | 4…84 | 521…1389 | 0 |
| `passo_erba` | un passo su erba e foglie | 8 | 0,4…0,49 | −34,3…−32,1 | −13,02 | 9…265 | 2905…3976 | 0 |
| `morte_nemico` | un nemico cade | 5 | 0,86…1,2 | −20,1…−19,1 | −1,93 | 52…658 | 908…1170 | 0 |
| `arco` | una freccia che parte | 5 | 0,24…0,26 | −22,8…−21,7 | −1,59 | 5…6 | 1867…2129 | 0 |
| `magia` | un proiettile magico che parte | 5 | 0,59…0,62 | −21,3…−20,7 | −4,43 | 28…96 | 1767…2051 | 0 |

### Originale registrato

| Registrazione | Durata (s) | Volume vero (LUFS) | Alzata di (dB) |
|---|---|---|---|
| brano `aldoria` | 48,00 | −37,4 | 21,4 |
| brano `grugnak` | 25,26 | −37,7 | 21,7 |
| brano `menu` | 40,00 | −37,6 | 21,6 |
| suono `fendente` | 0,30 | −51,2 | 26,2 |
| suono `fendente_pesante` | 0,30 | −51,4 | 29,4 |
| suono `colpo` | 0,09 | −45,9 | 24,2 |
| suono `critico` | 0,09 | −43,9 | 21,3 |
| suono `colpo_caricato` | 1,32 | −46,1 | 24,4 |
| suono `affondo` | 0,30 | −46,2 | 25,2 |
| suono `capriola` | 0,30 | −51,7 | 26,7 |
| suono `avviso_nemico` | 0,07 | −57,7 | 35,1 |
| suono `schivata_perfetta` | 0,58 | −47,8 | 29,3 |
| suono `colpo_perfetto` | 0,36 | −49,2 | 30,2 |
| suono `parata` | 0,09 | −47,1 | 25,1 |
| suono `eroe_colpito` | 0,10 | −49,2 | 30,1 |
| suono `pozione` | 0,11 | −46,4 | 25,4 |
| suono `morte_nemico` | 0,07 | −50,2 | 30,2 |
| suono `arco` | 0,07 | −57,4 | 34,8 |
| suono `magia` | 0,30 | −47,5 | 27,0 |

File nuovi: 12,4 MB.
<!-- misure: fine -->

L'originale registrato è più piano di oltre 21 dB: nel confronto è alzato, altrimenti vincerebbe sempre il più forte.
Alcuni suoni di allora durano pochi centesimi di secondo e alzarli fino in fondo li taglierebbe: lì il banco d'ascolto abbassa il rifatto quanto serve. I brani si
confrontano a −16 LUFS, con la notte e le fasi al volume che hanno nel gioco (al massimo un decibel di differenza).

### Limiti noti

- Il corno arriva fino a sette semitoni sopra il suo campione più acuto: il timbro si assottiglia.
- In alcuni suoni (critico, pozione, legno, corpo) il limitatore toglie da 3 a 6 dB nel primo istante: più pieni, ma meno appuntiti.
- L'incrocio fra originale e rifatto cambia brano: i due non hanno la stessa durata né la stessa forma, quindi non restano allineati.

## Inventario completo

Tutte le funzioni di `src/` che fanno suonare qualcosa. Righe e chiamate le trova `tools/audio/inventario.mjs`, gli eventi stanno in `tools/audio/inventario.txt`;
una prova fallisce se in `src/` compare un suono senza evento. Il nome è quello della funzione che contiene la chiamata, o della definizione più vicina sopra.

<!-- inventario: inizio -->
| Dove | Righe | Che cosa chiama | Evento | Gruppo | Nel remake |
|---|---|---|---|---|---|
| `atto3/8zzzzzzz_a3a_musiche.js` `a3Mus` | 41, 42 | music ×2 | brani dell'Atto III secondo la zona e il punto della storia | musica | rifatti 3 brani su 112 |
| `atto3/8zzzzzzz_a3b_compagni.js` `a3Colpo` | 28 | tone | il compagno colpisce (acuto se tira da lontano) | combattimento | `colpo_carne` |
| `atto3/8zzzzzzz_a3c_nemici.js` `a3Fase` | 51 | tone | il boss dell'Atto III cambia fase | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `atto3/8zzzzzzz_a3e_dopo.js` `a3Memoriale` | 47 | tone | si legge il memoriale della fontana | lettura | manca |
| `atto3/8zzzzzzz_a3f_filmati.js` `a3Titoli` | 189 | music | titoli di coda: a3_funerale | musica | rifatti 3 brani su 112 |
| `atto3/8zzzzzzz_a3f_filmati.js` `casa` | 213 | music | finito il filmato torna il tema del menu | musica | rifatti 3 brani su 112 |
| `atto3/8zzzzzzz_a3g_phobes.js` `a3PhobesUsa` | 24 | tone ×2 | si usa Phobes: un rombo e un tintinnio | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `atto3/8zzzzzzz_a3_stato.js` `a3Adv` | 100 | tone | avanza la storia dell'Atto III | lettura | manca |
| `base/1_core.js` `mstep` | 97, 98, 99, 100, 102, 103, 104, 105 | note ×5, kick ×4, nz ×4 | il primo sequencer: accordi, basso, batteria, valzer, arpeggi | motore | sostituito da tools/audio e dai file |
| `base/1_core.js` `jingle` | 107 | note | la fanfara: una nota dopo l'altra | motore | sostituito da tools/audio e dai file |
| `base/1_core.js` `whoosh` | 108 | nz | il soffio: rumore filtrato di 0,35 s | motore | sostituito da tools/audio e dai file |
| `base/3_world.js` `load0` | 29 | music | si entra in una zona: parte il suo brano | musica | rifatti 3 brani su 112 |
| `base/4_render.js` `gather` | 573, 574 | tone, jingle | si raccoglie una risorsa; due note se la missione è pronta | raccolta | manca |
| `base/4_render.js` `buyRod` | 576 | jingle | comprata una canna da pesca | ricompensa | manca |
| `base/4_render.js` `sellR` | 577 | tone | vendute risorse | moneta | manca |
| `base/4_render.js` `voice` | 645, 646, 647, 648, 649, 650, 651, 652, 654 | vtone ×13 | versi: Dino, mucca e altri animali, sillabe dei personaggi | voce | manca |
| `base/4_render.js` `buyStk` | 666 | jingle | comprato un oggetto | ricompensa | manca |
| `base/4_render.js` `rentRoom` | 678 | jingle | presa una stanza al motel | ricompensa | manca |
| `base/4_render.js` `stPut` | 679 | tone | oggetto messo nel baule | interfaccia | manca |
| `base/4_render.js` `stTake` | 680 | tone | oggetto preso dal baule | interfaccia | manca |
| `base/4_render.js` `navStart` | 690 | whoosh | comincia la battaglia navale | mondo | manca |
| `base/4_render.js` `navEvade` | 693 | whoosh | la nave schiva | mondo | manca |
| `base/4_render.js` `navTick` | 699, 702, 704, 705, 706 | tone ×3, jingle, music | cannonate nemiche, scafo colpito, bersaglio colpito, naufragio; brano dell'abbordaggio | mondo | manca |
| `base/4_render.js` `playIntro` | 721 | music | prologo: brano intro | musica | rifatti 3 brani su 112 |
| `base/4_render.js` `introEnd` | 722 | music | finito il prologo torna il tema del menu | musica | rifatti 3 brani su 112 |
| `base/4_render.js` `gateTick` | 839 | vtone ×2 | un portale si accende quando ci si avvicina | mondo | manca |
| `base/4_render.js` `wmHit` | 853 | jingle | sale la maestria dell'arma | ricompensa | manca |
| `base/4_render.js` `buyBag` | 858 | jingle | comprato uno zaino più grande | ricompensa | manca |
| `base/4_render.js` `bossAI` | 869, 870, 872 | whoosh, tone ×2 | carica, pioggia di cerchi, raggiera di colpi | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `base/4_render.js` `dimNext` | 988 | jingle | finita una dimensione | ricompensa | manca |
| `base/4_render.js` `dimShoot` | 1001 | tone ×2 | sparo nelle dimensioni moderne | combattimento | manca |
| `base/4_render.js` `duelTick` | 1010, 1011 | tone ×2 | duello: il segnale «fuoco» e il colpo preso | combattimento | manca |
| `base/4_render.js` `duelShoot` | 1013 | tone ×2, jingle | duello: lo sparo e la vittoria | combattimento | manca |
| `base/4_render.js` `dimTravel` | 1062 | whoosh | viaggio fra le dimensioni | mondo | manca |
| `base/4_render.js` `dimHome` | 1067 | music | si torna dalle dimensioni: tema del menu | musica | rifatti 3 brani su 112 |
| `base/4_render.js` `playCine` | 1092 | music | brano di una scena raccontata | musica | rifatti 3 brani su 112 |
| `base/4_render.js` `mode` | 1116 | tone | cambio di scheda nel menu | interfaccia | manca |
| `base/4_render.js` `dimMenu` | 1121 | music | rivista l'introduzione torna il tema del menu | musica | rifatti 3 brani su 112 |
| `base/4_render.js` `dimClue` | 1136 | tone | trovato un indizio | lettura | manca |
| `base/4_render.js` `tryParry` | 1147 | tone | parata | combattimento | `parata` |
| `base/4_render.js` `useSkill` | 1156, 1157, 1160, 1161 | tone, whoosh ×2, jingle | tecniche: palmo, calcio, passo d'ombra, tigre | combattimento | `affondo` |
| `base/4_render.js` `learnSkill` | 1164 | jingle, voice | imparata una tecnica (e il verso di Dino) | ricompensa | manca |
| `base/4_render.js` `navFire` | 1177 | tone | cannonata del giocatore | mondo | manca |
| `base/4_render.js` `navExtra` | 1180 | tone | tuono durante la tempesta in mare | tempo | manca |
| `base/4_render.js` `navHatch` | 1190 | tone | si apre la botola della nave | mondo | manca |
| `base/4_render.js` `go` | 1210, 1211 | jingle, music | battuto il Capitano Scarlatto; brano del porto | ricompensa | manca |
| `base/4_render.js` `openMap` | 1322 | tone | si apre la mappa | interfaccia | manca |
| `base/4_render.js` `mapClick` | 1350 | tone | scelto un luogo sulla mappa | interfaccia | manca |
| `base/4_render.js` `dreamStart` | 1410 | vtone ×2 | il sogno: tre volte due note, come una sirena | voce | manca |
| `base/4_render.js` `dreamTranslate` | 1416 | jingle | tradotte le parole del sogno | mistero | manca |
| `base/4_render.js` `wheelToggle` | 1432 | tone | ruota delle azioni accesa o spenta | interfaccia | manca |
| `base/4_render.js` `buyPick` | 1514 | tone | comprato il piccone | moneta | manca |
| `base/4_render.js` `digOpen` | 1515 | tone | manca il piccone | rifiuto | manca |
| `base/4_render.js` `digHit` | 1521, 1522 | tone ×3 | picconata riuscita, pietra che cede, crollo | raccolta | manca |
| `base/4_render.js` `digProp` | 1525 | tone ×2 | piantate le assi, o manca la legna | raccolta | manca |
| `base/4_render.js` `digDone` | 1527 | tone | crolla la galleria | mondo | manca |
| `base/4_render.js` `reliqTake` | 1567 | tone | presa una reliquia | raccolta | manca |
| `base/4_render.js` `scream` | 1572 | vtone ×3 | l'urlo di Vecchia Aldoria e delle anime | voce | manca |
| `base/4_render.js` `vecTick` | 1573, 1574 | scream, vtone ×2 | urla e lamenti che tornano ogni tanto a Vecchia Aldoria | voce | manca |
| `base/4_render.js` `cultDoor` | 1580, 1581 | whoosh, jingle | la porta del culto si apre | mistero | manca |
| `base/5_game.js` `gainXP` | 12 | jingle | salita di livello | ricompensa | manca |
| `base/5_game.js` `hurtE` | 21 | tone | un nemico è colpito (più acuto se critico) | combattimento | `colpo_carne` |
| `base/5_game.js` `hurtP` | 23 | tone ×2 | l'eroe è colpito, o schiva | combattimento | `eroe_colpito` |
| `base/5_game.js` `bossDown` | 30 | jingle | boss sconfitto | ricompensa | manca |
| `base/5_game.js` `dodge` | 61 | whoosh | la capriola | combattimento | `capriola` |
| `base/5_game.js` `lunge` | 66 | tone | l'affondo | combattimento | `affondo` |
| `base/5_game.js` `area` | 67 | tone | il colpo ad area | combattimento | `colpo_caricato` |
| `base/5_game.js` `pot` | 73 | tone | bevuta una pozione | combattimento | `pozione` |
| `base/5_game.js` `shoot` | 74 | tone | un nemico tira da lontano | combattimento | `arco` |
| `base/5_game.js` `qAccept` | 81 | jingle | missione accettata | ricompensa | manca |
| `base/5_game.js` `qTurn` | 82 | jingle | missione completata | ricompensa | manca |
| `base/5_game.js` `questKill` | 85 | jingle | obiettivo di caccia raggiunto | ricompensa | manca |
| `base/5_game.js` `questTalk` | 86 | jingle | missione aggiornata parlando | ricompensa | manca |
| `base/5_game.js` `act` | 94, 95, 97, 98, 100, 103, 108, 109, 111, 112, 113, 114, 117, 119 | tone ×9, jingle ×3, voice, whoosh | interagire: baule, console, monete, forziere, scheggia, pagina, botola, passaggio, passaggio sbarrato, zaino pieno, saluto di un personaggio | raccolta | manca |
| `base/5_game.js` `upd` | 167, 169, 173, 176 | tone ×3, music | il boss si infuria, segna un'area, l'area scoppia; musica del boss entro 14 caselle | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `base/6_ui.js` `story` | 141 | jingle | un capitolo della storia | ricompensa | manca |
| `base/6_ui.js` `uneq` | 146 | tone | il pugnale di base non si toglie | rifiuto | manca |
| `base/6_ui.js` `bjEnd` | 167 | jingle, tone ×2 | blackjack: vinto, pari, perso | ricompensa | manca |
| `base/6_ui.js` `bjHit` | 168 | tone | blackjack: una carta | interfaccia | manca |
| `base/6_ui.js` `cplay` | 178 | jingle, tone ×2 | slot e roulette: vinto, pari, perso | ricompensa | manca |
| `base/6_ui.js` `bagOk` | 179 | tone | zaino pieno | rifiuto | manca |
| `base/6_ui.js` `pay` | 180 | tone ×2 | pagamento riuscito, o oro insufficiente | moneta | manca |
| `base/6_ui.js` `upg` | 185 | jingle | oggetto potenziato dal fabbro | ricompensa | manca |
| `base/6_ui.js` `sell` | 186 | tone | oggetto venduto | moneta | manca |
| `base/6_ui.js` `heal` | 188 | jingle | il tempio cura | ricompensa | manca |
| `base/6_ui.js` `song` | 190 | jingle | il bardo suona una scala | mondo | manca |
| `base/6_ui.js` `setCat` | 208 | tone | scheda delle impostazioni | interfaccia | manca |
| `base/6_ui.js` `chk` | 222 | jingle | «prova» del volume nelle impostazioni | interfaccia | manca |
| `base/6_ui.js` `ivEquip` | 293 | tone | equipaggiato un oggetto | interfaccia | manca |
| `base/6_ui.js` `ivLock` | 294 | tone | oggetto bloccato o sbloccato | interfaccia | manca |
| `base/6_ui.js` `ivDrop` | 297 | tone | oggetto lasciato a terra | interfaccia | manca |
| `base/6_ui.js` `ivDestroy` | 300 | tone | oggetto distrutto | interfaccia | manca |
| `base/6_ui.js` `eqBest` | 303 | jingle | «equipaggia i migliori» | ricompensa | manca |
| `base/75_tempo.js` `timeTick` | 19 | jingle | l'alba di un nuovo giorno | tempo | manca |
| `base/77_scene.js` `sceneChest` | 77 | tone ×2 | si apre un forziere | raccolta | manca |
| `base/77_scene.js` `sceneBoss` | 78 | tone | appare un boss | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `base/77_scene.js` `sceneEquip` | 82 | tone | bagliore quando si indossa qualcosa | interfaccia | manca |
| `base/77_scene.js` `sceneForge` | 83 | tone ×2 | martellate del fabbro | mondo | manca |
| `base/7_net.js` `netMsg` | 24, 30, 36, 37 | jingle ×2, tone ×2 | arena vinta, annuncio, acquisto nell'arena, errore del server | rete | manca |
| `base/7_net.js` `admCmd` | 101 | jingle | messaggio dell'amministratore | rete | manca |
| `base/7_net.js` `pvpHit` | 103 | tone | colpito un altro giocatore | combattimento | `colpo_carne` |
| `base/7_net.js` `pvpHurt` | 104 | tone | colpiti da un altro giocatore | combattimento | `eroe_colpito` |
| `base/7_net.js` `trMsg` | 111 | tone | richiesta di scambio | rete | manca |
| `base/7_net.js` `trDone` | 132 | jingle | scambio concluso | rete | manca |
| `base/8_main.js` `drm` | 33, 34, 35, 37, 38, 40 | kick, nz ×7 | la batteria: cassa, rullante, piatti, tom, campanaccio | motore | sostituito da tools/audio e dai file |
| `base/8_main.js` `songStep` | 57, 59, 60, 61, 62, 63, 64, 65, 66, 67 | ins ×10, drm ×2 | il sequencer dei 112 brani: canto, eco, controcanto, basso, accordi, arpeggi, batteria | motore | sostituito da tools/audio e dai file |
| `base/8_main.js` `rVanish` | 305 | tone | un personaggio entra in casa e chiude la porta | mondo | manca |
| `base/8_main.js` `routineTick` | 315 | music | dal giorno alla notte in città: town o notte | musica | rifatti 3 brani su 112 |
| `base/8_main.js` `secretFind` | 411, 412 | jingle, tone | trovato un segreto (il quattordicesimo ha la sua melodia) | lettura | manca |
| `base/8_main.js` `shard7` | 502 | jingle | presa la settima scheggia | mistero | manca |
| `base/8_main.js` `takeKey` | 542 | jingle | presa la chiave di Malakar | mistero | manca |
| `base/8_main.js` `growl` | 568 | vtone ×3 | il ringhio dell'Abominio | voce | manca |
| `base/8_main.js` `occTick` | 581 | scream | il lamento delle anime nello scontro | voce | manca |
| `base/8_main.js` `fxLunge` | 955 | whoosh | il soffio dell'affondo | combattimento | `affondo` |
| `base/8_main.js` `millRepaired` | 1042 | jingle | il mulino è riparato | ricompensa | manca |
| `base/8_main.js` `welcomeTour` | 1082 | music | il giro di benvenuto: brano della città | musica | rifatti 3 brani su 112 |
| `base/8_main.js` `tourNext` | 1084 | tone | avanti nel giro di benvenuto | interfaccia | manca |
| `base/8_main.js` `occIntroTick` | 1129 | tone | l'ingresso dell'Abominio | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `base/8_main0_attivita.js` `fishKey` | 76, 78 | whoosh, tone | il lancio, o strappato troppo presto | pesca | manca |
| `base/8_main0_attivita.js` `fishFightStart` | 86 | tone | il pesce ha abboccato: comincia la lotta | pesca | manca |
| `base/8_main0_attivita.js` `fishTick` | 92, 97, 98, 99 | tone ×5 | il galleggiante tocca l'acqua, tocchi leggeri, «abbocca!» | pesca | manca |
| `base/8_main0_attivita.js` `fishFight` | 107, 109, 110, 112, 117, 118 | tone ×6, whoosh | strattoni, salti, lenza tesa, lenza che si spezza | pesca | manca |
| `base/8_main0_attivita.js` `fishLand` | 122, 123 | jingle ×2 | pesce preso (fanfara più lunga se raro) | pesca | manca |
| `base/8_main0_attivita.js` `seaGo` | 247 | whoosh | la nave salpa | mondo | manca |
| `base/8_main0_attivita.js` `mk2` | 375 | music | comincia la guerra dei due fronti: brano guerra | musica | rifatti 3 brani su 112 |
| `base/8_main0_attivita.js` `warSpawn` | 383 | tone | schierata un'unità | guerra | manca |
| `base/8_main0_attivita.js` `warGen` | 385 | tone | arriva il generale nemico | guerra | manca |
| `base/8_main0_attivita.js` `warTick` | 412 | tone | una pietra lanciata cade | guerra | manca |
| `base/8_main0_attivita.js` `warShoot` | 431 | tone | frecce e palle di cannone | guerra | `arco` |
| `base/8_main0_attivita.js` `warHit` | 436 | tone | un accampamento distrutto | guerra | manca |
| `base/8_main0_attivita.js` `warEnd` | 444, 445 | jingle, tone | guerra vinta o persa | guerra | manca |
| `base/8_main0_attivita.js` `warCmd` | 452, 453, 455, 458 | tone ×6 | ordini: unità, corsia, carica, barricata, o rifornimenti insufficienti | guerra | manca |
| `base/8_main0_attivita.js` `manAsk` | 554 | tone | Manfredo sbraita al banco | voce | manca |
| `base/8_main0_attivita.js` `isoOrder0` | 715 | ins ×2 | «ins» qui è una funzione geometrica | non suona | — |
| `base/8_main2_avvio.js` `toMenu` | 17 | music | si torna al menu | musica | rifatti 3 brani su 112 |
| `base/8_main2_avvio.js` `curHover` | 112 | music | l'avvio: tema del menu | musica | rifatti 3 brani su 112 |
| `combattimento/8zu_combattimento.js` `cbDo` | 63 | tone | colpo della catena dato nell'istante giusto | combattimento | `colpo_perfetto` |
| `combattimento/8zu_combattimento.js` `cbStrike` | 65, 70, 77 | whoosh ×2, tone ×3 | fendente, dardo del bastone, catena di fulmini, colpo a segno | combattimento | `fendente` |
| `combattimento/8zu_combattimento.js` `cbHeavy` | 84, 87, 89, 92, 94 | whoosh ×3, tone ×4 | colpo caricato: scatto, salto, onda, giro | combattimento | `colpo_caricato` |
| `combattimento/8zu_combattimento.js` `cbLand` | 97, 98 | tone ×2 | il colpo caricato si abbatte | combattimento | `colpo_caricato` |
| `combattimento/8zu_combattimento.js` `cbRelease` | 133, 136 | tone ×2, whoosh | carica piena; il giro d'arma a segno o a vuoto | combattimento | `colpo_caricato` |
| `combattimento/8zv_domare.js` `domTry` | 24, 25, 30 | tone ×3 | lanciato il sigillo, o non si può | bestie | manca |
| `combattimento/8zv_domare.js` `domTick` | 34, 39, 41 | tone ×2, jingle | il sigillo pulsa, la bestia è domata, si libera | bestie | manca |
| `combattimento/8zv_domare.js` `domPetTick` | 66 | tone | il compagno è stremato | bestie | manca |
| `combattimento/8zv_domare.js` `need` | 69 | jingle | il compagno si evolve | bestie | manca |
| `combattimento/8zv_domare.js` `domBuy` | 91 | tone ×2 | comprati i sigilli, o manca l'oro | moneta | manca |
| `combattimento/8zzg_azione.js` `stTired` | 24 | tone | senza fiato | combattimento | manca |
| `combattimento/8zzg_azione.js` `actFight` | 48 | whoosh | la schivata in combattimento | combattimento | `capriola` |
| `combattimento/8zzg_azione.js` `lockNext` | 57, 58 | tone ×2 | agganciato o sganciato un bersaglio | interfaccia | manca |
| `combattimento/8zzu_boss.js` `b43Tick` | 11, 18, 23 | tone ×3 | nuova fase, punto debole aperto, boss stordito | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `combattimento/8zzv_leve.js` `lvrUnseal` | 23 | jingle | la grata si alza | mondo | manca |
| `combattimento/8zzv_leve.js` `lvrPull` | 27 | tone ×2 | una leva scatta e torna | mondo | manca |
| `combattimento/8zzv_leve.js` `lvrTick` | 38 | tone | la scala è chiusa da una grata | rifiuto | manca |
| `combattimento/8zzw_maledizioni.js` `malTog` | 22 | tone | maledizione scelta o tolta | interfaccia | manca |
| `combattimento/8zzw_maledizioni.js` `malGo` | 24, 26, 31 | tone ×3 | maledizioni accettate; niente pozioni con «Gola secca» | mistero | manca |
| `combattimento/8zzx_armi.js` `wpnSpecial` | 28, 29, 30, 31 | whoosh ×2, tone ×2 | mosse speciali: lancia, martello, falce, bastone | combattimento | `colpo_caricato` |
| `combattimento/8zzy_torre.js` `torTick` | 78 | jingle | piano della Torre superato | ricompensa | manca |
| `combattimento/8zzy_torre.js` `torEnd` | 108 | tone ×2 | il pannello della Torre | interfaccia | manca |
| `combattimento/8zzzn_animali.js` `res` | 81 | tone | l'animale ha trovato qualcosa | bestie | manca |
| `combattimento/8zzzn_animali.js` `aniShop` | 86 | tone ×2 | carezza a un animale in vendita | bestie | manca |
| `combattimento/8zzzn_animali.js` `aniBuy` | 87, 88 | tone, jingle | un nuovo animale, o manca l'oro | ricompensa | manca |
| `combattimento/8zzzzb_elementi.js` `infDo` | 88, 90 | tone ×2, jingle | arma infusa di un elemento, o mancano essenze | ricompensa | manca |
| `combattimento/8zzzzc_chimere.js` `fuDo` | 70, 74 | tone, jingle | due oggetti fusi, o manca l'oro | ricompensa | manca |
| `combattimento/8zzzzd_serraglio.js` `srWander` | 61 | tone | carezza nel Serraglio | bestie | manca |
| `combattimento/8zzzzd_serraglio.js` `srUp` | 97, 98 | tone ×2, jingle | compagno potenziato, o manca qualcosa | ricompensa | manca |
| `combattimento/8zzzzd_serraglio.js` `srEl` | 109, 110 | tone ×2, jingle | compagno infuso di un elemento, o manca qualcosa | ricompensa | manca |
| `combattimento/8zzzzd_serraglio.js` `srSz` | 111 | tone ×2 | cambiata la taglia del compagno | moneta | manca |
| `combattimento/8zzzzd_serraglio.js` `srForm` | 122, 124 | tone ×2, jingle | la chimera cambia forma | mistero | manca |
| `combattimento/8zzzzd_serraglio.js` `srIn` | 134 | tone | compagno lasciato al Serraglio | bestie | manca |
| `combattimento/8zzzzd_serraglio.js` `srOut` | 135, 136 | tone, jingle | compagno ripreso | bestie | manca |
| `combattimento/8zzzzd_serraglio.js` `srEgg` | 143, 144 | tone, jingle | comprato un uovo misterioso | mistero | manca |
| `combattimento/8zzzzd_serraglio.js` `srHatch` | 147 | jingle | l'uovo si schiude | ricompensa | manca |
| `combattimento/8zzzzq_minaccia.js` `th86Check` | 64 | tone | la minaccia cresce di grado | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `combattimento/8zzzzq_minaccia.js` `af86Give` | 108, 111, 112, 115 | tone ×3, whoosh | affissi dei nemici: scudo infranto, guardia rotta, parata, schivata | combattimento | `parata` |
| `combattimento/8zzzzq_minaccia.js` `th86Pre` | 134, 137, 139 | tone ×3 | i nemici si mettono in guardia, caricano, preparano il colpo pesante | combattimento | `avviso_nemico` |
| `combattimento/8zzzzq_minaccia.js` `th86Boss` | 154, 157 | tone ×2 | ultimo respiro, anello, croce | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `combattimento/8zzzzq_minaccia.js` `af86Tick` | 173 | tone | un nemico sta per esplodere | combattimento | manca |
| `combattimento/8zzzzr_notti.js` `iv86Start` | 28 | jingle | comincia l'invasione notturna | guerra | manca |
| `combattimento/8zzzzr_notti.js` `iv86Wave` | 40 | tone | un'ondata di predoni | guerra | manca |
| `combattimento/8zzzzr_notti.js` `iv86Win` | 47 | jingle | invasione respinta | ricompensa | manca |
| `combattimento/8zzzzzr_reattivo.js` `(file)` | 47 | tone | contrattacco a segno | combattimento | manca |
| `combattimento/8zzzzzr_reattivo.js` `rxWind` | 91, 99, 100 | tone ×2, whoosh | il nemico prepara il colpo; schivata perfetta; colpo a vuoto | combattimento | `avviso_nemico` |
| `combattimento/8zzzz_compagni.js` `pvRoll` | 53 | jingle | un tratto nuovo del compagno | ricompensa | manca |
| `combattimento/8zzz_scavo.js` `digDo` | 16, 19, 20, 21, 22, 25 | tone ×4, jingle ×3 | tre colpi di vanga, poi: grotta segreta, tesoro, monete, niente | raccolta | manca |
| `controller/8tz_controller.js` `padMove` | 136 | tone | il focus si sposta col controller | interfaccia | manca |
| `controller/8tz_controller.js` `padPress` | 146 | tone | pulsante premuto col controller | interfaccia | manca |
| `controller/8tz_controller.js` `padCapture` | 254 | tone | tasto riassegnato | interfaccia | manca |
| `corona/8zzr_corona.js` `crPick` | 150 | tone ×2 | scelta una scheggia della Corona | interfaccia | manca |
| `corona/8zzr_corona.js` `crGo` | 165 | tone | si entra in una scheggia: quattro note | mistero | manca |
| `corona/8zzr_corona.js` `crOnUi` | 182 | tone | il puntatore sfiora una scheggia | interfaccia | manca |
| `corona/8zzzzf_zaffiro.js` `menuNote` | 12 | tone | un avviso nel menu della Corona | rifiuto | manca |
| `corona/8zzzzh_corona80.js` `go` | 38 | jingle | riunite le sei schegge | mistero | manca |
| `corona/8zzzzh_corona80.js` `cuoreTick` | 75, 78 | tone, music | ondate del Cuore; appare l'Eco: brano boss | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `corona/8zzzzh_corona80.js` `cuoreWin` | 81 | jingle | vinto il Cuore della Corona | ricompensa | manca |
| `corona/8zzzzu_cuore89.js` `cu9Err` | 105 | tone | enigma sbagliato | rifiuto | manca |
| `corona/8zzzzu_cuore89.js` `F` | 109, 111 | jingle, tone | enigma risolto; si accende il centro della piazza | ricompensa | manca |
| `corona/8zzzzu_cuore89.js` `rub9Press` | 119 | tone | pietre del rubino | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `sme9Go` | 125 | tone ×2 | il sentiero di smeraldo appare | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `ame9Put` | 131 | tone | lastra di ametista posata | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `top9Tick` | 139 | tone | il topazio riporta l'eroe a un altro punto | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `zaf9Play` | 143 | tone | lo zaffiro suona la sequenza da ripetere | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `zaf9Press` | 144 | tone | il giocatore ripete la sequenza | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `cu9Tick` | 171 | tone | il diamante mostra i ponti veri | enigmi | manca |
| `corona/8zzzzu_cuore89.js` `cu9Take` | 179 | jingle | preso il Cuore | ricompensa | manca |
| `corona/8zzzzu_cuore89.js` `go` | 306 | jingle | il premio del Cuore | ricompensa | manca |
| `grafica/8zi_xrfp.js` `fpStrike` | 62 | whoosh | in realtà virtuale: il fendente a vuoto | combattimento | `fendente` |
| `natale/8zzzzzzzz_natale.js` `xmRefresh` | 95 | music | a Natale i brani cambiano: xm_* | musica | rifatti 3 brani su 112 |
| `natale/8zzzzzzzz_natale.js` `rnd` | 162 | jingle | i campanelli delle renne | mondo | manca |
| `natale/8zzzzzzzz_natale.js` `xmGift` | 172 | jingle | il regalo del giorno | ricompensa | manca |
| `natale/8zzzzzzzz_natale.js` `xmTrack` | 251, 252 | nz ×3 | i sonagli sopra i brani di Natale | motore | sostituito da tools/audio e dai file |
| `sistemi/8zzm_novita.js` `(file)` | 12 | tone | si chiede se uscire dal dungeon | interfaccia | manca |
| `sistemi/8zzm_novita.js` `mpSet` | 65 | music | la radio: brano scelto o automatico | musica | rifatti 3 brani su 112 |
| `sistemi/8zzm_novita.js` `mpSkip` | 66, 67 | music ×2 | la radio: brano successivo | musica | rifatti 3 brani su 112 |
| `sistemi/8zzm_novita.js` `alBuy` | 143, 144, 145 | tone ×2, jingle | comprato un animale dall'allevatore, o non si può | ricompensa | manca |
| `sistemi/8zzm_novita.js` `alTrain` | 146, 147 | tone ×2, jingle | compagno allenato o evoluto, o non si può | ricompensa | manca |
| `sistemi/8zzta_frasi.js` `set` | 120 | tone | cambia la frase del menu | interfaccia | manca |
| `sistemi/8zzzf_cavalli.js` `cavToggle` | 16 | tone, whoosh | in sella, a terra | bestie | manca |
| `sistemi/8zzzf_cavalli.js` `cavBuy` | 51 | tone, jingle | comprato un cavallo, o manca l'oro | ricompensa | manca |
| `sistemi/8zzzf_cavalli.js` `cavRace` | 64 | jingle | «3, 2, 1, via!» | mondo | manca |
| `sistemi/8zzzf_cavalli.js` `cavRaceTick` | 65, 66 | tone, jingle | una porta della corsa, l'arrivo, il primato | mondo | manca |
| `sistemi/8zzzh_eventi.js` `evHud` | 44 | jingle | abbattuto il drago dell'evento | ricompensa | manca |
| `sistemi/8zzzh_eventi.js` `evBuy` | 51, 52 | tone ×2 | mercante di passaggio: comprato, o manca l'oro | moneta | manca |
| `sistemi/8zzzi_scoperte.js` `dscCheck` | 19 | jingle | una pagina del diario delle scoperte | ricompensa | manca |
| `sistemi/8zzzk_mestieri.js` `mstGainXP` | 60 | jingle | sale il grado di un mestiere | ricompensa | manca |
| `sistemi/8zzzk_mestieri.js` `mstTry` | 63 | tone | ricetta provata senza risultato | rifiuto | manca |
| `sistemi/8zzzk_mestieri.js` `mstMake` | 67, 72, 76 | tone ×4 | si cucina, si distilla, si forgia | mestieri | manca |
| `sistemi/8zzzk_mestieri.js` `mstEat` | 84 | tone | mangiato o bevuto qualcosa | mestieri | manca |
| `sistemi/8zzzk_mestieri.js` `mstTemper` | 105, 107 | tone ×3 | arma temprata, o mancano materiali | mestieri | manca |
| `sistemi/8zzzk_mestieri.js` `mstSmelt` | 110 | tone | oggetto fuso | mestieri | manca |
| `sistemi/8zzzk_mestieri.js` `mstBuy` | 113 | tone ×2 | comprati ingredienti | moneta | manca |
| `sistemi/8zzzl_casa.js` `lavPost` | 25 | tone | scritto sulla lavagna di casa | interfaccia | manca |
| `sistemi/8zzzm_foto.js` `zn` | 39 | tone ×2 | lo scatto della macchina fotografica | interfaccia | manca |
| `sistemi/8zzzo_carte.js` `crtStart` | 45, 47 | tone ×2 | comincia una partita a carte | interfaccia | manca |
| `sistemi/8zzzo_carte.js` `crtPlay` | 49 | tone | una mano vinta, pari o persa | interfaccia | manca |
| `sistemi/8zzzo_carte.js` `crtEnd` | 57, 58 | jingle, tone | partita a carte vinta o persa | ricompensa | manca |
| `sistemi/8zzzo_carte.js` `crtBuy` | 60, 61 | tone ×2 | comprata una busta di carte | moneta | manca |
| `sistemi/8zzzp_incroci.js` `incStart` | 18, 19 | tone ×2, jingle | due compagni fanno un uovo, o non si può | bestie | manca |
| `sistemi/8zzzp_incroci.js` `incHatch` | 23 | jingle | nasce un incrocio | ricompensa | manca |
| `sistemi/8zzzv_sovrascrivi.js` `ovrAsk` | 26 | tone | si chiede se sovrascrivere il salvataggio | interfaccia | manca |
| `sistemi/8zzzv_sovrascrivi.js` `ovrStep2` | 37 | tone | seconda conferma | interfaccia | manca |
| `sistemi/8zzzy_eroe.js` `hxApply` | 65 | tone ×2 | aspetto dell'eroe confermato | interfaccia | manca |
| `sistemi/8zzzzn_dev3.js` `dv3World` | 95 | music ×2 | strumenti per sviluppatori: ascolta un brano | musica | rifatti 3 brani su 112 |
| `storia/8v_abominio.js` `elaraFree` | 42 | jingle | Elara è libera | mistero | manca |
| `storia/8v_abominio.js` `occTick` | 76, 81, 86, 93 | scream ×3, tone | lamenti delle anime; lo scudo di Malakar | voce | manca |
| `storia/8v_sfida.js` `eliteMk` | 23 | tone | un campione è allo stremo | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `storia/8x_dev.js` `devTry` | 26, 27 | jingle, tone | codice sviluppatore giusto o sbagliato | interfaccia | manca |
| `storia/8x_dev.js` `devErr` | 29 | tone | codice sbagliato | rifiuto | manca |
| `storia/8x_dev.js` `devSrvAuth` | 37 | jingle | sviluppatore riconosciuto dal server | interfaccia | manca |
| `storia/8x_dev.js` `devBackMenu` | 50 | music | tema del menu | musica | rifatti 3 brani su 112 |
| `storia/8y_film.js` `end` | 158 | music | finito un filmato torna il brano della zona | musica | rifatti 3 brani su 112 |
| `storia/8y_film.js` `filmDraw` | 183 | music | il brano di ogni scena dei filmati | musica | rifatti 3 brani su 112 |
| `storia/8y_film2.js` `fVworp` | 257 | vtone ×2 | la Cabina che appare e scompare | voce | manca |
| `storia/8y_film2.js` `playIntro` | 291 | music | finito il prologo torna il tema del menu | musica | rifatti 3 brani su 112 |
| `storia/8y_film2.js` `filmMenu` | 295 | music | rivisto un filmato torna il tema del menu | musica | rifatti 3 brani su 112 |
| `storia/8zc_prova.js` `btEnd` | 62 | jingle, tone | la prova: vinta o persa | ricompensa | manca |
| `storia/8ze_ricordo.js` `vvBell` | 99 | vtone ×3 | la campana di Vecchia Aldoria | mondo | manca |
| `storia/8ze_ricordo.js` `vvFog` | 103, 112, 124 | vvBell ×3, scream | rintocchi e urla nel ricordo di Vecchia Aldoria | mondo | manca |
| `storia/8zj_citta.js` `songStep` | 24, 26 | ins ×2 | la seconda voce dei brani della città | motore | sostituito da tools/audio e dai file |
| `storia/8zzzq_scelte.js` `stBoss` | 33 | tone | il boss si arrende | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `storia/8zzzq_scelte.js` `dilPick` | 57, 58, 61 | tone ×4 | mancano oro o pozioni per una scelta; scelta fatta | rifiuto | manca |
| `storia/8zzzq_scelte.js` `alGift` | 68 | tone | il dono di un boss risparmiato | moneta | manca |
| `storia/8zzzs_oltremare.js` `olShrine` | 106, 107, 108 | tone ×2, jingle | i custodi si svegliano; il sigillo è preso | mistero | manca |
| `storia/8zzzs_oltremare.js` `olSail` | 117 | tone | si salpa per Thalassa | mondo | manca |
| `storia/8zzzs_oltremare.js` `olReward` | 128 | jingle | la ricompensa di Thalassa | ricompensa | manca |
| `storia/8zzzs_oltremare.js` `olBuy` | 132 | tone ×2 | mercante di Thalassa | moneta | manca |
| `storia/8zzzu_thalassa2.js` `tavRead` | 38 | tone | letta una tavoletta | lettura | manca |
| `storia/8zzzu_thalassa2.js` `perReward` | 51, 58 | jingle, tone | presa la Perla; Scirocco difende il bottino | ricompensa | manca |
| `storia/8zzzu_thalassa2.js` `perAltar` | 65 | jingle | la Perla torna sull'altare | mistero | manca |
| `storia/8zzzx_thalassa3.js` `genGiungla50` | 110 | nz ×2 | «nz» qui è il rumore che genera la giungla | non suona | — |
| `storia/8zzzzs_atto2.js` `ins88Read` | 193 | tone | letta una Pietra della Memoria | lettura | manca |
| `storia/8zzzzs_atto2.js` `a2Reward` | 234 | jingle | finito l'Atto II | ricompensa | manca |
| `storia/8zzzzs_atto2.js` `boss88Tick` | 303, 307, 308, 312, 317, 319, 321 | music, tone ×7 | boss dell'Atto II: brano boss, fase nuova, campane, colpi speciali | boss | manca (c'è solo la musica a fasi di Grugnak) |
| `storia/8zzzzzu_atto1.js` `a1Adv` | 64, 65 | jingle, tone | avanza la storia dell'Atto I, si apre un dungeon | ricompensa | manca |
| `storia/8zzzzzu_atto1.js` `a1Line` | 93 | tone | il dungeon è ancora chiuso | rifiuto | manca |
| `storia/8zzzzzu_atto1.js` `a1CuTick` | 246 | tone | il ricordo di un cultista | mistero | manca |
| `storia/8zzzzzu_atto1.js` `a1CuRead` | 247 | tone | letto il ricordo di un cultista | lettura | manca |
| `storia/8zzzzzv_tolomino.js` `tolRead` | 43 | tone | un diario di Tolomino | lettura | manca |
| `storia/8zzzzzw_ciambellano.js` `ciambDevour` | 31 | scream | l'Abominio divora il Ciambellano | voce | manca |
| `storia/8zzzzzw_ciambellano.js` `newsShow` | 78 | tone | la gazzetta | lettura | manca |
| `storia/8zzzzzy_gazzetta.js` `newsRender` | 57 | tone | si sfoglia la gazzetta | lettura | manca |
| `storia/8zzzzzz_aldoria_fasi.js` `alLook` | 122 | tone | si guarda un luogo che è cambiato | lettura | manca |
| `storia/8zzzzzz_aldoria_fasi.js` `alStoria` | 170 | tone | Nonno Remo racconta | lettura | manca |
| `storia/8zzzzzz_aldoria_fasi.js` `alScava` | 242 | tone | si scava fra le macerie | mondo | manca |
| `storia/8zzzzzz_killerdragon.js` `kdRead` | 138 | tone | un indizio sul Killer Dragon | lettura | manca |
| `storia/8zzzzzz_killerdragon.js` `kdInizia` | 240 | jingle | comincia l'indagine | mistero | manca |
| `studio/8z_mondi.js` `mbOpen` | 25 | tone | si apre il Parco giochi | studio | manca |
| `studio/8z_mondi.js` `mbRevSend` | 118 | tone | recensione mandata | studio | manca |
| `studio/8z_mondi.js` `mbCopy` | 129 | tone | mondo copiato | studio | manca |
| `studio/8z_mondi.js` `msg` | 230 | jingle | mondo pubblicato | studio | manca |
| `studio/8z_mondi.js` `mcamShot` | 262 | tone | foto del mondo | studio | manca |
| `studio/8z_mondi.js` `mrecStart` | 271 | tone | comincia la registrazione | studio | manca |
| `studio/8_main1_studio.js` `edUse` | 335 | tone | usato un oggetto inventato | studio | manca |
| `studio/8_main1_studio.js` `edSound` | 352, 353, 354 | jingle ×4, tone ×6 | i nove suoni da mettere in una scena: gioia, mistero, allarme, tuono, campana, porta, moneta, magia, ruggito | studio | manca |
| `studio/8_main1_studio.js` `edDo` | 369, 371 | whoosh, music | azioni di un evento: teletrasporto, musica | studio | manca |
| `studio/8_main1_studio.js` `edQuestStart` | 386 | jingle | missione inventata: accettata | studio | manca |
| `studio/8_main1_studio.js` `edQuestAdvance` | 389, 390 | jingle ×2 | missione inventata: passo avanti | studio | manca |
| `studio/8_main1_studio.js` `edQuestComplete` | 394 | jingle | missione inventata: completata | studio | manca |
| `studio/8_main1_studio.js` `edDeliver` | 412 | tone | consegnato un oggetto | studio | manca |
| `studio/8_main1_studio.js` `edSell` | 454 | tone | venduto un oggetto inventato | studio | manca |
| `studio/8_main1_studio.js` `edSellB` | 455 | tone | venduto un oggetto dalla borsa | studio | manca |
| `studio/8_main1_studio.js` `edRefreshCond` | 494, 495, 496, 497, 499, 500, 502, 503, 505, 506, 507, 508 | tone ×9, jingle ×3, whoosh | raccolte, cartelli, note, gemme, leve, porte e trappole di un mondo inventato | studio | manca |
| `studio/8_main1_studio.js` `edRespawn` | 535 | tone | fulmine fra due nemici | studio | manca |
| `studio/8_main1_studio.js` `edBackToEditor` | 578 | music | dalla prova all'editor | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edEnd` | 585 | jingle | mondo finito | studio | manca |
| `studio/8_main1_studio.js` `edFail` | 589 | tone | mondo perso | studio | manca |
| `studio/8_main1_studio.js` `edEnter` | 609 | music | si entra nell'editor | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edOpenMap` | 614 | music | aperta una mappa nell'editor | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edUI` | 647 | music | musica della mappa accesa o spenta | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edExit` | 950 | music | si esce dall'editor | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edMapWin` | 1035 | music | scelta la musica di una mappa | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edBeep` | 1359 | ins | l'editor musicale: una nota | studio | manca |
| `studio/8_main1_studio.js` `edSongUp` | 1386 | music | l'editor musicale: brano cambiato | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edSongPlay` | 1392 | music | l'editor musicale: ascolta | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edSongStop` | 1393 | music | l'editor musicale: ferma | musica | rifatti 3 brani su 112 |
| `studio/8_main1_studio.js` `edRollDraw` | 1414 | edBeep | l'editor musicale: nota disegnata | studio | manca |
| `studio/8_main1_studio.js` `edCineDo` | 1441, 1454 | voice, music | scene inventate: voce, musica | studio | manca |
| `studio/8_main1_studio.js` `edCinePreview` | 1505 | tone | si apre l'anteprima di una scena | studio | manca |
| `tomorrow/8zk_unici.js` `uqHit` | 112, 115, 116, 119, 121, 144 | tone ×4, jingle ×2 | poteri degli oggetti unici: eco, schivata, seconda pelle, baluardo; pozioni vietate da un patto | combattimento | manca |
| `tomorrow/8zl_aperto.js` `owTake` | 137, 138 | tone, jingle | contratto accettato, o ce ne sono già tre | ricompensa | manca |
| `tomorrow/8zl_aperto.js` `owFail` | 142 | tone | contratto fallito | guerra | manca |
| `tomorrow/8zl_aperto.js` `owTurn` | 146, 152 | tone, jingle | contratto pagato | ricompensa | manca |
| `tomorrow/8zl_aperto.js` `owNext` | 157 | jingle | tappa del contratto raggiunta | ricompensa | manca |
| `tomorrow/8zl_aperto.js` `owWave` | 183 | tone | ondata di un assalto | guerra | manca |
| `tomorrow/8zl_aperto.js` `owEnter` | 192, 211 | tone ×2 | la bacheca dei contratti; arrivano rinforzi | guerra | manca |
| `tomorrow/8zl_aperto.js` `owSellRep` | 260 | tone | venduto un oggetto unico | moneta | manca |
| `tomorrow/8zl_aperto.js` `owMenu` | 298 | tone | il menu di Tomorrow | interfaccia | manca |
| `tomorrow/8zp_vivo.js` `twShrine` | 74 | jingle | acceso un santuario | ricompensa | manca |
| `tomorrow/8zp_vivo.js` `twCampTry` | 81, 83 | tone ×2 | si monta il campo, o ci sono nemici | mondo | manca |
| `tomorrow/8zp_vivo.js` `twCampBuild` | 87 | jingle | il campo è pronto | mondo | manca |
| `tomorrow/8zp_vivo.js` `go` | 95 | tone | si dorme al campo | mondo | manca |
| `tomorrow/8zp_vivo.js` `twCampCook` | 97 | jingle | un buon pasto | ricompensa | manca |
| `tomorrow/8zp_vivo.js` `twCampDown` | 98 | tone | smontato il campo | mondo | manca |
| `tomorrow/8zp_vivo.js` `twGemBuy` | 110, 111 | tone, jingle | comprata una gemma del ritorno | moneta | manca |
| `tomorrow/8zp_vivo.js` `twTeleport` | 113 | tone, jingle | si torna a casa con la gemma | mistero | manca |
| `tomorrow/8zp_vivo.js` `hum2` | 136 | music, tone | comincia una battaglia: brano guerra | guerra | manca |
| `tomorrow/8zp_vivo.js` `spawn` | 143, 144 | tone, jingle | il generale nemico; una nuova ondata | guerra | manca |
| `tomorrow/8zp_vivo.js` `twBatEnd` | 164, 166 | music, jingle | battaglia finita | guerra | manca |
| `tomorrow/8zw_regno.js` `twConqStart` | 40, 44 | tone, jingle | piantato lo stendardo, o manca l'oro | guerra | manca |
| `tomorrow/8zw_regno.js` `twConqDone` | 50 | jingle | regione conquistata | ricompensa | manca |
| `tomorrow/8zw_regno.js` `twGarTick` | 55 | tone | arrivano le guardie | guerra | manca |
| `tomorrow/8zw_regno.js` `twSetFound` | 99, 101 | tone, jingle | fondato un borgo, o manca l'oro | ricompensa | manca |
| `tomorrow/8zw_regno.js` `setBuy` | 104 | tone, jingle | costruito un edificio, o manca l'oro | ricompensa | manca |
| `tomorrow/8zw_regno.js` `facNew` | 119 | jingle | fondata una fazione | ricompensa | manca |
| `tomorrow/8zx_guerre.js` `asCheck` | 23 | tone | una fazione marcia su una regione | guerra | manca |
| `tomorrow/8zx_guerre.js` `asStart` | 29 | music | comincia l'assalto: brano guerra | musica | rifatti 3 brani su 112 |
| `tomorrow/8zx_guerre.js` `asTick` | 41 | tone | un'ondata dell'assalto | guerra | manca |
| `tomorrow/8zx_guerre.js` `asWin` | 43 | jingle, music | assalto respinto | guerra | manca |
| `tomorrow/8zx_guerre.js` `raidTick` | 64 | jingle | saccheggio riuscito | guerra | manca |
| `tomorrow/8zy_tw_film.js` `twFilmAgain` | 115 | music | rivisto il filmato torna il tema del menu | musica | rifatti 3 brani su 112 |
| `tomorrow/8zy_tw_film.js` `cimGive` | 134 | jingle | un cimelio | ricompensa | manca |
| `tomorrow/8zzb_editborgo.js` `sedClick` | 110, 111, 113, 114, 116, 117, 118, 119 | tone ×11 | si sposta, si gira, si toglie un edificio, o non ci sta | interfaccia | manca |
| `tomorrow/8zzc_gestione.js` `setFeed` | 73 | tone | portato cibo al borgo | interfaccia | manca |
| `tomorrow/8zzc_gestione.js` `setBuy` | 80, 81 | tone, jingle | costruito o migliorato un edificio | ricompensa | manca |
| `tomorrow/8zzd_editor2.js` `sedPayOK` | 23 | tone | mancano le risorse | rifiuto | manca |
| `tomorrow/8zzd_editor2.js` `sedPaintAt` | 36, 42, 43, 44, 45, 46 | tone ×7 | si posano strade, mura, porte, fontane, o non si può | interfaccia | manca |
| `tomorrow/8zze_esercito.js` `armyTrain` | 26, 27, 28 | tone ×2, jingle | addestrati soldati, o manca qualcosa | ricompensa | manca |
| `tomorrow/8zze_esercito.js` `armyFoe` | 37 | tone | la guarnigione resiste | guerra | manca |
| `tomorrow/8zzf_miniere.js` `mineTick` | 67 | tone | picconate del minatore | raccolta | manca |
| `tomorrow/8zzf_miniere.js` `add` | 75 | tone | minerale, pepita o gemma | raccolta | manca |
| `tomorrow/8zzf_miniere.js` `mineRelic` | 84 | jingle | trovato un reperto | ricompensa | manca |
| `tomorrow/8zzh_casa.js` `csDep` | 62 | tone | si apre il deposito | interfaccia | manca |
| `tomorrow/8zzh_casa.js` `csGold` | 67 | tone | oro messo o preso dal deposito | moneta | manca |
| `tomorrow/8zzh_casa.js` `csPut` | 68 | tone | oggetto messo nel deposito | interfaccia | manca |
| `tomorrow/8zzh_casa.js` `csTake` | 69 | tone | oggetto preso dal deposito | interfaccia | manca |
| `tomorrow/8zzh_casa.js` `csFound` | 81 | jingle | presa una casa | ricompensa | manca |
| `tomorrow/8zzh_casa.js` `csClick` | 93, 94, 95 | tone ×4 | si arreda la casa | interfaccia | manca |
| `tomorrow/8zzh_casa.js` `csSet` | 104 | music | cambia la musica di casa | musica | rifatti 3 brani su 112 |
| `tomorrow/8zzh_casa.js` `csMuraClick` | 155, 156 | tone ×2 | un pezzo di mura | interfaccia | manca |
| `tomorrow/8zzi_citta.js` `csFoundCost` | 30, 33 | tone, jingle | fondata una città, o manca qualcosa | ricompensa | manca |
| `tomorrow/8zzi_citta.js` `csSetCap` | 35 | tone | scelta la capitale | interfaccia | manca |
| `tomorrow/8zzi_citta.js` `csBuyMat` | 49 | tone ×2 | comprati materiali | moneta | manca |
| `tomorrow/8zzj_legna.js` `chopHit` | 14, 18 | tone ×2, jingle | colpi d'ascia; l'albero cade | raccolta | manca |
| `tomorrow/8zzk_viaggio.js` `wsHTML` | 18 | tone | la pietra del viaggio | mondo | manca |
| `tomorrow/8zzk_viaggio.js` `twGemBuy` | 20, 21 | tone, jingle | comprata una gemma del ritorno | moneta | manca |
| `tomorrow/8zzk_viaggio.js` `twTeleport` | 23 | tone, jingle | si torna a casa con la gemma | mistero | manca |
| `tomorrow/8zzn_fazione.js` `fzNo` | 19 | tone | manca il permesso della fazione | rifiuto | manca |
| `tomorrow/8zzn_fazione.js` `fzAct` | 60 | tone | un ordine alla fazione | interfaccia | manca |
| `tomorrow/8zzq_ordine.js` `csRing` | 57 | tone ×2 | cambia la cinta di mura | interfaccia | manca |
| `tomorrow/8zzza_cittadini.js` `citTax` | 32 | tone | cambiano le tasse | interfaccia | manca |
| `tomorrow/8zzzb_meteo.js` `wxHere` | 41 | tone ×2 | il tuono | tempo | manca |
| `tomorrow/8zzzc_carovane.js` `carGo` | 29, 32 | tone, jingle | parte una carovana, o manca l'oro | guerra | manca |
| `tomorrow/8zzzc_carovane.js` `carTick` | 42 | tone | la carovana è sotto attacco | guerra | manca |
| `tomorrow/8zzzc_carovane.js` `carFight` | 54 | jingle | la carovana è salva | ricompensa | manca |
| `tomorrow/8zzzd_blocchi.js` `blkPut` | 22, 24, 25, 26, 27 | tone ×5 | posato o tolto un blocco (più acuto se la pila è alta) | interfaccia | manca |
| `tomorrow/8zzze_assedi.js` `fzgFire` | 49 | tone, whoosh | il trabucco lancia | guerra | manca |
| `tomorrow/8zzze_assedi.js` `fzgFix` | 52, 53 | tone ×2 | riparata una breccia | guerra | manca |
| `tomorrow/8zzzr_bacheca.js` `bacSend` | 17 | jingle | una missione della bacheca è compiuta | ricompensa | manca |
| `tomorrow/8zzzr_bacheca.js` `bacPost` | 23 | tone | manca l'oro per il premio | rifiuto | manca |
| `tomorrow/8zzzr_bacheca.js` `bacDone` | 25 | tone | mancano le risorse da consegnare | rifiuto | manca |
| `tomorrow/8zz_borghi.js` `lfTick` | 215 | tone | un abitante rientra e chiude la porta | mondo | manca |
| `voxeliaverse/8zzzzw_riva.js` `vvPorta` | 34, 36 | tone ×2 | una porta del Voxeliaverse, chiusa o aperta | mistero | manca |
| `voxeliaverse/8zzzzx_realta.js` `dopo` | 161 | tone | avanza la storia di una realtà | lettura | manca |
| `voxeliaverse/8zzzzx_realta.js` `vvOggetto` | 166 | tone | raccolto un oggetto di una realtà | raccolta | manca |
| `voxeliaverse/8zzzzx_realta.js` `vvLeggi` | 168 | tone | si legge un luogo | lettura | manca |
| `voxeliaverse/8zzzzy_filmati.js` `vvC_` | 84 | music | rivisto un filmato torna il tema del menu | musica | rifatti 3 brani su 112 |
<!-- inventario: fine -->
