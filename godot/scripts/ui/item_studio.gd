class_name ItemStudio
extends Node
## Fotografa gli oggetti in 3D per metterli nelle interfacce: una foto per modello, fatta una volta sola.
## La luce la decide chi lo usa, così ogni direzione ha le sue foto.

## Di quanto si gira ogni forma per farsi riconoscere: armi lunghe in diagonale, il resto di tre quarti.
const LONG: Array[StringName] = [&"swd", &"dag", &"axe", &"ham", &"spr", &"tri", &"stf", &"scy", &"kat", &"hal"]

var pixels: int = 256
var _furnish: Callable
var _shots: Dictionary[String, SubViewport] = {}


## [param furnish] riceve la radice di ogni scatto e ci mette luci e ambiente.
func _init(side_in_pixels: int, furnish: Callable) -> void:
	pixels = side_in_pixels
	_furnish = furnish


static func pose_of(item: GearItem) -> Basis:
	if item.type in LONG:
		return Basis(Vector3.BACK, deg_to_rad(-42.0)) * Basis(Vector3.UP, deg_to_rad(24.0))
	return Basis(Vector3.RIGHT, deg_to_rad(16.0)) * Basis(Vector3.UP, deg_to_rad(-26.0))


## Il posto e la misura per far stare un oggetto, già girato, in un quadrato di lato [param side] intorno all'origine.
static func fitted(mesh: Mesh, turn: Basis, side: float, largest: float = INF) -> Transform3D:
	var box: AABB = Transform3D(turn, Vector3.ZERO) * mesh.get_aabb()
	var size: float = minf(side / maxf(box.size.x, box.size.y), largest)
	return Transform3D(turn.scaled(Vector3.ONE * size), -box.get_center() * size)


func picture(item: GearItem) -> Texture2D:
	var id: String = item.model_name()
	if not _shots.has(id):
		var mesh: ArrayMesh = VoxelModel.named(id).whole()
		_shots[id] = _shoot(mesh, fitted(mesh, pose_of(item), 0.92))
	return _shots[id].get_texture()


func _shoot(mesh: Mesh, place: Transform3D) -> SubViewport:
	var frame := SubViewport.new()
	frame.size = Vector2i.ONE * pixels
	frame.own_world_3d = true
	frame.transparent_bg = true
	frame.msaa_3d = Viewport.MSAA_4X
	frame.render_target_update_mode = SubViewport.UPDATE_ONCE
	var subject := MeshInstance3D.new()
	subject.mesh = mesh
	subject.transform = place
	frame.add_child(subject)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.0
	camera.position = Vector3(0.0, 0.0, 6.0)
	frame.add_child(camera)
	_furnish.call(frame)
	add_child(frame)
	return frame
