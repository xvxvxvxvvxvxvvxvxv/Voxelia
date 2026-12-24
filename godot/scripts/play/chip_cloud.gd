class_name ChipCloud
extends MultiMeshInstance3D
## Cubetti che saltano via: trucioli dai colpi, zolle dai passi, scintille dalla magia. Uno solo per tutta la scena, a numero chiuso.

const MOST: int = 420
const GRAVITY: float = 11.0


class Chip extends RefCounted:
	var at: Vector3
	var velocity: Vector3
	var turn: Vector3
	var spin: Vector3
	var size: float
	var left: float
	var total: float
	var weight: float


var _chips: Array[Chip] = []
var _next: int = 0
var _dice := RandomNumberGenerator.new()


func _init() -> void:
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * VoxelModel.VOXEL
	var paint := ShaderMaterial.new()
	paint.shader = load("res://shaders/play/chip.gdshader")
	cube.material = paint
	multimesh.mesh = cube
	multimesh.instance_count = MOST
	for i: int in MOST:
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
	_chips.resize(MOST)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# I cubetti si spostano senza dirlo al motore: senza un riquadro largo sparirebbero ai bordi.
	custom_aabb = AABB(Vector3(-500.0, -50.0, -500.0), Vector3(1000.0, 100.0, 1000.0))


## [param toward] dà la direzione e la forza, [param spread] quanto si aprono. Un colore con l'alfa sopra 1 brilla.
func burst(at: Vector3, count: int, color: Color, toward: Vector3, spread: float, size: float = 1.0, weight: float = 1.0, seconds: float = 0.6) -> void:
	for i: int in count:
		var chip := Chip.new()
		chip.at = at + Vector3(_dice.randf() - 0.5, _dice.randf() - 0.5, _dice.randf() - 0.5) * 0.16
		chip.velocity = toward * _dice.randf_range(0.5, 1.15) + Vector3(_dice.randfn(), _dice.randf() * 1.3, _dice.randfn()) * spread
		chip.turn = Vector3(_dice.randf(), _dice.randf(), _dice.randf()) * TAU
		chip.spin = Vector3(_dice.randfn(), _dice.randfn(), _dice.randfn()) * 9.0
		chip.size = size * _dice.randf_range(0.6, 1.35)
		chip.total = seconds * _dice.randf_range(0.7, 1.3)
		chip.left = chip.total
		chip.weight = weight
		_chips[_next] = chip
		multimesh.set_instance_color(_next, color.lightened(_dice.randf() * 0.18) if color.a <= 1.0 else color)
		_next = (_next + 1) % MOST


func _process(delta: float) -> void:
	for i: int in MOST:
		var chip: Chip = _chips[i]
		if chip == null:
			continue
		chip.left -= delta
		if chip.left <= 0.0:
			_chips[i] = null
			multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		chip.velocity.y -= GRAVITY * chip.weight * delta
		chip.at += chip.velocity * delta
		if chip.at.y < 0.04 and chip.velocity.y < 0.0:
			# Un truciolo rimbalza una volta e poi striscia.
			chip.at.y = 0.04
			chip.velocity = Vector3(chip.velocity.x * 0.45, -chip.velocity.y * 0.3, chip.velocity.z * 0.45)
			chip.spin *= 0.4
		chip.turn += chip.spin * delta
		var shown: float = chip.size * minf(1.0, chip.left / chip.total * 3.0)
		multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(chip.turn).scaled(Vector3.ONE * shown), chip.at))
