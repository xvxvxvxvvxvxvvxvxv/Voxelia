extends WindowCase
## Comprare e vendere come farebbe una persona, da tastiera, dal controller e col mouse.

const SPOTS: Dictionary[StringName, String] = {
	Shop.UGO: "personaggi/ugo_town", Shop.BORIN: "personaggi/borin_in_smith", Shop.MIRA: "personaggi/mira_in_alch", Shop.ULRICO: "personaggi/cacciatore_in_capanna",
}

var market: Market
var window: ShopWindow


func before_each() -> void:
	await super()
	journey.swear()
	journey.hero.gold = 50000
	market = Market.new(journey.clock, journey.hero)


func _visit(keeper: StringName) -> void:
	var luck := func(level: int, at_least: int, slot: StringName, luck_dice: SeededRandom) -> GearItem: return LootTable.new(luck_dice).gear(level, at_least, slot)
	window = ShopWindow.new(Shop.new(keeper, market, luck, SeededRandom.new(4)), journey, stack, GameTables.table("personaggi", "NPCS")[keeper]["n"] as String)
	stack.open(window)
	await create_tween().tween_interval(0.45).finished


func _item(title: String, rarity: int = 0, price: int = 30) -> GearItem:
	var item := GearItem.new()
	item.name = title
	item.type = &"swd"
	item.base = 4
	item.rarity = rarity
	item.price = price
	journey.hero.backpack.items.append(item)
	return item


## Con le frecce fino alla merce di un tipo.
func _reach(kind: StringName) -> void:
	var is_there := func(_here: Control) -> bool: return window.tray.has_focus() and window.tray.current() != null and (window.tray.current().source as Shop.Offer).kind == kind
	for move: Callable in [right, down, left, up, right]:
		if await walk(move, is_there, 6):
			return
	fail("non si arriva a «%s»" % kind)


func _buy_from_borin() -> void:
	await _visit(Shop.BORIN)
	var good: Good = window.tray.current()
	assert_true(window.tray.has_focus(), "si comincia dalla merce")
	var gold: int = journey.hero.gold
	await confirm()
	assert_true(good.item in journey.hero.backpack.items, "la spada è nello zaino")
	assert_eq(journey.hero.gold, gold - good.price)
	assert_true(window.tray.current().is_sold, "sul banco resta il timbro «Venduto»")
	assert_eq(focus(), window.second_button as Control, "si è già su «Equipaggia»")
	await up()
	assert_true(window.tray.has_focus() and window.tray.picked == 0, "risalendo si torna alla cosa comprata")
	await right()
	await left()
	assert_false(window.second_button.visible, "guardando altro la scheda torna alla merce")
	await confirm()
	assert_eq(journey.hero.gold, gold - good.price, "quello che è venduto non si compra due volte")
	await _reach(Shop.STOCK)
	await right()
	await confirm()
	await confirm()
	assert_eq(journey.hero.backpack.worn.get(&"h"), window.tray.current().item, "comprato e indossato con due colpi")
	assert_true(window.tray.has_focus(), "e si torna alla merce")
	await _reach(Shop.TOOL)
	await confirm()
	assert_true(window.shop.has_pickaxe)
	await _reach(Shop.FORGE)
	await confirm()
	assert_true(stack.top() is AskWindow, "la forgia chiede quale pezzo")
	await down()
	await confirm()
	assert_eq(stack.top(), window as GameWindow)
	assert_eq(focus(), window.second_button as Control)
	assert_eq(journey.hero.backpack.items.back().slot, &"h", "la seconda risposta è l'elmo")
	assert_true(focus() != null and window.is_ancestor_of(focus()), "dopo la domanda si torna al banco")
	await back()
	assert_false(stack.is_open())


func test_comprare_da_borin_da_tastiera() -> void:
	await _buy_from_borin()


func test_comprare_da_borin_dal_controller() -> void:
	is_pad = true
	await _buy_from_borin()


func _sell_to_borin() -> void:
	var sword: GearItem = _item("Spada", 2, 90)
	var kept: GearItem = _item("Ascia", 2, 70)
	kept.locked = true
	await _visit(Shop.BORIN)
	var gold: int = journey.hero.gold
	await _press(KEY_PAGEDOWN, JOY_BUTTON_RIGHT_SHOULDER)
	assert_eq(window.mode, ShopWindow.SELL)
	assert_true(window.tray.has_focus())
	assert_eq(window.tray.goods.size(), 2)
	assert_true(await walk(right, func(_here: Control) -> bool: return window.tray.current().item == sword, 3) or await walk(left, func(_here: Control) -> bool: return window.tray.current().item == sword, 3))
	await confirm()
	assert_eq(journey.hero.gold, gold + 90)
	assert_eq(journey.hero.backpack.items, [kept] as Array[GearItem])
	assert_true(window.tray.has_focus(), "il focus passa a quello che resta")
	await confirm()
	assert_eq(journey.hero.backpack.items.size(), 1, "un pezzo bloccato non si vende")
	assert_true(await walk(down, func(here: Control) -> bool: return here == window.second_button), "si può sbloccare")
	await confirm()
	assert_false(kept.locked)
	window.tray.grab()
	await confirm()
	assert_empty(journey.hero.backpack.items)
	assert_eq(focus(), window.close_button as Control, "a zaino vuoto resta «Chiudi»")
	await _press(KEY_PAGEUP, JOY_BUTTON_LEFT_SHOULDER)
	assert_eq(window.mode, ShopWindow.BUY)


func test_vendere_a_borin_da_tastiera() -> void:
	await _sell_to_borin()


func test_vendere_a_borin_dal_controller() -> void:
	is_pad = true
	await _sell_to_borin()


func _sell_everything() -> void:
	for i: int in 30:
		_item("Coltello %d" % i, 0 if i < 20 else 1, 10)
	await _visit(Shop.UGO)
	window.show_mode(ShopWindow.SELL)
	await wait_frames(2)
	assert_true(await walk(down, func(here: Control) -> bool: return here == window.commons_button), "dopo le file di vaschette ci sono i comandi in fondo")
	var gold: int = journey.hero.gold
	await confirm()
	assert_eq(journey.hero.gold, gold + 200, "i venti comuni")
	assert_eq(window.tray.goods.size(), 10)
	assert_true(await walk(down, func(here: Control) -> bool: return here == window.all_button))
	await confirm()
	assert_true(stack.top() is AskWindow, "vendere tutto chiede conferma")
	await confirm()
	assert_eq(journey.hero.backpack.items.size(), 10, "si parte dalla risposta prudente")
	assert_eq(focus(), window.all_button as Control, "e si torna da dove si era")
	await confirm()
	await left()
	await confirm()
	assert_empty(journey.hero.backpack.items)
	assert_eq(journey.hero.gold, gold + 300)
	assert_true(focus() != null and window.is_ancestor_of(focus()))


func test_vendere_tutto_da_tastiera() -> void:
	await _sell_everything()


func test_vendere_tutto_dal_controller() -> void:
	is_pad = true
	await _sell_everything()


func _visit_mira() -> void:
	await _visit(Shop.MIRA)
	assert_eq(window.tray.goods.size(), 2, "le pozioni: gli elisir arrivano quando il combattimento li conosce")
	var potions: int = journey.hero.potions
	await confirm()
	await confirm()
	assert_eq(journey.hero.potions, potions + 2, "di pozioni se ne compra quante se ne vuole")
	await right()
	await confirm()
	assert_eq(journey.hero.potions, potions + 7)
	journey.hero.gold = 3
	window._refresh()
	await confirm()
	assert_eq([journey.hero.gold, journey.hero.potions], [3, potions + 7], "senza monete non si compra")
	assert_eq(window._said.text, "Oro insufficiente")


func test_mira_da_tastiera() -> void:
	await _visit_mira()


func test_mira_dal_controller() -> void:
	is_pad = true
	await _visit_mira()


func _visit_ulrico() -> void:
	journey.herbs.assign({"legna": 5, "mela": 2})
	await _visit(Shop.ULRICO)
	var gold: int = journey.hero.gold
	var each: int = window.tray.current().price
	assert_true(await walk(down, func(here: Control) -> bool: return here == window.second_button), "«Vendine uno»")
	await confirm()
	assert_eq(journey.hero.gold, gold + each)
	window.tray.grab()
	await confirm()
	await confirm()
	assert_eq([journey.herbs.get("legna", 0), journey.herbs.get("mela", 0)], [0, 0])
	assert_eq(window.tray.current(), null)
	assert_true(focus() != null, "anche a mani vuote qualcosa ha il focus")


func test_ulrico_da_tastiera() -> void:
	await _visit_ulrico()


func test_ulrico_dal_controller() -> void:
	is_pad = true
	await _visit_ulrico()


## Col mouse un clic guarda e basta: si compra col bottone o con due clic.
func test_col_mouse() -> void:
	await _visit(Shop.UGO)
	var gold: int = journey.hero.gold
	await hand.click(window.tray.wells[1])
	assert_eq(window.tray.picked, 1)
	assert_eq(journey.hero.gold, gold, "un clic non compra")
	await hand.click(window.main_button)
	assert_eq(journey.hero.gold, gold - window.tray.goods[1].price)
	await hand.click(window._tab_buttons[ShopWindow.SELL])
	assert_eq(window.mode, ShopWindow.SELL)
	await hand.click(window.close_button)
	assert_false(stack.is_open())


func test_zaino_pieno() -> void:
	for i: int in journey.hero.backpack.capacity:
		_item("Sasso %d" % i)
	await _visit(Shop.BORIN)
	var gold: int = journey.hero.gold
	await confirm()
	assert_eq(journey.hero.gold, gold)
	assert_eq(window._said.text, "Zaino pieno: libera un posto prima di comprare")


## A mezzanotte la merce cambia sotto gli occhi, e la finestra lo dice.
func test_a_mezzanotte() -> void:
	await _visit(Shop.UGO)
	var before: String = window.tray.goods[0].item.name + str(window.tray.goods[0].price)
	journey.clock.step(1000.0)
	await wait_frames(2)
	assert_true(window.tray.goods[0].item.name + str(window.tray.goods[0].price) != before)
	assert_true(window._said.visible)


## Con le scritte più grandi, in inglese, su ogni banco: niente esce dallo schermo e niente si copre.
func test_ci_sta_tutto() -> void:
	journey.herbs.assign({"legna": 14, "mela": 6, "lunare": 3})
	_item("Mannaia di Grugnak", 3, 1234).life = 20
	root.theme = ThemeScaler.scaled(WorkshopTheme.make(), PlayerSettings.MAX_TEXT_SCALE)
	var problems: Array[String] = []
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for keeper: StringName in SPOTS:
			await _visit(keeper)
			for mode: StringName in ShopWindow.MODES[keeper]:
				window.show_mode(mode)
				for i: int in window.tray.goods.size():
					window.tray.picked = i
					window.tray.grab()
					await wait_frames(2)
					var where: String = "%s, %s, %s, %d" % [language, keeper, mode, i]
					for cut: String in crowded(window):
						problems.append(where + ": " + cut)
			window.leave()
	assert_empty(problems)


## La domanda «che pezzo vuoi?» resta aperta oltre la mezzanotte: non si paga un prezzo che non si è visto.
func test_a_mezzanotte_la_forgia_non_cambia_prezzo_di_nascosto() -> void:
	await _visit(Shop.BORIN)
	journey.hero.gold = 100000
	await _reach(Shop.FORGE)
	await confirm()
	assert_true(stack.top() is AskWindow)
	journey.clock.step(1000.0)
	await wait_frames(2)
	await confirm()
	assert_eq(stack.top(), window as GameWindow)
	assert_eq([journey.hero.gold, journey.hero.backpack.items.size()], [100000, 0])
	assert_eq(window._said.text, tr(Shop.CHANGED))
