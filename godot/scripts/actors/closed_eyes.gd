class_name ClosedEyes
extends RefCounted
## Chiude gli occhi a una testa: la riga di sopra di ogni occhio, quella con la luce dentro, prende il colore della pelle che ha accanto;
## quella di sotto resta scura e diventa la linea delle ciglia. Le teste cotte non cambiano: se ne fa una copia.

## La luce negli occhi: la mette a tutti `tools/voxel/blocchi.mjs`.
const GLINT := Color("e9eef2")
const NEAR: float = 0.02

static var _made: Dictionary[Mesh, Mesh] = {}


## La stessa testa a occhi chiusi, o la stessa e basta se non ha occhi che si chiudono (un gatto, chi porta l'elmo).
static func of(head: ArrayMesh) -> Mesh:
	if not _made.has(head):
		_made[head] = _close(head)
	return _made[head]


static func _close(head: ArrayMesh) -> Mesh:
	var closed := ArrayMesh.new()
	var count: int = 0
	for surface: int in head.get_surface_count():
		var arrays: Array = head.surface_get_arrays(surface)
		count += _dye_lids(arrays)
		closed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, head.surface_get_format(surface))
		closed.surface_set_material(surface, head.surface_get_material(surface))
	return closed if count > 0 else head


## Ogni faccia sono quattro vertici di fila. Dice quante palpebre ha dipinto.
static func _dye_lids(arrays: Array) -> int:
	var spots: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var kinds: PackedByteArray = arrays[Mesh.ARRAY_CUSTOM0]
	var stride: int = kinds.size() / spots.size()
	var glints: Array[int] = []
	for i: int in range(0, spots.size(), 4):
		if normals[i].z > 0.9 and _is_near(colors[i], GLINT):
			glints.append(i)
	var lids: int = 0
	for glint: int in glints:
		var row: Vector3 = _middle(spots, glint)
		var skin: int = -1
		var eyes: Array[int] = [glint]
		for i: int in range(0, spots.size(), 4):
			var here: Vector3 = _middle(spots, i)
			if normals[i].z < 0.9 or absf(here.z - row.z) > NEAR or absf(spots[i].y - spots[i + 2].y) * 0.5 < absf(here.y - row.y):
				continue
			if minf(spots[i].x, spots[i + 2].x) < 0.0 and maxf(spots[i].x, spots[i + 2].x) > 0.0:
				skin = i
			elif colors[i].v < 0.2 and absf(here.y - row.y) < NEAR:
				eyes.append(i)
		if skin < 0:
			continue
		for eye: int in eyes:
			lids += 1
			for corner: int in 4:
				var shade: float = colors[eye + corner].a
				colors[eye + corner] = colors[skin].darkened(0.08)
				colors[eye + corner].a = shade
				for part: int in stride:
					kinds[(eye + corner) * stride + part] = kinds[skin * stride + part]
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_CUSTOM0] = kinds
	return lids


static func _middle(spots: PackedVector3Array, face: int) -> Vector3:
	return (spots[face] + spots[face + 2]) * 0.5


static func _is_near(one: Color, other: Color) -> bool:
	return absf(one.r - other.r) + absf(one.g - other.g) + absf(one.b - other.b) < 0.03
