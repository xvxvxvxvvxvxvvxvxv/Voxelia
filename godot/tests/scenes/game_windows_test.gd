extends GameCase
## La partita e le sue finestre: parlare, leggere, dormire, fermarsi, uscire.


func test_parlando_la_gente_si_ferma_e_lo_schermo_si_libera() -> void:
	await start("in_castle")
	await stand_by(person("ciambellano"))
	assert_eq(game.notices.prompted(), "Parla con %s" % tr(person("ciambellano").title))
	await hand.key(KEY_R)
	assert_true(top() is TalkWindow, str(top()))
	var who: Resident = trip().resident_of(person("ciambellano"))
	assert_true(who.is_talking)
	assert_true(trip().director.is_held, "la telecamera guarda chi parla")
	assert_false(goal_tag().is_visible_in_tree(), "l'HUD non sta davanti")
	assert_eq(game.notices.prompted(), "")
	await hand.key(KEY_ESCAPE)
	assert_false(trip().windows.is_open())
	assert_false(who.is_talking)
	assert_false(trip().director.is_held)
	assert_true(goal_tag().is_visible_in_tree())


func test_il_giuramento_mostra_il_filmato_e_poi_la_pagina() -> void:
	await start("in_castle")
	await stand_by(person("re"))
	await hand.key(KEY_R)
	var talk: Conversation = (top() as TalkWindow).conversation
	talk.choose(talk.option(&"oath"))
	await until(func() -> bool: return not films.is_empty(), "il filmato non parte")
	assert_eq(films, ["giuramento"] as Array[String])
	await wait_frames(2)
	assert_true(top() is ShortFilm, str(top()))
	top().leave()
	await until(func() -> bool: return top() is PageWindow, "manca la pagina del Re")
	assert_eq((top() as PageWindow)._title, "La missione del Re")
	top().leave()
	await wait_frames(3)
	assert_false(trip().windows.is_open())
	assert_false(trip().director.is_held)
	assert_eq(int(saved().story.stage), 1)


func test_dallo_zaino_si_getta_a_terra() -> void:
	await start()
	var item: GearItem = trip().outing.loot.gear(3)
	trip().sheet.backpack.items.append(item)
	trip().sheet.backpack.emit_changed()
	trip().interface.toggle_bag()
	trip().interface.choose(item)
	await create_tween().tween_interval(0.6).finished
	await hand.click((trip().interface as WorkshopInterface).drop_button)
	assert_false(item in trip().sheet.backpack.items)
	assert_true(trip().outing.of_kind(ZoneThing.DROP).any(func(drop: ZoneThing) -> bool: return drop.item == item), "è per terra")


func test_due_pagine_si_leggono_una_dopo_l_altra() -> void:
	await start()
	journey.panel_opened.emit(Phrase.new("prima"), null, Phrase.new("uno"))
	journey.panel_opened.emit(Phrase.new("seconda"), null, Phrase.new("due"))
	await until(func() -> bool: return top() is PageWindow, "la pagina non si apre")
	assert_eq((top() as PageWindow)._title, "prima")
	top().leave()
	await wait_frames(3)
	assert_eq((top() as PageWindow)._title, "seconda")


func test_i_tasti_aprono_mappa_missioni_diario_e_pausa() -> void:
	await start()
	for pair: Array in [[KEY_M, MapWindow], [KEY_J, QuestWindow], [KEY_K, DiaryWindow], [KEY_ESCAPE, PauseWindow]]:
		await hand.key(pair[0] as Key)
		assert_true(is_instance_of(top(), pair[1]), "tasto %s: %s" % [OS.get_keycode_string(pair[0] as Key), top()])
		top().leave()
		await wait_frames(2)


func test_dalla_pausa_si_salva_e_si_esce() -> void:
	await start()
	journey.hero.gold = 777
	await hand.key(KEY_ESCAPE)
	(top() as PauseWindow).buttons[&"quit"].pressed.emit()
	await until(func() -> bool: return has_left, "non si torna al menu")
	assert_eq(game.journey.hero.gold, 777, "in partita")
	assert_eq(saved().hero.gold, 777)


func test_il_letto_fa_mattina_solo_col_buio() -> void:
	journey.room = 1
	journey.clock.minutes = 12.0 * 60.0
	await start("in_stanza1")
	var bed: ZoneThing = trip().outing.of_kind(ZoneThing.BED)[0]
	await stand_by(bed)
	await hand.key(KEY_R)
	assert_true(Services.NOT_SLEEPY in game.notices.shown(), str(game.notices.shown()))
	assert_eq(journey.nights, 0)
	journey.clock.minutes = 23.0 * 60.0
	await wait_frames(2)
	await hand.key(KEY_R)
	await settle()
	assert_eq(journey.nights, 1)
	assert_almost_eq(journey.clock.hour(), 7.0, 0.2)


func test_l_arazzo_prima_e_un_segreto_e_poi_un_passaggio() -> void:
	await start("cas_galleria")
	await take_way("cas_passaggio")
	assert_eq(trip().zone, "cas_galleria")
	await until(func() -> bool: return top() is PageWindow, "il segreto non si legge")
	assert_true("c2" in journey.secrets, str(journey.secrets))
	top().leave()
	await wait_frames(3)
	await take_way("cas_passaggio")
	await settle()
	assert_eq(trip().zone, "cas_passaggio")


func test_i_manifesti_e_i_fiori_si_leggono() -> void:
	await start()
	for id: String in ["manifesto", "fiori"]:
		var sheet: ZoneThing = trip().outing.of_kind(ZoneThing.NOTICE).filter(func(thing: ZoneThing) -> bool: return thing.id == id)[0]
		await stand_by(sheet)
		await hand.key(KEY_R)
		await wait_frames(2)
		assert_true(top() is PageWindow, "«%s» non si legge" % id)
		top().leave()
		await wait_frames(3)


func test_la_figura_incappucciata_e_nella_partita() -> void:
	reach(1)
	journey.clock.minutes = 18.0 * 60.0
	await start()
	assert_true(await until(func() -> bool: return trip().watcher.is_here(), "non compare"))
	trip().battle.hero.at = trip().watcher.at + Vector2(1.0, 0.0)
	assert_true(await until(func() -> bool: return "cu1" in journey.story.figures, "non sparisce"))


## Chi passa a un altro programma nel mezzo di uno scontro non deve ritrovarsi l'eroe a terra.
func test_se_la_finestra_perde_il_primo_piano_il_gioco_va_in_pausa() -> void:
	await start("forest")
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	await wait_frames(2)
	assert_true(top() is PauseWindow, "si apre la pausa")
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_eq(trip().windows.get_child_count(), 1, "una volta sola")
	trip().windows.close_all()
	await wait_frames(2)
	Game.pauses_alone = false
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	Game.pauses_alone = true
	assert_true(top() == null, "nelle foto e nelle giocate automatiche no")
