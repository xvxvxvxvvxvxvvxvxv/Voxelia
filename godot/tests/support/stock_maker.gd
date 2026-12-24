class_name StockMaker
extends RefCounted
## La versione minima della creazione degli oggetti, per provare i negozi da soli: le formule di base dell'originale (docs/regole/nemici.md, §6.3),
## senza elementi né chimere. Nel gioco al suo posto c'è LootTable.

const GROWTH: Dictionary[StringName, Array] = {&"w": [5.0, 2.0], &"c": [4.0, 1.4], &"h": [2.5, 1.4], &"s": [2.5, 1.4]}
const STRENGTH: Array[float] = [1.0, 1.4, 1.9, 2.8]

## Tutto quello che è stato chiesto: [livello, rarità minima, tipo].
var asked: Array[Array] = []


func gear(level: int, at_least: int, slot: StringName, dice: SeededRandom) -> GearItem:
	asked.append([level, at_least, slot])
	var item := GearItem.new()
	item.slot = slot if slot != &"" else [&"w", &"h", &"c", &"s"][dice.index(4)]
	var drawn: int = 3 if dice.chance(0.03) else (2 if dice.chance(0.12) else (1 if dice.chance(0.35) else 0))
	item.rarity = maxi(at_least, drawn)
	var growth: Array = GROWTH[item.slot]
	item.base = roundi(((growth[0] as float) + level * (growth[1] as float)) * STRENGTH[item.rarity] * (0.85 + dice.next() * 0.3))
	item.price = item.base * 5
	dice.next() # il nome
	if item.rarity >= 2 and dice.chance(0.6):
		if item.slot == GearItem.WEAPON:
			item.critical = dice.between(2, 4 + item.rarity * 2)
		else:
			item.life = roundi(dice.between(5, 12) * (item.rarity - 1) + level * 2.0)
	return item


## I pezzi misurati sul gioco originale, uno dopo l'altro: così i prezzi si confrontano al soldo.
static func replay(items: Array) -> Callable:
	var left: Array = items.duplicate()
	return func(_level: int, _at_least: int, _slot: StringName, _dice: SeededRandom) -> GearItem:
		var measured: Array = left.pop_front()
		var item := GearItem.new()
		item.slot = StringName(measured[0] as String)
		item.rarity = roundi(measured[1] as float)
		item.base = roundi(measured[2] as float)
		item.price = roundi(measured[3] as float)
		return item


## Le misure di tools/estrai/misura_mondo.mjs.
static func measures(part: String) -> Array:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/world_measures.json"))
	return source[part]
