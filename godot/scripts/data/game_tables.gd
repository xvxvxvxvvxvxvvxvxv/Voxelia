class_name GameTables
extends RefCounted
## Legge le tabelle estratte dall'originale (data/tables). Le usano solo l'importazione dei dati e le prove:
## il gioco carica le risorse già tipizzate.

const FOLDER: String = "res://data/tables"

static var _domains: Dictionary[String, Dictionary] = {}


## Una tabella con il suo nome originale, per esempio [code]table("dungeon", "DG")[/code].
static func table(domain: String, name: String) -> Dictionary:
	if not _domains.has(domain):
		_domains[domain] = JSON.parse_string(FileAccess.get_file_as_string(FOLDER.path_join(domain + ".json")))
	return _domains[domain][name]
