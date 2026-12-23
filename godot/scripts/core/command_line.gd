class_name CommandLine
extends RefCounted
## Le opzioni «--nome=valore» scritte dopo «--» sulla riga di comando.

var _options: Dictionary[String, String] = {}


func _init(arguments: PackedStringArray) -> void:
	for argument: String in arguments:
		if not argument.begins_with("--"):
			continue
		var equal: int = argument.find("=")
		if equal < 0:
			_options[argument.trim_prefix("--")] = ""
		else:
			_options[argument.substr(2, equal - 2)] = argument.substr(equal + 1)


## Le opzioni con cui è stato lanciato il gioco.
static func of_game() -> CommandLine:
	return CommandLine.new(OS.get_cmdline_user_args())


func has(option: String) -> bool:
	return option in _options


func text(option: String, fallback: String = "") -> String:
	return _options.get(option, fallback)


func integer(option: String, fallback: int) -> int:
	if not has(option):
		return fallback
	if not text(option).is_valid_int():
		push_warning("--%s=%s non è un numero intero: uso %d" % [option, text(option), fallback])
		return fallback
	return text(option).to_int()


## Legge una misura scritta come «1920x1080».
func size(option: String, fallback: Vector2i) -> Vector2i:
	if not has(option):
		return fallback
	var parts: PackedStringArray = text(option).split("x")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		push_warning("--%s=%s non è una misura (1920x1080): uso %s" % [option, text(option), fallback])
		return fallback
	return Vector2i(parts[0].to_int(), parts[1].to_int())
