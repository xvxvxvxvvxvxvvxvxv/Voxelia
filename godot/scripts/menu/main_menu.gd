class_name MainMenu
extends Node
## Il menu principale: il banco in 3D e, davanti, il foglio che racconta la gemma scelta.

const PAGE := Rect2(96.0, 530.0, 640.0, 360.0)

var crown := CrownChoice.new()
var bench := MenuBench.new()
var root := Control.new()
var enter_button := Button.new()
## Il foglio aperto sopra il menu (impostazioni, comandi…), se ce n'è uno.
var page: MenuPage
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
var _dragged: float = 0.0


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
	crown.changed.connect(_refresh)
	bench.show_gem(crown.selected, crown.angle, true)
	_refresh()
	enter_button.grab_focus()
	if first_page != null:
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
	for entry: Array in [["Impostazioni", SettingsPage], ["Comandi", ControlsPage]]:
		var button := Button.new()
		button.theme_type_variation = &"Quiet"
		button.text = entry[0]
		button.pressed.connect(func() -> void: open_page((entry[1] as GDScript).new() as MenuPage))
		button.ready.connect(func() -> void:
			button.focus_neighbor_top = button.get_path_to(enter_button)
			if enter_button.focus_neighbor_bottom.is_empty():
				enter_button.focus_neighbor_bottom = enter_button.get_path_to(button))
		row.add_child(button)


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
func open_page(sheet: MenuPage) -> void:
	var opener: Control = get_viewport().gui_get_focus_owner()
	page = sheet
	_front.hide()
	bench.title.hide()
	root.add_child(sheet)
	sheet.closed.connect(func() -> void:
		page = null
		sheet.queue_free()
		_front.show()
		bench.title.show()
		if opener != null:
			opener.grab_focus())


func enter() -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if page == null:
		_turn_with(event)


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
	_dragged += motion.relative.x * 0.008
	if absf(_dragged) > TAU / 12.0:
		crown.turn(-1 if _dragged > 0.0 else 1)
		_dragged -= signf(_dragged) * TAU / 6.0


func _process(_delta: float) -> void:
	_thread.queue_redraw()


## Il filo rosso dal foglio alla gemma, come quelli dello zaino.
func _draw_thread() -> void:
	var ratio: Vector2 = get_viewport().get_visible_rect().size / root.size
	WorkshopThread.draw(_thread, _page.get_global_rect().position + Vector2(PAGE.size.x - 26.0, 30.0), bench.gem_on_screen() / ratio)
