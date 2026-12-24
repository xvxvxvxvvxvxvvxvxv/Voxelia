extends TestCase
## La schermata di caricamento fa il lavoro vero, dice quale, e si lascia chiudere solo a lavoro finito.

const FEW: int = 6

var stack: WindowStack
var hand: RealHand
var screen: LoadingScreen
var ends: int = 0
## Per ogni lavoro: a che fotogramma, che nome si leggeva, quanta barra c'era.
var log_lines: Array[Array] = []


func before_each() -> void:
	stack = WindowStack.new()
	add_child(stack)
	hand = RealHand.new()
	add_child(hand)
	screen = LoadingScreen.new(Phrase.new("Aldoria"))
	screen.finished.connect(func() -> void: ends += 1)
	stack.open(screen)


func _start() -> void:
	var works: Array[Callable] = []
	var names: PackedStringArray = []
	for i: int in FEW:
		works.append(_work.bind(i))
		names.append("lavoro %d" % i)
	screen.run(works, names)


func _work(index: int) -> void:
	log_lines.append([index, Engine.get_process_frames(), screen._work_label.text, screen._shown])


func _wait_work() -> void:
	while log_lines.size() < FEW:
		await get_tree().process_frame
	await wait_frames(2)


func test_un_lavoro_per_fotogramma_con_il_suo_nome() -> void:
	_start()
	await _wait_work()
	var frames: Dictionary = {}
	for i: int in FEW:
		assert_eq(log_lines[i][0], i, "in ordine")
		assert_eq(log_lines[i][2], "lavoro %d" % i, "mentre lavora si legge il suo nome")
		assert_true((log_lines[i][3] as float) <= float(i) / FEW + 0.001, "la barra non va avanti al lavoro")
		frames[log_lines[i][1]] = true
	assert_eq(frames.size(), FEW, "mai due nello stesso fotogramma")
	assert_almost_eq(screen.done, 1.0, 0.0)


func test_non_si_chiude_a_meta_e_poi_basta_un_tasto() -> void:
	await hand.key(KEY_ESCAPE)
	await hand.pad(JOY_BUTTON_A)
	assert_true(stack.is_open(), "non c'è ancora niente da vedere")
	_start()
	await hand.key(KEY_ESCAPE)
	assert_true(stack.is_open())
	await _wait_work()
	await get_tree().create_timer(LoadingPace.SOONEST_SKIP).timeout
	assert_eq(ends, 0)
	await hand.pad(JOY_BUTTON_A)
	await get_tree().create_timer(LoadingPace.FADE + 0.2).timeout
	assert_eq(ends, 1, "un pulsante fa entrare")
	assert_false(stack.is_open())
	assert_false(get_viewport().disable_3d)


func test_dopo_aver_letto_si_entra_da_soli() -> void:
	_start()
	await get_tree().create_timer(LoadingPace.READING + LoadingPace.FADE + 1.0).timeout
	assert_eq(ends, 1)
