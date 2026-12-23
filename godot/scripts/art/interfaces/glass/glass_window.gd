class_name GlassWindow
extends Button
## Una finestra di vetro piombato. Può contenere testo, un oggetto o una mossa; con il focus il piombo diventa d'oro.

var _glass := ColorRect.new()
var _material := ShaderMaterial.new()


func _init(tone: Color, arch: float, clickable: bool = false, seed_value: float = 1.0) -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL if clickable else Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP if clickable else Control.MOUSE_FILTER_IGNORE
	for style: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_material.shader = load("res://shaders/ui/glass_window.gdshader")
	_glass.material = _material
	_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.show_behind_parent = true
	_glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_glass)
	setting(&"arch", arch)
	setting(&"pane", seed_value)
	stain(tone)
	resized.connect(_measure)
	# Se la misura è data prima di entrare nella scena, «resized» non scatta.
	tree_entered.connect(_measure)
	focus_entered.connect(func() -> void: setting(&"focus", 1.0))
	focus_exited.connect(func() -> void: setting(&"focus", 0.0))
	mouse_entered.connect(func() -> void: setting(&"lit", 1.5))
	mouse_exited.connect(func() -> void: setting(&"lit", 1.0))


func _measure() -> void:
	setting(&"measure", size)


func setting(key: StringName, value: Variant) -> void:
	_material.set_shader_parameter(key, value)


## Il colore della cornice. Il campo prende la stessa tinta, molto più scura.
func stain(tone: Color, field: Color = Color(-1.0, 0.0, 0.0)) -> void:
	setting(&"tone", Vector3(tone.r, tone.g, tone.b))
	var dark: Color = field if field.r >= 0.0 else Color("0b0d1e").lerp(tone, 0.10)
	setting(&"field", Vector3(dark.r, dark.g, dark.b))


## Toglie quello che c'è dentro, non il vetro.
func clear() -> void:
	for child: Node in get_children():
		if child != _glass:
			child.free()
