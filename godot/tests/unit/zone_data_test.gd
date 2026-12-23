extends TestCase
## La zona di Aldoria letta dai dati e il terreno a mattonelle.


func test_aldoria_si_legge_dai_dati() -> void:
	var zone: ZoneData = ZoneData.from_file("town")
	assert_eq(zone.grid.size, 72)
	assert_eq(zone.title, "Aldoria, la Città")
	assert_eq(zone.spawn, Vector2i(35, 43))
	assert_eq(zone.buildings.size(), 24)
	assert_eq(zone.entities.size(), 91)
	assert_true(TileGrid.is_walkable(zone.grid.at(35, 43)), "si nasce su una casella libera")
	assert_eq(zone.grid.at(5, 66), TileGrid.Tile.WATER, "il fiume a sud")
	assert_eq(zone.grid.decor[33 * 72 + 23], "l", "il lampione fuori dalla piazza")


func test_un_edificio_ha_pianta_porta_e_destinazione() -> void:
	var bakery: ZoneData.Building = ZoneData.from_file("town").buildings[12]
	assert_eq(bakery.footprint, Rect2i(19, 26, 5, 4))
	assert_eq(bakery.leads_to, "in_panetteria")
	assert_eq(bakery.door_x, 21)


func test_un_personaggio_ha_nome_posto_e_modello() -> void:
	for who: ZoneData.Entity in ZoneData.from_file("town").entities:
		if who.title == "Mercante Ugo":
			assert_eq(who.kind, "npc")
			assert_eq(who.at, Vector2(47.5, 30.5))
			assert_eq(who.model, "personaggi/ugo_town")
			return
	assert_true(false, "Ugo non c'è")


func test_ogni_combinazione_di_angoli_ha_un_pezzo_e_un_giro() -> void:
	for mask: int in 16:
		var piece: Vector2i = CornerTiles.piece_for(mask)
		assert_true(piece.x == 0 or piece.x in CornerTiles.BASES, "maschera %d" % mask)
		assert_eq(CornerTiles.turned(piece.x, piece.y), mask, "maschera %d" % mask)


func test_girare_un_angolo_lo_sposta_in_senso_orario() -> void:
	assert_eq(CornerTiles.turned(CornerTiles.NORTH_WEST, 1), CornerTiles.NORTH_EAST)
	assert_eq(CornerTiles.turned(CornerTiles.SOUTH_WEST, 1), CornerTiles.NORTH_WEST)


## La mattonella (0, 0) sta fra le caselle (0, 0) e (1, 1).
func test_la_maschera_guarda_le_quattro_caselle_intorno() -> void:
	var cells: PackedByteArray = [1, 0, 0, 1]
	assert_eq(CornerTiles.mask_at(cells, 2, 0, 0), CornerTiles.NORTH_WEST | CornerTiles.SOUTH_EAST)
	assert_eq(CornerTiles.mask_at(cells, 2, -1, -1), 15, "fuori dalla mappa vale la casella più vicina")


func test_ogni_cosa_di_aldoria_ha_un_modello() -> void:
	var missing: PackedStringArray = []
	for path: String in ZoneBuilder.model_paths(ZoneData.from_file("town")):
		if not ResourceLoader.exists(VoxelModel.path_of(path)):
			missing.append(path)
	assert_eq(missing, PackedStringArray())
