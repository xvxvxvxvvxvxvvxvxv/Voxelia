class_name Curse
extends RefCounted
## Le maledizioni che si possono accettare sulla soglia di un dungeon: più duro, ma più oro, esperienza e oggetti.
## Finiscono uscendo. Dati dalla tabella MAL43 dell'originale.

const SWIFT: StringName = &"veloci"
const FURY: StringName = &"furia"
const HORDE: StringName = &"orda"
const THIRST: StringName = &"secco"
const FRAIL: StringName = &"fragile"
## Quanti nemici in più porta l'orda.
const CROWD: float = 1.5
## Da scegliere per ora non c'è [constant FRAIL]: la vita massima si calcola in [HeroSheet], che non sa ancora ridurla.
const MISSING: Array[StringName] = [FRAIL]

var id: StringName
## Nome e spiegazione in italiano: sono anche le chiavi della traduzione.
var title: String
var text: String
## Quanto bottino in più: 0,2 è il 20%.
var bonus: float


## Quelle che si possono scegliere.
static func all() -> Array[Curse]:
	var list: Array[Curse] = []
	for entry: Dictionary in GameTables.list("dungeon", "MAL43"):
		if StringName(entry["k"] as String) in MISSING:
			continue
		var curse := Curse.new()
		curse.id = StringName(entry["k"] as String)
		curse.title = entry["n"]
		curse.text = entry["d"]
		curse.bonus = entry["b"]
		list.append(curse)
	return list


## Il bottino in più di quelle accettate, sommate.
static func bonus_of(accepted: Array[StringName]) -> float:
	var total: float = 0.0
	for curse: Curse in all():
		if curse.id in accepted:
			total += curse.bonus
	return total
