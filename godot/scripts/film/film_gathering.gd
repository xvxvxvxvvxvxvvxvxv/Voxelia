class_name FilmGathering
extends FilmCrown
## Il Primo Re forgia la Corona: le sei gemme arrivano una alla volta, girano intorno e si incastrano. L'ultima accende tutto.

const FIRST: float = 1.3
const EVERY: float = 0.82
const FLIGHT: float = 1.9

var _tails: Array[FilmTail] = []
var _sparks := ChipCloud.new()
var _halo := FilmMotes.new("holy")
var _landed: int = 0


func _init(at: Vector2, height: float) -> void:
	super(at, height, false)
	for i: int in GEMS:
		var tail := FilmTail.new(shard_color(i), 1.1)
		add_child(tail)
		_tails.append(tail)
	add_child(_halo)
	add_child(_sparks)


func _lands(index: int) -> float:
	return FIRST + index * EVERY + FLIGHT


## La strada di una gemma: una spirale che si stringe e scende al suo posto. Nel riferimento della Corona.
func _path(time: float, index: int, turn: Basis) -> Vector3:
	var home: Vector3 = turn * homes[index]
	var left: float = clampf((_lands(index) - time) / FLIGHT, 0.0, 1.0)
	var angle: float = atan2(home.x, home.z) + left * left * 4.4
	var radius: float = Vector2(home.x, home.z).length() + 3.4 * smoothstep(0.0, 1.0, left)
	return Vector3(sin(angle) * radius, home.y + 1.7 * sin(left * PI * 0.55) * left + 0.25 * sin(time * 5.0 + index) * left, cos(angle) * radius)


func see(time: float) -> void:
	position = stage.spot(_at, _height + 0.06 * sin(time * 1.3))
	body.rotation.y = 0.5
	var turn := Basis(Vector3.UP, 0.5)
	var landed: int = 0
	var glow: float = 0.25
	for i: int in GEMS:
		var lands: float = _lands(i)
		var starts: float = lands - FLIGHT
		gems[i].visible = time > starts
		gems[i].position = turn.inverse() * _path(time, i, turn)
		var pop: float = maxf(0.0, 1.0 - absf(time - lands) / 0.45) if time > lands else 0.0
		shine(i, 0.55 if time < lands else 0.18 + 0.7 * pop)
		_tails[i].follow(_path.bind(i, turn), time, starts, lands)
		if time >= lands:
			landed += 1
			glow += 0.42 + pop * 1.6
			if _landed < landed:
				_sparks.burst(turn * homes[i] * 1.05, 14, Color(shard_color(i), 2.0), turn * homes[i].normalized() * 1.2 + Vector3.UP, 1.1, 0.7, 0.5, 0.7)
	_landed = landed
	# Con tutte e sei la Corona è una cosa sola: un respiro di luce, non un lampo che acceca.
	var whole: float = ramp(time, _lands(5), _lands(5) + 0.5) * (1.0 - 0.55 * ramp(time, _lands(5) + 0.5, _lands(5) + 2.0))
	lamp.light_energy = ArtDirection.lit(glow + whole * 3.0)
	_halo.position.y = 0.6
	_halo.see(time, clampf(glow * 0.25 + whole, 0.0, 1.0))
