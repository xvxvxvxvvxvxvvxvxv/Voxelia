extends TestCase
## I filmati guardati da qualcuno: un tasto completa la frase, un altro passa avanti, tenerlo premuto salta tutto.

var stack: WindowStack
var hand: RealHand
var player: FilmPlayer
var ends: int = 0


func before_each() -> void:
	stack = WindowStack.new()
	add_child(stack)
	hand = RealHand.new()
	add_child(hand)


func _watch(id: String) -> void:
	player = FilmPlayer.new(Films.of(id), Journey.newborn("Lyra", {}, 1))
	player.finished.connect(func() -> void: ends += 1)
	stack.open(player)
	while player.is_in_group(PhotoMode.BUSY_GROUP):
		await get_tree().process_frame


func _hold(event: InputEvent, seconds: float) -> void:
	event.set("pressed", true)
	await hand.send(event)
	await get_tree().create_timer(seconds).timeout
	event = event.duplicate()
	event.set("pressed", false)
	await hand.send(event)


func _is_all_told() -> bool:
	return player._text.visible_characters == -1


func test_un_tasto_completa_la_frase_e_poi_passa_avanti() -> void:
	await _watch("fr_tana")
	assert_false(_is_all_told(), "la frase si scrive piano")
	await hand.key(KEY_SPACE)
	assert_true(_is_all_told(), "il primo tasto la completa")
	assert_eq(player._index, 0)
	await hand.key(KEY_ESCAPE)
	await get_tree().create_timer(FilmPlayer.BLINK + 0.15).timeout
	assert_eq(player._index, 1, "il secondo porta alla scena dopo, anche se è Esc")
	assert_eq(ends, 0)
	assert_true(stack.is_open())


func test_dal_controller_e_con_il_mouse_e_uguale() -> void:
	await _watch("fr_tana")
	await hand.pad(JOY_BUTTON_X)
	assert_true(_is_all_told(), "un pulsante qualunque")
	await hand.click_at(player, player.size * 0.5)
	await get_tree().create_timer(FilmPlayer.BLINK + 0.15).timeout
	assert_eq(player._index, 1, "un clic")


func test_tenendo_premuto_si_salta_tutto() -> void:
	await _watch("fr_tana")
	var press := InputEventKey.new()
	press.keycode = KEY_SPACE
	press.physical_keycode = KEY_SPACE
	await _hold(press, FilmPlayer.HOLD * 0.4)
	assert_true(stack.is_open(), "una pressione un po' lunga non salta ancora")
	await _hold(press.duplicate() as InputEvent, FilmPlayer.HOLD + 0.2)
	assert_eq(ends, 1, "finito, una volta sola")
	assert_false(stack.is_open())
	assert_false(get_viewport().disable_3d, "il gioco torna a disegnarsi")


## Il mondo del filmato usa gli stessi materiali del gioco: alla fine devono essere com'erano.
func test_restituisce_i_materiali_e_dice_la_musica() -> void:
	VoxelLook.solid_material.set_shader_parameter(&"glow", 0.37)
	var film: Film = Films.of("giuramento")
	var tracks: Array[String] = []
	player = FilmPlayer.new(film, Journey.newborn("Lyra", {}, 1))
	player.music_wanted.connect(func(track: String) -> void: tracks.append(track))
	player.finished.connect(func() -> void: ends += 1)
	assert_eq(player.works().size(), player.work_names().size())
	# Come farebbe la schermata di caricamento.
	for work: Callable in player.works():
		work.call()
	stack.open(player)
	while player.is_in_group(PhotoMode.BUSY_GROUP):
		await get_tree().process_frame
	assert_almost_eq(VoxelLook.solid_material.get_shader_parameter(&"glow") as float, 1.3, 0.001, "la sala ha la sua luce")
	player.time = film.scenes[5].starts + 0.1
	await wait_frames(2)
	assert_eq(tracks.back(), "town", "ad Aldoria cambia musica")
	player.time = film.length() - 0.02
	await get_tree().create_timer(0.2).timeout
	assert_eq(ends, 1, "arrivato in fondo si chiude da solo")
	assert_almost_eq(VoxelLook.solid_material.get_shader_parameter(&"glow") as float, 0.37, 0.001)
	assert_false(stack.is_open())


## Ogni scena dei tre filmati della fetta ha i suoi corpi e la sua regia.
func test_le_comparse_ci_sono_tutte() -> void:
	var missing: Array = []
	for id: String in ["prologo", "giuramento", "fr_tana"]:
		var film: Film = Films.of(id)
		var stage := FilmStage.new(film, Journey.newborn("Lyra", {}, 1))
		add_child(stage)
		for work: Callable in stage.works():
			work.call()
		for i: int in film.scenes.size():
			stage.enter(i)
			if FilmShots.of(film, i).is_empty():
				missing.append("%s/%d: regia" % [id, i])
			for actor: FilmActor in film.scenes[i].actors:
				if actor.who != "" and not stage.cast.has(actor.id):
					missing.append("%s/%d: %s" % [id, i, actor.who])
		stage.give_back_materials()
	assert_empty(missing)
