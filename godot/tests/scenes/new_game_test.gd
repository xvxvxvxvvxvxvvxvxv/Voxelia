extends TestCase
## Dalla gemma della Storia alla partita, con tasti, pulsanti e clic veri: nascere, continuare, sostituire, importare, esportare.
## I salvataggi stanno in una cartella della prova, mai in quella di chi gioca.

const MENU: String = "res://scenes/menu/main_menu.tscn"
const FOLDER: String = "user://prove/nuova_partita"
const HERO: String = "res://tests/data/eroi/meta_avventura.voxelia-eroe.json"

var hand: RealHand
var menu: MainMenu
var store: SaveStore
## Le partite scelte: [journey, is_new].
var chosen: Array[Array] = []


func before_each() -> void:
	store = SaveStore.new(FOLDER)
	store.erase()
	chosen.clear()
	hand = RealHand.new()
	add_child(hand)


func after_each() -> void:
	store.erase()
	InputDevice.current = InputDevice.Kind.KEYBOARD


func _open() -> void:
	menu = (load(MENU) as PackedScene).instantiate()
	menu.store = store
	menu.journey_chosen.connect(func(journey: Journey, is_new: bool) -> void: chosen.append([journey, is_new]))
	add_child(menu)
	await wait_frames(3)


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _save_hero(hero_name: String, difficulty: int = 1) -> void:
	var journey: Journey = Journey.newborn(hero_name, {}, difficulty)
	journey.hero.level = 7
	journey.playtime = 4000.0
	assert_eq(store.save(journey), OK)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


## Scende fino alla riga dei bottoni in fondo, poi va di lato fino a quello.
func _walk_to_foot(target: Button, down: Callable, left: Callable, right: Callable) -> bool:
	for i: int in 30:
		if _focus().get_parent() == target.get_parent():
			break
		await down.call()
	for i: int in 3:
		await left.call()
	for i: int in 3:
		if _focus() != target:
			await right.call()
	return _focus() == target


## Preme giù finché il focus arriva lì; vero se ci arriva.
func _walk_to(target: Control, press: Callable) -> bool:
	for i: int in 30:
		if _focus() == target:
			return true
		await press.call()
	return false


func test_si_nasce_con_la_tastiera() -> void:
	await _open()
	await hand.key(KEY_ENTER)
	var page := menu.page as NewHeroPage
	assert_true(page != null, "senza partite si va dritti a far nascere un eroe")
	assert_eq(_focus(), page.name_row as Control, "si comincia dal nome")
	await hand.write("Ada Blu")
	assert_eq(page.name_row.text(), "Ada Blu", "basta battere: la prima lettera non si perde e lo spazio resta uno spazio")
	await hand.key(KEY_ENTER)
	assert_eq(_focus(), page.name_row as Control, "Invio chiude il nome")
	await hand.key(KEY_DOWN)
	assert_eq(_focus(), page.difficulty_row as Control)
	await hand.key(KEY_RIGHT)
	assert_eq(page.difficulty_row.chosen, 2)
	var down := func() -> void: await hand.key(KEY_DOWN)
	assert_true(await _walk_to(page.rows[&"tu"], down), "con le frecce si arriva alla tunica")
	await hand.key(KEY_RIGHT)
	await hand.key(KEY_RIGHT)
	assert_eq(menu.bench.stand.hero.look()[&"tu"], 2, "la figura cambia subito")
	assert_true(await _walk_to(page.rows[&"ca"], down))
	assert_eq(menu.bench.stand.view, MenuStand.View.BACK, "per il mantello si volta")
	assert_true(await _walk_to_foot(page.begin_button, down, func() -> void: await hand.key(KEY_LEFT), func() -> void: await hand.key(KEY_RIGHT)))
	await hand.key(KEY_ENTER)
	assert_eq(chosen.size(), 1, "la partita comincia")
	var journey: Journey = chosen[0][0]
	assert_eq([journey.hero_name, journey.hero.difficulty, journey.look[&"tu"], chosen[0][1]], ["Ada Blu", 2, 2, true])
	assert_eq(store.load_journey().hero_name, "Ada Blu", "ed è già sul disco")


func test_si_nasce_con_il_controller() -> void:
	await _open()
	await hand.pad(JOY_BUTTON_A)
	var page := menu.page as NewHeroPage
	await hand.pad(JOY_BUTTON_A)
	assert_true(page.board != null, "la conferma sul nome apre la cassetta delle lettere")
	assert_eq(_focus(), page.board.letters[0] as Control)
	await hand.pad(JOY_BUTTON_A)
	assert_eq(page.board.word, "A", "a inizio parola le lettere sono grandi")
	await hand.pad(JOY_BUTTON_DPAD_RIGHT)
	await hand.pad(JOY_BUTTON_A)
	await hand.pad(JOY_BUTTON_DPAD_DOWN)
	await hand.pad(JOY_BUTTON_A)
	assert_eq(page.board.word, "Abl", "poi piccole")
	assert_true(await _walk_to(page.board.done_button, func() -> void:
		await hand.pad(JOY_BUTTON_DPAD_DOWN)
		await hand.pad(JOY_BUTTON_DPAD_RIGHT)), "si arriva a «Fatto»")
	await hand.pad(JOY_BUTTON_A)
	await wait_frames(2)
	assert_eq(page.name_row.text(), "Abl")
	assert_eq(_focus(), page.name_row as Control, "il focus torna al nome")
	assert_true(await _walk_to_foot(page.random_button, func() -> void: await hand.pad(JOY_BUTTON_DPAD_DOWN),
			func() -> void: await hand.pad(JOY_BUTTON_DPAD_LEFT), func() -> void: await hand.pad(JOY_BUTTON_DPAD_RIGHT)))
	var before: Dictionary = page.look.duplicate()
	await hand.pad(JOY_BUTTON_A)
	assert_true(page.look != before, "«A caso» cambia l'aspetto")
	assert_eq(menu.bench.stand.hero.look(), page.look)
	assert_eq((page.rows[&"hs"] as ChoiceRow).chosen, page.look[&"hs"], "e le righe lo mostrano")
	assert_eq(page.name_row.text(), "Abl", "ma non il nome")
	await hand.pad(JOY_BUTTON_DPAD_RIGHT)
	await hand.pad(JOY_BUTTON_A)
	assert_eq(chosen.size(), 1)
	assert_eq((chosen[0][0] as Journey).look, page.look)


## Si torna indietro dalle lettere senza perdere quello che si è scritto, e intanto una tastiera vera funziona.
func test_nella_cassetta_si_scrive_anche_con_i_tasti() -> void:
	await _open()
	await hand.pad(JOY_BUTTON_A)
	var page := menu.page as NewHeroPage
	await hand.pad(JOY_BUTTON_A)
	await hand.write("Zoe")
	await hand.key(KEY_BACKSPACE)
	assert_eq(page.board.word, "Zo")
	await hand.write("123456789012345")
	assert_eq(page.board.word.length(), Journey.NAME_LIMIT, "oltre il limite non si scrive")
	await hand.pad(JOY_BUTTON_B)
	await wait_frames(2)
	assert_true(page.board == null and menu.page == page, "B chiude la cassetta, non la pagina")
	assert_eq(page.name_row.text(), "Zo123456789012")


func test_con_il_mouse_si_scelgono_i_campioni_e_si_gira_l_eroe() -> void:
	await _open()
	await hand.click(menu.enter_button)
	await _wait(0.4)
	var page := menu.page as NewHeroPage
	await hand.click((page.rows[&"sk"] as SwatchRow).swatches[4])
	assert_eq(page.look[&"sk"], 4)
	await hand.click(page.difficulty_row.plaques[3])
	assert_eq(page.strip.values[0].text, "+120%", "i numeri della difficoltà vengono dalla tabella")
	assert_eq(page.strip.values[4].text, "difficulty.fall.end")
	await hand.click(page.name_row.field)
	await hand.write("Ugo")
	assert_eq(page.name_row.text(), "Ugo")
	var before: float = menu.bench.stand.rotation.y
	var drag := InputEventMouseMotion.new()
	drag.position = get_viewport().get_final_transform() * (menu.root.get_global_transform_with_canvas() * Vector2(menu.root.size.x - 200.0, 400.0))
	drag.global_position = drag.position
	drag.relative = Vector2(120.0, 0.0)
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	var press := InputEventMouseButton.new()
	press.position = drag.position
	press.global_position = drag.position
	press.button_index = MOUSE_BUTTON_LEFT
	press.button_mask = MOUSE_BUTTON_MASK_LEFT
	press.pressed = true
	await hand.send(press)
	await hand.send(drag)
	await _wait(0.4)
	assert_true(absf(menu.bench.stand.rotation.y - before) > 0.8, "trascinando si gira: %.2f" % (menu.bench.stand.rotation.y - before))
	assert_eq(menu.crown.selected, 0, "la corona no")


func test_si_continua() -> void:
	_save_hero("Lyra")
	await _open()
	await hand.key(KEY_ENTER)
	assert_true(menu.page is StoryPage)
	var words: String = "\n".join(menu.page.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text))
	for part: String in ["Lyra", "7", "1 h 6 min"]:
		assert_true(words.contains(part), "sulla scheda c'è «%s»" % part)
	await hand.key(KEY_ENTER)
	assert_eq(chosen.size(), 1)
	assert_eq([(chosen[0][0] as Journey).hero_name, chosen[0][1]], ["Lyra", false])


func _begin_another() -> void:
	await hand.key(KEY_ENTER)
	# Il foglio entra scivolando: prima di fare clic si aspetta che sia fermo.
	await _wait(0.35)
	await hand.click((menu.page as StoryPage).new_button)
	await _wait(0.35)
	await hand.write("Bruna")
	await hand.click((menu.page as NewHeroPage).begin_button)
	await _wait(0.35)


func test_per_sostituire_servono_due_conferme() -> void:
	_save_hero("Lyra")
	await _open()
	await _begin_another()
	var ask := menu.page as ReplacePage
	assert_true(ask != null, "prima si chiede")
	assert_eq(_focus(), ask.back as Control, "il bottone già scelto tiene la partita")
	assert_almost_eq(ask._left, ReplacePage.PATIENCE, 0.001, "alla prima domanda il tempo non corre")
	await hand.key(KEY_RIGHT)
	await hand.key(KEY_ENTER)
	assert_eq(ask.step, 2)
	assert_eq(_focus(), ask.back as Control)
	assert_true(ask.danger.disabled, "il secondo si sblocca dopo un attimo")
	await hand.click(ask.danger)
	assert_empty(chosen, "un doppio clic non passa")
	assert_eq(store.load_journey().hero_name, "Lyra")
	await _wait(ReplacePage.LOCK + 0.1)
	await hand.click(ask.danger)
	assert_eq(chosen.size(), 1)
	assert_eq([(chosen[0][0] as Journey).hero_name, chosen[0][1]], ["Bruna", true])
	assert_eq(store.load_journey().hero_name, "Bruna")


func test_annullare_non_cancella_niente() -> void:
	_save_hero("Lyra")
	await _open()
	await _begin_another()
	await hand.key(KEY_ESCAPE)
	await wait_frames(2)
	var page := menu.page as NewHeroPage
	assert_true(page != null, "si torna all'eroe nuovo")
	assert_eq(page.name_row.text(), "Bruna", "che è rimasto com'era")
	assert_empty(chosen)
	assert_eq(store.load_journey().hero_name, "Lyra")
	await hand.click(page.begin_button)
	await _wait(0.35)
	var ask := menu.page as ReplacePage
	await hand.click(ask.danger)
	ask._left = 0.05
	await _wait(0.2)
	assert_true(menu.page == page, "se il tempo scade ci si ferma")
	assert_empty(chosen)
	assert_eq(store.load_journey().hero_name, "Lyra")


func test_si_importa_un_eroe_dell_originale() -> void:
	await _open()
	menu._open_story()
	menu.import_from("res://project.godot")
	assert_true(menu.page._hint.text.length() > 10, "un file sbagliato lo dice")
	assert_false(store.exists())
	menu.import_from(HERO)
	await wait_frames(2)
	assert_true(menu.page is StoryPage, "arrivato: ecco la sua scheda")
	var wanted: String = HeroFile.read(FileAccess.get_file_as_string(HERO)).hero_name
	assert_eq(store.load_journey().hero_name, wanted)
	assert_eq(_focus(), (menu.page as StoryPage).continue_button as Control)
	await hand.key(KEY_ENTER)
	assert_eq([(chosen[0][0] as Journey).hero_name, chosen[0][1]], [wanted, false])


func test_importare_sopra_una_partita_chiede_due_volte() -> void:
	_save_hero("Lyra")
	await _open()
	await hand.key(KEY_ENTER)
	menu.import_from(HERO)
	await wait_frames(2)
	var ask := menu.page as ReplacePage
	assert_true(ask != null)
	await _wait(0.35)
	assert_eq(store.load_journey().hero_name, "Lyra")
	await hand.click(ask.danger)
	await _wait(ReplacePage.LOCK + 0.1)
	await hand.click(ask.danger)
	await wait_frames(2)
	assert_true(menu.page is StoryPage)
	assert_true(store.load_journey().hero_name != "Lyra")


func test_si_esporta_un_file_che_si_rilegge() -> void:
	_save_hero("Lyra")
	await _open()
	await hand.key(KEY_ENTER)
	var path: String = FOLDER.path_join("prova" + HeroFile.EXTENSION)
	menu.export_to(path, store.load_journey())
	assert_eq(HeroFile.read(FileAccess.get_file_as_string(path)).hero_name, "Lyra")
	DirAccess.remove_absolute(path)


func test_un_eroe_incubo_non_si_esporta() -> void:
	_save_hero("Nera", HeroFile.NIGHTMARE)
	await _open()
	await hand.key(KEY_ENTER)
	assert_true((menu.page as StoryPage).export_button.disabled)


func test_un_salvataggio_rovinato_lo_dice() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	FileAccess.open(FOLDER.path_join(SaveStore.FILE), FileAccess.WRITE).store_string("{\"format\"")
	await _open()
	await hand.key(KEY_ENTER)
	var page := menu.page as StoryPage
	assert_true(page.continue_button == null, "non c'è niente da continuare")
	var words: Array = page.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	assert_true("menu.save.broken" in words)
	assert_eq(_focus(), page.new_button as Control)
	await hand.key(KEY_ESCAPE)
	await wait_frames(2)
	assert_eq(_focus(), menu.enter_button as Control, "Esc riporta alla corona")
	assert_false(menu.bench.is_on_hero)


func test_la_gemma_dei_filmati_mostra_il_prologo() -> void:
	await _open()
	while menu.crown.chosen().key != "film":
		await hand.key(KEY_RIGHT)
	await hand.key(KEY_ENTER)
	assert_true(menu.pages.top() is LoadingScreen, "prima si monta")
	for i: int in 900:
		if menu.pages.top() is FilmPlayer:
			break
		await hand.key(KEY_ENTER)
	assert_true(menu.pages.top() is FilmPlayer)
	(menu.pages.top() as FilmPlayer).skip()
	await wait_frames(3)
	assert_false(menu.pages.is_open())
	assert_eq(_focus(), menu.enter_button as Control)
