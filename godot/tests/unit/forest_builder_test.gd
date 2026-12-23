extends TestCase
## La Foresta di Elmwood costruita dai codici dell'originale: una lettera dice cosa c'è, una cifra che terreno ha sotto.


func test_un_codice_dice_cosa_e_e_che_terreno_ha_sotto() -> void:
	assert_eq(ForestBuilder.thing_of("₪P"), "P")
	assert_eq(ForestBuilder.soil_of("₪P"), "")
	assert_eq(ForestBuilder.thing_of("₪g4"), "g")
	assert_eq(ForestBuilder.soil_of("₪g4"), "4")
	assert_eq(ForestBuilder.thing_of("₪3"), "", "solo muschio")
	assert_eq(ForestBuilder.soil_of("₪3"), "3")
	assert_eq(ForestBuilder.thing_of("₪E43"), "E")
	assert_eq(ForestBuilder.soil_of("₪E4"), "", "la cifra della Grande Quercia è il pezzo, non il terreno")
	assert_eq(ForestBuilder.soil_of("₪E43"), "3")
	assert_eq(ForestBuilder.thing_of("~"), "~", "il ponte")


func test_ogni_cosa_della_foresta_ha_un_modello() -> void:
	var missing: PackedStringArray = []
	for path: String in ZoneBuilder.model_paths(ZoneData.from_file("forest")):
		if not ResourceLoader.exists(VoxelModel.path_of(path)):
			missing.append(path)
	assert_eq(missing, PackedStringArray())


func test_nessun_codice_della_foresta_resta_senza_disegno() -> void:
	var zone: ZoneData = ZoneData.from_file("forest")
	var unknown: PackedStringArray = []
	for cell: int in zone.grid.decor.size():
		var thing: String = ForestBuilder.thing_of(zone.grid.decor[cell])
		if thing != "" and not ForestBuilder.knows(thing) and not thing in unknown:
			unknown.append(thing)
	assert_eq(unknown, PackedStringArray())


## Dove l'originale ferma il passo si deve vedere qualcosa: un muro invisibile è il difetto peggiore di una mappa.
func test_ogni_casella_che_ferma_ha_qualcosa_sopra() -> void:
	var zone: ZoneData = ZoneData.from_file("forest")
	var bare: PackedStringArray = []
	for cell: int in zone.grid.terrain.size():
		var tile: int = zone.grid.terrain[cell]
		if tile in [TileGrid.Tile.WALL, TileGrid.Tile.DECOR] and ForestBuilder.thing_of(zone.grid.decor[cell]) == "":
			bare.append("%d,%d" % [cell % zone.grid.size, floori(cell / float(zone.grid.size))])
	assert_eq(bare, PackedStringArray())


func test_ogni_luogo_ha_il_suo_costruttore() -> void:
	assert_true(ZoneBuilder.of(ZoneData.from_file("forest")) is ForestBuilder)
	assert_true(ZoneBuilder.of(ZoneData.from_file("town")) is TownBuilder)
