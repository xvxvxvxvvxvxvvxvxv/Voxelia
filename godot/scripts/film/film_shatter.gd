class_name FilmShatter
extends FilmEffect
## La Corona va in pezzi sopra il castello: un lampo, un colpo che arriva fino alla strada, e sei schegge che attraversano il cielo.

const BREAKS: float = 2.4
const OVER := Vector2(8.0, 7.0)
const HEIGHT: float = 13.0
## Verso dove vola ogni scheggia: due passano sopra la testa di chi guarda.
const WAYS: Array[Vector3] = [Vector3(-9.0, 5.5, 4.0), Vector3(-4.5, 7.5, 9.0), Vector3(5.0, 8.0, 8.0), Vector3(10.0, 5.0, 3.0), Vector3(-6.5, 8.0, -6.0), Vector3(7.5, 7.0, -7.0)]

var _crown: Node3D
var _shards: Array[Node3D] = []
var _tails: Array[FilmTail] = []
var _heart := OmniLight3D.new()
var _chips := ChipCloud.new()
var _is_broken: bool = false


func _init() -> void:
	_crown = VoxelModel.named("film/corona").build()
	_crown.scale = Vector3.ONE * 2.4
	add_child(_crown)
	for i: int in FilmCrown.GEMS:
		var shard: Node3D = make_shard(shard_color(i), 3.0, 16.0)
		shard.scale = Vector3.ONE * 2.2
		add_child(shard)
		_shards.append(shard)
		var tail := FilmTail.new(shard_color(i), 6.5)
		tail.step = 0.03
		add_child(tail)
		_tails.append(tail)
	_heart.omni_range = 60.0
	_heart.light_color = Color("fff0d0")
	add_child(_heart)
	add_child(_chips)


## In aria rallentano e poi scendono: restano nel cielo abbastanza da seguirle con gli occhi.
func _path(time: float, index: int) -> Vector3:
	var since: float = maxf(0.0, time - BREAKS)
	var way: Vector3 = WAYS[index]
	var far: float = 1.7 * (1.0 - exp(-1.5 * since)) + 0.42 * since
	return way * far + Vector3.DOWN * 0.32 * since * since


func see(time: float) -> void:
	position = stage.spot(OVER, HEIGHT)
	var since: float = time - BREAKS
	var strain: float = ramp(time, 0.6, BREAKS)
	_crown.visible = since < 0.06
	_crown.rotation = Vector3(0.06 * sin(time * 31.0) * strain, time * (0.7 + strain * 1.5), 0.05 * sin(time * 27.0) * strain)
	for i: int in FilmCrown.GEMS:
		(_crown.get_node("g%d" % i) as MeshInstance3D).set_instance_shader_parameter(&"flash", Color(shard_color(i), 0.3 + 0.7 * strain))
		_shards[i].visible = since >= 0.0
		_shards[i].position = _path(time, i)
		_shards[i].rotation = Vector3(time * 3.0 + i, i * 1.1, time * 2.2)
		_tails[i].follow(_path.bind(i), time, BREAKS, 99.0)
	_heart.light_energy = ArtDirection.lit(1.5 + 3.5 * strain * (0.8 + 0.2 * sin(time * 40.0)) if since < 0.0 else 16.0 * exp(-2.6 * since))
	stage.flash = 0.85 * exp(-5.0 * since) if since >= 0.0 else 0.0
	stage.flash_tone = Color("fff4dc")
	stage.shake = 0.13 * ramp(time, 2.2, 2.5) * (1.0 - ramp(time, 2.7, 4.0))
	if since >= 0.0 and not _is_broken and since < 0.4:
		_chips.burst(Vector3.ZERO, 180, Color("ffc94a", 1.6), Vector3.ZERO, 6.5, 5.0, 0.7, 2.4)
	_is_broken = since >= 0.0
