class_name FilmTail
extends MultiMeshInstance3D
## La scia di una scheggia: cubetti che restano indietro sulla strada appena fatta e si spengono. Dipende solo dal momento, non da quello
## che si è visto prima.

const COUNT: int = 46

var step: float = 0.022
var side: float = 1.0
var _dice: PackedVector3Array = []


func _init(color: Color, cube_side: float = 1.0) -> void:
	side = cube_side
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * VoxelModel.VOXEL
	var paint := ShaderMaterial.new()
	paint.shader = load("res://shaders/play/chip.gdshader")
	cube.material = paint
	multimesh.mesh = cube
	multimesh.instance_count = COUNT
	var luck := SeededRandom.new(int(color.to_rgba32()))
	for i: int in COUNT:
		_dice.append(Vector3(luck.next() - 0.5, luck.next() - 0.5, luck.next() - 0.5))
		var glow: Color = color.lerp(Color.WHITE, 0.5 * (1.0 - i / float(COUNT)))
		glow.a = 2.2
		multimesh.set_instance_color(i, glow)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)


## [param path] dice dov'è la scheggia a ogni istante; prima di [param starts] non c'era.
func follow(path: Callable, time: float, starts: float, ends: float) -> void:
	for i: int in COUNT:
		var age: float = i * step * (1.0 + _dice[i].x * 0.4)
		var then: float = time - age
		var is_seen: bool = then > starts and then < ends
		var left: float = 1.0 - age / (COUNT * step)
		var size: float = side * left * (1.1 + _dice[i].y) if is_seen else 0.0
		var at: Vector3 = (path.call(then) as Vector3) + _dice[i] * side * (0.10 + 0.5 * (1.0 - left)) if is_seen else Vector3.ZERO
		multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(_dice[i] * TAU).scaled(Vector3.ONE * size), at))
