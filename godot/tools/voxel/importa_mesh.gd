extends SceneTree
## Trasforma i pacchi scritti da `cuoci.mjs` in risorse `VoxelModel` dentro `resources/voxel/`.
## [codeblock]
## godot --headless --path godot --script res://tools/voxel/importa_mesh.gd -- pacco.vxp [altro.vxp]
## [/codeblock]

const OUTPUT: String = "res://resources/voxel"
const MATERIALS: Dictionary[String, String] = {
	"solid": "res://resources/voxel/materials/solid.tres",
	"clear": "res://resources/voxel/materials/clear.tres",
}

var _failed: int = 0


func _initialize() -> void:
	var saved: int = 0
	for path: String in OS.get_cmdline_user_args():
		saved += _import(path)
	print("RISORSE %d" % saved)
	quit(1 if _failed > 0 else 0)


func _import(path: String) -> int:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if bytes.size() < 8 or bytes.slice(0, 4).get_string_from_ascii() != "VXP1":
		push_error("«%s» non è un pacco di voxel" % path)
		_failed += 1
		return 0
	var head: int = bytes.decode_u32(4)
	var models: Array = JSON.parse_string(bytes.slice(8, 8 + head).get_string_from_utf8())
	var body: int = 8 + head
	for entry: Dictionary in models:
		var model := VoxelModel.new()
		var parts: Dictionary = entry["parts"]
		for part: String in parts:
			model.parts[StringName(part)] = _mesh(bytes, body, parts[part])
		var extra: Dictionary = entry["extra"]
		model.height = extra.get("height", 0.0)
		var pivots: Dictionary = extra.get("pivots", {})
		for part: String in pivots:
			model.pivots[StringName(part)] = _vector(pivots[part])
		for light: Dictionary in extra.get("lights", []):
			var color: String = light["color"]
			model.lights.append([_vector(light["at"]), light["radius"], Color(color), light["energy"]])
		var target: String = OUTPUT.path_join(entry["name"] + ".res")
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		var error: Error = ResourceSaver.save(model, target, ResourceSaver.FLAG_COMPRESS)
		if error != OK:
			push_error("non riesco a salvare %s: %s" % [target, error_string(error)])
			_failed += 1
	return models.size()


func _mesh(bytes: PackedByteArray, body: int, surfaces: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for kind: String in surfaces:
		var data: Dictionary = surfaces[kind]
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _bytes(bytes, body, data["position"]).to_vector3_array()
		arrays[Mesh.ARRAY_NORMAL] = _bytes(bytes, body, data["normal"]).to_vector3_array()
		arrays[Mesh.ARRAY_COLOR] = _bytes(bytes, body, data["color"]).to_color_array()
		arrays[Mesh.ARRAY_TEX_UV] = _bytes(bytes, body, data["uv"]).to_vector2_array()
		arrays[Mesh.ARRAY_TEX_UV2] = _bytes(bytes, body, data["size"]).to_vector2_array()
		arrays[Mesh.ARRAY_CUSTOM0] = _bytes(bytes, body, data["custom"])
		arrays[Mesh.ARRAY_INDEX] = _bytes(bytes, body, data["index"]).to_int32_array()
		var flags: int = Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
		var surface: int = mesh.get_surface_count() - 1
		mesh.surface_set_name(surface, kind)
		var material: Material = load(MATERIALS[kind])
		mesh.surface_set_material(surface, material)
	return mesh


func _bytes(bytes: PackedByteArray, body: int, place: Array) -> PackedByteArray:
	var from: int = body + int(place[0])
	return bytes.slice(from, from + int(place[1]))


func _vector(numbers: Array) -> Vector3:
	var x: float = numbers[0]
	var y: float = numbers[1]
	var z: float = numbers[2]
	return Vector3(x, y, z)
