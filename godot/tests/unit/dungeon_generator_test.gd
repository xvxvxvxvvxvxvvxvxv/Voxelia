extends TestCase
## I piani dei dungeon escono uguali a quelli dell'originale, casella per casella.
## I piani di confronto li registra «tools/estrai/estrai.mjs» dal gioco in JavaScript.

const FIXTURE: String = "res://tests/data/dungeon_floors.json"

var _generators: Dictionary[String, DungeonGenerator] = {}


func test_i_piani_sono_quelli_dell_originale() -> void:
	var problems: Array = []
	var whole: Dictionary = _fixture()["whole"]
	assert_eq(whole.size(), 36, "piani di confronto")
	for key: String in whole:
		var expected: Dictionary = whole[key]
		var got: Dictionary[String, String] = _describe(_generate(key))
		assert_eq(got.keys(), expected.keys(), "parti")
		for part: String in expected:
			var wanted: String = expected[part]
			if got[part] != wanted:
				problems.append("%s · %s: %s" % [key, part, _first_difference(got[part], wanted)])
	assert_empty(problems)


func test_altri_cicli_e_altre_stanze() -> void:
	var problems: Array = []
	var digests: Dictionary = _fixture()["digest"]
	assert_eq(digests.size(), 180, "impronte di confronto")
	for key: String in digests:
		var expected: int = roundi(digests[key] as float)
		if SeededRandom.hash_text("\n".join(_describe(_generate(key)).values())) != expected:
			problems.append(key)
	assert_empty(problems, "piani diversi dall'originale")


func test_ogni_piano_si_puo_finire() -> void:
	var problems: Array = []
	for id: String in ["tana", "fucina", "cittadella", "giardini88"]:
		for number: int in range(1, _generator(id).data.floors + 1):
			for run: int in range(20, 32):
				var plan: DungeonFloor = _generator(id).generate(number, run)
				var distances: PackedInt32Array = plan.grid.distances(plan.arrival)
				var goals: Array[Vector2i] = [plan.way_up, plan.sanctuary.get_center()]
				goals.append_array(plan.chests)
				goals.append_array(plan.levers)
				for enemy: DungeonFloor.Placement in plan.enemies:
					goals.append(enemy.cell)
				for goal: Vector2i in goals:
					if distances[plan.grid.index(goal)] < 0:
						problems.append("%s@%d#%d: non si arriva a %s" % [id, number, run, goal])
				if plan.is_last == (plan.way_down != DungeonFloor.NOWHERE):
					problems.append("%s@%d#%d: la scala che scende c'è solo se non è l'ultimo piano" % [id, number, run])
	assert_empty(problems)


func _fixture() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))


func _generator(id: String) -> DungeonGenerator:
	if not _generators.has(id):
		_generators[id] = DungeonGenerator.new(DungeonData.from_tables(id))
	return _generators[id]


## «tana@2#3K7QX»: dungeon, piano, ciclo, stanza della rete.
func _generate(key: String) -> DungeonFloor:
	var parts: PackedStringArray = key.split("@")
	var rest: PackedStringArray = parts[1].split("#")
	return _generator(parts[0]).generate(rest[0].to_int(), rest[1].left(1).to_int(), rest[1].substr(1))


## Lo stesso testo che scrive il registratore dell'originale (tools/estrai/pagina.js, dungeonFloor).
func _describe(plan: DungeonFloor) -> Dictionary[String, String]:
	var grid: TileGrid = plan.grid
	var rows: PackedStringArray = []
	for y: int in grid.size:
		var row: String = ""
		for x: int in grid.size:
			row += str(grid.at(x, y))
		rows.append(row)
	var decor: PackedStringArray = []
	for cell: int in grid.decor.size():
		if not grid.decor[cell].is_empty():
			decor.append("%d:%s" % [cell, grid.decor[cell]])
	var styles: PackedStringArray = []
	var first: int = 0
	for cell: int in range(1, plan.floor_styles.size() + 1):
		if cell == plan.floor_styles.size() or plan.floor_styles[cell] != plan.floor_styles[first]:
			if not plan.floor_styles[first].is_empty():
				styles.append("%d+%d:%s" % [first, cell - first, plan.floor_styles[first]])
			first = cell
	var rooms: PackedStringArray = []
	for room: DungeonFloor.Room in plan.rooms:
		rooms.append("%d,%d,%d,%d,%s" % [room.area.position.x, room.area.position.y, room.area.size.x, room.area.size.y, room.kind])
	var portals: PackedStringArray = ["%s:%s:%s" % ["exit" if plan.number == 1 else "up", plan.way_up_to, _cell(plan.way_up)]]
	var enemies: PackedStringArray = []
	if plan.is_last:
		enemies.append("%s:%s" % [plan.boss.id, _cell(plan.boss.cell)])
	else:
		portals.append("down:%s:%s" % [plan.way_down_to, _cell(plan.way_down)])
	for enemy: DungeonFloor.Placement in plan.enemies:
		enemies.append("%s:%s" % [enemy.id, _cell(enemy.cell)])
	var torches: PackedStringArray = []
	for torch: Vector2 in plan.torches:
		torches.append("%d,%d" % [roundi(torch.x * 100.0), roundi(torch.y * 100.0)])
	var far: Rect2i = plan.sanctuary
	return {
		"size": str(grid.size), "terrain": "\n".join(rows), "decor": " ".join(decor), "floor_styles": " ".join(styles),
		"rooms": " ".join(rooms), "spawn": _cell(plan.arrival),
		"sanctuary": "%d,%d" % [far.position.x * 2 + far.size.x - 1, far.position.y * 2 + far.size.y - 1],
		"portals": " ".join(portals), "enemies": " ".join(enemies), "torches": " ".join(torches), "chests": _cells(plan.chests),
		"lore": "" if plan.lore == null else "%s:%s" % [plan.lore.id, _cell(plan.lore.cell)], "levers": _cells(plan.levers),
	}


func _cell(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


func _cells(cells: Array[Vector2i]) -> String:
	return " ".join(cells.map(_cell))


func _first_difference(got: String, wanted: String) -> String:
	var a: PackedStringArray = got.replace("\n", " ").split(" ")
	var b: PackedStringArray = wanted.replace("\n", " ").split(" ")
	for i: int in mini(a.size(), b.size()):
		if a[i] != b[i]:
			return "alla voce %d c'è «%s» invece di «%s»" % [i, a[i], b[i]]
	return "%d voci invece di %d" % [a.size(), b.size()]
