extends TestCase
## Chi dorme ha gli occhi chiusi, e la testa cotta resta com'era.


func test_gli_occhi_si_chiudono() -> void:
	for id: String in ["rosa", "borin_in_smith", "ugo_town"]:
		var head: ArrayMesh = VoxelModel.named("personaggi/" + id).parts["hd"]
		var closed: ArrayMesh = ClosedEyes.of(head)
		assert_true(_glints(head) > 0, id)
		assert_eq(_glints(closed), 0, id + ": niente più luce negli occhi")
		assert_eq(closed.get_aabb(), head.get_aabb())
		assert_eq(closed.surface_get_material(0), head.surface_get_material(0))
		assert_true(ClosedEyes.of(head) == closed, "si fa una volta sola")


func test_chi_non_ha_occhi_cosi_resta_uguale() -> void:
	var plain: ArrayMesh = VoxelModel.named("merce/pozione").whole()
	assert_true(ClosedEyes.of(plain) == plain)


static func _glints(head: ArrayMesh) -> int:
	var count: int = 0
	var arrays: Array = head.surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i: int in range(0, colors.size(), 4):
		if normals[i].z > 0.9 and ClosedEyes._is_near(colors[i], ClosedEyes.GLINT):
			count += 1
	return count
