class_name FigurePose
extends RefCounted
## Una posa: per ogni parte del corpo quanto gira (gradi, prima X poi Y) e quanto si sposta (metri) rispetto a quando sta ferma.
## Il personaggio guarda verso +Z. Girare su X in negativo porta un braccio in avanti; su Z in positivo allarga verso +X, il lato dell'arma.

enum Part { ROOT, BODY, HEAD, ARM_LEFT, ARM_RIGHT, LEG_LEFT, LEG_RIGHT, HELD_RIGHT, HELD_LEFT }

const COUNT: int = 9
## Il nome che ogni parte ha nel modello.
const NAMES: Array[StringName] = [&"", &"bd", &"hd", &"al", &"ar", &"ll", &"lr", &"wp", &"wl"]

var turn: PackedVector3Array = []
var shift: PackedVector3Array = []


func _init() -> void:
	turn.resize(COUNT)
	shift.resize(COUNT)


func clear() -> void:
	turn.fill(Vector3.ZERO)
	shift.fill(Vector3.ZERO)


func copy_from(other: FigurePose) -> void:
	turn = other.turn.duplicate()
	shift = other.shift.duplicate()


func add(part: Part, degrees: Vector3, metres: Vector3 = Vector3.ZERO) -> void:
	turn[part] += degrees
	shift[part] += metres


func scale_shifts(factor: float) -> void:
	for i: int in COUNT:
		shift[i] *= factor


## Va verso [param other] per le sole parti segnate in [param parts] (un bit per parte).
func blend(other: FigurePose, amount: float, parts: int) -> void:
	for i: int in COUNT:
		if parts & (1 << i):
			turn[i] = turn[i].lerp(other.turn[i], amount)
			shift[i] = shift[i].lerp(other.shift[i], amount)
