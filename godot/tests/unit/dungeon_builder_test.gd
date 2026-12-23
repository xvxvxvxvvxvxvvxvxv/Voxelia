extends TestCase
## Il plastico della Tana: ogni codice dei piani veri ha il suo modello.


func test_ogni_pezzo_della_tana_ha_un_modello() -> void:
	var data: DungeonData = DungeonData.from_tables("tana")
	var missing: PackedStringArray = []
	var unknown: PackedStringArray = []
	for run: int in 6:
		for number: int in [1, 2] as Array[int]:
			var plan: DungeonFloor = DungeonGenerator.new(data).generate(number, run)
			for code: String in plan.grid.decor:
				if code != "" and not DungeonBuilder.PROPS.has(code) and not code in DungeonBuilder.INVISIBLE and not code in unknown:
					unknown.append(code)
			for model_name: String in DungeonBuilder.new(plan).model_names():
				if not ResourceLoader.exists(VoxelModel.path_of(model_name)) and not model_name in missing:
					missing.append(model_name)
	assert_eq(unknown, PackedStringArray(), "codici senza modello")
	assert_eq(missing, PackedStringArray(), "modelli mancanti")
