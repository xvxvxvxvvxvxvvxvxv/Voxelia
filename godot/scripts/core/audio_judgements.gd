class_name AudioJudgements
extends RefCounted
## Che cosa pensa l'autore di ogni brano e di ogni suono rifatto. Sta in un file da rileggere e in uno di testo da copiare.

enum Verdict { NONE, BETTER, WORSE, REDO }

const PATH: String = "user://giudizi_audio.json"
const WORDS: Dictionary[Verdict, String] = {Verdict.BETTER: "meglio", Verdict.WORSE: "peggio", Verdict.REDO: "da rifare"}

var path: String
var _verdicts: Dictionary[StringName, Verdict] = {}


func _init(file: String = PATH) -> void:
	path = file
	if not FileAccess.file_exists(path):
		return
	var reader := JSON.new()
	if reader.parse(FileAccess.get_file_as_string(path)) != OK or not reader.data is Dictionary:
		return
	var entries: Dictionary = reader.data
	for id: Variant in entries:
		var verdict: Variant = WORDS.find_key(entries[id]) if entries[id] is String else null
		if verdict != null:
			_verdicts[StringName(str(id))] = verdict


func of(id: StringName) -> Verdict:
	return _verdicts.get(id, Verdict.NONE)


func count() -> int:
	return _verdicts.size()


## Dà un giudizio e lo scrive subito su disco. Dare due volte lo stesso lo toglie.
func give(id: StringName, verdict: Verdict) -> Error:
	if verdict == Verdict.NONE or of(id) == verdict:
		_verdicts.erase(id)
	else:
		_verdicts[id] = verdict
	return save()


func save() -> Error:
	var entries: Dictionary[String, String] = {}
	for id: StringName in _verdicts:
		entries[String(id)] = WORDS[_verdicts[id]]
	var error: Error = _write(path, JSON.stringify(entries, "\t"))
	return error if error != OK else _write(text_path(), as_text())


## Il file di testo accanto a quello dei dati.
func text_path() -> String:
	return path.get_basename() + ".txt"


## Una riga per giudizio, raggruppate: quello che si incolla in una risposta. In italiano come i nomi dei file.
func as_text() -> String:
	var lines: PackedStringArray = ["Giudizi sull'audio di Voxelia"]
	for verdict: Verdict in WORDS:
		var names: PackedStringArray = []
		for id: StringName in _verdicts:
			if _verdicts[id] == verdict:
				names.append(id)
		names.sort()
		lines.append("%s: %s" % [WORDS[verdict], ", ".join(names) if not names.is_empty() else "nessuno"])
	return "\n".join(lines) + "\n"


static func _write(file_path: String, text: String) -> Error:
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text)
	return OK
