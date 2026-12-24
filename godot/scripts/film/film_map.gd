class_name FilmMap
extends FilmEffect
## La missione del Re, sul banco: la Corona vuota al centro e, intorno, i sei luoghi. Si accendono uno alla volta, e un filo rosso li lega
## alla gemma che manca.

const RADIUS: float = 3.5
const FIRST: float = 0.4
const EVERY: float = 0.62
## Che cosa rappresenta ogni luogo: modello e grandezza.
const PLACES: Array = [["tana/totem", 0.55], ["cripta/tomba_0", 0.55], ["film/piramide", 0.05], ["film/ghiaccio_0", 0.42], ["fucina/incudine", 0.8], ["arredi/boat", 0.42]]

var _shards: Array[Node3D] = []
var _threads: Array[MeshInstance3D] = []
var _ends: PackedVector3Array = []
var _pins: Array[Node3D] = []


func _init() -> void:
	var table := ShaderMaterial.new()
	table.shader = load("res://shaders/bench_wood.gdshader")
	table.set_shader_parameter(&"plank", 3.1)
	add_child(ArtDirection.box(Vector3(70.0, 1.0, 70.0), Vector3(0.0, -0.5, 0.0), table))
	add_child(_disc(1.35, 0.16, WorkshopCraft.wood(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK)))
	var crown: Node3D = VoxelModel.named("film/corona").build()
	crown.position.y = 0.16
	add_child(crown)
	var red := StandardMaterial3D.new()
	red.albedo_color = WorkshopCraft.RED
	red.roughness = 0.9
	for i: int in PLACES.size():
		(crown.get_node("g%d" % i) as Node3D).hide()
		var angle: float = i * TAU / 6.0
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var base: Node3D = _disc(0.82, 0.14, WorkshopCraft.wood())
		base.position = out * RADIUS
		add_child(base)
		var piece: Node3D = VoxelModel.named(PLACES[i][0] as String).build()
		piece.scale = Vector3.ONE * (PLACES[i][1] as float)
		piece.position = out * RADIUS + Vector3(-0.12, 0.14, -0.1)
		add_child(piece)
		var shard: Node3D = make_shard(shard_color(i), 1.0, 3.2)
		shard.scale = Vector3.ONE * 0.5
		add_child(shard)
		_shards.append(shard)
		var thread := MeshInstance3D.new()
		var rod := BoxMesh.new()
		rod.size = Vector3(0.035, 0.035, 1.0)
		rod.material = red
		thread.mesh = rod
		add_child(thread)
		_threads.append(thread)
		_ends.append(out)


static func _disc(radius: float, tall: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = tall
	mesh.radial_segments = 64
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position.y = tall * 0.5
	return node


func see(time: float) -> void:
	for i: int in _shards.size():
		var lit: float = ramp(time, FIRST + i * EVERY, FIRST + i * EVERY + 0.9)
		var out: Vector3 = _ends[i]
		_shards[i].visible = lit > 0.0
		_shards[i].position = out * (RADIUS + 0.42) + Vector3.UP * (0.3 + 0.9 * (1.0 - lit) + 0.05 * sin(time * 2.0 + i))
		_shards[i].rotation.y = time + i
		(_shards[i].get_node("lamp") as OmniLight3D).light_energy = ArtDirection.lit(1.5) * lit
		# Il filo parte dalla corona e arriva al luogo insieme alla sua luce.
		var from: Vector3 = out * 0.82 + Vector3.UP * 0.42
		var to: Vector3 = from.lerp(out * (RADIUS - 0.82) + Vector3.UP * 0.16, lit)
		_threads[i].visible = lit > 0.02
		if _threads[i].visible:
			_threads[i].look_at_from_position(global_transform * ((from + to) * 0.5), global_transform * to)
			_threads[i].scale.z = from.distance_to(to)
