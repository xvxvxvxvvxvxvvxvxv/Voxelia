# Licenze dell'audio

Tutto quello che si sente è stato assemblato per Voxelia da `tools/audio/`. Melodie e temi sono di Voxelia; `audio/originale/` è il gioco originale registrato.
I campioni di partenza sono tutti **CC0 1.0** (pubblico dominio): si possono usare anche in un gioco a pagamento e senza citare nessuno. Li citiamo lo stesso.
I campioni grezzi non stanno nel repository: `tools/audio/campioni.json` ha l'elenco, la grandezza e l'impronta sha256 di ognuno, e `rifai.mjs` li riscarica.

## Strumenti

| Raccolta | Autori | Licenza | Versione | Strumenti usati |
|---|---|---|---|---|
| [VSCO 2 Community Edition](https://github.com/sgossner/VSCO-2-CE) | Versilian Studios: Sam Gossner, Simon Dalzell. Taglio dei campioni: Elan Hickler (Soundemote) | CC0 1.0 | `440300901dfe9275fd84e0b7763af1f8443ae62e` | archi, arpa, legni, ottoni |
| [Versilian Community Sample Library](https://github.com/sgossner/VCSL) | Versilian Studios LLC (Sam Gossner) e chi ha contribuito alla raccolta | CC0 1.0 | `c1ea7bcc3c7309650ab0da9d15c9cd1fbc4a4c7e` | flauto dolce, strumstick, organo, percussioni, campane, glockenspiel |

## Rumori

| Raccolta | Autore | Licenza | Pagina | Suoni in cui compare |
|---|---|---|---|---|
| 50 RPG sound effects | Kenney | CC0 1.0 | [opengameart.org](https://opengameart.org/content/50-rpg-sound-effects) | `colpo_carne`, `colpo_legno`, `affondo`, `capriola`, `eroe_colpito`, `passo_pietra`, `passo_erba`, `morte_nemico` |
| 100 CC0 SFX | rubberduck | CC0 1.0 | [opengameart.org](https://opengameart.org/content/100-cc0-sfx) | `colpo_carne`, `colpo_legno`, `colpo_metallo`, `critico`, `colpo_caricato`, `colpo_perfetto`, `parata`, `eroe_colpito`, `pozione`, `morte_nemico` |
| 80 CC0 RPG SFX | rubberduck | CC0 1.0 | [opengameart.org](https://opengameart.org/content/80-cc0-rpg-sfx) | `fendente`, `colpo_carne`, `colpo_legno`, `colpo_caricato`, `arco`, `magia` |
| 20 Sword Sound Effects (Attacks and Clashes), attacchi | StarNinjas | CC0 1.0 | [opengameart.org](https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes) | `fendente_pesante` |
| 20 Sword Sound Effects (Attacks and Clashes), scontri | StarNinjas | CC0 1.0 | [opengameart.org](https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes) | `colpo_metallo`, `critico`, `parata` |
| RPG Sound Pack | artisticdude | CC0 1.0 | [opengameart.org](https://opengameart.org/content/rpg-sound-pack) | `affondo`, `avviso_nemico`, `eroe_colpito`, `pozione`, `passo_pietra`, `morte_nemico` |
| Swishes Sound Pack | artisticdude | CC0 1.0 | [opengameart.org](https://opengameart.org/content/swishes-sound-pack) | `fendente`, `fendente_pesante` |
| Different steps on wood, stone, leaves, gravel and mud | TinyWorlds | CC0 1.0 | [opengameart.org](https://opengameart.org/content/different-steps-on-wood-stone-leaves-gravel-and-mud) | `passo_pietra`, `passo_erba` |

StarNinjas scrive che un ringraziamento è gradito: va messo nei titoli di coda del gioco.

## Programmi

Servono solo a chi rifà i file: non entrano nel gioco.

| Pacchetto | A cosa serve | Licenza |
|---|---|---|
| wasm-media-encoders 0.7.0 | scrive gli OGG (libvorbis compilata in WebAssembly) | MIT; libvorbis e libogg BSD-3-Clause |
| @wasm-audio-decoders/ogg-vorbis 0.1.20, @wasm-audio-decoders/common 9.0.7 | rilegge gli OGG per misurarli | MIT; libvorbis BSD-3-Clause |
| codec-parser 2.5.0 | dipendenza del lettore | LGPL-3.0-or-later |
| simple-yenc 1.0.4 | dipendenza del lettore | MIT |
| @eshaz/web-worker 1.2.2 | dipendenza del lettore | Apache-2.0 |
| @swc/helpers | dipendenza del codificatore | Apache-2.0 |
