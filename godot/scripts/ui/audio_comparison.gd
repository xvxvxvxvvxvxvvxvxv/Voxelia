class_name AudioComparison
extends Control
## Il banco d'ascolto: ogni brano e ogni suono, com'era e com'è adesso, con il giudizio dell'autore.
## Non tocca la preferenza del gioco: suona da sé tutti e due i lati, così si alternano senza perdere il punto.

const SWAP: float = 0.25
const COLUMNS: int = 4
const VERDICTS: Dictionary[AudioJudgements.Verdict, String] = {
	AudioJudgements.Verdict.BETTER: "audio.verdict.better", AudioJudgements.Verdict.WORSE: "audio.verdict.worse",
	AudioJudgements.Verdict.REDO: "audio.verdict.redo",
}

## Dove finiscono i giudizi. Le prove ne usano un altro.
var judgements_path: String = AudioJudgements.PATH
var judgements: AudioJudgements
## Che cosa si trova sul banco all'apertura.
var opening: StringName = &"menu"
var chosen: StringName = &""
var is_original: bool = false
var is_playing: bool = false
var _state: StringName = &""
var _deck: MusicDeck
## A che punto era rimasto ogni lato del brano scelto: [code]true[/code] è l'originale.
var _left_at: Dictionary[bool, float] = {}
var _voice: AudioStreamPlayer
var _entries: Dictionary[StringName, Button] = {}
var _marks: Dictionary[StringName, VerdictMark] = {}
var _title: Label
var _about: Label
var _now: Label
var _bar: ProgressBar
var _sides: Dictionary[bool, Button] = {}
var _states := HFlowContainer.new()
var _layers: Label
var _play: Button
var _verdicts: Dictionary[AudioJudgements.Verdict, Button] = {}
var _judged: Label
var _copy: Button
var _preference: Button


func _ready() -> void:
	judgements = AudioJudgements.new(judgements_path)
	theme = ThemeScaler.scaled(WorkshopInterface.craft_theme(), Settings.current.text_scale)
	Audio.stop_music(0.0)
	add_child(InputDevice.new())
	_build()
	Settings.current.changed.connect(func(_key: StringName) -> void: _show_preference())
	choose(opening)
	_entries[opening].grab_focus()


func _exit_tree() -> void:
	stop()


func is_track(id: StringName) -> bool:
	return id in Audio.catalog.tracks


## Mette sul banco un brano o un suono, senza farlo partire.
func choose(id: StringName) -> void:
	if id == chosen:
		return
	if not chosen.is_empty():
		stop()
	_left_at.clear()
	chosen = id
	if _original_of(id).is_empty():
		is_original = false
	if is_track(id):
		_state = Audio.catalog.tracks[id].states[0]
		_build_states()
	_refresh()


## Fa sentire quello che c'è sul banco. Un suono si ripete ogni volta con un'altra variante, un brano va avanti finché non si ferma.
func listen() -> void:
	if not is_track(chosen):
		stop()
		var evening: float = Audio.catalog.sounds[chosen].evening(is_original)
		if is_original:
			_voice = AudioStreamPlayer.new()
			_voice.stream = load(_original_of(chosen))
			_voice.volume_db = evening
			_voice.bus = AudioDirector.EFFECTS
			add_child(_voice)
			_voice.play()
		else:
			_voice = Audio.play(chosen, AudioDirector.EFFECTS, 0.0, evening)
		_voice.finished.connect(_on_sound_finished)
		is_playing = true
		_refresh()
		return
	if _deck != null:
		_left_at[_deck.is_original] = _deck.get_playback_position()
		_deck.leave(SWAP)
	_deck = MusicDeck.new(Audio.catalog.tracks[chosen], _state, is_original)
	add_child(_deck)
	_deck.start(SWAP, _left_at.get(is_original, 0.0) as float)
	is_playing = true
	_refresh()


func stop() -> void:
	is_playing = false
	if _deck != null:
		_left_at[_deck.is_original] = _deck.get_playback_position()
		if is_inside_tree() and not is_queued_for_deletion():
			_deck.leave(SWAP)
		_deck = null
	if is_instance_valid(_voice):
		if _voice.finished.is_connected(_on_sound_finished):
			_voice.finished.disconnect(_on_sound_finished)
		_voice.queue_free()
	_voice = null
	if _play != null:
		_refresh()


## Passa all'altro lato. Se sta suonando continua a suonare, dal punto in cui quel lato era rimasto.
func set_side(original: bool) -> void:
	if original == is_original or original and _original_of(chosen).is_empty():
		return
	is_original = original
	if is_playing or not is_track(chosen):
		listen()
	else:
		_refresh()


func set_state(state: StringName) -> void:
	_state = state
	if _deck != null and _deck.mix != null:
		_deck.mix.ask(state)
	_refresh()


func judge(verdict: AudioJudgements.Verdict) -> void:
	var error: Error = judgements.give(chosen, verdict)
	_refresh()
	if error != OK:
		push_error("giudizi non salvati: %s" % error_string(error))
		_judged.text = tr("audio.not_saved")


func copy_verdicts() -> void:
	DisplayServer.clipboard_set(judgements.as_text())
	_copy.text = "audio.copied"


func _original_of(id: StringName) -> String:
	return Audio.catalog.tracks[id].original if is_track(id) else Audio.catalog.sounds[id].original


func _on_sound_finished() -> void:
	is_playing = false
	_voice = null
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"tab_previous") or event.is_action_pressed(&"tab_next"):
		set_side(event.is_action_pressed(&"tab_previous"))
	elif event.is_action_pressed(&"ui_cancel"):
		stop()
	else:
		return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _deck == null:
		return
	var length: float = _deck.stream.get_length() if _deck.is_original else _deck.track.seconds
	var at: float = _deck.get_playback_position()
	_bar.value = at / length
	_now.text = tr("audio.time").format([_clock(at), _clock(length)])


static func _clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds / 60.0), int(seconds) % 60]


# ---------------------------------------------------------------- com'è fatta
func _build() -> void:
	var table := KraftSheet.new(Color("3f5a49"))
	table.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(table)
	var edge: MarginContainer = _margins(56, 40)
	edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(edge)
	var halves := HBoxContainer.new()
	halves.add_theme_constant_override(&"separation", 48)
	edge.add_child(halves)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.75
	left.add_theme_constant_override(&"separation", 12)
	halves.add_child(left)
	left.add_child(ArtInterface.label("audio.title", &"Title"))
	left.add_child(_wrapped(ArtInterface.label("audio.subtitle")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	for part: Array in [[&"scroll", Color("2b3f33")], [&"grabber", WorkshopCraft.BIRCH_DARK], [&"grabber_highlight", WorkshopCraft.BIRCH_LIGHT], [&"grabber_pressed", WorkshopCraft.BIRCH_LIGHT]]:
		scroll.get_v_scroll_bar().add_theme_stylebox_override(part[0] as StringName, _rounded(part[1] as Color, 5))
	left.add_child(scroll)
	# Il margine lascia posto alla matita del focus, che esce dal bottone.
	var inner: MarginContainer = _margins(10, 10)
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inner)
	var list := VBoxContainer.new()
	list.add_theme_constant_override(&"separation", 14)
	inner.add_child(list)
	_build_group(list, "audio.tracks", Audio.catalog.tracks.keys(), "audio.track.", 3)
	_build_group(list, "audio.sounds", Audio.catalog.sounds.keys(), "audio.sound.", COLUMNS)
	left.add_child(_build_foot())
	halves.add_child(_build_card())


func _build_group(into: Control, heading: String, ids: Array, prefix: String, columns: int) -> void:
	into.add_child(ArtInterface.inked(ArtInterface.label(heading, &"Heading"), WorkshopCraft.CHALK))
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override(&"h_separation", 14)
	grid.add_theme_constant_override(&"v_separation", 14)
	into.add_child(grid)
	for id: StringName in ids:
		var entry := Button.new()
		entry.text = prefix + id
		entry.custom_minimum_size = Vector2(0.0, 76.0)
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry.theme_type_variation = &"Quiet"
		entry.pressed.connect(_on_entry.bind(id))
		grid.add_child(entry)
		var mark := VerdictMark.new()
		mark.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		mark.position += Vector2(-14.0, -4.0)
		entry.add_child(mark)
		_entries[id] = entry
		_marks[id] = mark


func _on_entry(id: StringName) -> void:
	# Un brano che suona già si ferma: lo stesso bottone apre e chiude.
	if id == chosen and is_track(id) and is_playing:
		stop()
		return
	choose(id)
	listen()


func _build_foot() -> Control:
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 18)
	_judged = ArtInterface.label("", &"Number")
	_judged.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(_judged)
	_preference = _button("", &"Quiet", _swap_preference)
	foot.add_child(_preference)
	_copy = _button("audio.copy", &"", copy_verdicts)
	foot.add_child(_copy)
	_show_preference()
	return foot


func _build_card() -> Control:
	var card := MarginContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_child(KraftSheet.new())
	var inside: MarginContainer = _margins(38, 30)
	card.add_child(inside)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	inside.add_child(column)
	_title = _wrapped(ArtInterface.label("", &"Big"))
	column.add_child(_title)
	_about = _wrapped(ArtInterface.label("", &"Ink"))
	column.add_child(_about)
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override(&"separation", 12)
	column.add_child(sides)
	for original: bool in [true, false]:
		var glyph := InputGlyph.new(&"tab_previous" if original else &"tab_next", 34.0)
		glyph.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var side: Button = _button("audio.side.original" if original else "audio.side.new", &"Tab", set_side.bind(original))
		side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_sides[original] = side
		sides.add_child(glyph if original else side as Control)
		sides.add_child(side if original else glyph as Control)
	_bar = ProgressBar.new()
	_bar.max_value = 1.0
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0.0, 12.0)
	for part: Array in [[&"background", Color("8a6238")], [&"fill", WorkshopCraft.RED]]:
		_bar.add_theme_stylebox_override(part[0] as StringName, _rounded(part[1] as Color, 6))
	column.add_child(_bar)
	_now = _wrapped(ArtInterface.label("", &"Ink"))
	column.add_child(_now)
	_play = _button("audio.play", &"Primary", func() -> void:
		if is_playing and is_track(chosen):
			stop()
		else:
			listen())
	column.add_child(_play)
	_layers = ArtInterface.label("audio.layers", &"InkStrong")
	column.add_child(_layers)
	_states.add_theme_constant_override(&"h_separation", 12)
	_states.add_theme_constant_override(&"v_separation", 12)
	column.add_child(_states)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(gap)
	column.add_child(_wrapped(ArtInterface.label("audio.your_verdict", &"Heading")))
	for verdict: AudioJudgements.Verdict in VERDICTS:
		var button: Button = _button(VERDICTS[verdict], &"Tab", judge.bind(verdict))
		button.custom_minimum_size.y = 62.0
		var mark := VerdictMark.new(32.0)
		mark.verdict = verdict
		mark.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
		mark.position += Vector2(18.0, -4.0)
		button.add_child(mark)
		_verdicts[verdict] = button
		column.add_child(button)
	return card


func _build_states() -> void:
	ArtInterface.empty(_states)
	for state: StringName in Audio.catalog.tracks[chosen].states:
		_states.add_child(_button("audio.state." + state, &"Tab", set_state.bind(state)))


func _refresh() -> void:
	var track: bool = is_track(chosen)
	for id: StringName in _entries:
		_entries[id].theme_type_variation = &"" if id == chosen else &"Quiet"
		_marks[id].verdict = judgements.of(id)
	_title.text = ("audio.track." if track else "audio.sound.") + chosen
	_about.text = "audio.about." + chosen
	for original: bool in _sides:
		_sides[original].theme_type_variation = &"TabOn" if original == is_original else &"Tab"
	_sides[true].disabled = _original_of(chosen).is_empty()
	_play.text = "audio.stop" if is_playing and track else "audio.play"
	_bar.visible = track
	if _deck == null:
		_bar.value = 0.0
		_now.text = _sound_line() if not track else "audio.stopped"
	# L'originale non ha strati: restano in vista, spenti, così la scheda non salta quando si passa da un lato all'altro.
	_layers.visible = track and Audio.catalog.tracks[chosen].states.size() > 1
	_states.visible = _layers.visible
	if track:
		for index: int in _states.get_child_count():
			var button := _states.get_child(index) as Button
			button.disabled = is_original
			button.theme_type_variation = &"TabOn" if Audio.catalog.tracks[chosen].states[index] == _state else &"Tab"
	for verdict: AudioJudgements.Verdict in _verdicts:
		_verdicts[verdict].theme_type_variation = &"TabOn" if judgements.of(chosen) == verdict else &"Tab"
	_judged.text = tr("audio.judged").format([judgements.count(), _entries.size()])
	_copy.text = "audio.copy"


func _sound_line() -> String:
	var sound: AudioCatalog.Sound = Audio.catalog.sounds[chosen]
	if sound.original.is_empty():
		return tr("audio.silent_before")
	if is_original or not is_instance_valid(_voice):
		return "audio.side.original" if is_original else "audio.side.new"
	return tr("audio.variant").format([sound.files.find(_voice.stream.resource_path) + 1, sound.files.size()])


func _swap_preference() -> void:
	var was_new: bool = Settings.current.music_style == PlayerSettings.MusicStyle.NEW
	Settings.current.music_style = PlayerSettings.MusicStyle.ORIGINAL if was_new else PlayerSettings.MusicStyle.NEW
	Settings.save()


func _show_preference() -> void:
	var is_new: bool = Settings.current.music_style == PlayerSettings.MusicStyle.NEW
	_preference.text = tr("audio.setting.music").format([tr("audio.setting.new" if is_new else "audio.setting.original")])


static func _button(text: String, variant: StringName, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = variant
	button.pressed.connect(action)
	return button


static func _rounded(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(radius)
	return style


static func _wrapped(node: Label) -> Label:
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node


static func _margins(side: int, top: int) -> MarginContainer:
	var node := MarginContainer.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for margin: StringName in [&"margin_left", &"margin_right"]:
		node.add_theme_constant_override(margin, side)
	for margin: StringName in [&"margin_top", &"margin_bottom"]:
		node.add_theme_constant_override(margin, top)
	return node
