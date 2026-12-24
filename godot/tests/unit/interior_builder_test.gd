extends TestCase
## Gli interni costruiti dai codici dell'originale: ogni stanza raggiungibile dalla città deve essere piena, leggibile e senza pezzi che si attraversano.

## Le cose che vanno una dentro l'altra apposta: il paletto e la sua staccionata, la porta della cella nella fila di sbarre.
const JOINED: PackedStringArray = ["serraglio/paletto", "serraglio/staccionata", "cella/sbarre", "cella/porta", "cella/stipite"]


func test_ogni_stanza_della_citta_ha_il_suo_costruttore() -> void:
	for id: String in InteriorBuilder.ids():
		assert_true(ZoneBuilder.of(ZoneData.from_file(id)) is InteriorBuilder, id)
	for id: String in ["in_castle", "in_smith", "in_tavern", "in_temple", "in_alch", "in_stanza4", "cas_cripta"]:
		assert_true(id in InteriorBuilder.ids(), id)
	assert_eq(InteriorBuilder.ids().size(), 44)


func test_ogni_cosa_degli_interni_ha_un_modello() -> void:
	var missing: PackedStringArray = []
	for id: String in InteriorBuilder.ids():
		for path: String in ZoneBuilder.model_paths(ZoneData.from_file(id)):
			if not ResourceLoader.exists(VoxelModel.path_of(path)) and not path in missing:
				missing.append(path)
	assert_eq(missing, PackedStringArray())


func test_ogni_casella_che_ferma_ha_un_arredo_sopra() -> void:
	var bare: PackedStringArray = []
	for id: String in InteriorBuilder.ids():
		var zone: ZoneData = ZoneData.from_file(id)
		var builder: InteriorBuilder = ZoneBuilder.of(zone)
		var covered: Dictionary[Vector2i, bool] = {}
		for thing: InteriorBuilder.Furnishing in builder.furnishings:
			for y: int in thing.cells.size.y:
				for x: int in thing.cells.size.x:
					covered[thing.cells.position + Vector2i(x, y)] = true
		for y: int in zone.grid.size:
			for x: int in zone.grid.size:
				if zone.grid.at(x, y) == TileGrid.Tile.DECOR and not covered.has(Vector2i(x, y)):
					bare.append("%s %d,%d «%s»" % [id, x, y, zone.grid.decor[zone.grid.index(Vector2i(x, y))]])
	assert_eq(bare, PackedStringArray())


## Un arredo che riempie appena la casella lascia un muro invisibile: deve coprirne almeno un terzo per lato.
func test_gli_arredi_riempiono_le_loro_caselle_e_non_si_attraversano() -> void:
	var wrong: PackedStringArray = []
	for id: String in InteriorBuilder.ids():
		var builder: InteriorBuilder = ZoneBuilder.of(ZoneData.from_file(id))
		var boxes: Array[AABB] = []
		var names: PackedStringArray = []
		for thing: InteriorBuilder.Furnishing in builder.furnishings:
			var bounds: AABB = thing.place * _bounds(thing.model)
			# Mezzo voxel di margine: due mobili accostati si toccano, non si attraversano.
			bounds = bounds.grow(-VoxelModel.VOXEL * 0.45)
			var cells := AABB(Vector3(thing.cells.position.x, 0.0, thing.cells.position.y) * VoxelModel.TILE, Vector3(thing.cells.size.x, 3.0, thing.cells.size.y) * VoxelModel.TILE)
			# Verso il muro ci sono quattro voxel in più, oltre la casella.
			if not cells.grow(VoxelModel.VOXEL * 4.0).encloses(AABB(Vector3(bounds.position.x, 0.1, bounds.position.z), Vector3(bounds.size.x, 0.1, bounds.size.z))):
				wrong.append("%s: %s esce dalle sue caselle" % [id, thing.model])
			for i: int in boxes.size():
				if boxes[i].intersects(bounds) and not (names[i] in JOINED and thing.model in JOINED):
					wrong.append("%s: %s dentro %s" % [id, thing.model, names[i]])
			boxes.append(bounds)
			names.append(thing.model)
	assert_eq(wrong, PackedStringArray())


func test_i_mobili_guardano_la_stanza() -> void:
	var castle: InteriorBuilder = ZoneBuilder.of(ZoneData.from_file("in_castle"))
	for thing: InteriorBuilder.Furnishing in castle.furnishings:
		if thing.model == "castello/consolle":
			assert_eq(thing.quarters, 1 if thing.cells.position.x == 1 else 3, "a ovest guarda a est, a est guarda a ovest")
		elif thing.model == "castello/troni":
			assert_eq(thing.cells, Rect2i(7, 1, 2, 1), "i due troni sono un pezzo solo")
			assert_eq(thing.quarters, 0)


## Dai lati bassi guarda la camera: lì un mobile alto coprirebbe la stanza.
func test_verso_chi_guarda_niente_di_piu_alto_di_un_uomo_e_mezzo() -> void:
	var tall: PackedStringArray = []
	for id: String in InteriorBuilder.ids():
		var builder: InteriorBuilder = ZoneBuilder.of(ZoneData.from_file(id))
		for thing: InteriorBuilder.Furnishing in builder.furnishings:
			var is_seen_from_behind: bool = thing.cells.end.x == builder.floor_area.end.x and thing.cells.position.y > builder.floor_area.position.y or thing.cells.end.y == builder.floor_area.end.y
			var height: float = _bounds(thing.model).end.y
			if is_seen_from_behind and height > 2.701:
				tall.append("%s: %s, %.2f m" % [id, thing.model, height])
	assert_eq(tall, PackedStringArray())


func test_porte_e_scale_sono_dove_dicono_i_dati() -> void:
	var zone: ZoneData = ZoneData.from_file("in_castle")
	var ways: Dictionary[String, String] = {}
	for who: ZoneData.Entity in zone.entities:
		if who.kind == ZoneData.PASSAGE:
			ways[who.title] = "%s %s %s" % [who.state, who.face, who.leads_to]
	assert_eq(ways["Galleria dei Ritratti"], "door w cas_galleria")
	assert_eq(ways["Sala del Consiglio"], "door e cas_consiglio")
	assert_eq(ways["Scala · appartamenti reali"], "up e cas_appartamenti")
	assert_eq(ways["Esci: Aldoria"], "exit s town", "l'uscita sta sempre a sud")


func test_chi_abita_la_stanza_mostra_la_faccia() -> void:
	for id: String in InteriorBuilder.ids():
		var zone: ZoneData = ZoneData.from_file(id)
		var builder: InteriorBuilder = ZoneBuilder.of(zone)
		for who: ZoneData.Entity in zone.entities:
			if who.model != "":
				var away: float = absf(wrapf(builder.facing_of(who) - deg_to_rad(InteriorBuilder.VIEW_YAW), -PI, PI))
				assert_true(away <= deg_to_rad(InteriorBuilder.MOST_AWAY) + 0.01, "%s in %s dà le spalle" % [who.title, id])


## Chi entra non si ritrova dentro un mobile, addosso a qualcuno o nel muro.
func test_chi_entra_trova_posto_accanto_alla_porta() -> void:
	for id: String in InteriorBuilder.ids():
		var zone: ZoneData = ZoneData.from_file(id)
		var builder: InteriorBuilder = ZoneBuilder.of(zone)
		assert_true(builder.wall_height > 2.0, "%s ha i muri di fondo" % id)
		for way: ZoneData.Entity in zone.entities:
			if way.kind != ZoneData.PASSAGE:
				continue
			var spot: Vector2 = builder.threshold_of(way)
			var cell := Vector2i(spot.floor())
			assert_true(spot != way.at and zone.grid.at(cell.x, cell.y) in [TileGrid.Tile.FLOOR, TileGrid.Tile.PATH, TileGrid.Tile.CARPET], "%s: da «%s» non si entra" % [id, way.title])
			for who: ZoneData.Entity in zone.entities:
				assert_true(who.at.distance_to(spot) > 0.75, "%s: davanti a «%s» c'è già %s" % [id, way.title, who.title])


func test_la_luce_dice_che_stanza_e() -> void:
	assert_true(RoomLight.of("cas_cripta").is_dark)
	assert_true(RoomLight.of("tav_cantina").is_dark)
	assert_true(not RoomLight.of("in_temple").is_dark)
	assert_true(RoomLight.of("in_temple").sun_energy > RoomLight.of("in_smith").sun_energy)


static func _bounds(model_name: String) -> AABB:
	var model: VoxelModel = VoxelModel.named(model_name)
	var bounds := AABB()
	for part: StringName in model.parts:
		var piece: AABB = model.parts[part].get_aabb()
		piece.position += model.pivots.get(part, Vector3.ZERO) as Vector3
		bounds = piece if bounds.size == Vector3.ZERO else bounds.merge(piece)
	return bounds
