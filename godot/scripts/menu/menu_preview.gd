class_name MenuPreview
extends Node
## I fogli della Storia da fotografare, con una partita di prova in una cartella tutta loro:
## «--foto=storia --foglio=continua», oppure eroe, viso, mantello, lettere, sostituisci, ultima, rovinato, dopo (il menu dopo un filmato).

const MENU: String = "res://scenes/menu/main_menu.tscn"
const FOLDER: String = "user://prove/foto"

var _menu: MainMenu


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	var sheet: String = CommandLine.of_game().text("foglio", "continua")
	var store := SaveStore.new(FOLDER)
	store.erase()
	if sheet == "rovinato":
		DirAccess.make_dir_recursive_absolute(FOLDER)
		FileAccess.open(FOLDER.path_join(SaveStore.FILE), FileAccess.WRITE).store_string("{\"format\":")
	elif sheet != "eroe":
		store.save(_sample())
	_menu = (load(MENU) as PackedScene).instantiate()
	_menu.store = store
	_menu.first_page = null if sheet == "dopo" else StoryPage if sheet in ["continua", "rovinato"] else NewHeroPage
	add_child(_menu)
	await get_tree().create_timer(0.5).timeout
	await _set_up(sheet)
	await get_tree().create_timer(1.4).timeout
	remove_from_group(PhotoMode.BUSY_GROUP)


func _set_up(sheet: String) -> void:
	var page := _menu.page as NewHeroPage
	match sheet:
		"dopo":
			# Il banco dopo un filmato: le tinte del mondo devono essere tornate quelle di prima.
			_menu.play_film("fr_tana")
			while _menu.pages.is_open():
				if _menu.pages.top() is FilmPlayer:
					(_menu.pages.top() as FilmPlayer).skip()
				elif _menu.pages.top() is LoadingScreen:
					(_menu.pages.top() as LoadingScreen).pace.skip()
				await get_tree().process_frame
		"viso", "mantello":
			(page.rows[&"ca"] as SwatchRow).choose(6)
			(page.rows[&"hs"] as ChoiceRow).choose(2)
			page.rows[&"hc" if sheet == "viso" else &"ca"].grab_focus()
		"lettere":
			InputDevice.current = InputDevice.Kind.GAMEPAD
			page.name_row.write("Ari")
			page.name_row.confirm()
		"sostituisci", "ultima":
			page.name_row.write("Bruna")
			page.begin_button.pressed.emit()
			if sheet == "ultima":
				await get_tree().process_frame
				(_menu.page as ReplacePage).danger.pressed.emit()


## Un eroe a metà strada, con addosso qualcosa.
static func _sample() -> Journey:
	var hero: HeroSheet = HeroSheet.sample()
	var story := StoryProgress.new()
	story.stage = StoryProgress.Stage.SHARDS
	story.shards = ["tana", "cripta"]
	var journey := Journey.new(hero, story)
	journey.hero_name = "Lyra"
	journey.look = HeroLook.clean({"hs": 2, "hc": 4, "ca": 2})
	journey.playtime = 9720.0
	return journey
