extends StoryCase
## I segni sopra le teste (docs/regole/storia.md §5): chi vince su chi, per tutti gli abitanti della fetta.


func _mark(who: String) -> StringName:
	return StoryMarks.of(journey, who)


func _ready_quest(who: String, id: String) -> void:
	assert_true(journey.accept_quest(who, id), "%s da %s" % [id, who])
	var quest: QuestLog.Active = journey.quests.of_giver(who)
	quest.count = quest.needed()


## Prima il racconto dell'Atto I, che vince su tutto; poi la missione pronta, quella da offrire, chi è atteso.
func test_l_ordine_di_precedenza() -> void:
	_ready_quest("marcus", "c1")
	assert_eq(_mark("marcus"), StoryMarks.REWARD)
	reach(1)
	assert_eq(_mark("marcus"), StoryMarks.NEWS, "la storia prima della ricompensa")
	listen("marcus")
	assert_eq(_mark("marcus"), StoryMarks.REWARD)
	journey.accept_quest("gilda", "g2")
	assert_eq(_mark("marcus"), StoryMarks.REWARD, "la ricompensa prima di chi lo cerca")
	journey.quests.abandon("marcus")
	assert_eq(_mark("marcus"), StoryMarks.NEWS, "una missione da offrire prima di chi lo cerca")


func test_chi_e_atteso_ha_i_puntini() -> void:
	journey.accept_quest("tommaso", "t1")
	assert_eq(_mark("gatto"), StoryMarks.EXPECTED)
	talk("gatto")
	assert_eq([_mark("gatto"), _mark("tommaso")], [StoryMarks.NONE, StoryMarks.REWARD])


func test_il_re() -> void:
	assert_eq(_mark("re"), StoryMarks.NEWS)
	reach(5)
	journey.take_shard("tana")
	assert_eq(_mark("re"), StoryMarks.NONE)
	for id: String in GameTables.list("dungeon", "SHARDS"):
		journey.take_shard(id)
	assert_eq(_mark("re"), StoryMarks.REWARD, "con i sei frammenti")


## Lungo la storia il segno «!» porta sempre da chi deve raccontare il passo.
func test_il_segno_porta_avanti_la_storia() -> void:
	for pair: Array in [[0, "ciambellano"], [1, "marcus"], [4, "marcus"]]:
		follow(Journey.newborn("Prova", HeroLook.standard(), 1))
		reach(pair[0])
		assert_eq([journey.story.teller(), _mark(pair[1])], [pair[1], StoryMarks.NEWS], "passo %d" % pair[0])
	journey = Journey.newborn("Prova", HeroLook.standard(), 1)
	reach(5)
	assert_eq(_mark("lia"), _offer_mark("lia"), "senza il frammento non ha ancora niente della storia")
	journey.take_shard("tana")
	assert_eq(_mark("lia"), StoryMarks.NEWS)


func _offer_mark(who: String) -> StringName:
	return StoryMarks.NONE if journey.quests.offer(who, journey.hero.level, journey.story).is_empty() else StoryMarks.NEWS


## Il segno non mente: chi ha «!» nella sua finestra ha qualcosa di nuovo, chi ha «?» ha una consegna.
func test_il_segno_e_la_finestra_dicono_la_stessa_cosa() -> void:
	var problems: Array = []
	for step: int in 6:
		follow(Journey.newborn("Prova", HeroLook.standard(), 1))
		reach(step)
		_ready_quest("tommaso", "t2")
		for one: Array in inhabitants():
			var mark: StringName = _mark(one[1])
			var talking: Conversation = talk(one[1])
			var has_news: bool = talking.option(&"listen") != null or talking.option(&"oath") != null or talking.option(&"quest_accept") != null
			var has_reward: bool = talking.option(&"quest_deliver") != null
			if (mark == StoryMarks.NEWS) != has_news or (mark == StoryMarks.REWARD) != (has_reward and not has_news):
				problems.append("passo %d, %s: «%s»" % [step, one[1], mark])
	assert_empty(problems)
