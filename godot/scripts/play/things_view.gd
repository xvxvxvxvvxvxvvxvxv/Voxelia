class_name ThingsView
extends Node3D
## Le cose di una visita, da vedere: una [ThingView] per ognuna di quelle che si muovono o si prendono, e i trucioli quando succede qualcosa.

const COINS := Color("ffc53d")
const LEAVES := Color("8fc4b4")
const SOIL := Color("6b5138")
const RUST := Color("6a6c76")
const LIGHT := Color(0.75, 0.9, 1.0, 2.4)

var outing: Outing
## I trucioli della scena, se ci sono.
var chips: ChipCloud
var _turns: Dictionary[Vector2i, float]
var _views: Dictionary[ZoneThing, ThingView] = {}
var _leaving: Array[ThingView] = []
var _mark := GroundRing.new(0.7, GroundRing.CHALK, 0.0, true)


## [param turns] dice come sono girate le cose accostate a un muro, per casella.
func _init(visit: Outing, turns: Dictionary[Vector2i, float] = {}) -> void:
	outing = visit
	_turns = turns
	add_child(_mark)
	_mark.visible = false
	outing.happened.connect(_on_event)
	_follow()


func has_view(thing: ZoneThing) -> bool:
	return _views.has(thing)


func view_of(thing: ZoneThing) -> ThingView:
	return _views.get(thing)


## Un cerchio di gesso sotto la cosa che si userebbe adesso, o sotto niente.
func point_at(thing: ZoneThing) -> void:
	_mark.visible = thing != null and thing.kind != ZoneThing.NPC
	if _mark.visible:
		_mark.position = VoxelModel.spot(thing.at, 0.05)


func show_all(delta: float) -> void:
	_follow()
	for view: ThingView in _views.values():
		view.show_thing(delta, outing.now(), outing.hero.at)
	for view: ThingView in _leaving.duplicate():
		view.show_thing(delta, outing.now(), outing.hero.at)
		if view.is_gone:
			_leaving.erase(view)
			view.queue_free()


func _follow() -> void:
	for thing: ZoneThing in outing.things:
		if not _views.has(thing) and ThingView.model_of(thing) != "":
			var view := ThingView.new(thing, _turns.get(thing.cell(), 0.0) as float)
			_views[thing] = view
			add_child(view)
	for thing: ZoneThing in _views.keys():
		if not thing in outing.things:
			_views[thing].leave()
			_leaving.append(_views[thing])
			_views.erase(thing)


func _on_event(event: OutingEvent) -> void:
	if chips == null:
		return
	var at: Vector3 = VoxelModel.spot(event.at, 0.4)
	match event.kind:
		&"chest":
			chips.burst(at, 26, COINS, Vector3.UP * 3.4, 1.1, 1.0, 1.0, 0.9)
		&"gathered":
			chips.burst(at, 14, LEAVES, Vector3.UP * 1.8, 0.9)
		&"digging":
			chips.burst(at, 20, SOIL, Vector3.UP * 2.4, 1.0, 1.3)
		&"dug_treasure", &"dug_item", &"dug_potion", &"dug_potions", &"dug_gold":
			chips.burst(at, 18, COINS, Vector3.UP * 2.6, 1.0)
			_leave_hole(event.at)
		&"gate_open", &"lever", &"lever_back":
			chips.burst(at, 16, RUST, Vector3.UP * 1.4, 1.2)
		&"shard", &"exit_open", &"lore":
			chips.burst(at, 30, LIGHT, Vector3.UP * 1.8, 1.4, 0.8, -0.05, 1.1)


func _leave_hole(at: Vector2) -> void:
	var hole: Node3D = VoxelModel.named("cose/buca").build()
	hole.position = VoxelModel.spot(at)
	hole.rotation.y = hash(at) % 628 * 0.01
	add_child(hole)
