class_name LootTable
extends RefCounted
## Che cosa lasciano nemici, bauli e terra smossa. Formule in docs/regole/nemici.md, §6; il caso arriva da fuori.

const COMMON: int = 0
const RARE: int = 1
const EPIC: int = 2
const LEGENDARY: int = 3

const NIGHT_XP: float = 1.2
const DROP: float = 0.4
const POTION: float = 0.08
const ESSENCE: float = 0.28
const ESSENCE_CHAMPION: float = 0.6
## Ogni quante corse già fatte cresce l'oro.
const GOLD_PER_RUN: float = 0.25
## Che cosa aggiungono le maledizioni: un oggetto in più ai nemici, e da qui in su pezzi migliori.
const CURSED_DROP: float = 0.35
const CURSED_WELL: float = 0.6

## Quanto è probabile, per rarità, che un'arma nasca con un elemento.
const ELEMENT_CHANCE: Array[float] = [0.0, 0.18, 0.45, 0.7]
const BLEND_CHANCE: float = 0.09


## Quello che lascia un nemico. L'oro è già arrotondato, gli oggetti cadono a terra, il resto va subito in tasca.
class Spoils extends RefCounted:
	var xp: int = 0
	var gold: int = 0
	var potions: int = 0
	var element: StringName = &""
	var essences: int = 0
	var gear: Array[GearItem] = []


## Quello che c'è sotto la terra smossa: una cosa sola.
class Find extends RefCounted:
	var item: GearItem
	var potions: int = 0
	var gold: int = 0


var dice: SeededRandom


func _init(luck: SeededRandom) -> void:
	dice = luck


# --- un pezzo

## Un oggetto a caso di un certo livello. [param at_least] è la rarità minima, [param slot] il tipo voluto (vuoto: uno qualunque).
func gear(level: int, at_least: int = COMMON, slot: StringName = &"") -> GearItem:
	var item := GearItem.new()
	item.slot = slot if slot != &"" else GearItem.SLOTS[dice.index(4)]
	item.rarity = maxi(at_least, LEGENDARY if dice.chance(0.03) else EPIC if dice.chance(0.12) else RARE if dice.chance(0.35) else COMMON)
	item.base = _value(item.slot, level, item.rarity, 0.85 + dice.next() * 0.3)
	item.price = item.base * 5
	var names: Array = GameTables.table("oggetti", "SL")[String(item.slot)]
	var bare: String = names[dice.index(names.size())]
	item.name = _full_name(bare, item.rarity)
	item.type = GearItem.type_of(item.slot, bare)
	if item.rarity >= EPIC and dice.chance(0.6):
		if item.slot == GearItem.WEAPON:
			item.critical = dice.between(2, 4 + item.rarity * 2)
		else:
			item.life = dice.between(5, 12) * (item.rarity - 1) + level * 2
	_give_element(item)
	_graft(item)
	return item


## Attacco o difesa di un pezzo comune, prima della sorte: arma 5+2L, corazza 4+1,4L, il resto 2,5+1,4L.
static func _value(slot: StringName, level: int, rarity: int, luck: float) -> int:
	var plain: float = 5.0 + level * 2.0 if slot == GearItem.WEAPON else (4.0 if slot == GearItem.ARMOR else 2.5) + level * 1.4
	return roundi(plain * (GameTables.list("oggetti", "RM")[rarity] as float) * luck)


## I pezzi delle fazioni tengono il loro nome; la Lancia draconica non può essere anche «del Drago».
static func _full_name(bare: String, rarity: int) -> String:
	if bare in (GameTables.table("oggetti", "ARM8F")["$set"] as Array) or ("draconic" in bare and rarity == LEGENDARY):
		return bare
	return bare + (GameTables.list("oggetti", "RS")[rarity] as String)


func _give_element(item: GearItem) -> void:
	if item.slot != GearItem.WEAPON or not dice.chance(ELEMENT_CHANCE[item.rarity]):
		return
	var all: Array = GameTables.list("combattimento", "ELK55")
	item.element = StringName(all[dice.index(all.size())] as String)
	item.element_level = 1 + (1 if item.rarity >= LEGENDARY else 0) + (1 if dice.chance(0.2) else 0)
	item.price = roundi(item.price * 1.2 + item.element_level * 20)


## Ogni tanto un pezzo raro nasce chimera: due forme in una.
func _graft(item: GearItem) -> void:
	if item.rarity < RARE or not dice.chance(BLEND_CHANCE):
		return
	var shapes: Array = (GameTables.table("oggetti", "MX55T")[String(item.slot)] as Array).duplicate()
	if not String(item.type) in shapes:
		return
	shapes.erase(String(item.type))
	item.blend = StringName(shapes[dice.index(shapes.size())] as String)
	item.blend_tint = dice.index(GameTables.list("oggetti", "MX55C").size())
	var words: Dictionary = GameTables.table("oggetti", "MX55N")
	var endings: Array = GameTables.list("oggetti", "MX55E")
	item.name = "%s-%s %s" % [words[String(item.type)], (words[String(item.blend)] as String).to_lower(), endings[dice.index(endings.size())]]
	item.base = roundi(item.base * 1.08)
	item.price = roundi(item.price * 1.25)


## Il pezzo che lascia solo quel boss: sempre lo stesso, a parità di livello. Chi non ne ha uno lascia un leggendario qualunque.
func unique_of(boss_kind: String, level: int) -> GearItem:
	var all: Dictionary = GameTables.table("oggetti", "UQ")
	if not all.has(boss_kind):
		return gear(level + 1, LEGENDARY)
	var entry: Array = all[boss_kind]
	var item := GearItem.new()
	item.slot = StringName(entry[0] as String)
	item.name = entry[1]
	item.type = GearItem.type_of(item.slot, item.name)
	item.rarity = LEGENDARY
	item.base = _value(item.slot, level + 1, LEGENDARY, 1.15)
	item.price = item.base * 6
	item.critical = roundi(entry[2] as float)
	if (entry[3] as float) > 0.0:
		item.life = roundi(entry[3] as float) + level * 3
	return item


# --- bauli e terra smossa

func chest(level: int, is_rich: bool) -> Array[GearItem]:
	var found: Array[GearItem] = []
	for i: int in 3 if is_rich else dice.between(1, 2):
		found.append(gear(level + 1, RARE if is_rich else COMMON))
	return found


func chest_gold(level: int, is_rich: bool) -> int:
	return dice.between(10, 30) * (1 + level) * (3 if is_rich else 1)


## [param roll], da 0 a 1, è già deciso quando la terra si vede: scavare non lo cambia.
## Sotto 0,07 l'originale apre la Grotta segreta: finché non c'è, lì sotto sta il tesoro della fascia accanto.
func dig(roll: float, level: int) -> Find:
	var found := Find.new()
	if roll < 0.15:
		found.item = gear(level + 3, LEGENDARY)
	elif roll < 0.35:
		found.item = gear(level + 1, EPIC if roll < 0.22 else RARE if roll < 0.29 else COMMON)
	elif roll < 0.55:
		found.potions = 1 if roll < 0.45 else 2
	else:
		found.gold = roundi((15.0 + roll * 45.0) * (1.0 + level * 0.3))
	return found


# --- nemici

## [param level] è quello della zona, [param is_night] vale solo all'aperto, [param bonus] è la somma delle maledizioni.
func spoils(foe: Foe, level: int, difficulty: int, run: int = 0, is_night: bool = false, bonus: float = 0.0) -> Spoils:
	var rules: Dictionary = GameTables.list("combattimento", "DFS")[difficulty]
	var got := Spoils.new()
	got.xp = roundi(foe.xp * (rules["x"] as float) * (NIGHT_XP if is_night else 1.0))
	got.xp = roundi(got.xp * (1.0 + bonus))
	got.gold = roundi(dice.between(2, 6 + level * 3) * (6 if foe.is_boss else 1) * (1.0 + run * GOLD_PER_RUN))
	if foe.is_boss:
		got.gear.append(unique_of(foe.kind, level))
		got.gear.append(gear(level + 1, EPIC))
	elif dice.chance(DROP * (rules["lt"] as float)):
		got.gear.append(gear(level + 1))
	got.potions = 1 if dice.chance(POTION) else 0
	if foe.is_champion:
		got.gold += dice.between(10, 20 + level * 4)
		got.gear.append(gear(level + 1, RARE))
	got.gold += roundi(got.gold * bonus)
	if not foe.is_boss and bonus > 0.0 and dice.chance(bonus * CURSED_DROP):
		got.gear.append(gear(level + 1, RARE if bonus >= CURSED_WELL else COMMON))
	got.element = foe.element
	got.essences = dice.between(4, 7) if foe.is_boss else 1 if dice.chance(ESSENCE_CHAMPION if foe.is_champion else ESSENCE) else 0
	return got
