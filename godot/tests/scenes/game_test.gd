extends GameCase
## La partita dall'inizio: passaggi, porte chiuse, parlare, salvare, uscire.


func test_si_comincia_in_piazza_con_un_cartello_e_la_partita_salvata() -> void:
	await start()
	assert_eq(trip().zone, "town")
	assert_true(trip().battle.hero.at.distance_to(Journey.HOME) < 1.0, str(trip().battle.hero.at))
	await until(func() -> bool: return game.notices.announced() == "Aldoria, la Città", "manca il cartello della zona")
	assert_true(saved() != null, "la partita è sul disco")
	assert_eq(goal_tag().shown_goal()[-1], "Parla con il Re Aldric nel castello (nord-ovest)")


func test_una_porta_porta_dentro_e_riporta_fuori_accanto_alla_stessa() -> void:
	await start()
	await take_way("in_castle")
	await settle()
	assert_eq(trip().zone, "in_castle")
	assert_true(way_to("town").at.distance_to(trip().battle.hero.at) < 2.0, "si compare accanto alla porta")
	await take_way("town")
	await settle()
	assert_eq(trip().zone, "town")
	assert_true(way_to("in_castle").at.distance_to(trip().battle.hero.at) < 2.5, "si esce da dove si era entrati")


func test_durante_un_passaggio_i_tasti_non_fanno_niente() -> void:
	await start()
	await take_way("in_castle")
	assert_true(game.is_travelling)
	assert_true(trip().is_waiting())
	await hand.key(KEY_ESCAPE)
	await hand.key(KEY_M)
	assert_false(trip().windows.is_open())
	await settle()


func test_la_tana_resta_chiusa_finche_la_storia_non_la_apre() -> void:
	journey.swear()
	await start("forest")
	calm()
	await take_way("tana@1")
	assert_false(game.is_travelling)
	assert_eq(trip().zone, "forest")
	var reason: String = GameTables.table("atto1", "A1LOCK")["tana"]
	assert_true(reason in game.notices.shown(), str(game.notices.shown()))


func test_un_posto_non_ancora_costruito_lo_dice() -> void:
	await start()
	await take_way("desert")
	assert_false(game.is_travelling)
	assert_true(tr("game.not_built") in game.notices.shown(), str(game.notices.shown()))


func test_la_stanza_del_motel_si_apre_solo_con_la_sua_chiave() -> void:
	journey.room = 2
	await start("in_motel2")
	await take_way("in_stanza1")
	assert_eq(trip().zone, "in_motel2")
	assert_false(game.is_travelling)
	await take_way("in_stanza2")
	await settle()
	assert_eq(trip().zone, "in_stanza2")
