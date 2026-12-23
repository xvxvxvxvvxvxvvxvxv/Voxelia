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
	const GALLERY: String = "res://scenes/art/gallery.tscn"
	var shots: Dictionary[String, PhotoShot] = {
		"base": PhotoShot.new("res://scenes/ui/foundation_screen.tscn"),
		"vetrina": PhotoShot.new("res://scenes/art/showcase.tscn"),
	}
	# Le tre direzioni artistiche della tappa 2, ognuna in tre scatti.
	for i: int in 3:
		var direction: String = ["bottega", "vetrata", "arazzo"][i]
		shots[direction + "_piazza"] = PhotoShot.new(GALLERY, {&"direction": i + 1, &"place": ArtStage.TOWN})
		shots[direction + "_dungeon"] = PhotoShot.new(GALLERY, {&"direction": i + 1, &"place": ArtStage.DUNGEON})
		shots[direction + "_zaino"] = PhotoShot.new(GALLERY, {&"direction": i + 1, &"place": ArtStage.TOWN, &"bag_open": true})
	return shots
