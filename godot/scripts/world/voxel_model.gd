class_name VoxelModel
extends Resource
## Un modello a voxel già pronto da disegnare, fatto da `tools/voxel/`.
## Un arredo ha una parte sola («all»); un personaggio ne ha una per gruppo dello scheletro («hd», «bd», «al»…).

const WHOLE: StringName = &"all"
const VOXEL: float = 0.05
const TILE: float = 1.6
const FOLDER: String = "res://resources/voxel"

@export var parts: Dictionary[StringName, ArrayMesh] = {}
## Il punto intorno a cui ogni parte si muove, in metri.
@export var pivots: Dictionary[StringName, Vector3] = {}
## Le luci del modello: [posto (Vector3), raggio in metri (float), colore (Color), forza (float)].
@export var lights: Array[Array] = []
## Altezza in metri.
@export var height: float = 0.0


## Un punto della logica, in caselle, portato nel mondo, in metri.
static func spot(at: Vector2, height_m: float = 0.0) -> Vector3:
	return Vector3(at.x * TILE, height_m, at.y * TILE)


## Il file di un modello, dal nome che ha nel catalogo («arredi/lamp»).
static func path_of(model_name: String) -> String:
	return FOLDER.path_join(model_name + ".res")


static func named(model_name: String) -> VoxelModel:
	return load(path_of(model_name))


func whole() -> ArrayMesh:
	return parts.get(WHOLE)


## Un nodo per parte, con il perno al posto giusto: basta spostare o girare i figli per animarlo.
func build() -> Node3D:
	var root := Node3D.new()
	for part: StringName in parts:
		var node := MeshInstance3D.new()
		node.name = part
		node.mesh = parts[part]
		node.position = pivots.get(part, Vector3.ZERO)
		root.add_child(node)
	return root


func triangle_count() -> int:
	var count: int = 0
	for mesh: ArrayMesh in parts.values():
		for surface: int in mesh.get_surface_count():
			count += mesh.surface_get_array_index_len(surface) / 3
	return count
