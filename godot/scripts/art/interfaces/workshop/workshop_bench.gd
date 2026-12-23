class_name WorkshopBench
extends SubViewport
## Il banco con il vassoio dei pezzi: 24 vaschette foderate di panno, e in ognuna l'oggetto vero, in 3D.

const COLUMNS: int = 6
const ROWS: int = 4
const WELL: float = 3.0
const WALL: float = 0.32
const DEPTH: float = 1.1
const RIM: float = 0.75
## Quante unità di banco stanno nell'altezza dell'immagine.
const TALL: float = 25.4
const LENS: float = 15.0
const TILT: float = 11.0

var camera := Camera3D.new()
var _things: Array[Node3D] = []
var _lift: float = 0.0
var _picked: int = -1


func _init(measure: Vector2i) -> void:
	size = measure
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	WorkshopCraft.light_up(self)
	_build_tray()
	# Bloccata in larghezza: se il banco si allunga si vede più legno, non un vassoio più grande.
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(LENS * 0.5)) * measure.x / measure.y))
	var away: float = TALL * 0.5 / tan(deg_to_rad(LENS * 0.5))
	var tilt: float = deg_to_rad(TILT)
	var aim := Vector3(0.0, 0.0, 2.6)
	camera.far = 300.0
	add_child(camera)
	camera.position = aim + Vector3(0.0, cos(tilt), sin(tilt)) * away
	camera.rotation = Vector3(-PI * 0.5 + tilt, 0.0, 0.0)


static func seat(index: int) -> Vector3:
	var pitch: float = WELL + WALL
	return Vector3((index % COLUMNS - (COLUMNS - 1) * 0.5) * pitch, 0.0, (floori(index / float(COLUMNS)) - (ROWS - 1) * 0.5) * pitch)


func _build_tray() -> void:
	var bench := MeshInstance3D.new()
	var top := BoxMesh.new()
	top.size = Vector3(60.0, 1.0, 60.0)
	bench.mesh = top
	var planks := ShaderMaterial.new()
	planks.shader = load("res://shaders/bench_wood.gdshader")
	planks.set_shader_parameter(&"light_tone", Color("5d3d2b"))
	planks.set_shader_parameter(&"dark_tone", Color("38231a"))
	planks.set_shader_parameter(&"plank", 6.6)
	bench.material_override = planks
	bench.position.y = -0.9
	add_child(bench)
	var birch: ShaderMaterial = WorkshopCraft.wood()
	var cross: ShaderMaterial = WorkshopCraft.wood(WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, Vector3.BACK)
	var pitch: float = WELL + WALL
	var wide: float = COLUMNS * pitch - WALL
	var deep: float = ROWS * pitch - WALL
	var base := WorkshopCraft.block(Vector3(wide + RIM, 0.3, deep + RIM), Vector3(0.0, -0.25, 0.0), WorkshopCraft.felt())
	add_child(base)
	# Le sponde: quelle lunghe passano davanti a quelle corte, con gli incastri a pettine agli angoli.
	for side: float in [-1.0, 1.0]:
		add_child(WorkshopCraft.block(Vector3(wide + RIM * 2.0, DEPTH + 0.5, RIM), Vector3(0.0, DEPTH * 0.5 - 0.15, side * (deep + RIM) * 0.5), birch, 0.12))
		add_child(WorkshopCraft.block(Vector3(RIM, DEPTH + 0.44, deep), Vector3(side * (wide + RIM) * 0.5, DEPTH * 0.5 - 0.15, 0.0), cross, 0.1))
	for column: int in range(1, COLUMNS):
		add_child(WorkshopCraft.block(Vector3(WALL, DEPTH, deep), Vector3((column - COLUMNS * 0.5) * pitch, DEPTH * 0.5, 0.0), cross, 0.05))
	for row: int in range(1, ROWS):
		for column: int in COLUMNS:
			add_child(WorkshopCraft.block(Vector3(WELL, DEPTH - 0.08, WALL), Vector3(seat(column).x, DEPTH * 0.5 - 0.04, (row - ROWS * 0.5) * pitch), birch, 0.05))


## Il rettangolo sullo schermo di una vaschetta, al livello delle sponde.
func well_rect(index: int) -> Rect2:
	var middle: Vector3 = seat(index) + Vector3.UP * DEPTH
	var half: float = WELL * 0.5
	var first: Vector2 = camera.unproject_position(middle + Vector3(-half, 0.0, -half))
	return Rect2(first, camera.unproject_position(middle + Vector3(half, 0.0, half)) - first)


func lay(items: Array[GearItem], picked: int) -> void:
	for thing: Node3D in _things:
		thing.free()
	_things.clear()
	_picked = picked
	for i: int in items.size():
		var thing := MeshInstance3D.new()
		thing.mesh = VoxelModel.named(items[i].model_name()).whole()
		var flat: Basis = Basis(Vector3.RIGHT, deg_to_rad(-62.0 if items[i].type not in ItemStudio.LONG else -84.0))
		var turn: Basis = flat * (Basis(Vector3.BACK, deg_to_rad(-42.0)) if items[i].type in ItemStudio.LONG else Basis(Vector3.UP, deg_to_rad(-20.0)))
		thing.transform = _bedded(thing.mesh, turn)
		thing.position += seat(i)
		thing.set_meta(&"rest", thing.position)
		add_child(thing)
		_things.append(thing)
	_lift = 0.0 if picked < 0 else _lift


## Coricato sul panno: sta nella vaschetta e tocca il fondo.
static func _bedded(mesh: Mesh, turn: Basis) -> Transform3D:
	var box: AABB = Transform3D(turn, Vector3.ZERO) * mesh.get_aabb()
	var scale: float = minf(WELL * 0.94 / maxf(box.size.x, box.size.z), 1.45)
	return Transform3D(turn.scaled(Vector3.ONE * scale), Vector3(-box.get_center().x, -box.position.y, -box.get_center().z) * scale - Vector3.UP * 0.06)


## Quello scelto si solleva dalla vaschetta.
func _process(delta: float) -> void:
	if _picked < 0 or _picked >= _things.size():
		return
	_lift = lerpf(_lift, 1.0, 1.0 - exp(-10.0 * delta))
	var thing: Node3D = _things[_picked]
	thing.position = (thing.get_meta(&"rest") as Vector3) + Vector3(0.0, 1.5 * _lift, 0.0)
