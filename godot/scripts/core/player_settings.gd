class_name PlayerSettings
extends RefCounted
## Le preferenze del giocatore. Non tocca il motore: le applica l'autoload [code]Settings[/code].

signal changed(key: StringName)

enum ColorVision { NORMAL, PROTANOPIA, DEUTERANOPIA, TRITANOPIA }
enum Quality { LOW, MEDIUM, HIGH }
## La musica rifatta o quella del gioco di prima.
enum MusicStyle { NEW, ORIGINAL }

const LANGUAGES: PackedStringArray = ["en", "it"]
const DEFAULT_LANGUAGE: String = "en"
const MIN_TEXT_SCALE: float = 0.8
const MAX_TEXT_SCALE: float = 1.6
const SECTION: String = "gioco"
## I volumi, da 0 (muto) a 1. Ognuno regola il canale con lo stesso nome.
const VOLUMES: Array[StringName] = [
	&"master_volume", &"music_volume", &"effects_volume", &"ambience_volume", &"voices_volume", &"interface_volume",
]

var language: String = DEFAULT_LANGUAGE:
	set(value):
		var valid: String = value if value in LANGUAGES else DEFAULT_LANGUAGE
		if valid != language:
			language = valid
			changed.emit(&"language")

var text_scale: float = 1.0:
	set(value):
		var valid: float = clampf(value, MIN_TEXT_SCALE, MAX_TEXT_SCALE)
		if not is_equal_approx(valid, text_scale):
			text_scale = valid
			changed.emit(&"text_scale")

var color_vision: ColorVision = ColorVision.NORMAL:
	set(value):
		var valid: ColorVision = value if value in ColorVision.values() else ColorVision.NORMAL
		if valid != color_vision:
			color_vision = valid
			changed.emit(&"color_vision")

var quality: Quality = Quality.HIGH:
	set(value):
		var valid: Quality = value if value in Quality.values() else Quality.HIGH
		if valid != quality:
			quality = valid
			changed.emit(&"quality")

## Quanto trema la visuale nei colpi: zero per chi ne soffre.
var shake: float = 1.0:
	set(value):
		var valid: float = clampf(value, 0.0, 1.0)
		if not is_equal_approx(valid, shake):
			shake = valid
			changed.emit(&"shake")

var fullscreen: bool = false:
	set(value):
		if value != fullscreen:
			fullscreen = value
			changed.emit(&"fullscreen")

var music_style: MusicStyle = MusicStyle.NEW:
	set(value):
		var valid: MusicStyle = value if value in MusicStyle.values() else MusicStyle.NEW
		if valid != music_style:
			music_style = valid
			changed.emit(&"music_style")

var master_volume: float = 0.9:
	set(value):
		var valid: float = _volume(value)
		if not is_equal_approx(valid, master_volume):
			master_volume = valid
			changed.emit(&"master_volume")

var music_volume: float = 0.7:
	set(value):
		var valid: float = _volume(value)
		if not is_equal_approx(valid, music_volume):
			music_volume = valid
			changed.emit(&"music_volume")

var effects_volume: float = 0.9:
	set(value):
		var valid: float = _volume(value)
		if not is_equal_approx(valid, effects_volume):
			effects_volume = valid
			changed.emit(&"effects_volume")

var ambience_volume: float = 0.8:
	set(value):
		var valid: float = _volume(value)
		if not is_equal_approx(valid, ambience_volume):
			ambience_volume = valid
			changed.emit(&"ambience_volume")

var voices_volume: float = 0.9:
	set(value):
		var valid: float = _volume(value)
		if not is_equal_approx(valid, voices_volume):
			voices_volume = valid
			changed.emit(&"voices_volume")

var interface_volume: float = 0.8:
	set(value):
		var valid: float = _volume(value)
		if not is_equal_approx(valid, interface_volume):
			interface_volume = valid
			changed.emit(&"interface_volume")


func save_to(path: String) -> Error:
	var file := ConfigFile.new()
	file.set_value(SECTION, "language", language)
	file.set_value(SECTION, "text_scale", text_scale)
	file.set_value(SECTION, "color_vision", int(color_vision))
	file.set_value(SECTION, "quality", int(quality))
	file.set_value(SECTION, "shake", shake)
	file.set_value(SECTION, "fullscreen", fullscreen)
	file.set_value(SECTION, "music_style", int(music_style))
	for key: StringName in VOLUMES:
		file.set_value(SECTION, key, get(key))
	return file.save(path)


## Legge le preferenze da un file. Quello che manca o non ha senso torna al valore di partenza.
static func load_from(path: String) -> PlayerSettings:
	var settings := PlayerSettings.new()
	var file := ConfigFile.new()
	if not FileAccess.file_exists(path) or file.load(path) != OK:
		return settings
	var saved_language: Variant = file.get_value(SECTION, "language", settings.language)
	if saved_language is String:
		settings.language = saved_language
	var saved_scale: Variant = file.get_value(SECTION, "text_scale", settings.text_scale)
	if saved_scale is float:
		settings.text_scale = saved_scale
	var saved_vision: Variant = file.get_value(SECTION, "color_vision", int(settings.color_vision))
	if saved_vision is int and saved_vision in ColorVision.values():
		settings.color_vision = saved_vision
	var saved_quality: Variant = file.get_value(SECTION, "quality", int(settings.quality))
	if saved_quality is int and saved_quality in Quality.values():
		settings.quality = saved_quality
	var saved_shake: Variant = file.get_value(SECTION, "shake", settings.shake)
	if saved_shake is float:
		settings.shake = saved_shake
	settings.fullscreen = file.get_value(SECTION, "fullscreen", false) is bool and file.get_value(SECTION, "fullscreen", false)
	var saved_music: Variant = file.get_value(SECTION, "music_style", int(settings.music_style))
	if saved_music is int and saved_music in MusicStyle.values():
		settings.music_style = saved_music
	for key: StringName in VOLUMES:
		var saved_volume: Variant = file.get_value(SECTION, key, settings.get(key))
		if saved_volume is float or saved_volume is int:
			settings.set(key, saved_volume)
	return settings


# Un numero che non è un numero non deve arrivare al mixer.
static func _volume(value: float) -> float:
	return clampf(value, 0.0, 1.0) if is_finite(value) else 0.0
