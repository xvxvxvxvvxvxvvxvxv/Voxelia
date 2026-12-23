class_name DungeonFurnisher
extends RefCounted
## Arreda le stanze di un piano secondo il loro compito: l'accampamento ha tende e fuoco, l'ossario le nicchie…
## Gli arredi sono codici di un carattere, gli stessi dell'originale; come si disegnano lo decide la grafica.

## Ogni quante caselle una stanza merita un arredo in più.
const CELLS_PER_EXTRA_PROP: float = 22.0
const BIG_ROOM_CELLS: int = 60

var _grid: TileGrid
var _random: SeededRandom
var _theme: String
## L'ingresso resta sgombro.
var _start: Vector2i
## Di quale stanza è ogni casella (il suo numero, oppure -1).
var _owners: PackedInt32Array = []

var _room: DungeonFloor.Room
var _room_index: int = 0
var _placed: Array[Vector2i] = []


func _init(plan: DungeonFloor, random: SeededRandom, theme: String) -> void:
	_grid = plan.grid
	_random = random
	_theme = theme
	_start = plan.rooms[0].center
	_owners.resize(_grid.terrain.size())
	_owners.fill(-1)
	for i: int in plan.rooms.size():
		for cell: Vector2i in plan.rooms[i].cells:
			_owners[_grid.index(cell)] = i


## Arreda una stanza e restituisce le caselle che ha occupato.
func furnish(room: DungeonFloor.Room, room_index: int) -> Array[Vector2i]:
	_room = room
	_room_index = room_index
	_placed = []
	var area: Rect2i = room.area
	var center: Vector2i = room.center
	var extra: int = maxi(1, roundi(room.cells.size() / CELLS_PER_EXTRA_PROP))
	var short_side: float = minf(area.size.x, area.size.y) / 2.0
	var in_void: bool = _theme == "void"
	var in_jade: bool = _theme == "jade"
	if room.shape == "hall":
		_pillars()
	match room.kind:
		"ingresso":
			_put(Vector2i(area.end.x - 2, area.position.y + 1), "ⓕ", true)
			_put(Vector2i(area.position.x + 1, area.end.y - 2), "ⓕ", true)
		"santuario55":
			_circle("ⓐ", maxf(2.6, short_side - 1.2), 8)
			_put(Vector2i(center.x + 1, area.position.y + 1), "ⓔ", true)
			_put(center, "ⓒ", false)
			_scatter("ⓑ", 2, false)
		"accampamento":
			_scatter("ⓖ", 1 + extra, true)
			_put(center + Vector2i.ONE, "ⓗ", true)
			_scatter("ⓘ", extra, true)
			_scatter("k", extra, true)
		"fungaia":
			_scatter("ⓙ", 2 + extra * 2, true)
			_scatter("ⓑ", 1, false)
		"deposito":
			for cell: Vector2i in _edge(1):
				_put(cell, "k" if _random.chance(0.5) else "b", true)
			_scatter("ⓥ", 1, true)
		"tana":
			_scatter("ⓘ", 2 + extra, true)
			_scatter("ⓛ", extra, true)
		"miniera":
			_scatter("ⓛ", 1 + extra, true)
			_scatter("ⓚ", 1, true)
			_scatter("ⓩ", 1, true)
		"ossario":
			_along_edge("ⓝ", 2)
			_scatter("ⓘ", extra, true)
		"cappella":
			for y: int in range(area.position.y + 2, area.end.y - 2, 2):
				_put(Vector2i(center.x - 2, y), "ⓞ", true)
				_put(Vector2i(center.x + 2, y), "ⓞ", true)
			_scatter("ⓠ", 2, true)
		"sarcofagi":
			for x: int in range(area.position.x + 2, area.end.x - 2, 2):
				_put(Vector2i(x, center.y - 2), "ⓜ", true)
				_put(Vector2i(x, center.y + 2), "ⓜ", true)
			_scatter("ⓠ", 1, true)
		"biblioteca":
			var shelf: String = "Ⓝ" if in_void else "ⓡ"
			_along_edge(shelf, 2)
			_scatter(shelf, extra, true)
		"prigione":
			_along_edge("ⓢ", 3)
			_scatter("ⓘ", extra, true)
		"dei":
			_along_edge("ⓣ", 3)
		"tesoro":
			_scatter("ⓥ", 2 + extra, true)
			_scatter("ⓦ", 1 + extra, true)
		"trappole":
			_scatter("ⓧ", 4 + extra * 2, false)
			_scatter("ⓦ", 1, true)
		"sarcofago":
			_put(center + Vector2i(1, -1), "ⓨ", true)
			_circle("ⓦ", 2.5, 5)
		"giardino":
			if in_jade:
				_scatter("Ⓢ", 1 + extra, true)
				_scatter("p", extra, true)
				_scatter("Ⓣ", 1, true)
			else:
				_scatter("ⓩ", 2 + extra * 2, true)
				_scatter("ⓑ", 1, false)
		"lago":
			_scatter("Ⓐ", 1 + extra, true)
		"nido":
			_scatter("Ⓒ", 1 + extra, true)
			_scatter("ⓘ", extra, true)
		"statue":
			if in_jade:
				_along_edge("Ⓡ", 3)
			else:
				_scatter("Ⓑ", 1 + extra, true)
		"guglie":
			_scatter("Ⓐ", 3 + extra * 2, true)
		"fucina":
			_put(area.position + Vector2i.ONE, "Ⓖ", true)
			_scatter("Ⓓ", 1 + extra, true)
			_scatter("ⓕ", 1, true)
		"magma":
			_lava_river()
			_scatter("Ⓕ", extra, true)
		"catene":
			_scatter("Ⓔ", 2 + extra, true)
		"ossidiana":
			_scatter("Ⓕ", 3 + extra * 2, true)
		"corallo":
			_scatter("Ⓗ", 3 + extra * 2, true)
			_scatter("Ⓜ", 2, false)
		"relitto":
			_scatter("Ⓘ", 2 + extra, true)
			_scatter("k", 1, true)
			_scatter("b", 1, true)
		"santuario":
			_pillars()
			_scatter("Ⓙ", 1 + extra, true)
			_scatter("Ⓜ", 1, false)
		"alghe":
			_scatter("Ⓛ", 3 + extra * 2, true)
		"perle":
			_scatter("Ⓚ", 1 + extra, true)
			_scatter("Ⓗ", extra, true)
		"stelle":
			_put(center, "ⓒ", false)
			_scatter("Ⓠ", 2, false)
			_scatter("Ⓞ", extra, true)
		"ponte":
			_scatter("Ⓠ", 2, false)
			_scatter("ⓑ", 2, false)
		"rune":
			_circle("Ⓞ", short_side - 1.4, 6)
			_put(center, "ⓒ", false)
		"specchi":
			_along_edge("Ⓟ", 2)
		"vasche":
			_scatter("Ⓤ", 1 + extra, true)
			_scatter("Ⓣ", 1, true)
	# Quasi ogni stanza ha qualcosa che galleggia: isole di roccia o rune.
	if room.kind != "ingresso" and _random.chance(0.75):
		_scatter("ⓓ" if _random.chance(0.55) else "ⓑ", 2 if room.cells.size() > BIG_ROOM_CELLS else 1, false)
	return _placed


func _in_room(cell: Vector2i) -> bool:
	return _owners[_grid.index(cell)] == _room_index and _grid.at(cell.x, cell.y) == TileGrid.Tile.FLOOR


## Vicino a un corridoio non si mette niente che blocchi.
func _near_door(cell: Vector2i) -> bool:
	for y: int in range(cell.y - 1, cell.y + 2):
		for x: int in range(cell.x - 1, cell.x + 2):
			var near: int = y * _grid.size + x
			if _grid.terrain[near] == TileGrid.Tile.FLOOR and _owners[near] != _room_index:
				return true
	return false


## Gli arredi che bloccano lasciano libere le due strade che si incrociano al centro della stanza.
func _is_free(cell: Vector2i, blocks: bool) -> bool:
	if not _in_room(cell) or not _grid.decor[_grid.index(cell)].is_empty():
		return false
	if absi(cell.x - _start.x) < 2 and absi(cell.y - _start.y) < 2:
		return false
	if not blocks:
		return true
	var from_center: Vector2i = (cell - _room.center).abs()
	if from_center.x == 0 or from_center.y == 0:
		return false
	if _room.kind == "santuario55" and from_center.x <= 2 and from_center.y <= 2:
		return false
	return not _near_door(cell)


func _put(cell: Vector2i, code: String, blocks: bool) -> bool:
	if not _is_free(cell, blocks):
		return false
	_grid.put(cell.x, cell.y, TileGrid.Tile.DECOR if blocks else TileGrid.Tile.FLOOR, code)
	_placed.append(cell)
	return true


## A caso nella stanza, con un numero limitato di tentativi.
func _scatter(code: String, count: int, blocks: bool) -> void:
	var left: int = count
	var attempts: int = 0
	while left > 0 and attempts < left * 4:
		if _put(_room.cells[_random.index(_room.cells.size())], code, blocks):
			left -= 1
		attempts += 1


func _circle(code: String, radius: float, count: int) -> void:
	for i: int in count:
		var angle: float = float(i) / count * 6.283
		_put(Vector2i(floori(_room.center.x + cos(angle) * radius + 0.5), floori(_room.center.y + sin(angle) * radius + 0.5)), code, true)


## Le caselle lungo i bordi, angoli esclusi.
func _edge(step: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var last: Vector2i = _room.area.end - Vector2i.ONE
	for x: int in range(_room.area.position.x + 1, last.x, step):
		cells.append(Vector2i(x, _room.area.position.y))
		cells.append(Vector2i(x, last.y))
	for y: int in range(_room.area.position.y + 1, last.y, step):
		cells.append(Vector2i(_room.area.position.x, y))
		cells.append(Vector2i(last.x, y))
	return cells


func _along_edge(code: String, step: int) -> void:
	for cell: Vector2i in _edge(step):
		_put(cell, code, true)


func _pillars() -> void:
	for x: int in range(_room.area.position.x + 2, _room.area.end.x - 2, 3):
		_put(Vector2i(x, _room.area.position.y + 2), "ⓐ", true)
		_put(Vector2i(x, _room.area.end.y - 3), "ⓐ", true)


## Una riga di lava sotto il centro, interrotta dove si passa.
func _lava_river() -> void:
	var y: int = _room.center.y + 2
	if y >= _room.area.end.y - 1:
		return
	for x: int in range(_room.area.position.x + 1, _room.area.end.x - 1):
		var cell := Vector2i(x, y)
		if x != _room.center.x and _in_room(cell) and not _near_door(cell) and _grid.decor[_grid.index(cell)].is_empty():
			_grid.put(x, y, TileGrid.Tile.WATER)
			_placed.append(cell)
