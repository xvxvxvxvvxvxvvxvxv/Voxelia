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


static func is_walkable(tile: int) -> bool:
	return WALKABLE[tile] == 1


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
