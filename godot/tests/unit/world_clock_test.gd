extends TestCase
## L'orologio del mondo, con i casi misurati sull'originale (docs/regole/mondo.md, §2).


func test_orologio() -> void:
	var clock := WorldClock.new()
	assert_eq(clock.text(), "08:00")
	assert_eq(clock.day(), 1)
	for i: int in 600:
		clock.step(1.0 / 60.0)
	assert_almost_eq(clock.minutes, 490.0, 0.001, "dieci secondi sono dieci minuti")
	clock.minutes = 490.0
	assert_eq(clock.text(), "08:10")


func test_buio() -> void:
	var wanted: Dictionary[float, float] = {5.0: 1.0, 6.0: 0.5, 7.0: 0.0, 18.5: 0.0, 19.3: 0.32, 20.0: 0.6, 21.0: 1.0, 2.0: 1.0, 12.0: 0.0}
	for hour: float in wanted:
		assert_almost_eq(WorldClock.at(1, hour).darkness(), wanted[hour], 0.0005, "ore %s" % hour)


func test_arancio() -> void:
	var wanted: Dictionary[float, float] = {6.2: 1.0, 7.0: 0.385, 12.0: 0.0, 18.5: 0.467, 19.3: 1.0, 20.0: 0.533}
	for hour: float in wanted:
		assert_almost_eq(WorldClock.at(1, hour).glow(), wanted[hour], 0.0005, "ore %s" % hour)


func test_le_fasi_del_giorno() -> void:
	var wanted: Dictionary[float, String] = {0.0: "Notte", 4.99: "Notte", 5.0: "Alba", 7.0: "Mattina", 12.0: "Pomeriggio", 18.0: "Tramonto", 21.0: "Notte"}
	var english: Translation = load("res://i18n/game.en.po")
	for hour: float in wanted:
		assert_eq(WorldClock.at(1, hour).phase(), wanted[hour], "ore %s" % hour)
		assert_true(english.get_message(wanted[hour]) != &"", wanted[hour])


func test_mercato() -> void:
	var open: Array = [6.9, 7.0, 18.99, 19.0].map(func(hour: float) -> bool: return WorldClock.at(1, hour).is_market_open())
	assert_eq(open, [false, true, true, false])


func test_la_notte_conta_solo_all_aperto() -> void:
	assert_false(WorldClock.at(1, 19.75).is_night("forest"), "alle 19:45 in punto non ancora")
	assert_true(WorldClock.at(1, 19.77).is_night("forest"))
	assert_false(WorldClock.at(1, 6.0).is_night("forest"))
	assert_true(WorldClock.at(1, 5.98).is_night("town"))
	assert_false(WorldClock.at(1, 23.0).is_night("tana@1"), "in un dungeon la luce è fissa")
	assert_false(WorldClock.at(1, 23.0).is_night("in_smith"))


func test_notte_xp() -> void:
	var goblin: Foe = FoeSetting.new("forest", 1, 1, 1).make("goblin")
	assert_eq(roundi(goblin.xp * WorldClock.at(1, 12.0).xp_factor("forest")), 19)
	assert_eq(roundi(goblin.xp * WorldClock.at(1, 23.0).xp_factor("forest")), 23)


func test_a_mezzanotte_comincia_un_giorno() -> void:
	var clock: WorldClock = WorldClock.at(1, 23.99)
	var days: Array[int] = []
	clock.day_began.connect(days.append)
	clock.step(0.5)
	assert_eq(days, [] as Array[int])
	clock.step(0.5)
	assert_eq(days, [2] as Array[int])
	assert_eq(clock.text(), "00:00")


func test_ci_si_sveglia_alle_sette() -> void:
	for entry: Array in [[2, 20.0, 3], [2, 23.5, 3], [3, 2.0, 3]]:
		var clock: WorldClock = WorldClock.at(entry[0] as int, entry[1] as float)
		clock.skip_to_morning()
		assert_eq([clock.day(), clock.text()], [entry[2], "07:00"])


func test_il_cielo() -> void:
	assert_eq(WorldClock.at(1, 12.0).sky().to_html(false), "a8d8f8")
	assert_eq(WorldClock.at(1, 0.0).sky().to_html(false), "0b1230")
	assert_eq(WorldClock.at(1, 9.75).sky().to_html(false), Color("7ab8e8").lerp(Color("a8d8f8"), 0.5).to_html(false))
	assert_true(WorldClock.at(1, 6.0).is_sun_up())
	assert_false(WorldClock.at(1, 19.5).is_sun_up())


func test_si_salva_e_si_ritrova() -> void:
	var clock: WorldClock = WorldClock.at(5, 13.25)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(clock.to_data()))
	assert_almost_eq(WorldClock.from_data(saved).minutes, clock.minutes, 0.0001)
	assert_almost_eq(WorldClock.from_data({}).minutes, WorldClock.START, 0.0001)
	assert_almost_eq(WorldClock.from_data({"minutes": "boh"}).minutes, WorldClock.START, 0.0001)
