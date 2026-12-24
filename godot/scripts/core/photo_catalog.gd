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
	const MENU: String = "res://scenes/menu/main_menu.tscn"
	const WINDOWS: String = "res://scenes/art/window_showcase.tscn"
	var shots: Dictionary[String, PhotoShot] = {
		"base": PhotoShot.new("res://scenes/ui/foundation_screen.tscn"),
		"vetrina": PhotoShot.new("res://scenes/art/showcase.tscn"),
		"pose": PhotoShot.new("res://scenes/art/pose_sheet.tscn"),
		"guardaroba": PhotoShot.new("res://scenes/art/wardrobe_sheet.tscn"),
		"cose": PhotoShot.new("res://scenes/art/things_sheet.tscn"),
		"piazza": PhotoShot.new(GALLERY, {&"place": ArtStage.TOWN}),
		"foresta": PhotoShot.new(GALLERY, {&"place": ArtStage.FOREST}),
		"dungeon": PhotoShot.new(GALLERY, {&"place": ArtStage.DUNGEON}),
		"tana": PhotoShot.new("res://scenes/play/expedition.tscn", {&"zone": "tana@1"}),
		"bosco": PhotoShot.new("res://scenes/play/expedition.tscn", {&"zone": "forest"}),
		"gioco": PhotoShot.new("res://scenes/play/game_preview.tscn"),
		"menu": PhotoShot.new(MENU),
		"storia": PhotoShot.new("res://scenes/menu/menu_preview.tscn"),
		"impostazioni": PhotoShot.new(MENU, {&"first_page": SettingsPage}),
		"comandi": PhotoShot.new(MENU, {&"first_page": ControlsPage}),
		"filmato": PhotoShot.new("res://scenes/play/film_preview.tscn"),
		"caricamento": PhotoShot.new("res://scenes/play/loading_preview.tscn"),
		"zaino": PhotoShot.new(GALLERY, {&"place": ArtStage.TOWN, &"bag_open": true}),
		"confronto": PhotoShot.new("res://scenes/audio/confronto.tscn"),
		"confronto_boss": PhotoShot.new("res://scenes/audio/confronto.tscn", {&"opening": &"grugnak"}),
		"avvisi": PhotoShot.new(WINDOWS),
		"avvisi_bosco": PhotoShot.new(WINDOWS, {&"zone": "forest"}),
		"avvisi_tana": PhotoShot.new(WINDOWS, {&"zone": "tana@1"}),
		"mappa": PhotoShot.new(WINDOWS, {&"first": &"map"}),
		"mappa_bosco": PhotoShot.new(WINDOWS, {&"first": &"map", &"zone": "forest"}),
		"mappa_tana": PhotoShot.new(WINDOWS, {&"first": &"map", &"zone": "tana@1"}),
		"pausa": PhotoShot.new(WINDOWS, {&"first": &"pause"}),
		"missioni": PhotoShot.new(WINDOWS, {&"first": &"quests", &"is_late": false}),
		"missioni_abbandona": PhotoShot.new(WINDOWS, {&"first": &"quests", &"is_late": false, &"is_asking": true}),
		"diario": PhotoShot.new(WINDOWS, {&"first": &"diary"}),
		"diario_pagine": PhotoShot.new(WINDOWS, {&"first": &"diary", &"diary_tab": 1}),
		"diario_segreti": PhotoShot.new(WINDOWS, {&"first": &"diary", &"diary_tab": 2}),
		"diario_cronaca": PhotoShot.new(WINDOWS, {&"first": &"diary", &"diary_tab": 3}),
	}
	# Ogni finestra davanti al suo posto: «--foto=finestra_re».
	for window: StringName in TalkShowcase.SCENES:
		shots["finestra_" + window] = PhotoShot.new("res://scenes/play/talk_showcase.tscn", {&"window": window})
	# Ogni interno si fotografa con il suo id: «--foto=in_castle,in_smith».
	for zone_id: String in InteriorBuilder.ids():
		shots[zone_id] = PhotoShot.new(GALLERY, {&"place": StringName(zone_id)})
	return shots
