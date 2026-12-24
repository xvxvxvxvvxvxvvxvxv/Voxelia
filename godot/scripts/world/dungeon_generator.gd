class_name DungeonGenerator
extends RefCounted
## Genera i piani di un dungeon. Lo stesso dungeon, piano, ciclo e stanza della rete danno sempre lo stesso piano, uguale a
## quello dell'originale: chi gioca insieme vede la stessa mappa senza doversela mandare.

const BASE_SIZE: int = 44
const SIZE_PER_FLOOR: int = 4
const ROOM_ATTEMPTS: int = 420
const MARGIN: int = 2
const LEVELS_PER_RUN: int = 3
const CAMPFIRE: String = ","
const CAMPFIRE_LOG: String = "m"

## Il pavimento che va con il compito della stanza. Gli altri tirano a sorte fra quello del dungeon e quello semplice.
const FLOOR_OF_KIND: Dictionary[String, String] = {
	"fungaia": "moss", "tana": "straw", "miniera": "rail", "cappella": "carpet", "biblioteca": "slab", "geroglifici": "hier",
	"tesoro": "gold", "trappole": "hier", "lago": "frost", "magma": "basalt", "fucina": "basalt", "corallo": "sand", "relitto": "plank",
	"perle": "sand", "stelle": "stars", "rune": "stars", "specchi": "mirror", "giardino": "frost", "vasche": "moss", "santuario55": "rune",
}

var data: DungeonData

var _plan: DungeonFloor
var _grid: TileGrid
var _random: SeededRandom
## Dungeon e piano, per esempio «tana@2»: è il nome della zona nell'originale ed entra in tutti i semi.
var _key: String = ""
var _last_room: DungeonFloor.Room
## Quanto è lontana ogni casella dalla prima stanza.
var _steps: PackedInt32Array = []


func _init(dungeon: DungeonData) -> void:
	data = dungeon


## [param room_code] è il codice della stanza quando si gioca in rete, [param crowd] quanti nemici in più (1,5 con la maledizione dell'orda).
func generate(number: int, run: int = 0, room_code: String = "", crowd: float = 1.0) -> DungeonFloor:
	_key = "%s@%d" % [data.id, number]
	_random = SeededRandom.from_text("%s%s#%d" % ["solo" if room_code.is_empty() else room_code, _key, run])
	_plan = DungeonFloor.new()
	_plan.dungeon = data.id
	_plan.number = number
	_plan.run = run
	_plan.level = data.level + run * LEVELS_PER_RUN + number - 1
	_plan.is_last = number == data.floors
	_grid = TileGrid.filled(BASE_SIZE + number * SIZE_PER_FLOOR, TileGrid.Tile.WALL)
	_plan.grid = _grid
	_dig_rooms()
	_dig_corridors()
	_steps = _grid.distances(_plan.rooms[0].center)
	_assign_kinds()
	_furnish()
	_paint_floors()
	_place_ways()
	_place_torches()
	_place_inhabitants(roundi((18 + number * 4 + mini(6, run)) * crowd))
	_plan.arrival = _nearest_free(_plan.way_up)
	_light_campfires()
	_scatter_props()
	if not _plan.is_last:
		_place_levers("%s-%s#%d|leve" % [room_code, _key, run])
	_clear_the_ways()
	return _plan


# ---------------------------------------------------------------- stanze e corridoi

func _dig_rooms() -> void:
	var wanted: int = 12 + _plan.number * 2
	for attempt: int in ROOM_ATTEMPTS:
		if _plan.rooms.size() >= wanted:
			break
		var width: int = _random.between(6, 12)
		var height: int = _random.between(6, 12)
		var x: int = _random.between(MARGIN, _grid.size - width - MARGIN)
		var y: int = _random.between(MARGIN, _grid.size - height - MARGIN)
		var area := Rect2i(x, y, width, height)
		if _plan.rooms.any(func(other: DungeonFloor.Room) -> bool: return area.grow(MARGIN).intersects(other.area)):
			continue
		var room := DungeonFloor.Room.new()
		room.area = area
		room.center = area.position + area.size / 2
		_plan.rooms.append(room)
	for i: int in _plan.rooms.size():
		var room: DungeonFloor.Room = _plan.rooms[i]
		if i > 0:
			room.shape = data.room_shapes[_random.index(data.room_shapes.size())]
			if room.shape == "ring" and not data.has_pits:
				room.shape = "octa"
		_shape_room(room)


func _shape_room(room: DungeonFloor.Room) -> void:
	var half_width: float = room.area.size.x / 2.0
	var half_height: float = room.area.size.y / 2.0
	var middle_x: float = room.area.position.x + (room.area.size.x - 1) / 2.0
	var middle_y: float = room.area.position.y + (room.area.size.y - 1) / 2.0
	for y: int in range(room.area.position.y, room.area.end.y):
		for x: int in range(room.area.position.x, room.area.end.x):
			var from_x: float = absf(x - middle_x)
			var from_y: float = absf(y - middle_y)
			var inside: bool = true
			match room.shape:
				"round":
					inside = (from_x / half_width) * (from_x / half_width) + (from_y / half_height) * (from_y / half_height) <= 1.05
				"octa":
					inside = from_x + from_y <= (half_width + half_height) * 0.72
				"cross":
					inside = from_x <= maxf(1.0, half_width / 2.0) or from_y <= maxf(1.0, half_height / 2.0)
			if inside:
				room.cells.append(Vector2i(x, y))
				_grid.put(x, y, TileGrid.Tile.FLOOR)
	# L'anello: una fossa intorno a un'isola, con due ponti in croce.
	if room.shape == "ring" and room.area.size.x >= 7 and room.area.size.y >= 7:
		for cell: Vector2i in room.cells:
			var from_center: Vector2i = (cell - room.center).abs()
			if maxi(from_center.x, from_center.y) <= 2 and from_center.x > 0 and from_center.y > 0:
				_grid.put(cell.x, cell.y, TileGrid.Tile.WATER)


func _dig_corridors() -> void:
	for i: int in range(1, _plan.rooms.size()):
		_dig_corridor(_plan.rooms[i - 1].center, _plan.rooms[i].center, 2 if _random.chance(0.3) else 1)
	# Qualche giro in più, per non tornare sempre indietro dalla stessa strada.
	for i: int in range(3, _plan.rooms.size(), 3):
		if _random.chance(0.5):
			_dig_corridor(_plan.rooms[i - 3].center, _plan.rooms[i].center, 1)


func _dig_corridor(from: Vector2i, to: Vector2i, width: int) -> void:
	for lane: int in width:
		for x: int in range(mini(from.x, to.x), maxi(from.x, to.x) + 1):
			_grid.put(x, from.y + lane, TileGrid.Tile.FLOOR)
		for y: int in range(mini(from.y, to.y), maxi(from.y, to.y) + 1):
			_grid.put(to.x + lane, y, TileGrid.Tile.FLOOR)


# ---------------------------------------------------------------- compiti, arredi, pavimenti

func _assign_kinds() -> void:
	_last_room = _plan.rooms[0]
	for room: DungeonFloor.Room in _plan.rooms:
		if _steps_to(room) > _steps_to(_last_room):
			_last_room = room
	_plan.sanctuary = _last_room.area
	for i: int in _plan.rooms.size():
		var room: DungeonFloor.Room = _plan.rooms[i]
		if room == _last_room:
			room.kind = "santuario55"
		elif i == 0:
			room.kind = "ingresso"
		else:
			room.kind = data.room_kinds[(i + _random.index(data.room_kinds.size())) % data.room_kinds.size()]


func _steps_to(room: DungeonFloor.Room) -> int:
	return _steps[_grid.index(room.center)]


func _furnish() -> void:
	var furnisher := DungeonFurnisher.new(_plan, _random, data.theme)
	var props: Array[Array] = []
	for i: int in _plan.rooms.size():
		props.append(furnisher.furnish(_plan.rooms[i], i))
	_steps = _grid.distances(_plan.rooms[0].center)
	# Se un arredo chiude il passaggio si sgombrano le stanze che non si raggiungono, e alla fine tutte.
	for attempt: int in 3:
		if _plan.rooms.all(func(room: DungeonFloor.Room) -> bool: return _steps_to(room) >= 0):
			return
		for i: int in _plan.rooms.size():
			if attempt < 2 and _steps_to(_plan.rooms[i]) >= 0:
				continue
			for cell: Vector2i in props[i]:
				_grid.put(cell.x, cell.y, TileGrid.Tile.FLOOR)
			props[i].clear()
		_steps = _grid.distances(_plan.rooms[0].center)


func _paint_floors() -> void:
	_plan.floor_styles.resize(_grid.terrain.size())
	for room: DungeonFloor.Room in _plan.rooms:
		var style: String = _floor_style(room.kind)
		for cell: Vector2i in room.cells:
			# Nella cappella il tappeto corre solo in mezzo.
			var aside: bool = style == "carpet" and absi(cell.x - room.center.x) > 1
			_plan.floor_styles[_grid.index(cell)] = "slab" if aside else style


func _floor_style(kind: String) -> String:
	if kind == "biblioteca" and data.theme == "void":
		return "stars"
	if kind == "giardino" and data.theme == "jade":
		return "moss"
	if FLOOR_OF_KIND.has(kind):
		return FLOOR_OF_KIND[kind]
	return data.floor_style if _random.chance(0.5) else ""


# ---------------------------------------------------------------- scale, torce, abitanti

func _place_ways() -> void:
	_plan.way_up = _plan.rooms[0].area.position
	_plan.way_up_to = data.entrance if _plan.number == 1 else "%s@%d" % [data.id, _plan.number - 1]
	if _plan.is_last:
		_plan.boss = DungeonFloor.Placement.new(data.boss, _last_room.center)
	else:
		_plan.way_down = _last_room.center
		_plan.way_down_to = "%s@%d" % [data.id, _plan.number + 1]


func _place_torches() -> void:
	const INSET: float = 0.15
	for room: DungeonFloor.Room in _plan.rooms:
		var near := Vector2(room.area.position) + Vector2(INSET, INSET)
		var far := Vector2(room.area.end) - Vector2(INSET, INSET)
		_plan.torches.append(near)
		_plan.torches.append(Vector2(far.x, near.y))
		if room.area.get_area() > 50:
			_plan.torches.append(Vector2(near.x, far.y))


func _place_inhabitants(enemy_count: int) -> void:
	var free: Array[Vector2i] = []
	for y: int in _grid.size:
		for x: int in _grid.size:
			var from_end: Vector2i = (Vector2i(x, y) - _last_room.center).abs()
			if _steps[y * _grid.size + x] > 6 and _grid.at(x, y) == TileGrid.Tile.FLOOR and not (from_end.x < 3 and from_end.y < 3):
				free.append(Vector2i(x, y))
	for i: int in range(free.size() - 1, 0, -1):
		var other: int = _random.between(0, i)
		var cell: Vector2i = free[i]
		free[i] = free[other]
		free[other] = cell
	for i: int in mini(enemy_count, free.size()):
		var cell: Vector2i = free.pop_back()
		_plan.enemies.append(DungeonFloor.Placement.new(data.enemies[_random.index(data.enemies.size())], cell))
	for i: int in mini(3 + _plan.number, free.size()):
		_plan.chests.append(free.pop_back())
	if _plan.number in data.lore_floors and not free.is_empty():
		_plan.lore = DungeonFloor.Placement.new(data.id + str(_plan.number), free.pop_back())


## La prima casella libera intorno a un punto, cercando ad anelli sempre più larghi.
func _nearest_free(from: Vector2i) -> Vector2i:
	for radius: int in range(1, 6):
		for cell: Vector2i in _ring(from, radius):
			if TileGrid.is_walkable(_grid.at(cell.x, cell.y)) and cell != _plan.way_up and cell != _plan.way_down:
				return cell
	return from


## Le caselle a distanza [param radius], riga per riga, senza toccare il bordo della mappa.
func _ring(center: Vector2i, radius: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in range(center.y - radius, center.y + radius + 1):
		for x: int in range(center.x - radius, center.x + radius + 1):
			if maxi(absi(x - center.x), absi(y - center.y)) == radius and x > 0 and y > 0 and x < _grid.size - 1 and y < _grid.size - 1:
				cells.append(Vector2i(x, y))
	return cells


# ---------------------------------------------------------------- falò, arredi sparsi, leve

## Fino a tre falò dove riposare: vicino all'arrivo, a metà strada e prima della fine. Un falò che chiuderebbe un passaggio
## non si accende.
func _light_campfires() -> void:
	var random := SeededRandom.from_text(_key + "falo")
	var steps: PackedInt32Array = _grid.distances(_plan.arrival)
	# Lontano dai nemici e non addosso a scale, forzieri e pagine di diario.
	var taken_ground: PackedByteArray = _ground_around(_enemy_cells(), 4)
	taken_ground = _ground_around(_things(), 1, taken_ground)
	var spots: Array[Vector2i] = []
	var longest: int = 0
	for y: int in range(2, _grid.size - 2):
		for x: int in range(2, _grid.size - 2):
			var cell: int = y * _grid.size + x
			if steps[cell] > 2 and taken_ground[cell] == 0 and _grid.is_open(x, y):
				spots.append(Vector2i(x, y))
				longest = maxi(longest, steps[cell])
	var chosen: Array[Vector2i] = []
	for distance: Vector2 in [Vector2(3.0, 9.0), Vector2(longest * 0.4, longest * 0.6), Vector2(longest * 0.7, longest * 0.85)]:
		var near: Array[Vector2i] = spots.filter(func(cell: Vector2i) -> bool: return _between(steps[_grid.index(cell)], distance.x, distance.y))
		if not near.is_empty():
			chosen.append(near[random.index(near.size())])
	var reachable: int = _reachable_from_arrival()
	for cell: Vector2i in chosen:
		if _grid.at(cell.x, cell.y) != TileGrid.Tile.FLOOR:
			continue
		var taken: Array[Vector2i] = [cell]
		_grid.put(cell.x, cell.y, TileGrid.Tile.DECOR, CAMPFIRE)
		for corner: Vector2i in [cell + Vector2i(-1, 1), cell + Vector2i(1, -1)]:
			if _grid.at(corner.x, corner.y) == TileGrid.Tile.FLOOR:
				_grid.put(corner.x, corner.y, TileGrid.Tile.DECOR, CAMPFIRE_LOG)
				taken.append(corner)
		var now: int = _reachable_from_arrival()
		if now < reachable - taken.size():
			for spot: Vector2i in taken:
				_grid.put(spot.x, spot.y, TileGrid.Tile.FLOOR)
		else:
			reachable = now


## Segna con 1 le caselle a non più di [param radius] da quelle date, in aggiunta a quelle di [param ground].
func _ground_around(cells: Array[Vector2i], radius: int, ground: PackedByteArray = []) -> PackedByteArray:
	var marked: PackedByteArray = ground
	marked.resize(_grid.terrain.size())
	for center: Vector2i in cells:
		for y: int in range(maxi(0, center.y - radius), mini(_grid.size, center.y + radius + 1)):
			for x: int in range(maxi(0, center.x - radius), mini(_grid.size, center.x + radius + 1)):
				marked[y * _grid.size + x] = 1
	return marked


func _enemy_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for enemy: DungeonFloor.Placement in _plan.enemies:
		cells.append(enemy.cell)
	if _plan.boss != null:
		cells.append(_plan.boss.cell)
	return cells


## Quello con cui si interagisce: scale, forzieri, pagine di diario.
func _things() -> Array[Vector2i]:
	var cells: Array[Vector2i] = [_plan.way_up]
	if _plan.way_down != DungeonFloor.NOWHERE:
		cells.append(_plan.way_down)
	cells.append_array(_plan.chests)
	if _plan.lore != null:
		cells.append(_plan.lore.cell)
	return cells


func _reachable_from_arrival() -> int:
	var steps: PackedInt32Array = _grid.distances(_plan.arrival)
	return steps.size() - steps.count(TileGrid.UNREACHABLE)


## Sassi, ossa, vasi: qualche arredo qua e là dove intorno è tutto libero.
func _scatter_props() -> void:
	if data.scattered_props.is_empty():
		return
	var random := SeededRandom.from_text(_key + "arredi")
	var occupied: PackedByteArray = _ground_around(_things() + _enemy_cells(), 0)
	for torch: Vector2 in _plan.torches:
		occupied[_grid.index(Vector2i(torch))] = 1
	for y: int in range(2, _grid.size - 2):
		for x: int in range(2, _grid.size - 2):
			var cell: int = y * _grid.size + x
			if _grid.terrain[cell] != TileGrid.Tile.FLOOR or not _grid.decor[cell].is_empty() or random.next() > 0.045:
				continue
			if absi(x - _plan.arrival.x) < 3 and absi(y - _plan.arrival.y) < 3:
				continue
			if occupied[cell] == 0 and _grid.is_open(x, y):
				_grid.put(x, y, TileGrid.Tile.DECOR, data.scattered_props[random.index(data.scattered_props.length())])


## La scala che scende è chiusa: la aprono due leve lontane fra loro, da tirare insieme.
func _place_levers(seed_text: String) -> void:
	var random := SeededRandom.from_text(seed_text)
	var steps: PackedInt32Array = _grid.distances(_plan.way_up)
	var longest: int = 0
	for y: int in range(1, _grid.size - 1):
		for x: int in range(1, _grid.size - 1):
			longest = maxi(longest, steps[y * _grid.size + x])
	var occupied: PackedByteArray = _ground_around(_things() + _enemy_cells(), 1)
	var first: Array[Vector2i] = _lever_spots(steps, longest * 0.25, longest * 0.55, occupied)
	if first.is_empty():
		return
	var lever: Vector2i = first[random.index(first.size())]
	var second: Array[Vector2i] = _lever_spots(steps, longest * 0.5, longest * 0.95, occupied)
	second = second.filter(func(cell: Vector2i) -> bool: return (cell - lever).length_squared() >= 144)
	if second.is_empty():
		return
	_plan.levers = [lever, second[random.index(second.size())]]


func _lever_spots(steps: PackedInt32Array, nearest: float, farthest: float, occupied: PackedByteArray) -> Array[Vector2i]:
	var spots: Array[Vector2i] = []
	for y: int in range(1, _grid.size - 1):
		for x: int in range(1, _grid.size - 1):
			var index: int = y * _grid.size + x
			if steps[index] <= 0 or occupied[index] == 1 or not _between(steps[index], nearest, farthest):
				continue
			if _grid.terrain[index] != TileGrid.Tile.FLOOR or not _grid.decor[index].is_empty():
				continue
			var cell := Vector2i(x, y)
			if (cell - _plan.way_down).length_squared() > 36 and TileGrid.STEPS.all(func(step: Vector2i) -> bool: return TileGrid.is_walkable(_grid.at(x + step.x, y + step.y))):
				spots.append(cell)
	return spots


static func _between(value: int, low: float, high: float) -> bool:
	return value >= low and value <= high


## Un forziere non può stare sopra una scala: passa nella casella libera più vicina.
func _clear_the_ways() -> void:
	var steps: PackedInt32Array = _grid.distances(_plan.arrival)
	var busy: Dictionary[Vector2i, bool] = {_plan.way_up: true, _plan.way_down: true}
	for i: int in _plan.chests.size():
		if busy.has(_plan.chests[i]):
			_plan.chests[i] = _nearest_reachable(_plan.chests[i], steps, busy)
		busy[_plan.chests[i]] = true


func _nearest_reachable(from: Vector2i, steps: PackedInt32Array, busy: Dictionary[Vector2i, bool]) -> Vector2i:
	for radius: int in range(1, 4):
		for cell: Vector2i in _ring(from, radius):
			if steps[_grid.index(cell)] >= 0 and not busy.has(cell) and _grid.decor[_grid.index(cell)].is_empty():
				return cell
	return from
