class_name TileGrid
extends Resource
## Il terreno di una zona: una voce per casella, riga dopo riga. I numeri sono quelli dell'originale.

enum Tile { FLOOR = 0, WALL = 1, WATER = 2, BUILDING = 3, PATH = 4, DECOR = 6, CARPET = 8, VOID = 9 }

const STEPS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
const UNREACHABLE: int = -1
## Dove si cammina, un 1 per ogni [enum Tile] che lo permette: pavimento, sentiero, tappeto.
const WALKABLE: PackedByteArray = [1, 0, 0, 0, 1, 0, 0, 0, 1, 0]

## Il lato in caselle: le zone sono quadrate.
@export var size: int = 0
@export var terrain: PackedByteArray = []
## Il codice della decorazione, vuoto dove non c'è niente.
@export var decor: PackedStringArray = []
## Cerca le strade; si rifà quando il terreno cambia.
var _finder: AStarGrid2D


static func filled(side: int, tile: Tile) -> TileGrid:
	var grid := TileGrid.new()
	grid.size = side
	grid.terrain.resize(side * side)
	grid.terrain.fill(tile)
	grid.decor.resize(side * side)
	return grid


func index(cell: Vector2i) -> int:
	return cell.y * size + cell.x


func at(x: int, y: int) -> int:
	return terrain[y * size + x]


func has(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < size and y < size


func put(x: int, y: int, tile: Tile, code: String = "") -> void:
	terrain[y * size + x] = tile
	decor[y * size + x] = code
	_finder = null


static func is_walkable(tile: int) -> bool:
	return WALKABLE[tile] == 1


## Vero se un punto, in caselle, sta dove si cammina.
func is_free(point: Vector2) -> bool:
	var x: int = floori(point.x)
	var y: int = floori(point.y)
	return has(x, y) and WALKABLE[terrain[y * size + x]] == 1


## Si sposta un asse per volta: contro un muro si scivola. [param ahead] è quanto spazio serve davanti.
func slide(from: Vector2, step: Vector2, ahead: float = 0.0) -> Vector2:
	if is_free(Vector2(from.x + step.x + signf(step.x) * ahead, from.y)):
		from.x += step.x
	if is_free(Vector2(from.x, from.y + step.y + signf(step.y) * ahead)):
		from.y += step.y
	return from


## La strada più corta fra due caselle, anche in diagonale ma senza tagliare gli angoli: i centri delle caselle, senza quella di partenza.
func path(from: Vector2i, to: Vector2i) -> PackedVector2Array:
	if not is_free(from) or not is_free(to):
		return []
	if _finder == null:
		_finder = AStarGrid2D.new()
		_finder.region = Rect2i(0, 0, size, size)
		_finder.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_finder.update()
		for i: int in terrain.size():
			if WALKABLE[terrain[i]] == 0:
				_finder.set_point_solid(Vector2i(i % size, i / size))
	var way: PackedVector2Array = []
	for cell: Vector2i in _finder.get_id_path(from, to).slice(1):
		way.append(Vector2(cell) + Vector2(0.5, 0.5))
	return way


## La casella libera più vicina, o (-1, -1) se non ce n'è entro otto passi.
func free_near(cell: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var nearest: int = 1000
	for y: int in range(cell.y - 8, cell.y + 9):
		for x: int in range(cell.x - 8, cell.x + 9):
			var away: int = (x - cell.x) * (x - cell.x) + (y - cell.y) * (y - cell.y)
			if away < nearest and has(x, y) and is_walkable(at(x, y)):
				nearest = away
				best = Vector2i(x, y)
	return best


## Quanti passi servono per arrivare da [param from] a ogni casella, senza diagonali. [constant UNREACHABLE] dove non si arriva.
func distances(from: Vector2i) -> PackedInt32Array:
	var steps: PackedInt32Array = []
	steps.resize(size * size)
	steps.fill(UNREACHABLE)
	var queue: PackedInt32Array = [index(from)]
	steps[queue[0]] = 0
	var last: int = steps.size() - size
	var head: int = 0
	# I quattro vicini scritti uno per uno: è la funzione più usata della generazione, e un ciclo in più la raddoppia.
	while head < queue.size():
		var cell: int = queue[head]
		var step: int = steps[cell] + 1
		var x: int = cell % size
		head += 1
		if x < size - 1 and steps[cell + 1] == UNREACHABLE and WALKABLE[terrain[cell + 1]] == 1:
			steps[cell + 1] = step
			queue.append(cell + 1)
		if x > 0 and steps[cell - 1] == UNREACHABLE and WALKABLE[terrain[cell - 1]] == 1:
			steps[cell - 1] = step
			queue.append(cell - 1)
		if cell < last and steps[cell + size] == UNREACHABLE and WALKABLE[terrain[cell + size]] == 1:
			steps[cell + size] = step
			queue.append(cell + size)
		if cell >= size and steps[cell - size] == UNREACHABLE and WALKABLE[terrain[cell - size]] == 1:
			steps[cell - size] = step
			queue.append(cell - size)
	return steps


## Vero se la casella e le otto intorno sono pavimento libero, senza decorazioni.
func is_open(x: int, y: int) -> bool:
	for near_y: int in range(y - 1, y + 2):
		for near_x: int in range(x - 1, x + 2):
			var cell: int = near_y * size + near_x
			if terrain[cell] != Tile.FLOOR or not decor[cell].is_empty():
				return false
	return true
