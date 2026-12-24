extends TestCase
## Chi c'è in Foresta e nella Tana quando ci si entra (docs/regole/nemici.md, §5; docs/regole/mondo.md, §7 e §10).

var cases: Dictionary = Arena.measured("nemici")


func _enter(zone: String, from: String = "", run: int = 0, seed_value: int = 1, level: int = 1) -> Outing:
	var visit := Outing.Visit.new()
	visit.from = from
	visit.run = run
	visit.dice = SeededRandom.new(seed_value)
	visit.today = "2026-06-15"
	var sheet := HeroSheet.newborn()
	sheet.level = level
	return Outing.new(zone, sheet, visit)


func _count(outing: Outing) -> Dictionary:
	var kinds: Dictionary = {}
	for foe: Foe in outing.battle.foes:
		kinds[foe.kind] = (kinds.get(foe.kind, 0.0) as float) + 1.0
	return kinds


func test_la_tana_alla_prima_corsa() -> void:
	var wanted: Dictionary = cases["tana-prima-corsa"]
	var names: Array = []
	for number: int in [1, 2]:
		var outing: Outing = _enter("tana@%d" % number)
		var got: Dictionary = _count(outing)
		for kind: String in wanted["tana@%d" % number]:
			assert_eq(got.get(kind), wanted["tana@%d" % number][kind], "piano %d, %s" % [number, kind])
		assert_eq(got.size(), (wanted["tana@%d" % number] as Dictionary).size())
		var champions: Array[Foe] = outing.battle.foes.filter(func(foe: Foe) -> bool: return foe.is_champion)
		assert_eq(float(champions.size()), wanted["campioni"][number - 1])
		assert_eq(float(outing.battle.foes.filter(func(foe: Foe) -> bool: return foe.blend != "").size()), wanted["chimere"][number - 1])
		names.append(champions.map(func(foe: Foe) -> String: return foe.kind))
	assert_eq(names, [["ratto", "arciere"], ["sciamano_goblin", "ratto", "cavalcalupi"]])


func test_i_livelli_dopo_una_vittoria() -> void:
	assert_eq([_enter("tana@1", "", 1).setting.level, _enter("tana@2", "", 1).setting.level], [7, 8])
	assert_eq([_enter("tana@1", "", 1).battle.grid.size, _enter("tana@2", "", 1).battle.grid.size], [48, 52])
	assert_eq(float(_enter("tana@1", "", 1, 1, 8).setting.level), cases["resa"]["livello_tana1_dopo"])
	assert_eq(_enter("tana@1").recommended_level(), 5)


## Il Campione prende i suoi numeri una volta sola.
func test_i_campioni_sono_piu_forti() -> void:
	var outing: Outing = _enter("tana@1")
	for foe: Foe in outing.battle.foes:
		var plain: Foe = outing.setting.make(foe.kind)
		assert_eq(foe.life_max, roundi(plain.life_max * 1.9) if foe.is_champion else plain.life_max, foe.kind)


func test_chimera() -> void:
	var foe: Foe = FoeSetting.new("tana@1", 1, 1, 1).make("goblin")
	foe.make_chimera("ratto")
	assert_eq([float(foe.life_max), foe.xp, snappedf(foe.attack, 0.001)], [cases["chimera"]["vita"], cases["chimera"]["xp"], cases["chimera"]["attacco"]])
	var found: int = 0
	for run: int in range(1, 8):
		for one: Foe in _enter("tana@1", "", run).battle.foes:
			found += 1 if one.blend != "" else 0
			assert_false(one.blend != "" and one.is_champion, "una chimera non è mai Campione")
			assert_true(one.blend != one.kind)
	assert_true(found > 0, "nelle corse dopo la prima qualcuna c'è")


func test_la_foresta() -> void:
	var outing: Outing = _enter("forest", "town")
	var foes: Array[Foe] = outing.battle.foes
	assert_eq(foes.size(), 47, "46 nemici e il Troll")
	assert_eq([foes[0].kind, foes[0].at, foes[0].boss != null], ["troll", Vector2(30.5, 9.5), true])
	var steps: PackedInt32Array = outing.battle.grid.distances(outing.zone.spawn)
	for foe: Foe in foes.slice(1):
		assert_true(foe.kind in ["slime", "lupo", "goblin"] and steps[outing.battle.grid.index(Vector2i(foe.at))] > 11 and foe.at.distance_to(foes[0].at) > 5.0, foe.kind)
		assert_true(outing.things.all(func(thing: ZoneThing) -> bool: return thing.at.distance_to(foe.at) >= 0.9 or thing.kind == ZoneThing.DIG),
			"nessuno nasce sopra un'altra cosa")
	var chests: Array[ZoneThing] = outing.of_kind(ZoneThing.CHEST)
	assert_eq(chests.size(), 8)
	assert_eq(chests.filter(func(chest: ZoneThing) -> bool: return chest.is_rich).map(func(chest: ZoneThing) -> Vector2: return chest.at), [Vector2(11.5, 46.5), Vector2(32.5, 5.5)])
	assert_eq(outing.of_kind(ZoneThing.HERB).size(), 6)
	assert_eq(outing.of_kind(ZoneThing.PORTAL).map(func(portal: ZoneThing) -> String: return portal.to), ["town", "in_capanna", "tana@1"])


func test_la_foresta_si_rimescola() -> void:
	var places: Array = []
	for seed_value: int in [1, 1, 2]:
		places.append(_enter("forest", "", 0, seed_value).battle.foes.map(func(foe: Foe) -> Vector2: return foe.at))
	assert_eq(places[0], places[1], "con lo stesso caso è uguale")
	assert_true(places[0] != places[2])


func test_da_dove_si_arriva() -> void:
	for entry: Array in [["town", "in_castle", Vector2(6.5, 14.5)], ["in_castle", "town", Vector2(7.5, 12.5)], ["town", "forest", Vector2(31.5, 61.5)],
			["forest", "tana@1", Vector2(5.5, 36.5)], ["tana@1", "forest", Vector2(53.5, 51.5)], ["tana@1", "tana@2", Vector2(8.5, 19.5)],
			["tana@2", "tana@1", Vector2(41.5, 11.5)], ["in_capanna", "forest", Vector2(45.5, 40.5)], ["forest", "town", Vector2(34.5, 1.5)]]:
		assert_eq(_enter(entry[1] as String, entry[0] as String).hero.at, entry[2], "%s → %s" % [entry[0], entry[1]])


## Difetto dell'originale: al secondo piano uno sciamano aspettava a una casella dalla scala.
func test_nessuno_aspetta_accanto_alla_scala() -> void:
	for run: int in 6:
		for entry: Array in [["tana@1", "forest"], ["tana@2", "tana@1"], ["tana@1", "tana@2"], ["forest", "tana@1"]]:
			var outing: Outing = _enter(entry[0] as String, entry[1] as String, run)
			var grid: TileGrid = outing.battle.grid
			var steps: PackedInt32Array = grid.distances(Vector2i(outing.hero.at))
			var places: Dictionary[Vector2, bool] = {}
			for foe: Foe in outing.battle.foes:
				assert_true(steps[grid.index(Vector2i(foe.at))] > 6, "%s corsa %d: %s in %s" % [entry[0], run, foe.kind, foe.at])
				places[foe.at] = true
			assert_eq(places.size(), outing.battle.foes.size(), "ognuno ha la sua casella")
	var before: int = DungeonGenerator.new(DungeonData.from_tables("tana")).generate(2).enemies.size()
	assert_eq(_enter("tana@2").battle.foes.size(), before + 1, "nessuno sparisce")


func test_arrivando_al_secondo_piano_si_ha_il_tempo_di_guardarsi_intorno() -> void:
	var outing: Outing = _enter("tana@2", "tana@1")
	for i: int in 180:
		outing.step()
	assert_false(outing.battle.foes.any(func(foe: Foe) -> bool: return foe.is_alert))


func test_quello_che_c_e_nella_tana() -> void:
	var first: Outing = _enter("tana@1", "forest")
	var centers := func(kind: StringName, outing: Outing) -> Array: return outing.of_kind(kind).map(func(thing: ZoneThing) -> Vector2: return thing.at)
	assert_eq(centers.call(ZoneThing.CHEST, first), [Vector2(41.5, 22.5), Vector2(43.5, 38.5), Vector2(7.5, 33.5), Vector2(4.5, 10.5)])
	assert_eq(centers.call(ZoneThing.LORE, first), [Vector2(15.5, 23.5)])
	assert_eq(centers.call(ZoneThing.LEVER, first), [Vector2(17.5, 25.5), Vector2(33.5, 16.5)])
	assert_eq(centers.call(ZoneThing.PORTAL, first), [Vector2(4.5, 36.5), Vector2(42.5, 12.5)])
	assert_eq(first.campfires, PackedVector2Array([Vector2(41.5, 31.5), Vector2(5.5, 39.5)]))
	var second: Outing = _enter("tana@2", "tana@1")
	assert_eq(centers.call(ZoneThing.CHEST, second), [Vector2(44.5, 28.5), Vector2(22.5, 37.5), Vector2(19.5, 24.5), Vector2(34.5, 13.5), Vector2(21.5, 43.5)])
	assert_eq(centers.call(ZoneThing.LORE, second), [Vector2(48.5, 9.5)])
	assert_eq([second.battle.foes[0].kind, second.battle.foes[0].at], ["re_goblin", Vector2(44.5, 6.5)])
	assert_eq(second.campfires, PackedVector2Array([Vector2(13.5, 23.5)]))


func test_una_pagina_gia_letta_non_c_e_piu() -> void:
	var visit := Outing.Visit.new()
	visit.pages = ["tana1"]
	assert_eq(Outing.new("tana@1", HeroSheet.newborn(), visit).of_kind(ZoneThing.LORE).size(), 0)


## Con le stesse cose intorno, la terra smossa sta dove la metteva l'originale quel giorno.
func test_terra_smossa_dove_la_metteva_l_originale() -> void:
	for id: String in ["forest", "town"]:
		var zone: ZoneData = ZoneData.from_file(id)
		var busy: PackedVector2Array = []
		var portals: PackedVector2Array = []
		var wanted: Array = []
		for entity: ZoneData.Entity in zone.entities:
			if entity.kind == "dig":
				wanted.append([entity.at, entity.data["id"], snappedf(entity.data["rl"] as float, 0.000001)])
				continue
			busy.append(entity.at)
			if entity.kind == "po":
				portals.append(entity.at)
		var spots: Array[ZoneThing] = ZonePopulation.dig_spots(zone.grid, "scavo|2026-06-15||" + id, zone.spawn, busy, portals, "2026-06-15|" + id)
		assert_eq(spots.map(func(spot: ZoneThing) -> Array: return [spot.at, spot.id, snappedf(spot.roll, 0.000001)]), wanted, id)


func test_la_terra_smossa_resta_li_tutto_il_giorno() -> void:
	var first: Array = _enter("forest", "", 0, 1).of_kind(ZoneThing.DIG).map(func(spot: ZoneThing) -> Vector2: return spot.at)
	assert_eq(first.size(), 3)
	assert_eq(_enter("forest", "", 0, 2).of_kind(ZoneThing.DIG).map(func(spot: ZoneThing) -> Vector2: return spot.at), first)


## Tutto quello che c'è si deve poter toccare, a ogni corsa.
func test_tutto_si_raggiunge_a_piedi() -> void:
	for entry: Array in [["forest", "town", 0], ["tana@1", "forest", 0], ["tana@2", "tana@1", 0], ["tana@1", "forest", 1], ["tana@2", "tana@1", 1],
			["tana@1", "forest", 2], ["tana@2", "tana@1", 2], ["tana@1", "forest", 5], ["tana@2", "tana@1", 5]]:
		var outing: Outing = _enter(entry[0] as String, entry[1] as String, entry[2] as int)
		var grid: TileGrid = outing.battle.grid
		var steps: PackedInt32Array = grid.distances(Vector2i(outing.hero.at))
		for thing: ZoneThing in outing.things:
			var is_near: bool = false
			for y: int in range(-1, 2):
				for x: int in range(-1, 2):
					is_near = is_near or steps[grid.index(thing.cell() + Vector2i(x, y))] >= 0
			assert_true(is_near, "%s corsa %d: %s in %s" % [entry[0], entry[2], thing.kind, thing.at])
		for foe: Foe in outing.battle.foes:
			assert_true(steps[grid.index(Vector2i(foe.at))] >= 0, "%s corsa %d: %s in %s" % [entry[0], entry[2], foe.kind, foe.at])
