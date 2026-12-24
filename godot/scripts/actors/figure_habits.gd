class_name FigureHabits
extends RefCounted
## Quello che fa la gente mentre vive: il fabbro batte, la cuoca mescola, il vecchio si appoggia. Gesti che girano da soli, piano.
## Il nome è quello del modo di stare fermi nei dati dell'originale (tabella NPS); chi non ne ha uno suo respira e si guarda intorno.

const BODY := FigurePose.Part.BODY
const HEAD := FigurePose.Part.HEAD
const LEFT := FigurePose.Part.ARM_LEFT
const RIGHT := FigurePose.Part.ARM_RIGHT
const ROOT := FigurePose.Part.ROOT
const HELD := FigurePose.Part.HELD_RIGHT
const LANTERN := FigurePose.Part.HELD_LEFT
const SMOOTH := FigureMotion.Ease.SMOOTH
const FALL := FigureMotion.Ease.FALL
const SNAP := FigureMotion.Ease.SNAP
## Quanto dura un giro, in secondi. Chi manca fa in due secondi e mezzo.
const SECONDS: Dictionary[StringName, float] = {
	&"hammer": 1.1, &"stir": 1.9, &"wipe": 1.5, &"sweep": 1.7, &"chop": 1.3, &"old": 5.0, &"pray": 6.0, &"read": 6.0, &"write": 1.4, &"proud": 7.0,
	&"guard": 7.0, &"sad": 6.0, &"kid": 1.6, &"nervous": 2.2, &"sleep": 4.5, &"look": 6.0, &"count": 1.8, &"lute": 1.2, &"fan": 0.9, &"drink": 4.0, &"shout": 2.6,
}
## Chi fa le stesse cose di un altro.
const LIKE: Dictionary[StringName, StringName] = {
	&"declaim": &"shout", &"laugh": &"shout", &"paint": &"write", &"mill": &"stir", &"pitch": &"sweep", &"bow": &"proud", &"tired": &"sad", &"angry": &"nervous",
	&"drunk": &"stunned", &"drill": &"sword2", &"kungfu": &"sword2", &"dance": &"kid", &"fish": &"read",
}

static var _made: Dictionary[StringName, FigureMotion] = {}


## Il gesto di un'abitudine, o niente se basta stare fermi.
static func named(habit: StringName) -> FigureMotion:
	if _made.is_empty():
		_make()
	return _made.get(LIKE.get(habit, habit) as StringName)


static func seconds(habit: StringName) -> float:
	return SECONDS.get(LIKE.get(habit, habit) as StringName, 2.5)


static func names() -> Array[StringName]:
	if _made.is_empty():
		_make()
	return _made.keys()


static func _make() -> void:
	_made[&"hammer"] = _loop([
		[0.0, SMOOTH, {BODY: [14, 10, 0], HEAD: [14, -6, 0], RIGHT: [-128, 0, 8], LEFT: [-48, 12, 0], HELD: [60, 0, 0]}],
		[1.0, FALL, {BODY: [24, -8, 0], HEAD: [8, 4, 0], RIGHT: [-58, -6, 4], LEFT: [-50, 14, 0], HELD: [100, 0, 0]}],
		[1.2, SNAP, {RIGHT: [-68, -6, 4]}]])
	_made[&"stir"] = _loop([
		[0.0, SMOOTH, {BODY: [10, -6, 0], HEAD: [16, 0, 0], RIGHT: [-56, -18, 0], LEFT: [-20, 0, -10]}],
		[0.5, SMOOTH, {RIGHT: [-68, 0, 0]}], [1.0, SMOOTH, {BODY: [10, 6, 0], RIGHT: [-56, 20, 0]}], [1.5, SMOOTH, {RIGHT: [-46, 0, 0]}]])
	_made[&"wipe"] = _loop([
		[0.0, SMOOTH, {BODY: [8, -8, 0], HEAD: [10, 0, 0], RIGHT: [-58, -22, 0], LEFT: [-14, 0, -8]}], [1.0, SMOOTH, {BODY: [8, 8, 0], RIGHT: [-58, 22, 0]}]])
	_made[&"sweep"] = _loop([
		[0.0, SMOOTH, {BODY: [16, -20, 0], HEAD: [10, 8, 0], RIGHT: [-48, -20, 0], LEFT: [-58, -14, 0]}], [1.0, SMOOTH, {BODY: [16, 20, 0], HEAD: [10, -8, 0], RIGHT: [-40, 16, 0], LEFT: [-46, 22, 0]}]])
	_made[&"chop"] = _loop([
		[0.0, SMOOTH, {BODY: [-6, 0, 0], HEAD: [4, 0, 0], RIGHT: [-150, 0, 0], LEFT: [-140, 12, 0]}], [1.0, FALL, {BODY: [28, 0, 0], RIGHT: [-50, 0, 0], LEFT: [-46, 12, 0]}], [1.4, SNAP, {BODY: [22, 0, 0]}]])
	_made[&"old"] = _loop([
		[0.0, SMOOTH, {BODY: [20, 0, 0], HEAD: [-6, 0, 0], RIGHT: [-30, 0, 4], LEFT: [14, 0, -4]}], [1.0, SMOOTH, {BODY: [23, 4, 0], HEAD: [-4, 14, 0], RIGHT: [-33, 0, 4]}]])
	_made[&"pray"] = _loop([
		[0.0, SMOOTH, {BODY: [8, 0, 0], HEAD: [28, 0, 0], RIGHT: [-88, -30, 0], LEFT: [-88, 30, 0]}], [1.0, SMOOTH, {BODY: [11, 0, 0], HEAD: [32, 0, 0]}]])
	_made[&"read"] = _loop([
		[0.0, SMOOTH, {BODY: [4, 0, 0], HEAD: [24, -8, 0], RIGHT: [-62, -16, 0], LEFT: [-66, 16, 0]}], [0.9, SMOOTH, {HEAD: [26, 8, 0]}], [1.0, SMOOTH, {HEAD: [24, -8, 0], RIGHT: [-62, -16, 0]}],
		[1.2, SMOOTH, {RIGHT: [-74, -24, 0]}], [1.4, SMOOTH, {RIGHT: [-62, -16, 0]}]])
	_made[&"write"] = _loop([
		[0.0, SMOOTH, {BODY: [12, 0, 0], HEAD: [24, -4, 0], RIGHT: [-62, -14, 0], LEFT: [-50, 12, 0]}], [0.8, SMOOTH, {HEAD: [24, 4, 0], RIGHT: [-58, 4, 0]}], [1.2, SMOOTH, {RIGHT: [-66, 6, 0]}]])
	_made[&"proud"] = _loop([
		[0.0, SMOOTH, {BODY: [-5, 0, 0], HEAD: [-2, -10, 0], RIGHT: [-8, 0, 12], LEFT: [-8, 0, -12]}], [1.0, SMOOTH, {BODY: [-6, 3, 0], HEAD: [-3, 12, 0]}]])
	_made[&"guard"] = _loop([
		[0.0, SMOOTH, {BODY: [-3, 0, 0], HEAD: [0, -26, 0], RIGHT: [-16, 0, 6], LEFT: [0, 0, -4]}], [0.7, SMOOTH, {HEAD: [0, -26, 0]}], [1.0, SMOOTH, {BODY: [-3, 2, 0], HEAD: [0, 26, 0]}], [1.7, SMOOTH, {HEAD: [0, 26, 0]}]])
	_made[&"sad"] = _loop([
		[0.0, SMOOTH, {BODY: [16, 0, 0], HEAD: [28, 0, 0], RIGHT: [-12, 0, 0], LEFT: [-12, 0, 0]}], [1.0, SMOOTH, {BODY: [19, 0, 0], HEAD: [30, 8, 0]}]])
	_made[&"kid"] = _loop([
		[0.0, SMOOTH, {BODY: [0, -6, 0], HEAD: [-8, 0, 6], RIGHT: [-10, 0, 16], LEFT: [-10, 0, -16], ROOT: [0, 0, 0]}], [0.5, SNAP, {ROOT: [0, 0, 0, 0, 0.09, 0], RIGHT: [-40, 0, 26], LEFT: [-40, 0, -26]}],
		[1.0, FALL, {BODY: [0, 6, 0], HEAD: [-8, 0, -6], RIGHT: [-10, 0, 16], LEFT: [-10, 0, -16], ROOT: [0, 0, 0]}]])
	_made[&"nervous"] = _loop([
		[0.0, SMOOTH, {BODY: [8, 0, 0], HEAD: [4, -34, 0], RIGHT: [-58, -26, 0], LEFT: [-58, 26, 0]}], [0.6, SMOOTH, {HEAD: [4, -30, 0], RIGHT: [-64, -22, 0]}], [1.0, SNAP, {HEAD: [4, 34, 0], RIGHT: [-56, -26, 0], LEFT: [-64, 22, 0]}]])
	_made[&"count"] = _loop([
		[0.0, SMOOTH, {BODY: [8, 0, 0], HEAD: [18, 0, 0], RIGHT: [-60, -20, 0], LEFT: [-56, 16, 0]}], [1.0, SNAP, {HEAD: [18, 10, 0], RIGHT: [-56, 12, 0]}]])
	_made[&"lute"] = _loop([
		[0.0, SMOOTH, {BODY: [-4, 10, 3], HEAD: [8, 14, 6], RIGHT: [-46, -34, 0], LEFT: [-74, -20, -10]}], [1.0, SMOOTH, {BODY: [-4, 6, -3], HEAD: [8, 10, -6], RIGHT: [-34, -34, 0]}]])
	_made[&"fan"] = _loop([
		[0.0, SMOOTH, {HEAD: [-4, 10, 0], RIGHT: [-104, -26, 0], LEFT: [-10, 0, -8]}], [1.0, SMOOTH, {RIGHT: [-116, -12, 0]}]])
	_made[&"shout"] = _loop([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [-6, -12, 0], RIGHT: [-40, 0, 20], LEFT: [-8, 0, -8]}], [0.6, SMOOTH, {BODY: [-6, 6, 0], HEAD: [-14, 8, 0], RIGHT: [-120, 0, 26]}],
		[1.2, SMOOTH, {BODY: [-4, -4, 0], HEAD: [-10, 14, 0], RIGHT: [-104, 0, 36], LEFT: [-46, 0, -24]}]])
	_made[&"drink"] = _loop([
		[0.0, SMOOTH, {HEAD: [2, 0, 0], RIGHT: [-50, -10, 0], BODY: [4, 0, 0]}], [0.9, SMOOTH, {HEAD: [4, 8, 0]}], [1.2, SMOOTH, {HEAD: [-18, 0, 0], RIGHT: [-126, -30, 0], BODY: [-6, 0, 0]}], [1.5, SMOOTH, {}]])
	_made[&"look"] = _loop([
		[0.0, SMOOTH, {BODY: [-8, -8, 0], HEAD: [-24, -10, 0], RIGHT: [-10, 0, 6]}], [1.0, SMOOTH, {BODY: [-8, 8, 0], HEAD: [-28, 12, 0]}]])
	_made[&"sword2"] = _loop([
		[0.0, SMOOTH, {BODY: [4, 24, 0], HEAD: [0, -20, 0], RIGHT: [-70, 30, 10], LEFT: [-30, 0, -16], HELD: [90, 0, 0]}], [0.8, SNAP, {BODY: [8, -24, 0], HEAD: [0, 18, 0], RIGHT: [-84, -30, 0]}], [1.4, SMOOTH, {}]])
	_made[&"stunned"] = _loop([
		[0.0, SMOOTH, {BODY: [8, 0, 8], HEAD: [12, 0, 10]}], [1.0, SMOOTH, {BODY: [8, 0, -8], HEAD: [12, 0, -10]}]])
	# La torcia sta dritta davanti a sé, anche camminando.
	_made[&"torch"] = _loop([
		[0.0, SMOOTH, {LEFT: [-64, 0, -12], LANTERN: [64, 0, 0]}], [1.0, SMOOTH, {LEFT: [-68, 0, -12], LANTERN: [66, 0, 0]}]])
	_made[&"sleep"] = _loop([
		[0.0, SMOOTH, {BODY: [10, 0, 0], HEAD: [34, 0, 8], RIGHT: [-6, 0, 2], LEFT: [-6, 0, -2]}], [1.0, SMOOTH, {BODY: [13, 0, 0, 0, 0.015, 0], HEAD: [30, 0, 8]}]])


## L'ultima posa è di nuovo la prima: il giro non fa scatti.
static func _loop(keys: Array[Array]) -> FigureMotion:
	keys.append([2.0, SMOOTH, (keys[0][2] as Dictionary).duplicate()])
	return FigureMotion.new(keys, true)
