class_name FilmActor
extends RefCounted
## Una comparsa di un filmato: chi è, da dove a dove cammina, quando appare e sparisce. I tempi sono dall'inizio della scena.

## Partenza e arrivo sono morbidi: si accelera e si rallenta in questo tempo.
const SOFT_START: float = 0.45

var id: String
## Chi è: un personaggio («ronda»), l'eroe ([code]"hero"[/code]) o un signore dei dungeon («re_goblin»). Vuoto se è un oggetto di scena.
var who: String = ""
## Il pezzo di codice dell'originale che costruisce l'oggetto di scena, da rifare a mano («FRMEM[0].act[1].L»).
var prop: String = ""
## Il cammino in caselle; un punto solo se sta fermo.
var path: PackedVector2Array = []
var speed: float = 1.5
var starts: float = 0.0
## Dove guarda da fermo: «N», «S», «E», «W», «cam», il nome di un'altra comparsa, o una direzione «x,y». Vuoto = come viene.
var facing: String = ""
## Il gesto che fa («hammer», «sad»), vuoto se nessuno.
var gesture: String = ""
## Da quando a quando parla.
var talk := Vector2(-1.0, -1.0)
## Quando comincia ad apparire o a sparire, e in quanto tempo. x negativo = mai.
var fade_in := Vector2(-1.0, 0.0)
var fade_out := Vector2(-1.0, 0.0)
var has_shadow: bool = true


static func from_table(data: Dictionary) -> FilmActor:
	var actor := FilmActor.new()
	actor.id = data["id"]
	actor.who = "hero" if data.has("hero") else data.get("boss", data.get("n", ""))
	if data.get("L") is Dictionary:
		actor.prop = data["L"]["$code"]
	# Un posto calcolato dal codice dell'originale (capita nell'arrembaggio) è da rifare a mano: qui vale il centro della scena.
	var still: Array = [data["p"]] if data.get("p") is Array else [[0.0, 0.0]]
	for point: Array in data.get("go", still):
		actor.path.append(_pair(point))
	actor.speed = data.get("v", actor.speed)
	actor.starts = data.get("t0", 0.0)
	var where: Variant = data.get("f", "")
	actor.facing = "%s,%s" % where if where is Array else str(where)
	actor.gesture = data.get("an", "")
	actor.talk = _pair(data.get("talk", [-1.0, -1.0]))
	actor.fade_in = _pair(data.get("in", [-1.0, 0.0]))
	actor.fade_out = _pair(data.get("out", [-1.0, 0.0]))
	actor.has_shadow = not data.has("noshadow")
	return actor


func at(time: float) -> Vector2:
	var left: float = _walked(time)
	for i: int in range(1, path.size()):
		var leg: float = path[i - 1].distance_to(path[i])
		if left <= leg:
			return path[i - 1].lerp(path[i], left / leg) if leg > 0.0 else path[i]
		left -= leg
	return path[-1]


func is_walking(time: float) -> bool:
	return path.size() > 1 and time > starts and time < starts + _length() / speed + _softness()


func is_talking(time: float) -> bool:
	return talk.x >= 0.0 and time >= talk.x and time < talk.y


func opacity(time: float) -> float:
	var amount: float = 1.0
	if fade_in.x >= 0.0:
		amount *= smoothstep(fade_in.x, fade_in.x + fade_in.y, time)
	if fade_out.x >= 0.0:
		amount *= 1.0 - smoothstep(fade_out.x, fade_out.x + fade_out.y, time)
	return amount


## Quanta strada ha fatto.
func _walked(time: float) -> float:
	var soft: float = _softness()
	var total: float = _length()
	var going: float = time - starts
	var arrives: float = total / speed + soft
	if going <= 0.0 or total <= 0.0:
		return 0.0
	if going >= arrives:
		return total
	if going < soft:
		return speed * going * going / (2.0 * soft)
	if going > arrives - soft:
		return total - speed * (arrives - going) * (arrives - going) / (2.0 * soft)
	return speed * (going - soft / 2.0)


func _softness() -> float:
	return minf(SOFT_START, _length() / speed)


func _length() -> float:
	var total: float = 0.0
	for i: int in range(1, path.size()):
		total += path[i - 1].distance_to(path[i])
	return total


static func _pair(values: Array) -> Vector2:
	return Vector2(values[0], values[1])
