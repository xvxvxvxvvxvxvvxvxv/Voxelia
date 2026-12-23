class_name PhotoCatalog
extends RefCounted
## L'elenco delle foto che si possono chiedere con «--foto=nome».


static func names() -> PackedStringArray:
	return PackedStringArray(_shots().keys())


static func shot(shot_name: String) -> PhotoShot:
	var shots: Dictionary[String, PhotoShot] = _shots()
	if not shot_name in shots:
		push_error("foto sconosciuta: «%s». Ci sono: %s" % [shot_name, ", ".join(names())])
		return null
	return shots[shot_name]


static func _shots() -> Dictionary[String, PhotoShot]:
	return {
		"base": PhotoShot.new("res://scenes/ui/foundation_screen.tscn"),
	}
