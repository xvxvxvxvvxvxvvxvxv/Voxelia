class_name HeroLook
extends RefCounted
## L'aspetto dell'eroe: undici scelte, solo estetiche. Ogni scelta è il posto di una voce negli elenchi di [code]aspetto.json[/code].

const HELMET: StringName = &"hh"
const CHRISTMAS_HAT: StringName = &"xh"


## Le chiavi, nell'ordine dell'originale: «sk» pelle, «hs» capelli, «hc» il loro colore, «ec» occhi, «bd» barba, «tu» tunica,
## «pa» pantaloni, «ca» mantello, «sz» corporatura, «hh» elmo nascosto, «xh» cappello di Natale.
static func keys() -> Array[StringName]:
	var found: Array[StringName] = []
	for key: String in GameTables.list("aspetto", "APK"):
		found.append(StringName(key))
	return found


static func standard() -> Dictionary[StringName, int]:
	return clean({})


## Le voci di una scelta: colori («#ffdfc0», null = niente) o parole da tradurre.
static func choices(key: StringName) -> Array:
	var group: Dictionary = GameTables.table("aspetto", "APO")[str(key)]
	return group["c"] if group.has("c") else group["o"]


static func title(key: StringName) -> Phrase:
	return Phrase.new(GameTables.table("aspetto", "APO")[str(key)]["n"])


## Un aspetto valido da quello che si trova in un salvataggio: un dizionario o un elenco nell'ordine di [method keys].
## Quello che manca è quello di partenza, quello che esce dall'elenco si ferma al bordo, quello che non è un numero vale zero.
static func clean(source: Variant) -> Dictionary[StringName, int]:
	var look: Dictionary[StringName, int] = {}
	var order: Array[StringName] = keys()
	for i: int in order.size():
		var key: StringName = order[i]
		var value: Variant = GameTables.table("aspetto", "APD")[str(key)]
		if source is Dictionary:
			for name: Variant in [key, str(key)]:
				value = (source as Dictionary).get(name, value)
		elif source is Array and i < (source as Array).size():
			value = source[i]
		look[key] = clampi(floori(Record.number({"value": value}, "value")), 0, choices(key).size() - 1)
	return look


## Un aspetto a caso. L'elmo e il cappello di Natale restano come sono.
static func random(dice: SeededRandom, now: Dictionary[StringName, int]) -> Dictionary[StringName, int]:
	var look: Dictionary[StringName, int] = now.duplicate()
	for key: StringName in keys():
		if key not in [HELMET, CHRISTMAS_HAT]:
			look[key] = dice.index(choices(key).size())
	return look
