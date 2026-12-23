extends Node
## Autoload [code]Settings[/code]: tiene le preferenze del giocatore e le applica al motore.
## Le modifiche valgono subito; finiscono su disco solo con [method save].

const PATH: String = "user://impostazioni.cfg"

var current: PlayerSettings = PlayerSettings.new()
## Il tema del gioco com'è stato disegnato, prima di ingrandire le scritte.
var base_theme: Theme:
	set(value):
		base_theme = value
		_apply(&"text_scale")


func _ready() -> void:
	current = PlayerSettings.load_from(PATH)
	current.changed.connect(_apply)
	_apply(&"language")
	base_theme = ThemeDB.get_project_theme()


func save() -> void:
	var error: Error = current.save_to(PATH)
	if error != OK:
		push_error("non riesco a salvare le impostazioni: %s" % error_string(error))


func _apply(key: StringName) -> void:
	match key:
		&"language":
			TranslationServer.set_locale(current.language)
		&"text_scale":
			if base_theme != null:
				get_window().theme = ThemeScaler.scaled(base_theme, current.text_scale)
