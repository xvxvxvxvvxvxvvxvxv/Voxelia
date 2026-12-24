class_name BladeTrail
extends MeshInstance3D
## La scia di un colpo: una pennellata di gesso che segue la lama. Tra un fotogramma e l'altro si piega attorno a chi colpisce,
## così un fendente resta un arco anche quando il gesto dura cinque fotogrammi.

const LIFE: float = 0.17
const FOLDS: int = 5


class Sample extends RefCounted:
	var low: Vector3
	var high: Vector3
	var age: float = 0.0
	var is_start: bool = false


var tone := Color("f8f3e6")
var _samples: Array[Sample] = []
var _drawing := ImmediateMesh.new()
var _paint := ShaderMaterial.new()
var _is_open: bool = false


func _init() -> void:
	mesh = _drawing
	_paint.shader = load("res://shaders/play/trail.gdshader")
	material_override = _paint
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-500.0, -50.0, -500.0), Vector3(1000.0, 100.0, 1000.0))


func begin(color: Color) -> void:
	tone = color
	_is_open = false


## Un punto della lama, manico e punta, attorno a [param center].
func add(low: Vector3, high: Vector3, center: Vector3) -> void:
	var last: Sample = _samples.back() if _is_open and not _samples.is_empty() else null
	if last != null:
		for i: int in range(1, FOLDS):
			_push(_around(last.low, low, center, i / float(FOLDS)), _around(last.high, high, center, i / float(FOLDS)), false)
	_push(low, high, last == null)
	_is_open = true


func end() -> void:
	_is_open = false


func _push(low: Vector3, high: Vector3, is_start: bool) -> void:
	var sample := Sample.new()
	sample.low = low
	sample.high = high
	sample.is_start = is_start
	_samples.append(sample)


## A metà strada girando attorno al centro, non tagliando dritto.
static func _around(from: Vector3, to: Vector3, center: Vector3, amount: float) -> Vector3:
	var a := Vector2(from.x - center.x, from.z - center.z)
	var b := Vector2(to.x - center.x, to.z - center.z)
	var turned: float = lerp_angle(a.angle(), b.angle(), amount)
	var out: Vector2 = Vector2.from_angle(turned) * lerpf(a.length(), b.length(), amount)
	return Vector3(center.x + out.x, lerpf(from.y, to.y, amount), center.z + out.y)


func _process(delta: float) -> void:
	for sample: Sample in _samples:
		sample.age += delta
	while not _samples.is_empty() and _samples[0].age > LIFE:
		_samples.remove_at(0)
	_drawing.clear_surfaces()
	# Ogni colpo comincia con un punto da solo: se ci sono solo quelli non c'è niente da disegnare.
	if _samples.slice(1).all(func(one: Sample) -> bool: return one.is_start):
		return
	_drawing.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(1, _samples.size()):
		var now: Sample = _samples[i]
		var before: Sample = _samples[i - 1]
		if now.is_start:
			continue
		var fresh := Vector2(1.0 - before.age / LIFE, 1.0 - now.age / LIFE)
		for corner: Array in [[before.low, 0.0, fresh.x], [before.high, 1.0, fresh.x], [now.high, 1.0, fresh.y], [before.low, 0.0, fresh.x], [now.high, 1.0, fresh.y], [now.low, 0.0, fresh.y]]:
			_drawing.surface_set_color(Color(tone, corner[2] as float))
			_drawing.surface_set_uv(Vector2(corner[1] as float, corner[2] as float))
			_drawing.surface_add_vertex(corner[0] as Vector3)
	_drawing.surface_end()
