class_name MusicMix
extends RefCounted
## Quali strati di un brano si sentono adesso. Un cambio di stato aspetta l'inizio della prossima battuta e dura una battuta: la musica
## non viene mai tagliata. Solo numeri: chi suona li legge da [member gains].

## Se la battuta sta per finire si aspetta quella dopo: un cambio così vicino si sentirebbe come uno strappo.
const TOO_CLOSE: float = 0.06

var track: AudioCatalog.Track
var state: StringName
var gains: PackedFloat32Array
var _from: PackedFloat32Array
var _to: PackedFloat32Array
var _wait: float = 0.0
var _fade: float = 0.0
var _gone: float = 0.0
var _last: float = 0.0


func _init(of_track: AudioCatalog.Track, first_state: StringName, position: float = 0.0) -> void:
	track = of_track
	state = track.valid_state(first_state)
	gains = track.gains(state)
	_from = gains
	_to = gains
	_last = position


func is_changing() -> bool:
	return _gone < _wait + _fade


## Chiede un altro stato. Se un cambio è già in corso riparte da quello che si sente in questo momento.
func ask(next_state: StringName) -> void:
	var valid: StringName = track.valid_state(next_state)
	if valid == state:
		return
	state = valid
	var bar: float = track.next_bar(_last + TOO_CLOSE)
	_wait = bar - _last
	_fade = track.next_bar(fposmod(bar, track.seconds)) - fposmod(bar, track.seconds)
	_gone = 0.0
	_from = gains.duplicate()
	_to = track.gains(valid)


## Il brano riparte da un altro punto: non è musica passata, quindi i volumi non si muovono.
func jump(position: float) -> void:
	_last = position


## Da chiamare con la posizione del brano: si va avanti di quanto è andata avanti la musica, anche quando ricomincia da capo.
func follow(position: float) -> void:
	var moved: float = fposmod(position - _last, track.seconds)
	# La posizione letta dal motore ogni tanto torna indietro di un soffio: non è un giro intero.
	if moved > track.seconds * 0.5:
		return
	_last = position
	if not is_changing():
		return
	_gone += moved
	var part: float = clampf((_gone - _wait) / _fade, 0.0, 1.0)
	for index: int in gains.size():
		gains[index] = lerpf(_from[index], _to[index], part)
