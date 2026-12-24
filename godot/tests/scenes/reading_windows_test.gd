extends WindowCase
## La domanda con le risposte e la pagina da leggere, con tasti, pulsanti e clic veri.

var answers: Array[int] = []


func _ask(cautious: int = -1) -> AskWindow:
	var window := AskWindow.new("Titolo", "Una domanda che va a capo più di una volta, se la si legge sul foglio stretto di questa finestra.", ["Prima", "Seconda"], cautious)
	window.answered.connect(func(index: int) -> void: answers.append(index))
	stack.open(window)
	return window


func _answer_round() -> void:
	_ask()
	await wait_frames(2)
	await confirm()
	_ask()
	await wait_frames(2)
	await right()
	await confirm()
	_ask()
	await wait_frames(2)
	await back()
	await wait_frames(2)
	assert_eq(answers, [0, 1, -1] as Array[int])
	assert_false(stack.is_open())


func test_le_risposte_da_tastiera() -> void:
	await _answer_round()


func test_le_risposte_dal_controller() -> void:
	is_pad = true
	await _answer_round()


func test_la_risposta_prudente_viene_prima() -> void:
	var window: AskWindow = _ask(1)
	await wait_frames(2)
	assert_eq(focus(), window.buttons[1] as Control)
	await create_tween().tween_interval(0.25).finished
	await hand.click(window.buttons[0])
	assert_eq(answers, [0] as Array[int])


## La scelta su un signore: due risposte con la spiegazione, anche con le scritte grandi.
func test_le_risposte_spiegate_ci_stanno() -> void:
	for big: float in [1.0, PlayerSettings.MAX_TEXT_SCALE]:
		root.theme = ThemeScaler.scaled(WorkshopTheme.make(), big)
		var window := AskWindow.new("Grugnak, Re dei Goblin si arrende", "«Basta… hai vinto. Fa' di me quello che vuoi.» La sua arma è a terra. Il bottino è lo stesso, ma quello che scegli resta nella storia{0}.",
				["Risparmialo", "Finiscilo"], -1, ["Giurerà di non fare più del male e diventerà un tuo alleato ad Aldoria.", "Il regno sarà più sicuro, e la tua fama di guerriero crescerà."])
		stack.open(window)
		await create_tween().tween_interval(0.25).finished
		assert_empty(cut_off(window.find_children("*", "Control", true, false).filter(func(one: Node) -> bool: return one is Label or one is Button), get_viewport().get_visible_rect()))
		await down()
		assert_eq(focus(), window.buttons[1] as Control)
		stack.close_all()
		await wait_frames(1)


## Le parole del Re, con le scritte al massimo: si scorre fino all'ultima riga, tenendo premuto o un colpo alla volta.
func _read_round() -> void:
	root.theme = ThemeScaler.scaled(WorkshopTheme.make(), PlayerSettings.MAX_TEXT_SCALE)
	var window := PageWindow.new("La missione del Re", GameTables.table("storia", "STORY")["intro"] as String, &"crown")
	stack.open(window)
	await wait_frames(4)
	assert_empty(cut_off([window.close_button], get_viewport().get_visible_rect()), "il bottone si vede")
	var scroll: ScrollContainer = window.get("_scroll")
	var bar: VScrollBar = scroll.get_v_scroll_bar()
	var end: float = bar.max_value - bar.page
	assert_true(end > 20.0, "la pagina è più lunga del foglio")
	for i: int in 40:
		await down()
	assert_almost_eq(bar.value, end, 1.5, "si arriva in fondo")
	await up()
	assert_true(bar.value < end - 10.0)
	await confirm()
	assert_false(stack.is_open())


func test_la_pagina_da_tastiera() -> void:
	await _read_round()


func test_la_pagina_dal_controller() -> void:
	is_pad = true
	await _read_round()


## Tutto quello che l'originale fa leggere sta nel foglio, in tutte e due le lingue.
func test_ogni_pagina_entra_nel_foglio() -> void:
	var texts: Array[Array] = []
	for page: Array in GameTables.table("storia", "LORE").values():
		texts.append([page[0], page[1]])
	for secret: Array in GameTables.table("segreti", "SECD").values():
		texts.append([secret[4], secret[5]])
	var problems: Array = []
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for one: Array in texts:
			var window: PageWindow = PageWindow.of(Phrase.new(one[0]), null, Phrase.new(one[1]), &"skull")
			stack.open(window)
			await wait_frames(2)
			problems.append_array(cut_off([window.close_button, window.get("_sheet")], get_viewport().get_visible_rect()))
			stack.close_all()
	assert_empty(problems)
