class_name Game
extends Node
## La partita giocata: tiene la [Journey], apre una zona alla volta ([Expedition]) e collega quello che succede nel mondo alla storia, alle
## finestre, agli avvisi, alla musica e ai salvataggi. Le regole stanno negli altri: qui si decide solo chi avvisare.

## Si torna al menu. La partita è già salvata, o cancellata se è finita con Incubo.
signal left

## Ogni quanto si rileggono i segni della mappa.
const MAP_EVERY: float = 0.25
## Quanto si guarda l'eroe a terra prima che si chiuda l'iride, e per quanto si legge che cosa è successo.
const FALL_TIME: float = 1.5
const FALL_WORDS: float = 2.4
const TALK_SPAN: float = 12.0
## Entro quante caselle un nemico in allarme fa aspettare le pagine.
const DANGER: float = 9.0
const WINDOW_KEYS: Array[StringName] = [&"quests", &"diary", &"map", &"pause"]
## Che cosa si legge vicino a ogni cosa da usare. Quello che non c'è mostra solo il nome.
const PROMPTS: Dictionary[StringName, String] = {
	ZoneThing.NPC: "notice.talk_to", ZoneThing.CHEST: "notice.open_chest", ZoneThing.DROP: "notice.pick_up", ZoneThing.LEVER: "notice.pull_lever",
	ZoneThing.LORE: "notice.read_page", ZoneThing.SHARD: "notice.take_shard", ZoneThing.HERB: "notice.pick_up", ZoneThing.DIG: "notice.dig",
	ZoneThing.FATE: "notice.decide_fate", ZoneThing.SECRET: "notice.look_closer", ZoneThing.BED: "Dormi", ZoneThing.STASH: "notice.open_stash",
	ZoneThing.NOTICE: "notice.look_closer",
}
## I fogli e i fiori che si leggono per strada: titolo e testo.
const NOTICES: Dictionary[String, Array] = {
	"manifesto": ["town.poster.title", "town.poster.text", &"story"], "fiori": ["town.flowers.title", "town.flowers.text", &"grave"],
}
## I fatti che racconta già la [Journey], con le sue parole.
const TOLD_BY_JOURNEY: Array[StringName] = [&"lore", &"shard", &"spared", &"finished", &"cleared", &"hero_fell"]
const BIG_NEWS: Array[StringName] = [&"level_up", &"boss_slain"]

## Se la finestra perde il primo piano il gioco si ferma. Le foto e le giocate automatiche vanno avanti lo stesso.
static var pauses_alone: bool = true

var journey: Journey
## Dove si salva. Null: la partita non resta.
var store: SaveStore
var first_zone: String = Journey.HOME_ZONE
## Falso: la zona si prepara ma l'iride resta chiusa finché non si chiama [method begin] (prima ci sono il caricamento e il prologo).
var starts_alone: bool = true
var trip: Expedition
var links: ZoneLinks
var desk: ServiceDesk
var herald := Herald.new()
var iris := Iris.new()
var notices := Notices.new()
var mini_map := MiniMap.new()
var map: ZoneMap
var sounds: GameSounds
var is_travelling: bool = true

var _dice := SeededRandom.new(randi())
var _curses: Array[StringName] = []
var _talking_to: Resident
## La pianta della casa dove si è, sulla mappa della città.
var _map_place: ZoneMap.Place
var _map_wait: float = 0.0
var _covered: Array[CanvasItem] = []
var _save_wanted: bool = false
## La partita non si salva più: è finita, o si sta uscendo.
var _is_closed: bool = false


func _init(whose: Journey, keep: SaveStore = null) -> void:
	journey = whose
	store = keep


func _ready() -> void:
	sounds = GameSounds.new(Audio)
	for piece: Node in [sounds, herald, iris]:
		add_child(piece)
	iris.shut()
	herald.is_held = true
	herald.is_calm = _is_calm
	if not herald.make_film.is_valid():
		herald.make_film = _make_film
	herald.opening.connect(func() -> void:
		if trip.interface.bag_open:
			trip.interface.toggle_bag())
	herald.film_changed.connect(_on_film)
	desk = ServiceDesk.new(journey, null, _dice)
	desk.told.connect(notices.tell)
	desk.changed.connect(_want_save)
	desk.journal_wanted.connect(func() -> void: open_window(&"diary"))
	journey.told.connect(func(message: Phrase) -> void: notices.tell(message.text()))
	journey.announced.connect(func(title: Phrase, text: Phrase) -> void: notices.announce(title.text(), text.text() if text != null else ""))
	journey.panel_opened.connect(herald.add_page)
	journey.film_wanted.connect(herald.add_film)
	journey.milestone.connect(_want_save)
	journey.clock.day_began.connect(func(day: int) -> void:
		notices.announce(tr("Giorno {0}").format([day]), tr("Un nuovo giorno ad Aldoria: i mercanti hanno cambiato i prezzi")))
	Settings.current.changed.connect(_on_setting_changed)
	_open_zone(first_zone, "", Vector2(0.5, 0.5), Journey.HOME if first_zone == Journey.HOME_ZONE else Vector2.INF)
	if starts_alone:
		begin()


## Comincia a giocare: l'iride si apre sull'eroe.
func begin() -> void:
	await _arrive()


func _exit_tree() -> void:
	sounds.drop()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_save_now()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and pauses_alone and is_node_ready() and _can_open_windows():
		open_window(&"pause")


# ---------------------------------------------------------------- da una zona all'altra
## Le zone che il remake ha già: le altre porte lo dicono, invece di aprirsi sul vuoto.
static func is_built(zone: String) -> bool:
	return DungeonKit.is_built(zone.get_slice("@", 0)) if "@" in zone else ZoneBuilder.knows(zone)


func can_open(lock: StringName) -> bool:
	if str(lock).begins_with(ZoneLinks.ROOM_LOCK):
		return desk.services.has_key(lock)
	if lock == &"rovine":
		return "rovine" in journey.quests.unlocked
	return journey.story.can_enter(str(lock))


## Porta l'eroe in un'altra zona, con l'iride che si chiude e si riapre.
func travel(to: String, curses: Array[StringName] = []) -> void:
	if is_travelling:
		return
	is_travelling = true
	trip.is_frozen = true
	notices.prompt("")
	var from: String = trip.zone
	var was_at: Vector2 = trip.battle.hero.at / trip.battle.grid.size
	var is_waking: bool = trip.outing.is_over
	if not iris.is_shut:
		await iris.close(_hero_on_screen())
	await get_tree().create_timer(Iris.REST, true, false, true).timeout
	# Le maledizioni valgono finché si resta nello stesso dungeon.
	_curses = curses if not _is_same_dungeon(from, to) else _curses
	_close_zone()
	_open_zone(to, from, was_at, Journey.HOME if is_waking else Vector2.INF)
	journey.entered(to)
	await _arrive()


static func _is_same_dungeon(from: String, to: String) -> bool:
	return "@" in from and from.get_slice("@", 0) == to.get_slice("@", 0)


func _open_zone(zone: String, from: String, was_at: Vector2, at: Vector2) -> void:
	var visit: Outing.Visit = Expedition.visit_for(journey, zone, from, _curses)
	if not "@" in zone:
		links = ZoneLinks.of_zone(ZoneData.from_file(zone))
		visit.at = at if at != Vector2.INF else links.arrival(from, was_at)
	trip = Expedition.new()
	trip.zone = zone
	trip.journey = journey
	trip.visit = visit
	add_child(trip)
	trip.is_frozen = true
	if "@" in zone:
		links = ZoneLinks.of_floor(trip.outing.plan)
	trip.outing.can_enter = _can_enter
	trip.outing.happened.connect(_on_outing)
	trip.target_changed.connect(_on_target)
	trip.windows.changed.connect(_on_windows)
	trip.interface.bag_toggled.connect(_on_bag)
	desk.stack = trip.windows
	herald.windows = trip.windows
	trip.interface.root.add_child(mini_map)
	trip.interface.root.move_child(mini_map, 0)
	trip.interface.root.add_child(notices)
	trip.interface.root.move_child(notices, trip.windows.get_index())
	_draw_map()
	sounds.follow(trip)


func _close_zone() -> void:
	sounds.drop()
	_covered.clear()
	_talking_to = null
	for piece: Control in [mini_map, notices]:
		piece.get_parent().remove_child(piece)
	remove_child(trip)
	trip.queue_free()


func _arrive() -> void:
	# Due fotogrammi al buio: il primo disegno di una zona nuova è il più lento, e non si deve vedere.
	for i: int in 2:
		await get_tree().process_frame
	trip.is_frozen = false
	sounds.refresh()
	_save_now()
	await iris.open(_hero_on_screen())
	is_travelling = false
	herald.is_held = false
	notices.announce(_place_name(), _place_note())


func _hero_on_screen() -> Vector2:
	return trip.stage.camera.unproject_position(trip.stage.hero.position + Vector3.UP * 0.8)


func _place_name() -> String:
	return tr(ZonePopulation.zone_title(trip.zone))


func _place_note() -> String:
	if trip.outing.plan != null:
		var floor_name: String = tr("Piano del boss") if trip.outing.plan.is_last else tr("notice.floor").format([trip.outing.plan.number])
		return "%s · %s" % [floor_name, tr("outing.advised_level").format([trip.outing.recommended_level()])]
	return "%s · %s" % [tr(journey.clock.phase()), journey.clock.text()] if trip.outing.is_outdoors() else tr("Interno")


func _can_enter(zone: String) -> bool:
	var passage: ZoneLinks.Passage = links.to_zone(zone)
	if passage != null and (passage.is_barred(can_open) if passage.lock != ZoneLinks.LEVERS else false):
		return false
	if passage != null and passage.secret != &"" and not str(passage.secret) in journey.secrets:
		return false
	return is_built(zone)


## La porta non si apre: si dice perché. Dietro un arazzo, la prima volta, c'è un segreto da leggere.
func _refuse(zone: String) -> void:
	var passage: ZoneLinks.Passage = links.to_zone(zone)
	if passage != null and passage.lock != &"" and passage.is_barred(can_open):
		notices.tell(passage.refusal_text())
	elif passage != null and passage.secret != &"" and not str(passage.secret) in journey.secrets:
		journey.find_secret(str(passage.secret))
	else:
		notices.tell(tr("game.not_built"))


## Entrando in un dungeon da fuori si può accettare una maledizione.
func _go_through(zone: String) -> void:
	if not "@" in zone or _is_same_dungeon(trip.zone, zone):
		travel(zone)
		return
	var sheet := CurseWindow.new(ZonePopulation.zone_title(zone))
	sheet.decided.connect(func(enters: bool, curses: Array[StringName]) -> void:
		if enters:
			travel.call_deferred(zone, curses))
	trip.windows.open(sheet)


# ---------------------------------------------------------------- che cosa succede nel mondo
func _on_outing(event: OutingEvent) -> void:
	match event.kind:
		&"foe_slain":
			journey.slain(event.what, trip.zone, _dice)
		&"gathered":
			journey.gathered(event.what)
			notices.tell("%s +%d" % [tr(event.thing.title), event.amount])
		&"lore":
			journey.read_page(event.what)
		&"shard":
			journey.take_shard(event.what)
		&"spared", &"finished":
			journey.judge(event.what, event.amount > 0)
		&"cleared":
			journey.finish_dungeon(event.what)
		&"talk":
			_talk(event.thing)
		&"used":
			_use(event.thing)
		&"closed":
			_refuse(event.to)
		&"ask_leave":
			_ask_leave(event)
		&"ask_fate":
			_ask_fate(event)
		&"portal":
			_go_through(event.to)
		&"hero_fell":
			_fall(event)
	if event.kind in BIG_NEWS:
		notices.announce(event.message(), "")
	elif not event.kind in TOLD_BY_JOURNEY:
		notices.tell(event.message())


func _use(thing: ZoneThing) -> void:
	match thing.kind:
		ZoneThing.SECRET:
			journey.find_secret(thing.id)
		ZoneThing.BED:
			_sleep()
		ZoneThing.STASH:
			desk.open_stash()
		ZoneThing.NOTICE when NOTICES.has(thing.id):
			var sheet: Array = NOTICES[thing.id]
			trip.windows.open(PageWindow.new(sheet[0] as String, sheet[1] as String, sheet[2] as StringName))
		_:
			notices.tell(tr("game.not_built"))


func _talk(thing: ZoneThing) -> void:
	var who: Resident = trip.resident_of(thing)
	if who == null or trip.windows.is_open():
		return
	_talking_to = who
	if who.at.distance_to(trip.battle.hero.at) > 0.1:
		trip.battle.hero.facing = trip.battle.hero.at.direction_to(who.at)
	trip.people.talk_to(who)
	trip.director.is_held = true
	Audio.set_ducked(true)
	var talk := Conversation.new(journey, String(who.id), who.is_asleep, _dice, who.title)
	desk.attend(talk)
	var window := TalkWindow.new(talk, who.model)
	window.said.connect(func(text: String) -> void: trip.speech.say(who, text, trip.residents.above.bind(who)))
	trip.windows.open(window)


func _stop_talking() -> void:
	if _talking_to == null:
		return
	if _talking_to in trip.people.present:
		trip.people.let_go(_talking_to)
	_talking_to = null
	trip.director.is_held = false
	Audio.set_ducked(false)


func _ask_fate(event: OutingEvent) -> void:
	var words := Phrase.new("«Basta… hai vinto. Fa' di me quello che vuoi.» La sua arma è a terra. Il bottino è lo stesso, ma quello che scegli resta nella storia{0}.", [""])
	var sheet := AskWindow.new(Phrase.new("ask.surrender", [Phrase.new(event.foe.title)]).text(), words.text(), ["Risparmialo", "Finiscilo"], -1,
			["Giurerà di non fare più del male e diventerà un tuo alleato ad Aldoria.", "Il regno sarà più sicuro, e la tua fama di guerriero crescerà."])
	var outing: Outing = trip.outing
	sheet.answered.connect(func(index: int) -> void:
		if index == 0:
			outing.spare()
		elif index == 1:
			outing.finish())
	trip.windows.open(sheet)


func _ask_leave(event: OutingEvent) -> void:
	var left_here: PackedStringArray = []
	if event.what != "":
		left_here.append(tr("Frammento della Corona"))
	if event.amount > 0:
		left_here.append(tr("outing.things_left").format([event.amount]))
	var text: String = tr("outing.leaving_behind").format([", ".join(left_here)]) if not left_here.is_empty() else ""
	var sheet := AskWindow.new("outing.ask_leave", text, ["Esci dal dungeon", "Resta qui"], 1 if not left_here.is_empty() else -1)
	var outing: Outing = trip.outing
	sheet.answered.connect(func(index: int) -> void:
		if index == 0:
			outing.leave_by.call_deferred(event.thing))
	trip.windows.open(sheet)


func _sleep() -> void:
	if not desk.services.can_sleep():
		desk.sleep()
		return
	is_travelling = true
	trip.is_frozen = true
	await iris.close(_hero_on_screen())
	desk.sleep()
	for i: int in 2:
		await get_tree().process_frame
	trip.is_frozen = false
	await iris.open(_hero_on_screen())
	is_travelling = false


# ---------------------------------------------------------------- la caduta
func _fall(event: OutingEvent) -> void:
	var is_final: bool = event.what == "final"
	is_travelling = true
	notices.prompt("")
	if is_final:
		# Subito: chi chiude il gioco adesso non deve ritrovare l'eroe in piedi.
		_is_closed = true
		if store != null:
			store.erase()
	Audio.stop_music(FALL_TIME)
	await get_tree().create_timer(FALL_TIME, true, false, true).timeout
	trip.windows.close_all()
	await iris.close(_hero_on_screen(), 0.7)
	trip.is_frozen = true
	if is_final:
		await iris.tell(tr("game.over"), tr("game.over_nightmare").format([journey.hero_name, journey.hero.level]), FALL_WORDS + 1.0)
		left.emit()
		return
	var cost: String = tr("outing.lost_gold").format([event.amount]) if event.amount > 0 else ""
	await iris.tell(tr("Sei stato sconfitto: ti risvegli ad Aldoria."), cost, FALL_WORDS)
	is_travelling = false
	trip.outing.wake()


# ---------------------------------------------------------------- finestre
func open_window(id: StringName) -> void:
	match id:
		&"map":
			trip.windows.open(MapWindow.new(map, _map_spot(), trip.battle.hero.facing, ZoneData.title_of(map.zone_id) if trip.outing.plan == null else ZonePopulation.zone_title(trip.zone)))
		&"diary":
			trip.windows.open(DiaryWindow.new(journey))
		&"pause":
			var pause := PauseWindow.new(journey)
			pause.asked.connect(open_window)
			pause.quit_wanted.connect(_leave_game)
			trip.windows.open(pause)
		_:
			trip.windows.open(PauseWindow.sheet_for(id, journey))


func _can_open_windows() -> bool:
	return not (is_travelling or trip.is_waiting() or trip.outing.is_over)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not _can_open_windows():
		return
	for id: StringName in WINDOW_KEYS:
		if event.is_action_pressed(id):
			get_viewport().set_input_as_handled()
			open_window(id)
			return


func _on_windows(is_open: bool) -> void:
	notices.is_held = is_open
	if not is_open:
		_stop_talking()
		for piece: CanvasItem in _covered:
			piece.visible = true
		_covered.clear()
		return
	# Con una finestra davanti l'HUD si toglie: si vedrebbe a pezzi dietro i fogli.
	for piece: Node in trip.interface.root.get_children():
		if piece is CanvasItem and piece not in [trip.windows, notices] and (piece as CanvasItem).visible:
			(piece as CanvasItem).visible = false
			_covered.append(piece as CanvasItem)


func _on_bag(is_open: bool) -> void:
	notices.is_held = is_open
	mini_map.visible = not is_open


func _on_film(is_on: bool) -> void:
	trip.is_frozen = is_on
	sounds.set_film(is_on)


func _make_film(id: String) -> GameWindow:
	var film: Film = Films.of(id, journey.shards)
	if film == null:
		return null
	var player := FilmPlayer.new(film, journey)
	player.music_wanted.connect(sounds.play_film_music)
	return player


## La dimensione del testo si cambia anche dalla pausa: il tema va rifatto subito.
func _on_setting_changed(key: StringName) -> void:
	if key == &"text_scale":
		trip.interface.root.theme = ThemeScaler.scaled(trip.interface.look(), Settings.current.text_scale)


func _on_target(thing: ZoneThing) -> void:
	notices.prompt("" if thing == null else tr(PROMPTS.get(thing.kind, "{0}")).format([thing.label()]))


func _is_calm() -> bool:
	if trip.interface.bag_open or trip.outing.is_over:
		return false
	var hero: Vector2 = trip.battle.hero.at
	return not trip.battle.foes.any(func(foe: Foe) -> bool: return foe.is_alert and not foe.has_surrendered and foe.at.distance_to(hero) < DANGER)


# ---------------------------------------------------------------- a ogni fotogramma
func _process(delta: float) -> void:
	if is_travelling and iris.is_shut:
		return
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	if store != null and not trip.is_frozen and not _is_closed and not trip.outing.is_over and store.step(real, journey):
		notices.save_mark()
	if _save_wanted:
		_save_wanted = false
		_save_now()
		notices.save_mark()
	(trip.interface as WorkshopInterface).objective_tag.show_goal(journey.objective())
	(trip.interface as WorkshopInterface).objective_tag.show_time(journey.clock)
	_map_wait -= real
	if _map_wait <= 0.0:
		_map_wait = MAP_EVERY
		_mark_map()
	if not trip.windows.is_open():
		mini_map.follow(map, _map_spot(), trip.battle.hero.facing, trip.stage.camera.yaw)
	_look_at_speaker()


## La telecamera inquadra chi parla nella parte di schermo che la finestra lascia libera.
func _look_at_speaker() -> void:
	if _talking_to == null:
		return
	var aside: Vector2 = StallWindow.ASIDE if trip.windows.top() is StallWindow else TalkWindow.ASIDE
	var camera: OrbitCamera = trip.stage.camera
	camera.go_to(VoxelModel.spot(_talking_to.at, 0.9), camera.yaw, clampf(camera.pitch, 24.0, 38.0), TALK_SPAN, aside)


# ---------------------------------------------------------------- la mappa
## Dentro una casa si vede la città, con l'eroe fermo sul tetto dell'edificio.
func _draw_map() -> void:
	_map_place = ZoneMap.outdoors_of(trip.zone) if trip.outing.plan == null else null
	if trip.outing.plan != null:
		map = ZoneMap.of_floor(trip.outing.plan)
		map.show_passages(links, _is_map_open)
	else:
		var shown: ZoneData = ZoneData.from_file(_map_place.zone_id)
		map = ZoneMap.new(shown)
		map.show_passages(ZoneLinks.of_zone(shown), _is_map_open)
	_mark_map()


## Le leve non sono una chiave: finché la grata è giù la scala è chiusa.
func _is_map_open(lock: StringName) -> bool:
	return not trip.outing.of_kind(ZoneThing.PORTAL).any(func(way: ZoneThing) -> bool: return way.is_sealed) if lock == ZoneLinks.LEVERS else can_open(lock)


func _map_spot() -> Vector2:
	if _map_place != null and _map_place.building.has_area():
		return Rect2(_map_place.building).get_center()
	return trip.battle.hero.at


func _mark_map() -> void:
	if map.zone_id != trip.zone:
		return
	map.show_foes(trip.battle.foes)
	if trip.people != null:
		var signs: Dictionary[StringName, String] = {}
		for who: Resident in trip.people.present:
			var mark: StringName = StoryMarks.NONE if who.is_animal else StoryMarks.of(journey, str(who.id))
			if mark != StoryMarks.NONE:
				signs[who.id] = str(mark)
		map.show_residents(trip.people, signs)
	var marks: Array[ZoneMap.Mark] = []
	for thing: ZoneThing in trip.outing.things:
		if thing.is_open:
			continue
		match thing.kind:
			ZoneThing.CHEST:
				marks.append(ZoneMap.Mark.new(ZoneMap.CHEST, thing.at, thing.title))
			ZoneThing.LORE, ZoneThing.SHARD:
				marks.append(ZoneMap.Mark.new(ZoneMap.STAR, thing.at, thing.title))
			ZoneThing.HERB:
				marks.append(ZoneMap.Mark.new(ZoneMap.HARVEST, thing.at, thing.title))
	map.show_things(marks)


# ---------------------------------------------------------------- salvare
func _want_save() -> void:
	_save_wanted = true
	if map != null and trip != null and not is_travelling:
		_draw_map()


func _save_now() -> void:
	if store == null or _is_closed or trip == null:
		return
	if trip.outing.is_over:
		return
	var error: Error = store.save(journey)
	if error != OK:
		notices.tell(tr("game.save_failed").format([error_string(error)]))


func _leave_game() -> void:
	if is_travelling:
		return
	is_travelling = true
	_save_now()
	_is_closed = true
	trip.windows.close_all()
	trip.is_frozen = true
	Audio.stop_music(0.8)
	await iris.close(_hero_on_screen())
	left.emit()
