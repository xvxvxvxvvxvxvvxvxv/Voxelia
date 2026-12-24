extends StoryCase
## Le conversazioni: tutti gli abitanti della fetta, in ogni momento della storia, e ogni cosa che si può fare parlando
## (docs/regole/storia.md §8, casi S05, S07).

## I mestieri degli abitanti della fetta: chi, che cosa chiede fuori, quanto costa prima dei prezzi del giorno.
const TRADES: Array[Array] = [["ugo", &"shop", 0], ["borin", &"smith", 0], ["mira", &"alchemist", 0], ["lia", &"heal", 0], ["gilda", &"inn", 10],
	["lino", &"song", 0], ["saggio", &"journal", 0], ["portiere", &"motel", 250], ["cacciatore", &"sell", 0]]
const DEALS: Array[StringName] = [&"shop", &"smith", &"alchemist", &"heal", &"inn", &"song", &"journal", &"motel", &"sell", &"learn"]
## I momenti della fetta: prima del Re, ogni passo dell'Atto I, con il frammento.
const MOMENTS: int = 8

var wanted: Array[TalkOption] = []
var farewells: Array[Phrase] = []


func _at_moment(moment: int) -> void:
	follow(Journey.newborn("Prova", HeroLook.standard(), 1))
	if moment > 0:
		reach(mini(moment - 1, 5))
	if moment == MOMENTS - 1:
		journey.take_shard("tana")


func _follow_talk(talking: Conversation) -> Conversation:
	talking.service_wanted.connect(func(option: TalkOption) -> void: wanted.append(option))
	talking.closed.connect(func(farewell: Phrase) -> void: farewells.append(farewell))
	return talking


## Tutte le scritte di una finestra, com'è adesso.
static func _phrases(talking: Conversation) -> Array[Phrase]:
	var found: Array[Phrase] = [talking.name, talking.line, talking.trade, talking.heading, talking.notice]
	if talking.quest != null:
		found.append_array([talking.quest.title, talking.quest.text, talking.quest.progress])
	for option: TalkOption in talking.options:
		found.append_array([option.label, option.note])
	return found.filter(func(phrase: Phrase) -> bool: return phrase != null)


static func _sheet(who: String) -> Dictionary:
	return GameTables.table("personaggi", "NPCS").get(who, {})


static func _kinds(talking: Conversation) -> Array:
	return talking.options.map(func(option: TalkOption) -> StringName: return option.kind)


# ---------------------------------------------------------------- tutti, sempre
func test_gli_abitanti_ci_sono_tutti() -> void:
	var people: Array[Array] = inhabitants()
	assert_true(people.size() > 60, "%d" % people.size())
	var unknown: Array = []
	for one: Array in people:
		if not GameTables.table("personaggi", "NPCS").has(one[1]) and not (one[1] as String).trim_prefix("v").is_valid_int():
			unknown.append(one)
	assert_empty(unknown)


## Ogni abitante, svegli e addormentati, in ogni momento e nelle due lingue: qualcosa da dire, nessun buco nelle frasi, un modo per
## andarsene, e nessuna scritta senza traduzione.
func test_tutti_hanno_qualcosa_da_dire_nelle_due_lingue() -> void:
	var problems: Dictionary[String, bool] = {}
	for moment: int in MOMENTS:
		_at_moment(moment)
		for one: Array in inhabitants():
			for asleep: bool in [false, true]:
				var talking := Conversation.new(journey, one[1], asleep, dice, one[2])
				if _kinds(talking)[-1] != &"goodbye":
					problems["%s: non si può salutare" % one[1]] = true
				for phrase: Phrase in _phrases(talking):
					_check(phrase, one[1], problems)
	assert_empty(problems.keys())


## Ogni battuta di ognuno, non solo la prima.
func test_ogni_battuta_puo_uscire() -> void:
	var problems: Dictionary[String, bool] = {}
	for one: Array in inhabitants():
		var lines: Array = _sheet(one[1]).get("ln", [])
		# Chi parla della città che cambia ha una voce per la prima fase.
		var phases: Dictionary = GameTables.table("storia", "ALLN").get(one[1], {})
		lines = phases.get("0", lines)
		var heard_lines: Dictionary[String, bool] = {}
		for i: int in lines.size():
			dice.always = (i + 0.5) / lines.size()
			var talking := Conversation.new(journey, one[1], false, dice, one[2])
			heard_lines[talking.line.key] = true
			_check(talking.line, one[1], problems)
		if one[1] not in ["re", "saggio", "gatto"] and heard_lines.size() != lines.size() and not lines.is_empty():
			problems["%s: escono %d battute su %d" % [one[1], heard_lines.size(), lines.size()]] = true
	assert_empty(problems.keys())


func _check(phrase: Phrase, who: String, problems: Dictionary[String, bool]) -> void:
	TranslationServer.set_locale("it")
	var italian: String = phrase.text()
	TranslationServer.set_locale("en")
	var english: String = phrase.text()
	TranslationServer.set_locale("it")
	for text: String in [italian, english]:
		if text.strip_edges().is_empty() or text.contains("{") or RegEx.create_from_string("^[a-z]+\\.[a-z_]+$").search(text) != null:
			problems["%s: «%s»" % [who, text]] = true
	# Un nome proprio può essere uguale; una frase con un punto in mezzo alle parole no.
	if italian == english and italian.split(" ").size() > 3:
		problems["%s, senza inglese: «%s»" % [who, italian]] = true


## Le parole dette non portano le virgolette: le mette la finestra.
func test_le_virgolette_le_mette_la_finestra() -> void:
	reach(0)
	var talking: Conversation = talk("ciambellano")
	talking.choose(talking.option(&"listen"))
	while talking.page_count > 0:
		var said: String = talking.line.unquoted()
		assert_false(said.is_empty())
		assert_false(said.begins_with("«") and not said.contains("»"), said)
		talking.choose(talking.option(&"next"))


# ---------------------------------------------------------------- la storia
func test_s05_orsino_prima_del_giuramento() -> void:
	assert_eq(talk("ciambellano").option(&"listen") != null, expected("S05")["riquadro_atto1"])


func test_s07_marcus_prima_di_orsino() -> void:
	reach(0)
	assert_eq(talk("marcus").option(&"listen") != null, expected("S07")["riquadro_atto1"])


func test_il_giuramento_davanti_al_re() -> void:
	var talking: Conversation = talk("re")
	assert_eq(talking.line.text(), "Avvicinati, eroe. Il regno ha bisogno di te.")
	assert_eq(talking.trade.text(), "Re di Aldoria")
	talking.choose(talking.option(&"oath"))
	assert_eq(journey.story.stage, StoryProgress.Stage.SHARDS)
	assert_true(talking.option(&"oath") == null)
	assert_true(talking.line.text().begins_with("Hai recuperato 0 frammenti su 6. Ti mancano: Tana dei Goblin, "), talking.line.text())
	reach(5)
	journey.take_shard("tana")
	assert_true(talk("re").line.text().begins_with("Hai recuperato 1 frammenti su 6. Ti mancano: "))
	assert_false(talk("re").line.text().contains("Tana dei Goblin"))


func test_le_pagine_e_solo_l_ultima_fa_andare_avanti() -> void:
	reach(0)
	var talking: Conversation = talk("ciambellano")
	assert_true(talking.option(&"listen").note.text().begins_with("Atto I · "))
	talking.choose(talking.option(&"listen"))
	assert_eq([talking.page, talking.page_count, _kinds(talking)], [0, 3, [&"next"]])
	assert_eq(talking.option(&"next").label.text(), "Continua")
	talking.choose(talking.option(&"next"))
	assert_eq(journey.story.step, 0)
	# Chi se ne va a metà rilegge dall'inizio.
	talking = talk("ciambellano")
	assert_true(talking.option(&"listen") != null)
	talking.choose(talking.option(&"listen"))
	talking.choose(talking.option(&"next"))
	talking.choose(talking.option(&"next"))
	assert_eq(talking.option(&"next").label.text(), "Fine")
	assert_eq(journey.story.step, 0)
	talking.choose(talking.option(&"next"))
	assert_eq([journey.story.step, talking.page_count], [1, 0])
	assert_true(talking.option(&"listen") == null)
	assert_true(talking.option(&"goodbye") != null)


func test_chi_dorme_non_racconta() -> void:
	reach(0)
	journey.accept_quest("gilda", "g2")
	var talking: Conversation = talk("ciambellano", true)
	assert_eq(talking.line.text(), "Zzz... dorme profondamente. Meglio tornare di giorno.")
	assert_eq(_kinds(talking), [&"goodbye"])
	assert_true(talk("borin", true).quest == null)
	talk("marcus", true)
	assert_true(journey.quests.of_giver("gilda").is_ready(), "per una missione basta avergli aperto la finestra")


func test_il_saggio() -> void:
	assert_true(talk("saggio").line.text().begins_with("Il Re ti attende al castello."))
	reach(0)
	assert_true(talk("saggio").line.text().begins_with("Il prossimo frammento? Cerca Tana dei Goblin, "))
	reach(5)
	journey.take_shard("tana")
	assert_false(talk("saggio").line.text().contains("Tana dei Goblin"))


# ---------------------------------------------------------------- le domande
func test_le_domande_del_re_e_del_moreau() -> void:
	for pair: Array in [["re", GameTables.table("dialoghi", "QA")["re"]], ["moreau", GameTables.list("dialoghi", "MQ")],
			["carlo", GameTables.table("dialoghi", "QA")["carlo"]]]:
		var talking: Conversation = talk(pair[0])
		var asked: Array = _kinds(talking).filter(func(kind: StringName) -> bool: return kind == &"question")
		assert_eq(asked.size(), (pair[1] as Array).size(), pair[0])
		for i: int in asked.size():
			var question: TalkOption = _question(talking, i)
			assert_eq(question.label.key, pair[1][i][0])
			talking.choose(question)
			assert_eq(talking.line.key, pair[1][i][1])
			assert_eq(talking.heading.text(), "Hai chiesto: «%s»" % pair[1][i][0])
			assert_true(_question(talking, i).is_open)
			assert_eq(_kinds(talking).count(&"question"), asked.size(), "restano tutte")


static func _question(talking: Conversation, index: int) -> TalkOption:
	for option: TalkOption in talking.options:
		if option.index == index:
			return option
	return null


## Le leggende: «malakar» dal giuramento, «culto» dopo il primo capitolo, e si segna averle chieste.
func test_le_leggende() -> void:
	for who: String in ["re", "moreau"]:
		_at_moment(0)
		assert_true(talk(who).option(&"question", "malakar") == null, who)
		_at_moment(1)
		assert_true(talk(who).option(&"question", "malakar") != null, who)
		assert_true(talk(who).option(&"question", "culto") == null, who)
		_at_moment(6)
		var talking: Conversation = talk(who)
		for id: String in ["malakar", "culto"]:
			talking.choose(talking.option(&"question", id))
			assert_eq(talking.heading.text().begins_with("Hai chiesto: «"), true)
			assert_true(id in journey.story.legends, id)
		assert_true(talking.option(&"question", "fondatori") == null, "è del capitolo dopo")


func test_ascoltare_la_storia_chiude_la_domanda() -> void:
	_at_moment(1)
	var talking: Conversation = talk("ciambellano")
	talking.choose(talking.option(&"listen"))
	for i: int in 3:
		talking.choose(talking.option(&"next"))
	assert_true(talking.heading == null)
	assert_false(talking.line.text().is_empty())


# ---------------------------------------------------------------- le missioni
func test_una_missione_dall_offerta_alla_consegna() -> void:
	var talking: Conversation = talk("marcus")
	assert_eq([talking.quest.id, talking.quest.state, talking.quest.reward], ["c1", &"offered", Vector2i(57, 38)])
	talking.choose(talking.option(&"quest_accept"))
	assert_eq([talking.quest.id, talking.quest.state, talking.quest.progress.text()], ["c1", &"active", "0/8"])
	assert_true(talking.option(&"quest_accept") == null)
	for i: int in 8:
		slay(["lupo"], "forest")
	talking = talk("marcus")
	assert_eq(talking.quest.state, &"ready")
	talking.choose(talking.option(&"quest_deliver"))
	assert_eq(journey.hero.gold, 30 + 57)
	assert_eq([talking.quest.id, talking.quest.state], ["c2", &"offered"])


## Le missioni della fetta che si fanno solo parlando: chi le dà, e con chi si parla.
func test_le_missioni_di_parole() -> void:
	for row: Array in [["tommaso", "t1", "gatto"], ["gilda", "g2", "marcus"], ["gilda", "g3", "borin"], ["rosa", "r1", "lia"], ["rosa", "r2", "nino"]]:
		_at_moment(0)
		assert_eq(QuestLog.info(row[1])["to"], row[2], row[1])
		assert_true(journey.accept_quest(row[0], row[1]))
		assert_eq(StoryMarks.of(journey, row[2]) in [StoryMarks.EXPECTED, StoryMarks.NEWS], true, row[1])
		talk(row[2])
		var talking: Conversation = talk(row[0])
		assert_eq(talking.quest.state, &"ready", row[1])
		talking.choose(talking.option(&"quest_deliver"))
		assert_eq(journey.quests.done.get(row[1]), 1, row[1])


## Ogni missione offerta da un abitante della fetta si può accettare, e la finestra la mostra.
func test_ogni_offerta_si_accetta() -> void:
	for one: Array in inhabitants():
		_at_moment(6)
		journey.hero.level = 4
		var talking: Conversation = talk(one[1])
		var accept: TalkOption = talking.option(&"quest_accept")
		if accept != null:
			talking.choose(accept)
			assert_eq([talking.quest.id, talking.quest.state], [accept.id, &"active"], one[1])


# ---------------------------------------------------------------- i mestieri
func test_i_mestieri_si_chiedono_fuori() -> void:
	for row: Array in TRADES:
		wanted.clear()
		var talking: Conversation = _follow_talk(talk(row[0]))
		var deals: Array = _kinds(talking).filter(func(kind: StringName) -> bool: return kind in DEALS)
		assert_eq(deals, [row[1]], row[0])
		var option: TalkOption = talking.option(row[1])
		assert_eq(option.cost, row[2], row[0])
		talking.choose(option)
		assert_eq(wanted, [option] as Array[TalkOption], row[0])


## Chi ha un mestiere nelle tabelle ha la sua opzione, e chi non ce l'ha no.
func test_nessun_mestiere_dimenticato() -> void:
	var problems: Array = []
	for one: Array in inhabitants():
		var role: String = _sheet(one[1]).get("role", "")
		var has_deal: bool = _kinds(talk(one[1])).any(func(kind: StringName) -> bool: return kind in DEALS)
		# Il Re e il gatto non vendono niente; il Serraglio arriva con le creature da compagnia.
		if has_deal != (role not in ["", "king", "cat", "serr55"]):
			problems.append("%s (%s)" % [one[1], role])
	assert_empty(problems)


## Borin fa due mestieri, e sono due scelte.
func test_borin_vende_e_potenzia() -> void:
	assert_eq(_kinds(talk("borin")).filter(func(kind: StringName) -> bool: return kind in Conversation.SERVICES), [&"smith", &"upgrade"])


func test_la_risposta_a_un_mestiere() -> void:
	var talking: Conversation = talk("lia")
	talking.service_wanted.connect(func(_option: TalkOption) -> void: talking.answer(Phrase.new("Fatto")))
	talking.choose(talking.option(&"heal"))
	assert_eq(talking.line.text(), "Fatto")


func test_la_stanza_del_motel() -> void:
	journey.room = 4
	var talking: Conversation = talk("portiere")
	assert_true(talking.option(&"motel") == null)
	assert_eq(talking.notice.text(), "La tua stanza è la numero 4, al primo piano. Il baule custodisce 0/40 oggetti.")


func test_un_mestiere_cambia_la_finestra() -> void:
	var talking: Conversation = _follow_talk(talk("portiere"))
	talking.choose(talking.option(&"motel"))
	journey.room = 2
	talking.refresh()
	assert_true(talking.option(&"motel") == null and talking.notice != null)


func test_il_maestro_dino() -> void:
	var talking: Conversation = _follow_talk(talk("dino"))
	var lessons: Array[TalkOption] = talking.options.filter(func(option: TalkOption) -> bool: return option.kind == &"learn")
	var skills: Array = GameTables.list("combattimento", "SKL")
	assert_eq(lessons.size(), skills.size())
	assert_true(talking.notice != null)
	for i: int in lessons.size():
		assert_eq([lessons[i].id, lessons[i].cost, lessons[i].is_enabled], [skills[i]["id"], int(skills[i]["c"]), skills[i]["lv"] <= 1], skills[i]["id"])
	journey.hero.level = 50
	journey.skills.append(skills[0]["id"])
	talking.refresh()
	assert_false(talking.option(&"learn", skills[0]["id"]).is_enabled)
	assert_eq(talking.option(&"learn", skills[0]["id"]).note.text(), "Già imparata")
	assert_true(talking.option(&"learn", skills[1]["id"]).is_enabled)
	# Un pulsante spento non fa niente.
	talking.choose(talking.option(&"learn", skills[0]["id"]))
	assert_empty(wanted)


func test_nonno_remo_racconta() -> void:
	var talking: Conversation = talk("remo")
	talking.choose(talking.option(&"tale"))
	assert_eq(log, ["pannello: " + str(GameTables.list("storia", "ALST")[0]["ti"])] as Array[String])


func test_lino_canta() -> void:
	var talking: Conversation = _follow_talk(talk("lino"))
	talking.choose(talking.option(&"song"))
	assert_eq(log, ["messaggio: Lino intona la Ballata dell'Eroe di Aldoria..."] as Array[String])
	assert_eq(wanted.size(), 1, "la musica la fa chi sta fuori")


# ---------------------------------------------------------------- Manuel
func test_manuel_risponde_a_tutto() -> void:
	var talking: Conversation = talk("manuel")
	var asked: Array = GameTables.list("dialoghi", "MANQ")
	for i: int in asked.size() - 1:
		journey.playtime += 100.0
		talking.choose(_question(talking, i))
		assert_true(talking.line.key in asked[i][1], str(asked[i][0]))
		assert_true(talking.heading == null, "la sua finestra non ripete la domanda")


func test_manuel_perde_la_pazienza_e_poi_si_calma() -> void:
	var talking: Conversation = talk("manuel")
	for i: int in Grump.PATIENCE:
		talking.choose(_question(talking, 0))
		assert_false(talking.line.key in Grump.OUTBURSTS, "domanda %d" % (i + 1))
	talking.choose(_question(talking, 0))
	assert_true(talking.line.key in Grump.OUTBURSTS)
	journey.playtime += Grump.CALM_AFTER + 1.0
	talking.choose(_question(talking, 0))
	assert_false(talking.line.key in Grump.OUTBURSTS)


func test_manuel_beve_e_si_lascia_sfuggire_qualcosa() -> void:
	var talking: Conversation = talk("manuel")
	assert_eq(talking.option(&"drink").cost, 5)
	for i: int in 4:
		talking.choose(talking.option(&"drink"))
		assert_true(talking.line.key in Grump.THANKS)
	talking.choose(talking.option(&"drink"))
	assert_eq(talking.line.key, Grump.TIP)
	assert_eq(journey.hero.gold, 5)
	talking.choose(talking.option(&"drink"))
	assert_true(talking.line.key in Grump.THANKS, "lo dice una volta sola")
	talking.choose(talking.option(&"drink"))
	assert_eq([talking.line.key, journey.hero.gold], [Grump.NO_MONEY, 0])


func test_il_saluto() -> void:
	_follow_talk(talk("manuel")).choose(talk("manuel").option(&"goodbye"))
	assert_true(farewells[0].key in Grump.FAREWELLS)
	_follow_talk(talk("gilda")).choose(talk("gilda").option(&"goodbye"))
	assert_true(farewells[1] == null)
