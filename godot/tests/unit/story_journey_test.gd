extends StoryCase
## Tutta la storia della fetta, dal menu al frammento della Tana, come la farebbe chi gioca: si parla passando dalle finestre, si guarda
## l'obiettivo, e dopo ogni passo si salva su disco, si ricarica e si continua con la partita riletta.

var folder: String = "user://journey_test_%d_%d" % [OS.get_process_id(), get_instance_id()]
var store: SaveStore
var saves: int = 0


func before_each() -> void:
	super()
	store = SaveStore.new(folder)


func after_each() -> void:
	super()
	store.erase()
	if DirAccess.dir_exists_absolute(folder):
		DirAccess.remove_absolute(folder)


## Salva, ricarica, controlla che non si sia perso niente, e continua con quella riletta.
func _reload(where: String) -> void:
	var before: Dictionary = journey.to_data()
	var objective: String = journey.objective().text()
	var marks: Dictionary = _marks()
	assert_eq(store.save(journey), OK, where)
	var again: Journey = SaveStore.new(folder).load_journey()
	assert_true(again != null, where)
	assert_eq(again.to_data(), before, where)
	follow(again)
	log.clear()
	assert_eq(journey.objective().text(), objective, where)
	assert_eq(_marks(), marks, where + ": i segni")
	saves += 1


func _marks() -> Dictionary:
	var marks: Dictionary = {}
	for one: Array in inhabitants():
		marks[one[1]] = StoryMarks.of(journey, one[1])
	return marks


## Fa parlare un personaggio pagina per pagina. Prima se ne va a metà, ricarica, e ricomincia: le pagine lette a metà non contano.
func _hear(who: String, case_id: String) -> void:
	assert_eq(StoryMarks.of(journey, who), StoryMarks.NEWS, case_id)
	var halfway: Conversation = talk(who)
	halfway.choose(halfway.option(&"listen"))
	assert_eq(halfway.page_count, int(expected(case_id)["pagine"]), case_id)
	if halfway.page_count > 1:
		halfway.choose(halfway.option(&"next"))
	_reload(case_id + ", a metà del racconto")
	assert_eq(listen(who), int(expected(case_id)["pagine"]), case_id)
	assert_state(case_id)
	_reload(case_id)


func test_dal_giuramento_al_frammento() -> void:
	# Il menu, il prologo, la città: Orsino e Marcus non hanno ancora niente da dire.
	follow(Journey.newborn(" <Ada> ", HeroLook.standard(), 1))
	assert_true(journey.want_film(Films.PROLOGUE))
	journey.entered(Journey.HOME_ZONE)
	journey.step(75.0)
	_reload("appena arrivati")
	assert_false(journey.want_film(Films.PROLOGUE), "il prologo non torna")
	assert_true(talk("ciambellano").option(&"listen") == null and talk("marcus").option(&"listen") == null)
	assert_eq(journey.story.closed_reason("tana@1").text(), expected("S04")["messaggio"])

	# Il Re.
	var king: Conversation = talk("re")
	king.choose(king.option(&"oath"))
	assert_state("S06")
	assert_true("filmato: giuramento" in log)
	_reload("S06")
	assert_false(journey.swear(), "si giura una volta sola")

	# Orsino, poi la foresta troppo presto, poi Marcus.
	assert_true(talk("marcus").option(&"listen") == null)
	_hear("ciambellano", "S08")
	journey.entered("forest")
	assert_state("S09")
	_reload("S09")
	slay(["goblin"], "forest")
	assert_eq(journey.story.count, 0, "i passi non si anticipano")
	_hear("marcus", "S10")

	# La strada: una missione secondaria va avanti insieme alla storia.
	var marcus: Conversation = talk("marcus")
	marcus.choose(marcus.option(&"quest_accept"))
	assert_eq(marcus.quest.id, "c1")
	_reload("missione presa")
	journey.entered("forest")
	assert_state("S11")
	_reload("S11")
	slay(["lupo", "slime", "sciamano_goblin", "cavalcalupi"], "forest")
	assert_state("S12")
	slay(["goblin"], "tana@1")
	assert_state("S13")
	_reload("S13")
	for i: int in 5:
		slay(["goblin" if i < 3 else "arciere"], "forest")
		_reload("nemico %d" % (i + 1))
	assert_state("S14")
	slay(["arciere"], "forest")
	assert_state("S15")
	assert_eq(journey.story.closed_reason("tana@1").text(), expected("S16")["messaggio"])
	_reload("S15")

	# Una caduta in mezzo non toglie niente alla storia.
	var gold: int = journey.hero.gold
	assert_false(journey.fall())
	assert_eq(journey.hero.gold, floori(gold * 0.85))
	_reload("caduta")

	# Di nuovo Marcus: la Tana si apre, e il capitolo dopo aspetta il frammento.
	_hear("marcus", "S17")
	assert_eq(journey.quests.active[0].count, 1, "il lupo di prima")
	assert_true(journey.story.can_enter("tana@1"))
	assert_eq(StoryMarks.of(journey, "ciambellano"), StoryMarks.NONE)

	# La Tana: pagine del diario, il Re Goblin, il frammento.
	for zone: String in ["tana@1", "tana@2"]:
		journey.entered(zone)
		_reload(zone)
	assert_true(journey.read_page("tana1"))
	_reload("pagina")
	assert_false(journey.read_page("tana1"))
	journey.judge("tana", true)
	_reload("scelta")
	journey.finish_dungeon("tana")
	assert_eq([journey.wins["tana"], journey.runs["tana"], journey.karma], [1, 1, 1])
	_reload("Tana finita")
	assert_eq(journey.objective().text(), expected("S17")["obiettivo"], "il frammento è ancora a terra")
	assert_true(journey.take_shard("tana"))
	assert_state("S21")
	assert_true("filmato: fr_tana" in log)
	_reload("S21")
	assert_false(journey.take_shard("tana"))
	assert_eq(StoryMarks.of(journey, "lia"), StoryMarks.NEWS)

	# E tutto quello che è successo è ancora qui.
	assert_eq([journey.hero_name, journey.kills, journey.lore, journey.films_seen], ["Ada", 12, ["tana1"] as Array[String],
			["prologo", "giuramento", "a1_arrivo", "fr_tana"] as Array[String]])
	assert_almost_eq(journey.clock_minutes, 480.0 + 75.0, 0.001)
	assert_true(saves > 20, "%d salvataggi" % saves)


## La stessa partita, finita nel remake, si riapre con l'originale: il file esportato dice la stessa storia.
func test_il_frammento_arriva_anche_nel_file_dell_originale() -> void:
	reach(5)
	journey.judge("tana", false)
	journey.finish_dungeon("tana")
	journey.take_shard("tana")
	var file: HeroFile = store.import_hero(store.export_hero(journey))
	assert_true(file.error == null)
	journey = file.journey
	assert_state("S21")
	assert_eq([journey.karma, journey.runs["tana"], journey.wins["tana"]], [-1, 1, 1])


## Le tre difficoltà in cui cadere non è la fine, e Incubo dove lo è.
func test_a_incubo_la_caduta_cancella_la_partita() -> void:
	follow(Journey.newborn("Prova", HeroLook.standard(), 3))
	reach(2)
	assert_eq(store.save(journey), OK)
	if journey.fall():
		store.erase()
	assert_false(store.exists())
	assert_true(store.load_journey() == null)
