class_name ZoneBuilder
extends RefCounted
## Monta una zona all'aperto dai suoi dati: terreno, edifici, decorazioni, mura, personaggi, luci.
## Per ora conosce Aldoria, la città: le altre zone arrivano con le tappe 3 e 4.

const TILE: float = VoxelModel.TILE
## Le decorazioni con un modello solo, o con più varianti fra cui scegliere a caso (sempre lo stesso caso).
const DECOR: Dictionary[String, Array] = {
	"r": ["natura/albero_", 4], "h": ["natura/cespuglio_", 4], "o": ["natura/fioriera_", 2], "j": ["natura/siepe_", 2],
	"t": ["arredi/grave_", 3], "k": ["arredi/crate_", 3], "b": ["arredi/barrel_", 2], "s": ["arredi/smallStall_", 4],
	"l": ["arredi/lamp"], "n": ["arredi/bench"], "Y": ["arredi/statue"], "W": ["arredi/well"], "N": ["arredi/board"], "y": ["arredi/hay"],
	"ħ": ["arredi/hay"], ":": ["arredi/trough"], "ȸ": ["arredi/trough"], "@": ["arredi/sack"], "&": ["arredi/anvil"], "p": ["arredi/pot"],
	"O": ["arredi/boat"], "§": ["arredi/flag"], "E": ["arredi/dummy"], "5": ["arredi/candles"], "!": ["arredi/post"],
}
## Quelle che si possono girare a caso senza che sembrino messe male.
const ANY_TURN: String = "rhkb@tp"
const ENTITIES: Dictionary[String, String] = {
	"mest47": "aldoria/mestieri", "ani47s": "aldoria/animali", "alv": "aldoria/alv", "alg": "aldoria/alg", "dig": "aldoria/dig",
	"al48": "aldoria/al48", "cls48b": "aldoria/cls48b", "torre43": "aldoria/torre43", "board": "arredi/board",
}
const STALL: String = "ʍ"
const FOUNTAIN: String = "ɸɷ"
const FENCE: String = "f"
## La piazza di Aldoria ha un pavimento suo: centro e mezzo lato in caselle.
const PLAZA_CENTER := Vector2i(36, 36)
const PLAZA_HALF: float = 5.5

var _zone: ZoneData
var _grid: TileGrid
var _batch := ModelBatch.new()
## Le luci fisse: [posto, raggio, colore, forza].
var lights: Array[Array] = []


func _init(zone: ZoneData) -> void:
	_zone = zone
	_grid = zone.grid
	_lay_ground()
	_place_buildings()
	_place_decor()
	_place_walls()
	_place_entities()


## Tutti i modelli che servono a una zona, per controllare che ci siano.
static func model_paths(zone: ZoneData) -> PackedStringArray:
	var names: PackedStringArray = ZoneBuilder.new(zone)._batch.model_names()
	for who: ZoneData.Entity in zone.entities:
		if who.model != "" and not who.model in names:
			names.append(who.model)
	return names


## Aggiunge tutto a [param parent]. I personaggi sono nodi veri, uno per uno; il resto è raggruppato.
func build(parent: Node3D) -> void:
	_batch.build(parent)
	for model_name: String in _batch.model_names():
		var model: VoxelModel = VoxelModel.named(model_name)
		for light: Array in model.lights:
			for place: Transform3D in _batch.places_of(model_name):
				lights.append([place * (light[0] as Vector3), light[1], light[2], light[3]])
	for who: ZoneData.Entity in _zone.entities:
		if who.model == "":
			continue
		var figure := VoxelFigure.new(VoxelModel.named(who.model), hash(who.title + str(who.at)))
		figure.position = _point(who.at.x, who.at.y)
		figure.rotation.y = _facing(who)
		figure.name = who.title.validate_node_name()
		parent.add_child(figure)


static func _point(x: float, y: float) -> Vector3:
	return Vector3(x * TILE, 0.0, y * TILE)


func _put(model_name: String, x: float, y: float, quarters: int = 0) -> void:
	_batch.add(model_name, Transform3D(Basis(Vector3.UP, quarters * PI * 0.5).orthonormalized(), _point(x, y)))


## Un numero che dipende solo dalla casella: la città viene uguale ogni volta.
static func _dice(x: int, y: int, faces: int, salt: int = 0) -> int:
	return posmod(hash(Vector3i(x, y, salt)), faces)


func _lay_ground() -> void:
	var size: int = _grid.size
	var paved: PackedByteArray = []
	var land: PackedByteArray = []
	paved.resize(size * size)
	land.resize(size * size)
	for i: int in size * size:
		paved[i] = 1 if _grid.terrain[i] == TileGrid.Tile.PATH else 0
		land[i] = 0 if _grid.terrain[i] == TileGrid.Tile.WATER else 1
	for cell: int in _zone.path_under_decor:
		paved[cell] = 1
	# Le mura stanno sul fiume o sul prato, come la casella accanto.
	for i: int in size:
		for border: Vector2i in [Vector2i(i, 0), Vector2i(i, size - 1), Vector2i(0, i), Vector2i(size - 1, i)] as Array[Vector2i]:
			var inside := Vector2i(clampi(border.x, 1, size - 2), clampi(border.y, 1, size - 2))
			land[_grid.index(border)] = land[_grid.index(inside)]
			paved[_grid.index(border)] = paved[_grid.index(inside)]
	for y: int in range(-1, size):
		for x: int in range(-1, size):
			if _zone.id == "town" and absf(x + 1 - PLAZA_CENTER.x) < PLAZA_HALF and absf(y + 1 - PLAZA_CENTER.y) < PLAZA_HALF:
				continue
			var shore: int = CornerTiles.mask_at(land, size, x, y)
			var is_shore: bool = shore != CornerTiles.FULL
			var mask: int = shore if is_shore else CornerTiles.mask_at(paved, size, x, y)
			var piece: Vector2i = CornerTiles.piece_for(mask)
			var variants: int = 2 if is_shore else (6 if piece.x == CornerTiles.FULL else 4)
			var family: String = "terreno/riva_" if is_shore else "terreno/prato_"
			_batch.add("%s%d_%d" % [family, piece.x, _dice(x, y, variants)], CornerTiles.place(x, y, piece.y))
			if mask == 0 and not is_shore and _is_open_grass(x, y) and _dice(x, y, 100, 7) < 46:
				_batch.add("terreno/ciuffi_%d" % _dice(x, y, 8, 3), CornerTiles.place(x, y, _dice(x, y, 4, 5)))
	if _zone.id == "town":
		_put("aldoria/piazza", PLAZA_CENTER.x, PLAZA_CENTER.y)
		_put("aldoria/fontana", PLAZA_CENTER.x, PLAZA_CENTER.y)


## Le quattro caselle intorno alla mattonella sono prato libero: qui l'erba può crescere alta.
func _is_open_grass(x: int, y: int) -> bool:
	for offset: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE] as Array[Vector2i]:
		if not _grid.has(x + offset.x, y + offset.y) or _grid.at(x + offset.x, y + offset.y) != TileGrid.Tile.FLOOR:
			return false
	return true


func _place_buildings() -> void:
	for i: int in _zone.buildings.size():
		_put("aldoria/edificio_%d" % i, _zone.buildings[i].footprint.position.x, _zone.buildings[i].footprint.position.y)


func _place_decor() -> void:
	for y: int in _grid.size:
		for x: int in _grid.size:
			var code: String = _grid.decor[_grid.index(Vector2i(x, y))]
			if code == "" or code in FOUNTAIN:
				continue
			if code == STALL:
				_place_stall(x, y)
			elif code == FENCE:
				_place_fence(x, y)
			elif DECOR.has(code):
				_place_simple(code, x, y)


func _place_simple(code: String, x: int, y: int) -> void:
	var entry: Array = DECOR[code]
	var model_name: String = entry[0]
	if entry.size() > 1:
		model_name += str(_dice(x, y, entry[1] as int))
	var quarters: int = 0
	if code in ANY_TURN:
		quarters = _dice(x, y, 4, 1)
	elif code == "n":
		quarters = _bench_turn(x, y)
	_put(model_name, x + 0.5, y + 0.5, quarters)


## Una panchina guarda verso il sentiero più vicino.
func _bench_turn(x: int, y: int) -> int:
	for distance: int in range(1, 5):
		for quarters: int in 4:
			var step: Vector2i = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT][quarters]
			var cell: Vector2i = Vector2i(x, y) + step * distance
			if _grid.has(cell.x, cell.y) and _grid.at(cell.x, cell.y) == TileGrid.Tile.PATH:
				return quarters
	return 0


## Un banco occupa tre caselle in fila e guarda verso il centro della piazza.
func _place_stall(x: int, y: int) -> void:
	if x > 0 and _grid.decor[_grid.index(Vector2i(x - 1, y))] == STALL:
		return
	var is_north: bool = y < PLAZA_CENTER.y
	var is_west: bool = x < PLAZA_CENTER.x
	_put("arredi/banco_%d" % (0 if is_north == is_west else 1), x + 1.5, y + 0.5, 0 if is_north else 2)


func _place_fence(x: int, y: int) -> void:
	_put("arredi/fencePost", x + 0.5, y + 0.5)
	for quarters: int in 4:
		var step: Vector2i = [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN][quarters]
		var cell: Vector2i = Vector2i(x, y) + step
		if _grid.has(cell.x, cell.y) and _grid.decor[_grid.index(cell)] == FENCE:
			_put("arredi/fenceHalf", x + 0.5, y + 0.5, quarters)


## Le mura corrono lungo il bordo della mappa e si aprono dove si esce: lo dicono i passaggi nei dati.
func _place_walls() -> void:
	var size: int = _grid.size
	var last: int = size - 1
	var open: Dictionary[Vector2i, bool] = {}
	for who: ZoneData.Entity in _zone.entities:
		var on_rows: bool = who.at.y < 2.0 or who.at.y > last - 1.0
		var on_columns: bool = who.at.x < 2.0 or who.at.x > last - 1.0
		if who.kind != "po" or not (on_rows or on_columns):
			continue
		var along: int = floori(who.at.x if on_rows else who.at.y)
		var edge: int = 0 if (who.at.y if on_rows else who.at.x) < 2.0 else last
		var cells: PackedInt32Array = _gate_cells(along, edge, on_rows)
		var middle: float = (cells[0] + cells[cells.size() - 1] + 1) * 0.5
		var gate: String = "aldoria/porta_%d" % (4 if cells.size() > 2 else 2)
		if on_rows:
			_put(gate, middle, edge + 0.5)
		else:
			_put(gate, edge + 0.5, middle, 1)
		for cell: int in cells:
			open[Vector2i(cell, edge) if on_rows else Vector2i(edge, cell)] = true
	for i: int in range(1, last):
		for cell: Vector2i in [Vector2i(i, 0), Vector2i(i, last), Vector2i(0, i), Vector2i(last, i)] as Array[Vector2i]:
			if not open.has(cell):
				_put("arredi/wall_%d" % _dice(cell.x, cell.y, 3), cell.x + 0.5, cell.y + 0.5, 0 if cell.y in [0, last] else 1)
	for corner: Vector2i in [Vector2i.ZERO, Vector2i(last, 0), Vector2i(0, last), Vector2i(last, last)] as Array[Vector2i]:
		_put("arredi/tower", corner.x + 0.5, corner.y + 0.5)


## Le caselle di strada che arrivano al bordo intorno a un passaggio: tante ne serve aprire.
func _gate_cells(along: int, edge: int, on_rows: bool) -> PackedInt32Array:
	var row: int = clampi(edge, 1, _grid.size - 2)
	var cells: PackedInt32Array = [along]
	for direction: int in [-1, 1] as Array[int]:
		for distance: int in range(1, 3):
			var at: int = along + direction * distance
			if _grid.at(at if on_rows else row, row if on_rows else at) != TileGrid.Tile.PATH:
				break
			cells.append(at)
	cells.sort()
	return cells


func _place_entities() -> void:
	for who: ZoneData.Entity in _zone.entities:
		if ENTITIES.has(who.kind) and not (who.kind == "alv" and who.at.x < 2.0):
			_put(ENTITIES[who.kind], who.at.x, who.at.y)


## I mercanti stanno dietro il banco e guardano i clienti; gli altri guardano dalla parte della piazza.
func _facing(who: ZoneData.Entity) -> float:
	var target := Vector2(PLAZA_CENTER) - who.at
	if target.length() < 12.0 and target.length() > 0.5:
		return atan2(target.x, target.y)
	return (_dice(floori(who.at.x), floori(who.at.y), 100) - 50) * 0.012
