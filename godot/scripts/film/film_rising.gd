class_name FilmRising
extends FilmEffect
## Il signore del dungeon si disfa, e dal suo posto si alza il frammento.

const AT := Vector2(0.0, 0.6)
const BRIGHT := Vector2(3.0, 3.25)

var _color: Color
var _shard: Node3D
var _motes := FilmMotes.new("holy", 9)
var _chips := ChipCloud.new()
var _next_puff: float = 0.7


func _init(dungeon: String) -> void:
	_color = shard_color(maxi(0, GameTables.list("dungeon", "SHARDS").find(dungeon)))
	_shard = make_shard(_color, 2.0, 9.0)
	add_child(_shard)
	add_child(_motes)
	add_child(_chips)


func see(time: float) -> void:
	position = stage.spot(AT)
	var boss: VoxelFigure = stage.cast.get("boss")
	if boss != null:
		boss.set_meta(&"rim", Color(_color, 0.0))
		boss.gaze = stage.spot(Vector2(0.0, 3.0), 1.2)
	var shown: float = ramp(time, 0.2, 1.4)
	_shard.position.y = lerpf(0.5, 2.0, ramp(time, 0.4, 5.0)) + 0.06 * sin(time * 2.2)
	_shard.rotation = Vector3(0.0, time * 1.3, 0.3)
	_shard.scale = Vector3.ONE * maxf(0.01, shown)
	var bloom: float = ramp(time, BRIGHT.x - 0.5, BRIGHT.x) * (1.0 - ramp(time, BRIGHT.y, BRIGHT.y + 1.4))
	(_shard.get_node("lamp") as OmniLight3D).light_energy = ArtDirection.lit(shown * (2.2 + 0.4 * sin(time * 3.0)) + bloom * 5.0)
	_motes.position.y = _shard.position.y
	_motes.see(time, shown)
	stage.flash = 0.28 * bloom
	stage.flash_tone = _color.lerp(Color.WHITE, 0.75)
	if time < _next_puff - 0.5:
		_next_puff = 0.7
	if time > _next_puff and time < 4.0:
		_next_puff = time + 0.12
		_chips.burst(Vector3(0.0, 0.8, -0.8), 5, Color(_color, 1.7), Vector3.UP * 1.6, 0.9, 1.4, -0.12, 1.4)
