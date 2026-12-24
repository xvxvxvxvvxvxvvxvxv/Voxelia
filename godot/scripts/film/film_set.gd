class_name FilmSet
extends Node3D
## Un luogo dei filmati, montato una volta e riusato da tutte le scene che ci passano. Le zone che hanno già un costruttore sono quelle vere;
## città vecchia, deserto e picchi sono un pezzo di scenario alle stesse coordinate, finché non arriva la loro zona.

const TILE: float = VoxelModel.TILE
const MAP: String = "mappa"
## Dopo quanti piani c'è il signore del dungeon.
const LAIR_FLOOR: int = 3
## Intorno al signore, in caselle: lo spazio sgombro, e fra quali distanze si accendono le rune.
const BARE: float = 6.0
const RUNES := Vector2(1.9, 2.9)
## Quanta campagna si vede oltre il bordo di una zona, in metri.
const OUTSKIRTS: float = 60.0
const HORIZON: float = 900.0
## Le case della città vecchia: edificio di Aldoria, angolo in caselle. Quelle a sud si diradano dove passa la telecamera.
const OLD_HOUSES: Array = [
	[12, 66, 15], [4, 71, 15], [13, 76, 15], [11, 82, 15], [19, 87, 15], [9, 93, 15], [20, 98, 15],
	[21, 85, 23], [5, 91, 23], [12, 97, 23], [11, 68, 24], [13, 88, 10], [20, 79, 10], [4, 72, 10],
]
## Che cosa è rimasto per strada: modello, posto in caselle, gradi.
const OLD_STREET: Array = [
	["arredi/crate_0", 79.3, 19.6, 24.0], ["arredi/crate_1", 80.1, 19.3, -12.0], ["arredi/barrel_0", 83.6, 22.4, 0.0], ["arredi/lamp", 78.4, 19.2, 0.0], ["arredi/lamp", 87.6, 19.2, 0.0],
	["arredi/lamp", 83.2, 23.0, 0.0], ["arredi/sack", 85.9, 19.4, 40.0], ["arredi/hay", 91.4, 19.3, 10.0], ["arredi/well", 75.6, 23.6, 0.0], ["arredi/barrel_1", 73.6, 19.3, 0.0],
	["arredi/smallStall_1", 81.4, 23.5, 180.0], ["arredi/crate_2", 90.2, 22.6, 63.0], ["natura/albero_2", 78.2, 25.4, 0.0], ["natura/albero_0", 73.2, 26.6, 120.0],
]
const DESERT: Array = [
	["film/colonna_0", 40.6, 41.2, 0.0], ["film/colonna_1", 42.9, 39.6, 30.0], ["film/colonna_1", 37.6, 43.8, 75.0], ["film/colonna_0", 47.6, 38.4, 0.0], ["film/palma_0", 50.2, 42.6, 0.0], ["film/palma_1", 51.6, 41.1, 80.0],
	["film/palma_1", 36.2, 40.2, 200.0], ["film/duna_0", 53.0, 36.0, 10.0], ["film/duna_2", 34.0, 33.0, -14.0], ["film/duna_1", 45.0, 32.5, 6.0], ["film/duna_1", 56.0, 47.5, 100.0], ["film/duna_0", 32.0, 48.0, 80.0],
	["film/duna_2", 60.0, 29.0, 24.0], ["film/duna_0", 24.0, 40.0, -8.0], ["film/piramide", 38.0, 3.0, 0.0], ["film/piramide", 62.0, -14.0, 0.0],
]
const PEAKS: Array = [
	["film/pino_0", 20.8, 23.8, 0.0], ["film/pino_1", 31.0, 24.6, 60.0], ["film/pino_2", 17.8, 26.6, 0.0], ["film/pino_0", 33.6, 21.6, 170.0], ["film/pino_1", 28.6, 20.2, 90.0], ["film/pino_2", 22.6, 19.0, 45.0],
	["film/pino_1", 15.4, 21.4, 20.0], ["film/pino_0", 36.4, 26.4, 300.0], ["film/ghiaccio_0", 21.8, 26.9, 0.0], ["film/ghiaccio_1", 29.4, 25.4, 70.0], ["film/ghiaccio_1", 24.6, 21.4, 0.0], ["film/roccia_0", 30.8, 28.8, 0.0],
	["film/roccia_1", 19.4, 29.4, 90.0], ["film/roccia_2", 27.2, 22.4, 0.0], ["film/monte_0", 10.0, -34.0, 0.0], ["film/monte_1", 44.0, -46.0, 90.0], ["film/monte_2", -26.0, -12.0, 0.0], ["film/monte_0", 78.0, -18.0, 180.0], ["film/monte_2", 26.0, -78.0, 40.0],
]

var place: String
## Gli abitanti fermi, col loro identificativo: qualche scena ne nasconde qualcuno.
var people: Array[VoxelFigure] = []
var ids: PackedStringArray = []
## Le luci fisse: [posto, raggio, colore, forza].
var lamps: Array[Array] = []
var soil: Image
var extent: float = 0.0
## Da dove partono le posizioni delle comparse, in caselle: nella sala di un signore, da lui.
var origin := Vector2.ZERO
var is_indoors: bool = false
var _batch := ModelBatch.new()


## Il luogo di una scena. Le scene con lo stesso nome usano lo stesso scenario.
static func place_of(scene: FilmScene) -> String:
	if not scene.lair.is_empty():
		return FilmScene.LAIR + scene.lair
	return scene.zone if not scene.zone.is_empty() else scene.backdrop


func _init(where: String) -> void:
	place = where
	name = where.validate_node_name()
	if where.begins_with(FilmScene.LAIR):
		_build_lair()
		return
	match where:
		"vecchia":
			_build_old_quarter()
		"desert":
			_build_wild("film/sabbia_", 4, Rect2i(28, 28, 34, 26), DESERT, Color("c9a262"))
		"peaks":
			_build_wild("film/neve_", 4, Rect2i(10, 12, 32, 26), PEAKS, Color("dfe8f2"))
		MAP:
			is_indoors = true
		_:
			_build_zone(where)


## Mostra o nasconde gli abitanti per una scena. «*» li toglie tutti.
func hide_people(hidden: Array[String]) -> void:
	for i: int in people.size():
		people[i].visible = not ("*" in hidden or ids[i] in hidden)


func _build_zone(zone_id: String) -> void:
	var zone: ZoneData = ZoneData.from_file(zone_id)
	var builder: ZoneBuilder = ZoneBuilder.of(zone)
	if builder == null:
		return
	builder.build(self)
	lamps = builder.lights
	soil = builder.soil_tint()
	extent = zone.grid.size * TILE
	is_indoors = ZoneData.is_interior(zone_id)
	# Il costruttore aggiunge le figure nell'ordine dei dati: così si ritrova chi è chi.
	for child: Node in get_children():
		if child is VoxelFigure:
			people.append(child as VoxelFigure)
	for who: ZoneData.Entity in zone.entities:
		if who.model != "" and who.kind != ZoneData.ENEMY:
			ids.append(who.data.get("nid", "") as String)
	if not is_indoors:
		_add_outskirts()


## Oltre il bordo della mappa: prato fino all'orizzonte, alberi radi, monti lontani. Dal banco non si vedeva, dalla strada sì.
func _add_outskirts() -> void:
	_add_land(Rect2(0.0, 0.0, extent, extent), Color("6d8a4a"))
	var dice := SeededRandom.from_text("film:" + place)
	for i: int in 190:
		var angle: float = dice.next() * TAU
		var out := Vector2.from_angle(angle)
		var edge: float = extent * 0.5 / maxf(absf(out.x), absf(out.y))
		var at: Vector2 = Vector2.ONE * extent * 0.5 + out * (edge + 5.0 + dice.next() * OUTSKIRTS)
		_put("natura/albero_%d" % dice.index(4), at / TILE, dice.next() * 360.0, 0.9 + dice.next() * 0.5)
	for i: int in 9:
		var at: Vector2 = Vector2.ONE * extent * 0.5 + Vector2.from_angle(-PI * 0.95 + i * PI * 0.1125) * (330.0 + 60.0 * dice.next())
		_put("film/monte_%d" % (i % 3), at / TILE, i * 70.0, 2.2 + dice.next())
	var before: int = get_child_count()
	_batch.build(self)
	# Così lontano le ombre non si vedono, e costano come tutta la piazza.
	for far: Node in get_children().slice(before):
		for piece: Node in [far] + far.find_children("*", "GeometryInstance3D", true, false):
			if piece is GeometryInstance3D:
				(piece as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Una cornice di terra intorno a [param hole]: dentro c'è già il plastico.
func _add_land(hole: Rect2, color: Color) -> void:
	var paint: StandardMaterial3D = ArtDirection.plain_material(color, 1.0)
	var end: Vector2 = hole.end
	for side: Rect2 in [
			Rect2(hole.position.x - HORIZON, hole.position.y - HORIZON, hole.size.x + HORIZON * 2.0, HORIZON), Rect2(hole.position.x - HORIZON, end.y, hole.size.x + HORIZON * 2.0, HORIZON),
			Rect2(hole.position.x - HORIZON, hole.position.y, HORIZON, hole.size.y), Rect2(end.x, hole.position.y, HORIZON, hole.size.y)] as Array[Rect2]:
		var middle: Vector2 = side.get_center()
		add_child(ArtDirection.box(Vector3(side.size.x, 1.0, side.size.y), Vector3(middle.x, -0.5, middle.y), paint))


func _build_lair() -> void:
	is_indoors = true
	# Per ora solo la Tana ha i suoi pezzi: gli altri signori svaniscono in una sala della Tana.
	var plan: DungeonFloor = DungeonGenerator.new(DungeonData.from_tables("tana")).generate(LAIR_FLOOR)
	origin = Vector2(plan.boss.cell) + Vector2(0.5, 0.5) if plan.boss != null else Vector2(plan.sanctuary.get_center())
	_clear_stage(plan)
	var builder := DungeonBuilder.new(plan)
	builder.build(self, false)
	lamps = builder.lights


## Fa posto ai due che recitano: via le scale e gli arredi intorno, e delle rune resta un cerchio solo.
func _clear_stage(plan: DungeonFloor) -> void:
	plan.way_up = DungeonFloor.NOWHERE
	plan.way_down = DungeonFloor.NOWHERE
	var side: int = plan.grid.size
	for i: int in side * side:
		var away: float = (Vector2(i % side, i / side) + Vector2(0.5, 0.5)).distance_to(origin)
		if away < BARE:
			plan.grid.decor[i] = ""
		if plan.floor_styles[i] == "rune" and (away < RUNES.x or away > RUNES.y):
			plan.floor_styles[i] = ""


## Una strada del quartiere vecchio com'era quella notte, prima che il Re la facesse murare.
func _build_old_quarter() -> void:
	const FROM := Vector2i(60, 6)
	const SIDE: int = 112
	var paved: PackedByteArray = []
	paved.resize(SIDE * SIDE)
	for y: int in range(19, 23):
		for x: int in SIDE:
			paved[y * SIDE + x] = 1
	for y: int in range(FROM.y, 23):
		paved[y * SIDE + 86] = 1
	for y: int in range(FROM.y, 34):
		for x: int in range(FROM.x, 110):
			var piece: Vector2i = CornerTiles.piece_for(CornerTiles.mask_at(paved, SIDE, x, y))
			_batch.add("terreno/prato_%d_%d" % [piece.x, posmod(hash(Vector2i(x, y)), 6 if piece.x == CornerTiles.FULL else 4)], CornerTiles.place(x, y, piece.y))
	for house: Array in OLD_HOUSES:
		_put("aldoria/edificio_%d" % (house[0] as int), Vector2(house[1] as float, house[2] as float))
	_furnish(OLD_STREET)
	_finish(Rect2(FROM.x + 0.5, FROM.y + 0.5, 50.0, 28.0), Color("5f7845"))


func _build_wild(tiles: String, kinds: int, area: Rect2i, things: Array, land: Color) -> void:
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			_put(tiles + str(posmod(hash(Vector2i(x, y)), kinds)), Vector2(x + 0.5, y + 0.5))
	_furnish(things)
	_finish(Rect2(area), land)


func _furnish(things: Array) -> void:
	for thing: Array in things:
		_put(thing[0] as String, Vector2(thing[1] as float, thing[2] as float), thing[3] as float)


func _finish(area: Rect2, land: Color) -> void:
	_batch.build(self)
	for model_name: String in _batch.model_names():
		for light: Array in VoxelModel.named(model_name).lights:
			for at: Transform3D in _batch.places_of(model_name):
				lamps.append([at * (light[0] as Vector3), light[1], light[2], light[3]])
	_add_land(Rect2(area.position * TILE, area.size * TILE), land)


func _put(model_name: String, at: Vector2, degrees: float = 0.0, size: float = 1.0) -> void:
	_batch.add(model_name, Transform3D(Basis(Vector3.UP, deg_to_rad(degrees)).scaled(Vector3.ONE * size), VoxelModel.spot(at)))
