class_name GroundRing
extends MeshInstance3D
## Un segno dipinto per terra: il cerchio rosso del colpo che arriva, il gesso attorno al bersaglio scelto, la corsia di una carica.
## Il colore si riempie dal centro: quando tocca il bordo il colpo cade.

const RED := Color("d6301f")
const CHALK := Color("f3eee2")

## Quanto è pieno, da 0 a 1.
var fill: float = 0.0:
	set(value):
		fill = value
		_paint.set_shader_parameter(&"fill", value)
var _paint := ShaderMaterial.new()


## Un cerchio di [param radius] metri; con [param lane] sopra zero, una corsia lunga così, davanti (+Z).
func _init(radius: float, color: Color, lane: float = 0.0, is_dashed: bool = false) -> void:
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(radius * 2.0 + 0.4, (lane if lane > 0.0 else radius * 2.0) + 0.4)
	mesh = sheet
	_paint.shader = load("res://shaders/play/ground_ring.gdshader")
	_paint.set_shader_parameter(&"radius", radius)
	_paint.set_shader_parameter(&"lane", lane)
	_paint.set_shader_parameter(&"paint", color)
	_paint.set_shader_parameter(&"dashes", 10.0 if is_dashed else 0.0)
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sorting_offset = 1.0


func fade(amount: float) -> void:
	_paint.set_shader_parameter(&"strength", amount)
