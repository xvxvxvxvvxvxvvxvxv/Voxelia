extends TestCase
## I plastici dei dungeon: ogni codice dei piani veri ha un nome, e nei dungeon già costruiti ha anche il suo modello.

## Quello che un tema può prendere in prestito dalla Tana: roba portata lì da qualcuno, uguale dappertutto.
const BORROWED: Array[String] = ["campfire", "log", "bones", "goldpile", "chest", "lever"]


func _plans(id: String, runs: int) -> Array[DungeonFloor]:
	var data: DungeonData = DungeonData.from_tables(id)
	var plans: Array[DungeonFloor] = []
	for run: int in runs:
		for number: int in range(1, data.floors + 1):
			plans.append(DungeonGenerator.new(data).generate(number, run))
	return plans


func test_ogni_codice_ha_un_nome() -> void:
	var unknown: PackedStringArray = []
	for id: String in GameTables.table("dungeon", "DG"):
		for plan: DungeonFloor in _plans(id, 3):
			for code: String in plan.grid.decor:
				if code != "" and not DungeonKit.PIECES.has(code) and not (id + " " + code) in unknown:
					unknown.append(id + " " + code)
	assert_eq(unknown, PackedStringArray(), "codici senza nome")


func test_ogni_pezzo_dei_dungeon_costruiti_ha_un_modello() -> void:
	assert_true("tana" in DungeonKit.built(), "la Tana c'è")
	for id: String in DungeonKit.built():
		var missing: PackedStringArray = []
		var borrowed: PackedStringArray = []
		var kit := DungeonKit.of(DungeonData.from_tables(id).theme)
		for plan: DungeonFloor in _plans(id, 6):
			for model_name: String in DungeonBuilder.new(plan).model_names():
				if not ResourceLoader.exists(VoxelModel.path_of(model_name)) and not model_name in missing:
					missing.append(model_name)
				var piece: String = model_name.trim_prefix(DungeonKit.COMMON).rstrip("0123456789").trim_suffix("_")
				if model_name.begins_with(DungeonKit.COMMON) and kit.folder != DungeonKit.COMMON and not piece in BORROWED and not model_name in borrowed:
					borrowed.append(model_name)
		assert_eq(missing, PackedStringArray(), id + ": modelli mancanti")
		assert_eq(borrowed, PackedStringArray(), id + ": pezzi presi dalla Tana")


func test_le_varianti_si_contano_da_sole() -> void:
	var kit := DungeonKit.of("cave")
	assert_eq(kit.variants("bones"), PackedStringArray(["tana/bones_0", "tana/bones_1"]))
	assert_eq(kit.variants("campfire"), PackedStringArray(["tana/campfire"]))
	assert_eq(kit.variants("../arredi/crate").size(), 3)


func test_ogni_tema_ha_la_sua_luce() -> void:
	for id: String in GameTables.table("dungeon", "DG"):
		assert_true(DungeonLight.MOODS.has(DungeonData.from_tables(id).theme), id)
