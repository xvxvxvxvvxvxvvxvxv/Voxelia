extends StoryCase
## Le missioni secondarie, confrontate con i casi misurati sull'originale (docs/regole/storia.md, S22–S27).


func _offer(who: String, level: int) -> Variant:
	var id: String = journey.quests.offer(who, level, journey.story)
	return id if not id.is_empty() else null


func test_s22_le_ricompense() -> void:
	for row: Dictionary in rows("S22"):
		var prize: Vector2i = QuestLog.reward(row["ingresso"]["missione"], int(row["ingresso"]["livello"]))
		assert_eq(prize, Vector2i(row["uscita"]["oro"], row["uscita"]["xp"]), str(row["ingresso"]))


func test_s23_chi_offre_che_cosa() -> void:
	for row: Dictionary in rows("S23"):
		var given: Dictionary = row["ingresso"]
		journey.quests.turn[given["personaggio"]] = int(given.get("qi", 0))
		journey.story.chapters.assign(["c1"] if given.get("capitolo_c1", false) else [])
		assert_eq(_offer(given["personaggio"], int(given["livello"])), row["uscita"]["missione"], str(given))


func test_s24_accettare() -> void:
	var wanted: Dictionary = expected("S24")
	assert_true(journey.accept_quest("marcus", "c1"))
	assert_eq(journey.quests.active.size(), 1)
	var quest: QuestLog.Active = journey.quests.active[0]
	assert_eq([quest.id, quest.giver, quest.count], [wanted["q"][0]["id"], wanted["q"][0]["npc"], 0])
	assert_eq(journey.quests.turn["marcus"], int(wanted["qi"]))
	assert_eq(_offer("marcus", 1), wanted["altra_offerta"])
	assert_false(journey.accept_quest("marcus", "c2"), "una alla volta")
	assert_eq(log, ["cartello: Missione accettata"] as Array[String])


func test_s25_uccidere_oltre_il_numero() -> void:
	journey.accept_quest("marcus", "c1")
	for i: int in int(rows("S25")[0]["ingresso"]["lupi"]):
		slay(["lupo"], "forest")
	assert_eq(journey.quests.active[0].count, int(expected("S25")["conto"]))
	assert_eq(journey.quests.active[0].is_ready(), expected("S25")["pronta"])


func test_s26_la_consegna() -> void:
	var wanted: Dictionary = expected("S26")
	journey.accept_quest("marcus", "c1")
	assert_false(journey.deliver_quest("marcus"), "non è pronta")
	journey.quests.active[0].count = 8
	assert_true(journey.deliver_quest("marcus"))
	assert_eq(journey.hero.gold - 30, int(wanted["oro"]))
	assert_eq(journey.hero.level, int(wanted["livello"]))
	assert_eq(journey.hero.xp, int(wanted["xp"]))
	assert_eq(journey.quests.done["c1"], int(wanted["qd"]))
	assert_eq(_offer("marcus", journey.hero.level), wanted["prossima"])
	assert_true("messaggio: Livello 2! Attacco e vita aumentati." in log, str(log))


func test_s27_cinque_missioni() -> void:
	for giver: String in ["marcus", "tommaso", "mira", "borin", "rosa"]:
		assert_true(journey.accept_quest(giver, journey.quests.offer(giver, 1, journey.story)), giver)
	assert_eq(journey.quests.active.size(), int(expected("S27")["attive"]))
	assert_eq(_offer("gilda", 1), expected("S27")["offerta_di_gilda"])
	var talking: Conversation = talk("gilda")
	assert_true(talking.quest == null)
	assert_eq(talking.notice.text(), "Hai già 5 missioni attive: completane qualcuna.")
	assert_true(journey.abandon_quest("rosa"))
	assert_true(_offer("gilda", 1) != null, "tolta una, torna il posto")


func test_le_raccolte_cadono_con_la_loro_probabilita() -> void:
	var id: String = "m1"
	var quest: Dictionary = QuestLog.info(id)
	assert_eq(quest["t"], "col")
	journey.accept_quest("mira", id)
	dice.queue.assign([0.99, 0.0])
	slay([quest["e"][0], quest["e"][0]], "forest")
	assert_eq(journey.quests.active[0].count, 1)


func test_un_passaggio_si_apre_consegnando() -> void:
	for id: String in GameTables.table("missioni", "QT"):
		if QuestLog.info(id).has("unl"):
			journey.quests.active.append(QuestLog.Active.new(id, "marcus", 999))
			assert_true(journey.deliver_quest("marcus"))
			assert_true(str(QuestLog.info(id)["unl"]) in journey.quests.unlocked, id)
			return
	fail("nessuna missione da provare")


func test_ogni_missione_ha_titolo_testo_e_avanzamento() -> void:
	var problems: Array = []
	for who: String in GameTables.table("personaggi", "NPCS"):
		for id: String in QuestLog._quests_of(who):
			var quest := QuestLog.Active.new(id, who)
			for text: String in [quest.title().text(), quest.progress().text(), Phrase.new(QuestLog.info(id)["tx"]).text()]:
				if text.strip_edges().is_empty() or text.contains("{"):
					problems.append("%s: «%s»" % [id, text])
	assert_empty(problems)


func test_si_salvano_e_si_rileggono() -> void:
	journey.accept_quest("marcus", "c1")
	journey.quests.active[0].count = 5
	journey.quests.done["t1"] = 2
	journey.quests.unlocked.append("rovine")
	var again: QuestLog = QuestLog.from_data(JSON.parse_string(JSON.stringify(journey.quests.to_data())))
	assert_eq(again.to_data(), journey.quests.to_data())


func test_le_missioni_tolte_o_inventate_spariscono() -> void:
	var log_read: QuestLog = QuestLog.from_data({"active": [{"id": "mo1", "giver": "moreau", "count": 1}, {"id": "boh", "giver": "marcus"},
		{"id": "c1", "giver": "rosa"}, {"id": "c1", "giver": "marcus", "count": 1e9}, {"id": "c2", "giver": "marcus"}, "x", null], "done": [], "turn": 3})
	assert_eq(log_read.active.size(), 1)
	assert_eq(log_read.active[0].count, 8)
