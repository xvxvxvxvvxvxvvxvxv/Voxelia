extends TestCase
## Zaino e scheda dell'eroe: gli stessi numeri e le stesse scelte dell'originale.
## L'eroe d'esempio e i numeri attesi li ha calcolati il gioco originale (data/world/sample_hero.json).

var hero: HeroSheet
var bag: Backpack
var truth: Dictionary


func before_each() -> void:
	hero = HeroSheet.sample()
	bag = hero.backpack
	truth = JSON.parse_string(FileAccess.get_file_as_string(HeroSheet.SAMPLE))


func test_i_numeri_dell_eroe_sono_quelli_dell_originale() -> void:
	assert_eq(hero.attack(), 130)
	assert_eq(hero.defense(), 66)
	assert_eq(hero.critical(), 12)
	assert_eq(hero.life_max(), 303)
	assert_eq(hero.xp_needed(), 2274)


func test_la_potenza_di_ogni_oggetto_e_quella_dell_originale() -> void:
	var expected: Array = (truth.backpack as Array).map(func(item: Dictionary) -> int: return item.power)
	assert_eq(bag.items.map(func(item: GearItem) -> int: return item.power()), expected)
	assert_eq(bag.worn[&"w"].power(), 98)


func test_il_nome_dice_quanto_e_potenziato() -> void:
	var before: String = TranslationServer.get_locale()
	TranslationServer.set_locale("it")
	assert_eq(bag.worn[&"w"].title(), "Spada del Drago +2")
	assert_eq(bag.items[0].title(), "Elmo")
	TranslationServer.set_locale("en")
	assert_eq(bag.worn[&"w"].title(), "Dragon Sword +2")
	TranslationServer.set_locale(before)


func test_quanto_si_guadagna_rispetto_a_quello_che_si_indossa() -> void:
	assert_eq(bag.gain(_named("Mannaia di Grugnak")), 2)
	assert_eq(bag.gain(_named("Falce")), -65)
	assert_eq(bag.gain(_named("Elmo")), 19, "senza elmo addosso tutto è un guadagno")
	assert_eq(bag.gain(bag.worn[&"w"]), 0, "quello che si indossa non è né meglio né peggio")


func test_filtri_e_ordine() -> void:
	assert_eq(bag.shown(&"", Backpack.Order.NEWEST)[0].name, "Martello d'Acciaio", "l'ultimo preso sta davanti")
	assert_eq(_names(bag.shown(&"h", Backpack.Order.POWER)), ["Elmo del Campione", "Corona del Drago", "Cappuccio d'Acciaio", "Elmo"])
	assert_eq(_names(bag.shown(&"s", Backpack.Order.NEWEST)), ["Pavese d'Acciaio", "Brocchiere"])
	assert_eq(_names(bag.shown(&"", Backpack.Order.RARITY)).slice(0, 3), ["Elmo del Campione", "Mannaia di Grugnak", "Corona del Drago"])
	assert_eq(_names(bag.shown(&"", Backpack.Order.VALUE)).slice(0, 2), ["Mannaia di Grugnak", "Ascia delle Rune"])
	assert_eq(_names(bag.shown(&"", Backpack.Order.KIND)).slice(5, 8), ["Falce", "Elmo del Campione", "Corona del Drago"])


func test_indossare_scambia_con_quello_addosso() -> void:
	var sword: GearItem = bag.worn[&"w"]
	var axe: GearItem = _named("Mannaia di Grugnak")
	bag.wear(axe)
	assert_eq(bag.worn[&"w"], axe)
	assert_eq(bag.items.size(), 14)
	assert_eq(bag.items[-1], sword, "quello tolto finisce in fondo, come il più recente")
	bag.wear(_named("Elmo"))
	assert_eq(bag.items.size(), 13, "un posto vuoto addosso libera un posto nello zaino")


func test_equipaggia_i_migliori() -> void:
	assert_eq(bag.wear_best(), 3)
	assert_eq(_names([bag.worn[&"w"], bag.worn[&"h"], bag.worn[&"c"], bag.worn[&"s"]]),
			["Mannaia di Grugnak", "Elmo del Campione", "Tunica delle Rune", "Scudo delle Rune"])
	assert_eq(bag.wear_best(), 0, "la seconda volta non c'è niente da cambiare")


func test_togliere_serve_un_posto_libero() -> void:
	bag.capacity = 14
	assert_false(bag.take_off(&"c"), "zaino pieno")
	bag.capacity = 24
	assert_true(bag.take_off(&"c"))
	assert_eq(bag.worn.get(&"c"), null)
	assert_eq(bag.items[-1].name, "Corazza d'Acciaio")


func test_ogni_cambio_si_annuncia() -> void:
	var told: Array[int] = [0]
	bag.changed.connect(func() -> void: told[0] += 1)
	bag.wear(_named("Elmo"))
	bag.toggle_lock(_named("Lancia d'Acciaio"))
	assert_eq(told[0], 2)
	assert_true(_named("Lancia d'Acciaio").locked)


func test_ogni_oggetto_ha_il_suo_modello() -> void:
	for item: GearItem in bag.items + (bag.worn.values() as Array[GearItem]):
		if item != null:
			assert_true(ResourceLoader.exists(VoxelModel.path_of(item.model_name())), item.model_name())


## Le armi dei capi si riconoscono dal nome, addosso e nello zaino.
func test_le_armi_dei_capi_hanno_il_loro_modello() -> void:
	for boss: Array in [["Mannaia di Grugnak", &"axe", "re_goblin"], ["Clava del Troll", &"ham", "troll"]]:
		var item := GearItem.new()
		item.name = boss[0]
		item.type = boss[1]
		item.rarity = 3
		assert_eq(item.shape(), boss[2])
		assert_eq(item.model_name(), "oggetti/%s_3" % boss[2])
	var plain := GearItem.new()
	plain.name = "Ascia di Ferro"
	plain.type = &"axe"
	assert_eq(plain.model_name(), "oggetti/axe_0")


func _named(wanted: String) -> GearItem:
	for item: GearItem in bag.items:
		if item.name == wanted:
			return item
	fail("manca «%s»" % wanted)
	return null


func _names(items: Array[GearItem]) -> Array:
	return items.map(func(item: GearItem) -> String: return item.name)


## Come il recalc() dell'originale: chi toglie un pezzo che dà vita non si tiene i punti in più.
func test_la_vita_non_resta_sopra_il_massimo() -> void:
	var fresh: HeroSheet = HeroSheet.newborn()
	var helmet := GearItem.new()
	helmet.slot = GearItem.HELMET
	helmet.name = "Elmo"
	helmet.life = 40
	fresh.backpack.wear(helmet)
	fresh.life = fresh.life_max()
	assert_eq(fresh.life, 115)
	fresh.backpack.take_off(GearItem.HELMET)
	assert_eq([fresh.life, fresh.life_max()], [75, 75])


## Regola della 7.10 dell'originale: chi toglie un'arma resta con il pugnale di base, e quello non si toglie.
func test_senza_arma_non_si_resta() -> void:
	var fresh: HeroSheet = HeroSheet.newborn()
	assert_false(fresh.backpack.take_off(GearItem.WEAPON), "il pugnale di base non si toglie")
	assert_eq(fresh.backpack.items.size(), 0)
	var sword := GearItem.new()
	sword.slot = GearItem.WEAPON
	sword.name = "Spada"
	sword.base = 9
	fresh.backpack.wear(sword)
	fresh.backpack.items.clear()
	assert_true(fresh.backpack.take_off(GearItem.WEAPON))
	assert_true(Backpack.is_basic(fresh.backpack.worn[GearItem.WEAPON]))
	assert_eq(fresh.backpack.items, [sword] as Array[GearItem])
	assert_eq(HeroSheet.from_data(fresh.to_data()).backpack.items.size(), 1, "ricaricando non nascono pugnali")
