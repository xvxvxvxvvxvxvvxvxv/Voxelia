class_name SettingsPage
extends MenuPage
## Le impostazioni. Ogni cambio si vede subito; uscendo si salvano.

const LANGUAGE_NAMES: PackedStringArray = ["English", "Italiano"]
const VISIONS: PackedStringArray = ["Normale", "settings.vision.protan", "settings.vision.deutan", "settings.vision.tritan"]
const MUSICS: PackedStringArray = ["settings.music.new", "settings.music.original"]
const QUALITIES: PackedStringArray = ["Bassa", "Media", "Alta"]

var rows: Dictionary[StringName, OptionRow] = {}


func _init() -> void:
	super("Impostazioni")
	var now: PlayerSettings = Settings.current
	_choice(&"language", "Lingua", LANGUAGE_NAMES, PlayerSettings.LANGUAGES.find(now.language), func(i: int) -> void: now.language = PlayerSettings.LANGUAGES[i], true)
	_amount(&"text_scale", PlayerSettings.MIN_TEXT_SCALE, PlayerSettings.MAX_TEXT_SCALE, 0.1, WorkshopCraft.BLUE)
	_choice(&"color_vision", "settings.color_vision", VISIONS, now.color_vision, func(i: int) -> void: now.color_vision = i as PlayerSettings.ColorVision)
	_choice(&"quality", "Qualità", QUALITIES, now.quality, func(i: int) -> void: now.quality = i as PlayerSettings.Quality)
	_choice(&"fullscreen", "settings.fullscreen", ["settings.off", "settings.on"], int(now.fullscreen), func(i: int) -> void: now.fullscreen = i == 1)
	_amount(&"shake", 0.0, 1.0, 0.2, WorkshopCraft.RED)
	_choice(&"music_style", "settings.music_style", MUSICS, now.music_style, func(i: int) -> void: now.music_style = i as PlayerSettings.MusicStyle)
	for key: StringName in PlayerSettings.VOLUMES:
		_amount(key, 0.0, 1.0, 0.1, WorkshopCraft.BLUE)


func _choice(key: StringName, text: String, options: PackedStringArray, current: int, apply: Callable, is_own_name: bool = false) -> void:
	_add(key, ChoiceRow.new(text, "settings.%s.help" % key, options, current, is_own_name), apply)


func _amount(key: StringName, low: float, high: float, unit: float, paint: Color) -> void:
	var now: PlayerSettings = Settings.current
	_add(key, CubeRow.new("settings.%s" % key, "settings.%s.help" % key, low, high, unit, now.get(key) as float, paint), func(value: float) -> void: now.set(key, value))


func _add(key: StringName, row: OptionRow, apply: Callable) -> void:
	rows[key] = row
	row.picked.connect(apply)
	row.looked_at.connect(func() -> void: explain(row.help))
	body.add_child(row)


func _on_leave() -> void:
	Settings.save()
