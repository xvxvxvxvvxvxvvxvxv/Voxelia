class_name ModelBatch
extends RefCounted
## Raccoglie i modelli uguali e li disegna insieme, a pezzi di mappa: poche chiamate, e i pezzi fuori vista si saltano.

## Il lato di un pezzo, in metri (12 caselle).
const CHUNK: float = 19.2

var _places: Dictionary[String, Array] = {}


func add(model_name: String, place: Transform3D) -> void:
	if not _places.has(model_name):
		_places[model_name] = [] as Array[Transform3D]
	(_places[model_name] as Array[Transform3D]).append(place)


func model_names() -> PackedStringArray:
	return PackedStringArray(_places.keys())


func places_of(model_name: String) -> Array[Transform3D]:
	return _places.get(model_name, [] as Array[Transform3D])


## Le luci dei modelli posati, nel mondo: [posto, raggio, colore, forza].
func lights() -> Array[Array]:
	var all: Array[Array] = []
	for model_name: String in _places:
		for light: Array in VoxelModel.named(model_name).lights:
			for place: Transform3D in places_of(model_name):
				all.append([place * (light[0] as Vector3), light[1], light[2], light[3]])
	return all


func build(parent: Node3D) -> void:
	for model_name: String in _places:
		var model: VoxelModel = VoxelModel.named(model_name)
		if model == null:
			continue
		for part: StringName in model.parts:
			var chunks: Dictionary[Vector2i, Array] = {}
			for place: Transform3D in _places[model_name]:
				var chunk := Vector2i(floori(place.origin.x / CHUNK), floori(place.origin.z / CHUNK))
				if not chunks.has(chunk):
					chunks[chunk] = []
				chunks[chunk].append(place.translated_local(model.pivots.get(part, Vector3.ZERO) as Vector3))
			for chunk: Vector2i in chunks:
				parent.add_child(_instance(model.parts[part], chunks[chunk], model_name))


func _instance(mesh: ArrayMesh, places: Array, model_name: String) -> MultiMeshInstance3D:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = places.size()
	for i: int in places.size():
		multi.set_instance_transform(i, places[i] as Transform3D)
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.name = model_name.replace("/", "_")
	return node
