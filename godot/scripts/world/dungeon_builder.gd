class_name DungeonBuilder
extends RefCounted
## Monta un piano di dungeon come un plastico scavato: suolo, roccia tagliata in alto, arredi, abitanti, luci.
## I pezzi vengono dal [DungeonKit] del suo tema.

const TILE: float = VoxelModel.TILE
## Il pavimento che ha un verso, e non si gira a caso.
const RAIL: String = "rail"

var plan: DungeonFloor
var lights: Array[Array] = []
var _grid: TileGrid
var _kit: DungeonKit
var _batch := ModelBatch.new()
## Forzieri e leve: nella partita li disegna [ThingsView], perché si muovono.
var _loose := ModelBatch.new()


func _init(dungeon_floor: DungeonFloor) -> void:
	plan = dungeon_floor
	_grid = plan.grid
	_kit = DungeonKit.of(DungeonData.from_tables(plan.dungeon).theme)
	_carve_rock()
	_lay_floor()
	_place_props()
	for cell: Vector2i in plan.chests:
		_put("chest", cell.x + 0.5, cell.y + 0.5, 0, _loose)
	for cell: Vector2i in plan.levers:
		_put("lever", cell.x + 0.5, cell.y + 0.5, 0, _loose)
	for at: Vector2 in plan.torches:
		_put("torch", at.x, at.y)
	if plan.way_up != DungeonFloor.NOWHERE:
		_put("stairs_up", plan.way_up.x + 0.5, plan.way_up.y + 0.5)
	if plan.way_down != DungeonFloor.NOWHERE:
		_put("stairs_down", plan.way_down.x + 0.5, plan.way_down.y + 0.5)


func model_names() -> PackedStringArray:
	var names: PackedStringArray = _batch.model_names()
	names.append_array(_loose.model_names())
	for who: DungeonFloor.Placement in plan.enemies:
		if not ("nemici/" + who.id) in names:
			names.append("nemici/" + who.id)
	return names


## Con [param for_show] ci sono anche i nemici, fermi, i forzieri e le leve: serve a guardare il luogo. Nella partita li mette chi la tiene.
func build(parent: Node3D, for_show: bool = true) -> void:
	_batch.build(parent)
	lights.append_array(_batch.lights())
	if not for_show:
		return
	_loose.build(parent)
	lights.append_array(_loose.lights())
	var everyone: Array[DungeonFloor.Placement] = plan.enemies.duplicate()
	if plan.boss != null:
		everyone.append(plan.boss)
	for who: DungeonFloor.Placement in everyone:
		var figure := VoxelFigure.new(VoxelModel.named("nemici/" + who.id), hash(who.cell))
		figure.position = Vector3((who.cell.x + 0.5) * TILE, 0.0, (who.cell.y + 0.5) * TILE)
		figure.rotation.y = _dice(who.cell.x, who.cell.y, 628) * 0.01
		parent.add_child(figure)


static func _dice(x: int, y: int, faces: int, salt: int = 0) -> int:
	return posmod(hash(Vector3i(x, y, salt)), faces)


## [param number] sceglie fra le varianti del pezzo.
func _put(piece: String, x: float, y: float, quarters: int = 0, batch: ModelBatch = _batch, number: int = 0) -> void:
	batch.add(_kit.pick(piece, number), Transform3D(Basis(Vector3.UP, quarters * PI * 0.5).orthonormalized(), Vector3(x * TILE, 0.0, y * TILE)))


func _is_wall(x: int, y: int) -> bool:
	return not _grid.has(x, y) or _grid.at(x, y) == TileGrid.Tile.WALL


## Vero se c'è una casella scavata nel rettangolo, estremi compresi.
func _is_open_near(x0: int, y0: int, x1: int, y1: int) -> bool:
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			if not _is_wall(x, y):
				return true
	return false


## Si tiene solo la roccia intorno alle stanze: il plastico ha la forma della tana, e il resto è vuoto.
func _carve_rock() -> void:
	var size: int = _grid.size
	var solid: PackedByteArray = []
	solid.resize(size * size)
	for i: int in size * size:
		solid[i] = 1 if _grid.terrain[i] == TileGrid.Tile.WALL else 0
	var kept := func(x: int, y: int) -> bool: return _is_open_near(x - 1, y - 1, x + 2, y + 2)
	for y: int in range(-1, size):
		for x: int in range(-1, size):
			if not kept.call(x, y):
				continue
			var mask: int = CornerTiles.mask_at(solid, size, x, y)
			if mask == 0:
				continue
			var piece: Vector2i = CornerTiles.piece_for(mask)
			_batch.add(_kit.pick("roccia_%d" % piece.x, _dice(x, y, 3)), CornerTiles.place(x, y, piece.y))
			if mask != CornerTiles.FULL:
				continue
			for quarters: int in 4:
				var step: Vector2i = [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT][quarters]
				if not kept.call(x + step.x, y + step.y):
					_put("fianco", x + 1, y + 1, quarters)


func _lay_floor() -> void:
	for y: int in _grid.size:
		for x: int in _grid.size:
			if _is_wall(x, y) and not _is_open_near(x - 1, y - 1, x + 1, y + 1):
				continue
			var style: String = plan.floor_styles[y * _grid.size + x] if not _is_wall(x, y) else ""
			var piece: String = "suolo_" + ("plain" if style == "" else style)
			_put(piece, x + 0.5, y + 0.5, 0 if style == RAIL else _dice(x, y, 4, 2), _batch, _dice(x, y, _kit.variants(piece).size()))


func _place_props() -> void:
	for y: int in _grid.size:
		for x: int in _grid.size:
			var code: String = _grid.decor[y * _grid.size + x]
			if code == "" or not DungeonKit.PIECES.has(code):
				continue
			var piece: String = DungeonKit.PIECES[code]
			_put(piece, x + 0.5, y + 0.5, _dice(x, y, 4, 1) if code in DungeonKit.ANY_TURN else 0, _batch, _dice(x, y, _kit.variants(piece).size()))
