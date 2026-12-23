class_name GearItem
extends Resource
## Un pezzo di equipaggiamento: arma, elmo, corazza o scudo. I conti sono quelli dell'originale.

const WEAPON: StringName = &"w"
const HELMET: StringName = &"h"
const ARMOR: StringName = &"c"
const SHIELD: StringName = &"s"
const SLOTS: Array[StringName] = [WEAPON, HELMET, ARMOR, SHIELD]
## Quanto vale ogni potenziamento del fabbro e ogni grado di maestria.
const UPGRADE_STEP: float = 0.12
const MASTERY_STEP: float = 0.04

## Il nome in italiano: è anche la chiave della traduzione.
@export var name: String = ""
@export var slot: StringName = WEAPON
## La forma («swd», «helm»…): decide il modello.
@export var type: StringName = &"swd"
## 0 comune, 1 raro, 2 epico, 3 leggendario, 4 arena.
@export_range(0, 4) var rarity: int = 0
@export var base: int = 0
@export_range(0, 5) var upgrade: int = 0
@export var mastery: int = 0
@export var critical: int = 0
@export var life: int = 0
@export var price: int = 0
@export var locked: bool = false
## Vinto nell'arena: non si vende e non si cede.
@export var arena: bool = false


static func from_data(data: Dictionary) -> GearItem:
	var item := GearItem.new()
	for field: String in ["name", "slot", "type", "rarity", "base", "upgrade", "critical", "life", "price", "locked", "arena"]:
		item.set(field, data[field])
	return item


## Attacco per le armi, difesa per il resto.
func power() -> int:
	return roundi(base * (1.0 + UPGRADE_STEP * upgrade) * (1.0 + MASTERY_STEP * mastery))


## Il nome tradotto, con i potenziamenti.
func title() -> String:
	var text: String = tr(name)
	if upgrade > 0:
		text += " +%d" % upgrade
	if mastery > 0:
		text += " ★%d" % mastery
	return text


func model_name() -> String:
	return "oggetti/%s_%d" % [type, rarity]
