extends TestCase
## Il cambio di strati: aspetta la battuta, dura una battuta, non scatta mai.

const STEP: float = 1.0 / 60.0

var _track: AudioCatalog.Track


func before_each() -> void:
	_track = AudioCatalog.read().tracks[&"grugnak"]


func test_uno_stato_sconosciuto_vale_il_primo() -> void:
	assert_eq(MusicMix.new(_track, &"boh").state, &"fase1")


func test_il_cambio_comincia_alla_battuta_e_dura_una_battuta() -> void:
	var from: float = _track.bars[4] + 0.5
	var mix := MusicMix.new(_track, &"fase1", from)
	mix.ask(&"fase2")
	mix.follow(_track.bars[5] - 0.01)
	assert_eq(mix.gains, _track.gains(&"fase1"), "prima della battuta non cambia niente")
	mix.follow((_track.bars[5] + _track.bars[6]) / 2.0)
	var middle: float = (_track.gains(&"fase1")[1] + _track.gains(&"fase2")[1]) / 2.0
	assert_almost_eq(mix.gains[1], middle, 0.01, "a metà battuta è a metà strada")
	assert_true(mix.is_changing())
	mix.follow(_track.bars[6] + 0.001)
	assert_eq(mix.gains, _track.gains(&"fase2"))
	assert_false(mix.is_changing())


func test_vicino_alla_battuta_aspetta_quella_dopo() -> void:
	var mix := MusicMix.new(_track, &"fase1", _track.bars[5] - 0.02)
	mix.ask(&"fase2")
	mix.follow(_track.bars[5] + 0.3)
	assert_eq(mix.gains, _track.gains(&"fase1"))


func test_funziona_a_cavallo_della_fine() -> void:
	var last: float = _track.bars[-1] + 0.2
	var mix := MusicMix.new(_track, &"fase1", last)
	mix.ask(&"fase3")
	mix.follow(_track.seconds - 0.01)
	assert_eq(mix.gains, _track.gains(&"fase1"))
	mix.follow(_track.bars[1] + 0.001)
	assert_eq(mix.gains, _track.gains(&"fase3"))


## Tante richieste in fila (il boss passa due fasi insieme, si torna indietro): il volume non salta mai.
func test_non_scatta_mai() -> void:
	var mix := MusicMix.new(_track, &"fase1", 0.0)
	var shortest: float = INF
	for index: int in range(1, _track.bars.size()):
		shortest = minf(shortest, _track.bars[index] - _track.bars[index - 1])
	var asks: Dictionary[int, StringName] = {30: &"fase2", 150: &"fase3", 200: &"fase1", 230: &"fase2", 900: &"fase1"}
	var before: PackedFloat32Array = mix.gains.duplicate()
	var biggest: float = 0.0
	for frame: int in 1800:
		if frame in asks:
			mix.ask(asks[frame])
		mix.follow(fposmod(frame * STEP, _track.seconds))
		for index: int in before.size():
			biggest = maxf(biggest, absf(mix.gains[index] - before[index]))
		before = mix.gains.duplicate()
	assert_true(biggest <= STEP / shortest * 1.05, "passo più grande: %f" % biggest)
	assert_eq(mix.gains, _track.gains(&"fase1"))


func test_un_soffio_all_indietro_non_e_un_giro_intero() -> void:
	var mix := MusicMix.new(_track, &"fase1", 10.0)
	mix.ask(&"fase2")
	mix.follow(9.999)
	assert_eq(mix.gains, _track.gains(&"fase1"))


## Il banco d'ascolto riprende un brano dal punto in cui era rimasto, anche oltre la metà: il cambio di strati deve funzionare lo stesso.
func test_si_riparte_da_qualunque_punto() -> void:
	for part: float in [0.1, 0.45, 0.6, 0.95] as Array[float]:
		var from: float = _track.seconds * part
		var deck := MusicDeck.new(_track, &"fase1", false)
		add_child(deck)
		deck.start(0.0, from)
		deck.mix.ask(&"fase3")
		for frame: int in 60 * 8:
			deck.mix.follow(fposmod(from + frame * STEP, _track.seconds))
		assert_eq(deck.mix.gains, _track.gains(&"fase3"), "ripreso al %d per cento" % int(part * 100.0))
		deck.free()
