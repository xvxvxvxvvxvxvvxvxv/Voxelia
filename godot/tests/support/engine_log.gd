class_name EngineLog
extends Logger
## Ascolta gli errori e gli avvisi del motore mentre girano le prove: una prova che
## «passa» ma fa stampare errori a Godot non è passata.
## Il motore può chiamarlo da più thread, quindi la lista è protetta.

var _mutex := Mutex.new()
var _lines: PackedStringArray = []


func _log_error(function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, error_type: int, script_backtraces: Array[ScriptBacktrace]) -> void:
	var kind: String = "avviso" if error_type == ERROR_TYPE_WARNING else "errore"
	var reason: String = code if rationale.is_empty() else rationale
	var where: String = "%s:%d (%s)" % [file, line, function]
	for trace: ScriptBacktrace in script_backtraces:
		if trace.get_frame_count() > 0 and not file.begins_with("res://"):
			where = "%s:%d (%s)" % [trace.get_frame_file(0), trace.get_frame_line(0), trace.get_frame_function(0)]
			break
	_mutex.lock()
	_lines.append("%s del motore: %s — %s" % [kind, reason, where])
	_mutex.unlock()


## Restituisce le righe raccolte dall'ultima chiamata e svuota la lista.
func take() -> PackedStringArray:
	_mutex.lock()
	var lines: PackedStringArray = _lines.duplicate()
	_lines.clear()
	_mutex.unlock()
	return lines
