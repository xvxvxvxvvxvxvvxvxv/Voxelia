extends TestCase
## Che cosa vendono i mercanti, e che cosa succede comprando e vendendo (docs/regole/mondo.md, §11).

var hero: HeroSheet
var clock: WorldClock
var market: Market
var maker: StockMaker


func before_each() -> void:
	hero = HeroSheet.newborn()
	hero.gold = 100000
	clock = WorldClock.at(1, 10.0)
	market = Market.new(clock, hero)
	maker = StockMaker.new()


func _shop(keeper: StringName, gear: Callable = maker.gear) -> Shop:
	return Shop.new(keeper, market, gear, SeededRandom.new(7))


static func _of(shop: Shop, kind: StringName) -> Array:
	return shop.offers().filter(func(offer: Shop.Offer) -> bool: return offer.kind == kind)


static func _prices(offers: Array) -> Array:
	return offers.map(func(offer: Shop.Offer) -> int: return offer.price)


static func _item(rarity: int, price: int) -> GearItem:
	var item := GearItem.new()
	item.rarity = rarity
	item.price = price
	return item


# --- la vetrina

## Gli stessi pezzi dell'originale costano quello che costavano: Ugo e Borin, in tre momenti diversi.
func test_merce_misurata() -> void:
	for row: Dictionary in StockMaker.measures("stock"):
		hero.level = roundi(row["level"] as float)
		market.stage = roundi(row["stage"] as float)
		clock.minutes = WorldClock.at(roundi(row["day"] as float), 10.0).minutes
		var items: Array = row["items"]
		var offers: Array = _of(_shop(StringName(row["id"] as String), StockMaker.replay(items)), Shop.STOCK)
		var where: String = "%s, livello %d" % [row["id"], hero.level]
		assert_eq(_prices(offers), items.map(func(one: Array) -> int: return roundi(one[7] as float)), where)
		if row["id"] == "borin":
			assert_eq(offers.map(func(offer: Shop.Offer) -> String: return offer.item.name), items.map(func(one: Array) -> String: return one[6]), where)


## I sei prezzi di Ugo scritti nelle regole: 179, 68, 56, 71, 145, 56. Il quinto pezzo lì era senza elemento.
func test_merce_ugo() -> void:
	var items: Array = [["w", 1, 14, 70], ["h", 0, 6, 30], ["c", 0, 6, 30], ["s", 0, 5, 25], ["w", 1, 14, 70], ["h", 0, 5, 25]]
	assert_eq(_prices(_of(_shop(Shop.UGO, StockMaker.replay(items)), Shop.STOCK)), [179, 68, 56, 71, 145, 56])


func test_che_cosa_chiede_ugo() -> void:
	_shop(Shop.UGO).offers()
	assert_eq(maker.asked, [[2, 1, &"w"], [2, 0, &"h"], [2, 0, &"c"], [2, 0, &"s"], [2, 0, &"w"], [2, 0, &"h"]] as Array[Array])


func test_che_cosa_chiede_borin() -> void:
	var offers: Array = _of(_shop(Shop.BORIN), Shop.STOCK)
	assert_eq(maker.asked, [[4, 1, &"w"], [4, 1, &"h"], [4, 1, &"c"], [4, 1, &"s"], [5, 2, &"w"], [5, 2, &"h"], [5, 2, &"c"], [5, 2, &"s"]] as Array[Array])
	assert_eq(offers.map(func(offer: Shop.Offer) -> String: return offer.item.name), ["Spada del Grifone", "Elmo del Grifone", "Corazza del Grifone",
		"Scudo del Grifone", "Spada dell'Aquila (epico)", "Elmo dell'Aquila (epico)", "Corazza dell'Aquila (epico)", "Scudo dell'Aquila (epico)"])
	assert_eq(offers.map(func(offer: Shop.Offer) -> StringName: return offer.item.type), [&"swd", &"helm", &"plate", &"kite", &"swd", &"helm", &"plate", &"kite"])


## Tutti i nomi dei set hanno la loro traduzione, in ogni giorno del giro.
func test_i_set_si_traducono() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	var missing: Array = []
	for day: int in range(1, 10):
		clock.minutes = WorldClock.at(day, 10.0).minutes
		for offer: Shop.Offer in _of(_shop(Shop.BORIN), Shop.STOCK):
			if english.get_message(offer.item.name) == &"":
				missing.append(offer.item.name)
	assert_empty(missing)


func test_la_vetrina_e_sempre_la_stessa() -> void:
	var look: Callable = func(shop: Shop) -> Array: return _of(shop, Shop.STOCK).map(func(offer: Shop.Offer) -> Array: return [offer.item.base, offer.item.rarity, offer.price])
	var morning: Array = look.call(_shop(Shop.UGO))
	clock.step(300.0)
	assert_eq(look.call(_shop(Shop.UGO)), morning, "la sera, da un altro negozio con lo stesso seme")
	clock.minutes = WorldClock.at(2, 0.0).minutes
	assert_true(look.call(_shop(Shop.UGO)) != morning, "il giorno dopo")


func test_la_vetrina_cambia_ogni_tre_livelli() -> void:
	var shop: Shop = _shop(Shop.UGO)
	var first: GearItem = (_of(shop, Shop.STOCK)[0] as Shop.Offer).item
	hero.level = 2
	assert_true(first == (_of(shop, Shop.STOCK)[0] as Shop.Offer).item, "stesso pezzo")
	assert_eq(maker.asked.size(), 6, "la merce non si rifà a ogni sguardo")
	hero.level = 3
	assert_false(first == (_of(shop, Shop.STOCK)[0] as Shop.Offer).item, "merce nuova")


# --- comprare

func test_un_pezzo_comprato_resta_venduto_fino_a_domani() -> void:
	var shop: Shop = _shop(Shop.UGO)
	var offer: Shop.Offer = _of(shop, Shop.STOCK)[1]
	hero.gold = offer.price
	var heard: Array = []
	shop.bought.connect(func(what: Shop.Offer, item: GearItem) -> void: heard.append([what.kind, item]))
	assert_eq(shop.buy(offer), "")
	assert_eq([hero.gold, hero.backpack.items], [0, [offer.item] as Array[GearItem]])
	assert_eq(heard, [[Shop.STOCK, offer.item]])
	hero.gold = 100000
	assert_true((_of(shop, Shop.STOCK)[1] as Shop.Offer).is_sold)
	assert_eq(shop.buy(_of(shop, Shop.STOCK)[1] as Shop.Offer), Shop.SOLD)
	assert_eq(shop.buy(offer), Shop.SOLD, "anche con la vecchia pagina")
	assert_eq(hero.backpack.items.size(), 1)
	clock.step(1440.0)
	assert_false((_of(shop, Shop.STOCK)[1] as Shop.Offer).is_sold)
	assert_empty(shop.sold_out)


## Con il negozio aperto passa la mezzanotte: la merce che si vede non c'è più, e non si paga un'altra cosa.
func test_a_mezzanotte_con_il_negozio_aperto() -> void:
	var shop: Shop = _shop(Shop.UGO)
	var changes: Array[int] = [0]
	shop.restocked.connect(func() -> void: changes[0] += 1)
	clock.minutes = 1439.5
	var old: Shop.Offer = shop.offers()[0]
	clock.step(1.0)
	assert_eq(changes[0], 1)
	assert_eq(shop.buy(old), Shop.CHANGED)
	assert_eq(hero.gold, 100000)


func test_senza_oro_e_senza_posto() -> void:
	var shop: Shop = _shop(Shop.UGO)
	var offer: Shop.Offer = shop.offers()[0]
	hero.gold = offer.price - 1
	assert_eq(shop.buy(offer), "Oro insufficiente")
	for i: int in hero.backpack.capacity:
		hero.backpack.items.append(_item(0, 1))
	assert_eq(shop.buy(offer), "Zaino pieno: libera un posto prima di comprare", "prima si guarda il posto")
	hero.gold = 1000
	var potion: Shop.Offer = _of(shop, Shop.POTION)[0]
	assert_eq(shop.buy(potion), "", "una pozione non occupa posto")
	assert_eq([hero.gold, hero.potions], [969, 4])


func test_mira() -> void:
	var shop: Shop = _shop(Shop.MIRA)
	var offers: Array[Shop.Offer] = shop.offers()
	assert_eq(_prices(offers), [31, 65, 108, 74])
	hero.potions = 0
	for offer: Shop.Offer in offers:
		assert_eq(shop.buy(offer), "")
	assert_eq(hero.potions, 6)
	assert_eq([offers[2].boost, offers[3].boost, offers[2].amount, offers[2].seconds], [&"attack", &"defense", 0.25, 90.0])


func test_equipaggiamento_a_sorpresa() -> void:
	var shop: Shop = _shop(Shop.UGO)
	var offer: Shop.Offer = _of(shop, Shop.MYSTERY)[0]
	assert_eq(offer.price, 106)
	maker.asked.clear()
	shop.buy(offer)
	assert_eq(maker.asked, [[3, 0, &""]] as Array[Array])
	assert_eq(hero.backpack.items.size(), 1)
	assert_eq(shop.buy(_of(shop, Shop.MYSTERY)[0] as Shop.Offer), "", "si può ricomprare")


func test_forgia() -> void:
	var shop: Shop = _shop(Shop.BORIN)
	var forge: Array = _of(shop, Shop.FORGE)
	assert_eq(_prices(forge), [105, 345, 105, 345, 105, 345, 105, 345])
	maker.asked.clear()
	shop.buy(forge[3] as Shop.Offer)
	assert_eq(maker.asked, [[2, 2, &"h"]] as Array[Array])
	assert_true(hero.backpack.items[0].rarity >= 2)


func test_piccone() -> void:
	var shop: Shop = _shop(Shop.BORIN)
	assert_eq(shop.buy(_of(shop, Shop.TOOL)[0] as Shop.Offer), "")
	assert_eq([hero.gold, shop.has_pickaxe], [100000 - 243, true])
	assert_empty(_of(shop, Shop.TOOL), "uno basta")


func test_gli_zaini_uno_dopo_l_altro() -> void:
	var shop: Shop = _shop(Shop.UGO)
	var got: Array = []
	for i: int in 3:
		var bag: Shop.Offer = _of(shop, Shop.BAG)[0]
		assert_eq(shop.buy(bag), "")
		got.append([bag.title, bag.count, hero.backpack.capacity])
	assert_eq(got, [["Zaino da viaggio", 1, 32], ["Zaino da esploratore", 2, 40], ["Zaino del Mercante Reale", 3, 48]])
	assert_empty(_of(shop, Shop.BAG))


# --- vendere

func test_vendere() -> void:
	var shop: Shop = _shop(Shop.UGO)
	hero.gold = 0
	var things: Array[GearItem] = [_item(0, 10), _item(1, 100), _item(0, 7), _item(0, 1000), _item(4, 5000)]
	things[3].locked = true
	things[4].arena = true
	hero.backpack.items = things.duplicate()
	assert_eq([shop.sell(things[3]), shop.sell(things[4]), shop.sell(_item(0, 9))], [0, 0, 0], "bloccato, dell'arena, non mio")
	assert_eq(shop.sell_commons(), 17)
	assert_eq(hero.backpack.items, [things[1], things[3], things[4]] as Array[GearItem])
	assert_eq(shop.sell_all(), 100)
	assert_eq([hero.gold, hero.backpack.items.size()], [117, 2])


func test_ulrico_compra_i_raccolti() -> void:
	var shop: Shop = _shop(Shop.ULRICO)
	var herbs: Dictionary[String, int] = {"lunare": 3, "grano": 0}
	hero.gold = 0
	assert_empty(shop.offers())
	var rows: Array[Shop.Offer] = shop.harvest(herbs)
	assert_eq([rows.size(), rows[0].title, rows[0].price, rows[0].count], [1, "Erba Lunare", 14, 3])
	assert_eq(shop.sell_harvest(herbs, "lunare", 1), 14)
	assert_eq(shop.sell_harvest(herbs, "lunare"), 28)
	assert_eq([hero.gold, herbs["lunare"], shop.sell_harvest(herbs, "lunare")], [42, 0, 0])


# --- salvare

func test_salvataggio() -> void:
	var shop: Shop = _shop(Shop.BORIN)
	var first: Array = _of(shop, Shop.STOCK)
	shop.buy(first[2] as Shop.Offer)
	shop.buy(_of(shop, Shop.TOOL)[0] as Shop.Offer)
	hero.level = 2
	var saved: Dictionary = JSON.parse_string(JSON.stringify(shop.to_data()))
	var again: Shop = Shop.from_data(saved, Shop.BORIN, market, maker.gear, SeededRandom.new(1))
	assert_true(again.has_pickaxe)
	assert_eq(_of(again, Shop.STOCK).map(func(offer: Shop.Offer) -> Array: return [offer.item.base, offer.is_sold]),
		_of(shop, Shop.STOCK).map(func(offer: Shop.Offer) -> Array: return [offer.item.base, offer.is_sold]), "stessa merce, anche salito di livello")
	assert_false(Shop.from_data({}, Shop.BORIN, market, maker.gear, SeededRandom.new(1)).has_pickaxe)


## Le voci con un nome dell'originale hanno la traduzione, le altre una chiave nostra.
func test_le_scritte() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	var missing: Array = []
	for keeper: StringName in [Shop.UGO, Shop.BORIN, Shop.MIRA]:
		for offer: Shop.Offer in _shop(keeper).offers():
			if offer.item == null and not offer.title.begins_with("shop.") and english.get_message(offer.title) == &"":
				missing.append(offer.title)
	for text: String in [Shop.NO_GOLD, Shop.NO_ROOM, Shop.SOLD]:
		if english.get_message(text) == &"":
			missing.append(text)
	assert_empty(missing)
