extends TestCase
## I prezzi del giorno, confrontati al soldo con quelli dell'originale (docs/regole/mondo.md, §11).


static func _market(stage: int, level: int, day: int) -> Market:
	var hero := HeroSheet.newborn()
	hero.level = level
	var market := Market.new(WorldClock.at(day, 10.0), hero)
	market.stage = stage
	return market


## Le voci misurate e il loro prezzo di base.
static func _base(key: String, level: int) -> float:
	match key:
		"rnd":
			return Shop.mystery_base(level)
		"fr1":
			return Shop.forge_base(Shop.RARE, level)
		"fr2":
			return Shop.forge_base(Shop.EPIC, level)
		"upg":
			return 55.0
		"motel":
			return Services.ROOM_PRICE
		"s_lunare":
			return GameTables.table("oggetti", "RESP")["lunare"]
		"bag1", "bag2", "bag3":
			return GameTables.list("oggetti", "BAGS")[key.right(1).to_int()]["p"]
	return Shop.BASES[key]




## 96 righe: due capitoli, livelli e giorni diversi, ognuna con 14 prezzi.
func test_ogni_prezzo_misurato() -> void:
	var keys: Array = StockMaker.measures("keys")
	var problems: Array = []
	var rows: Array = StockMaker.measures("prices")
	assert_eq(rows.size(), 96)
	for row: Array in rows:
		var level: int = roundi(row[1] as float)
		var day: int = roundi(row[2] as float)
		var market: Market = _market(roundi(row[0] as float), level, day)
		if int(market.mood()) != roundi(row[3] as float):
			problems.append("giorno %d: umore %d" % [day, market.mood()])
		for i: int in keys.size():
			var key: String = keys[i]
			var got: Array[int] = [market.price(key, _base(key, level)), 1 if Market.is_deal(key, day) else 0, market.change(key)]
			var wanted: Array[int] = [roundi(row[4][i] as float), roundi(row[5][i] as float), roundi(row[6][i] as float)]
			if got != wanted:
				problems.append("%s, tappa %s, livello %d, giorno %d: %s invece di %s" % [key, row[0], level, day, got, wanted])
	assert_empty(problems)


func test_prezzi_giorno_1() -> void:
	var market: Market = _market(0, 1, 1)
	var got: Array = ["pot", "pot5", "rnd", "ela", "eld", "fr1", "fr2", "pick", "motel"].map(func(key: String) -> int: return market.price(key, _base(key, 1)))
	assert_eq(got, [31, 65, 106, 108, 74, 105, 345, 243, 278])


func test_prezzo_pozione() -> void:
	var got: Array = range(1, 9).map(func(day: int) -> int: return _market(0, 1, day).price("pot", 25.0))
	assert_eq(got, [31, 33, 24, 34, 13, 25, 26, 22])


func test_prezzo_giuramento() -> void:
	assert_eq([_market(0, 1, 1).price("pot", 25.0), _market(1, 1, 1).price("pot", 25.0)], [31, 33])
	assert_eq([_market(0, 1, 1).price("motel", 250.0), _market(1, 1, 1).price("motel", 250.0)], [278, 301])


func test_quanto_costa_tutto_di_piu() -> void:
	var wanted: Dictionary[int, float] = {1: 1.093, 5: 1.1448, 6: 1.1809, 10: 1.3306}
	for level: int in wanted:
		assert_almost_eq(_market(1, level, 1).multiplier(), wanted[level], 0.0001, "livello %d" % level)
	assert_almost_eq(_market(0, 1, 1).multiplier(), 1.012, 0.0001)
	var market: Market = _market(0, 1, 1)
	market.path = &"pace"
	assert_almost_eq(market.multiplier(), 1.012 * 0.9, 0.0001, "la via della pace")
	market.path = &"spada"
	market.is_city_lost = true
	assert_almost_eq(market.multiplier(), 1.012 * 1.1 * 1.1, 0.0001, "la via della spada, con la città persa")


## I prezzi cambiano a mezzanotte, non prima.
func test_a_mezzanotte() -> void:
	var clock: WorldClock = WorldClock.at(1, 23.99)
	var market := Market.new(clock, HeroSheet.newborn())
	assert_eq(market.price("pot", 25.0), 31)
	clock.step(1.0)
	assert_eq(market.price("pot", 25.0), 33)
