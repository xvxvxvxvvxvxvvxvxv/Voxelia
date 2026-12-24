class_name FilmMotes
extends MultiMeshInstance3D
## Quello che c'è nell'aria: polvere nella luce, braci, pioggia, neve, l'ombra di Malakar. Si muove nello shader.

const KINDS: Dictionary[String, Dictionary] = {
	"dust": {"count": 260, "box": Vector3(16.0, 7.0, 14.0), "flow": Vector3(0.08, -0.05, 0.05), "sway": 0.35, "shape": Vector3.ONE * 0.022, "a": "ffe9c0", "b": "ffd99a", "force": 0.95},
	"pollen": {"count": 240, "box": Vector3(30.0, 6.0, 26.0), "flow": Vector3(0.35, 0.03, 0.15), "sway": 0.6, "shape": Vector3.ONE * 0.035, "a": "fff3d0", "b": "ffb7c8", "force": 0.9},
	"embers": {"count": 420, "box": Vector3(34.0, 9.0, 16.0), "flow": Vector3(-1.4, 1.5, 0.2), "sway": 0.5, "shape": Vector3.ONE * 0.05, "a": "ff7a1e", "b": "ffc24a", "force": 2.2},
	"flames": {"count": 260, "box": Vector3(4.0, 5.4, 3.0), "flow": Vector3(-0.3, 4.2, 0.0), "sway": 0.25, "shape": Vector3.ONE * 0.34, "a": "ff5a14", "b": "ffbe3c", "force": 1.9},
	"shadow": {"count": 200, "box": Vector3(3.4, 3.6, 3.4), "flow": Vector3(0.0, 0.55, 0.0), "sway": 0.28, "shape": Vector3.ONE * 0.055, "a": "8a3cff", "b": "c78aff", "force": 1.5},
	"rain": {"count": 1500, "box": Vector3(24.0, 13.0, 20.0), "flow": Vector3(-1.2, -17.0, 0.6), "sway": 0.0, "shape": Vector3(0.016, 0.62, 0.016), "a": "8ea6d8", "b": "b7c8f0", "force": 0.55, "spin": 0.0},
	"snow": {"count": 700, "box": Vector3(34.0, 13.0, 30.0), "flow": Vector3(-0.9, -1.1, 0.3), "sway": 0.5, "shape": Vector3.ONE * 0.05, "a": "ffffff", "b": "cfe0ff", "force": 0.9},
	"sand": {"count": 420, "box": Vector3(34.0, 2.2, 28.0), "flow": Vector3(3.4, 0.0, 0.5), "sway": 0.3, "shape": Vector3(0.05, 0.03, 0.03), "a": "e6c68c", "b": "c9a262", "force": 0.55},
	"fireflies": {"count": 46, "box": Vector3(24.0, 3.4, 18.0), "flow": Vector3(0.1, 0.06, 0.0), "sway": 1.1, "shape": Vector3.ONE * 0.06, "a": "d8ff7a", "b": "a8ff5a", "force": 2.0},
	"holy": {"count": 160, "box": Vector3(2.6, 3.4, 2.6), "flow": Vector3(0.0, 0.5, 0.0), "sway": 0.2, "shape": Vector3.ONE * 0.04, "a": "ffd97a", "b": "fff0c0", "force": 1.7},
}

var _paint := ShaderMaterial.new()


func _init(kind: String, seed_value: int = 1) -> void:
	var look: Dictionary = KINDS[kind]
	name = kind
	var box: Vector3 = look["box"]
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE
	_paint.shader = load("res://shaders/film/motes.gdshader")
	cube.material = _paint
	multimesh.mesh = cube
	multimesh.instance_count = look["count"]
	var dice := SeededRandom.new(seed_value)
	for i: int in multimesh.instance_count:
		multimesh.set_instance_transform(i, Transform3D.IDENTITY)
		multimesh.set_instance_custom_data(i, Color(dice.next(), dice.next(), dice.next(), dice.next()))
	_paint.set_shader_parameter(&"box", box)
	_paint.set_shader_parameter(&"flow", look["flow"])
	_paint.set_shader_parameter(&"sway", look["sway"])
	_paint.set_shader_parameter(&"shape", look["shape"])
	_paint.set_shader_parameter(&"tone_a", Color(look["a"] as String))
	_paint.set_shader_parameter(&"tone_b", Color(look["b"] as String))
	_paint.set_shader_parameter(&"force", look["force"])
	_paint.set_shader_parameter(&"spin", look.get("spin", 1.0))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(box * -0.6, box * 1.2)


func see(clock: float, amount: float = 1.0) -> void:
	visible = amount > 0.0
	_paint.set_shader_parameter(&"clock", clock)
	_paint.set_shader_parameter(&"amount", amount)
