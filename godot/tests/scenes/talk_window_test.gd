extends WindowCase
## Parlare con qualcuno come farebbe una persona: tasti, pulsanti e clic veri, dal saluto del Re alla consegna di una missione.

var window: TalkWindow


func _meet(who: String, model: String, asleep: bool = false) -> void:
	window = TalkWindow.new(talk(who, asleep), model)
	stack.open(window)
	await wait_frames(3)


## Va sulla prima scelta di un tipo e la preme.
func _pick(kind: StringName) -> void:
	if window.is_saying():
		await confirm()
	var is_there := func(here: Control) -> bool: return here is TalkChoice and (here as TalkChoice).option.kind == kind
	if not await walk(down, is_there) and not await walk(up, is_there):
		fail("non si arriva a «%s»" % kind)
		return
	await confirm()
	await wait_frames(2)


func _swear() -> void:
	await _meet("re", "personaggi/re_in_castle")
	assert_true(window.is_saying(), "il Re sta parlando")
	await confirm()
	assert_false(window.is_saying(), "il primo tasto finisce la frase")
	assert_eq(int(journey.story.stage), int(StoryProgress.Stage.BEFORE_OATH), "e non sceglie ancora niente")
	assert_eq((focus() as TalkChoice).option.kind, &"oath", "si comincia dal giuramento")
	await confirm()
	assert_eq(int(journey.story.stage), int(StoryProgress.Stage.SHARDS), "ora si è giurato")
	assert_true("pannello: La missione del Re" in log, str(log))
	assert_eq(stack.top(), window as GameWindow, "la conversazione continua")
	await _pick(&"goodbye")
	assert_false(stack.is_open())


func test_il_giuramento_da_tastiera() -> void:
	await _swear()


func test_il_giuramento_dal_controller() -> void:
	is_pad = true
	await _swear()


func _quest_round() -> void:
	reach(3)
	await _meet("marcus", "personaggi/marcus_town")
	await _pick(&"quest_accept")
	assert_eq(journey.quests.active.size(), 1, "accettata")
	assert_eq(window.conversation.quest.state, &"active")
	assert_true(focus() is TalkChoice, "il focus non si perde quando le scelte cambiano")
	await back()
	assert_false(stack.is_open(), "Esc saluta")
	journey.quests.active[0].count = journey.quests.active[0].needed()
	var gold: int = journey.hero.gold
	await _meet("marcus", "personaggi/marcus_town")
	assert_eq(window.conversation.quest.state, &"ready")
	await _pick(&"quest_deliver")
	assert_true(journey.hero.gold > gold, "pagata")
	assert_true(journey.quests.active.is_empty())


func test_una_missione_da_tastiera() -> void:
	await _quest_round()


func test_una_missione_dal_controller() -> void:
	is_pad = true
	await _quest_round()


func test_un_racconto_si_sfoglia_fino_in_fondo() -> void:
	reach(0)
	await _meet("ciambellano", "personaggi/ciambellano_in_castle")
	await _pick(&"listen")
	var pages: int = window.conversation.page_count
	assert_true(pages > 1)
	for i: int in pages:
		assert_eq(window.conversation.page, i)
		assert_true(window.is_saying(), "ogni pagina si scrive da capo")
		await confirm()
		await confirm()
	assert_eq(journey.story.step, 1, "il passo della storia è fatto")
	assert_eq(stack.top(), window as GameWindow)


func test_col_mouse_e_coi_numeri() -> void:
	await _meet("re", "personaggi/re_in_castle")
	await create_tween().tween_interval(0.35).finished
	await hand.click(window.choices[2])
	assert_false(window.is_saying(), "il primo clic finisce la frase")
	assert_true(window.conversation.heading == null, "senza chiedere niente")
	await hand.click(window.choices[2])
	assert_eq(window.conversation.heading.text(), "Hai chiesto: «Chi è Malakar?»")
	await hand.key(KEY_SPACE)
	await hand.key(KEY_2)
	assert_eq(window.conversation.heading.text(), "Hai chiesto: «Cos'è la Corona di Voxel?»", "il 2 è la seconda")


## La frase si scrive da sola fino in fondo, e la scena non resta mai con una lettera in meno.
func test_la_frase_finisce_da_sola() -> void:
	await _meet("gatto", "personaggi/gatto")
	await create_tween().tween_interval(0.022 * window.conversation.line.unquoted().length() + 1.6).finished
	assert_false(window.is_saying())


## Il maestro ha una scelta per ogni tecnica: con le scritte grandi si scorre, e quella col focus si vede sempre intera.
func test_molte_scelte_ci_stanno() -> void:
	journey.hero.level = 60
	journey.swear()
	for big: float in [1.0, PlayerSettings.MAX_TEXT_SCALE]:
		root.theme = ThemeScaler.scaled(WorkshopTheme.make(), big)
		for who: Array in [["dino", "personaggi/dino_in_caserma"], ["moreau", "personaggi/moreau_town"], ["re", "personaggi/re_in_castle"]]:
			await _meet(who[0] as String, who[1] as String)
			await create_tween().tween_interval(0.35).finished
			window.finish_line()
			var problems: Array[String] = []
			for i: int in window.choices.size():
				await wait_frames(3)
				if not focus() is TalkChoice:
					problems.append("scelta %d: focus perso" % i)
					break
				problems.append_array(cut_off([focus()], (focus().get_parent().get_parent().get_parent() as Control).get_global_rect()))
				await down()
			problems.append_array(cut_off(window.find_children("*", "KraftSheet", true, false), get_viewport().get_visible_rect()))
			assert_empty(problems, "%s con le scritte a %s" % [who[0], big])
			stack.close_all()
			await wait_frames(1)


func test_chi_dorme_si_saluta_e_basta() -> void:
	await _meet("rosa", "personaggi/rosa", true)
	assert_eq(window.choices.size(), 1)
	await confirm()
	await confirm()
	assert_false(stack.is_open())


func test_cambiando_lingua_si_riscrive() -> void:
	await _meet("re", "personaggi/re_in_castle")
	TranslationServer.set_locale("en")
	await wait_frames(3)
	assert_eq(window.conversation.line.unquoted(), window.get("_line").text)
	assert_true((window.get("_line") as Label).text.begins_with("Come closer") or (window.get("_line") as Label).text != "Avvicinati, eroe. Il regno ha bisogno di te.")


## La frase ha sempre il suo spazio, anche con un avviso sotto: una volta quello del Maestro la schiacciava a zero.
func test_la_frase_ha_sempre_posto() -> void:
	for who: Array in [["dino", "personaggi/dino_in_caserma"], ["portiere", "personaggi/portiere"], ["re", "personaggi/re_in_castle"]]:
		journey.room = 2
		await _meet(who[0] as String, who[1] as String)
		var line: Label = window.get("_line")
		var frame: Control = line.get_parent()
		assert_true(frame.size.y >= line.size.y - 1.0 and line.size.y > 20.0, "%s: riga alta %s in uno spazio di %s" % [who[0], line.size.y, frame.size.y])
		stack.close_all()


## Una pagina si apre sopra la conversazione: chiusa, il focus torna alla scelta che l'ha aperta.
func test_dopo_una_pagina_si_riprende_da_li() -> void:
	journey.panel_opened.connect(func(title: Phrase, note: Phrase, text: Phrase) -> void: stack.open(PageWindow.of(title, note, text, &"")))
	await _meet("remo", "personaggi/gatto")
	await _pick(&"tale")
	assert_true(stack.top() is PageWindow)
	await back()
	await wait_frames(2)
	assert_eq(stack.top(), window as GameWindow)
	assert_eq((focus() as TalkChoice).option.kind, &"tale")
