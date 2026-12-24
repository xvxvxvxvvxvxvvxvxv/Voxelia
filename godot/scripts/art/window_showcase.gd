class_name WindowShowcase
extends Node
## Le finestre del diario sopra il mondo vero, con una partita d'esempio: per le foto, per le prove e per provarle a mano (F6 e poi J, K, M,
## Esc). Mostra anche come si collegano: chi tiene la partita fa le stesse cose.

const PLACES: Dictionary[String, StringName] = {"town": ArtStage.TOWN, "forest": ArtStage.FOREST, "tana@1": ArtStage.DUNGEON}

## Quale finestra aprire subito: «pause», «quests», «diary», «map». Vuota: solo l'HUD, con i suoi avvisi.
var first: StringName = &""
## Con che linguetta si apre il diario.
var diary_tab: int = 0
## Le missioni si aprono già sulla domanda «Abbandona?».
var is_asking: bool = false
var zone: String = "town"
var is_late: bool = true
var journey: Journey
var map: ZoneMap
var interface: WorkshopInterface
var stage: ArtStage
var stack := WindowStack.new()
var notices := Notices.new()
var mini_map := MiniMap.new()
## Le finestre chieste dalla pausa, e se si è chiesto di uscire: lo guardano le prove.
var asked: Array[StringName] = []
var has_quit: bool = false
## I pezzi dell'HUD tolti di mezzo da una finestra.
var _covered: Array[CanvasItem] = []


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	var line := CommandLine.of_game()
	if line.text("dispositivo") == "controller":
		InputDevice.current = InputDevice.Kind.GAMEPAD
	if line.integer("testo", 100) != 100:
		Settings.current.text_scale = line.integer("testo", 100) / 100.0
	if journey == null:
		journey = SampleJourney.after_the_lair() if is_late else SampleJourney.on_the_road()
	stage = ArtStage.new(PLACES[zone])
	add_child(stage)
	var direction := WorkshopDirection.new()
	direction.dress(stage)
	stage.hero.set_look(journey.look)
	stage.hero.wear(journey.hero.backpack)
	map = SampleJourney.map_of(zone, journey)
	journey.hero.objective = ""
	interface = WorkshopInterface.new(journey.hero, stage)
	add_child(interface)
	interface.root.add_child(mini_map)
	interface.root.move_child(mini_map, 0)
	interface.root.add_child(notices)
	interface.root.add_child(stack)
	stack.changed.connect(_on_window_open)
	Settings.current.changed.connect(_on_setting_changed)
	interface.objective_tag.show_goal(journey.objective())
	journey.told.connect(func(message: Phrase) -> void: notices.tell(message.text()))
	journey.announced.connect(func(title: Phrase, text: Phrase) -> void: notices.announce(title.text(), text.text() if text != null else ""))
	journey.milestone.connect(notices.save_mark)
	if first != &"":
		open(first)
		if is_asking:
			(stack.top() as QuestWindow).cards[0].ask(true)
	else:
		_speak()
	remove_from_group(PhotoMode.BUSY_GROUP)


func _process(_delta: float) -> void:
	interface.objective_tag.show_goal(journey.objective())
	interface.objective_tag.show_time(journey.clock)
	if not stack.is_open():
		mini_map.follow(map, hero_at(), hero_facing(), stage.camera.yaw)


## Con una finestra davanti l'HUD si toglie: si vedrebbe a pezzi dietro i fogli.
func _on_window_open(is_open: bool) -> void:
	notices.is_held = is_open
	if is_open:
		for piece: Node in interface.root.get_children():
			if piece is CanvasItem and piece not in [stack, notices] and (piece as CanvasItem).visible:
				(piece as CanvasItem).visible = false
				_covered.append(piece as CanvasItem)
		return
	for piece: CanvasItem in _covered:
		piece.visible = true
	_covered.clear()


## La dimensione del testo si cambia anche dalla pausa: il tema va rifatto subito.
func _on_setting_changed(key: StringName) -> void:
	if key == &"text_scale":
		interface.root.theme = ThemeScaler.scaled(WorkshopTheme.make(), Settings.current.text_scale)


func hero_at() -> Vector2:
	return Vector2(stage.hero.position.x, stage.hero.position.z) / VoxelModel.TILE


func hero_facing() -> Vector2:
	return Vector2(sin(stage.hero.rotation.y), cos(stage.hero.rotation.y))


func open(window: StringName) -> void:
	match window:
		&"map":
			stack.open(MapWindow.new(map, hero_at(), hero_facing(), _title()))
		&"diary":
			stack.open(DiaryWindow.new(journey, diary_tab as DiaryWindow.Tab))
		&"pause":
			var pause := PauseWindow.new(journey)
			pause.asked.connect(func(what: StringName) -> void:
				asked.append(what)
				open(what))
			pause.quit_wanted.connect(func() -> void: has_quit = true)
			stack.open(pause)
		_:
			stack.open(PauseWindow.sheet_for(window, journey))


func _title() -> String:
	return "Aldoria, la Città" if zone == "town" else "Foresta di Elmwood" if zone == "forest" else "Tana dei Goblin"


func _unhandled_input(event: InputEvent) -> void:
	for window: StringName in [&"quests", &"diary", &"map", &"pause"]:
		if not stack.is_open() and event.is_action_pressed(window):
			get_viewport().set_input_as_handled()
			open(window)
			return


## Un po' di tutto quello che l'HUD sa dire.
func _speak() -> void:
	for i: int in 3:
		notices.tell(tr("bag.sells").format([12]))
	notices.tell(Phrase.new("{0}: {1}/{2}", [Phrase.new("Caccia ai lupi"), 3, 8]).text())
	notices.tell(Phrase.new("Missione aggiornata: {0} — torna da {1}", [Phrase.new("Il gatto scomparso"), QuestLog.person("tommaso")]).text())
	notices.announce(Phrase.new("story.act_one", [Phrase.new("La strada del sud")]).text(), Phrase.new("story.now_open", [Phrase.new("Tana dei Goblin")]).text())
	notices.prompt(tr("notice.talk_to").format([QuestLog.person("marcus").text()]), &"interact")
	notices.save_mark()
