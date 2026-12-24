class_name ShopWindow
extends StallWindow
## La bottega di un mercante: che cosa vende oggi e a quanto, e che cosa compra da noi. I conti li fa [Shop].

## Si è comprato o venduto: conviene salvare.
signal traded

const BUY: StringName = &"buy"
const SELL: StringName = &"sell"
const HARVEST: StringName = &"harvest"
## Che cosa si fa da ognuno, e com'è fatto il suo vassoio: colonne, file, ingrandimento.
const MODES: Dictionary[StringName, Array] = {Shop.UGO: [BUY, SELL], Shop.BORIN: [BUY, SELL], Shop.MIRA: [BUY], Shop.ULRICO: [HARVEST]}
const MODELS: Dictionary[StringName, String] = {Shop.MYSTERY: "merce/sorpresa", Shop.TOOL: "merce/piccone"}
const TRAY_TOP: float = 176.0

var shop: Shop
var mode: StringName
var tray: GoodsTray
var stack: WindowStack
## La merce che il gioco non sa ancora usare non si mostra: chi sa fare gli elisir la rimette.
var withheld: Array[StringName] = [Shop.ELIXIR]
var main_button: Button
var second_button: Button
var commons_button: Button
var all_button: Button
var _tab_buttons: Dictionary[StringName, Button] = {}
## Il pezzo appena comprato: finché si resta lì la scheda mostra lui e offre di indossarlo.
var _fresh: GearItem
var _fresh_place: int = -1


func _init(where: Shop, whose: Journey, windows: WindowStack, who: String, model_name: String = "", heading: String = "") -> void:
	super(whose, who, model_name, heading if not heading.is_empty() else "shop.name." + where.keeper)
	shop = where
	stack = windows
	mode = (MODES.get(shop.keeper, [HARVEST]) as Array)[0]


func _stock_up() -> void:
	main_button = card.add_action(&"Primary", _use_picked)
	second_button = card.add_action(&"Button", _use_second)
	commons_button = add_foot(&"Button", _sell_commons)
	all_button = add_foot(&"Quiet", _ask_sell_all)
	var modes: Array = MODES.get(shop.keeper, [HARVEST])
	if modes.size() > 1:
		var before := InputGlyph.new(&"tab_previous", 38.0)
		before.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tabs.add_child(before)
		for one: StringName in modes:
			var tab := Button.new()
			tab.text = "shop.tab_" + one
			tab.custom_minimum_size.x = 150.0
			tab.pressed.connect(show_mode.bind(one))
			tabs.add_child(tab)
			_tab_buttons[one] = tab
		var after := InputGlyph.new(&"tab_next", 38.0)
		after.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tabs.add_child(after)
	else:
		tabs.hide()
	shop.restocked.connect(_on_restocked)
	say("")
	_build_tray()


func _on_leave() -> void:
	shop.restocked.disconnect(_on_restocked)


func show_mode(which: StringName) -> void:
	if which == mode:
		return
	mode = which
	_fresh = null
	_build_tray()
	_refresh()
	if not tray.grab():
		_tab_buttons[mode].grab_focus()


## Il vassoio è grande quanto serve: quattro pozioni in un vassoio da diciotto sembrerebbero un negozio vuoto.
func _build_tray() -> void:
	counter.clear()
	var many: int = _goods().size()
	var top: float = TRAY_TOP if tabs.visible else TRAY_TOP - 40.0
	var plan: Vector2i = Vector2i(6, 3) if many > 12 or mode != BUY else (Vector2i(6, 2) if many > 10 else (Vector2i(5, 2) if many > 4 else Vector2i(maxi(2, many), 1)))
	tray = GoodsTray.new(plan.x, plan.y)
	var ratio: float = minf(892.0 / (tray.measure().x * GoodsCounter.UNIT), (570.0 if plan.y > 1 else 340.0) / (tray.measure().y * GoodsCounter.UNIT))
	var full: Vector2 = tray.measure() * GoodsCounter.UNIT * ratio
	add_tray(tray, Vector2((BENCH.x - full.x) * 0.5, top + (570.0 - full.y) * 0.5), ratio)
	tray.chosen.connect(_describe)
	tray.used.connect(_use)


# ---------------------------------------------------------------- che cosa c'è sul banco
func _goods() -> Array[Good]:
	match mode:
		SELL:
			return _to_sell()
		HARVEST:
			return _gathered()
	var list: Array[Good] = []
	var has_forge: Array[int] = []
	for offer: Shop.Offer in shop.offers():
		if offer.kind in withheld:
			continue
		# Le forge sono otto, uguali a due a due: sul banco ce n'è una per rarità, e il pezzo si sceglie dopo.
		if offer.kind == Shop.FORGE:
			if offer.rarity in has_forge:
				continue
			has_forge.append(offer.rarity)
		list.append(_offered(offer))
	return _in_sets(list) if shop.keeper == Shop.BORIN else list


## Da Borin i due set stanno uno sotto l'altro, pezzo sotto pezzo, e a destra il resto.
func _in_sets(list: Array[Good]) -> Array[Good]:
	var pieces: Array[Good] = list.filter(func(good: Good) -> bool: return (good.source as Shop.Offer).kind == Shop.STOCK)
	var rest: Array[Good] = list.filter(func(good: Good) -> bool: return (good.source as Shop.Offer).kind != Shop.STOCK)
	if pieces.size() != 8:
		return list
	# Prima le forge, che ci sono sempre: comprando il piccone o lo zaino le altre cose non si spostano.
	rest.sort_custom(func(a: Good, b: Good) -> bool: return (a.source as Shop.Offer).kind == Shop.FORGE and (b.source as Shop.Offer).kind != Shop.FORGE)
	var sorted: Array[Good] = []
	sorted.append_array(pieces.slice(0, 4))
	sorted.append_array(rest.slice(0, 2))
	sorted.append_array(pieces.slice(4))
	sorted.append_array(rest.slice(2))
	return sorted


func _offered(offer: Shop.Offer) -> Good:
	var good := Good.new()
	if offer.item != null:
		good = Good.of(offer.item, hero.backpack.gain(offer.item))
	else:
		good.title = offer.title
		match offer.kind:
			Shop.POTION:
				good.model = "merce/pozioni" if offer.count > 1 else "merce/pozione"
			Shop.ELIXIR:
				good.model = "merce/elisir_forza" if offer.boost == &"attack" else "merce/elisir_pietra"
			Shop.BAG:
				good.model = "eroe/zaino_%d" % offer.count
			Shop.FORGE:
				good.model = "merce/forgia_%d" % offer.rarity
			_:
				good.model = MODELS[offer.kind]
	good.price = offer.price
	good.is_enough = hero.gold >= offer.price
	good.is_sold = offer.is_sold
	good.is_deal = offer.is_deal
	good.change = offer.change
	good.source = offer
	return good


func _to_sell() -> Array[Good]:
	var list: Array[Good] = []
	for item: GearItem in hero.backpack.shown(&"", Backpack.Order.NEWEST):
		var good := Good.of(item, hero.backpack.gain(item))
		good.price = item.price if Shop.can_sell(item) else -1
		list.append(good)
	return list


func _gathered() -> Array[Good]:
	var list: Array[Good] = []
	for offer: Shop.Offer in shop.harvest(journey.herbs):
		var good := Good.new()
		good.title = offer.title
		good.model = "merce/raccolto_" + offer.key.trim_prefix("s_")
		good.count = offer.count
		good.is_income = true
		good.price = offer.price
		good.change = offer.change
		good.source = offer
		list.append(good)
	return list


# ---------------------------------------------------------------- che cosa si legge
func _refresh() -> void:
	for one: StringName in _tab_buttons:
		_tab_buttons[one].theme_type_variation = &"TabOn" if one == mode else &"Tab"
	var had_focus: bool = tray.has_focus() or get_viewport().gui_get_focus_owner() == null
	tray.lay(_goods())
	if had_focus and not tray.grab():
		_take_focus()
	var commons: Array[GearItem] = hero.backpack.items.filter(func(item: GearItem) -> bool: return item.rarity == 0 and Shop.can_sell(item))
	commons_button.visible = mode == SELL and not commons.is_empty()
	commons_button.text = "%s · %s" % [tr("Vendi tutti i comuni"), PriceMark.grouped(_worth(commons))]
	all_button.visible = mode == SELL and hero.backpack.items.any(Shop.can_sell)
	all_button.text = tr("shop.sell_all_yes")
	tell_news(_news_of_today())


static func _worth(items: Array[GearItem]) -> int:
	return items.reduce(func(sum: int, item: GearItem) -> int: return sum + item.price, 0)


func _news_of_today() -> Array[String]:
	if mode == HARVEST:
		return [tr("shop.harvest_note")]
	var lines: Array[String] = []
	match shop.market.mood():
		Market.Mood.SALE:
			lines.append(tr("shop.sale"))
		Market.Mood.RISE:
			lines.append(tr("shop.rise"))
	var gap: int = shop.market.average_change()
	lines.append(tr("shop.dearer" if gap > 1 else ("shop.cheaper" if gap < -1 else "Prezzi simili a ieri.")).format([absi(gap)]))
	return lines


func _describe(good: Good) -> void:
	if tray.picked != _fresh_place:
		_fresh = null
	card.wipe()
	main_button.visible = good != null
	main_button.theme_type_variation = &"Primary"
	second_button.visible = false
	if good == null:
		card.add_note(tr("shop.nothing_gathered" if mode == HARVEST else "shop.nothing_to_sell"), WorkshopTheme.INK)
		return
	if _fresh != null and _fresh in hero.backpack.items and mode == BUY:
		_describe_item(_fresh)
		main_button.visible = false
		second_button.visible = true
		second_button.text = "Equipaggia"
		return
	if good.item != null:
		_describe_item(good.item)
	else:
		card.add_title(good.name())
	match mode:
		BUY:
			_describe_offer(good, good.source as Shop.Offer)
		SELL:
			_describe_sale(good.item)
		HARVEST:
			var offer: Shop.Offer = good.source
			card.add_note(tr("shop.you_have").format([offer.count]), WorkshopTheme.INK)
			_describe_trend(good)
			card.set_price(offer.price * offer.count, true)
			main_button.text = "shop.sell_these" if offer.count > 1 else "shop.sell"
			second_button.visible = offer.count > 1
			second_button.text = "%s · %d" % [tr("shop.sell_one"), offer.price]


func _describe_item(item: GearItem) -> void:
	card.add_title(item.title())
	card.add_kind(item)
	card.add_comparison(item, hero.backpack)


func _describe_offer(good: Good, offer: Shop.Offer) -> void:
	var level: int = hero.level
	match offer.kind:
		Shop.POTION:
			card.add_note(tr("shop.potion_note").format([roundi(HeroFighter.POTION_HEAL * 100.0), hero.potions]), WorkshopTheme.INK)
		Shop.MYSTERY:
			card.add_note(tr("shop.mystery_note").format([level + 2]), WorkshopTheme.INK)
		Shop.TOOL:
			card.add_note(tr("shop.pickaxe_note"), WorkshopTheme.INK)
		Shop.FORGE:
			card.add_note(tr("shop.forge_note").format([level + 1, tr(Rarity.NAMES[offer.rarity]).to_lower()]), WorkshopTheme.INK)
		Shop.BAG:
			var bags: Array = GameTables.list("oggetti", "BAGS")
			var more: int = roundi((bags[offer.count]["s"] as float) - (bags[offer.count - 1]["s"] as float))
			card.add_note(tr("shop.bag_note").format([hero.backpack.capacity, hero.backpack.capacity + more]), WorkshopTheme.INK)
	if good.is_sold:
		card.add_note(tr("shop.sold_out"), WorkshopInterface.BAD)
		main_button.visible = false
		return
	_describe_trend(good)
	card.set_price(offer.price, good.is_enough)
	if not good.is_enough:
		card.add_note(tr("shop.short_of").format([PriceMark.grouped(offer.price - hero.gold)]), PriceMark.POOR)
	main_button.theme_type_variation = &"Primary" if good.is_enough else &"Button"
	main_button.text = "shop.forge" if offer.kind == Shop.FORGE else "shop.buy"


func _describe_trend(good: Good) -> void:
	if good.is_deal:
		card.add_note(tr("shop.deal"), Color("8a5a10"), &"star")
	if good.change != 0:
		card.add_note(tr("shop.up" if good.change > 0 else "shop.down").format([absi(good.change)]), good.change_tone())


func _describe_sale(item: GearItem) -> void:
	if Shop.can_sell(item):
		card.set_price(item.price, true)
		main_button.text = "shop.sell"
		return
	main_button.visible = false
	card.add_note(tr("shop.arena_item" if item.arena else "shop.locked"), WorkshopTheme.SOFT_INK, &"lock")
	second_button.visible = not item.arena
	second_button.text = "bag.unlock"


# ---------------------------------------------------------------- comprare e vendere
func _use_picked() -> void:
	if tray.current() != null:
		_use(tray.current())


func _use(good: Good) -> void:
	match mode:
		BUY:
			var offer: Shop.Offer = good.source
			if _fresh != null:
				# Premere ancora mette via il pezzo nuovo: per comprarne un altro ci vuole un altro colpo.
				_fresh = null
				_describe(good)
			elif offer.kind == Shop.FORGE and not good.is_sold:
				_ask_forge(offer)
			else:
				_buy(offer)
		SELL:
			if Shop.can_sell(good.item):
				var name_sold: String = good.item.title()
				var coins: int = shop.sell(good.item)
				_done(tr("shop.sold_one").format([name_sold, coins]))
			else:
				say(tr("shop.arena_item" if good.item.arena else "shop.locked"), true)
		HARVEST:
			_sell_harvest(good, -1)


func _use_second() -> void:
	if mode == BUY and _fresh != null:
		var worn: GearItem = _fresh
		_fresh = null
		tray.grab()
		hero.backpack.wear(worn)
		_done("")
	elif mode == HARVEST:
		_sell_harvest(tray.current(), 1)
	elif mode == SELL:
		hero.backpack.toggle_lock(tray.current().item)
		main_button.grab_focus.call_deferred()
		_done("")


func _sell_harvest(good: Good, count: int) -> void:
	var coins: int = shop.sell_harvest(journey.herbs, (good.source as Shop.Offer).key.trim_prefix("s_"), count)
	_done(tr("shop.sold_one").format([good.name(), coins]))


func _buy(offer: Shop.Offer) -> void:
	var found: Array[GearItem] = []
	var catch := func(_offer: Shop.Offer, item: GearItem) -> void: found.append(item)
	shop.bought.connect(catch)
	var refusal: String = shop.buy(offer)
	shop.bought.disconnect(catch)
	if not refusal.is_empty():
		say(tr(refusal), true)
		_refresh()
		return
	_fresh = found[0]
	_fresh_place = tray.picked
	var key: String = {Shop.MYSTERY: "shop.opened", Shop.FORGE: "shop.forged"}.get(offer.kind, "shop.bought")
	_done(tr(key).format([_fresh.title() if _fresh != null else tr(offer.title)]))
	# Dalla merce alla scheda si scende passando su altre cose, e il pezzo nuovo sparirebbe: ci si trova già su «Equipaggia».
	if _fresh != null:
		second_button.grab_focus()


func _done(text: String) -> void:
	say(text)
	_refresh()
	traded.emit()


## Le quattro forge di una rarità costano uguale: cambia solo il pezzo.
func _ask_forge(offer: Shop.Offer) -> void:
	if hero.gold < offer.price:
		say(tr(Shop.NO_GOLD), true)
		return
	var names: PackedStringArray = []
	for slot: StringName in GearItem.SLOTS:
		names.append(ArtInterface.SLOT_NAMES[slot])
	names.append("shop.forge_no")
	var question := AskWindow.new("shop.forge_ask", tr("shop.forge_text").format([PriceMark.grouped(offer.price), tr(Rarity.NAMES[offer.rarity]).to_lower()]), names)
	question.answered.connect(func(index: int) -> void:
		if index < 0 or index >= GearItem.SLOTS.size():
			return
		for one: Shop.Offer in shop.offers():
			if one.kind == Shop.FORGE and one.rarity == offer.rarity and one.slot == GearItem.SLOTS[index]:
				if one.stamp != offer.stamp or one.price != offer.price:
					# È passata la mezzanotte mentre si sceglieva: il prezzo che si è letto non c'è più.
					say(tr(Shop.CHANGED), true)
					_refresh()
				else:
					_buy(one)
				return)
	stack.open(question)


func _sell_commons() -> void:
	_sold_many(func() -> int: return shop.sell_commons())


func _ask_sell_all() -> void:
	var gone: Array[GearItem] = hero.backpack.items.filter(Shop.can_sell)
	var question := AskWindow.new("shop.sell_all_ask", tr("shop.sell_all_text").format([gone.size(), PriceMark.grouped(_worth(gone))]), ["shop.sell_all_yes", "shop.sell_all_no"], 1)
	question.answered.connect(func(index: int) -> void:
		if index == 0:
			_sold_many(func() -> int: return shop.sell_all()))
	stack.open(question)


func _sold_many(sale: Callable) -> void:
	var before: int = hero.backpack.items.size()
	var coins: int = sale.call()
	# Il bottone premuto può sparire: il focus torna alla merce prima che lo faccia.
	if not tray.grab():
		_take_focus()
	_done(tr("shop.sold_many").format([before - hero.backpack.items.size(), PriceMark.grouped(coins)]))


func _on_restocked() -> void:
	say(tr("shop.changed"))
	_fresh = null
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if _is_leaving or _tab_buttons.is_empty():
		return
	if event.is_action_pressed(&"tab_next") or event.is_action_pressed(&"tab_previous"):
		get_viewport().set_input_as_handled()
		var modes: Array = MODES[shop.keeper]
		show_mode(modes[(modes.find(mode) + 1) % modes.size()] as StringName)
