extends WindowCase
## Pausa, missioni e diario, usati con tasti, pulsanti e clic veri.


func _labels_of(window: Node) -> String:
	return read(window)


# ---------------------------------------------------------------- pausa
func test_la_pausa_dice_a_che_punto_si_e() -> void:
	var pause := PauseWindow.new(SampleJourney.after_the_lair())
	await show_window(pause)
	assert_eq(focus(), pause.buttons[&"resume"] as Control)
	var text: String = read(pause)
	for piece: String in ["Elira", "Livello 14", "Giorno 5 · 18:40", "Hai giocato 3 h 25 min"]:
		assert_true(piece in text, piece)


func test_dalla_pausa_si_chiedono_le_altre_finestre() -> void:
	var pause := PauseWindow.new(SampleJourney.after_the_lair())
	var asked: Array[StringName] = []
	pause.asked.connect(func(what: StringName) -> void: asked.append(what))
	var quits: Array[int] = []
	pause.quit_wanted.connect(func() -> void: quits.append(1))
	await show_window(pause)
	await hand.key(KEY_DOWN)
	await hand.key(KEY_ENTER)
	assert_eq(asked, [&"quests"] as Array[StringName])
	await hand.key(KEY_K)
	assert_eq(asked[-1], &"diary", "anche i tasti di sempre valgono")
	await hand.click(pause.buttons[&"map"])
	assert_eq(asked[-1], &"map")
	for i: int in 3:
		await hand.pad(JOY_BUTTON_DPAD_DOWN)
	await hand.pad(JOY_BUTTON_A)
	assert_eq(quits.size(), 1, "l'ultima voce salva ed esce")
	assert_true(stack.is_open(), "chiudere tocca a chi salva")


func test_si_riprende_con_esc_con_start_e_con_continua() -> void:
	for way: Callable in [func() -> void: await hand.key(KEY_ESCAPE), func() -> void: await hand.pad(JOY_BUTTON_START), func() -> void: await hand.key(KEY_ENTER)]:
		await show_window(PauseWindow.new(journey))
		await way.call()
		await wait_frames(2)
		assert_false(stack.is_open())


func test_una_finestra_chiusa_torna_alla_pausa_sulla_stessa_voce() -> void:
	var pause := PauseWindow.new(SampleJourney.after_the_lair())
	pause.asked.connect(func(what: StringName) -> void: stack.open(PauseWindow.sheet_for(what, pause.journey)))
	await show_window(pause)
	for name: StringName in [&"quests", &"diary", &"settings", &"controls"]:
		await hand.click(pause.buttons[name])
		await wait_frames(3)
		assert_true(stack.top() != pause, name)
		assert_false(pause.visible)
		await hand.key(KEY_ESCAPE)
		await wait_frames(3)
		assert_eq(stack.top(), pause as GameWindow)
		assert_eq(focus(), pause.buttons[name] as Control, name)


# ---------------------------------------------------------------- missioni
func test_le_missioni_raccontano_storia_e_secondarie_senza_anticipare() -> void:
	var quests := QuestWindow.new(SampleJourney.on_the_road())
	await show_window(quests)
	var text: String = read(quests)
	for piece: String in ["La strada del sud", "Predoni sulla strada", "(4/6)", "Caccia ai lupi", "Da Capitano Marcus", "3/8", "Pronta: torna da Piccolo Tommaso", "99 oro, 77 XP"]:
		assert_true(piece in text, piece)
	assert_false("Monete d'argento" in text, "il passo dopo non si dice")
	assert_eq(quests.cards.size(), 4)


func test_prima_del_giuramento_e_senza_missioni() -> void:
	await show_window(QuestWindow.new(journey))
	var text: String = read(stack.top())
	assert_true("Parla con il Re Aldric" in text and "Nessuna missione." in text, text)
	await hand.key(KEY_ENTER)
	await wait_frames(2)
	assert_false(stack.is_open(), "il focus è su «Chiudi»")


func test_scorrendo_si_apre_un_cartellino_alla_volta() -> void:
	var quests := QuestWindow.new(SampleJourney.on_the_road())
	await show_window(quests)
	assert_true(quests.cards[0].is_open)
	await hand.key(KEY_DOWN)
	assert_eq(focus(), quests.cards[0].abandon as Control)
	await hand.key(KEY_DOWN)
	await wait_frames(2)
	assert_eq(focus(), quests.cards[1] as Control)
	assert_true(quests.cards[1].is_open and not quests.cards[0].is_open)
	await hand.click_at(quests.cards[3], Vector2(100.0, 40.0))
	assert_true(quests.cards[3].is_open)


func test_abbandonare_chiede_conferma_e_due_invii_non_bastano() -> void:
	var travelled: Journey = SampleJourney.on_the_road()
	var quests := QuestWindow.new(travelled)
	await show_window(quests)
	await hand.key(KEY_DOWN)
	await hand.key(KEY_ENTER)
	assert_true(quests.cards[0].is_asking)
	await hand.key(KEY_ENTER)
	assert_eq(travelled.quests.active.size(), 4, "il secondo Invio la tiene")
	assert_false(quests.cards[0].is_asking)
	await hand.key(KEY_ENTER)
	await hand.key(KEY_ESCAPE)
	assert_true(stack.is_open(), "Esc risponde alla domanda, non chiude")
	assert_false(quests.cards[0].is_asking)
	await hand.key(KEY_ENTER)
	await hand.key(KEY_RIGHT)
	await hand.key(KEY_ENTER)
	await wait_frames(3)
	assert_eq(travelled.quests.active.size(), 3)
	assert_eq(quests.cards.size(), 3)
	assert_true(travelled.quests.of_giver("marcus") == null)
	assert_eq(focus(), quests.cards[0] as Control)
	await hand.key(KEY_J)
	await wait_frames(2)
	assert_false(stack.is_open())


# ---------------------------------------------------------------- diario
func test_il_diario_cambia_linguetta_con_tasti_controller_e_mouse() -> void:
	var diary := DiaryWindow.new(SampleJourney.after_the_lair())
	await show_window(diary)
	assert_eq(diary.entries.size(), 6, "sei posti, anche vuoti")
	assert_eq(diary.entries.filter(func(one: DiaryWindow.Entry) -> bool: return one.is_found).size(), 1)
	await hand.key(KEY_PAGEDOWN)
	assert_eq(diary.tab, DiaryWindow.Tab.PAGES)
	assert_eq(diary.entries.size(), 14)
	await hand.pad(JOY_BUTTON_RIGHT_SHOULDER)
	assert_eq(diary.tab, DiaryWindow.Tab.SECRETS)
	assert_eq(diary.entries.size(), 4)
	await hand.click(diary.tabs[3])
	assert_eq(diary.tab, DiaryWindow.Tab.CHRONICLE)
	var text: String = read(diary)
	for piece: String in ["Via dell'equilibrio", "Re Goblin Grugnak", "Risparmiato", "3 h 25 min", "Livello 5 · ciclo 2 · vittorie 1"]:
		assert_true(piece in text, piece)
	assert_false("Quetzal" in text or "Fonderia" in text, "i dungeon che verranno non si nominano")
	await hand.pad(JOY_BUTTON_LEFT_SHOULDER)
	assert_eq(diary.tab, DiaryWindow.Tab.SECRETS)
	await hand.key(KEY_K)
	await wait_frames(2)
	assert_false(stack.is_open())


func test_le_frecce_scorrono_le_pagine_e_quelle_che_mancano_dicono_solo_dove_sono() -> void:
	var diary := DiaryWindow.new(SampleJourney.after_the_lair(), DiaryWindow.Tab.PAGES)
	await show_window(diary)
	assert_eq(diary.chosen, 1, "si apre sull'ultima pagina trovata")
	assert_true("turmsi lahig uoi" in read(diary.reader))
	await hand.key(KEY_DOWN)
	assert_eq(diary.chosen, 2)
	var text: String = read(diary)
	assert_true("???" in text and "Cripta Dimenticata" in read(diary.reader), text)
	assert_false("I morti non mentono" in text)
	assert_false("Diario di Malakar, III" in text)


func test_un_diario_vuoto_non_e_rotto() -> void:
	for tab: DiaryWindow.Tab in [DiaryWindow.Tab.SHARDS, DiaryWindow.Tab.PAGES, DiaryWindow.Tab.SECRETS, DiaryWindow.Tab.CHRONICLE]:
		await show_window(DiaryWindow.new(journey, tab))
		assert_empty(spills(stack.top()))
		await hand.key(KEY_ESCAPE)
		await wait_frames(2)
		assert_false(stack.is_open(), "senza niente da scegliere Esc chiude lo stesso")


## Ogni testo del diario, nelle due lingue e con le scritte al massimo: o ci sta, o si può scorrere.
func test_ogni_pagina_si_legge_tutta() -> void:
	var full: Journey = SampleJourney.after_the_lair()
	full.lore.assign(GameTables.table("storia", "LORE").keys())
	full.secrets.assign(GameTables.table("segreti", "SECD").keys())
	enlarge(PlayerSettings.MAX_TEXT_SCALE)
	var problems: Array = []
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for tab: DiaryWindow.Tab in [DiaryWindow.Tab.PAGES, DiaryWindow.Tab.SECRETS]:
			var diary := DiaryWindow.new(full, tab)
			await show_window(diary)
			for i: int in diary.entries.size():
				diary.pick(i)
				await wait_frames(2)
				var column: Control = diary.reader.get_child(0) as Control
				if column.size.y > diary.reader.size.y + 1.0 and not diary.reader.is_long():
					problems.append("%s: %s" % [language, diary.entries[i].name.text()])
				if column.size.x > diary.reader.size.x + 1.0:
					problems.append("%s troppo largo: %s" % [language, diary.entries[i].name.text()])
			problems.append_array(spills(diary))
			stack.close_all()
			await wait_frames(1)
	assert_empty(problems)


func test_le_finestre_ci_stanno_con_le_scritte_grandi() -> void:
	enlarge(PlayerSettings.MAX_TEXT_SCALE)
	var travelled: Journey = SampleJourney.after_the_lair()
	for language: String in ["it", "en"]:
		TranslationServer.set_locale(language)
		for make: Callable in [PauseWindow.new.bind(travelled), QuestWindow.new.bind(travelled), DiaryWindow.new.bind(travelled), DiaryWindow.new.bind(travelled, DiaryWindow.Tab.CHRONICLE)]:
			await show_window(make.call() as GameWindow)
			assert_empty(spills(stack.top()), "%s %s" % [language, (stack.top().get_script() as Script).get_global_name()])
			stack.close_all()


func test_cambiando_lingua_si_riscrive_tutto() -> void:
	var travelled: Journey = SampleJourney.on_the_road()
	await show_window(QuestWindow.new(travelled))
	TranslationServer.set_locale("en")
	await wait_frames(2)
	assert_true("Wolf" in read(stack.top()) or "wolves" in read(stack.top()), read(stack.top()))
	assert_false("Caccia ai lupi" in read(stack.top()))
