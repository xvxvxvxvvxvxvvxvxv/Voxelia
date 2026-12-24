class_name Services
extends RefCounted
## Quello che fanno per l'eroe la locanda, il tempio, il motel e il fabbro: riposo, cura, una stanza con il letto e il baule, il potenziamento.
## Chi può dire di no risponde con la frase da mostrare; vuoto vuol dire che è andata bene. Le regole sono in docs/regole/mondo.md, §8 e §11.

## Si è dormito fino al mattino. Se [param is_dream] prima di svegliarsi c'è il sogno.
signal slept(is_dream: bool)
signal rented(room: int)
signal upgraded(item: GearItem)

const INN_PRICE: int = 10
const ROOM_PRICE: float = 250.0
const ROOMS: int = 6
const ROOM_LOCK: String = "room"
const STASH_SIZE: int = 40
const UPGRADES: int = 5
const UPGRADED_VALUE: float = 1.15
const NOBODY: String = "Eroe"
## Il sogno: quanto è probabile la prima volta e le successive, e la notte in cui arriva comunque.
const FIRST_DREAM: float = 0.03
const NEXT_DREAM: float = 0.02
const SURE_DREAM: int = 20
## Sotto questo buio non si ha sonno: si dorme dalle 19:45 alle sei.
const DARK_ENOUGH: float = 0.5

const NO_GOLD: String = Shop.NO_GOLD
const NOT_SLEEPY: String = "Non hai sonno: si può dormire solo quando fuori è buio."
const STASH_FULL: String = "Il baule è pieno (40/40)"
const BACKPACK_FULL: String = "Zaino pieno"
const BEST_ALREADY: String = "smith.best_already"
## Quello che si legge quando è andata bene.
const HEALED: String = "La Luce ti ristora completamente."
const RESTED: String = "Dormi profondamente. Sei completamente ristorato."
const GOOD_MORNING: String = "Buongiorno! Hai dormito fino al mattino e recuperato tutta la vita."

var market: Market
## La stanza del motel, da 1 a 6. 0 se non se n'è affittata una.
var room: int = 0
## Il baule nella stanza.
var stash: Array[GearItem] = []
## Quante notti si è dormito, e se il sogno è già venuto.
var nights: int = 0
var has_dreamt: bool = false

var _dice: SeededRandom


func _init(prices: Market, dice: SeededRandom) -> void:
	market = prices
	_dice = dice


func _pay(cost: int) -> bool:
	if market.hero.gold < cost:
		return false
	market.hero.gold -= cost
	return true


func _fill_life() -> void:
	market.hero.life = market.hero.life_max()


# --- tempio e locanda

## Lia al tempio: cura del tutto, gratis.
func heal() -> void:
	_fill_life()


## Gilda alla locanda: vita piena, e il tempo non passa.
func rest_at_inn() -> String:
	if not _pay(INN_PRICE):
		return NO_GOLD
	_fill_life()
	return ""


# --- il motel

func room_price() -> int:
	return market.price("motel", ROOM_PRICE)


## Il numero della stanza dipende dal nome. Se se ne ha già una non si paga di nuovo.
func rent_room(hero_name: String) -> String:
	if room > 0:
		return ""
	if not _pay(room_price()):
		return NO_GOLD
	room = 1 + SeededRandom.hash_text(hero_name if hero_name != "" else NOBODY) % ROOMS
	rented.emit(room)
	return ""


## La chiave della propria stanza: è la risposta per le porte [code]&"room1"[/code]…[code]&"room6"[/code] di [ZoneLinks].
func has_key(lock: StringName) -> bool:
	return room > 0 and lock == StringName(ROOM_LOCK + str(room))


func can_sleep() -> bool:
	return market.clock.darkness() >= DARK_ENOUGH


## Dorme nel letto fino alle sette.
func sleep() -> String:
	if not can_sleep():
		return NOT_SLEEPY
	nights += 1
	var is_dream: bool = _dice.chance(NEXT_DREAM if has_dreamt else FIRST_DREAM) or (not has_dreamt and nights >= SURE_DREAM)
	has_dreamt = has_dreamt or is_dream
	_fill_life()
	market.clock.skip_to_morning()
	slept.emit(is_dream)
	return ""


## Dallo zaino al baule.
func put_away(item: GearItem) -> String:
	if stash.size() >= STASH_SIZE:
		return STASH_FULL
	_move(item, market.hero.backpack.items, stash)
	return ""


## Dal baule allo zaino.
func take_back(item: GearItem) -> String:
	if market.hero.backpack.is_full():
		return BACKPACK_FULL
	_move(item, stash, market.hero.backpack.items)
	return ""


func _move(item: GearItem, from: Array[GearItem], to: Array[GearItem]) -> void:
	if item in from:
		from.erase(item)
		to.append(item)
		market.hero.backpack.emit_changed()


# --- il fabbro

## Più il pezzo è forte, e più è già stato migliorato, più costa.
func upgrade_price(item: GearItem) -> int:
	return market.price("upg", floorf((40.0 + item.power() * 3.0) * (1.0 + item.upgrade * 0.8) + 0.5))


func can_upgrade(slot: StringName) -> bool:
	var item: GearItem = market.hero.backpack.worn.get(slot)
	return item != null and item.upgrade < UPGRADES


## Migliora il pezzo che si indossa. Vale anche di più, rivendendolo.
func upgrade(slot: StringName) -> String:
	if not can_upgrade(slot):
		return BEST_ALREADY
	var item: GearItem = market.hero.backpack.worn[slot]
	if not _pay(upgrade_price(item)):
		return NO_GOLD
	item.upgrade += 1
	item.price = floori(item.price * UPGRADED_VALUE + 0.5)
	market.hero.backpack.emit_changed()
	upgraded.emit(item)
	return ""


# --- salvare

func to_data() -> Dictionary:
	return {"room": room, "nights": nights, "has_dreamt": has_dreamt, "stash": stash.map(_item_to_data)}


static func from_data(data: Dictionary, prices: Market, dice: SeededRandom) -> Services:
	var services := Services.new(prices, dice)
	services.room = clampi(roundi(data.get("room", 0) as float), 0, ROOMS)
	services.nights = maxi(0, roundi(data.get("nights", 0) as float))
	services.has_dreamt = data.get("has_dreamt", false)
	for entry: Variant in data.get("stash", []):
		if entry is Dictionary and services.stash.size() < STASH_SIZE:
			services.stash.append(_item_from_data(entry as Dictionary))
	return services


## Tutti i campi di un oggetto, qualunque siano: chi ne aggiunge uno a [GearItem] non deve ricordarsi del baule.
static func _item_to_data(item: GearItem) -> Dictionary:
	var data: Dictionary = {}
	for field: String in _fields(item):
		var value: Variant = item.get(field)
		data[field] = String(value as StringName) if value is StringName else value
	return data


static func _item_from_data(data: Dictionary) -> GearItem:
	var item := GearItem.new()
	for field: String in _fields(item):
		if data.has(field):
			item.set(field, data[field])
	return item


static func _fields(item: GearItem) -> Array[String]:
	var fields: Array[String] = []
	for property: Dictionary in item.get_property_list():
		var usage: int = property["usage"]
		if usage & PROPERTY_USAGE_SCRIPT_VARIABLE and usage & PROPERTY_USAGE_STORAGE:
			fields.append(property["name"])
	return fields
