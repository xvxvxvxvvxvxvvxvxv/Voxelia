extends TestCase
## Locanda, tempio, motel, letto e potenziamento (docs/regole/mondo.md, §8 e §11).

var hero: HeroSheet
var clock: WorldClock
var market: Market
var services: Services


func before_each() -> void:
	hero = HeroSheet.newborn()
	hero.gold = 10000
	clock = WorldClock.at(1, 10.0)
	market = Market.new(clock, hero)
	services = Services.new(market, SeededRandom.new(5))


func test_locanda() -> void:
	hero.gold = 100
	hero.life = 1
	assert_eq(services.rest_at_inn(), "")
	assert_eq([hero.gold, hero.life, clock.text()], [90, hero.life_max(), "10:00"])
	hero.gold = 9
	hero.life = 1
	assert_eq(services.rest_at_inn(), "Oro insufficiente")
	assert_eq([hero.gold, hero.life], [9, 1])


func test_tempio() -> void:
	hero.gold = 0
	hero.life = 1
	services.heal()
	assert_eq([hero.gold, hero.life], [0, hero.life_max()])


func test_potenziamento() -> void:
	market.stage = 1
	var weapon: GearItem = hero.backpack.worn[GearItem.WEAPON]
	weapon.base = 5
	weapon.price = 100
	var costs: Array = []
	for i: int in 5:
		costs.append(services.upgrade_price(weapon))
		var before: int = hero.gold
		assert_eq(services.upgrade(GearItem.WEAPON), "")
		assert_eq(before - hero.gold, costs[-1])
	assert_eq(costs, [77, 145, 211, 289, 357])
	assert_eq([weapon.price, weapon.power(), weapon.upgrade], [201, 8, 5])
	assert_eq(services.upgrade(GearItem.WEAPON), Services.BEST_ALREADY)
	assert_eq(services.upgrade(GearItem.HELMET), Services.BEST_ALREADY, "niente in testa")


func test_potenziamento_senza_oro() -> void:
	hero.gold = 0
	assert_eq(services.upgrade(GearItem.WEAPON), "Oro insufficiente")
	assert_eq(hero.backpack.worn[GearItem.WEAPON].upgrade, 0)


func test_letto() -> void:
	hero.life = 1
	assert_eq(services.sleep(), "Non hai sonno: si può dormire solo quando fuori è buio.", "alle dieci")
	clock.minutes = WorldClock.at(1, 19.7).minutes
	assert_eq(services.sleep(), Services.NOT_SLEEPY, "alle 19:42")
	assert_eq(hero.life, 1)
	clock.minutes = WorldClock.at(2, 20.0).minutes
	assert_eq(services.sleep(), "")
	assert_eq([clock.day(), clock.text(), hero.life], [3, "07:00", hero.life_max()])
	clock.minutes = WorldClock.at(4, 2.0).minutes
	services.sleep()
	assert_eq([clock.day(), clock.text()], [4, "07:00"], "dopo mezzanotte ci si sveglia lo stesso giorno")


## Quante volte, su tante notti, capita il sogno.
func _dreams(nights: int, seed_value: int) -> Array[int]:
	var own := Services.new(market, SeededRandom.new(seed_value))
	var dreams: Array[int] = []
	own.slept.connect(func(is_dream: bool) -> void:
		if is_dream:
			dreams.append(own.nights))
	for i: int in nights:
		clock.minutes = WorldClock.at(1, 22.0).minutes
		own.sleep()
	return dreams


func test_il_sogno() -> void:
	var certain := Services.new(market, LoadedDice.new(0.99))
	var seen: Array[int] = []
	certain.slept.connect(func(is_dream: bool) -> void:
		if is_dream:
			seen.append(certain.nights))
	for i: int in 45:
		clock.minutes = WorldClock.at(1, 22.0).minutes
		certain.sleep()
	assert_eq(seen, [20] as Array[int], "se non capita da solo arriva alla ventesima notte, una volta")
	var count: int = _dreams(20000, 3).size()
	assert_true(absi(count - 400) < 60, "poi due volte su cento: %d su 20000" % count)


func test_motel() -> void:
	hero.gold = 277
	assert_eq(services.rent_room("Eroe"), "Oro insufficiente")
	hero.gold = 1000
	assert_false(services.has_key(&"room%d" % services.room))
	var heard: Array[int] = []
	services.rented.connect(func(room: int) -> void: heard.append(room))
	assert_eq(services.rent_room("Eroe"), "")
	assert_eq(hero.gold, 722)
	assert_eq(services.room, 1 + SeededRandom.hash_text("Eroe") % 6)
	assert_eq(heard, [services.room] as Array[int])
	assert_eq([services.has_key(StringName("room%d" % services.room)), services.has_key(&"room9"), services.has_key(&"tana")], [true, false, false])
	assert_eq(services.rent_room("Eroe"), "", "è già sua: non paga due volte")
	assert_eq(hero.gold, 722)


func test_baule() -> void:
	var dagger := GearItem.new()
	hero.backpack.items.append(dagger)
	assert_eq(services.put_away(dagger), "")
	assert_eq([hero.backpack.items.size(), services.stash.size()], [0, 1])
	while hero.backpack.items.size() < hero.backpack.capacity:
		hero.backpack.items.append(GearItem.new())
	assert_eq(services.take_back(dagger), "Zaino pieno")
	hero.backpack.items.pop_back()
	assert_eq(services.take_back(dagger), "")
	assert_eq(hero.backpack.items[-1], dagger)
	while services.stash.size() < Services.STASH_SIZE:
		services.stash.append(GearItem.new())
	assert_eq(services.put_away(dagger), "Il baule è pieno (40/40)")
	assert_true(dagger in hero.backpack.items)


func test_salvataggio() -> void:
	var axe := GearItem.new()
	axe.name = "Ascia d'Acciaio"
	axe.type = &"axe"
	axe.rarity = 2
	axe.base = 31
	axe.locked = true
	axe.element = &"fuoco"
	axe.mastery_hits = 12
	services.stash.append(axe)
	services.rent_room("Eroe")
	clock.minutes = WorldClock.at(1, 22.0).minutes
	services.sleep()
	var again: Services = Services.from_data(JSON.parse_string(JSON.stringify(services.to_data())), market, SeededRandom.new(1))
	assert_eq([again.room, again.nights, again.has_dreamt, again.stash.size()], [services.room, 1, services.has_dreamt, 1])
	var back: GearItem = again.stash[0]
	assert_eq([back.name, back.type, back.rarity, back.base, back.locked, back.element, back.mastery_hits],
		[axe.name, axe.type, axe.rarity, axe.base, axe.locked, axe.element, axe.mastery_hits])
	var empty: Services = Services.from_data({}, market, SeededRandom.new(1))
	assert_eq([empty.room, empty.nights, empty.has_dreamt, empty.stash.size()], [0, 0, false, 0])


func test_le_scritte() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	for text: String in [Services.NOT_SLEEPY, Services.STASH_FULL, Services.BACKPACK_FULL, Services.HEALED, Services.RESTED, Services.GOOD_MORNING]:
		assert_true(english.get_message(text) != &"", text)
