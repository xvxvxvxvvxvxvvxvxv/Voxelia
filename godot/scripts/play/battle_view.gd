class_name BattleView
extends Node3D
## La battaglia che si vede: un corpo per ogni nemico, frecce, segni a terra, trucioli e parole. Ascolta le regole e non decide niente.

const WORD_KEYS: Dictionary[StringName, Array] = {
	&"perfect_blow": ["Perfetto!", &"perfect"], &"counter": ["Contrattacco!", &"perfect"], &"perfect_dodge": ["Schivata perfetta!", &"dodge"],
	&"dodged": ["Schivata!", &"dodge"], &"parry": ["Parata!", &"parry"], &"interrupted": ["Interrotto", &"state"], &"immune": ["Immune", &"dodge"],
	&"dazed": ["STORDITO!", &"perfect"], &"surrender": ["Si arrende!", &"perfect"],
}
const MARK_TONES: Dictionary[String, Color] = {"slam": Color("d6301f"), "quake": Color("d6301f"), "rain": Color("e0701f")}
const MAGIC := Color(0.45, 0.85, 0.5, 3.0)
const HEAVY_TONE := Color("e0a63a")

var battle: Battle
var zone: String
var chips := ChipCloud.new()
var floaters: Floaters
## Il colore delle zolle sotto i piedi.
var ground := Color("7a5a3c")
var hero: HeroView
var _views: Dictionary[Foe, FoeView] = {}
var _dying: Array[FoeView] = []
var _shots: Dictionary[RefCounted, Node3D] = {}
var _marks: Dictionary[Battle.GroundMark, GroundRing] = {}
var _lanes: Array[Array] = []
var _lock := GroundRing.new(0.62, GroundRing.CHALK, 0.0, true)


func _init(rules: Battle, zone_id: String, fighter: HeroView, words: Floaters) -> void:
	battle = rules
	zone = zone_id
	hero = fighter
	floaters = words
	add_child(chips)
	add_child(fighter.trail)
	add_child(_lock)
	_lock.visible = false
	battle.happened.connect(_on_event)
	fighter.figure.stepped.connect(_on_stepped)


func has_view(foe: Foe) -> bool:
	return _views.has(foe) or _dying.any(func(view: FoeView) -> bool: return view.foe == foe)


func living() -> Array[FoeView]:
	return _views.values()


func view_of(foe: Foe) -> FoeView:
	if not _views.has(foe):
		var body := VoxelFigure.new(FoeView.model_of(foe, zone), hash(foe.at))
		add_child(body)
		_views[foe] = FoeView.new(foe, body)
		body.stepped.connect(func(at: Vector3, strength: float) -> void: _dust(at, strength * 0.7))
	return _views[foe]


## Dopo ogni passo della battaglia.
func after_step() -> void:
	hero.step(battle.hero.at)
	for foe: Foe in battle.foes:
		view_of(foe).step(foe.at)


## A ogni fotogramma.
func show_all(between: float, delta: float) -> void:
	hero.show(between, battle.hero.facing, battle.hero.velocity, delta)
	for foe: Foe in battle.foes:
		view_of(foe).show_foe(between, battle, delta)
	for foe: Foe in _views.keys():
		if not foe in battle.foes:
			var gone: FoeView = _views[foe]
			_views.erase(foe)
			if gone._dying <= 0.0:
				gone.free_nodes()
			else:
				_dying.append(gone)
	for view: FoeView in _dying.duplicate():
		view.show_foe(between, battle, delta)
		if view.is_gone:
			chips.burst(view.figure.position + Vector3.UP * 0.1, 10, ground, Vector3.UP * 1.4, 0.9, 1.3)
			view.free_nodes()
			_dying.erase(view)
	_show_shots(between, delta)
	_show_marks(delta)
	var target: Foe = battle.hero.lock
	_lock.visible = target != null
	if target != null:
		_lock.position = view_of(target).figure.position + Vector3.UP * 0.06
		_lock.scale = Vector3.ONE * (target.radius / 0.35)


func _show_shots(between: float, delta: float) -> void:
	var here: Array[RefCounted] = []
	for shot: Battle.Shot in battle.shots:
		here.append(shot)
		var is_arrow: bool = shot.owner != null and shot.owner.kind == "arciere"
		_place_shot(shot, shot.at + shot.velocity * Battle.STEP * (between - 1.0), shot.velocity, is_arrow, delta)
	for bolt: HeroFighter.Bolt in battle.hero.bolts:
		here.append(bolt)
		_place_shot(bolt, bolt.at + bolt.direction * 12.0 * Battle.STEP * (between - 1.0), bolt.direction, false, delta)
	for old: RefCounted in _shots.keys():
		if not old in here:
			_shots[old].queue_free()
			_shots.erase(old)


func _place_shot(key: RefCounted, at: Vector2, toward: Vector2, is_arrow: bool, _delta: float) -> void:
	if not _shots.has(key):
		_shots[key] = _arrow() if is_arrow else _spark()
		add_child(_shots[key])
	var node: Node3D = _shots[key]
	node.position = VoxelModel.spot(at, 0.95)
	node.rotation.y = atan2(toward.x, toward.y)
	if not is_arrow and Engine.get_process_frames() % 2 == 0:
		chips.burst(node.position, 1, MAGIC, Vector3.ZERO, 0.35, 0.9, 0.05, 0.35)


static func _arrow() -> Node3D:
	var node := Node3D.new()
	node.add_child(ArtDirection.box(Vector3(0.05, 0.05, 0.7), Vector3.ZERO, ArtDirection.plain_material(Color("8a6238"))))
	node.add_child(ArtDirection.box(Vector3(0.1, 0.1, 0.1), Vector3(0.0, 0.0, 0.38), ArtDirection.plain_material(Color("cfd6dc"), 0.4)))
	node.add_child(ArtDirection.box(Vector3(0.15, 0.05, 0.15), Vector3(0.0, 0.0, -0.32), ArtDirection.plain_material(Color("c23b2c"))))
	return node


static func _spark() -> Node3D:
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("9cf0a4")
	glow.emission_enabled = true
	glow.emission = Color("6fe07c")
	glow.emission_energy_multiplier = 3.0
	var node := Node3D.new()
	node.add_child(ArtDirection.box(Vector3.ONE * 0.22, Vector3.ZERO, glow))
	node.add_child(ArtDirection.box(Vector3(0.14, 0.14, 0.4), Vector3(0.0, 0.0, -0.1), glow))
	return node


func _show_marks(delta: float) -> void:
	for mark: Battle.GroundMark in battle.marks:
		if not _marks.has(mark):
			_marks[mark] = GroundRing.new(mark.radius * VoxelModel.TILE, MARK_TONES.get(mark.what, GroundRing.RED) as Color)
			_marks[mark].position = VoxelModel.spot(mark.at, 0.05)
			add_child(_marks[mark])
		_marks[mark].fill = 1.0 - mark.left / mark.total
	for old: Battle.GroundMark in _marks.keys():
		if not old in battle.marks:
			_marks[old].queue_free()
			_marks.erase(old)
	for lane: Array in _lanes.duplicate():
		lane[1] = (lane[1] as float) + delta
		var ring: GroundRing = lane[0]
		ring.fill = clampf((lane[1] as float) / (lane[2] as float), 0.0, 1.0)
		if (lane[1] as float) > (lane[2] as float) + 0.25:
			ring.queue_free()
			_lanes.erase(lane)


func _on_event(event: BattleEvent) -> void:
	hero.on_event(event)
	if event.foe != null and event.kind not in [&"hero_hurt", &"lock"]:
		view_of(event.foe).on_event(event)
	var chest: Vector3 = VoxelModel.spot(event.at, 0.95)
	var push := Vector3(event.direction.x, 0.0, event.direction.y)
	match event.kind:
		&"hit", &"bleed":
			var target: FoeView = view_of(event.foe)
			chest = target.chest()
			var count: int = 4 if event.kind == &"bleed" else (22 if event.is_critical or event.is_strong else 12)
			chips.burst(chest, count, Color("c23b2c") if event.kind == &"bleed" else Color("e6c794"), push * 3.4 + Vector3.UP * 1.6, 1.3)
			floaters.say(str(event.amount), target.top(), &"critical" if event.is_critical else &"foe", event.is_critical)
		&"hero_hurt":
			chips.burst(hero.chest(), 12, Color("c23b2c"), push * 2.6 + Vector3.UP * 1.5, 1.2)
			floaters.say(str(event.amount), hero.top(), &"hero", true)
		&"healed":
			floaters.say("+%d" % event.amount, hero.top(), &"heal")
			chips.burst(hero.chest(), 14, Color(0.45, 0.9, 0.4, 2.2), Vector3.UP * 1.8, 0.7, 0.9, -0.1, 0.8)
		&"roll":
			_dust(VoxelModel.spot(event.at), 1.6)
		&"heavy", &"lunge":
			_dust(VoxelModel.spot(event.at), 1.8)
		&"charge_full":
			chips.burst(hero.chest(), 16, HEAVY_TONE, Vector3.UP * 1.0, 1.7)
		&"burst":
			_ring_of_chips(event.at, event.radius, HEAVY_TONE)
		&"mark_burst":
			_ring_of_chips(event.at, event.radius, MARK_TONES.get(event.what, GroundRing.RED) as Color)
		&"parry":
			chips.burst(view_of(event.foe).chest(), 10, Color(1.0, 0.86, 0.5, 2.0), Vector3.UP * 1.5, 2.0, 0.7, 1.0, 0.35)
		&"shot_end", &"bolt_end":
			chips.burst(chest, 5, Color("e6c794"), Vector3.UP, 1.0)
		&"charge_warning":
			var length: float = event.radius * VoxelModel.TILE
			var lane := GroundRing.new(1.0, GroundRing.RED, length)
			lane.position = VoxelModel.spot(event.at, 0.05) + push * length * 0.5
			lane.rotation.y = atan2(event.direction.x, event.direction.y)
			add_child(lane)
			_lanes.append([lane, 0.0, event.seconds])
		&"foe_died":
			chips.burst(view_of(event.foe).chest(), 26, Color("e6c794"), Vector3.UP * 2.2, 1.8, 1.2)
	if WORD_KEYS.has(event.kind):
		var word: Array = WORD_KEYS[event.kind]
		var above: Vector3 = view_of(event.foe).top() if event.foe != null and event.kind != &"perfect_dodge" else hero.top()
		floaters.say(tr(word[0] as String), above + Vector3.UP * 0.3, word[1] as StringName)


func _ring_of_chips(at: Vector2, radius: float, tone: Color) -> void:
	var count: int = clampi(roundi(radius * 14.0), 10, 44)
	for i: int in count:
		var out := Vector2.from_angle(TAU * i / count)
		var outward := Vector3(out.x, 0.0, out.y)
		chips.burst(VoxelModel.spot(at + out * radius * 0.55, 0.1), 1, tone if i % 3 == 0 else ground, outward * 2.6 + Vector3.UP * 2.6, 0.5, 1.6)


func _on_stepped(at: Vector3, strength: float) -> void:
	_dust(at, strength * (1.5 if battle.hero.is_running else 0.7))


func _dust(at: Vector3, strength: float) -> void:
	chips.burst(at + Vector3.UP * 0.05, roundi(2.0 * strength), ground, Vector3.UP * 0.9, 0.5 * strength, 0.9, 1.0, 0.4)
