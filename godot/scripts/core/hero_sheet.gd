class_name HeroSheet
extends Resource
## La scheda dell'eroe: livello, vita, monete e zaino. Attacco, difesa, critico e vita massima si calcolano come nell'originale.

## Un eroe a metà avventura, fatto dal gioco originale: serve alle interfacce finché non c'è una partita vera.
const SAMPLE: String = "res://data/world/sample_hero.json"

const DAY: int = 1440
const MORNING: float = 480.0
const LEVEL_LIMIT: int = 9999

## Quanto oro resta cadendo, per difficoltà.
const GOLD_KEPT: Array[float] = [1.0, 0.85, 0.75, 0.0]

@export var level: int = 1
@export var xp: int = 0
@export var life: int = 75
@export var stamina: float = 101.0
@export var gold: int = 30
@export var potions: int = 3
## L'orologio del gioco: i minuti passati dalla mezzanotte del primo giorno. Si comincia alle 8.
@export var clock_minutes: float = MORNING
## 0 Facile, 1 Normale, 2 Difficile, 3 Incubo.
@export_range(0, 3) var difficulty: int = 1
## La cosa da fare adesso, in italiano: il capitolo e la frase, divisi da « · ». Ce l'ha solo l'eroe d'esempio: in partita la sa
## [method Journey.objective].
@export var objective: String = ""
## Quanto la via scelta allunga la vita (la via della spada: 1,06). Lo tiene aggiornato [Journey].
@export var life_factor: float = 1.0
@export var backpack := Backpack.new()

## L'ora del gioco, in minuti dalla mezzanotte, e il giorno: si leggono dall'orologio.
var minutes: int:
	get:
		return floori(clock_minutes) % DAY
var day: int:
	get:
		return floori(clock_minutes / DAY) + 1


func _init() -> void:
	# Cambiando quello che si indossa la vita non resta mai sopra il massimo.
	backpack.changed.connect(_fit_life)


func _fit_life() -> void:
	life = mini(life, life_max())


## L'eroe di una partita nuova: un pugnale comune e nient'altro.
static func newborn() -> HeroSheet:
	var hero := HeroSheet.new()
	hero.wear_starting_gear()
	return hero


func wear_starting_gear() -> void:
	backpack.worn[GearItem.WEAPON] = Backpack.basic_weapon()


static func sample() -> HeroSheet:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SAMPLE))
	var hero := HeroSheet.new()
	for field: String in ["level", "xp", "life", "stamina", "gold", "potions", "objective"]:
		hero.set(field, data[field])
	hero.clock_minutes = (data["day"] - 1) * DAY + data["minutes"]
	hero.backpack.capacity = data["capacity"]
	for item: Dictionary in data["backpack"]:
		hero.backpack.items.append(GearRecord.from_data(item))
	var worn: Dictionary = data["equipped"]
	for slot: String in worn:
		if worn[slot] != null:
			hero.backpack.worn[StringName(slot)] = GearRecord.from_data(worn[slot])
	return hero


## Rilegge un eroe salvato. Quello che manca vale come in un eroe nuovo; quello che non può stare in piedi si aggiusta.
static func from_data(data: Dictionary) -> HeroSheet:
	var hero := HeroSheet.new()
	hero.level = clampi(Record.whole(data, "level", 1), 1, LEVEL_LIMIT)
	hero.xp = clampi(Record.whole(data, "xp"), 0, hero.xp_needed() - 1)
	hero.gold = maxi(0, Record.whole(data, "gold", hero.gold))
	hero.potions = maxi(0, Record.whole(data, "potions", hero.potions))
	hero.clock_minutes = maxf(0.0, Record.number(data, "clock_minutes", MORNING))
	hero.difficulty = clampi(Record.whole(data, "difficulty", 1), 0, 3)
	hero.life_factor = Record.number(data, "life_factor", 1.0)
	hero.backpack.capacity = maxi(1, Record.whole(data, "capacity", hero.backpack.capacity))
	for one: Variant in Record.list(data, "backpack"):
		var item: GearItem = GearRecord.from_data(one)
		if item != null:
			hero.backpack.items.append(item)
	var worn: Dictionary = Record.table(data, "worn")
	for slot: StringName in GearItem.SLOTS:
		var item: GearItem = GearRecord.from_data(worn.get(str(slot)))
		if item != null and item.slot == slot:
			hero.backpack.worn[slot] = item
	if not hero.backpack.worn.has(GearItem.WEAPON):
		hero.wear_starting_gear()
	hero.life = clampi(Record.whole(data, "life", hero.life_max()), 1, hero.life_max())
	hero.stamina = clampf(Record.number(data, "stamina", hero.stamina_max()), 0.0, hero.stamina_max())
	return hero


func to_data() -> Dictionary:
	var worn: Dictionary = {}
	for item: GearItem in _worn():
		worn[str(item.slot)] = GearRecord.to_data(item)
	return {"level": level, "xp": xp, "life": life, "stamina": stamina, "gold": gold, "potions": potions, "clock_minutes": clock_minutes,
		"difficulty": difficulty, "life_factor": life_factor, "capacity": backpack.capacity,
		"backpack": backpack.items.map(GearRecord.to_data), "worn": worn}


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
	return roundi(total * life_factor)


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
