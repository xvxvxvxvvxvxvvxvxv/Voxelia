class_name Shop
extends RefCounted
## Il banco di un mercante: che cosa vende oggi, a quanto, e che cosa succede comprando e vendendo. Solo regole: il pannello lo disegna qualcun altro.
## Gli oggetti li crea [param gear], una Callable [code](level: int, at_least: int, slot: StringName, dice: SeededRandom) -> GearItem[/code]:
## i dadi arrivano da qui perché la vetrina di un giorno deve essere sempre la stessa. Le regole sono in docs/regole/mondo.md, §11.

## Comprato. [param item] c'è solo per l'equipaggiamento.
signal bought(offer: Offer, item: GearItem)
## Venduti degli oggetti dallo zaino.
signal cashed(items: Array[GearItem], gold: int)
## È passata la mezzanotte: merce e prezzi nuovi, chi ha il negozio aperto rifà la pagina.
signal restocked

const UGO: StringName = &"ugo"
const BORIN: StringName = &"borin"
const MIRA: StringName = &"mira"
## Il Cacciatore Ulrico, che compra i raccolti.
const ULRICO: StringName = &"cacciatore"

const STOCK: StringName = &"stock"
const POTION: StringName = &"potion"
const ELIXIR: StringName = &"elixir"
const MYSTERY: StringName = &"mystery"
const FORGE: StringName = &"forge"
const TOOL: StringName = &"tool"
const BAG: StringName = &"bag"
const HARVEST: StringName = &"harvest"

const RARE: int = 1
const EPIC: int = 2
## I prezzi di base che non dipendono dal livello.
const BASES: Dictionary[String, float] = {"pot": 25.0, "pot5": 110.0, "ela": 120.0, "eld": 120.0, "pick": 250.0}
const ELIXIR_AMOUNT: float = 0.25
const ELIXIR_SECONDS: float = 90.0
const UGO_PIECES: int = 6
## I due set di Borin: di quanti nomi si va avanti, la rarità minima, e in fondo al nome che cosa si aggiunge.
const SETS: Array[Array] = [[0, RARE, ""], [3, EPIC, " (epico)"]]
## La forma dei pezzi di un set, che si chiamano «Spada…», «Elmo…», «Corazza…», «Scudo…».
const SET_SHAPES: Dictionary[StringName, StringName] = {&"w": &"swd", &"h": &"helm", &"c": &"plate", &"s": &"kite"}
## La merce cambia anche salendo di tanti livelli.
const LEVELS_PER_STOCK: int = 3

const NO_GOLD: String = "Oro insufficiente"
const NO_ROOM: String = "Zaino pieno: libera un posto prima di comprare"
const SOLD: String = "Venduto"
const CHANGED: String = "shop.changed"


## Una riga del banco.
class Offer extends RefCounted:
	var kind: StringName
	## La sigla del prezzo.
	var key: String
	## Che cosa è: la frase italiana dell'originale o una chiave nostra. Per un pezzo in vetrina vale il nome dell'oggetto.
	var title: String = ""
	var price: int = 0
	## Il pezzo in vetrina, o null.
	var item: GearItem
	## Per la forgia: che pezzo si vuole e di che rarità almeno.
	var slot: StringName = &""
	var rarity: int = 0
	## Quante pozioni; per uno zaino il suo posto in BAGS; per un raccolto quanti se ne hanno.
	var count: int = 1
	## Un elisir alza [code]&"attack"[/code] o [code]&"defense"[/code] di [member amount] per [member seconds].
	var boost: StringName = &""
	var amount: float = 0.0
	var seconds: float = 0.0
	var is_sold: bool = false
	var is_deal: bool = false
	## In percentuale rispetto a ieri.
	var change: int = 0
	## A quale merce appartiene: a mezzanotte non vale più.
	var stamp: String = ""


var keeper: StringName
var market: Market
## I pezzi già comprati oggi, con le sigle dell'originale («st#1#ugo0»). Può essere l'elenco del salvataggio, in comune fra i mercanti.
var sold_out: Array[String] = []
## Il piccone di Borin si compra una volta sola.
var has_pickaxe: bool = false

var _gear: Callable
var _dice: SeededRandom
var _pieces: Array[GearItem] = []
var _stamp: String = ""
## Il livello dell'eroe quando si è vista per la prima volta la merce di adesso.
var _stock_level: int = 0


func _init(who: StringName, prices: Market, gear: Callable, dice: SeededRandom) -> void:
	keeper = who
	market = prices
	_gear = gear
	_dice = dice
	market.clock.day_began.connect(_on_day_began)


func _on_day_began(_day: int) -> void:
	restocked.emit()


static func mystery_base(level: int) -> float:
	return 60.0 + level * 20.0


static func forge_base(rarity: int, level: int) -> float:
	return 100.0 + level * 32.0 if rarity == RARE else 300.0 + level * 85.0


# --- il banco

## Tutto quello che si può comprare adesso, nell'ordine dell'originale.
func offers() -> Array[Offer]:
	_restock()
	var list: Array[Offer] = []
	var level: int = market.hero.level
	match keeper:
		UGO:
			_add_stock(list)
			_add_bag(list)
			_add(list, POTION, "pot", BASES["pot"], "Pozione")
			_add(list, MYSTERY, "rnd", mystery_base(level), "shop.mystery")
		BORIN:
			if not has_pickaxe:
				_add(list, TOOL, "pick", BASES["pick"], "shop.pickaxe")
			_add_stock(list)
			_add_bag(list)
			for slot: StringName in GearItem.SLOTS:
				for rarity: int in [RARE, EPIC]:
					var forged: Offer = _add(list, FORGE, "fr%d" % rarity, forge_base(rarity, level), "shop.forge_rare" if rarity == RARE else "shop.forge_epic")
					forged.slot = slot
					forged.rarity = rarity
		MIRA:
			_add(list, POTION, "pot", BASES["pot"], "Pozione")
			_add(list, POTION, "pot5", BASES["pot5"], "5 pozioni").count = 5
			_add_elixir(list, "ela", "shop.elixir_strength", &"attack")
			_add_elixir(list, "eld", "shop.elixir_stone", &"defense")
	return list


func _add(list: Array[Offer], kind: StringName, key: String, base: float, title: String) -> Offer:
	var offer := Offer.new()
	offer.kind = kind
	offer.key = key
	offer.title = title
	offer.price = market.price(key, base)
	offer.is_deal = Market.is_deal(key, market.clock.day())
	offer.change = market.change(key)
	offer.stamp = _stamp
	list.append(offer)
	return offer


func _add_elixir(list: Array[Offer], key: String, title: String, boost: StringName) -> void:
	var elixir: Offer = _add(list, ELIXIR, key, BASES[key], title)
	elixir.boost = boost
	elixir.amount = ELIXIR_AMOUNT
	elixir.seconds = ELIXIR_SECONDS


## Lo zaino subito più grande di quello che si ha.
func _add_bag(list: Array[Offer]) -> void:
	var bags: Array = GameTables.list("oggetti", "BAGS")
	var plain: int = HeroSheet.newborn().backpack.capacity
	for i: int in bags.size():
		if plain + roundi(bags[i]["s"] as float) > market.hero.backpack.capacity:
			_add(list, BAG, "bag%d" % i, bags[i]["p"] as float, bags[i]["n"] as String).count = i
			return


func _add_stock(list: Array[Offer]) -> void:
	for i: int in _pieces.size():
		var offer: Offer = _add(list, STOCK, "st_%s%d" % [keeper, i], 0.0, _pieces[i].name)
		offer.item = _pieces[i]
		offer.slot = offer.item.slot
		offer.rarity = offer.item.rarity
		offer.price = market.gear_price(offer.item, offer.key)
		offer.is_sold = _tag(i) in sold_out


## La merce del giorno nasce dal giorno, dal livello e dalla storia: si rifà solo quando cambia uno di questi.
func _restock() -> void:
	if not keeper in [UGO, BORIN]:
		_stamp = str(market.clock.day())
		return
	var stamp: String = "%s#%d#%d#%d" % [keeper, market.clock.day(), market.hero.level / LEVELS_PER_STOCK, market.stage]
	var is_new: bool = stamp != _stamp
	if not is_new and not _pieces.is_empty():
		return
	if is_new:
		_stock_level = market.hero.level
	_stamp = stamp
	_pieces.clear()
	for tag: String in sold_out.duplicate():
		if tag.begins_with("st#") and not tag.begins_with("st#%d#" % market.clock.day()):
			sold_out.erase(tag)
	var dice := SeededRandom.from_text("vetrina" + stamp)
	if keeper == UGO:
		for i: int in UGO_PIECES:
			_pieces.append(_make(_stock_level + 1, RARE if i == 0 else 0, GearItem.SLOTS[i % 4], dice))
		return
	var names: Array = GameTables.list("oggetti", "SETN")
	var words: Dictionary = GameTables.table("oggetti", "SLOTN")
	for one: Array in SETS:
		var rarity: int = one[1]
		for slot: StringName in GearItem.SLOTS:
			var item: GearItem = _make(_stock_level + 2 + rarity, rarity, slot, dice)
			item.name = "%s %s%s" % [words[String(slot)], names[(market.clock.day() + (one[0] as int)) % names.size()], one[2]]
			# Il nome dice che cosa è, e la sagoma deve dire lo stesso: un pezzo di un set non è mai una chimera.
			item.type = SET_SHAPES[slot]
			if "blend" in item:
				item.set("blend", &"")
			_pieces.append(item)


func _make(level: int, at_least: int, slot: StringName, dice: SeededRandom) -> GearItem:
	return _gear.call(level, at_least, slot, dice)


func _tag(index: int) -> String:
	return "st#%d#%s%d" % [market.clock.day(), keeper, index]


# --- comprare

## Compra. Vuoto se è andata bene, altrimenti perché no: la frase da mostrare.
func buy(offer: Offer) -> String:
	_restock()
	if offer.stamp != _stamp:
		return CHANGED
	var tag: String = _tag(_pieces.find(offer.item)) if offer.kind == STOCK else ""
	if tag != "" and tag in sold_out:
		return SOLD
	var hero: HeroSheet = market.hero
	if offer.kind in [STOCK, MYSTERY, FORGE] and hero.backpack.is_full():
		return NO_ROOM
	if hero.gold < offer.price:
		return NO_GOLD
	hero.gold -= offer.price
	var item: GearItem = null
	match offer.kind:
		STOCK:
			item = offer.item
			sold_out.append(tag)
		MYSTERY:
			item = _make(hero.level + 2, 0, &"", _dice)
		FORGE:
			item = _make(hero.level + 1, offer.rarity, offer.slot, _dice)
		POTION:
			hero.potions += offer.count
		TOOL:
			has_pickaxe = true
		BAG:
			var bags: Array = GameTables.list("oggetti", "BAGS")
			hero.backpack.capacity += roundi((bags[offer.count]["s"] as float) - (bags[offer.count - 1]["s"] as float))
			hero.backpack.emit_changed()
	if item != null:
		hero.backpack.items.append(item)
		hero.backpack.emit_changed()
	bought.emit(offer, item)
	return ""


# --- vendere

## Un oggetto bloccato o vinto nell'arena non si vende.
static func can_sell(item: GearItem) -> bool:
	return not item.locked and not item.arena


## Vende un oggetto dello zaino e dice quanto oro ha reso.
func sell(item: GearItem) -> int:
	return _sell(market.hero.backpack.items.filter(func(one: GearItem) -> bool: return one == item))


## «Vendi tutti i comuni».
func sell_commons() -> int:
	return _sell(market.hero.backpack.items.filter(func(one: GearItem) -> bool: return one.rarity == 0))


## «Vendi tutto lo zaino».
func sell_all() -> int:
	return _sell(market.hero.backpack.items)


func _sell(wanted: Array[GearItem]) -> int:
	var pack: Backpack = market.hero.backpack
	var gone: Array[GearItem] = wanted.filter(can_sell)
	var gold: int = 0
	for item: GearItem in gone:
		pack.items.erase(item)
		gold += item.price
	if not gone.is_empty():
		market.hero.gold += gold
		pack.emit_changed()
		cashed.emit(gone, gold)
	return gold


# --- i raccolti

## Che cosa compra Ulrico di quello che si è raccolto: il prezzo è per uno.
func harvest(herbs: Dictionary[String, int]) -> Array[Offer]:
	_restock()
	var list: Array[Offer] = []
	var names: Dictionary = GameTables.table("oggetti", "RESN")
	for id: String in names:
		if herbs.get(id, 0) > 0:
			_add(list, HARVEST, "s_" + id, _harvest_base(id), names[id] as String).count = herbs[id]
	return list


## Vende i raccolti di un tipo: [param count] pezzi, o tutti. Toglie da [param herbs] e dice quanto oro ha reso.
func sell_harvest(herbs: Dictionary[String, int], id: String, count: int = -1) -> int:
	var owned: int = herbs.get(id, 0)
	var given: int = owned if count < 0 else mini(count, owned)
	if given <= 0:
		return 0
	var gold: int = market.price("s_" + id, _harvest_base(id)) * given
	herbs[id] = owned - given
	market.hero.gold += gold
	return gold


static func _harvest_base(id: String) -> float:
	return GameTables.table("oggetti", "RESP")[id]


# --- salvare

func to_data() -> Dictionary:
	return {"sold_out": sold_out.duplicate(), "has_pickaxe": has_pickaxe, "stamp": _stamp, "stock_level": _stock_level}


static func from_data(data: Dictionary, who: StringName, prices: Market, gear: Callable, dice: SeededRandom) -> Shop:
	var shop := Shop.new(who, prices, gear, dice)
	shop.has_pickaxe = data.get("has_pickaxe", false)
	for tag: Variant in data.get("sold_out", []):
		shop.sold_out.append(str(tag))
	shop._stamp = data.get("stamp", "")
	shop._stock_level = roundi(data.get("stock_level", 0) as float)
	return shop
