class_name ResidentsView
extends Node3D
## Gli abitanti di una zona, da vedere: un corpo per ognuno di quelli che [Population] dice presenti, con il suo mestiere, la torcia di notte
## e il segno sopra la testa di chi ha qualcosa per l'eroe. Non decide niente.

## Qualcuno grida o russa: la scena mette le parole sopra la sua testa.
signal said(who: Resident, line: String)

const SIGNS: Dictionary[StringName, String] = {
	StoryMarks.NEWS: "cose/segno_novita", StoryMarks.REWARD: "cose/segno_premio", StoryMarks.EXPECTED: "cose/segno_attesa",
}
const SNORE: String = "z z Z"
const TURN_SPEED: float = 9.0
## Ogni quanto si ricontrolla chi ha qualcosa da dire.
const LOOK_AT_MARKS: float = 0.5
## Oltre queste caselle dall'eroe nessuno si vede: il corpo resta fermo e non costa niente.
const SEEN: float = 22.0
## Entro quante caselle uno segue l'eroe con lo sguardo.
const EYES: float = 4.0
const TORCH_REACH: float = 6.0
const SHRINK: float = 0.22


class Body extends RefCounted:
	var who: Resident
	var figure: VoxelFigure
	var sign_name: StringName = StoryMarks.NONE
	var sign_node: Node3D
	var torch: OmniLight3D
	var turn: float = 0.0
	## Il gesto che sta facendo adesso.
	var doing: StringName = &""


var people: Population
var journey: Journey
var _bodies: Dictionary[Resident, Body] = {}
## Chi è appena rientrato: sparisce sulla porta.
var _leaving: Dictionary[VoxelFigure, float] = {}
var _until_marks: float = 0.0
var _time: float = 0.0
var _ring := GroundRing.new(0.7, GroundRing.CHALK, 0.0, true)


func _init(population: Population, whose: Journey) -> void:
	people = population
	journey = whose
	_ring.visible = false
	add_child(_ring)
	people.cried.connect(func(who: Resident, line: String) -> void: said.emit(who, line))
	people.snored.connect(func(who: Resident) -> void: said.emit(who, SNORE))
	_follow()


func bodies() -> Array[VoxelFigure]:
	var all: Array[VoxelFigure] = []
	for body: Body in _bodies.values():
		all.append(body.figure)
	return all


func body_of(who: Resident) -> VoxelFigure:
	return _bodies[who].figure if _bodies.has(who) else null


func mark_of(who: Resident) -> StringName:
	return _bodies[who].sign_name if _bodies.has(who) else StoryMarks.NONE


## Il segno si toglie mentre si parla con quella persona: ha già tutta l'attenzione, e coprirebbe il viso.
func is_mark_shown(who: Resident) -> bool:
	return _bodies.has(who) and _bodies[who].sign_node != null and _bodies[who].sign_node.visible


func has_torch(who: Resident) -> bool:
	return _bodies.has(who) and _bodies[who].torch != null


## Dove si scrive il nome di qualcuno, o quello che dice.
func above(who: Resident) -> Vector3:
	return VoxelModel.spot(who.at, (_bodies[who].figure.height() if _bodies.has(who) else 1.6) + 0.35)


## Un cerchio di gesso sotto la persona a cui si parlerebbe adesso, o sotto nessuno.
func point_at(who: Resident) -> void:
	_ring.visible = who != null
	if who != null:
		_ring.position = VoxelModel.spot(who.at, 0.05)


## Da chiamare a ogni fotogramma, dopo il passo di [Population].
func show_all(delta: float, hero_at: Vector2) -> void:
	_time += delta
	_follow()
	_until_marks -= delta
	if _until_marks <= 0.0:
		_until_marks = LOOK_AT_MARKS
		for body: Body in _bodies.values():
			_mark(body)
	for body: Body in _bodies.values():
		_show(body, delta, hero_at)
	for figure: VoxelFigure in _leaving.keys():
		_leaving[figure] -= delta
		figure.scale = Vector3.ONE * maxf(0.02, _leaving[figure] / SHRINK)
		if _leaving[figure] <= 0.0:
			_leaving.erase(figure)
			figure.queue_free()


func _follow() -> void:
	for who: Resident in people.present:
		if not _bodies.has(who):
			_bodies[who] = _make(who)
	for who: Resident in _bodies.keys():
		if who in people.present:
			continue
		var body: Body = _bodies[who]
		if body.sign_node != null:
			body.sign_node.queue_free()
		_leaving[body.figure] = SHRINK
		_bodies.erase(who)


func _make(who: Resident) -> Body:
	var body := Body.new()
	var model: VoxelModel = VoxelModel.named(who.model)
	body.who = who
	body.figure = VoxelFigure.new(model, hash(who.id + who.title))
	body.turn = atan2(who.facing.x, who.facing.y)
	body.figure.position = VoxelModel.spot(who.at)
	body.figure.rotation.y = body.turn
	add_child(body.figure)
	if who.has_torch and not model.lights.is_empty():
		var light: Array = model.lights[0]
		body.torch = OmniLight3D.new()
		body.torch.light_color = light[2] as Color
		body.torch.light_energy = ArtDirection.lit(light[3] as float)
		body.torch.omni_range = light[1] as float
		body.torch.omni_attenuation = 1.4
		# Come le lampade: il riflesso pieno nella fontana è una macchia bianca.
		body.torch.light_specular = LampPool.SHINE
		var hand: Node3D = body.figure.part(FigurePose.Part.HELD_LEFT)
		body.torch.position = (light[0] as Vector3) - (model.pivots[&"wl"] as Vector3) if hand != null else light[0] as Vector3
		(hand if hand != null else body.figure as Node3D).add_child(body.torch)
	_mark(body)
	return body


func _mark(body: Body) -> void:
	var wanted: StringName = StoryMarks.NONE if body.who.is_animal else StoryMarks.of(journey, String(body.who.id))
	if wanted == body.sign_name:
		return
	body.sign_name = wanted
	if body.sign_node != null:
		body.sign_node.queue_free()
		body.sign_node = null
	if wanted != StoryMarks.NONE:
		body.sign_node = VoxelModel.named(SIGNS[wanted]).build()
		add_child(body.sign_node)


func _show(body: Body, delta: float, hero_at: Vector2) -> void:
	var who: Resident = body.who
	var away: float = who.at.distance_to(hero_at)
	var is_seen: bool = away < SEEN
	var place: Vector3 = VoxelModel.spot(who.at)
	body.figure.position = place
	body.turn = lerp_angle(body.turn, atan2(who.facing.x, who.facing.y), 1.0 - exp(-TURN_SPEED * delta))
	body.figure.rotation.y = body.turn
	body.figure.velocity = VoxelModel.spot(who.velocity)
	body.figure.set_process(is_seen)
	var looks: bool = away < EYES and not who.is_asleep and not who.habit in Resident.ABSORBED
	body.figure.gaze = VoxelModel.spot(hero_at, 1.3) if looks else Vector3.INF
	var wanted: StringName = _wanted(who)
	if wanted != body.doing:
		body.doing = wanted
		if wanted == &"talk":
			body.figure.play(&"talk", 1.1, 2.2)
		else:
			body.figure.keep_busy(wanted)
	elif wanted == &"talk" and body.figure.motion() == &"":
		body.figure.play(&"talk", 1.1, 2.2)
	if body.torch != null:
		body.torch.light_energy = ArtDirection.lit(1.4) * (1.0 + 0.10 * sin(_time * 11.0 + who.home.x) + 0.06 * sin(_time * 23.0))
	body.figure.close_eyes(who.is_asleep)
	if body.sign_node != null:
		body.sign_node.visible = not who.is_talking
		body.sign_node.position = place + Vector3.UP * (body.figure.height() + 0.16 + 0.05 * sin(_time * 2.6))
		body.sign_node.rotation.y = 0.45 * sin(_time * 1.3)


static func _wanted(who: Resident) -> StringName:
	if who.has_torch:
		return &"torch"
	return &"" if who.gesture == &"walk" else who.gesture
