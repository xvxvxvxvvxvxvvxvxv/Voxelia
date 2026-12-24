class_name LoadingPace
extends RefCounted
## I tempi della schermata di caricamento: quando si può entrare, quando si entra da soli, quale consiglio si legge.

## Quanto resta almeno, quanto tempo si ha per leggere il riquadro quando è pronta, quanto dura la dissolvenza.
const SHORTEST: float = 1.6
const READING: float = 2.4
const FADE: float = 0.75
const SOONEST_SKIP: float = 0.5
const TIP_TIME: float = 3.4
## Finché non è pronta la barra non dice mai «finito».
const ALMOST: float = 0.97

var time: float = 0.0
## Quando il lavoro è finito, −1 se non lo è ancora.
var ready_at: float = -1.0
## Quando è cominciata la dissolvenza, −1 se non è cominciata.
var leaving_at: float = -1.0


func step(delta: float) -> void:
	time += delta
	if leaving_at < 0.0 and ready_at >= 0.0 and time >= maxf(SHORTEST, ready_at + READING):
		leaving_at = time


## Il lavoro è finito.
func set_ready() -> void:
	if ready_at < 0.0:
		ready_at = time


## Un tasto o un clic: entra subito se si può. Falso se è ancora presto.
func skip() -> bool:
	if ready_at < 0.0 or time < SOONEST_SKIP or leaving_at >= 0.0:
		return false
	leaving_at = time
	return true


## Quanto riempire la barra, dal lavoro fatto ([param done], da 0 a 1).
func bar(done: float) -> float:
	return 1.0 if ready_at >= 0.0 else minf(done, minf(ALMOST, time / SHORTEST * ALMOST + 0.03))


## Quanto si vede ancora: 1 = tutta, 0 = finita.
func opacity() -> float:
	return 1.0 if leaving_at < 0.0 else clampf(1.0 - (time - leaving_at) / FADE, 0.0, 1.0)


func is_over() -> bool:
	return leaving_at >= 0.0 and time >= leaving_at + FADE


## Il consiglio da leggere, cominciando da [param first].
func tip(first: int) -> Phrase:
	var tips: Array = GameTables.table("varie", "LDSK")["storia"]["tips"]
	return Phrase.new(tips[(first + floori(time / TIP_TIME)) % tips.size()])
