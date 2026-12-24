extends WindowCase
## I mestieri del regno chiesti parlando, con tasti e pulsanti veri: dalla conversazione alla bottega e ritorno, la forgia, la stanza, il baule.

var desk: ServiceDesk
var told: Array[String] = []
## Quante volte si è detto di salvare.
var saves: Array[int] = []


func before_each() -> void:
	await super()
	told.clear()
	saves.clear()
	journey.swear()
	journey.hero.gold = 20000
	_open_desk()


func _open_desk() -> void:
	desk = ServiceDesk.new(journey, stack, SeededRandom.new(6))
	desk.told.connect(func(text: String) -> void: told.append(text))
	desk.changed.connect(func() -> void: saves.append(saves.size()))


func _meet(who: String, model: String = "personaggi/borin_in_smith") -> TalkWindow:
	var talking: Conversation = talk(who)
	desk.attend(talking)
	var window := TalkWindow.new(talking, model)
	stack.open(window)
	await wait_frames(3)
	return window


func _pick(kind: StringName) -> void:
	var window := stack.top() as TalkWindow
	if window.is_saying():
		await confirm()
	var is_there := func(here: Control) -> bool: return here is TalkChoice and (here as TalkChoice).option.kind == kind
	if not await walk(down, is_there) and not await walk(up, is_there):
		fail("non si arriva a «%s»" % kind)
		return
	await confirm()
	await wait_frames(2)


func _offered(who: String) -> Array[StringName]:
	var talking: Conversation = talk(who)
	desk.attend(talking)
	var kinds: Array[StringName] = []
	for option: TalkOption in talking.options:
		if option.kind in Conversation.SERVICES:
			kinds.append(option.kind)
	return kinds


# ---------------------------------------------------------------- dalla conversazione alla bottega
func _trade_with_borin() -> void:
	var talking: TalkWindow = await _meet("borin")
	await _pick(&"smith")
	var stall := stack.top() as ShopWindow
	assert_true(stall != null, "si apre la bottega")
	assert_true(stall.portrait != null, "con la faccia di chi si aveva davanti")
	var good: Good = stall.tray.current()
	await confirm()
	assert_true(good.item in journey.hero.backpack.items)
	await _press(KEY_PAGEDOWN, JOY_BUTTON_RIGHT_SHOULDER)
	var coins: int = journey.hero.gold
	await confirm()
	assert_eq(journey.hero.gold, coins + good.item.price, "rivenduta")
	assert_eq(saves.size(), 2)
	await back()
	assert_eq(stack.top(), talking as GameWindow, "chiusa la bottega si torna a parlare")
	assert_eq((focus() as TalkChoice).option.kind, &"smith", "sulla stessa scelta")
	await _pick(&"goodbye")
	assert_false(stack.is_open())
	# La vetrina di oggi si ricorda, anche dopo aver salvato e ricaricato e con un livello in più.
	follow(Journey.from_data(JSON.parse_string(JSON.stringify(journey.to_data()))))
	journey.hero.level += 1
	_open_desk()
	var again: Array[Shop.Offer] = desk.shop_of(Shop.BORIN).offers()
	assert_true(again.any(func(offer: Shop.Offer) -> bool: return offer.kind == Shop.STOCK and offer.is_sold), "la spada resta venduta")


func test_bottega_da_tastiera() -> void:
	await _trade_with_borin()


func test_bottega_dal_controller() -> void:
	is_pad = true
	await _trade_with_borin()


func test_la_vetrina_ricaricata_e_la_stessa() -> void:
	var before: Array = desk.shop_of(Shop.BORIN).offers().map(_describe)
	await _meet("borin")
	await _pick(&"smith")
	follow(Journey.from_data(JSON.parse_string(JSON.stringify(journey.to_data()))))
	_open_desk()
	assert_eq(desk.shop_of(Shop.BORIN).offers().map(_describe), before)


static func _describe(offer: Shop.Offer) -> Array:
	return [offer.key, offer.price, offer.item.name if offer.item != null else "", offer.item.power() if offer.item != null else 0]


func test_piccone_e_zaino_restano() -> void:
	journey.hero.gold = 100000
	var shop: Shop = desk.shop_of(Shop.BORIN)
	for offer: Shop.Offer in shop.offers():
		if offer.kind in [Shop.TOOL, Shop.BAG]:
			assert_eq(shop.buy(offer), "")
	assert_eq(journey.bag, 1)
	assert_eq(journey.hero.backpack.capacity, Journey.PLAIN_BAG + int(GameTables.list("oggetti", "BAGS")[1]["s"]), "una volta sola")
	follow(Journey.from_data(JSON.parse_string(JSON.stringify(journey.to_data()))))
	_open_desk()
	assert_true(desk.shop_of(Shop.BORIN).has_pickaxe)
	assert_eq(journey.bag, 1)


# ---------------------------------------------------------------- la forgia
func _improve() -> void:
	journey.hero.gold = 100000
	var sword: GearItem = journey.hero.backpack.worn[&"w"]
	await _meet("borin")
	await _pick(&"upgrade")
	var anvil := stack.top() as ForgeWindow
	assert_true(anvil != null, "si apre l'incudine")
	var cost: int = desk.services.upgrade_price(sword)
	await confirm()
	assert_eq([sword.upgrade, journey.hero.gold], [1, 100000 - cost])
	assert_eq(anvil._cubes[0].size(), 1, "un cubetto in più")
	for i: int in 4:
		assert_true(focus() != null and anvil.is_ancestor_of(focus()))
		await confirm()
	assert_eq(sword.upgrade, 5)
	var gold: int = journey.hero.gold
	assert_false(anvil.main_button.visible, "oltre non si va")
	await confirm()
	assert_eq([sword.upgrade, journey.hero.gold], [5, gold])
	await right()
	assert_true(anvil.tray.current().item == null, "l'elmo non c'è")
	await confirm()
	assert_eq(journey.hero.gold, gold)
	await back()
	await back()
	assert_false(stack.is_open())
	assert_eq(saves.size(), 5)


func test_potenziare_da_tastiera() -> void:
	await _improve()


func test_potenziare_dal_controller() -> void:
	is_pad = true
	await _improve()


# ---------------------------------------------------------------- la stanza e il baule
func _rent_and_store() -> void:
	var talking: TalkWindow = await _meet("portiere")
	var cost: int = desk.services.room_price()
	assert_eq(talking.conversation.option(&"motel").cost, cost, "il prezzo di oggi")
	await _pick(&"motel")
	assert_eq(journey.hero.gold, 20000 - cost)
	assert_true(journey.room > 0)
	assert_true(talking.conversation.line.text().contains("La stanza %d è tua" % journey.room))
	assert_true(talking.conversation.option(&"motel") == null)
	await back()
	var things: Array[GearItem] = []
	for i: int in 20:
		var item := GearItem.new()
		item.name = "Coltello %d" % i
		things.append(item)
	journey.hero.backpack.items.assign(things)
	desk.open_stash()
	await wait_frames(3)
	var window := stack.top() as StashWindow
	assert_true(window.pack.has_focus(), "il baule è vuoto: si comincia dallo zaino")
	assert_true(await walk(down, func(_here: Control) -> bool: return window.pack.picked >= 16, 4), "si scorre fino all'ultima fila")
	var last: GearItem = window.pack.current().item
	await confirm()
	assert_eq(journey.stash, [last] as Array[GearItem])
	assert_eq(journey.hero.backpack.items.size(), 19)
	assert_true(window.pack.has_focus(), "si può continuare")
	await confirm()
	await _press(KEY_PAGEDOWN, JOY_BUTTON_RIGHT_SHOULDER)
	assert_true(window.chest.has_focus())
	await confirm()
	await confirm()
	assert_empty(journey.stash)
	assert_true(window.pack.has_focus(), "vuotato il baule si torna allo zaino")
	assert_eq(journey.hero.backpack.items.size(), 20)
	assert_true(await walk(down, func(here: Control) -> bool: return here == window.main_button, 6), "ci si arriva anche col bottone")
	await confirm()
	assert_eq(journey.stash.size(), 1)
	var before: int = saves.size()
	await back()
	assert_false(stack.is_open())
	assert_eq(saves.size(), before + 1, "chiudendo si salva")


func test_stanza_e_baule_da_tastiera() -> void:
	await _rent_and_store()


func test_stanza_e_baule_dal_controller() -> void:
	is_pad = true
	await _rent_and_store()


func test_baule_e_zaino_pieni() -> void:
	journey.room = 2
	for i: int in Services.STASH_SIZE:
		journey.stash.append(GearItem.new())
	for i: int in journey.hero.backpack.capacity:
		journey.hero.backpack.items.append(GearItem.new())
	desk.open_stash()
	await wait_frames(3)
	var window := stack.top() as StashWindow
	await confirm()
	assert_eq(window._refusal, "Zaino pieno")
	await _press(KEY_PAGEDOWN, JOY_BUTTON_RIGHT_SHOULDER)
	await confirm()
	assert_eq(window._refusal, "Il baule è pieno (40/40)")
	assert_eq([journey.stash.size(), journey.hero.backpack.items.size()], [40, 24])


func test_col_mouse_nel_baule() -> void:
	journey.room = 2
	var knife := GearItem.new()
	journey.stash.append(knife)
	desk.open_stash()
	await create_tween().tween_interval(0.45).finished
	var window := stack.top() as StashWindow
	await hand.click(window.chest.wells[0])
	assert_eq(journey.stash.size(), 1, "un clic guarda soltanto")
	await hand.click(window.main_button)
	assert_eq(journey.hero.backpack.items, [knife] as Array[GearItem])


func test_il_letto() -> void:
	journey.room = 2
	desk.sleep()
	assert_eq(told, ["Non hai sonno: si può dormire solo quando fuori è buio."] as Array[String])
	journey.clock.step(840.0)
	journey.hero.life = 3
	desk.sleep()
	assert_eq(told[1], "Buongiorno! Hai dormito fino al mattino e recuperato tutta la vita.")
	assert_eq([journey.clock.text(), journey.hero.life], ["07:00", journey.hero.life_max()])
	assert_eq(saves.size(), 1)


# ---------------------------------------------------------------- cure, e quello che non si può
func test_cura_e_riposo() -> void:
	journey.hero.life = 5
	var talking: TalkWindow = await _meet("lia")
	await _pick(&"heal")
	assert_eq(journey.hero.life, journey.hero.life_max())
	assert_eq(talking.conversation.line.text(), "La Luce ti ristora completamente.")
	await back()
	journey.hero.life = 5
	await _meet("gilda")
	await _pick(&"inn")
	assert_eq([journey.hero.life, journey.hero.gold], [journey.hero.life_max(), 19990])
	await back()
	journey.hero.gold = 4
	talking = await _meet("gilda")
	assert_false(talking.conversation.option(&"inn").is_enabled, "senza monete non si dorme")
	assert_eq(talking.conversation.option(&"inn").note.text(), "Ti mancano 6 monete")


func test_solo_quello_che_funziona() -> void:
	assert_eq(_offered("borin"), [&"smith", &"upgrade"] as Array[StringName])
	assert_empty(_offered("dino"), "le tecniche in combattimento non ci sono ancora")
	assert_empty(_offered("lino"), "nessuno suona")
	assert_empty(_offered("saggio"), "nessuno apre il diario")
	desk.teaches = true
	desk.song_wanted.connect(func() -> void: told.append("canzone"))
	desk.journal_wanted.connect(func() -> void: told.append("diario"))
	assert_eq(_offered("dino").size(), GameTables.list("combattimento", "SKL").size())
	for row: Array in [["lino", &"song"], ["saggio", &"journal"]]:
		var talking: Conversation = talk(row[0])
		desk.attend(talking)
		talking.choose(talking.option(row[1]))
	assert_eq(told, ["canzone", "diario"] as Array[String])


func test_una_lezione() -> void:
	desk.teaches = true
	journey.hero.level = 40
	var talking: Conversation = talk("dino")
	desk.attend(talking)
	var lesson: TalkOption = talking.option(&"learn")
	var cost: int = desk.market.price("skl_" + lesson.id, Journey.skill(lesson.id)["c"] as float)
	assert_eq(lesson.cost, cost)
	talking.choose(lesson)
	assert_eq([journey.skills, journey.hero.gold], [[lesson.id] as Array[String], 20000 - cost])
	assert_true(talking.line.text().begins_with("Tecnica imparata: "), talking.line.text())
	assert_false(talking.option(&"learn", lesson.id).is_enabled)


## Una conversazione finita non resta in memoria: chi la serve non la tiene viva.
func test_niente_resta_appeso() -> void:
	var talking: Conversation = talk("borin")
	desk.attend(talking)
	var trace: WeakRef = weakref(talking)
	talking = null
	assert_true(trace.get_ref() == null)
	var old_desk: WeakRef = weakref(desk)
	desk = null
	assert_true(old_desk.get_ref() == null, "e nemmeno il banco")


func test_ci_sta_tutto() -> void:
	journey.room = 6
	for i: int in 20:
		var item := GearItem.new()
		item.name = "Mannaia di Grugnak"
		item.critical = 5
		item.life = 12
		journey.stash.append(item)
		journey.hero.backpack.items.append(item.duplicate())
	root.theme = ThemeScaler.scaled(WorkshopTheme.make(), PlayerSettings.MAX_TEXT_SCALE)
	var problems: Array[String] = []
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for one: StallWindow in [StashWindow.new(desk.services, journey), ForgeWindow.new(desk.services, journey, "Fabbro Borin")] as Array[StallWindow]:
			stack.open(one)
			await create_tween().tween_interval(0.45).finished
			problems.append_array(crowded(one))
			one.leave()
	assert_empty(problems)


# ---------------------------------------------------------------- passa la mezzanotte
## Un minuto prima di un giorno in cui il prezzo di [param key] cambia.
func _before_midnight(price: Callable) -> void:
	for day: int in range(2, 30):
		journey.clock.minutes = day * 1440.0 - 1.0
		var today: int = price.call()
		journey.clock.minutes = day * 1440.0
		if price.call() != today:
			journey.clock.minutes = day * 1440.0 - 1.0
			return
	fail("il prezzo non cambia mai")


func _pass_midnight() -> void:
	journey.clock.step(3.0)
	await wait_frames(2)


func test_a_mezzanotte_l_incudine_dice_il_prezzo_nuovo() -> void:
	var sword: GearItem = journey.hero.backpack.worn[&"w"]
	sword.base = 100
	_before_midnight(func() -> int: return desk.services.upgrade_price(sword))
	await _meet("borin")
	await _pick(&"upgrade")
	var anvil := stack.top() as ForgeWindow
	await _pass_midnight()
	var wanted: String = PriceMark.grouped(desk.services.upgrade_price(sword))
	var shown: Array = anvil.card.find_children("*", "Label", true, false).map(func(one: Label) -> String: return one.text)
	assert_true(wanted in shown, "%s non è in %s" % [wanted, shown])
	assert_true(anvil._said.visible, "e lo dice")


func test_a_mezzanotte_chi_affitta_dice_il_prezzo_nuovo() -> void:
	_before_midnight(func() -> int: return desk.services.room_price())
	var talking: TalkWindow = await _meet("portiere")
	await _pass_midnight()
	assert_eq(talking.conversation.option(&"motel").cost, desk.services.room_price())
