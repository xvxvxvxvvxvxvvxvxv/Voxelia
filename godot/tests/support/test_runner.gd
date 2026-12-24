class_name TestRunner
extends Node
## Corridore delle prove. Si lancia da «node godot/tools/prova.mjs», oppure a mano:
## [codeblock]
## godot --headless --path godot res://tests/tests.tscn -- --gruppo=unit --solo=parola,altra
## [/codeblock]
## Con `--parte=2/3` fa solo un file ogni tre: così un gruppo lungo si divide fra più processi.
## Esce con 0 se tutte le prove passano, con 1 altrimenti.

const TESTS_ROOT: String = "res://tests"
const ENGINE_LOG_SETTLE_FRAMES: int = 1
const MAX_PROBLEMS_SHOWN: int = 10

var _log := EngineLog.new()
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	OS.add_logger(_log)
	await get_tree().process_frame
	var options := CommandLine.of_game()
	for path: String in part_of(find_tests(TESTS_ROOT.path_join(options.text("gruppo"))), options.text("parte")):
		await _run_file(path, options.text("solo"))
	if _passed + _failed == 0:
		_failed += 1
		print("✗ nessuna prova trovata (gruppo «%s», solo «%s»)" % [options.text("gruppo"), options.text("solo")])
	print("ESITO %d passate, %d fallite" % [_passed, _failed])
	OS.remove_logger(_log)
	get_tree().quit(0 if _failed == 0 else 1)


## Cerca i file «*_test.gd» in una cartella e nelle sue sottocartelle, in ordine alfabetico.
static func find_tests(folder: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for file: String in DirAccess.get_files_at(folder):
		if file.ends_with("_test.gd"):
			found.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		found.append_array(find_tests(folder.path_join(sub)))
	found.sort()
	return found


## I file che toccano a una parte, «2/3» è la seconda di tre. Vuota: tutti.
static func part_of(files: PackedStringArray, part: String) -> PackedStringArray:
	if part.is_empty():
		return files
	var mine: PackedStringArray = []
	for i: int in files.size():
		if i % maxi(1, part.get_slice("/", 1).to_int()) == part.get_slice("/", 0).to_int() - 1:
			mine.append(files[i])
	return mine


func _run_file(path: String, only: String) -> void:
	var script: GDScript = load(path)
	var load_errors: PackedStringArray = _log.take()
	if script == null or not script.can_instantiate():
		_report(path.get_file(), ["lo script non si carica"] + Array(load_errors), 0)
		return
	for method: Dictionary in script.get_script_method_list():
		var method_name: String = method["name"]
		if not method_name.begins_with("test_"):
			continue
		var label: String = "%s · %s" % [path.get_file().trim_suffix("_test.gd"), method_name.trim_prefix("test_").replace("_", " ")]
		if not is_wanted(path + method_name + label, only):
			continue
		await _run_test(script, method_name, label)


## Vero se la prova contiene almeno una delle parole chieste, divise da virgole. Senza parole vanno bene tutte.
static func is_wanted(label: String, only: String) -> bool:
	if only.is_empty():
		return true
	for word: String in only.split(",", false):
		if word.to_lower() in label.to_lower():
			return true
	return false


func _run_test(script: GDScript, method_name: String, label: String) -> void:
	var started: int = Time.get_ticks_msec()
	var test: TestCase = script.new()
	add_child(test)
	await test.before_each()
	await test.call(method_name)
	await test.after_each()
	remove_child(test)
	var problems: Array = Array(test.failures)
	if test.checks == 0:
		problems.append("la prova non controlla niente")
	var expected: PackedStringArray = test.expected_errors
	test.free()
	for i: int in ENGINE_LOG_SETTLE_FRAMES:
		await get_tree().process_frame
	problems.append_array(unexpected(_log.take(), expected))
	_report(label, problems, Time.get_ticks_msec() - started)


## Confronta gli errori del motore con quelli dichiarati: restituisce quelli non attesi e
## quelli attesi che non sono arrivati.
static func unexpected(lines: PackedStringArray, expected: PackedStringArray) -> Array:
	var problems: Array = []
	var missing: Array = Array(expected)
	for line: String in lines:
		var known: bool = false
		for fragment: String in expected:
			if fragment in line:
				known = true
				missing.erase(fragment)
		if not known:
			problems.append(line)
	for fragment: String in missing:
		problems.append("mi aspettavo un errore del motore con «%s», ma non è arrivato" % fragment)
	return problems


func _report(label: String, problems: Array, msec: int) -> void:
	if problems.is_empty():
		_passed += 1
		print("✓ %s (%d ms)" % [label, msec])
		return
	_failed += 1
	print("✗ %s" % label)
	for problem: String in problems.slice(0, MAX_PROBLEMS_SHOWN):
		print("    • %s" % problem)
	if problems.size() > MAX_PROBLEMS_SHOWN:
		print("    … e altri %d problemi" % (problems.size() - MAX_PROBLEMS_SHOWN))
