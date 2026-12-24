class_name ShardCrown
extends TextureRect
## La Corona da ricomporre: sei spicchi d'oro con la loro gemma. Quelli che mancano sono sagome di legno grezzo, che tengono il posto.

## Un colore per frammento, nell'ordine di SHARDS: gli stessi del modello «diario/corona».
const COLORS: Array[Color] = [Color("4fb84a"), Color("8d58cc"), Color("e3a12c"), Color("8fd4ef"), Color("e2532a"), Color("1f9a93")]
## Lontano dall'eroe: lo shader dei voxel apre un foro fra lui e la telecamera, e qui non deve arrivare.
const FAR := Vector3(0.0, 0.0, 4000.0)
const TOWARDS_TEXT: float = -0.18

var found: Array[bool] = [false, false, false, false, false, false]
var selected: int = 0
var _studio := SubViewport.new()
var _crown := Node3D.new()
var _pieces: Array[MeshInstance3D] = []
var _lamps: Array[OmniLight3D] = []
var _angle: float = 0.0
var _out: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _clock: float = 0.0


func _init(shards: Array[String], measure: Vector2i) -> void:
	custom_minimum_size = measure
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_studio.size = measure
	_studio.transparent_bg = true
	WorkshopCraft.light_up(_studio)
	HeroStand.crisp(_studio)
	add_child(_studio)
	texture = _studio.get_texture()
	_studio.add_child(_crown)
	_crown.position = FAR
	_add_plate()
	var raw: ShaderMaterial = WorkshopCraft.wood(Color("c79c69"), Color("94693f"), Vector3.UP)
	var model: VoxelModel = VoxelModel.named("diario/corona")
	var order: Array = GameTables.list("dungeon", "SHARDS")
	for i: int in 6:
		found[i] = order[i] in shards
		var piece := MeshInstance3D.new()
		piece.mesh = model.parts[&"f%d" % i]
		piece.material_override = null if found[i] else raw
		_crown.add_child(piece)
		_pieces.append(piece)
		var lamp := OmniLight3D.new()
		lamp.light_color = COLORS[i].lerp(Color.WHITE, 0.15)
		lamp.omni_range = 2.2
		lamp.position = _way(i) * 1.95 + Vector3.UP * 0.5
		_crown.add_child(lamp)
		_lamps.append(lamp)
	# Il globo in cima torna al suo posto con l'ultimo frammento.
	var globe := MeshInstance3D.new()
	globe.mesh = model.parts[&"globo"]
	globe.material_override = null if found.all(func(one: bool) -> bool: return one) else raw
	_crown.add_child(globe)
	var camera := Camera3D.new()
	camera.fov = 25.5
	_studio.add_child(camera)
	camera.position = FAR + Vector3(0.0, 4.6, 9.6)
	camera.look_at_from_position(camera.position, FAR + Vector3(0.0, 1.06, 0.0))


func show_shard(index: int, at_once: bool = false) -> void:
	selected = index
	if at_once:
		_angle = _wanted_angle()
		_out[index] = 1.0
		_place()


static func _way(index: int) -> Vector3:
	return Vector3.RIGHT.rotated(Vector3.UP, -index * TAU / 6.0)


func _wanted_angle() -> float:
	return selected * TAU / 6.0 - PI * 0.5 + TOWARDS_TEXT


func _process(delta: float) -> void:
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	_clock += real
	_angle = lerp_angle(_angle, _wanted_angle(), 1.0 - exp(-6.0 * real))
	for i: int in 6:
		_out[i] = move_toward(_out[i], 1.0 if i == selected else 0.0, real * 3.5)
	_place()


func _place() -> void:
	_crown.rotation.y = _angle + sin(_clock * 0.5) * 0.03
	for i: int in 6:
		var lift: float = smoothstep(0.0, 1.0, _out[i])
		_pieces[i].position = _way(i) * (0.07 + 0.26 * lift) + Vector3.UP * 0.1 * lift
		_lamps[i].visible = found[i] and lift > 0.01
		_lamps[i].light_energy = lift * (0.9 + 0.1 * sin(_clock * 2.6))
		if found[i]:
			_pieces[i].set_instance_shader_parameter(&"flash", Color(COLORS[i], lift * 0.10))


func _add_plate() -> void:
	for ring: Array in [[1.95, 0.12, -0.08, WorkshopCraft.wood()], [2.12, 0.14, -0.2, WorkshopCraft.wood(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK)]]:
		var disc := CylinderMesh.new()
		disc.top_radius = ring[0]
		disc.bottom_radius = ring[0]
		disc.height = ring[1]
		disc.radial_segments = 72
		var node := MeshInstance3D.new()
		node.mesh = disc
		node.material_override = ring[3] as Material
		node.position.y = ring[2]
		_crown.add_child(node)


## La gemma di un frammento da disegnare in una riga: tagliata e del suo colore, o solo il suo posto vuoto.
static func draw_gem(canvas: CanvasItem, middle: Vector2, half: float, color: Color, is_found: bool) -> void:
	var points: PackedVector2Array = [middle + Vector2(0.0, -half), middle + Vector2(half * 0.8, 0.0), middle + Vector2(0.0, half), middle + Vector2(-half * 0.8, 0.0)]
	if not is_found:
		canvas.draw_colored_polygon(points, Color(WorkshopTheme.INK, 0.13))
		canvas.draw_polyline(points + PackedVector2Array([points[0]]), Color(WorkshopTheme.INK, 0.45), 2.0, true)
		return
	var rim: PackedVector2Array = []
	for point: Vector2 in points:
		rim.append(middle + (point - middle) * 1.2)
	canvas.draw_colored_polygon(rim, WorkshopTheme.INK)
	canvas.draw_colored_polygon(points, color)
	canvas.draw_colored_polygon([points[0], points[1], middle], color.lightened(0.42))
	canvas.draw_colored_polygon([points[0], points[3], middle], color.lightened(0.2))
	canvas.draw_colored_polygon([points[2], points[3], middle], color.darkened(0.22))
