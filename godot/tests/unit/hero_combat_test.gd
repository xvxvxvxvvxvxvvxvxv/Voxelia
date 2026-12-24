extends TestCase
## Il combattimento dell'eroe, confrontato con i casi misurati sul gioco originale (docs/regole/combattimento.md, §18).

var cases: Dictionary = Arena.measured("combattimento")


## Vero se ogni numero è quello misurato, con la tolleranza delle misure.
func _same(number: int, got: Array) -> void:
	var expected: Array = cases[number] if cases[number] is Array else [cases[number]]
	_compare(got, expected, "caso %d" % number)


func _compare(got: Array, expected: Array, label: String) -> void:
	assert_eq(got.size(), expected.size(), label + ": quanti")
	for i: int in mini(got.size(), expected.size()):
		if expected[i] is Array:
			_compare(got[i] as Array, expected[i] as Array, "%s[%d]" % [label, i])
		elif expected[i] is float:
			assert_almost_eq(float(got[i]), expected[i] as float, 0.0051, "%s[%d]" % [label, i])
		else:
			assert_eq(got[i], expected[i], "%s[%d]" % [label, i])


func test_01_eroe_nuovo() -> void:
	var hero := HeroSheet.newborn()
	var wanted: Dictionary = cases[1]
	_compare([hero.life, hero.attack(), hero.defense(), hero.critical(), hero.xp_needed(), hero.stamina_max(), hero.gold, hero.potions],
		[wanted["vita"], wanted["attacco"], wanted["difesa"], wanted["critico"], wanted["xpPerLivello"], wanted["stamina"], wanted["oro"], wanted["pozioni"]], "caso 1")


func test_02_eroe_di_livello_10() -> void:
	var hero := HeroSheet.newborn()
	hero.level = 10
	var wanted: Dictionary = cases[2]
	_compare([hero.life_max(), hero.attack(), hero.xp_needed(), hero.stamina_max()], [wanted["vita"], wanted["attacco"], wanted["xpPerLivello"], wanted["stamina"]], "caso 2")


func test_03_oggetto_potenziato() -> void:
	var got: Array = []
	for set: Array in [[20, 0, 0], [20, 1, 1], [20, 5, 10], [3, 5, 0]]:
		var item := GearItem.new()
		item.base = set[0]
		item.upgrade = set[1]
		item.mastery = set[2]
		got.append(item.power())
	_same(3, got)


func test_04_05_tiro_del_danno() -> void:
	var got: Array = []
	for luck: float in [0.25, 0.5, 0.75]:
		got.append(CombatRules.roll(100, 1.0, 5, false, LoadedDice.new(luck)).damage)
	_same(4, got)
	got = []
	for luck: float in [0.049, 0.05]:
		var dice := LoadedDice.new(0.5)
		dice.queue = [0.5, luck]
		got.append(CombatRules.roll(100, 1.0, 5, false, dice).damage)
	_same(5, got)


func test_06_09_catene() -> void:
	for entry: Array in [[6, &"swd"], [7, &"dag"], [8, &"ham"], [9, &"gsw"]]:
		var arena := Arena.new(entry[1] as StringName)
		arena.dummy(1.2)
		var got: Array = []
		var landed: int = 0
		arena.hero.press_attack()
		for frame: int in range(1, 90):
			arena.battle.step()
			if arena.count(&"hit") > landed:
				landed += 1
				got.append([frame, arena.of(&"hit")[-1].amount])
				if landed == 3:
					break
			arena.hero.release_attack()
			if arena.hero.blow != null and not arena.hero.has_queued():
				arena.hero.press_attack()
		_same(entry[0] as int, got)


func test_10_colpo_perfetto() -> void:
	var got: Array = []
	for second: int in [5, 10, 40]:
		var arena := Arena.new()
		arena.dummy(1.2)
		arena.hero.press_attack()
		arena.run(second)
		arena.hero.press_attack()
		arena.run(40)
		got.append(arena.amounts(&"hit")[1])
	_same(10, got)


func test_11_la_catena_scade() -> void:
	var got: Array = []
	for wait: int in [36, 42]:
		var arena := Arena.new()
		arena.hero.press_attack()
		while arena.hero.blow != null:
			arena.battle.step()
		arena.run(wait)
		arena.hero.press_attack()
		got.append(arena.hero.blow.step)
	_same(11, got)


func test_12_stamina_della_catena() -> void:
	var arena := Arena.new()
	var got: Array = []
	for i: int in 3:
		arena.hero.press_attack()
		got.append(snappedf(arena.sheet.stamina, 0.001))
		while arena.hero.blow != null:
			arena.battle.step()
	_same(12, got)


func _is_hit(weapon: StringName, distance: float, degrees: float) -> bool:
	var arena := Arena.new(weapon)
	arena.dummy(distance, degrees)
	arena.hero.lock_next() # senza, un nemico fuori portata non verrebbe preso di mira
	if not is_zero_approx(degrees):
		arena.hero.lock = null
		arena.hero.aim_at(Vector2.RIGHT)
	arena.hero.press_attack()
	if not is_zero_approx(degrees):
		arena.hero.blow.direction = Vector2.RIGHT
	arena.hero.step_forward = null
	arena.run(12)
	return arena.count(&"hit") > 0


func test_13_14_portata_e_arco() -> void:
	_same(13, [_is_hit(&"swd", 2.09, 0.0), _is_hit(&"swd", 2.11, 0.0)])
	_same(14, [_is_hit(&"swd", 1.2, 69.0), _is_hit(&"swd", 1.2, 71.0)])


func test_15_fulmine() -> void:
	var arena := Arena.new(&"stf")
	var row: Array[Foe] = [arena.dummy(2), arena.dummy(4), arena.dummy(6), arena.dummy(8)]
	arena.hero.start_blow(2)
	arena.run(20)
	_same(15, row.map(func(foe: Foe) -> int: return 100000 - foe.life))


func test_16_sangue() -> void:
	var arena := Arena.new(&"dag")
	arena.dummy(1.2)
	arena.hero.start_blow(2)
	arena.run(260)
	_same(16, [arena.amounts(&"bleed")[0], arena.count(&"bleed")])


func test_17_corazza_spezzata() -> void:
	var arena := Arena.new(&"axe")
	arena.dummy(1.2)
	arena.hero.start_blow(2)
	arena.run(60)
	arena.hero.start_blow(0)
	arena.run(30)
	_same(17, arena.amounts(&"hit"))


func test_18_il_terzo_colpo_interrompe() -> void:
	var arena := Arena.new()
	var goblin: Foe = arena.foe("goblin", 0.9)
	arena.until(&"windup")
	arena.hero.start_blow(2)
	arena.run(12)
	assert_eq(goblin.is_winding(), cases[18])
	assert_eq(arena.count(&"interrupted"), 1)


func test_19_tenere_premuto() -> void:
	var got: Array = []
	for frames: int in [17, 20, 90]:
		var arena := Arena.new()
		arena.hero.press_attack()
		arena.run(frames)
		arena.hero.release_attack()
		got.append(roundf(arena.hero.stamina_spent))
	_same(19, got)


func test_20_turbine_della_spada() -> void:
	var arena := Arena.new()
	arena.dummy(1.8)
	arena.hero.heavy(1.0)
	var got: Array = []
	for frame: int in range(1, 40):
		var before: int = arena.count(&"hit")
		arena.battle.step()
		if arena.count(&"hit") > before:
			got.append([frame, arena.of(&"hit")[-1].amount])
	_same(20, got)


func test_21_affondo() -> void:
	var arena := Arena.new()
	arena.dummy(2.0)
	var from: Vector2 = arena.hero.at
	arena.hero.lunge()
	var rest: float = arena.hero.lunge_rest
	arena.run(12)
	_same(21, [arena.hero.at.distance_to(from), arena.amounts(&"hit")[0], arena.hero.stamina_spent, rest])


func test_22_23_camminare_e_correre() -> void:
	var arena := Arena.new()
	var from: Vector2 = arena.hero.at
	arena.hero.walk = Vector2(1, -1).normalized()
	arena.run(60)
	_same(22, [arena.hero.at.x - from.x, arena.hero.at.y - from.y])
	arena = Arena.new()
	arena.hero.walk = Vector2.LEFT
	arena.hero.wants_run = true
	arena.run(1)
	from = arena.hero.at
	var spent: float = arena.hero.stamina_spent
	arena.run(60)
	_same(23, [arena.hero.at.distance_to(from), arena.hero.stamina_spent - spent])


func test_24_25_capriola_e_passo_indietro() -> void:
	var arena := Arena.new()
	var from: Vector2 = arena.hero.at
	arena.hero.walk = Vector2.LEFT
	arena.hero.press_dodge()
	arena.run(1)
	from = arena.hero.at
	var got: Array = [0.0, arena.hero.stamina_spent, arena.hero.untouchable, arena.hero.dodge_rest]
	arena.hero.walk = Vector2.ZERO
	for i: int in 21:
		arena.battle.step()
	got[0] = arena.hero.at.distance_to(from)
	_same(24, got)
	arena = Arena.new()
	arena.hero.press_dodge()
	arena.run(1)
	from = arena.hero.at
	got = [0.0, arena.hero.stamina_spent, arena.hero.untouchable]
	arena.run(11)
	got[0] = arena.hero.at.x - from.x
	_same(25, got)


func test_26_senza_fiato() -> void:
	var arena := Arena.new()
	arena.hero.spend(1000.0)
	var frames: int = 0
	while arena.hero.is_breathless:
		arena.battle.step()
		frames += 1
	_same(26, [frames / 60.0])


func test_27_muro() -> void:
	var got: Array = []
	for rolls: bool in [false, true]:
		var arena := Arena.new()
		for y: int in 48:
			arena.battle.grid.put(22, y, TileGrid.Tile.WALL)
		if rolls:
			arena.hero.at.x = 20.24 # la capriola avanza di 0,127 per volta: da qui l'ultimo passo che ci sta finisce dove l'ha misurato l'originale
			arena.hero.walk = Vector2.RIGHT
			arena.hero.press_dodge()
			arena.run(1)
			arena.hero.at.x = 20.24
			arena.hero.walk = Vector2.ZERO
			arena.run(20)
		else:
			arena.hero.walk = Vector2.RIGHT
			arena.run(60)
		got.append(arena.hero.at.x)
	assert_almost_eq(got[0] as float, 21.735, 0.066, "camminando ci si ferma a 0,24 dal muro, meno di un passo")
	assert_true(got[0] <= 21.76 and got[1] > 21.76 and got[1] < 22.0, "con la capriola si arriva più vicini, senza entrare: %s" % str(got))


func test_28_danno_subito() -> void:
	var got: Array = []
	for pair: Array in [[10, 0], [10, 20], [25, 50], [1, 300]]:
		var row: Array = []
		for luck: float in [0.0, 0.5, 0.999999]:
			row.append(CombatRules.taken(pair[0] as float, pair[1] as int, LoadedDice.new(luck)))
		got.append(row)
	_same(28, got)


func test_29_attacco_annunciato() -> void:
	var arena := Arena.new()
	arena.foe("goblin", 0.9)
	arena.until(&"windup")
	var frames: int = arena.until(&"hero_hurt")
	_same(29, [frames / 60.0, arena.amounts(&"hero_hurt")[0], arena.hero.counter > 0.0])


func test_30_schivata_perfetta() -> void:
	var got: Array = []
	for wait: int in [6, 15]:
		var arena := Arena.new()
		arena.foe("goblin", 0.9)
		arena.until(&"windup")
		arena.run(wait)
		arena.hero.walk = Vector2.LEFT
		arena.hero.press_dodge()
		arena.run(1)
		arena.hero.walk = Vector2.ZERO
		arena.run(40 - wait)
		got.append([arena.amounts(&"hero_hurt").reduce(func(a: int, b: int) -> int: return a + b, 0), arena.hero.counter > 0.0])
	_same(30, got)


func test_31_contrattacco() -> void:
	var arena := Arena.new()
	arena.dummy(1.2, 10)
	arena.dummy(1.2, -10)
	arena.hero.counter = 1.6
	arena.hero.press_attack()
	arena.run(10)
	_same(31, arena.amounts(&"hit") + [arena.hero.counter > 0.0])


func test_32_schivata_normale() -> void:
	var arena := Arena.new()
	arena.dummy(1.2)
	arena.hero.untouchable = 0.2
	arena.battle.hurt_hero(10.0)
	var got: Array = [75 - arena.sheet.life, arena.hero.sure_critical]
	arena.hero.press_attack()
	arena.run(10)
	_same(32, got + arena.amounts(&"hit"))


func test_33_parata_del_nemico() -> void:
	var got: Array = []
	for luck: float in [0.17, 0.19]:
		var arena := Arena.new()
		var foe: Foe = arena.dummy(1.2)
		foe.parry_rest = 0.0
		arena.dice.always = luck
		got.append(arena.battle.hurt_foe(foe, 100, false, true))
	_same(33, got)


func test_34_boss_e_corazza() -> void:
	var got: Array = []
	for how: int in 4:
		var arena := Arena.new()
		var boss: Foe = arena.dummy(1.2, 0.0, true)
		if how == 1 or how == 3:
			boss.boss.core_until = 10.0
		if how == 2:
			boss.boss.dazed_until = 10.0
		if how == 3:
			boss.broken_until = 10.0
		got.append(arena.battle.hurt_foe(boss, 101, false, true))
	_same(34, got)


func test_35_pozione() -> void:
	var arena := Arena.new()
	arena.sheet.life = 10
	arena.hero.drink()
	var got: Array = [arena.sheet.life, 0, false]
	while arena.hero.potion_rest > 0.0:
		arena.battle.step()
		got[1] += 1
	arena.sheet.life = 75
	arena.hero.drink()
	got[2] = arena.sheet.potions != 2
	_same(35, got)


func test_36_37_livello_e_maestria() -> void:
	var hero := HeroSheet.newborn()
	var got: Array = []
	for amount: int in [31, 1, 200]:
		hero.gain_xp(amount)
		got.append([hero.level, hero.xp, hero.life])
	_same(36, got)
	_same(37, [0, 1, 2, 9].map(GearItem.hits_for_mastery))


func test_38_blocco_del_bersaglio() -> void:
	var arena := Arena.new()
	var names: Dictionary[Foe, String] = {}
	for entry: Array in [["A", 3.0], ["B", 5.0], ["C", 11.5], ["D", 12.5]]:
		names[arena.dummy(entry[1] as float)] = entry[0]
	var got: Array = []
	for i: int in 5:
		arena.hero.lock_next()
		got.append(names.get(arena.hero.lock, "-"))
	for distance: float in [14.9, 15.1]:
		if arena.hero.lock != null:
			arena.hero.lock.at = arena.hero.at + Vector2(distance, 0)
		arena.run(1)
		got.append(names.get(arena.hero.lock, "-"))
	_same(38, got)


func test_39_morte() -> void:
	var got: Array = []
	for difficulty: int in 3:
		var hero := HeroSheet.newborn()
		hero.difficulty = difficulty
		hero.gold = 101
		hero.life = 0
		hero.fall()
		got.append([hero.gold, hero.life, "town"])
	_same(39, got)


## Nell'originale mentre lo schermo si chiudeva si poteva morire due volte: 100, 85, 72 monete.
func test_si_muore_una_volta_sola() -> void:
	var arena := Arena.new()
	arena.battle.hurt_hero(5000.0)
	arena.battle.hurt_hero(5000.0)
	arena.run(5)
	assert_eq(arena.count(&"hero_died"), 1)


func test_41_fermo_immagine() -> void:
	var got: Array = []
	for entry: Array in [[&"swd", 0], [&"swd", 2], [&"ham", 0], [&"stf", 0]]:
		var arena := Arena.new(entry[0] as StringName)
		arena.dummy(1.2)
		arena.hero.start_blow(entry[1] as int)
		arena.run(20)
		var slows: Array[BattleEvent] = arena.of(&"slow")
		got.append([slows[0].scale, slows[0].seconds] if not slows.is_empty() else [1.0, 0.0])
	_same(41, got)


func test_una_cura_non_toglie_vita() -> void:
	var arena := Arena.new()
	arena.sheet.life = arena.sheet.life_max() + 30
	arena.hero.heal(1)
	assert_eq(arena.sheet.life, arena.sheet.life_max() + 30)


## combattimento.md §4: senza fiato non ci sono né colpi né caricati, e intanto il fiato torna.
func test_senza_fiato_tenere_premuto_non_carica() -> void:
	var arena := Arena.new()
	arena.hero.spend(1000.0)
	arena.hero.press_attack()
	arena.run(300)
	assert_eq([arena.count(&"charge_start"), arena.count(&"tired")], [0, 1])
	assert_true(arena.sheet.stamina > 50.0, "la stamina è tornata: %.0f" % arena.sheet.stamina)
	arena.hero.release_attack()
	assert_eq(arena.count(&"heavy"), 0)


func test_chi_cade_smette_di_colpire() -> void:
	for weapon: StringName in [&"swd", &"ham", &"bow", &"stf"]:
		var arena := Arena.new(weapon)
		arena.dummy(1.2)
		arena.hero.press_attack()
		arena.hero.heavy(1.0)
		arena.hero.start_blow(0)
		arena.battle.hurt_hero(5000.0)
		var before: int = arena.count(&"hit")
		arena.run(120)
		assert_eq(arena.count(&"hit"), before, str(weapon))


## combattimento.md §16: nell'originale lo stato di questi caricati passa con un colpo da zero, quindi vale 1 a battito.
func test_il_caricato_che_scatta_fa_sanguinare_di_uno() -> void:
	for weapon: StringName in [&"dag", &"kat"]:
		var arena := Arena.new(weapon)
		var foe: Foe = arena.dummy(2.0)
		arena.hero.heavy(1.0)
		arena.run(30)
		var after_blow: int = foe.life
		var beats: int = arena.count(&"state")
		assert_true(beats > 0, "%s non fa sanguinare" % weapon)
		arena.run(300)
		assert_true(after_blow - foe.life in range(1, 12), "%s: il sangue toglie %d" % [weapon, after_blow - foe.life])
