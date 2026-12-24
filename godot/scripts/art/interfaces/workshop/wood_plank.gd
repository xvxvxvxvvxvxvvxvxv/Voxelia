class_name WoodPlank
extends Control
## Un'asse di legno con la sua ombra: un'insegna, una targa. Con [param frame] è una cornice, e quello che sta in mezzo si vede.

var tone: Color
var _face := ColorRect.new()
var _grain := ShaderMaterial.new()


func _init(light: Color = WorkshopCraft.BIRCH_LIGHT, dark: Color = WorkshopCraft.BIRCH_DARK, frame: float = 0.0, variety: float = 0.0) -> void:
	tone = light
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grain.shader = load("res://shaders/ui/plank.gdshader")
	_grain.set_shader_parameter(&"dark_tone", dark)
	_grain.set_shader_parameter(&"hollow", frame)
	_grain.set_shader_parameter(&"seed", variety)
	if frame <= 0.0:
		add_child(_shade())
	_face.color = light
	_face.material = _grain
	_face.show_behind_parent = true
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_face)
	# Anche appena arrivata: chi prende la misura prima di entrare nella scena non avvisa.
	for moment: Signal in [resized, ready]:
		moment.connect(func() -> void: _grain.set_shader_parameter(&"sheet", size))


static func walnut(frame: float = 0.0) -> WoodPlank:
	return WoodPlank.new(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK, frame, 3.0)


## Quanto sono tondi gli angoli e quanto è largo lo smusso, in pixel.
func shape(corner: float, bevel: float) -> WoodPlank:
	_grain.set_shader_parameter(&"round_px", corner)
	_grain.set_shader_parameter(&"bevel", bevel)
	return self


static func _shade() -> Panel:
	var shade := Panel.new()
	var soft := StyleBoxFlat.new()
	soft.bg_color = Color(0.08, 0.04, 0.02, 0.4)
	soft.set_corner_radius_all(10)
	soft.shadow_color = Color(0.08, 0.04, 0.02, 0.45)
	soft.shadow_size = 16
	soft.shadow_offset = Vector2(3.0, 9.0)
	shade.add_theme_stylebox_override(&"panel", soft)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.show_behind_parent = true
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return shade
