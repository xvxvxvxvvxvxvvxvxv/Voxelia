extends Node
## La fetta giocata dall'inizio alla fine con il solo controller: menu, eroe nuovo, prologo, castello, Foresta, Tana, Grugnak, uscita.
## Non tocca mai la partita: legge dove sono le cose e preme i pulsanti, come chi gioca. La lancia «tools/giocata.mjs», che fa correre il
## tempo: ogni fotogramma vale un sessantesimo di secondo, per quanto ci metta il computer.

## Non succede mai: chi ha smesso di giocare aspetta qui la chiusura.
signal never

## Quanti secondi di gioco si concede a un passo prima di dire che non riesce.
const PATIENCE: float = 420.0
const ACCEPT: JoyButton = JOY_BUTTON_A
## Una copia della partita alla fine di ogni passo: con «--da=6» si riprende dal passo 6.
const STEPS: String = "user://prove/giocata_passi"

var main: Main
var folder: String = "user://prove/giocata_%d" % OS.get_process_id()
var photos: String = ""
var frames: int = 0
var first_step: int = 0
## Dopo quanti minuti di gioco smettere (0: mai). Serve a misurare un pezzo solo.
var enough: int = 0
var falls: int = 0
var step_name: String = ""
var problems: PackedStringArray = []
var _stick := Vector2.ZERO
var _way: PackedVector2Array = []
var _goal := Vector2.INF
var _busy: Dictionary[StringName, int] = {}
var _settings_path: String
var _seen_windows: Dictionary[String, int] = {}
## La visita in cui l'eroe è già stato contato come caduto.
var _fallen_in: int = 0
## Quanta vita ha tolto ogni specie, e quanti colpi si sono schivati.
var _hurt_by: Dictionary[String, int] = {}
var _moves: Dictionary[StringName, int] = {}
var _watched: int = 0
## Dov'era l'eroe l'ultima volta che si è mosso, e quando.
var _still_at := Vector2.INF
var _still_since: int = 0


func _ready() -> void:
	var line := CommandLine.of_game()
	photos = line.text("cartella", "")
	_settings_path = Settings.path
	Settings.path = folder.path_join("impostazioni.cfg")
	DirAccess.make_dir_recursive_absolute(folder)
	if line.has("lingua"):
		Settings.current.language = line.text("lingua")
	SaveStore.new(folder).erase()
	DirAccess.make_dir_recursive_absolute(STEPS)
	first_step = line.integer("da", 0)
	enough = line.integer("minuti", 0)
	if line.has("qualita"):
		Settings.current.quality = line.integer("qualita", 2) as PlayerSettings.Quality
	# La finestra di prova non ruba la tastiera a chi sta usando il computer, e non ne prende né i tasti né il mouse.
	get_window().unfocusable = true
	get_window().mouse_passthrough = true
	Game.pauses_alone = false
	main = Main.new()
	main.store = SaveStore.new(folder)
	add_child(main)
	await _play()
	_finish()


func _finish() -> void:
	main.queue_free()
	Audio.stop_music(0.0)
	# Il mixer lascia i brani in tempo vero, e qui i fotogrammi corrono: gli si dà un attimo.
	for i: int in 10:
		OS.delay_msec(200)
		await get_tree().process_frame
	SaveStore.new(folder).erase()
	if FileAccess.file_exists(Settings.path):
		DirAccess.remove_absolute(Settings.path)
	DirAccess.remove_absolute(folder)
	Settings.path = _settings_path
	print("GIOCATA %s · %s di gioco · cadute %d · finestre %s" % ["RIUSCITA" if problems.is_empty() else "FERMA", _time(), falls, _seen_windows])
	print("GIOCATA danni presi %s · mosse %s" % [_hurt_by, _moves])
	for problem: String in problems:
		print("PROBLEMA %s" % problem)
	get_tree().quit(0 if problems.is_empty() else 1)


func _time() -> String:
	return "%d:%02d" % [frames / 3600, frames / 60 % 60]


func _play() -> void:
	var steps: Array[Array] = [
		["nasce l'eroe", _be_born], ["il prologo", _watch_prologue], ["il giuramento", _swear], ["Orsino", _hear_orsino],
		["Marcus", _hear_marcus.bind(2)], ["i predoni della Foresta", _hunt], ["di nuovo Marcus", _hear_marcus.bind(5)], ["la Tana", _enter_lair],
		["il primo piano", _first_floor], ["Grugnak", _fight_boss], ["il frammento", _take_shard], ["fuori", _go_out], ["si riprende dal menu", _quit_and_continue],
	]
	if first_step > 0:
		step_name = "ripresa"
		await _frame(5)
		var saved: Journey = SaveStore.new(STEPS.path_join(str(first_step - 1))).load_journey()
		if saved == null:
			_fail("manca la partita del passo %d: prima va giocata dall'inizio" % (first_step - 1))
			return
		main._play(saved, false)
		await _until(func() -> bool: return _game() != null and _trip() != null and not _game().is_travelling, "la partita non riprende", 60.0)
	for index: int in range(first_step, steps.size()):
		var step: Array = steps[index]
		step_name = step[0]
		var is_done: bool = await (step[1] as Callable).call()
		_tell("fatto" if is_done else "NON RIUSCITO")
		if not is_done:
			_fail("non riesce")
			await _photograph("fermo")
			return
		if _game() != null:
			SaveStore.new(STEPS.path_join(str(index))).save(_journey())


func _fail(why: String) -> void:
	problems.append("%s (%s): %s — %s" % [step_name, _time(), why, _situation()])


func _situation() -> String:
	if _game() == null or _game().trip == null:
		return "schermata %s" % main.current_screen
	var trip: Expedition = _game().trip
	return "zona %s, eroe %s, vita %d/%d, livello %d, pozioni %d, oro %d, passo %d, conto %d, finestra %s, davanti %s, focus %s" % [trip.zone, trip.battle.hero.at, trip.sheet.life, trip.sheet.life_max(),
		trip.sheet.level, trip.sheet.potions, trip.sheet.gold, _journey().story.step, _journey().story.count, trip.windows.top(), trip.target.title if trip.target != null else "-", get_viewport().gui_get_focus_owner()]


func _tell(what: String) -> void:
	print("PASSO %s · %s · %s · %s" % [_time(), step_name, what, _situation()])


# ---------------------------------------------------------------- mani
func _frame(count: int = 1) -> void:
	for i: int in count:
		await get_tree().process_frame
		frames += 1
		if frames % 900 == 0 and _trip() != null and not _game().is_travelling and photos != "":
			await _photograph("%s_%s" % [step_name, _trip().zone.replace("@", "")])
		if frames % 1800 == 0:
			_tell("…")
		if enough > 0 and frames == enough * 3600:
			problems.append("smesso dopo %d minuti: %s" % [enough, _situation()])
			_finish.call_deferred()
			await never


func _game() -> Game:
	return main.current_screen as Game


func _trip() -> Expedition:
	return _game().trip if _game() != null else null


func _journey() -> Journey:
	return _game().journey


func _send(button: JoyButton, is_down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = is_down
	event.pressure = 1.0 if is_down else 0.0
	Input.parse_input_event(event)


func _tap(button: JoyButton) -> void:
	_send(button, true)
	await _frame(2)
	_send(button, false)
	await _frame(2)


## Il pulsante o il grilletto del controller legato a un'azione.
func _action(id: StringName, is_down: bool) -> void:
	for event: InputEvent in InputMap.action_get_events(id):
		if event is InputEventJoypadButton:
			_send((event as InputEventJoypadButton).button_index, is_down)
			return
		if event is InputEventJoypadMotion:
			_axis((event as InputEventJoypadMotion).axis, (event as InputEventJoypadMotion).axis_value if is_down else 0.0)
			return
	_fail("l'azione %s non ha un pulsante" % id)


func _axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


## Preme adesso e lascia fra un attimo, senza fermare il resto. Se il dito è ancora giù non fa niente.
func _press(id: StringName, held: int = 3, rest: int = 3) -> void:
	if _busy.get(id, 0) > frames:
		return
	_busy[id] = frames + held + rest
	_action(id, true)
	await _frame_only(held)
	_action(id, false)


func _frame_only(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


## Spinge la levetta verso una direzione del terreno.
func _push(way: Vector2) -> void:
	if _trip() == null:
		return
	var around: float = deg_to_rad(_trip().stage.camera.yaw)
	var stick := Vector2(way.dot(Vector2(cos(around), -sin(around))), way.dot(Vector2(sin(around), cos(around))))
	# Ogni tanto si ripete: se la finestra perde il primo piano, Godot lascia andare la levetta.
	if stick.distance_to(_stick) < 0.02 and frames % 20 != 0:
		return
	_stick = stick
	_axis(JOY_AXIS_LEFT_X, stick.x)
	_axis(JOY_AXIS_LEFT_Y, stick.y)


# ---------------------------------------------------------------- finestre
func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


## Con la croce porta il focus su un comando e lo preme.
func _go_and_press(target: Control) -> bool:
	for way: JoyButton in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_DOWN]:
		for i: int in 24:
			if _focus() == target:
				await _tap(ACCEPT)
				return true
			var before: Control = _focus()
			await _tap(way)
			if _focus() == before:
				break
	_fail("il focus non arriva a %s: è su %s" % [target, _focus()])
	return false


func _top() -> GameWindow:
	if main.stack.top() != null:
		return main.stack.top()
	return _trip().windows.top() if _trip() != null else null


func _is_open(id: int) -> bool:
	return _top() != null and _top().get_instance_id() == id


## Legge o risponde a quello che c'è davanti, come farebbe chi vuole andare avanti.
func _deal_with_window() -> void:
	var window: GameWindow = _top()
	var id: int = window.get_instance_id()
	_push(Vector2.ZERO)
	var kind: String = (window.get_script() as Script).get_global_name()
	_seen_windows[kind] = (_seen_windows.get(kind, 0) as int) + 1
	await _frame(30)
	await _photograph("%s_%d" % [kind, _seen_windows[kind]])
	if not _is_open(id):
		return
	if window is FilmPlayer or window is LoadingScreen:
		await _until(func() -> bool: return not _is_open(id), "%s non finisce" % kind, 240.0)
	elif window is AskWindow:
		# La resa: si risparmia. L'uscita: si esce.
		await _go_and_press((window as AskWindow).buttons[0])
	elif window is CurseWindow:
		await _go_and_press((window as CurseWindow).plain_button)
	elif window is TalkWindow:
		await _tap(JOY_BUTTON_B)
	elif window is PageWindow:
		for i: int in 40:
			if not _is_open(id):
				break
			await _tap(ACCEPT)
			await _frame(10)
	else:
		_fail("finestra imprevista: %s" % kind)
		await _tap(JOY_BUTTON_B)
	await _until(func() -> bool: return not _is_open(id), "%s resta aperta" % kind, 20.0)


func _until(is_true: Callable, otherwise: String, seconds: float = 30.0) -> bool:
	var limit: int = frames + roundi(seconds * 60.0)
	while frames < limit:
		if is_true.call():
			return true
		await _frame()
	_fail(otherwise)
	return false


func _photograph(what: String) -> void:
	if photos == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(photos.path_join("%05d_%s.png" % [frames / 60, what.replace(" ", "_").replace("'", "")]))


# ---------------------------------------------------------------- gambe e spada
## Un fotogramma di gioco: finestre, pericoli, strada. Falso se l'eroe è caduto (e intanto si è risvegliato).
func _live(goal: Vector2, is_fighting: bool = true) -> void:
	if _trip().sheet.life <= 0 and _fallen_in != _trip().get_instance_id():
		_fallen_in = _trip().get_instance_id()
		falls += 1
		_tell("cade")
	if _game().is_travelling or _trip().outing.is_over:
		_push(Vector2.ZERO)
		await _frame()
		return
	if _top() != null:
		await _deal_with_window()
		return
	var trip: Expedition = _trip()
	if trip.battle.hero.at.distance_to(_still_at) > 0.3:
		_still_at = trip.battle.hero.at
		_still_since = frames
	elif frames - _still_since == 1200 and not Array(trip.outing.campfires).any(func(fire: Vector2) -> bool: return fire.distance_to(_still_at) < Outing.WARMTH):
		_fail("fermo da venti secondi. " + _why_still(goal))
	if _watched != trip.get_instance_id():
		_watched = trip.get_instance_id()
		trip.battle.happened.connect(_note)
	var hero: HeroFighter = trip.battle.hero
	if trip.sheet.life < trip.sheet.life_max() * 0.45 and trip.sheet.potions > 0:
		_press(&"potion", 3, 60)
	var foe: Foe = _threat() if is_fighting else null
	if foe == null:
		var fire: Vector2 = _fire()
		if is_fighting and fire != Vector2.INF and trip.sheet.life < trip.sheet.life_max() * (0.95 if fire.distance_to(hero.at) < Outing.WARMTH else 0.6):
			if fire.distance_to(hero.at) < 1.4:
				_push(Vector2.ZERO)
			else:
				# Sul fuoco non si cammina: ci si va accanto.
				_walk_to(ZoneThing.middle(trip.battle.grid.free_near(Vector2i(fire))))
		else:
			_walk_to(goal)
	else:
		var away: float = foe.at.distance_to(hero.at)
		var danger: Vector2 = _danger()
		if danger != Vector2.ZERO:
			_push(danger)
			if trip.sheet.stamina > 25.0:
				_press(&"dodge", 3, 25)
		elif away > 1.6 and away < 3.0 and hero.lunge_rest <= 0.0:
			_push((foe.at - hero.at).normalized() * 0.4)
			_press(&"lunge")
		elif away < 1.45:
			_push((foe.at - hero.at).normalized() * 0.4)
			_press(&"attack")
		else:
			_walk_to(foe.at)
	await _frame()


func _note(event: BattleEvent) -> void:
	if event.kind == &"hero_hurt":
		var who: String = event.foe.kind if event.foe != null else "terra"
		_hurt_by[who] = _hurt_by.get(who, 0) + event.amount
	if event.kind in [&"whiff", &"dodged", &"perfect_dodge", &"hero_hurt"]:
		_moves[event.kind] = _moves.get(event.kind, 0) + 1


## Tutto quello che serve a capire perché l'eroe non si muove.
func _why_still(goal: Vector2) -> String:
	var trip: Expedition = _trip()
	var hero: HeroFighter = trip.battle.hero
	var grid: TileGrid = trip.battle.grid
	var foes: PackedStringArray = []
	for foe: Foe in trip.battle.nearest_foes(hero.at, INF, 3):
		foes.append("%s %s casella libera %s vita %s allarme %s" % [foe.kind, foe.at, grid.is_free(foe.at), foe.life, foe.is_alert])
	return "meta %s (libera %s), strada %s, levetta %s, spinta %s, comandi %s, attesa %s, colpo %s, scatto %s, carica %s, nemici %s" % [goal, grid.is_free(goal), _way, _stick, hero.walk,
		trip.controls.is_enabled, trip.is_waiting(), hero.blow, hero.dash, hero.charging_since, foes]


## Da che parte togliersi: un cerchio rosso che sta per scattare o una freccia in arrivo. Zero se non c'è fretta.
func _danger() -> Vector2:
	var battle: Battle = _trip().battle
	var hero: Vector2 = battle.hero.at
	var way := Vector2.ZERO
	for foe: Foe in battle.foes:
		if foe.is_winding() and foe.at.distance_to(hero) < foe.strike_radius() + 0.2:
			var left: float = foe.windup_length() - (battle.frame - foe.winding_since) * Battle.STEP
			# Chi gioca aspetta l'ultimo momento, ma non è un orologio.
			if left < 0.22:
				way += (hero - foe.at).normalized()
	for shot: Battle.Shot in battle.shots:
		var gap: Vector2 = hero - shot.at
		if gap.length() < 1.8 and shot.velocity.normalized().dot(gap.normalized()) > 0.9:
			way += shot.velocity.normalized().orthogonal()
	if way == Vector2.ZERO:
		return way
	# Non contro un muro.
	for turn: float in [0.0, 0.7, -0.7, 1.4, -1.4]:
		if battle.grid.is_free(hero + way.normalized().rotated(turn) * 1.6):
			return way.normalized().rotated(turn)
	return way.normalized()


## Il falò più vicino, se è a portata.
func _fire() -> Vector2:
	var best := Vector2.INF
	for fire: Vector2 in _trip().outing.campfires:
		if fire.distance_to(_trip().battle.hero.at) < minf(16.0, best.distance_to(_trip().battle.hero.at)):
			best = fire
	return best


func _threat() -> Foe:
	var best: Foe = null
	var nearest: float = 9.0
	for foe: Foe in _trip().battle.foes:
		var away: float = foe.at.distance_to(_trip().battle.hero.at)
		if foe.is_alert and not foe.has_surrendered and foe.life > 0 and away < nearest:
			nearest = away
			best = foe
	return best


func _walk_to(goal: Vector2) -> void:
	var trip: Expedition = _trip()
	var hero: HeroFighter = trip.battle.hero
	if goal.distance_to(_goal) > 0.6 or frames % 12 == 0:
		_goal = goal
		_way = trip.battle.grid.path(Vector2i(hero.at), Vector2i(goal))
		if _way.is_empty():
			_way.append(goal)
		elif trip.battle.grid.is_free(goal):
			_way[-1] = goal
	while not _way.is_empty() and _way[0].distance_to(hero.at) < 0.2:
		_way.remove_at(0)
	_push((_way[0] - hero.at).normalized() if not _way.is_empty() else Vector2.ZERO)


## Va fino a una cosa e la usa. [param find] la ritrova a ogni passo: la gente cammina e le zone si rifanno.
func _use(find: Callable, what: String, is_fighting: bool = true, may_end_elsewhere: bool = false) -> bool:
	var start: String = _trip().zone if _trip() != null else ""
	var limit: int = frames + roundi(PATIENCE * 60.0)
	while frames < limit:
		if _game() == null:
			_fail("la partita si è chiusa")
			return false
		var thing: ZoneThing = find.call() if _trip() != null and not _game().is_travelling else null
		if thing == null and may_end_elsewhere and _trip() != null and _trip().zone != start:
			return false
		if thing == null:
			await _live(_trip().battle.hero.at)
			if not _game().is_travelling and _top() == null and find.call() == null and frames % 600 == 0:
				_fail("%s non c'è" % what)
				return false
			continue
		if _trip().target == thing and _top() == null and (not is_fighting or _threat() == null) and thing.at.distance_to(_trip().battle.hero.at) < 1.5:
			_push(Vector2.ZERO)
			await _frame(6)
			if _trip().target == thing:
				await _tap(_button_of(&"interact"))
				return true
		await _live(thing.at, is_fighting)
	_fail("non arriva a %s" % what)
	return false


func _button_of(id: StringName) -> JoyButton:
	for event: InputEvent in InputMap.action_get_events(id):
		if event is InputEventJoypadButton:
			return (event as InputEventJoypadButton).button_index
	return JOY_BUTTON_INVALID


func _way_to(zone: String) -> ZoneThing:
	for thing: ZoneThing in _trip().outing.of_kind(ZoneThing.PORTAL):
		if thing.to == zone:
			return thing
	return null


func _person(id: String) -> ZoneThing:
	for thing: ZoneThing in _trip().outing.of_kind(ZoneThing.NPC):
		if thing.id == id:
			return thing
	return null


## Di zona in zona fino a destinazione, per la strada più corta che si conosce.
func _travel(to: String) -> bool:
	const ROADS: Dictionary[String, String] = {"in_castle>town": "town", "town>in_castle": "in_castle", "town>forest": "forest", "forest>town": "town", "in_castle>forest": "town", "town>in_alch": "in_alch", "in_alch>town": "town", "forest>in_alch": "town", "in_alch>forest": "town", "in_alch>tana@1": "town", "in_alch>tana@2": "town", "in_castle>in_alch": "town",
		"forest>in_castle": "town", "forest>tana@1": "tana@1", "town>tana@1": "forest", "tana@1>tana@2": "tana@2", "town>tana@2": "forest", "forest>tana@2": "tana@1"}
	for hop: int in 12:
		await _until(func() -> bool: return _trip() != null and not _game().is_travelling, "il viaggio non finisce")
		if _trip().zone == to:
			return true
		var here: String = _trip().zone
		var next: String = ROADS.get(here + ">" + to, "")
		if next == "":
			_fail("da %s non so andare a %s" % [here, to])
			return false
		if not await _use(func() -> ZoneThing: return _way_to(next) if _trip().zone == here else null, "la strada per " + next, true, true):
			if _trip().zone == here:
				return false
		await _until(func() -> bool: return _trip().zone != here or _top() != null or _game().is_travelling, "la strada per %s non si apre" % next, 6.0)
		while _top() != null:
			await _deal_with_window()
		await _frame(10)
	return false


## Parla con qualcuno scegliendo quello che serve alla storia, finché [param is_done] non è vero.
func _talk(zone: String, who: String, kinds: Array[StringName], is_done: Callable) -> bool:
	if not await _travel(zone):
		return false
	if not await _use(func() -> ZoneThing: return _person(who), who, false):
		return false
	if not await _until(func() -> bool: return _top() is TalkWindow, "%s non risponde" % who, 5.0):
		return false
	await _frame(40)
	await _photograph("parla_" + who)
	var window: TalkWindow = _top() as TalkWindow
	for i: int in 12:
		if is_done.call() or _top() != window:
			break
		while window.is_saying():
			await _tap(ACCEPT)
		await _frame(20)
		var found: TalkChoice = null
		for choice: TalkChoice in window.choices:
			if choice.option.kind in kinds:
				found = choice
		if found == null:
			_fail("%s non ha niente da dire sulla storia: %s" % [who, window.choices.map(func(choice: TalkChoice) -> StringName: return choice.option.kind)])
			return false
		if not await _go_and_press(found):
			return false
		await _frame(10)
	while _top() != null:
		await _deal_with_window()
	return is_done.call()


# ---------------------------------------------------------------- i passi
func _be_born() -> bool:
	await _until(func() -> bool: return main.current_screen is MainMenu, "manca il menu")
	await _frame(60)
	await _photograph("menu")
	var menu: MainMenu = main.current_screen
	await _tap(ACCEPT)
	if not await _until(func() -> bool: return menu.page is NewHeroPage, "non si apre la nascita dell'eroe", 5.0):
		return false
	await _frame(40)
	await _photograph("nascita")
	var page: NewHeroPage = menu.page
	return await _go_and_press(page.begin_button)


func _watch_prologue() -> bool:
	if not await _until(func() -> bool: return main.stack.top() is LoadingScreen or main.stack.top() is FilmPlayer, "manca il caricamento", 10.0):
		return false
	while main.stack.top() != null and problems.is_empty():
		await _deal_with_window()
	return await _until(func() -> bool: return _game() != null and not _game().is_travelling, "la partita non comincia", 60.0)


func _swear() -> bool:
	await _photograph("aldoria")
	return await _talk("in_castle", "re", [&"oath"], func() -> bool: return int(_journey().story.stage) == 1)


func _hear_orsino() -> bool:
	return await _talk("in_castle", "ciambellano", [&"listen", &"next"], func() -> bool: return _journey().story.step == 1)


func _hear_marcus(goal: int) -> bool:
	return await _talk("town", "marcus", [&"listen", &"next"], func() -> bool: return _journey().story.step == goal)


func _hunt() -> bool:
	var limit: int = frames + 60 * 60 * 15
	while frames < limit and _journey().story.step < 4:
		if not await _travel("forest"):
			return false
		var prey: Foe = null
		for foe: Foe in _trip().battle.nearest_foes(_trip().battle.hero.at, INF, 99):
			if foe.kind in [&"goblin", &"arciere"]:
				prey = foe
				break
		await _dress()
		if await _pick_near():
			continue
		await _live(prey.at if prey != null else _trip().battle.hero.at)
	await _photograph("foresta")
	return _journey().story.step == 4


## Raccoglie quello che è vicino, se non c'è pericolo.
func _loot() -> void:
	for kind: StringName in [ZoneThing.DROP, ZoneThing.CHEST, ZoneThing.LORE]:
		for thing: ZoneThing in _trip().outing.of_kind(kind):
			var trip: Expedition = _trip()
			if thing.is_usable() and not trip.sheet.backpack.is_full() and not trip.outing.is_over:
				await _use(func() -> ZoneThing: return thing if _trip() == trip and thing in trip.outing.things and thing.is_usable() else null, thing.title)
				if _trip() != trip:
					return


## Un passo verso quello che è rimasto a terra qui vicino. Falso se non c'è niente o c'è pericolo.
func _pick_near() -> bool:
	var trip: Expedition = _trip()
	if _game().is_travelling or _top() != null or trip.outing.is_over or _threat() != null or trip.sheet.backpack.is_full():
		return false
	for drop: ZoneThing in trip.outing.of_kind(ZoneThing.DROP):
		if drop.at.distance_to(trip.battle.hero.at) < 7.0:
			if trip.target == drop:
				await _tap(_button_of(&"interact"))
			else:
				await _live(drop.at)
			return true
	return false


## Compra pozioni dall'erborista, finché bastano i soldi.
func _buy_potions(wanted: int) -> bool:
	if _trip().sheet.potions >= wanted or "@" in _trip().zone or _trip().sheet.gold < 15:
		return true
	if not await _travel("in_alch"):
		return false
	if not await _use(func() -> ZoneThing: return _person("mira"), "l'erborista", false):
		return false
	if not await _until(func() -> bool: return _top() is TalkWindow, "l'erborista non risponde", 5.0):
		return false
	await _frame(40)
	var talk: TalkWindow = _top() as TalkWindow
	while talk.is_saying():
		await _tap(ACCEPT)
	await _frame(20)
	for choice: TalkChoice in talk.choices:
		if choice.option.kind == &"alchemist":
			await _go_and_press(choice)
			break
	if not await _until(func() -> bool: return _top() is ShopWindow, "la bottega non si apre", 5.0):
		return false
	await _frame(40)
	await _photograph("erborista")
	var shop: ShopWindow = _top() as ShopWindow
	for i: int in 20:
		if shop.tray.current() != null and shop.tray.current().model.begins_with("merce/pozion"):
			break
		await _tap(JOY_BUTTON_DPAD_RIGHT)
	for i: int in wanted:
		var before: int = _trip().sheet.potions
		if before >= wanted:
			break
		await _tap(ACCEPT)
		await _frame(20)
		if _trip().sheet.potions == before:
			break
	_tell("compra")
	for i: int in 4:
		if _top() != null:
			await _tap(JOY_BUTTON_B)
			await _frame(30)
	return _top() == null


## Apre lo zaino, preme «Equipaggia i migliori» e lo chiude: solo quando c'è di meglio.
func _dress() -> void:
	var bag: Backpack = _trip().sheet.backpack
	if not bag.items.any(func(item: GearItem) -> bool: return bag.gain(item) > 0) or _top() != null or _game().is_travelling:
		return
	_push(Vector2.ZERO)
	await _tap(_button_of(&"inventory"))
	if not await _until(func() -> bool: return _trip().interface.bag_open, "lo zaino non si apre", 3.0):
		return
	await _frame(40)
	for node: Node in _trip().interface.root.find_children("*", "Button", true, false):
		if (node as Button).text == "bag.wear_best":
			await _go_and_press(node as Button)
	await _photograph("zaino")
	await _tap(JOY_BUTTON_B)
	await _until(func() -> bool: return not _trip().interface.bag_open, "lo zaino non si chiude", 3.0)


func _enter_lair() -> bool:
	return await _buy_potions(8) and await _travel("tana@1")


func _clean() -> void:
	var limit: int = frames + 60 * 60 * 10
	var trip: Expedition = _trip()
	while frames < limit and _trip() == trip:
		var left: Array[Foe] = trip.battle.nearest_foes(trip.battle.hero.at, INF, 1)
		if left.is_empty():
			return
		if not await _pick_near():
			await _live(left[0].at)


func _first_floor() -> bool:
	for attempt: int in 6:
		if not await _buy_potions(4) or not await _travel("tana@1"):
			return false
		var trip: Expedition = _trip()
		await _photograph("tana")
		await _clean()
		if _trip() == trip:
			await _loot()
			await _dress()
		if _trip() != trip:
			continue
		for pull: int in 4:
			for lever: ZoneThing in trip.outing.of_kind(ZoneThing.LEVER):
				if _trip() == trip and trip.outing.of_kind(ZoneThing.PORTAL).any(func(way: ZoneThing) -> bool: return way.is_sealed):
					await _use(func() -> ZoneThing: return lever if _trip() == trip else null, "la leva", false)
			await _frame(30)
			if _trip() != trip or not trip.outing.of_kind(ZoneThing.PORTAL).any(func(way: ZoneThing) -> bool: return way.is_sealed):
				break
		if _trip() == trip and await _travel("tana@2"):
			return true
	return false


func _fight_boss() -> bool:
	for attempt: int in 6:
		if _trip().zone != "tana@2" and not (await _buy_potions(6) and await _first_floor()):
			return false
		var trip: Expedition = _trip()
		await _photograph("tana_2")
		var limit: int = frames + 60 * 60 * 10
		while frames < limit and _trip() == trip and not _journey().deeds.lords.has("tana"):
			var left: Array[Foe] = trip.battle.nearest_foes(trip.battle.hero.at, INF, 1)
			if not await _pick_near():
				await _live(left[0].at if not left.is_empty() else trip.battle.hero.at)
			await _dress()
		if _journey().deeds.lords.has("tana"):
			return true
	return false


func _take_shard() -> bool:
	await _photograph("frammento")
	for i: int in 5:
		if _trip().outing.of_kind(ZoneThing.SHARD).is_empty():
			break
		await _use(func() -> ZoneThing: return _trip().outing.of_kind(ZoneThing.SHARD)[0] if not _trip().outing.of_kind(ZoneThing.SHARD).is_empty() else null, "il frammento")
	await _frame(240)
	while _top() != null:
		await _deal_with_window()
		await _frame(60)
	return _journey().shards == ["tana"]


func _go_out() -> bool:
	if not await _use(func() -> ZoneThing:
		for way: ZoneThing in _trip().outing.of_kind(ZoneThing.PORTAL):
			if way.is_exit:
				return way
		return null, "l'uscita"):
		return false
	await _frame(20)
	while _top() != null:
		await _deal_with_window()
	return await _until(func() -> bool: return _trip().zone == "forest" and not _game().is_travelling, "non si esce")


func _quit_and_continue() -> bool:
	var level: int = _trip().sheet.level
	await _frame(60)
	await _tap(_button_of(&"pause"))
	if not await _until(func() -> bool: return _top() is PauseWindow, "la pausa non si apre", 3.0):
		return false
	await _frame(40)
	await _photograph("pausa")
	_game()._leave_game()
	if not await _until(func() -> bool: return main.current_screen is MainMenu, "non si torna al menu", 10.0):
		return false
	await _frame(60)
	var journey: Journey = SaveStore.new(folder).load_journey()
	return journey.hero.level == level and journey.shards == ["tana"]
