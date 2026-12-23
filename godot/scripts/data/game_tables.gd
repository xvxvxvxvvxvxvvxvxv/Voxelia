class_name GameTables
extends RefCounted
## Legge le tabelle estratte dall'originale (data/tables). È l'unica porta: chi vuole un numero dell'originale passa di qui.

const FOLDER: String = "res://data/tables"

static var _domains: Dictionary[String, Dictionary] = {}


## Una tabella con il suo nome originale, per esempio [code]table("dungeon", "DG")[/code].
static func table(domain: String, name: String) -> Dictionary:
	return _domain(domain)[name]


## Una tabella che è un elenco, per esempio le difficoltà.
static func list(domain: String, name: String) -> Array:
	return _domain(domain)[name]


static func _domain(domain: String) -> Dictionary:
	if not _domains.has(domain):
		_domains[domain] = JSON.parse_string(FileAccess.get_file_as_string(FOLDER.path_join(domain + ".json")))
	return _domains[domain]
