class_name JsonText
extends RefCounted
## Il JSON come testo esatto. Il codice di controllo dell'originale si calcola sul testo che scriverebbe JavaScript, carattere per
## carattere: qui ci sono chi lo scrive, chi ritaglia un pezzo di file senza toccarlo, e chi ne fa il codice.

const FNV: int = 16777619
const MASK: int = 0xFFFFFFFF
const FIRST: int = 2166136261
const SECOND: int = 0x811C9DC5 ^ 0x5BD1E995
const ESCAPES: Dictionary[int, String] = {8: "\\b", 9: "\\t", 10: "\\n", 12: "\\f", 13: "\\r", 34: "\\\"", 92: "\\\\"}
## Da qui in su, e sotto un milionesimo, JavaScript passa alla scrittura con l'esponente.
const EXPONENT_FROM: float = 1e21
const DECIMALS: int = 17


## Sedici cifre esadecimali: due passate FNV-1a sulle unità UTF-16 del testo.
static func checksum(text: String) -> String:
	var units: PackedByteArray = text.to_utf16_buffer()
	var one: int = FIRST
	var two: int = SECOND
	for i: int in units.size() >> 1:
		var unit: int = units.decode_u16(i * 2)
		one = ((one ^ unit) * FNV) & MASK
		two = ((two ^ ((unit + i) & 0xFFFF)) * FNV) & MASK
	return "%08x%08x" % [one, two]


## Lo stesso testo di [code]JSON.stringify[/code] in JavaScript: niente spazi, 3 e non 3.0, accenti e / come sono, e le chiavi che
## sono numeri interi prima delle altre.
static func write(value: Variant) -> String:
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if value else "false"
		TYPE_INT:
			return str(value)
		TYPE_FLOAT:
			return _number(value)
		TYPE_STRING, TYPE_STRING_NAME:
			return _quoted(str(value))
		TYPE_ARRAY:
			return "[%s]" % ",".join((value as Array).map(write))
		TYPE_DICTIONARY:
			var members: PackedStringArray = []
			for key: String in _in_order(value):
				members.append(_quoted(key) + ":" + write(value[key]))
			return "{%s}" % ",".join(members)
	push_error("JsonText: %s non è un valore JSON" % type_string(typeof(value)))
	return "null"


static func _number(value: float) -> String:
	if not is_finite(value):
		return "null"
	if value == floorf(value) and absf(value) < 9.2e18:
		return str(int(value))
	var parts: PackedStringArray = String.num_scientific(value).split("e")
	if value == floorf(value) and absf(value) < EXPONENT_FROM:
		# Troppo grande per un intero: le sue cifre, poi zeri.
		var digits: String = parts[0].replace(".", "").trim_prefix("-")
		return ("-" if value < 0.0 else "") + digits.rpad(int(parts[1]) + 1, "0")
	if absf(value) >= 1e-6 and absf(value) < EXPONENT_FROM:
		# Il più corto che riletto dà lo stesso numero.
		for decimals: int in range(1, DECIMALS + 1):
			var short: String = String.num(value, decimals)
			if short.to_float() == value:
				return short
	return "%se%+d" % [parts[0], int(parts[1])] if parts.size() == 2 else parts[0]


## Con le sostituzioni e non lettera per lettera: un file gonfiato apposta fermerebbe il gioco.
static func _quoted(text: String) -> String:
	var escaped: String = text.replace("\\", ESCAPES[92]).replace("\"", ESCAPES[34])
	for letter: int in range(1, 32):
		escaped = escaped.replace(char(letter), ESCAPES.get(letter, "\\u%04x" % letter))
	return "\"%s\"" % escaped


static func _in_order(source: Dictionary) -> Array[String]:
	var numbers: Array[int] = []
	var words: Array[String] = []
	for key: Variant in source:
		var name: String = str(key)
		if name.is_valid_int() and str(int(name)) == name and int(name) >= 0 and int(name) < MASK:
			numbers.append(int(name))
		else:
			words.append(name)
	numbers.sort()
	var order: Array[String] = []
	for number: int in numbers:
		order.append(str(number))
	order.append_array(words)
	return order


## Il testo esatto di un campo dell'oggetto più esterno, ovunque sia nel file. Vuoto se non c'è. Se c'è due volte vale l'ultimo, come
## per chi legge il JSON.
static func member(text: String, name: String) -> String:
	var found: String = ""
	var depth: int = 0
	var key: String = ""
	var word_from: int = -1
	var value_from: int = -1
	var i: int = 0
	while i < text.length():
		match text[i]:
			"\"":
				word_from = i
				i = _string_end(text, i)
				if depth == 1 and value_from < 0:
					key = text.substr(word_from + 1, i - word_from - 1)
			"{", "[":
				depth += 1
			"}", "]":
				depth -= 1
				if depth == 0 and value_from >= 0:
					found = text.substr(value_from, i - value_from) if key == name else found
					value_from = -1
			":" when depth == 1 and value_from < 0:
				value_from = i + 1
			"," when depth == 1:
				found = text.substr(value_from, i - value_from) if key == name else found
				value_from = -1
		i += 1
	return found.strip_edges()


static func _string_end(text: String, from: int) -> int:
	var i: int = from + 1
	while i < text.length() and text[i] != "\"":
		i += 2 if text[i] == "\\" else 1
	return i
