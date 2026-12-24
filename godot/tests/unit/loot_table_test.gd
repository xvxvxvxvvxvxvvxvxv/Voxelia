extends TestCase
## Il bottino: gli stessi numeri misurati sul gioco originale (docs/regole/nemici.md, §6 e §9).

const NAMES: Array[String] = ["facile", "normale", "difficile", "incubo"]

var cases: Dictionary = Arena.measured("nemici")


func _case(id: String) -> Dictionary:
	return cases[id]


## Il più piccolo e il più grande di tanti tiri.
func _range(count: int, roll: Callable) -> Array:
	var low: float = INF
	var high: float = -INF
	for i: int in count:
		var value: float = roll.call()
		low = minf(low, value)
		high = maxf(high, value)
	return [low, high]


func test_rarita() -> void:
	var loot := LootTable.new(SeededRandom.new(31))
	for at_least: int in 3:
		var counts: Array[int] = [0, 0, 0, 0]
		for i: int in 30000:
			counts[loot.gear(4, at_least).rarity] += 1
		var wanted: Array = _case("rarita")["almeno%d" % at_least]
		for rarity: int in 4:
			assert_almost_eq(counts[rarity] / 300.0, wanted[rarity] as float, 0.9, "almeno %d, rarità %d" % [at_least, rarity])


func test_valori() -> void:
	var loot := LootTable.new(SeededRandom.new(32))
	var slots: Dictionary[String, StringName] = {"arma": GearItem.WEAPON, "elmo": GearItem.HELMET, "corazza": GearItem.ARMOR}
	for key: String in slots:
		var low: Array = [INF, INF, INF, INF]
		var high: Array = [-INF, -INF, -INF, -INF]
		for i: int in 16000:
			var item: GearItem = loot.gear(4, i % 4, slots[key])
			assert(item.slot == slots[key])
			if item.blend == &"":
				low[item.rarity] = minf(low[item.rarity] as float, item.base)
				high[item.rarity] = maxf(high[item.rarity] as float, item.base)
		for rarity: int in 4:
			assert_eq([low[rarity], high[rarity]], _case("valori")[key][rarity], "%s, rarità %d" % [key, rarity])


func test_i_nomi_hanno_la_forma_giusta() -> void:
	for entry: Array in [["w", "Mannaia di Grugnak", "axe"], ["w", "Clava del Troll", "ham"], ["w", "Stocco d'Acciaio", "stc"],
			["w", "Ascia bipenne", "bip"], ["w", "Ascia delle Rune", "axe"], ["w", "Lancia draconica", "drl"], ["w", "Spada", "swd"], ["h", "Celata", "helm"],
			["h", "Cappuccio dell'Occhio", "hocc"], ["h", "Corona", "crn"], ["c", "Giaco", "mail"], ["c", "Tunica", "robe"], ["s", "Scudo torre", "tor"], ["s", "Pavese", "pav"]]:
		assert_eq(GearItem.type_of(StringName(entry[0] as String), entry[1] as String), StringName(entry[2] as String), entry[1] as String)


func test_i_nomi_si_traducono_tutti() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	var loot := LootTable.new(SeededRandom.new(33))
	var missing: Dictionary[String, bool] = {}
	var blends: int = 0
	var elements: int = 0
	for i: int in 6000:
		var item: GearItem = loot.gear(5, i % 4)
		blends += 1 if item.blend != &"" else 0
		elements += 1 if item.element != &"" else 0
		if english.get_message(item.name).is_empty():
			missing[item.name] = true
	assert_empty(missing.keys())
	assert_true(blends > 100, "chimere: %d" % blends)
	assert_true(elements > 300, "armi con un elemento: %d" % elements)


func test_i_pezzi_di_fazione_tengono_il_loro_nome() -> void:
	assert_eq(LootTable._full_name("Toga del Collegio", 3), "Toga del Collegio")
	assert_eq(LootTable._full_name("Lancia draconica", 3), "Lancia draconica")
	assert_eq(LootTable._full_name("Lancia draconica", 1), "Lancia draconica d'Acciaio")
	assert_eq(LootTable._full_name("Spada", 0), "Spada")


## Con i dadi truccati si segue la ricetta a mano: arma leggendaria di livello 4, di fuoco, chimera.
func test_la_ricetta_di_un_pezzo() -> void:
	var dice := LoadedDice.new()
	dice.queue = [0.02, 0.5, 0.01, 0.0, 0.5, 0.1, 0.0, 0.1, 0.0, 0.0, 0.0, 0.0]
	var item: GearItem = LootTable.new(dice).gear(4, 0, GearItem.WEAPON)
	# 13 × 2,8 × 1 = 36,4 → 36; pugnale; critico a metà fra 2 e 10
	assert_eq([item.rarity, item.type, item.critical], [3, &"dag", 6])
	assert_eq([item.element, item.element_level], [&"fuoco", 3])
	assert_eq([item.blend, item.base], [&"swd", 39], "la chimera vale l'8% in più")
	assert_eq(item.price, roundi((36 * 5 * 1.2 + 60) * 1.25))
	assert_eq(item.name, "Pugnale-spada della Chimera")
	assert_eq(dice.queue.size(), 0)


func test_unici_dei_boss() -> void:
	var loot := LootTable.new(LoadedDice.new())
	var club: GearItem = loot.unique_of("troll", 3)
	assert_eq([club.name, club.base, club.critical, club.rarity, club.type, club.price], ["Clava del Troll", 42, 4, 3, &"ham", 252])
	assert_eq(loot.unique_of("re_goblin", 5).base, 55)
	assert_eq(float(loot.unique_of("re_goblin", FoeSetting.new("tana@2", 8, 1, 1).level).base), _case("resa")["mannaia"])
	assert_eq(loot.unique_of("nessuno", 5).rarity, 3)
	assert_eq(loot.unique_of("faraone", 5).life, 75, "la vita di un unico cresce col livello")


func test_bauli() -> void:
	var loot := LootTable.new(SeededRandom.new(33))
	for entry: Array in [["forest", "forest", false], ["forest_ricco", "forest", true], ["tana@1", "tana@1", false], ["tana@2", "tana@2", false], ["tana@2_ricco", "tana@2", true]]:
		var level: int = FoeSetting.new(entry[1] as String, 1, 1, 1).level
		var got: Array = _range(400, func() -> float: return loot.chest_gold(level, entry[2] as bool))
		assert_eq(got, _case("bauli")[entry[0]], entry[0] as String)
	var sizes: Dictionary[int, bool] = {}
	for i: int in 200:
		sizes[loot.chest(4, false).size()] = true
	var rich: Array[GearItem] = loot.chest(4, true)
	assert_eq([sizes.size(), sizes.has(1), sizes.has(2), rich.size()], [2, true, true, 3])
	for i: int in 200:
		if loot.chest(4, true).any(func(item: GearItem) -> bool: return item.rarity < 1):
			fail("un baule ricco non ha mai pezzi comuni")


func test_oro() -> void:
	var loot := LootTable.new(SeededRandom.new(29))
	for entry: Array in [["goblin_foresta", "forest", "goblin", false], ["goblin_tana@1", "tana@1", "goblin", false], ["goblin_tana@2", "tana@2", "goblin", false],
			["campione_tana@1", "tana@1", "goblin", true], ["troll", "forest", "troll", false]]:
		var setting := FoeSetting.new(entry[1] as String, 1, 1, 1)
		var foe: Foe = setting.make(entry[2] as String)
		foe.is_champion = entry[3]
		var got: Array = _range(12000 if foe.is_champion else 1500, func() -> float: return loot.spoils(foe, setting.level, 1).gold)
		assert_eq(got, _case("oro")[entry[0]], entry[0] as String)


func test_quanti_oggetti_per_difficolta() -> void:
	var loot := LootTable.new(SeededRandom.new(30))
	var goblin: Foe = FoeSetting.new("forest", 1, 1, 1).make("goblin")
	for difficulty: int in 4:
		var found: int = 0
		for i: int in 8000:
			found += loot.spoils(goblin, 3, difficulty).gear.size()
		assert_almost_eq(found / 8000.0, _case("oggetti-difficolta")[NAMES[difficulty]] as float, 0.03, NAMES[difficulty])


func test_pozioni_ed_essenze() -> void:
	var loot := LootTable.new(SeededRandom.new(34))
	var goblin: Foe = FoeSetting.new("tana@1", 1, 1, 1).make("goblin")
	var potions: int = 0
	var essences: Array[int] = [0, 0]
	for i: int in 16000:
		goblin.is_champion = i % 2 == 1
		var got: LootTable.Spoils = loot.spoils(goblin, 4, 1)
		potions += got.potions
		essences[i % 2] += got.essences
		if goblin.is_champion and not got.gear.any(func(item: GearItem) -> bool: return item.rarity >= 1):
			fail("un Campione lascia sempre un pezzo raro o meglio")
			return
	assert_almost_eq(potions / 16000.0, 0.08, 0.01)
	assert_almost_eq(essences[0] / 8000.0, 0.28, 0.02)
	assert_almost_eq(essences[1] / 8000.0, 0.6, 0.02)
	assert_eq(loot.spoils(goblin, 4, 1).element, &"terra")
	var king: Foe = FoeSetting.new("tana@2", 1, 1, 1).make("re_goblin")
	assert_eq(_range(300, func() -> float: return loot.spoils(king, 5, 1).essences), [4.0, 7.0])


func test_esperienza_di_notte_e_per_difficolta() -> void:
	var loot := LootTable.new(LoadedDice.new())
	var goblin: Foe = FoeSetting.new("forest", 1, 1, 1).make("goblin")
	assert_eq([loot.spoils(goblin, 3, 1).xp, loot.spoils(goblin, 3, 1, 0, true).xp], [19, 23])
	assert_eq([loot.spoils(goblin, 3, 0).xp, loot.spoils(goblin, 3, 2).xp, loot.spoils(goblin, 3, 3).xp], [24, 23, 29])


func test_l_oro_cresce_a_ogni_corsa() -> void:
	var loot := LootTable.new(LoadedDice.new(0.999))
	var goblin: Foe = FoeSetting.new("tana@1", 1, 1, 1).make("goblin")
	assert_eq([loot.spoils(goblin, 4, 1).gold, loot.spoils(goblin, 4, 1, 2).gold], [18, 27])


func test_terra_smossa() -> void:
	var loot := LootTable.new(SeededRandom.new(28))
	assert_eq(loot.dig(0.364, 1).potions, 1)
	assert_eq(loot.dig(0.5, 1).potions, 2)
	assert_eq(loot.dig(0.1, 3).item.rarity, 3)
	assert_true(loot.dig(0.2, 3).item.rarity >= 2 and loot.dig(0.25, 3).item.rarity >= 1)
	assert_eq(loot.dig(0.7045508367009461, 3).gold, 89, "(15 + 45·r)·1,9")
	assert_true(loot.dig(0.01, 3).item.rarity == 3, "la grotta segreta non c'è ancora: lì sotto c'è un tesoro")


func test_un_oggetto_si_salva_intero() -> void:
	var loot := LootTable.new(SeededRandom.new(9))
	for i: int in 200:
		var item: GearItem = loot.gear(6, 2)
		item.mastery = 3
		item.mastery_hits = 7
		item.locked = i % 2 == 0
		var text: String = JSON.stringify(GearRecord.to_data(item))
		var back: GearItem = GearRecord.from_data(JSON.parse_string(text))
		if GearRecord.to_data(back) != GearRecord.to_data(item):
			fail("%s diventa %s" % [text, GearRecord.to_data(back)])
			return
	assert_eq(GearRecord.from_data({"slot": "h", "name": "Elmo"}).element_level, 1, "i campi che mancano restano quelli di un oggetto nuovo")


## Ogni maledizione alza oro ed esperienza della sua parte.
func test_il_bottino_di_chi_e_maledetto() -> void:
	var loot := LootTable.new(LoadedDice.new(0.999))
	var goblin: Foe = FoeSetting.new("tana@1", 1, 1, 1).make("goblin")
	var plain: LootTable.Spoils = loot.spoils(goblin, 4, 1)
	var bonus: float = Curse.bonus_of([Curse.SWIFT, Curse.THIRST])
	var cursed: LootTable.Spoils = loot.spoils(goblin, 4, 1, 0, false, bonus)
	assert_true(bonus > 0.0)
	assert_eq([cursed.xp, cursed.gold], [roundi(plain.xp * (1.0 + bonus)), plain.gold + roundi(plain.gold * bonus)])
	assert_eq(Curse.bonus_of([]), 0.0)
