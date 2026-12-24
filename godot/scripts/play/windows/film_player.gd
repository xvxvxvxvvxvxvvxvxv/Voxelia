class_name FilmPlayer
extends GameWindow
## Un filmato girato nel mondo vero, a tutto schermo. Un tasto qualunque completa la frase e, se è già completa, passa avanti; tenerlo
## premuto salta tutto. Prima di cominciare monta i luoghi: con [method works] lo può fare la schermata di caricamento.

## Finito o saltato: la finestra è già chiusa.
signal finished
## Che musica vuole la scena che comincia.
signal music_wanted(track: String)

## Quanto si tiene premuto per saltare, e da quando si vede che sta succedendo qualcosa.
const HOLD: float = 0.9
const HOLD_SHOWN: float = 0.18
const HINT_TIME: float = 3.0
## Passando avanti l'immagine si spegne e si riaccende in questo tempo, per ogni verso.
const BLINK: float = 0.22
## Il testo resta sotto gli occhi: una riga non è mai più larga di così.
const TEXT_WIDTH: float = 1280.0
## Quanto aspettano i titoli in lettere normali fra la prima riga e la seconda.
const SUBTITLE_DELAY: float = 0.7
const CUBES: int = 12

var stage: FilmStage
## Secondi dall'inizio del filmato.
var time: float = 0.0
## Per le foto: il filmato si ferma a questo secondo. Meno uno: non si ferma.
var stop_at: float = -1.0
var _film: Film
var _works: Array[Callable] = []
var _is_built: bool = false
var _is_running: bool = false
var _index: int = -1
var _is_told: bool = false
## Verso dove si sta passando avanti, meno uno se si va da soli.
var _jump_to: float = -1.0
var _blink: float = 0.0
var _held: float = -1.0
var _hint_left: float = 0.0
var _shown_bar: float = 0.0
var _screen := TextureRect.new()
var _glass := ShaderMaterial.new()
var _bars: Array[ColorRect] = []
var _foot := VBoxContainer.new()
var _name := ArtInterface.label("", &"FilmName")
var _text := ArtInterface.label("", &"FilmText")
var _head := VBoxContainer.new()
var _title := ArtInterface.label("", &"FilmTitle")
var _subtitle := ArtInterface.label("", &"FilmSubtitle")
var _letters: FilmLetters
var _letters_picture := TextureRect.new()
var _hint := HBoxContainer.new()
var _hint_text := ArtInterface.label("film.hold", &"Small")
var _progress := Control.new()


func _init(film: Film, journey: Journey) -> void:
	super()
	_film = film
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	stage = FilmStage.new(film, journey)
	_works = stage.works()
	_works.append(_mark_built)


## I lavori che restano da fare prima di cominciare, e come si chiamano. Chi li fa fare alla schermata di caricamento poi apre il filmato.
func works() -> Array[Callable]:
	return _works


func work_names() -> PackedStringArray:
	var names: PackedStringArray = stage.work_names()
	names.append("film.work.cast")
	return names


func _mark_built() -> void:
	_is_built = true


func _ready() -> void:
	theme = ThemeScaler.scaled(WorkshopTheme.make(), Settings.current.text_scale)
	add_child(stage)
	_build_screen()
	_build_words()
	_build_hint()
	resized.connect(_fit)
	_fit()
	grab_focus()
	# Mentre si guarda un filmato il gioco dietro non si disegna.
	get_viewport().disable_3d = true
	_prepare()


## Un luogo per fotogramma, poi ogni scena si disegna una volta al buio: così durante il filmato la scheda video non scopre niente di nuovo.
func _prepare() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	if not _is_built:
		for work: Callable in _works:
			work.call()
			await get_tree().process_frame
			if not is_inside_tree() or _is_leaving:
				return
	for i: int in _film.scenes.size():
		stage.enter(i)
		for part: float in [0.02, 0.5, 0.95]:
			stage.see(_film.scenes[i].length * part)
			await get_tree().process_frame
			if not is_inside_tree() or _is_leaving:
				return
	_is_running = true
	_show_moment()


## Per le foto: porta il filmato a un secondo, facendolo girare davvero nell'ultimo tratto, e lo ferma lì.
func show_at(second: float, run_up: float) -> void:
	_index = -1
	time = maxf(_film.scenes[_film.scene_at(second)].starts, second - run_up)
	stop_at = second
	stage.process_mode = Node.PROCESS_MODE_INHERIT
	_is_running = true
	add_to_group(PhotoMode.BUSY_GROUP)
	while _is_running:
		await get_tree().process_frame
	await get_tree().process_frame


# ---------------------------------------------------------------- lo schermo
func _build_screen() -> void:
	_glass.shader = load("res://shaders/film/glass.gdshader")
	_glass.set_shader_parameter(&"darkness", 1.0)
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.stretch_mode = TextureRect.STRETCH_SCALE
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.texture = stage.get_texture()
	_screen.material = _glass
	add_child(_screen)
	for edge: Control.LayoutPreset in [Control.PRESET_TOP_WIDE, Control.PRESET_BOTTOM_WIDE] as Array[Control.LayoutPreset]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.set_anchors_preset(edge)
		add_child(bar)
		_bars.append(bar)


func _build_words() -> void:
	var is_worded: bool = _film.scenes.any(func(scene: FilmScene) -> bool: return scene.title != null and scene.is_title_big)
	_letters_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letters_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_letters_picture.hide()
	add_child(_letters_picture)
	if is_worded:
		for scene: FilmScene in _film.scenes:
			if scene.title != null and scene.is_title_big:
				_letters = FilmLetters.new(scene.title.key)
		add_child(_letters)
		_letters_picture.texture = _letters.get_texture()
	_head.set_anchors_preset(Control.PRESET_FULL_RECT)
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_head)
	_foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_foot.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_foot.alignment = BoxContainer.ALIGNMENT_END
	_foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_foot.add_theme_constant_override(&"separation", 4)
	add_child(_foot)
	for pair: Array in [[_head, _title], [_head, _subtitle], [_foot, _name], [_foot, _text]]:
		var label: Label = pair[1]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		(pair[0] as Container).add_child(label)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Le parole prendono posto tutte insieme: scrivendo, una riga non salta mai a capo.
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING


func _build_hint() -> void:
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint.offset_right = -44.0
	_hint.offset_bottom = -20.0
	_hint.add_theme_constant_override(&"separation", 14)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	ArtInterface.inked(_hint_text, Color(WorkshopCraft.CHALK, 0.85))
	_progress.custom_minimum_size = Vector2(CUBES * 13.0, 11.0)
	_progress.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress.draw.connect(_draw_progress)
	for node: Control in [InputGlyph.new(&"ui_accept", 38.0), _hint_text, _progress] as Array[Control]:
		_hint.add_child(node)
	_hint.modulate.a = 0.0


## I cubetti che si riempiono mentre si tiene premuto.
func _draw_progress() -> void:
	var done: int = ceili(clampf(_held / HOLD, 0.0, 1.0) * CUBES) if _held > HOLD_SHOWN else 0
	for i: int in CUBES:
		_progress.draw_rect(Rect2(i * 13.0, 0.0, 10.0, 11.0), Color("f0c878") if i < done else Color(1.0, 1.0, 1.0, 0.2))


## Il mondo si disegna alla misura vera della finestra, con la qualità scelta nelle impostazioni.
func _fit() -> void:
	var window: Window = get_window()
	var zoom: Vector2 = get_viewport().get_screen_transform().get_scale()
	stage.size = Vector2i((size * zoom).max(Vector2(64.0, 36.0)))
	stage.msaa_3d = window.msaa_3d
	stage.scaling_3d_mode = window.scaling_3d_mode
	stage.scaling_3d_scale = window.scaling_3d_scale
	_balance()
	if _letters != null:
		var word: Vector2 = Vector2(minf(1240.0, size.x * 0.72), 0.0)
		word.y = word.x / _letters.aspect()
		_letters.size = Vector2i(word * zoom)
		_letters_picture.size = word
		_letters_picture.position = Vector2((size.x - word.x) * 0.5, size.y * 0.30 - word.y * 0.5)


## La riga più corta che non aggiunge righe: due righe pari invece di una lunga e una parola sola sotto.
func _balance() -> void:
	var font: Font = _text.get_theme_font(&"font")
	var tall: int = _text.get_theme_font_size(&"font_size")
	var most: float = minf(TEXT_WIDTH, size.x - 160.0)
	var least: float = most * 0.35
	var wanted: float = font.get_multiline_string_size(_text.text, HORIZONTAL_ALIGNMENT_CENTER, most, tall).y
	var best: float = most
	while most - least > 8.0:
		var middle: float = (most + least) * 0.5
		if font.get_multiline_string_size(_text.text, HORIZONTAL_ALIGNMENT_CENTER, middle, tall).y > wanted:
			least = middle
		else:
			most = middle
			best = middle
	# Qualche pixel in più: l'etichetta arrotonda per conto suo.
	_text.custom_minimum_size.x = ceilf(best) + 12.0


# ---------------------------------------------------------------- il tempo
func _process(delta: float) -> void:
	_run_hold(delta)
	if not _is_running or _is_leaving:
		return
	if _jump_to >= 0.0:
		_blink = minf(1.0, _blink + delta / BLINK)
		if _blink >= 1.0:
			time = _jump_to
			_jump_to = -1.0
	else:
		_blink = maxf(0.0, _blink - delta / BLINK)
	time += minf(delta, 0.1)
	if stop_at >= 0.0 and time >= stop_at:
		time = stop_at
		_is_running = false
		stage.process_mode = Node.PROCESS_MODE_DISABLED
		remove_from_group(PhotoMode.BUSY_GROUP)
	elif stop_at < 0.0 and is_in_group(PhotoMode.BUSY_GROUP):
		remove_from_group(PhotoMode.BUSY_GROUP)
	if _film.scene_at(time) < 0:
		skip()
		return
	_show_moment()


func _show_moment() -> void:
	var index: int = _film.scene_at(time)
	var scene: FilmScene = _film.scenes[index]
	var here: float = time - scene.starts
	if index != _index:
		_index = index
		_is_told = false
		stage.enter(index)
		if not scene.music.is_empty():
			music_wanted.emit(scene.music)
		_write()
	stage.see(here)
	_glass.set_shader_parameter(&"darkness", maxf(scene.darkness(here), _blink))
	_glass.set_shader_parameter(&"flash", stage.flash * Settings.current.shake)
	_glass.set_shader_parameter(&"flash_tone", stage.flash_tone)
	_glass.set_shader_parameter(&"memory", 1.0 if scene.is_vision else 0.0)
	_glass.set_shader_parameter(&"foot", 1.0 if scene.text != null else 0.0)
	_glass.set_shader_parameter(&"head", scene.title_opacity(here) if scene.title != null else 0.0)
	var letters: int = scene.letters(here)
	if scene.text != null and letters >= _text.text.length():
		_is_told = true
	_text.visible_characters = -1 if _is_told else letters
	var fade: float = 1.0 - clampf(maxf(1.0 - here / FilmScene.FADE, 1.0 - (scene.length - here) / (FilmScene.FADE * 0.6)), 0.0, 1.0)
	_foot.modulate.a = fade * (1.0 - _blink)
	_show_title(scene, here)
	_show_bars()


## Le strisce nere arrivano all'inizio e se ne vanno solo con il filmato.
func _show_bars() -> void:
	var thick: float = _film.bar(time) * size.y
	_bars[0].offset_bottom = thick
	_bars[1].offset_top = -thick
	_foot.offset_bottom = -(Film.BAR * size.y + 26.0)


func _show_title(scene: FilmScene, here: float) -> void:
	var shown: float = scene.title_opacity(here) * (1.0 - _blink)
	var since: float = here - (scene.length - scene.title_time)
	var is_built: bool = scene.is_title_big and _letters != null
	_letters_picture.visible = is_built and shown > 0.0
	_title.visible = not is_built
	_head.visible = shown > 0.0
	_head.modulate.a = 1.0
	_title.modulate.a = shown
	_subtitle.modulate.a = shown * smoothstep(SUBTITLE_DELAY, SUBTITLE_DELAY + 0.8, since - (FilmLetters.SPREAD if is_built else 0.0))
	if is_built:
		_letters.see(since)
		_letters_picture.modulate.a = clampf((scene.length - here) / FilmScene.FADE, 0.0, 1.0)
	_head.offset_top = _letters_picture.position.y + _letters_picture.size.y * (0.5 + _letters.foot()) if is_built else size.y * 0.125


func _write() -> void:
	if _index < 0:
		return
	var scene: FilmScene = _film.scenes[_index]
	_name.visible = scene.speaker != null
	_name.text = scene.speaker.text() if scene.speaker != null else ""
	_text.text = scene.text.text() if scene.text != null else ""
	_balance()
	_title.text = scene.title.text() if scene.title != null else ""
	_subtitle.text = scene.subtitle.text() if scene.subtitle != null else ""
	_subtitle.visible = scene.subtitle != null


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_write()


# ---------------------------------------------------------------- le mani
## Qualunque tasto, clic o tocco. Passa di qui prima di tutti: sotto un filmato non deve arrivare niente.
func _input(event: InputEvent) -> void:
	var is_press: bool = (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch) and not event.is_echo()
	if not is_press or _is_leaving:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed():
		if _held < 0.0:
			_held = 0.0
			_hint_left = HINT_TIME
	elif _held >= 0.0:
		_held = -1.0
		_progress.queue_redraw()
		_go_on()


## Chi chiude una finestra con Esc qui vuole solo andare avanti: per uscire si tiene premuto.
func _unhandled_input(_event: InputEvent) -> void:
	pass


func _run_hold(delta: float) -> void:
	if _held >= 0.0:
		_held += delta
		_hint_left = HINT_TIME
		_progress.queue_redraw()
		if _held >= HOLD:
			skip()
			return
	_hint_left = maxf(0.0, _hint_left - delta)
	_hint.modulate.a = move_toward(_hint.modulate.a, 1.0 if _hint_left > 0.0 else 0.0, delta * 5.0)


## Una pressione breve: prima la frase intera, poi la scena dopo.
func _go_on() -> void:
	if not _is_running or _jump_to >= 0.0:
		return
	var scene: FilmScene = _film.scenes[_index]
	if scene.text != null and not _is_told:
		_is_told = true
		_show_moment()
		return
	# Il titolo del gioco non si perde per la fretta: prima si arriva lì.
	var title_starts: float = scene.starts + scene.length - scene.title_time
	_jump_to = title_starts if scene.title != null and scene.is_title_big and time < title_starts - BLINK else scene.starts + scene.length + 0.01


## Chiude il filmato, che sia finito o no.
func skip() -> void:
	if _is_leaving:
		return
	leave()
	finished.emit()


func _on_leave() -> void:
	_is_running = false
	remove_from_group(PhotoMode.BUSY_GROUP)
	stage.give_back_materials()
	if is_inside_tree():
		get_viewport().disable_3d = false
