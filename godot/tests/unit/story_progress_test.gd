extends StoryCase
## I passi della storia, confrontati con i casi misurati sull'originale (docs/regole/storia.md, S04–S21).


func test_s04_la_tana_chiusa_prima_del_giuramento() -> void:
	assert_false(journey.story.can_enter("tana@1"))
	assert_eq(journey.story.closed_reason("tana@1").text(), expected("S04")["messaggio"])


func test_s05_orsino_prima_del_giuramento_non_racconta() -> void:
	assert_true(talk("ciambellano").option(&"listen") == null)


func test_s06_il_giuramento() -> void:
	var king: Conversation = talk("re")
	king.choose(king.option(&"oath"))
	assert_state("S06")
	assert_eq(log, ["filmato: giuramento", "pannello: La missione del Re"] as Array[String])
	assert_true(king.option(&"oath") == null, "non si giura due volte")
	assert_false(journey.swear())


func test_s07_marcus_prima_di_orsino_non_racconta() -> void:
	reach(0)
	assert_true(talk("marcus").option(&"listen") == null)


func test_s08_orsino() -> void:
	reach(0)
	assert_eq(listen("ciambellano"), int(expected("S08")["pagine"]))
	assert_state("S08")


func test_un_racconto_lasciato_a_meta_non_conta() -> void:
	reach(0)
	var talking: Conversation = talk("ciambellano")
	talking.choose(talking.option(&"listen"))
	talking.choose(talking.option(&"next"))
	assert_eq(journey.story.step, 0)
	assert_true(talk("ciambellano").option(&"listen") != null, "si ricomincia da capo")


func test_s09_la_foresta_troppo_presto() -> void:
	reach(1)
	journey.entered("forest")
	assert_state("S09")


func test_s10_marcus() -> void:
	reach(1)
	assert_eq(listen("marcus"), int(expected("S10")["pagine"]))
	assert_state("S10")


func test_s11_le_tracce_nella_foresta() -> void:
	reach(2)
	journey.entered("town")
	assert_eq(journey.story.step, 2, "la città non è la foresta")
	journey.entered("forest")
	assert_state("S11")


func test_s12_nemici_sbagliati() -> void:
	reach(3)
	slay(rows("S12")[0]["ingresso"]["uccisi_in_forest"], "forest")
	assert_state("S12")


func test_s13_zona_sbagliata() -> void:
	reach(3)
	slay(["goblin"], "tana@1")
	assert_state("S13")


func test_s14_cinque_goblin() -> void:
	reach(3)
	slay(["goblin", "goblin", "goblin", "arciere", "arciere"], "forest")
	assert_state("S14")


func test_s15_il_sesto() -> void:
	reach(3)
	slay(["goblin", "goblin", "goblin", "arciere", "arciere", "arciere"], "forest")
	assert_state("S15")
	assert_eq(journey.kills, 6)


func test_s16_la_tana_e_ancora_chiusa() -> void:
	reach(4)
	assert_eq(journey.story.closed_reason("tana@1").text(), expected("S16")["messaggio"])


func test_s17_di_nuovo_da_marcus() -> void:
	reach(4)
	assert_eq(listen("marcus"), int(expected("S17")["pagine"]))
	assert_state("S17")


## Il pannello delle maledizioni che nell'originale si apre sulla porta è del dungeon: qui conta che la porta sia aperta.
func test_s18_la_tana_aperta() -> void:
	reach(5)
	assert_true(journey.story.can_enter("tana@1"))
	assert_true(journey.story.closed_reason("tana") == null)
	assert_false(journey.story.can_enter("cripta@1"), "gli altri dungeon aspettano il loro capitolo")
	assert_true(journey.story.can_enter("forest"), "il resto del mondo non è affar suo")


## Il signore che si ferma a 1 di vita lo fa il combattimento: finché non si sceglie, per la storia non è successo niente.
func test_s19_la_resa() -> void:
	reach(5)
	var wanted: Dictionary = expected("S19")
	var arena := Arena.new()
	var king: Foe = arena.foe("re_goblin", 1.0)
	king.life = 10
	arena.battle.hurt_foe(king, 500, false, true)
	arena.run(10)
	assert_eq([king in arena.battle.foes, king.life], [wanted["ancora_vivo"], int(wanted["vita_del_boss"])])
	assert_eq(arena.count(&"surrender"), 1, "il pannello della scelta si apre su questo")
	assert_eq(["tana" in journey.shards, journey.wins.has("tana"), journey.karma], [wanted["frammento_a_terra"], false, 0])


func test_s20_risparmiarlo() -> void:
	reach(5)
	var wanted: Dictionary = expected("S20")
	journey.judge("tana", true)
	journey.finish_dungeon("tana")
	assert_eq(journey.deeds.lords.get("tana"), int(wanted["scelte"]["tana"]))
	assert_eq(journey.karma, int(wanted["karma"]))
	assert_eq(str(journey.deeds.path()), wanted["via"])
	assert_eq(journey.wins["tana"], int(wanted["vittorie"]))
	assert_eq(journey.runs["tana"], int(wanted["ciclo"]))


func test_s21_il_frammento() -> void:
	reach(5)
	log.clear()
	assert_true(journey.take_shard("tana"))
	assert_state("S21")
	assert_eq(Array(journey.shards, TYPE_NIL, "", null), expected("S21")["sh"])
	assert_eq(log[0], "filmato: fr_tana")
	assert_false(journey.take_shard("tana"), "un frammento si prende una volta sola")


func test_il_capitolo_dopo_aspetta_il_frammento() -> void:
	reach(5)
	assert_false(journey.story.is_ready())
	assert_eq(journey.story.teller(), "")
	journey.take_shard("tana")
	assert_eq(journey.story.teller(), "lia")


## Tutto l'Atto I, un passo alla volta secondo quello che chiede la tabella, fino al sesto frammento e oltre.
func test_tutto_l_atto_uno_si_finisce() -> void:
	reach(0)
	var chapters: Array = GameTables.list("atto1", "A1C")
	var steps: int = 0
	var expected_steps: int = 0
	for chapter: Dictionary in chapters:
		expected_steps += (chapter["passi"] as Array).size()
		for step: Dictionary in chapter["passi"]:
			assert_true(journey.story.is_ready(), "%s: il passo «%s» si può fare" % [chapter["id"], step["ti"]])
			var before: int = journey.story.step
			match step["t"]:
				"talk":
					assert_true(listen(step["who"]) > 0, step["ti"])
				"go":
					journey.entered(step["z"])
				"notte":
					journey.story.kept_vigil(step["z"])
				"kill", "col":
					for i: int in int(step["n"]):
						slay([step["e"][0]], step.get("z", "forest"))
			assert_eq(journey.story.step, before + 1, "%s, «%s»" % [chapter["id"], step["ti"]])
			steps += 1
		assert_true(journey.story.can_enter(chapter["dg"]), "si apre " + str(chapter["dg"]))
		if chapter["dg"] in GameTables.list("dungeon", "SHARDS"):
			journey.take_shard(chapter["dg"])
	assert_eq(steps, expected_steps)
	assert_eq(journey.shards.size(), 6)
	assert_eq(journey.story.stage, StoryProgress.Stage.ALL_SHARDS)
	assert_eq(journey.story.place(), StoryProgress.NOWHERE)
	assert_true("rovine" in journey.quests.unlocked, "il passo che apre il cancello ovest")
	assert_eq(journey.objective().text(), "Riporta i sei frammenti al Re Aldric")


func test_le_figure_incappucciate_si_vedono_una_volta() -> void:
	reach(1)
	var seen: Array[String] = []
	for one: Dictionary in GameTables.list("atto1", "A1CU"):
		if one["cap"] == "c1":
			for hour: float in [12.0, 18.0, 23.0]:
				var id: String = journey.story.watcher(one["z"], hour)
				if not id.is_empty():
					journey.watcher_met(id)
					seen.append(id)
	assert_false(seen.is_empty())
	for one: Dictionary in GameTables.list("atto1", "A1CU"):
		assert_eq(seen.count(one["id"]), 1 if one["cap"] == "c1" else 0, one["id"])


func test_i_segni_sopra_la_testa() -> void:
	assert_eq(StoryMarks.of(journey, "re"), StoryMarks.NEWS)
	assert_eq(StoryMarks.of(journey, "ciambellano"), StoryMarks.NONE)
	assert_eq(StoryMarks.of(journey, "tommaso"), StoryMarks.NEWS, "ha una missione")
	reach(0)
	assert_eq(StoryMarks.of(journey, "re"), StoryMarks.NONE)
	assert_eq(StoryMarks.of(journey, "ciambellano"), StoryMarks.NEWS)
	journey.accept_quest("tommaso", "t1")
	var active: QuestLog.Active = journey.quests.of_giver("tommaso")
	assert_eq(StoryMarks.of(journey, "tommaso"), StoryMarks.NONE)
	active.count = active.needed()
	assert_eq(StoryMarks.of(journey, "tommaso"), StoryMarks.REWARD)


## Il segno «…» sta su chi una missione manda a cercare.
func test_il_segno_di_chi_e_atteso() -> void:
	for id: String in GameTables.table("missioni", "QT"):
		var quest: Dictionary = QuestLog.info(id)
		if quest["t"] == "talk" and StoryMarks.of(journey, quest["to"]) == StoryMarks.NONE:
			journey.quests.active.append(QuestLog.Active.new(id, "gilda"))
			assert_eq(StoryMarks.of(journey, quest["to"]), StoryMarks.EXPECTED, id)
			talk(quest["to"], true)
			assert_eq(StoryMarks.of(journey, quest["to"]), StoryMarks.NONE, "basta aprire la conversazione, anche se dorme")
			return
	fail("nessuna missione da provare")
