class_name Backpack
extends Resource
## Quello che l'eroe porta con sé e quello che indossa. Le regole sono quelle dell'originale. Ogni cambio emette [signal changed].

enum Order { NEWEST, RARITY, POWER, VALUE, KIND }

const BASIC_POWER: int = 3

@export var capacity: int = 24
## In ordine di arrivo: l'ultimo è il più recente.
@export var items: Array[GearItem] = []
@export var worn: Dictionary[StringName, GearItem] = {}


func is_full() -> bool:
	return items.size() >= capacity


## Gli oggetti di un tipo (vuoto = tutti), nell'ordine chiesto.
func shown(slot: StringName, order: Order) -> Array[GearItem]:
	var list: Array[GearItem] = items.filter(func(item: GearItem) -> bool: return slot.is_empty() or item.slot == slot)
	var arrival: Dictionary[GearItem, int] = {}
	for i: int in list.size():
		arrival[list[i]] = i
	list.sort_custom(func(a: GearItem, b: GearItem) -> bool:
		var first: Array = _rank(a, order)
		var second: Array = _rank(b, order)
		if first != second:
			return first > second
		return arrival[a] > arrival[b] if order == Order.NEWEST else arrival[a] < arrival[b])
	return list


static func _rank(item: GearItem, order: Order) -> Array:
	match order:
		Order.RARITY:
			return [item.rarity, item.power()]
		Order.POWER:
			return [item.power()]
		Order.VALUE:
			return [item.price]
		Order.KIND:
			return [-GearItem.SLOTS.find(item.slot), item.power()]
	return []


## Quanto si guadagna (o si perde) a indossarlo al posto di quello che si ha addosso.
func gain(item: GearItem) -> int:
	var current: GearItem = worn.get(item.slot)
	return item.power() - (current.power() if current != null else 0)


## Le differenze con quello che si indossa: [chiave del numero, valore dell'oggetto, differenza, unità].
func comparison(item: GearItem) -> Array[Array]:
	var current: GearItem = worn.get(item.slot)
	var same: bool = current == item
	var rows: Array[Array] = [["Attacco" if item.slot == GearItem.WEAPON else "Difesa", item.power(), 0 if same else gain(item), ""]]
	var critical: int = 0 if same or current == null else current.critical
	var life: int = 0 if same or current == null else current.life
	if item.critical > 0 or critical > 0:
		rows.append(["Critico", item.critical, 0 if same else item.critical - critical, "%"])
	if item.life > 0 or life > 0:
		rows.append(["Vita", item.life, 0 if same else item.life - life, ""])
	return rows


func wear(item: GearItem) -> void:
	_swap(item)
	emit_changed()


func _swap(item: GearItem) -> void:
	items.erase(item)
	var before: GearItem = worn.get(item.slot)
	if before != null:
		items.append(before)
	worn[item.slot] = item


## Indossa il più forte di ogni tipo. Restituisce quanti ne ha cambiati.
func wear_best() -> int:
	var count: int = 0
	for slot: StringName in GearItem.SLOTS:
		var best: Array[GearItem] = shown(slot, Order.POWER)
		if not best.is_empty() and gain(best[0]) > 0:
			_swap(best[0])
			count += 1
	if count > 0:
		emit_changed()
	return count


## Il pugnale con cui si comincia: vale niente, e senza un'arma si torna a lui.
static func basic_weapon() -> GearItem:
	var dagger := GearItem.new()
	dagger.name = "Pugnale"
	dagger.type = &"dag"
	dagger.base = BASIC_POWER
	return dagger


static func is_basic(item: GearItem) -> bool:
	return item.slot == GearItem.WEAPON and item.name == "Pugnale" and item.price == 0 and item.upgrade == 0 and item.mastery == 0 and item.base <= BASIC_POWER


## Falso se non c'è posto nello zaino, se non si indossa niente lì, o se è il pugnale di base. Chi toglie un'altra arma lo impugna.
func take_off(slot: StringName) -> bool:
	var item: GearItem = worn.get(slot)
	if item == null or is_full() or is_basic(item):
		return false
	worn.erase(slot)
	if slot == GearItem.WEAPON:
		worn[slot] = basic_weapon()
	items.append(item)
	emit_changed()
	return true


## Lo elimina per sempre. Falso se è bloccato o non è nello zaino.
func destroy(item: GearItem) -> bool:
	if item.locked or not item in items:
		return false
	items.erase(item)
	emit_changed()
	return true


## Un oggetto bloccato non si vende, non si getta e non si distrugge per sbaglio.
func toggle_lock(item: GearItem) -> void:
	item.locked = not item.locked
	emit_changed()
