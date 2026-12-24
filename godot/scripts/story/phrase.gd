class_name Phrase
extends RefCounted
## Un testo da mostrare, a pezzi traducibili: la chiave (per l'originale è la frase italiana) e quello che riempie {0}, {1}…
## Si traduce quando si legge, così cambiando lingua cambia anche quello che è già a schermo.

const QUOTES: String = "\"“”"

var key: String
## Numeri, nomi già pronti (String) o altre frasi da tradurre a loro volta ([Phrase]).
var parts: Array


func _init(text_key: String, filling: Array = []) -> void:
	key = text_key
	parts = filling


## Più frasi una dopo l'altra, divise da una virgola.
static func list(phrases: Array[Phrase]) -> Phrase:
	var slots: PackedStringArray = []
	for i: int in phrases.size():
		slots.append("{%d}" % i)
	return Phrase.new(", ".join(slots), phrases)


## Il testo nella lingua di adesso.
func text() -> String:
	var filled: Array = parts.map(func(part: Variant) -> String: return (part as Phrase).text() if part is Phrase else str(part))
	return _translated(key).format(filled)


## I testi lunghi dell'originale a volte sono tradotti interi, a volte interi ma con gli a capo diventati spazi (li traduceva guardando la
## pagina), a volte un capoverso alla volta.
func _translated(source: String) -> String:
	var whole: String = tr(source)
	if whole != source:
		return whole
	if source.contains("\n"):
		var flat: String = " ".join(source.split("\n", false))
		whole = tr(flat)
		if whole != flat:
			return whole
	for gap: String in ["\n\n", "\n"]:
		if source.contains(gap):
			return gap.join(Array(source.split(gap)).map(_translated))
	return source


## Il testo da mettere fra virgolette dalla finestra: le pagine della storia hanno già le loro, e a volte restano spaiate perché la
## frase continua nella pagina dopo.
func unquoted() -> String:
	var line: String = text().strip_edges()
	var opened: int = line.count("«")
	var closed: int = line.count("»")
	if line.begins_with("«") and (opened > closed or (opened == 1 and closed == 1 and line.ends_with("»"))):
		line = line.substr(1)
	if line.ends_with("»") and line.count("»") > line.count("«"):
		line = line.left(-1)
	var marks: int = _marks(line)
	if not line.is_empty() and line[0] in "\"“" and (marks % 2 == 1 or (marks == 2 and line[-1] in "\"”")):
		line = line.substr(1)
	if not line.is_empty() and line[-1] in "\"”" and _marks(line) % 2 == 1:
		line = line.left(-1)
	return line.strip_edges()


static func _marks(line: String) -> int:
	var total: int = 0
	for mark: String in QUOTES:
		total += line.count(mark)
	return total
