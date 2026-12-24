extends StoryCase
## La partita: il nome, l'eroe nuovo, i livelli, le cadute, le scelte, il salvataggio (docs/regole/storia.md, S01–S03, S20, S28, S30).


func test_s01_il_nome() -> void:
	for row: Dictionary in rows("S01"):
		assert_eq(Journey.newborn(row["ingresso"]["campo"], HeroLook.standard(), 1).hero_name, row["uscita"]["nome"], str(row["ingresso"]))


func test_il_nome_non_resta_mai_a_meta_di_un_emoji() -> void:
	assert_eq(Journey.clean_name("1234567890123\U01F409"), "1234567890123")
	assert_eq(Journey.clean_name("a\nb\tc"), "abc")


func test_s02_un_eroe_nuovo() -> void:
	var wanted: Dictionary = expected("S02")
	var hero: HeroSheet = journey.hero
	var got: Array = [hero.level, hero.xp, hero.gold, hero.potions, hero.life, hero.life_max(), hero.attack(), hero.defense(), hero.critical(),
		hero.xp_needed(), hero.backpack.capacity, int(journey.story.stage)]
	var fields: Array = ["livello", "xp", "oro", "pozioni", "vita", "vita_max", "attacco", "difesa", "critico", "xp_per_livello", "zaino", "st"]
	for i: int in fields.size():
		assert_eq(got[i], int(wanted[fields[i]]), fields[i])
	assert_eq(Journey.HOME_ZONE, wanted["zona"])
	assert_eq(Journey.HOME, Vector2(wanted["casella"][0], wanted["casella"][1]))
	assert_eq("%02d:%02d" % [hero.minutes / 60, hero.minutes % 60], wanted["ora"])
	assert_eq(hero.backpack.worn[GearItem.WEAPON].name, wanted["arma"])
	assert_eq(journey.objective().text(), wanted["obiettivo"])


func test_s03_i_livelli() -> void:
	for row: Dictionary in rows("S03"):
		var hero := HeroSheet.newborn()
		hero.level = int(row["ingresso"]["livello"])
		assert_eq([hero.life_max(), hero.attack(), hero.xp_needed()],
				[int(row["uscita"]["vita_max"]), int(row["uscita"]["attacco"]), int(row["uscita"]["xp_per_livello"])], str(row["ingresso"]))


func test_s28_cadere() -> void:
	var names: Array = GameTables.list("combattimento", "DFS").map(func(one: Dictionary) -> String: return one["n"])
	for row: Dictionary in rows("S28"):
		var fallen: Journey = Journey.newborn("Prova", HeroLook.standard(), names.find(row["ingresso"]["difficolta"]))
		fallen.hero.gold = int(row["ingresso"]["oro"])
		fallen.hero.life = 0
		var is_over: bool = fallen.fall()
		assert_eq(is_over, not row["uscita"]["salvataggio"], row["ingresso"]["difficolta"])
		assert_eq(fallen.hero.gold, int(row["uscita"]["oro"]), row["ingresso"]["difficolta"])
		assert_eq(fallen.hero.life == fallen.hero.life_max(), row["uscita"]["vita_piena"], row["ingresso"]["difficolta"])


func test_s30_continua_da_dove_era() -> void:
	reach(3)
	slay(["goblin", "goblin", "goblin", "arciere"], "forest")
	journey.hero.gold = 1234
	follow(_reloaded(journey))
	assert_state("S30")
	assert_eq(journey.hero.gold, int(expected("S30")["oro"]))
	assert_eq(Journey.HOME_ZONE, expected("S30")["zona"], "la zona non si salva: si ricomincia in città")


## S31: scrivere un altro nome nel campo rinomina la partita.
func test_s31_un_altro_nome() -> void:
	assert_eq(Journey.clean_name(rows("S31")[0]["ingresso"]["campo"], rows("S31")[0]["ingresso"]["salvato"]), expected("S31")["nome"])
	assert_eq(Journey.clean_name("", "Prova"), "Prova")


func test_l_orologio_un_secondo_un_minuto() -> void:
	journey.step(90.0)
	assert_almost_eq(journey.clock_minutes, 570.0, 0.001)
	assert_almost_eq(journey.playtime, 90.0, 0.001)
	assert_eq(journey.hero.minutes, 570)
	assert_eq(journey.hero.day, 1)
	journey.step(1440.0)
	assert_eq(journey.hero.day, 2)


func test_la_via_della_spada_allunga_la_vita() -> void:
	for dungeon: String in ["tana", "cripta"]:
		journey.judge(dungeon, false)
	assert_eq(journey.deeds.path(), Deeds.BALANCE)
	var before: int = journey.hero.life_max()
	log.clear()
	journey.judge("piramide", false)
	assert_eq(journey.deeds.path(), Deeds.SWORD)
	assert_eq(journey.hero.life_max(), roundi(before * 1.06))
	assert_eq(log.size(), 2, "la scelta e la via nuova: %s" % [log])
	assert_eq(_reloaded(journey).hero.life_max(), journey.hero.life_max())


func test_i_dilemmi() -> void:
	var days: Dictionary[int, String] = {}
	for i: int in 400:
		var day: String = Time.get_date_string_from_unix_time(1781510400 + i * 86400)
		days[SeededRandom.hash_text("dil48|" + day) % GameTables.list("storia", "DIL48").size()] = day
	assert_eq(days.size(), GameTables.list("storia", "DIL48").size(), "capitano tutti")
	for which: int in days:
		for is_kind: bool in [true, false]:
			var one: Journey = Journey.newborn("Prova", HeroLook.standard(), 1)
			one.hero.gold = 1000
			assert_eq(Deeds.dilemma(days[which]).size(), 3)
			assert_true(one.answer_dilemma(days[which], is_kind) == null, "dilemma %d" % which)
			assert_eq(one.karma, 1 if is_kind else -1)
			var choice: Array = GameTables.list("storia", "DIL48")[which]["a" if is_kind else "b"]
			assert_eq(one.hero.gold, 1000 + (int(choice[2]) if choice[1] in ["g", "i"] else 0), "dilemma %d" % which)
			assert_eq(one.answer_dilemma(days[which], is_kind).text(), "Hai già scelto. Torna domani per un'altra storia.")


func test_senza_monete_il_dilemma_aspetta() -> void:
	journey.hero.gold = 0
	journey.hero.potions = 0
	for i: int in 60:
		var day: String = Time.get_date_string_from_unix_time(1781510400 + i * 86400)
		var refusal: Phrase = journey.answer_dilemma(day, true)
		assert_eq(journey.deeds.dilemmas.has(day), refusal == null, "chi non può non ha scelto")
		assert_true(journey.hero.gold >= 0 and journey.hero.potions >= 0)
	assert_eq(journey.deeds.dilemmas.size(), Deeds.DILEMMAS_KEPT, "si ricorda l'ultimo mese")


func test_i_doni_degli_alleati() -> void:
	assert_eq(journey.take_gift("2026-06-15", "tana"), 0, "non è un alleato")
	journey.judge("tana", true)
	assert_eq(journey.deeds.allies(), ["tana"] as Array[String])
	assert_eq(journey.take_gift("2026-06-15", "tana"), 95)
	assert_eq(journey.take_gift("2026-06-15", "tana"), 0, "uno al giorno")
	assert_eq(journey.take_gift("2026-06-16", "tana"), 95)
	assert_eq([journey.hero.gold, journey.hero.potions], [220, 5])


func test_pagine_e_segreti() -> void:
	assert_true(journey.read_page("tana1"))
	assert_false(journey.read_page("tana1"), "si rilegge, ma non conta")
	assert_eq(journey.lore, ["tana1"] as Array[String])
	assert_true(journey.find_secret("c1"))
	assert_eq(journey.hero.xp, Journey.SECRET_XP)
	assert_false(journey.find_secret("c1"))
	assert_eq(journey.hero.xp, Journey.SECRET_XP)
	var gold: int = journey.hero.gold
	for id: String in GameTables.table("segreti", "SECD"):
		journey.find_secret(id)
	assert_eq(journey.hero.gold, gold + 1400, "tutti quelli del castello, e tutti")


func test_ogni_pagina_e_ogni_segreto_si_leggono() -> void:
	for id: String in GameTables.table("storia", "LORE"):
		journey.read_page(id)
	assert_eq(journey.lore.size(), GameTables.table("storia", "LORE").size())
	assert_eq(_reloaded(journey).lore, journey.lore)


func test_il_filmato_si_chiede_una_volta() -> void:
	assert_true(journey.want_film("prologo"))
	assert_false(journey.want_film("prologo"))
	journey.swear()
	assert_true("a1_arrivo" in journey.films_seen, "l'arrivo ad Aldoria è nel filmato del giuramento")


func test_le_tecniche_del_maestro() -> void:
	var skill: Dictionary = GameTables.list("combattimento", "SKL")[0]
	journey.hero.level = int(skill["lv"])
	journey.hero.gold = int(skill["c"]) - 1
	assert_false(journey.learn(skill["id"], int(skill["c"])))
	journey.hero.gold += 1
	assert_true(journey.learn(skill["id"], int(skill["c"])))
	assert_eq(journey.hero.gold, 0)
	assert_false(journey.learn(skill["id"], 0), "già imparata")


func test_lo_zaino_comprato() -> void:
	var bags: Array = GameTables.list("oggetti", "BAGS")
	journey.bag = bags.size() + 5
	assert_eq(journey.hero.backpack.capacity, 24 + int(bags[-1]["s"]))
	journey.bag = 0
	assert_eq(journey.hero.backpack.capacity, 24)


func test_tutto_si_salva_e_si_rilegge_uguale() -> void:
	journey = full_journey()
	assert_eq(_reloaded(journey).to_data(), journey.to_data())


## Ogni campo dell'eroe d'esempio pieno: se domani se ne aggiunge uno e ci si dimentica di salvarlo, si vede qui.
func test_ogni_campo_della_partita_si_salva() -> void:
	var full: Journey = full_journey()
	var again: Journey = _reloaded(full)
	var empty := Journey.new()
	var problems: Array = []
	for property: Dictionary in full.get_property_list():
		var name: String = property["name"]
		if not property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE or full.get(name) is Object or name.begins_with("_"):
			continue
		if name == "stash":
			assert_eq(again.stash.map(GearRecord.to_data), full.stash.map(GearRecord.to_data))
		elif str(full.get(name)) != str(again.get(name)):
			problems.append("%s non torna: %s, era %s" % [name, again.get(name), full.get(name)])
		if str(full.get(name)) == str(empty.get(name)):
			problems.append("%s: nella partita piena vale come in una vuota, la prova non lo controlla" % name)
	assert_empty(problems)


func test_un_salvataggio_storto_diventa_una_partita_buona() -> void:
	var broken: Dictionary = {"name": 12, "look": "x", "hero": {"level": -4, "xp": 1e300, "gold": -1, "life": "tanta", "backpack": [1, {}, null],
		"worn": {"w": {"slot": "h", "name": "Elmo"}}, "clock_minutes": NAN, "difficulty": 9}, "story": {"stage": 99, "step": -3, "shards": ["boh", "tana", 4]},
		"quests": [], "deeds": {"lords": {"tana": 50, "boh": 1}, "dilemmas": {"ieri": 1}}, "runs": {"tana": "due", "cripta": 3, "x": 1},
		"lore": [1, "tana1", "boh"], "stash": {}, "bag": 400, "herbs": {"legna": -2, "lunare": 3.7}}
	var fixed: Journey = Journey.from_data(broken)
	assert_eq(fixed.hero_name, "Eroe")
	assert_eq([fixed.hero.level, fixed.hero.gold, fixed.hero.difficulty], [1, 0, 3])
	assert_true(fixed.hero.xp < fixed.hero.xp_needed())
	assert_eq(fixed.hero.life, fixed.hero.life_max())
	assert_eq(fixed.hero.clock_minutes, 480.0)
	assert_eq(fixed.hero.backpack.worn[GearItem.WEAPON].name, "Pugnale", "un elmo non è un'arma")
	assert_eq(fixed.shards, ["tana"] as Array[String])
	assert_eq(fixed.lore, ["tana1"] as Array[String])
	assert_eq(fixed.runs, {"cripta": 3} as Dictionary[String, int])
	assert_eq(fixed.herbs, {"lunare": 3} as Dictionary[String, int])
	assert_eq(fixed.karma, 1)
	assert_eq(Journey.from_data({}).to_data(), Journey.new().to_data(), "da niente nasce un eroe nuovo")


func test_l_aspetto() -> void:
	assert_eq(HeroLook.keys().size(), 11)
	assert_eq(HeroLook.clean([1, 2]).get(&"hs"), 2)
	for key: StringName in HeroLook.keys():
		assert_eq(HeroLook.clean({str(key): 1e9})[key], HeroLook.choices(key).size() - 1, str(key))
		assert_eq(HeroLook.clean({str(key): -5})[key], 0, str(key))
		assert_false(HeroLook.title(key).text().is_empty())
	var now: Dictionary[StringName, int] = HeroLook.standard()
	now[HeroLook.HELMET] = 1
	var drawn: Dictionary[StringName, int] = HeroLook.random(SeededRandom.new(5), now)
	assert_eq(drawn[HeroLook.HELMET], 1)
	assert_eq(HeroLook.clean(drawn), drawn, "a caso ma valido")


func _reloaded(one: Journey) -> Journey:
	return Journey.from_data(JSON.parse_string(JSON.stringify(one.to_data(), "", false, true)))


func test_le_vetrine_rovinate_si_lasciano_perdere() -> void:
	assert_eq(Journey.from_data({"shops": {"borin": {"stamp": 4}, "ugo": "rotto", "nessuno": {"stamp": "x"}}}).shops, {})
	assert_eq(Journey.from_data({"shops": [1]}).shops, {})
	assert_eq(Journey.from_data({"shops": {"ugo": {"stamp": "a", "stock_level": -3}}}).shops, {"ugo": {"stamp": "a", "stock_level": 1}})
	assert_eq(Journey.from_data({}).shops, {}, "le partite di prima non ce l'hanno")
