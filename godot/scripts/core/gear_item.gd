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
const MASTERY_MAX: int = 10
## Quello che finisce nel salvataggio.
const FIELDS: Array[String] = ["name", "slot", "type", "rarity", "base", "upgrade", "mastery", "mastery_hits", "critical", "life", "price",
	"locked", "arena", "element", "element_level", "blend", "blend_tint"]
## La forma di chi non ha nel nome nessuna delle parole di [constant NAMED].
const PLAIN: Dictionary[StringName, StringName] = {WEAPON: &"swd", HELMET: &"helm", ARMOR: &"plate", SHIELD: &"kite"}
const NAMED: Dictionary[StringName, Dictionary] = {
	WEAPON: {"Pugnale": &"dag", "Stocco": &"dag", "Pungiglione": &"dag", "Daga": &"dag", "Coltello": &"dag", "Ascia": &"axe", "Mannaia": &"axe",
		"Martello": &"ham", "Clava": &"ham", "Mazza": &"ham", "Randello": &"ham", "Maglio": &"ham", "Lancia": &"spr", "Alabarda": &"spr",
		"Picca": &"spr", "Tridente": &"tri", "Bastone": &"stf", "Scettro": &"stf", "Bacchetta": &"stf", "Verga": &"stf", "Falce": &"scy"},
	HELMET: {"Corona": &"crn", "Diadema": &"crn", "Tiara": &"crn", "Cappuccio": &"hood", "Maschera": &"mask"},
	ARMOR: {"Tunica": &"robe", "Veste": &"robe", "Cotta": &"mail", "Giaco": &"mail"},
	SHIELD: {"Brocchiere": &"buck", "Rotella": &"buck", "Pavese": &"pav"},
}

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
## L'elemento di un'arma, vuoto se non ne ha, e la sua forza da 1 a 5.
@export var element: StringName = &""
@export_range(1, 5) var element_level: int = 1
## I colpi andati a segno verso il prossimo grado di maestria.
@export var mastery_hits: int = 0
## Vinto nell'arena: non si vende e non si cede.
@export var arena: bool = false
## Il secondo tipo di un pezzo chimera, fatto di due forme; vuoto negli altri. [member type] resta il primo.
@export var blend: StringName = &""
## Quale delle sei tinte dell'innesto (tabella MX55C).
@export var blend_tint: int = 0


## Tollera i campi che mancano: restano quelli di un oggetto nuovo.
static func from_data(data: Dictionary) -> GearItem:
	var item := GearItem.new()
	for field: String in FIELDS:
		if data.has(field):
			item.set(field, data[field])
	return item


func to_data() -> Dictionary:
	var data: Dictionary = {}
	for field: String in FIELDS:
		var value: Variant = get(field)
		data[field] = String(value as StringName) if value is StringName else value
	return data


## La forma che va con un nome italiano: «Mannaia di Grugnak» è un'ascia. Prima i nomi dell'armeria, poi quelli classici.
static func type_of(for_slot: StringName, italian_name: String) -> StringName:
	for entry: Array in GameTables.table("oggetti", "ARM8N")[String(for_slot)]:
		if (entry[0] as String) in italian_name:
			return StringName(entry[1] as String)
	for word: String in NAMED[for_slot]:
		if word in italian_name:
			return NAMED[for_slot][word]
	return PLAIN[for_slot]


## Attacco per le armi, difesa per il resto.
func power() -> int:
	return roundi(base * (1.0 + UPGRADE_STEP * upgrade) * (1.0 + MASTERY_STEP * mastery))


## Quanti colpi servono per salire da un grado di maestria al successivo.
static func hits_for_mastery(rank: int) -> int:
	return roundi(20.0 * pow(rank + 1.0, 1.5))


## Un colpo andato a segno con quest'arma. Restituisce vero se la maestria sale.
func practice() -> bool:
	if mastery >= MASTERY_MAX:
		return false
	mastery_hits += 1
	if mastery_hits < hits_for_mastery(mastery):
		return false
	mastery_hits = 0
	mastery += 1
	return true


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
