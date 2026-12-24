extends GameCase
## La partita quando si combatte: maledizioni, boss, frammento, caduta.


func _open_lair() -> void:
	reach(5)
	log.clear()


func _boss() -> Foe:
	for foe: Foe in trip().battle.foes:
		if foe.is_boss:
			return foe
	return null


func test_sulla_soglia_si_sceglie_e_si_puo_restare_fuori() -> void:
	_open_lair()
	await start("forest")
	calm()
	await take_way("tana@1")
	assert_true(top() is CurseWindow, str(top()))
	await hand.key(KEY_ESCAPE)
	await wait_frames(2)
	assert_eq(trip().zone, "forest")
	assert_false(game.is_travelling)
	await take_way("tana@1")
	await hand.key(KEY_ENTER)
	await settle()
	assert_eq(trip().zone, "tana@1")
	assert_eq(trip().outing.curses, [] as Array[StringName])


func test_le_maledizioni_valgono_anche_al_piano_di_sotto_e_finiscono_fuori() -> void:
	_open_lair()
	await start("forest")
	calm()
	await take_way("tana@1")
	var sheet := top() as CurseWindow
	sheet.toggles[Curse.THIRST].choose(1)
	assert_eq(sheet.chosen(), [Curse.THIRST] as Array[StringName])
	sheet.cursed_button.pressed.emit()
	await settle()
	assert_eq(trip().outing.curses, [Curse.THIRST] as Array[StringName])
	calm()
	journey.memory.gates[trip().outing._key()] = true
	trip().outing._open_gate()
	await take_way("tana@2")
	await settle()
	assert_eq(trip().zone, "tana@2")
	assert_eq(trip().outing.curses, [Curse.THIRST] as Array[StringName])
	game.travel("forest")
	await settle()
	assert_eq(trip().outing.curses, [] as Array[StringName])


func test_i_nemici_sconfitti_contano_per_la_storia() -> void:
	reach(3)
	await start("forest")
	var foe: Foe = Foe.of_kind("goblin")
	foe.at = trip().battle.hero.at + Vector2.RIGHT
	trip().battle.add_foe(foe)
	trip().battle.hurt_foe(foe, 99999, false, true)
	trip().battle.flush()
	trip().outing.flush()
	assert_eq(journey.story.count, 1)
	assert_eq(journey.kills, 1)


func test_la_resa_del_boss_si_decide_e_resta_nella_partita() -> void:
	_open_lair()
	await start("tana@2")
	calm()
	var boss: Foe = _boss()
	trip().battle.hero.at = boss.at + Vector2(1.2, 0.0)
	trip().outing.yielded = boss
	boss.has_surrendered = true
	trip().outing._ask_at = 0.0
	await until(func() -> bool: return top() is AskWindow, "la domanda non arriva")
	(top() as AskWindow).buttons[0].pressed.emit()
	await wait_frames(4)
	assert_eq(journey.deeds.lords.get("tana"), 1)
	assert_eq(journey.runs.get("tana"), 1)
	var shard: ZoneThing = trip().outing.of_kind(ZoneThing.SHARD)[0]
	# Il bottino può cadergli addosso: qui si guarda il frammento.
	for drop: ZoneThing in trip().outing.of_kind(ZoneThing.DROP):
		trip().outing.things.erase(drop)
	await stand_by(shard)
	await hand.key(KEY_R)
	assert_eq(journey.shards, ["tana"] as Array[String])
	assert_false(trip().windows.is_open(), "il filmato aspetta che il frammento si sia visto")
	await until(func() -> bool: return "fr_tana" in films, "il ricordo del frammento non parte")
	await wait_frames(2)
	top().leave()
	await until(func() -> bool: return top() is PageWindow, "manca la pagina del frammento")
	top().leave()
	await wait_frames(3)
	var way_out: ZoneThing = null
	for way: ZoneThing in trip().outing.of_kind(ZoneThing.PORTAL):
		if way.is_exit:
			way_out = way
	await stand_by(way_out)
	await hand.key(KEY_R)
	assert_true(top() is AskWindow, "l'uscita chiede conferma")
	(top() as AskWindow).buttons[0].pressed.emit()
	await settle()
	assert_eq(trip().zone, "forest")
	assert_true(way_to("tana@1").at.distance_to(trip().battle.hero.at) < 3.0)


func test_chi_cade_si_risveglia_ad_aldoria_con_meno_oro() -> void:
	_open_lair()
	journey.hero.gold = 1000
	await start("tana@1")
	calm()
	trip().battle.hurt_hero(99999.0)
	trip().battle.flush()
	trip().outing.flush()
	await until(func() -> bool: return trip() != null and trip().zone == "town" and not game.is_travelling, "non si risveglia")
	assert_eq(journey.hero.gold, 850)
	assert_eq(journey.hero.life, journey.hero.life_max())
	assert_true(trip().battle.hero.at.distance_to(Journey.HOME) < 1.0)
	assert_eq(saved().hero.gold, 850)


func test_con_incubo_la_caduta_chiude_la_partita() -> void:
	journey.hero.difficulty = 3
	await start("tana@1")
	calm()
	trip().battle.hurt_hero(99999.0)
	trip().battle.flush()
	trip().outing.flush()
	await until(func() -> bool: return has_left, "la partita non finisce")
	assert_false(SaveStore.new(folder).exists())
