class_name MainMenu
extends Node
## Il menu principale: il banco in 3D e, davanti, il foglio che racconta la gemma scelta. La gemma della Storia apre la partita salvata o
## fa nascere un eroe; quando la partita è pronta il menu ha finito, e lo dice con [signal journey_chosen].

## La partita da giocare, già scritta su disco. [param is_new]: è appena nata, e comincia dal prologo.
signal journey_chosen(journey: Journey, is_new: bool)
## Si vuole chiudere il gioco: a schermo intero la finestra non ha la sua X.
signal quit_wanted

## Quanto gira l'eroe per ogni pixel trascinato.
const DRAG_TURN: float = 0.011
## E a ogni pressione dei tasti delle pagine.
const NUDGE: float = PI / 4.0
const PAGE := Rect2(96.0, 530.0, 640.0, 360.0)

var crown := CrownChoice.new()
var bench := MenuBench.new()
var root := Control.new()
var enter_button := Button.new()
## Dove sta la partita. Le prove lo cambiano prima di aprire il menu.
var store := SaveStore.new()
## I fogli aperti sopra il menu (impostazioni, eroe nuovo…), uno sull'altro.
var pages := WindowStack.new()
var page: MenuPage:
	get:
		return pages.top() as MenuPage
## Quale foglio mostrare appena aperto: serve alle foto.
var first_page: GDScript
var _front := Control.new()
var _layer := CanvasLayer.new()
var _page := KraftSheet.new()
var _thread := Control.new()
var _title: Label
var _subtitle: Label
var _about: Label
var _note: Label
var _turn_hint := PanelContainer.new()
var _dragged: float = 0.0
## Chi aveva il focus quando si è aperto il primo foglio.
var _opener: Control
## La partita è scelta: da qui in poi il menu non risponde più.
var _is_done: bool = false


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	add_child(bench)
	bench.set_gems(crown.gems)
	add_child(_layer)
	add_child(InputDevice.new())
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dress()
	Settings.current.changed.connect(_on_setting_changed)
	root.gui_input.connect(_on_bench_input)
	_layer.add_child(root)
	_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_front)
	_thread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_thread.set_anchors_preset(Control.PRESET_FULL_RECT)
	_thread.draw.connect(_draw_thread)
	_build_page()
	_build_foot()
	_front.add_child(_thread)
	_build_turn_hint()
	root.add_child(pages)
	pages.changed.connect(_on_pages_changed)
	crown.story_stage = store.summary().get("stage", 0)
	crown.changed.connect(_refresh)
	bench.show_gem(crown.selected, crown.angle, true)
	_refresh()
	enter_button.grab_focus()
	if first_page == NewHeroPage:
		_open_new_hero()
	elif first_page == StoryPage:
		_open_story()
	elif first_page != null:
		open_page(first_page.new() as MenuPage)
	remove_from_group(PhotoMode.BUSY_GROUP)


func _dress() -> void:
	root.theme = ThemeScaler.scaled(WorkshopTheme.make(), Settings.current.text_scale)


func _on_setting_changed(key: StringName) -> void:
	if key == &"text_scale":
		_dress()


func _build_page() -> void:
	var low: Control = ArtInterface.pin(Control.new(), Vector2(0.0, 1.0))
	_front.add_child(low)
	ArtInterface.place(_page, PAGE)
	_page.rotation = deg_to_rad(-0.7)
	low.add_child(_page)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", 4)
	ArtInterface.place(lines, Rect2(44.0, 34.0, PAGE.size.x - 88.0, PAGE.size.y - 68.0))
	_page.add_child(lines)
	_title = ArtInterface.label("", &"PageTitle")
	_subtitle = ArtInterface.label("", &"Small")
	_about = ArtInterface.label("", &"Ink")
	_note = ArtInterface.label("", &"InkStrong")
	for node: Label in [_title, _subtitle, _about, _note]:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(node)
	var gap := Control.new()
	gap.custom_minimum_size.y = 6.0
	_subtitle.add_sibling(gap)
	_about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	lines.add_child(row)
	for step: int in [-1, 1]:
		row.add_child(_arrow(step))
	enter_button.theme_type_variation = &"Primary"
	enter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enter_button.pressed.connect(enter)
	# Da «Entra» sinistra e destra girano la corona, invece di cercare un altro bottone.
	enter_button.gui_input.connect(_turn_with)
	row.add_child(enter_button)


## Un bottone con una freccia piena, disegnata: quelle dei font cambiano misura da una lingua all'altra.
func _arrow(step: int) -> Button:
	var arrow := Button.new()
	arrow.theme_type_variation = &"Quiet"
	arrow.focus_mode = Control.FOCUS_NONE
	arrow.custom_minimum_size = Vector2(66.0, 58.0)
	arrow.pressed.connect(crown.turn.bind(step))
	arrow.draw.connect(func() -> void:
		var middle := arrow.size * 0.5 + Vector2(0.0, -3.0)
		arrow.draw_colored_polygon([middle + Vector2(12.0 * step, 0.0), middle + Vector2(-8.0 * step, -13.0), middle + Vector2(-8.0 * step, 13.0)], WorkshopTheme.INK))
	return arrow


func _build_foot() -> void:
	var low: Control = ArtInterface.pin(Control.new(), Vector2(0.0, 1.0))
	_front.add_child(low)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	ArtInterface.place(row, Rect2(96.0, 948.0, 900.0, 60.0))
	low.add_child(row)
	var entries: Dictionary[String, Callable] = {
		"Impostazioni": func() -> void: open_page(SettingsPage.new()), "Comandi": func() -> void: open_page(ControlsPage.new()),
		"menu.quit": quit_wanted.emit,
	}
	for title: String in entries:
		var button := Button.new()
		button.theme_type_variation = &"Quiet"
		button.text = title
		button.pressed.connect(entries[title])
		button.ready.connect(func() -> void:
			button.focus_neighbor_top = button.get_path_to(enter_button)
			if enter_button.focus_neighbor_bottom.is_empty():
				enter_button.focus_neighbor_bottom = enter_button.get_path_to(button))
		row.add_child(button)


## Come si gira l'eroe sul piatto: si vede solo quando c'è lui davanti.
func _build_turn_hint() -> void:
	var low: Control = ArtInterface.pin(Control.new(), Vector2(1.0, 1.0))
	root.add_child(low)
	_turn_hint.theme_type_variation = &"DarkStrip"
	_turn_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_turn_hint.hide()
	var corner := HBoxContainer.new()
	corner.alignment = BoxContainer.ALIGNMENT_END
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ArtInterface.place(corner, Rect2(1170.0, 996.0, 700.0, 52.0))
	low.add_child(corner)
	corner.add_child(_turn_hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_turn_hint.add_child(row)
	for action: StringName in [&"tab_previous", &"tab_next"]:
		row.add_child(InputGlyph.new(action, 34.0))
	row.add_child(ArtInterface.label("new_hero.turn"))


func _refresh() -> void:
	var gem: CrownChoice.Gem = crown.chosen()
	bench.show_gem(crown.selected, crown.angle)
	_title.text = gem.title
	_subtitle.text = gem.subtitle
	_about.text = gem.about
	_about.visible = gem.about != "" and crown.state() != CrownChoice.State.LOCKED
	_note.text = crown.note()
	_note.visible = crown.note() != ""
	enter_button.text = "Entra"
	enter_button.disabled = crown.state() != CrownChoice.State.OPEN


## Appoggia un foglio sul banco. Il resto si nasconde; chiudendolo si torna dov'era il focus.
func open_page(sheet: GameWindow) -> void:
	if not pages.is_open():
		_opener = get_viewport().gui_get_focus_owner()
		_front.hide()
		bench.title.hide()
	pages.open(sheet)


func _on_pages_changed(is_open: bool) -> void:
	if is_open or _is_done:
		return
	_front.show()
	bench.title.show()
	bench.look_at_spot(MenuBench.Spot.CROWN)
	_refresh()
	if _opener != null:
		_opener.grab_focus()


## Apre la gemma scelta.
func enter() -> void:
	match crown.chosen().key:
		"story":
			_open_story()
		"film":
			play_film(Films.PROLOGUE)


# ---------------------------------------------------------------- la Storia
## Se c'è una partita, la sua scheda; se no si va dritti a far nascere un eroe.
func _open_story() -> void:
	if not store.exists():
		_open_new_hero()
		return
	var journey: Journey = store.load_journey()
	var sheet := StoryPage.new(bench, store, journey)
	sheet.continue_wanted.connect(func() -> void: _choose(journey, false))
	sheet.new_wanted.connect(_open_new_hero)
	sheet.import_wanted.connect(_ask_import)
	sheet.export_wanted.connect(_ask_export.bind(journey))
	open_page(sheet)


func _open_new_hero() -> void:
	var sheet := NewHeroPage.new(bench, not store.exists())
	sheet.import_wanted.connect(_ask_import)
	sheet.born.connect(func(journey: Journey) -> void:
		_replace_with(Phrase.new("Stai per iniziare una nuova partita della Modalità Storia. Prende il posto di quella salvata:"), "Sì, nuova partita",
				func() -> void:
					if _keep(journey):
						_choose(journey, true)))
	open_page(sheet)


## Fa [param then] subito se non c'è niente da perdere; se no chiede due volte.
func _replace_with(reason: Phrase, yes: String, then: Callable) -> void:
	if not store.exists():
		then.call()
		return
	var sheet := ReplacePage.new(bench, store, store.load_journey(), reason, yes)
	sheet.confirmed.connect(then)
	sheet.kept.connect(_tell)
	open_page(sheet)


## Scrive la partita. La vecchia si perde solo se la nuova è davvero sul disco.
func _keep(journey: Journey) -> bool:
	var error: Error = store.replace(journey)
	if error != OK:
		_tell(Phrase.new("menu.save.failed", [error_string(error)]))
		return false
	crown.story_stage = int(journey.story.stage)
	return true


func _choose(journey: Journey, is_new: bool) -> void:
	if _is_done:
		return
	_is_done = true
	journey_chosen.emit(journey, is_new)


func _tell(message: Phrase) -> void:
	if page != null:
		page.tell(message)


# ---------------------------------------------------------------- l'eroe dell'originale
func _ask_import() -> void:
	_pick_file(FileDialog.FILE_MODE_OPEN_FILE, "", import_from)


## Legge un file dell'originale e ne fa la partita salvata. Quella che c'è si sostituisce solo con due conferme.
func import_from(path: String) -> void:
	var file: HeroFile = store.import_hero(FileAccess.get_file_as_string(path))
	if file.error != null:
		_tell(file.error)
		return
	_replace_with(Phrase.new("menu.import.replaces", [file.hero_name, file.level]), "Sì, importa", func() -> void:
		if not _keep(file.journey):
			return
		pages.close_all()
		_open_story()
		var welcome := Phrase.new("menu.import.done", [file.hero_name])
		_tell(Phrase.new("{0} {1}", [welcome, file.notice]) if file.notice != null else welcome))


func _ask_export(journey: Journey) -> void:
	_pick_file(FileDialog.FILE_MODE_SAVE_FILE, HeroFile.file_name(journey, Time.get_date_string_from_system()), export_to.bind(journey))


func export_to(path: String, journey: Journey) -> void:
	var whole: String = path if path.ends_with(".json") else path + HeroFile.EXTENSION
	var file: FileAccess = FileAccess.open(whole, FileAccess.WRITE)
	if file == null:
		_tell(Phrase.new("menu.export.failed", [error_string(FileAccess.get_open_error())]))
		return
	file.store_string(store.export_hero(journey))
	file.close()
	_tell(Phrase.new("menu.export.done", [whole.get_file()]))


## La finestra dei file è quella del sistema: chi gioca ci trova le sue cartelle.
func _pick_file(mode: FileDialog.FileMode, file_name: String, then: Callable) -> void:
	var dialog := FileDialog.new()
	dialog.use_native_dialog = true
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = mode
	dialog.filters = ["*.json;Voxelia"]
	dialog.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	dialog.current_file = file_name
	dialog.file_selected.connect(then)
	for moment: Signal in [dialog.file_selected, dialog.canceled]:
		moment.connect(dialog.queue_free.unbind(1) if moment == dialog.file_selected else dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered_ratio(0.6)


# ---------------------------------------------------------------- i filmati
## Mostra un filmato sopra il menu, dopo averlo montato dietro la schermata di caricamento.
func play_film(id: String) -> void:
	var player := FilmPlayer.new(Films.of(id), Journey.newborn("", {}, 1))
	var loading := LoadingScreen.new(Phrase.new("Prologo e filmati"), Phrase.new("La storia della Corona"))
	open_page(loading)
	loading.finished.connect(func() -> void:
		pages.open(player)
		loading.leave())
	loading.run(player.works(), player.work_names())


func _unhandled_input(event: InputEvent) -> void:
	if not pages.is_open():
		_turn_with(event)
		return
	for turn: Array in [[&"tab_previous", -NUDGE], [&"tab_next", NUDGE]]:
		if bench.is_on_hero and event.is_action_pressed(turn[0] as StringName):
			bench.stand.turn_by(turn[1] as float)
			get_viewport().set_input_as_handled()


func _turn_with(event: InputEvent) -> void:
	for turn: Array in [[&"ui_left", -1], [&"ui_right", 1], [&"tab_previous", -1], [&"tab_next", 1]]:
		if event.is_action_pressed(turn[0] as StringName):
			crown.turn(turn[1] as int)
			get_viewport().set_input_as_handled()
			return


## Trascinando si gira la corona come nell'originale; ogni sesto di giro è una gemma.
func _on_bench_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion == null or motion.button_mask & MOUSE_BUTTON_MASK_LEFT == 0:
		_dragged = 0.0
		return
	if pages.is_open():
		bench.stand.turn_by(motion.relative.x * DRAG_TURN)
		return
	_dragged += motion.relative.x * 0.008
	if absf(_dragged) > TAU / 12.0:
		crown.turn(-1 if _dragged > 0.0 else 1)
		_dragged -= signf(_dragged) * TAU / 6.0


func _process(_delta: float) -> void:
	_turn_hint.visible = bench.is_on_hero and page != null
	_thread.queue_redraw()


## Il filo rosso dal foglio alla gemma, come quelli dello zaino.
func _draw_thread() -> void:
	var ratio: Vector2 = get_viewport().get_visible_rect().size / root.size
	WorkshopThread.draw(_thread, _page.get_global_rect().position + Vector2(PAGE.size.x - 26.0, 30.0), bench.gem_on_screen() / ratio)
