class_name HeroSheet
extends Resource
## La scheda dell'eroe: livello, vita, monete e zaino. Attacco, difesa, critico e vita massima si calcolano come nell'originale.

## Un eroe a metà avventura, fatto dal gioco originale: serve alle interfacce finché non c'è una partita vera.
const SAMPLE: String = "res://data/world/sample_hero.json"

## Quanto oro resta cadendo, per difficoltà.
const GOLD_KEPT: Array[float] = [1.0, 0.85, 0.75, 0.0]

@export var level: int = 1
@export var xp: int = 0
@export var life: int = 75
@export var stamina: float = 101.0
@export var gold: int = 30
@export var potions: int = 3
## L'ora del gioco, in minuti dalla mezzanotte.
@export var minutes: int = 480
@export var day: int = 1
## 0 Facile, 1 Normale, 2 Difficile, 3 Incubo.
@export_range(0, 3) var difficulty: int = 1
## La cosa da fare adesso, in italiano: il capitolo e la frase, divisi da « · ».
@export var objective: String = ""
@export var backpack := Backpack.new()


## L'eroe di una partita nuova: un pugnale comune e nient'altro.
static func newborn() -> HeroSheet:
	var hero := HeroSheet.new()
	hero.wear_starting_gear()
	return hero


func wear_starting_gear() -> void:
	var dagger := GearItem.new()
	dagger.name = "Pugnale"
	dagger.type = &"dag"
	dagger.base = 3
	backpack.worn[GearItem.WEAPON] = dagger


static func sample() -> HeroSheet:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAMPLE))
	var hero := HeroSheet.new()
	for field: String in ["level", "xp", "life", "stamina", "gold", "potions", "minutes", "day", "objective"]:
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


func stamina_max() -> int:
	return 100 + mini(60, level)


## Aggiunge esperienza. Restituisce di quanti livelli sale: ognuno riempie la vita.
func gain_xp(amount: int) -> int:
	xp += amount
	var climbed: int = 0
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		climbed += 1
	if climbed > 0:
		life = life_max()
	return climbed


## La caduta: ci si risveglia con la vita piena e meno oro. Con Incubo la partita finisce, e lo decide chi la tiene.
func fall() -> void:
	gold = floori(gold * GOLD_KEPT[difficulty])
	life = life_max()
	stamina = stamina_max()


## L'esperienza che serve per il prossimo livello.
func xp_needed() -> int:
	return roundi(20.0 + level * level * 11.5)


func _worn() -> Array[GearItem]:
	return backpack.worn.values().filter(func(item: GearItem) -> bool: return item != null)
