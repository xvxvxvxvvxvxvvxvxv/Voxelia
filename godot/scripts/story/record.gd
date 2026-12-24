class_name Record
extends RefCounted
## Legge i campi di un salvataggio senza fidarsi: un campo che manca, o di un altro tipo, vale il suo valore di partenza.
## Il JSON non distingue interi e decimali, quindi i numeri interi si chiedono con [method whole].

## Oltre questo numero un decimale non conta più di uno in uno, e JavaScript nemmeno.
const LARGEST: float = 1.0 * ((1 << 53) - 1)


static func number(data: Dictionary, field: String, otherwise: float = 0.0) -> float:
	var value: Variant = data.get(field)
	if value is int or value is float:
		return value if is_finite(value) else otherwise
	return float(value) if value is bool else otherwise


static func whole(data: Dictionary, field: String, otherwise: int = 0) -> int:
	return int(clampf(number(data, field, otherwise), -LARGEST, LARGEST))


static func text(data: Dictionary, field: String, otherwise: String = "") -> String:
	var value: Variant = data.get(field)
	return value if value is String else otherwise


static func table(data: Dictionary, field: String) -> Dictionary:
	var value: Variant = data.get(field)
	return value if value is Dictionary else {}


static func list(data: Dictionary, field: String) -> Array:
	var value: Variant = data.get(field)
	return value if value is Array else []


## Un elenco di nomi, senza doppioni.
static func names(data: Dictionary, field: String) -> Array[String]:
	var found: Array[String] = []
	for value: Variant in list(data, field):
		if value is String and value not in found:
			found.append(value)
	return found


## Un conto per nome, senza i numeri negativi.
static func counts(data: Dictionary, field: String) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = {}
	var source: Dictionary = table(data, field)
	for id: Variant in source:
		var amount: int = whole(source, id)
		if amount > 0:
			found[str(id)] = amount
	return found
