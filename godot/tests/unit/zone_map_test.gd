extends TestCase
## I segni della minimappa e della mappa grande (docs/regole/mondo.md, §13).


static func _all(_lock: StringName) -> bool:
	return true


static func _none(_lock: StringName) -> bool:
	return false


static func _town() -> ZoneMap:
	return ZoneMap.new(ZoneData.from_file("town"))


static func _count(marks: Array[ZoneMap.Mark], kind: StringName) -> int:
	return marks.filter(func(mark: ZoneMap.Mark) -> bool: return mark.kind == kind).size()


func test_i_passaggi_di_aldoria() -> void:
	var town := ZoneData.from_file("town")
	var map := ZoneMap.new(town)
	map.show_passages(ZoneLinks.of_zone(town), _none)
	var links: ZoneLinks = ZoneLinks.of_zone(town)
	assert_eq(_count(map.marks, ZoneMap.DOOR) + _count(map.marks, ZoneMap.EXIT), links.passages.size())
	var smith: ZoneMap.Mark = map.nearest(links.to_zone("in_smith").at)
	assert_eq([smith.kind, smith.to, smith.title, smith.is_barred], [ZoneMap.DOOR, "in_smith", ZoneData.title_of("in_smith"), false])
	var ruins: ZoneMap.Mark = map.nearest(links.to_zone("rovine").at)
	assert_eq([ruins.kind, ruins.is_barred], [ZoneMap.EXIT, true])
	map.show_passages(links, _all)
	assert_eq(map.marks.size(), links.passages.size(), "rifare i segni non li raddoppia")
	assert_false(map.nearest(links.to_zone("rovine").at).is_barred)


func test_le_uscite_puntano_fuori() -> void:
	var town := ZoneData.from_file("town")
	var map := ZoneMap.new(town)
	var links: ZoneLinks = ZoneLinks.of_zone(town)
	map.show_passages(links, _all)
	var problems: Array = []
	for want: Array in [["forest", Vector2.UP], ["peaks", Vector2.LEFT], ["desert", Vector2.RIGHT], ["porto", Vector2.DOWN], ["campi", Vector2.RIGHT], ["rovine", Vector2.LEFT]]:
		var way: Vector2 = map.nearest(links.to_zone(want[0] as String).at).toward
		if way != want[1]:
			problems.append("%s: %s" % [want[0], way])
	assert_empty(problems)
	# La Tana sta in mezzo al bosco: di fuori non ce n'è uno.
	var forest := ZoneData.from_file("forest")
	var woods := ZoneMap.new(forest)
	woods.show_passages(ZoneLinks.of_zone(forest), _all)
	var lair: Array = woods.marks.filter(func(mark: ZoneMap.Mark) -> bool: return mark.to.begins_with("tana"))
	assert_eq((lair[0] as ZoneMap.Mark).toward, Vector2.ZERO)


func test_gli_abitanti_con_il_loro_segno() -> void:
	var people := Population.new(ZoneData.from_file("town"), WorldClock.at(1, 10.0), SeededRandom.new(1))
	var map: ZoneMap = _town()
	map.show_residents(people, {&"marcus": "!"} as Dictionary[StringName, String])
	assert_eq(_count(map.marks, ZoneMap.PERSON), people.present.size())
	var marcus: ZoneMap.Mark = map.nearest(people.find(&"marcus").at)
	assert_eq([marcus.sign, marcus.color()], ["!", Color("ffd84a")])
	var other: ZoneMap.Mark = map.nearest(people.find(&"ugo").at)
	assert_eq([other.sign, other.color()], ["", Color("eeee99")])


func test_nemici_e_boss() -> void:
	var foe: Foe = Foe.new()
	foe.at = Vector2(3.5, 3.5)
	var boss := Foe.new()
	boss.is_boss = true
	boss.at = Vector2(9.5, 9.5)
	var fallen := Foe.new()
	fallen.life = 0
	var map: ZoneMap = _town()
	map.show_foes([foe, boss, fallen] as Array[Foe])
	assert_eq(map.marks.map(func(mark: ZoneMap.Mark) -> Array: return [mark.kind, mark.color(), mark.size()]),
		[[ZoneMap.FOE, Color("ff4444"), 3.0], [ZoneMap.BOSS, Color("ff00ff"), 4.0]])


func test_le_cose() -> void:
	var map: ZoneMap = _town()
	map.show_things([ZoneMap.Mark.new(ZoneMap.CHEST, Vector2(4.5, 4.5)), ZoneMap.Mark.new(ZoneMap.STAR, Vector2(6.5, 4.5), "Frammento della Corona")])
	assert_eq([map.marks[0].color(), map.marks[0].size(), map.marks[1].color()], [Color("ffaa33"), 3.0, Color.WHITE])
	map.show_things([] as Array[ZoneMap.Mark])
	assert_empty(map.marks)


## Da caselle a parti di mappa: 0 a sinistra e in alto, 1 a destra e in basso. Il nord è in alto.
func test_dove_cade_un_segno() -> void:
	var map: ZoneMap = _town()
	var size: float = ZoneData.from_file("town").grid.size
	assert_eq(map.place(Vector2.ZERO), Vector2.ZERO)
	assert_eq(map.place(Vector2(size, size)), Vector2.ONE)
	assert_eq(map.place(Vector2(size / 2.0, 0.0)), Vector2(0.5, 0.0))


## Dentro una casa la mappa è quella di fuori, con l'edificio in evidenza.
func test_gli_interni() -> void:
	var town := ZoneData.from_file("town")
	var building: Callable = func(to: String) -> Rect2i:
		for one: ZoneData.Building in town.buildings:
			if one.leads_to == to:
				return one.footprint
		return Rect2i()
	for pair: Array in [["in_smith", "in_smith"], ["in_motel2", "in_motel"], ["in_stanza4", "in_motel"], ["cas_galleria", "in_castle"]]:
		var where: ZoneMap.Place = ZoneMap.outdoors_of(pair[0] as String)
		assert_eq([where.zone_id, where.building], ["town", building.call(pair[1])], pair[0])
	var outside: ZoneMap.Place = ZoneMap.outdoors_of("forest")
	assert_eq([outside.zone_id, outside.building], ["forest", Rect2i()])
	assert_eq(ZoneMap.outdoors_of("tana@2").zone_id, "tana@2", "un dungeon ha la sua mappa")
	assert_eq(ZoneMap.outdoors_of("in_capanna").zone_id, "forest")
