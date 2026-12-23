class_name SeededRandom
extends RefCounted
## Caso ripetibile: dallo stesso seme esce sempre la stessa serie, su ogni computer.
## Le formule sono quelle del gioco originale (mulberry32 e FNV-1a a 32 bit): un dungeon generato qui è quello che
## conosce chi ci ha già giocato.

const MASK: int = 0xFFFFFFFF

var _state: int = 0


func _init(seed_value: int) -> void:
	_state = seed_value & MASK


static func from_text(text: String) -> SeededRandom:
	return SeededRandom.new(hash_text(text))


## Un numero a 32 bit da un testo.
static func hash_text(text: String) -> int:
	var value: int = 2166136261
	for i: int in text.length():
		value = ((value ^ text.unicode_at(i)) * 16777619) & MASK
	return value


## La grana di una casella, da 0 a 1: sempre uguale nello stesso punto. Serve a variare muri e pavimenti senza salvarli.
static func grain(x: float, y: float) -> float:
	var value: float = sin(x * 127.1 + y * 311.7) * 43758.5
	return value - floorf(value)


## Da 0 compreso a 1 escluso.
func next() -> float:
	_state = (_state + 0x6D2B79F5) & MASK
	var mixed: int = ((_state ^ (_state >> 15)) * (_state | 1)) & MASK
	mixed = ((mixed + (((mixed ^ (mixed >> 7)) * (mixed | 61)) & MASK)) & MASK) ^ mixed
	return (mixed ^ (mixed >> 14)) / 4294967296.0


func chance(probability: float) -> bool:
	return next() < probability


## Un indice valido per un elenco di [param count] voci.
func index(count: int) -> int:
	return floori(next() * count)


## Un intero fra i due estremi, compresi.
func between(low: int, high: int) -> int:
	return low + index(high - low + 1)
