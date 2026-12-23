class_name FoundationScreen
extends Control
## Schermata provvisoria della tappa 0: dice solo che il progetto è vivo. Sparisce con la tappa 2.

@onready var _version: Label = %Version


func _ready() -> void:
	var version: String = ProjectSettings.get_setting("application/config/version")
	_version.text = tr("foundation.version").format([version])
