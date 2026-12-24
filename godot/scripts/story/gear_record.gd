class_name GearRecord
extends RefCounted
## Scrive e rilegge un pezzo di equipaggiamento, nel salvataggio del remake e in quello dell'originale.
## Nel primo finisce ogni proprietà di [GearItem], anche quelle che si aggiungeranno. Quello che l'originale sa e il remake no (il seme di
## un oggetto unico, il titolo di un'arma) resta attaccato al pezzo e torna uguale nel file esportato.

## Dove stanno, sul pezzo, i campi dell'originale che il remake non usa.
const EXTRAS: StringName = &"original"
## I nomi dei campi dell'originale: quello del remake, il minimo e il massimo (gli stessi che l'originale accetta dalla rete).
const NUMBERS: Dictionary[String, Array] = {
	"r": [&"rarity", 0, 4], "v": [&"base", 1, 99999], "p": [&"price", 0, 999999], "up": [&"upgrade", 0, 5], "cr": [&"critical", 0, 50],
	"hp": [&"life", 0, 9999], "ml": [&"mastery", 0, GearItem.MASTERY_MAX], "wx": [&"mastery_hits", 0, 99999], "elv": [&"element_level", 1, 5],
}
## I numeri che ogni pezzo dell'originale ha sempre, anche quando valgono zero.
const ALWAYS: Array[String] = ["r", "v", "p"]
const NAME_LIMIT: int = 96


# ---------------------------------------------------------------- il remake
static func to_data(item: GearItem) -> Dictionary:
	var data: Dictionary = {}
	for property: Dictionary in _properties(item):
		var value: Variant = item.get(property["name"])
		data[property["name"]] = str(value) if value is StringName else value
	if item.has_meta(EXTRAS):
		data["original"] = item.get_meta(EXTRAS)
	return data


## Null se non è un pezzo che si può tenere.
static func from_data(source: Variant) -> GearItem:
	var data: Dictionary = source if source is Dictionary else {}
	if StringName(Record.text(data, "slot")) not in GearItem.SLOTS or Record.text(data, "name").is_empty():
		return null
	var item := GearItem.new()
	for property: Dictionary in _properties(item):
		var field: String = property["name"]
		match property["type"]:
			TYPE_INT:
				item.set(field, Record.whole(data, field, item.get(field)))
			TYPE_FLOAT:
				item.set(field, Record.number(data, field, item.get(field)))
			TYPE_BOOL:
				item.set(field, Record.number(data, field, float(item.get(field) as bool)) != 0.0)
			TYPE_STRING, TYPE_STRING_NAME:
				item.set(field, Record.text(data, field, str(item.get(field))))
			_:
				if data.has(field) and typeof(data[field]) == property["type"]:
					_fill(item, field, data[field])
	if data.get("original") is Dictionary:
		item.set_meta(EXTRAS, data["original"])
	return item


## Gli elenchi con un tipo non accettano un elenco qualunque: si riempie quello che c'è.
static func _fill(item: GearItem, field: String, value: Variant) -> void:
	var mine: Variant = item.get(field)
	if mine is Array:
		(mine as Array).assign(value)
	elif mine is Dictionary:
		(mine as Dictionary).assign(value)
	else:
		item.set(field, value)


## Le proprietà scritte da noi nella classe, non quelle di ogni risorsa.
static func _properties(item: GearItem) -> Array[Dictionary]:
	return item.get_property_list().filter(func(property: Dictionary) -> bool:
		return property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["usage"] & PROPERTY_USAGE_STORAGE)


# ---------------------------------------------------------------- l'originale
static func to_original(item: GearItem) -> Dictionary:
	var data: Dictionary = {}
	var extras: Dictionary = item.get_meta(EXTRAS, {})
	if extras.has("u"):
		data["u"] = extras["u"]
	data["s"] = str(item.slot)
	# L'originale tiene il simbolo dell'elemento nel nome, così si vede in ogni elenco.
	data["n"] = item.name if item.element.is_empty() else "%s %s" % [item.name, _symbol(item.element)]
	for field: String in NUMBERS:
		var value: int = item.get(NUMBERS[field][0])
		if (value != 0 and field != "elv") or field in ALWAYS:
			data[field] = value
	if not item.element.is_empty():
		data["el"] = str(item.element)
		data["elv"] = item.element_level
	if item.arena:
		data["ar"] = 1
	if item.locked:
		data["lk"] = 1
	if not item.blend.is_empty():
		data["mx55"] = "%s~%s~%d" % [item.type, item.blend, item.blend_tint]
	data.merge(extras)
	return data


## Ripulisce un pezzo dell'originale: numeri nei loro limiti, nomi corti e senza segni di marcatura. Null se non è un pezzo.
static func from_original(source: Variant) -> GearItem:
	var data: Dictionary = source if source is Dictionary else {}
	if StringName(Record.text(data, "s")) not in GearItem.SLOTS:
		return null
	var item := GearItem.new()
	item.slot = Record.text(data, "s")
	item.name = Record.text(data, "n").replace("<", "").replace(">", "").strip_escapes().strip_edges().left(NAME_LIMIT)
	if item.name.is_empty():
		item.name = GameTables.table("oggetti", "SLOTN")[str(item.slot)]
	for field: String in NUMBERS:
		var rule: Array = NUMBERS[field]
		item.set(rule[0], clampi(roundi(Record.number(data, field, rule[1])), rule[1], rule[2]))
	var element: String = Record.text(data, "el")
	if item.slot == GearItem.WEAPON and GameTables.table("combattimento", "EL55").has(element):
		item.element = element
		item.name = item.name.trim_suffix(_symbol(element)).strip_edges()
	item.arena = Record.number(data, "ar") != 0.0
	item.locked = Record.number(data, "lk") != 0.0
	var extras: Dictionary = {}
	for field: String in data:
		if field not in ["s", "n", "el", "ar", "lk", "mx55"] and not NUMBERS.has(field) and _is_small(data[field]):
			extras[field] = data[field]
	_shape(item, Record.text(data, "mx55"))
	if not extras.is_empty():
		item.set_meta(EXTRAS, extras)
	return item


static func _symbol(element: StringName) -> String:
	return GameTables.table("combattimento", "EL55")[str(element)]["i"]


## I pezzi dell'originale hanno solo numeri e parole corte: il resto non ce l'ha messo il gioco.
static func _is_small(value: Variant) -> bool:
	return value is float or value is bool or (value is String and (value as String).length() <= NAME_LIMIT)


## La forma non è scritta nei salvataggi dell'originale: si capisce dal nome. Solo le chimere dicono la loro, «swd~axe~3»: due forme
## fuse insieme e la tinta dell'innesto.
static func _shape(item: GearItem, chimera: String) -> void:
	var known: Array = GameTables.table("aspetto", "EQT")[str(item.slot)]
	var parts: PackedStringArray = chimera.split("~")
	if parts.size() == 3 and parts[0] in known and parts[1] in known:
		item.type = parts[0]
		item.blend = parts[1]
		item.blend_tint = clampi(parts[2].to_int(), 0, GameTables.list("oggetti", "MX55C").size() - 1)
	else:
		item.type = GearItem.type_of(item.slot, item.name)
