class_name KraftSheet
extends Control
## Un foglio di cartoncino con la sua ombra. Con [member hole] diventa un cartellino da legare.

const KRAFT := Color("cfa873")

var tone: Color = KRAFT
var hole: bool = false
var _sheet := ColorRect.new()


func _init(color: Color = KRAFT, with_hole: bool = false) -> void:
	tone = color
	hole = with_hole
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.color = tone
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.show_behind_parent = true
	_sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	var paper := ShaderMaterial.new()
	paper.shader = load("res://shaders/ui/kraft.gdshader")
	_sheet.material = paper
	var shade := Panel.new()
	var soft := StyleBoxFlat.new()
	soft.bg_color = Color(0.08, 0.04, 0.02, 0.35)
	soft.set_corner_radius_all(4)
	soft.shadow_color = Color(0.08, 0.04, 0.02, 0.4)
	soft.shadow_size = 14
	soft.shadow_offset = Vector2(3.0, 7.0)
	shade.add_theme_stylebox_override(&"panel", soft)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.offset_left = 4.0
	shade.offset_top = 4.0
	shade.offset_right = -4.0
	shade.offset_bottom = -4.0
	shade.show_behind_parent = true
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	add_child(_sheet)
	# Anche appena arrivato: chi prende la misura prima di entrare nella scena non avvisa.
	for moment: Signal in [resized, ready]:
		moment.connect(func() -> void: paper.set_shader_parameter(&"sheet", size))


func _draw() -> void:
	if hole:
		var at := Vector2(20.0, size.y * 0.5)
		draw_circle(at, 10.0, Color("8a5f36"), true, -1.0, true)
		draw_circle(at, 6.0, Color("2a1b12"), true, -1.0, true)
