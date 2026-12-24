class_name TestCase
extends Node
## Base di ogni prova. Una prova è un metodo che comincia con «test_».
## Il corridore ([TestRunner]) crea un'istanza nuova per ogni metodo, quindi una prova non
## può sporcare quella dopo. I nodi aggiunti con [method add_child] spariscono con l'istanza.

## Errori trovati dalle asserzioni della prova in corso.
var failures: PackedStringArray = []
## Quante asserzioni ha fatto: una prova che non controlla niente è un errore.
var checks: int = 0
## Frammenti degli errori del motore che la prova provoca apposta.
var expected_errors: PackedStringArray = []


## Prepara la prova. Può essere asincrona.
func before_each() -> void:
	pass


## Pulisce dopo la prova. Può essere asincrona.
func after_each() -> void:
	pass


func fail(message: String) -> void:
	checks += 1
	failures.append(message)


func assert_true(condition: bool, message: String = "") -> void:
	checks += 1
	if not condition:
		failures.append(_text("mi aspettavo «vero»", message))


func assert_false(condition: bool, message: String = "") -> void:
	checks += 1
	if condition:
		failures.append(_text("mi aspettavo «falso»", message))


## Uguaglianza stretta: tipo e valore. Un intero e un decimale non sono uguali.
func assert_eq(got: Variant, expected: Variant, message: String = "") -> void:
	checks += 1
	if typeof(got) != typeof(expected) or got != expected:
		failures.append(_text("ottenuto %s, atteso %s" % [_show(got), _show(expected)], message))


func assert_almost_eq(got: float, expected: float, tolerance: float, message: String = "") -> void:
	checks += 1
	if not absf(got - expected) <= tolerance:
		failures.append(_text("ottenuto %s, atteso %s ± %s" % [got, expected, tolerance], message))


## La lista dei problemi dev'essere vuota. Se non lo è mostra i primi.
func assert_empty(problems: Array, message: String = "") -> void:
	checks += 1
	if problems.is_empty():
		return
	var shown: Array = problems.slice(0, 12)
	var rest: String = "" if problems.size() <= 12 else "\n        … e altri %d" % (problems.size() - 12)
	failures.append(_text("%d problemi:\n        %s%s" % [problems.size(), "\n        ".join(shown), rest], message))


## Dichiara che la prova provoca apposta un errore del motore che contiene [param fragment].
## Se poi quell'errore non arriva, la prova fallisce.
func expect_error(fragment: String) -> void:
	expected_errors.append(fragment)


func wait_frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


static func _text(reason: String, message: String) -> String:
	return reason if message.is_empty() else "%s: %s" % [message, reason]


static func _show(value: Variant) -> String:
	if value is Node:
		return "%s (%s)" % [value, (value as Node).get("text") if "text" in value else ""]
	var text: String = var_to_str(value)
	return text if text.length() <= 400 else text.left(400) + "…"
