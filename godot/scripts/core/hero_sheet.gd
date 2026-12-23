class_name HeroSheet
extends Resource
## La scheda dell'eroe: livello, vita, monete e zaino. Attacco, difesa, critico e vita massima si calcolano come nell'originale.

## Un eroe a metà avventura, fatto dal gioco originale: serve alle interfacce finché non c'è una partita vera.
const SAMPLE: String = "res://data/world/sample_hero.json"

@export var level: int = 1
@export var xp: int = 0
@export var life: int = 75
@export var stamina: int = 101
@export var stamina_max: int = 101
@export var gold: int = 30
@export var potions: int = 3
## L'ora del gioco, in minuti dalla mezzanotte.
@export var minutes: int = 480
@export var day: int = 1
## La cosa da fare adesso, in italiano: il capitolo e la frase, divisi da « · ».
@export var objective: String = ""
@export var backpack := Backpack.new()


static func sample() -> HeroSheet:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAMPLE))
	var hero := HeroSheet.new()
	for field: String in ["level", "xp", "life", "stamina", "stamina_max", "gold", "potions", "minutes", "day", "objective"]:
		hero.set(field, data[field])
	hero.backpack.capacity = data["capacity"]
	for item: Dictionary in data["backpack"]:
		hero.backpack.items.append(GearItem.from_data(item))
	var worn: Dictionary = data["equipped"]
	for slot: String in worn:
		if worn[slot] != null:
			hero.backpack.worn[StringName(slot)] = GearItem.from_data(worn[slot])
	return hero


func attack() -> int:
	var weapon: GearItem = backpack.worn.get(GearItem.WEAPON)
	return 4 + level * 2 + (weapon.power() if weapon != null else 0)


func defense() -> int:
	var total: int = 0
	for item: GearItem in _worn():
		if item.slot != GearItem.WEAPON:
			total += item.power()
	return total


## In percentuale.
func critical() -> int:
	var total: int = 5
	for item: GearItem in _worn():
		total += item.critical
	return total


func life_max() -> int:
	var total: int = 60 + level * 15
	for item: GearItem in _worn():
		total += item.life
	return total


## L'esperienza che serve per il prossimo livello.
func xp_needed() -> int:
	return roundi(20.0 + level * level * 11.5)


func _worn() -> Array[GearItem]:
	return backpack.worn.values().filter(func(item: GearItem) -> bool: return item != null)
