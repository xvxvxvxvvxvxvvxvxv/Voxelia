extends TestCase
## Una partita intera alla Tana: un eroe forte la pulisce da solo, dai cancelli della Foresta fino al frammento, un passo da 1/60 alla volta.


## Livello 20 con roba buona: quello che si prova è la visita, non la difficoltà.
func _strong_hero() -> HeroSheet:
	var sheet: HeroSheet = HeroSheet.newborn()
	sheet.level = 20
	var blade: GearItem = sheet.backpack.worn[GearItem.WEAPON]
	blade.type = &"swd"
	blade.base = 400
	blade.life = 3000
	sheet.life = sheet.life_max()
	sheet.potions = 20
	return sheet


func test_la_tana_dall_inizio_alla_fine() -> void:
	var sheet: HeroSheet = _strong_hero()
	var visit := Outing.Visit.new()
	visit.today = "2026-06-15"
	visit.clock = func() -> float: return 1000.0
	visit.dice = SeededRandom.new(7)
	visit.from = "forest"

	# Il primo piano: nemici, forzieri, pagina, leve, scala.
	var first := Autopilot.new(Outing.new("tana@1", sheet, visit))
	var gold: int = sheet.gold
	assert_true(first.clean(), "il primo piano si ripulisce")
	assert_eq(first.count(&"foe_slain"), 22)
	assert_true(first.collect(ZoneThing.CHEST) and first.collect(ZoneThing.LORE) and first.collect(ZoneThing.DROP), "si raccoglie tutto")
	assert_eq([first.count(&"chest"), first.count(&"lore")], [4, 1])
	var levers: Array[ZoneThing] = first.outing.of_kind(ZoneThing.LEVER)
	assert_true(first.use(levers[0]) and first.use(levers[1], false), "le due leve si raggiungono")
	first.outing.step()
	assert_eq([first.count(&"gate_open"), first.count(&"lever_back")], [1, 0], "in tempo, a piedi e con i guardiani addosso")
	assert_true(first.clean(), "anche i guardiani")
	assert_true(first.use(first.outing.of_kind(ZoneThing.PORTAL)[1]))
	assert_eq(first.of(&"portal")[0].to, "tana@2")
	assert_true(sheet.gold > gold)
	assert_eq(sheet.gold - gold, _total(first, &"gold") + _total(first, &"chest"), "ogni moneta è stata raccontata")

	# Il secondo: tutti, poi Grugnak, che si arrende.
	visit.from = "tana@1"
	visit.pages = [first.of(&"lore")[0].what]
	var second := Autopilot.new(Outing.new("tana@2", sheet, visit))
	assert_true(second.clean(), "il secondo piano si ripulisce")
	for i: int in 60:
		second.outing.step()
	assert_eq([second.count(&"yielded"), second.count(&"ask_fate"), second.outing.is_cleared], [1, 1, false])
	second.outing.spare()
	assert_eq([second.count(&"spared"), second.count(&"cleared")], [1, 1])
	assert_true(second.clean(), "anche i goblin chiamati in aiuto")
	assert_true(second.collect(ZoneThing.CHEST) and second.collect(ZoneThing.DROP) and second.collect(ZoneThing.LORE))
	assert_eq(second.count(&"chest"), 6, "cinque forzieri e quello ricco")
	assert_true(second.collect(ZoneThing.SHARD), "il frammento si raggiunge")
	assert_eq(second.of(&"shard")[0].what, "tana")
	assert_true(second.use(second.outing.of_kind(ZoneThing.PORTAL)[-1]))
	assert_eq([second.count(&"ask_leave"), second.of(&"ask_leave")[0].amount], [1, 0], "non resta niente")
	second.outing.leave_by(second.of(&"ask_leave")[0].thing)
	assert_eq(second.of(&"portal")[0].to, "forest")
	assert_eq(first.count(&"hero_fell") + second.count(&"hero_fell"), 0)

	# Fuori si ricompare davanti alla Tana; dentro, adesso, è un altro posto.
	visit.run = second.of(&"cleared")[0].amount
	visit.shards = ["tana"]
	visit.from = "tana@1"
	assert_eq(Outing.new("forest", sheet, visit).hero.at, Vector2(53.5, 51.5))
	visit.from = "forest"
	assert_eq(Outing.new("tana@1", sheet, visit).battle.grid.size, 48)
	assert_true(first.steps + second.steps < 60 * 60 * 10, "meno di dieci minuti di gioco")


## Stesso caso, stessa partita.
func test_la_stessa_visita_si_ripete_uguale() -> void:
	var ends: Array = []
	for i: int in 2:
		var visit := Outing.Visit.new()
		visit.today = "2026-06-15"
		visit.dice = SeededRandom.new(5)
		var pilot := Autopilot.new(Outing.new("tana@1", _strong_hero(), visit))
		for step: int in 1500:
			pilot.drive(pilot.outing.battle.foes[0].at)
		ends.append([pilot.outing.hero.at, pilot.outing.sheet.gold, pilot.outing.sheet.xp, pilot.log.size()])
	assert_eq(ends[0], ends[1])
	assert_true((ends[0] as Array)[3] as int > 0)


func _total(pilot: Autopilot, kind: StringName) -> int:
	var sum: int = 0
	for event: OutingEvent in pilot.of(kind):
		sum += event.amount
	return sum
