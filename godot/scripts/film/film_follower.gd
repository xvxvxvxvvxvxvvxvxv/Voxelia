class_name FilmFollower
extends FilmEffect
## Un pulviscolo che accompagna una comparsa: l'ombra viola che comincia a stare intorno a Malakar.

var _motes: FilmMotes
var _who: String
var _when: Vector2
var _lamp := OmniLight3D.new()


func _init(kind: String, who: String, when: Vector2) -> void:
	_who = who
	_when = when
	_motes = FilmMotes.new(kind)
	add_child(_motes)
	_lamp.light_color = Color("8a3cff")
	_lamp.omni_range = 4.0
	add_child(_lamp)


func see(time: float) -> void:
	var figure: VoxelFigure = stage.cast.get(_who)
	if figure == null:
		return
	var amount: float = ramp(time, _when.x, _when.y)
	_motes.position = figure.position + Vector3.UP * 1.4
	_motes.see(time + 5.0, amount)
	_lamp.position = figure.position + Vector3(0.0, 1.0, 0.7)
	_lamp.light_energy = ArtDirection.lit(1.6) * amount * (0.85 + 0.15 * sin(time * 5.0))
	_lamp.visible = amount > 0.01
