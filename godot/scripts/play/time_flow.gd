class_name TimeFlow
extends RefCounted
## Il tempo della partita: dal tempo vero escono i passi fissi della battaglia. I colpi lo fermano un attimo, la schivata perfetta
## lo rallenta; quanto dura un rallentatore si conta in tempo vero.

## Un fotogramma lungo (il computer che singhiozza) non deve far saltare mezzo scontro.
const LONGEST: float = 0.05

## Quanto corre adesso: 1 è il ritmo normale.
var pace: float = 1.0
## Rallentatori in corso: ritmo e secondi veri che restano.
var _slows: Array[Vector2] = []
var _spare: float = 0.0


func slow(scale: float, seconds: float) -> void:
	_slows.append(Vector2(scale, seconds))
	_choose_pace()


## Consuma [param real] secondi veri e dice quanti passi deve fare la battaglia.
func advance(real: float) -> int:
	var left: float = minf(real, LONGEST)
	while left > 1e-7:
		var slice: float = left
		for one: Vector2 in _slows:
			slice = minf(slice, one.y)
		_spare += slice * pace
		left -= slice
		for i: int in range(_slows.size() - 1, -1, -1):
			_slows[i].y -= slice
			if _slows[i].y <= 1e-7:
				_slows.remove_at(i)
		_choose_pace()
	var steps: int = floori(_spare / Battle.STEP + 1e-6)
	_spare = maxf(0.0, _spare - steps * Battle.STEP)
	return steps


## A che punto si è fra l'ultimo passo e il prossimo, da 0 a 1: chi disegna ci sta in mezzo.
func between() -> float:
	return clampf(_spare / Battle.STEP, 0.0, 1.0)


func _choose_pace() -> void:
	pace = 1.0
	for one: Vector2 in _slows:
		pace = minf(pace, one.x)
