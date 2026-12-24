class_name FilmCrown
extends FilmEffect
## La Corona di Voxel intera, sospesa o sul suo piedistallo: le gemme respirano, e la luce che fanno si vede sulle cose vicine.

const GEMS: int = 6

var body: Node3D
var gems: Array[MeshInstance3D] = []
var homes: PackedVector3Array = []
var lamp := OmniLight3D.new()
var _at: Vector2
var _height: float
var _force: float
var _red: bool = false


## [param on_pedestal]: il piedistallo sotto, e la Corona poggia lì. [param is_red]: la luce di quando qualcosa la chiama.
func _init(at: Vector2, height: float, on_pedestal: bool, force: float = 1.0, is_red: bool = false) -> void:
	_at = at
	_height = height
	_force = force
	_red = is_red
	body = VoxelModel.named("film/corona").build()
	add_child(body)
	for i: int in GEMS:
		gems.append(body.get_node("g%d" % i) as MeshInstance3D)
		homes.append(gems[i].position)
	if on_pedestal:
		var foot: Node3D = VoxelModel.named("film/piedistallo").build()
		foot.position.y = -height
		foot.name = "foot"
		add_child(foot)
	lamp.light_color = Color("ff3a2a") if is_red else Color("ffcf70")
	lamp.omni_range = 7.0
	lamp.position.y = 0.9
	add_child(lamp)


func see(time: float) -> void:
	position = stage.spot(_at, _height)
	body.rotation.y = 0.5
	var breath: float = 0.5 + 0.5 * sin(time * (3.2 if _red else 1.7))
	for i: int in GEMS:
		shine(i, (0.10 + 0.22 * breath) * _force)
	lamp.light_energy = ArtDirection.lit(1.3 + 0.7 * breath) * _force


func shine(index: int, amount: float) -> void:
	gems[index].set_instance_shader_parameter(&"flash", Color(shard_color(index).lerp(Color.WHITE, 0.3), amount))
