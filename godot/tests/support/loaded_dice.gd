class_name LoadedDice
extends SeededRandom
## Dadi truccati per le prove: escono i valori messi in fila, poi sempre lo stesso.

var always: float = 0.5
var queue: Array[float] = []


func _init(value: float = 0.5) -> void:
	super(0)
	always = value


func next() -> float:
	return queue.pop_front() if not queue.is_empty() else always
