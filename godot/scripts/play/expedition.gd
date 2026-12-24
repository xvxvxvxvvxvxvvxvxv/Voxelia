class_name Expedition
extends Node3D
## Una zona che si gioca: tiene insieme la visita, la gente, il palco, i comandi, la telecamera e l'interfaccia. Dice a chi la tiene
## ([Game]) che cosa succede, attraverso [member outing]; da sola basta per provare un posto.

## L'eroe si è avvicinato a qualcosa che si può usare, o se n'è allontanato (null).
signal target_changed(thing: ZoneThing)

## Quanti metri di stanza si vedono al massimo da un lato all'altro: di più, e la gente diventa minuscola.
const WIDEST_ROOM: float = 27.0
## Anche in una stanza che ci sta tutta la telecamera segue un poco l'eroe: ferma del tutto sembra una fotografia.
const ROOM_PULL: float = 0.14
const PIECE: Dictionary[StringName, StringName] = {&"xp": &"state", &"gold": &"perfect", &"warmed": &"heal"}

## La zona da aprire: «forest» o un piano, «tana@1».
@export var zone: String = "forest"

## La partita. Senza, ne comincia una nuova che non si salva.
var journey: Journey
## Da dove si arriva e con che regole. Senza, si entra dal punto di partenza.
var visit: Outing.Visit
var outing: Outing
var people: Population
var residents: ResidentsView
var things: ThingsView
## Chi guarda da lontano, dove c'è la gente.
var watcher: Watcher
var day: DayLight
var stage: ArtStage
var flow := TimeFlow.new()
var controls: HeroControls
var director: CameraDirector
var hero_view: HeroView
var battle_view: BattleView
var interface: ArtInterface
var floaters: Floaters
var speech: Speech
var windows := WindowStack.new()
## Quello che si userebbe premendo il tasto, o niente.
var target: ZoneThing
## Fermo tutto, orologio compreso: filmati e passaggi da una zona all'altra.
var is_frozen: bool = false:
	set(value):
		is_frozen = value
		_rest()
var sheet: HeroSheet:
	get:
		return journey.hero
var battle: Battle:
	get:
		return outing.battle
var _direction := WorkshopDirection.new()
var _shown_sheet := Vector4.ZERO
## Le persone, come cose da usare.
var _persons: Dictionary[Resident, ZoneThing] = {}


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	if journey == null:
		journey = Journey.new()
		journey.hero.life = journey.hero.life_max()
		zone = CommandLine.of_game().text("zona", zone)
		journey.clock.minutes = CommandLine.of_game().integer("ora", 8) * 60.0
	if visit == null:
		visit = visit_for(journey, zone)
	_open_zone()
	remove_from_group(PhotoMode.BUSY_GROUP)


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	VoxelLook.open_view(Vector3.ZERO, 0.0)


## Quello che una visita deve sapere della partita.
static func visit_for(whose: Journey, where: String, from: String = "", curses: Array[StringName] = []) -> Outing.Visit:
	var made := Outing.Visit.new()
	made.from = from
	made.stage = whose.story.stage
	made.run = whose.runs.get(where.get_slice(FoeSetting.DUNGEON_MARK, 0), 0)
	made.curses = curses
	made.shards = whose.shards
	made.pages = whose.lore
	made.memory = whose.memory
	made.dice = SeededRandom.new(randi())
	return made


func _open_zone() -> void:
	outing = Outing.new(zone, sheet, visit)
	outing.is_night = journey.clock.is_night(zone)
	stage = ArtStage.live(zone, outing.plan)
	add_child(stage)
	stage.hero = HeroFigure.new(7)
	stage.hero.set_look(journey.look)
	stage.hero.wear(sheet.backpack)
	stage.world.add_child(stage.hero)
	hero_view = HeroView.new(battle.hero, stage.hero)
	stage.focus = stage.hero.position
	stage.camera.focus = stage.focus
	_direction.dress(stage)
	if stage.room != null:
		stage.camera.frame(17.0, 28.0, 41.0, minf(WIDEST_ROOM, stage.room_width(28.0, 41.0)))
	day = DayLight.new(stage, journey.clock)
	add_child(day)
	day.show_all(5.0, stage.focus)
	_build_interface()
	battle_view = BattleView.new(battle, zone, hero_view, floaters)
	battle_view.ground = Color("7a5a3c") if outing.plan != null or stage.room != null else Color("5f7a3a")
	stage.world.add_child(battle_view)
	things = ThingsView.new(outing, stage.turns)
	things.chips = battle_view.chips
	stage.world.add_child(things)
	if outing.zone != null:
		people = Population.new(outing.zone, journey.clock, visit.dice)
		residents = ResidentsView.new(people, journey)
		residents.said.connect(_on_said)
		stage.world.add_child(residents)
		watcher = Watcher.new(journey, zone, battle.grid, visit.dice)
		watcher.chips = battle_view.chips
		stage.world.add_child(watcher)
	var plates := FoePlates.new(stage.camera, battle_view)
	interface.root.add_child(plates)
	interface.root.move_child(plates, 0)
	interface.root.add_child(windows)
	windows.changed.connect(_on_windows_changed)
	battle.happened.connect(_on_battle)
	outing.happened.connect(_on_outing)
	director = CameraDirector.new(stage.camera, battle)
	if stage.room != null:
		var wide: float = stage.room_width(28.0, 41.0)
		var centre: Vector2 = stage.footprint.get_center()
		director.middle = Vector3(centre.x, stage.wall_height * 0.25, centre.y)
		director.pull = minf(1.0, ROOM_PULL + maxf(0.0, wide - WIDEST_ROOM) / wide)
	add_child(director)
	director.follow(0.0, stage.hero.position)
	stage.camera.go_to(stage.camera.focus, stage.camera.yaw, stage.camera.pitch, stage.camera.span, Vector2.ZERO, true)
	controls = HeroControls.new(battle.hero, stage.camera)
	controls.interact_wanted.connect(func() -> void: outing.interact())
	add_child(controls)
	for foe: Foe in battle.foes:
		battle_view.view_of(foe)
	_meet_people()


func _build_interface() -> void:
	interface = _direction.interface(sheet, stage)
	interface.throw_down = func(item: GearItem) -> void: outing.throw_away(item)
	add_child(interface)
	interface.visible = not CommandLine.of_game().has("senza-interfaccia")
	interface.bag_toggled.connect(_on_bag_toggled)
	floaters = Floaters.new(stage.camera)
	speech = Speech.new(stage.camera)
	for layer: Control in [floaters, speech]:
		interface.root.add_child(layer)
		interface.root.move_child(layer, 0)


## Vero quando lo scontro aspetta: c'è qualcosa aperto davanti.
func is_waiting() -> bool:
	return is_frozen or interface.bag_open or windows.is_open()


func _rest() -> void:
	if not is_node_ready() and controls == null:
		return
	Engine.time_scale = 1.0
	controls.is_enabled = not is_waiting()


func _process(delta: float) -> void:
	# delta è già rallentato dal fermo immagine: il tempo vero è quello di prima.
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	if not is_frozen:
		journey.step(real)
		outing.is_night = journey.clock.is_night(zone)
		if people != null:
			people.step(real, battle.hero.at)
			_meet_people()
	if not is_waiting():
		for i: int in flow.advance(real):
			outing.step()
			battle_view.after_step()
			if is_waiting():
				break
	if not is_waiting():
		Engine.time_scale = flow.pace
		battle_view.show_all(flow.between(), delta)
	elif not is_frozen and windows.is_open():
		# Chi parla con qualcuno si gira a guardarlo.
		hero_view.show(1.0, battle.hero.facing, Vector2.ZERO, real)
	if watcher != null and not is_waiting():
		watcher.step(real, battle.hero.at)
	things.show_all(delta)
	if residents != null:
		residents.show_all(real, battle.hero.at)
	_choose_target()
	director.follow(real, stage.hero.position)
	VoxelLook.open_view(stage.hero.position + Vector3.UP * 0.8, 0.0 if director.is_held or stage.room != null else 1.9, outing.dungeon() != "")
	stage.focus = stage.hero.position
	day.show_all(real, stage.focus)
	_refresh_hud()


## Chi è in strada si può usare come una porta o un forziere: vince il più vicino.
func _meet_people() -> void:
	if people == null:
		return
	for who: Resident in people.present:
		if not _persons.has(who):
			_persons[who] = ZoneThing.person(String(who.id), who.title, who.at)
			outing.things.append(_persons[who])
		_persons[who].at = who.at
	if _persons.size() == people.present.size():
		return
	for who: Resident in _persons.keys():
		if not who in people.present:
			outing.things.erase(_persons[who])
			_persons.erase(who)


## La persona che sta dietro una cosa da usare, o niente.
func resident_of(thing: ZoneThing) -> Resident:
	return _persons.find_key(thing)


func _choose_target() -> void:
	var near: ZoneThing = null if is_waiting() or outing.is_over else outing.nearest_thing()
	things.point_at(near)
	if residents != null:
		residents.point_at(resident_of(near) if near != null else null)
	if near != target:
		target = near
		target_changed.emit(near)


func _on_said(who: Resident, line: String) -> void:
	if not is_frozen:
		speech.say(who, line if line == ResidentsView.SNORE else tr(line), residents.above.bind(who))


func _on_bag_toggled(open: bool) -> void:
	_rest()
	director.is_held = open


func _on_windows_changed(open: bool) -> void:
	interface.is_covered = open
	_rest()


func _on_battle(event: BattleEvent) -> void:
	match event.kind:
		&"slow":
			flow.slow(event.scale, event.seconds)
			if event.direction != Vector2.ZERO:
				director.kick(event.direction, 0.34 if event.is_strong else 0.2)
		&"hit":
			if event.is_strong or event.is_critical:
				director.shake(0.05 if event.is_critical else 0.035)
		&"hero_hurt":
			director.kick(event.direction, 0.3)
			director.shake(0.07)
		&"mark_burst", &"burst":
			director.shake(0.08)


## I premi piccoli salgono da dove sono successi. Quelli grandi li racconta [Game].
func _on_outing(event: OutingEvent) -> void:
	var above: Vector3 = VoxelModel.spot(event.at, 1.5)
	match event.kind:
		&"xp":
			floaters.say(tr("play.xp").format([event.amount]), above, PIECE[&"xp"])
		&"gold":
			floaters.say(tr("play.gold").format([event.amount]), above, PIECE[&"gold"])
		&"warmed":
			floaters.say("+%d" % event.amount, hero_view.top(), PIECE[&"warmed"])


## L'HUD si ridisegna solo quando cambia qualcosa che si vede.
func _refresh_hud() -> void:
	var now := Vector4(sheet.life, snappedf(sheet.stamina, 2.0), sheet.potions, sheet.level + sheet.life_max() * 0.001)
	if now != _shown_sheet:
		_shown_sheet = now
		interface.refresh_hud()
