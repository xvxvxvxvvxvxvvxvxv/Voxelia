# Modelli a voxel

Qui i modelli si scolpiscono in JavaScript e si cuociono in mesh per Godot. Un voxel è 5 cm, una casella 32 voxel. `x` va a est, `y` in alto,
`z` a sud.

```
node godot/tools/voxel/cuoci.mjs                tutti i modelli (circa 930, mezzo minuto)
node godot/tools/voxel/cuoci.mjs casa,fontana   solo quelli con una di queste parole nel nome
node --test godot/tools/voxel/voxel.test.mjs    le prove (fanno parte di prova.mjs)
```

| File | Compito |
|---|---|
| `griglia.mjs` | La griglia, gli inchiostri (colore + materia + bagliore) e i numeri dei materiali |
| `blocchi.mjs` | Dai blocchi dell'originale ai voxel: stessa sagoma, con materia, bordi e particolari |
| `modelli/stanze.mjs` | I gusci degli interni: stile (`STYLES`), che cosa sta sui muri alti (`ROOMS`, una lettera per casella), passaggi |
| `modelli/{mobili,botteghe,palazzo,pezzi,corte}.mjs` | Gli arredi degli interni, i pezzi con cui si fanno, il re e il ciambellano |
| `modelli/` | Quello che è rifatto da zero: edifici, borgo, natura, arredi, terreno, oggetti, goblin, Tana; `eroe` (corpo, capelli, barbe, mantello, zaini), `guardaroba` (elmi e corazze) e `armi` (armi in mano e scudi) |
| `mesh.mjs` | Solo le facce che si vedono, quelle uguali unite, occlusione nei vertici |
| `pacco.mjs`, `importa_mesh.gd` | Il passaggio a Godot: risorse `VoxelModel` in `resources/voxel/` (fuori dal repository) |
| `capitoli/` | I modelli della storia, un file per luogo (`models({ add, many, data, model, make })`), elencati in `indice.mjs` |
| `catalogo.mjs` | L'elenco: nome del modello e funzione che lo costruisce |

**Aggiungere un modello**: una funzione in `modelli/` che riempie una griglia, una riga in `catalogo.mjs`, `cuoci.mjs`, poi una foto da vicino.

- Ogni voxel appartiene a **un solo pezzo**: vince l'ultimo messo. Niente facce sullo stesso piano, niente pezzi che si attraversano.
- Le parti che si muovono (`hd`, `bd`, `al`, `ar`, `ll`, `lr`) si cuociono separate, ognuna misurata dal suo perno.
- La materia è un numero che lo shader conosce (`MATERIAL`): non si dipinge il riflesso nel colore. La 19 è il taglio della roccia, e il suo colore lo
  decide la regione.
- **Interni**: un arredo sta intorno all'origine, il davanti a sud, dentro le sue caselle (`piece(larghezza, profondità)`); quale codice dell'originale vuole
  quale arredo lo dice `scripts/world/interior_builder.gd`. Tra la casella e il muro ci sono 4 voxel per zoccoli, tende e mensole: ci entrano solo i pezzi
  murati (`BUILT_IN` nel catalogo: camini, forgia, troni, altare), e lì il muro gli fa posto.
  Per guardarli: `foto.mjs in_castle --senza-interfaccia --larghezza=9 --casella=7x2`.
- L'eroe è a **strati** che non hanno mai un voxel in comune: il posto di ognuno è scritto in cima a `modelli/eroe.mjs`, e `eroe.test.mjs` prova tutte le
  combinazioni. Pelle, capelli, occhi, stoffe e rarità sono **tinte** (`dyed(DYE.…)`): il voxel porta solo la sfumatura, il colore lo mette `HeroFigure`.
- Per guardarlo: `foto.mjs guardaroba --eroe=w:axe:2+c:robe:1+hs:2` (come si scrive è in cima a `scripts/art/wardrobe_sheet.gd`).
