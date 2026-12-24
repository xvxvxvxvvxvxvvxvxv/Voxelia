extends TestCase
## Il tempo della partita: passi fissi, fermo immagine dei colpi, rallentatore della schivata perfetta.

const FRAME: float = 1.0 / 60.0

var flow: TimeFlow


func before_each() -> void:
	flow = TimeFlow.new()


func _steps(seconds: float, frame: float = FRAME) -> int:
	var count: int = 0
	for i: int in roundi(seconds / frame):
		count += flow.advance(frame)
	return count


func test_un_secondo_sono_sessanta_passi_a_ogni_ritmo_di_schermo() -> void:
	for rate: float in [30.0, 60.0, 144.0]:
		flow = TimeFlow.new()
		assert_almost_eq(_steps(1.0, 1.0 / rate), 60.0, 1.0, "a %d fotogrammi" % rate)


func test_il_fermo_immagine_dura_tempo_vero() -> void:
	flow.slow(0.04, 0.1)
	assert_eq(_steps(0.1), 0, "quasi fermo")
	assert_almost_eq(_steps(0.5), 30.0, 1.0, "poi riparte")


func test_due_rallentatori_insieme_vince_il_piu_lento() -> void:
	flow.slow(0.3, 0.5)
	flow.slow(0.04, 0.1)
	flow.advance(FRAME)
	assert_almost_eq(flow.pace, 0.04, 0.001)
	_steps(0.15)
	assert_almost_eq(flow.pace, 0.3, 0.001, "finito il primo resta il secondo")
	_steps(0.5)
	assert_almost_eq(flow.pace, 1.0, 0.001)


func test_un_singhiozzo_del_computer_non_fa_saltare_mezzo_scontro() -> void:
	assert_true(flow.advance(2.0) <= 4, "al massimo un ventesimo di secondo per fotogramma")


func test_fra_un_passo_e_l_altro_si_sa_a_che_punto_si_e() -> void:
	flow.advance(FRAME * 0.5)
	assert_almost_eq(flow.between(), 0.5, 0.001)
	flow.advance(FRAME * 0.75)
	assert_almost_eq(flow.between(), 0.25, 0.001)
