class_name FilmFall
extends FilmEffect
## Una scheggia della Corona arriva dal cielo, si pianta a terra e resta lì a brillare, sola.

const HITS: float = 1.5
const FROM := Vector3(-9.0, 19.0, -26.0)

var _color: Color
var _at: Vector2
var _shard: Node3D
var _tail: FilmTail
var _burst := OmniLight3D.new()
var _chips := ChipCloud.new()
var _motes := FilmMotes.new("holy", 5)
var _is_down: bool = false


func _init(index: int, at: Vector2) -> void:
	_color = shard_color(index)
	_at = at
	_shard = make_shard(_color, 1.6, 7.0)
	add_child(_shard)
	_tail = FilmTail.new(_color, 3.4)
	_tail.step = 0.016
	add_child(_tail)
	_burst.light_color = _color.lerp(Color.WHITE, 0.4)
	_burst.omni_range = 24.0
	_burst.position.y = 2.0
	add_child(_burst)
	add_child(_motes)
	add_child(_chips)


func _path(time: float) -> Vector3:
	var left: float = 1.0 - clampf(time / HITS, 0.0, 1.0)
	return FROM * left


func see(time: float) -> void:
	position = stage.spot(_at)
	var is_down: bool = time >= HITS
	_shard.position = _path(time) + (Vector3.DOWN * 0.22 if is_down else Vector3.ZERO)
	_shard.rotation = Vector3(-0.42, 0.5, 0.26) if is_down else Vector3(time * 9.0, 0.5, time * 6.0)
	_shard.scale = Vector3.ONE * (1.15 if is_down else 1.5)
	_tail.follow(_path, time, -1.0, HITS)
	var since: float = time - HITS
	var pulse: float = 0.8 + 0.2 * sin(time * 2.6)
	(_shard.get_node("lamp") as OmniLight3D).light_energy = ArtDirection.lit((1.8 * pulse + 5.0 * exp(-3.0 * since)) if is_down else 3.0)
	_burst.light_energy = ArtDirection.lit(9.0 * exp(-6.0 * since)) if is_down else 0.0
	_burst.visible = is_down and since < 1.2
	stage.flash = 0.5 * exp(-9.0 * since) if is_down else 0.0
	stage.flash_tone = _color.lerp(Color.WHITE, 0.6)
	stage.shake = 0.10 * exp(-5.0 * since) if is_down else 0.0
	_motes.position.y = 1.4
	_motes.see(time, 0.5 * ramp(since, 0.3, 1.5))
	if is_down and not _is_down and since < 0.4:
		_chips.burst(Vector3.UP * 0.1, 90, Color(_color, 2.0), Vector3.UP * 5.0, 2.4, 1.3, 1.0, 1.3)
		_chips.burst(Vector3.UP * 0.1, 120, Color("cfc6b4") if stage.scene.zone != "forest" else Color("5d4a2e"), Vector3.UP * 3.6, 2.8, 1.7, 1.0, 1.1)
	_is_down = is_down
