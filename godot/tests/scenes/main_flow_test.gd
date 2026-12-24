extends TestCase
## Dal menu alla partita e ritorno, con le schermate vere.

var folder: String = "user://prove/giro_%d" % OS.get_process_id()
var main: Main


func before_each() -> void:
	SaveStore.new(folder).erase()
	main = Main.new()
	main.store = SaveStore.new(folder)
	add_child(main)
	await wait_frames(2)


func after_each() -> void:
	SaveStore.new(folder).erase()
	DirAccess.remove_absolute(folder)
	get_viewport().disable_3d = false


func _until(is_true: Callable, otherwise: String) -> void:
	var limit: int = Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < limit:
		if is_true.call():
			return
		await wait_frames(1)
	fail(otherwise)


func test_una_partita_nuova_passa_dal_prologo() -> void:
	assert_true(main.current_screen is MainMenu, str(main.current_screen))
	assert_true((main.current_screen as MainMenu).quit_wanted.is_connected(get_tree().quit), "«Esci dal gioco» chiude davvero")
	(main.current_screen as MainMenu).journey_chosen.emit(Journey.newborn("Ada", HeroLook.standard(), 1), true)
	await wait_frames(2)
	assert_true(main.stack.top() is LoadingScreen, str(main.stack.top()))
	await _until(func() -> bool: return main.stack.top() is FilmPlayer, "il prologo non comincia")
	assert_true(main.current_screen is Game, str(main.current_screen))
	assert_true((main.current_screen as Game).is_travelling, "la partita aspetta la fine del prologo")
	(main.stack.top() as FilmPlayer).skip()
	await _until(func() -> bool: return not (main.current_screen as Game).is_travelling, "la partita non comincia")
	assert_false(main.stack.is_open())
	assert_false(get_viewport().disable_3d)


func test_si_continua_senza_filmato_e_dalla_partita_si_torna_al_menu() -> void:
	(main.current_screen as MainMenu).journey_chosen.emit(Journey.newborn("Ada", HeroLook.standard(), 1), false)
	await _until(func() -> bool: return main.current_screen is Game and not (main.current_screen as Game).is_travelling, "la partita non comincia")
	assert_false(main.stack.is_open())
	(main.current_screen as Game).left.emit()
	await wait_frames(3)
	assert_true(main.current_screen is MainMenu, str(main.current_screen))
	assert_eq(Audio.music_track(), &"menu")
