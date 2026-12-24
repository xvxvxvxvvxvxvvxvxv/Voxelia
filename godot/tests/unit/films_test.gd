extends StoryCase
## I filmati come dati (docs/regole/storia.md §3, S35–S37), la schermata di caricamento e il giro della città (§4, S38–S39).

## I filmati della fetta, con quanti frammenti si hanno quando partono.
const SLICE: Array[String] = ["prologo", "giuramento", "fr_tana"]


func _film(id: String) -> Film:
	return Films.of(id, ["tana"] as Array[String])


func _assert_measured(id: String, case_id: String) -> void:
	var wanted: Dictionary = expected(case_id)
	assert_almost_eq(_film(id).length(), wanted["durata_s"], 0.001, id)
	assert_eq(_film(id).scenes.size(), int(wanted["scene"]), id)


func test_s35_il_prologo() -> void:
	_assert_measured("prologo", "S35")
	var last: FilmScene = _film("prologo").scenes[-1]
	assert_eq(last.title.text(), "VOXELIA")
	assert_true(last.is_title_big)
	assert_true(last.actors.any(func(actor: FilmActor) -> bool: return actor.who == "hero"), "chiude l'eroe, con il suo aspetto")
	var lengths: Array = _film("prologo").scenes.map(func(scene: FilmScene) -> float: return scene.length)
	assert_eq(lengths, [9.5, 9.0, 9.0, 9.0, 9.0, 9.0, 4.4, 4.4, 6.2, 9.5, 11.5])


## Il giuramento e l'arrivo ad Aldoria sono un filmato solo; il pannello del Re arriva insieme, e aspetta la fine.
func test_s36_il_giuramento() -> void:
	_assert_measured("giuramento", "S36")
	journey.swear()
	assert_eq(log, ["filmato: giuramento", "pannello: " + str(expected("S36")["pannello_dopo"])] as Array[String])
	var film: Film = _film("giuramento")
	assert_eq([film.music, film.scenes[5].music], ["castello", "town"])
	assert_almost_eq(film.scenes[5].starts, 39.0, 0.001)


func test_s37_il_frammento() -> void:
	_assert_measured("fr_tana", "S37")
	assert_almost_eq(Films.SHARD_DELAY * 1000.0, expected("S37")["parte_dopo_ms"], 0.001)
	var film: Film = _film("fr_tana")
	assert_eq([film.title.text(), film.music], ["Frammento: Tana dei Goblin", "tana"])
	assert_eq([film.scenes[0].lair, film.scenes[0].text.key], ["tana", GameTables.table("dungeon", "DLORE")["tana"]])
	assert_eq(film.scenes[0].actors[0].who, "re_goblin")
	assert_almost_eq(film.scenes[0].actors[0].opacity(0.5), 1.0, 0.001)
	assert_almost_eq(film.scenes[0].actors[0].opacity(4.3), 0.0, 0.001, "svanisce")
	assert_eq(film.scenes[1].title.text(), "IL RICORDO DEL FRAMMENTO · 1/6")


## Il ricordo dipende dall'ordine in cui si trovano i frammenti, non da quale sia.
func test_i_ricordi_seguono_l_ordine() -> void:
	var found: Array[String] = ["cripta", "abisso", "tana"]
	for i: int in found.size():
		var memory: FilmScene = Films.of("fr_" + found[i], found).scenes[1]
		assert_eq(memory.text.key, GameTables.list("filmati", "FRMEM")[i]["tx"])
	assert_true(Films.of("fr_luna", found) == null)
	assert_true(Films.of("inventato") == null)


func test_tutti_i_filmati_si_leggono() -> void:
	var problems: Array = []
	for id: String in GameTables.table("filmati", "FILMS"):
		var film: Film = Films.of(id)
		if film.scenes.is_empty() or film.length() <= 0.0:
			problems.append(id)
		for scene: FilmScene in film.scenes:
			if scene.length <= 0.0 or scene.zoom_from <= 0.0 or scene.zoom_to <= 0.0 or (scene.zone + scene.backdrop + scene.lair).is_empty():
				problems.append("%s, scena a %s s" % [id, scene.starts])
	assert_empty(problems)


## Quello che serve a chi li mostra: i testi nelle due lingue, le zone che esistono, comparse con un nome.
func test_i_filmati_della_fetta_sono_completi() -> void:
	var problems: Array = []
	for id: String in SLICE:
		for scene: FilmScene in _film(id).scenes:
			var where: String = "%s a %s s" % [id, scene.starts]
			if not scene.zone.is_empty() and not FileAccess.file_exists("res://data/world/zones/%s.json" % scene.zone):
				problems.append("%s: la zona %s non c'è" % [where, scene.zone])
			for phrase: Phrase in [scene.text, scene.title, scene.subtitle, scene.speaker]:
				if phrase == null:
					continue
				TranslationServer.set_locale("it")
				var italian: String = phrase.text()
				TranslationServer.set_locale("en")
				if italian.contains("{") or (italian == phrase.text() and italian.split(" ").size() > 3):
					problems.append("%s: «%s»" % [where, italian])
			for actor: FilmActor in scene.actors:
				if actor.who.is_empty() == actor.prop.is_empty():
					problems.append("%s: %s non si sa che cos'è" % [where, actor.id])
				if actor.path.is_empty():
					problems.append("%s: %s non sta da nessuna parte" % [where, actor.id])
	assert_empty(problems)


func test_la_scena_giusta_al_momento_giusto() -> void:
	var film: Film = _film("prologo")
	assert_eq([film.scene_at(0.0), film.scene_at(9.4), film.scene_at(9.6), film.scene_at(90.4), film.scene_at(90.6)], [0, 0, 1, 10, -1])
	assert_almost_eq(film.bar(0.0), 0.0, 0.001)
	assert_almost_eq(film.bar(1.2), 0.085, 0.001)
	assert_almost_eq(film.bar(60.0), 0.085, 0.001)


func test_il_testo_corre_e_la_telecamera_e_morbida() -> void:
	var scene: FilmScene = _film("giuramento").scenes[0]
	assert_eq([scene.letters(0.0), scene.letters(0.6), scene.letters(1.6), scene.letters(99.0)], [0, 0, 40, scene.text.text().length()])
	assert_eq([scene.camera(0.0), scene.camera(4.0), scene.camera(8.0)], [Vector3(7.5, 10.0, 1.15), Vector3(7.5, 7.75, 1.3), Vector3(7.5, 5.5, 1.45)])
	assert_almost_eq(scene.darkness(0.0), 1.0, 0.001)
	assert_almost_eq(scene.darkness(4.0), 0.0, 0.001)
	assert_almost_eq(scene.darkness(7.7), 0.5, 0.001)
	assert_almost_eq(scene.title_opacity(5.0), 0.0, 0.001)


## Le comparse camminano: partono e arrivano dove dice la tabella, alla loro velocità, senza scatti.
func test_le_comparse_camminano() -> void:
	for id: String in SLICE:
		for scene: FilmScene in _film(id).scenes:
			for actor: FilmActor in scene.actors:
				assert_eq(actor.at(0.0) if actor.starts >= 0.0 else actor.path[0], actor.path[0], actor.id)
				assert_true(actor.at(1000.0).is_equal_approx(actor.path[-1]), actor.id)
				var fastest: float = 0.0
				for i: int in 200:
					fastest = maxf(fastest, actor.at(i * 0.05).distance_to(actor.at((i + 1) * 0.05)) / 0.05)
				assert_true(fastest <= actor.speed + 0.01, "%s corre a %.2f invece di %.2f" % [actor.id, fastest, actor.speed])


func test_un_filmato_si_vede_una_volta_per_partita() -> void:
	journey.swear()
	journey.want_film("giuramento")
	assert_eq(log.count("filmato: giuramento"), 1)
	follow(Journey.newborn("Altra", HeroLook.standard(), 1))
	journey.swear()
	assert_eq(log.count("filmato: giuramento"), 2)


# ---------------------------------------------------------------- la schermata di caricamento
func test_s38_i_tempi_del_caricamento() -> void:
	var wanted: Dictionary = expected("S38")
	var pace := LoadingPace.new()
	var tick: float = rows("S38")[0]["ingresso"]["passo_s"]
	pace.step(tick)
	pace.set_ready()
	while pace.leaving_at < 0.0 and pace.time < 20.0:
		pace.step(tick)
	assert_almost_eq(pace.leaving_at, wanted["comincia_a_sfumare_s"], 0.0001)
	assert_almost_eq(LoadingPace.FADE, wanted["sfumatura_s"], 0.0001)
	assert_false(pace.is_over())
	pace.step(wanted["sfumatura_s"])
	assert_true(pace.is_over())
	assert_almost_eq(pace.opacity(), 0.0, 0.0001)


func test_un_tasto_entra_prima_ma_non_subito() -> void:
	var pace := LoadingPace.new()
	pace.step(0.4)
	assert_false(pace.skip(), "sta ancora caricando")
	assert_true(pace.bar(1.0) <= 0.97, "non dice mai finito prima di esserlo")
	pace.set_ready()
	assert_false(pace.skip(), "è presto")
	pace.step(0.2)
	assert_true(pace.skip())
	assert_almost_eq(pace.bar(1.0), 1.0, 0.0001)
	assert_false(pace.skip(), "sta già andando")


func test_un_caricamento_lento_aspetta() -> void:
	var pace := LoadingPace.new()
	for i: int in 100:
		pace.step(0.1)
	assert_true(pace.leaving_at < 0.0)
	assert_almost_eq(pace.bar(0.5), 0.5, 0.0001)
	pace.set_ready()
	pace.step(2.5)
	assert_true(pace.leaving_at > 0.0)


func test_i_consigli_girano() -> void:
	var pace := LoadingPace.new()
	var first: String = pace.tip(0).text()
	pace.step(3.5)
	assert_true(pace.tip(0).text() != first)
	assert_eq(pace.tip(0).text(), LoadingPace.new().tip(1).text())


# ---------------------------------------------------------------- il giro della città
func test_s39_il_giro_della_citta() -> void:
	var starts: Array[float] = [0.0]
	var tour := CityTour.new(Journey.HOME)
	var tick: float = rows("S39")[0]["ingresso"]["passo_s"]
	var now: Array[float] = [0.0]
	tour.stage_changed.connect(func(_index: int) -> void: starts.append(now[0]))
	var ended: Array[float] = []
	tour.finished.connect(func() -> void: ended.append(now[0]))
	while not tour.is_over() and now[0] < 100.0:
		now[0] += tick
		tour.step(tick)
	var wanted: Array = expected("S39")["inizio_delle_tappe_s"]
	assert_eq(starts.size(), wanted.size())
	for i: int in wanted.size():
		# La misura è fatta a passi di un ventesimo di secondo: più preciso di un passo non si può essere.
		assert_almost_eq(starts[i], wanted[i], tick + 0.0001, "tappa %d" % (i + 1))
	assert_eq(ended.size(), 1)
	assert_almost_eq(ended[0], expected("S39")["fine_s"], tick + 0.0001)


func test_il_giro_si_puo_saltare_e_mandare_avanti() -> void:
	var tour := CityTour.new(Journey.HOME, 1.0)
	var ended: Array[int] = [0]
	tour.finished.connect(func() -> void: ended[0] += 1)
	assert_eq(tour.camera(), Vector3(35.5, 43.5, 1.0), "si parte da dove si è")
	tour.step(1.6)
	var there: Vector3 = tour.camera()
	assert_almost_eq(there.z, GameTables.list("varie", "TOURS")[0]["z"], 0.0001)
	tour.next()
	assert_eq([tour.index, tour.camera()], [1, there])
	for i: int in CityTour.count():
		assert_false(tour.title().text().is_empty() or tour.text().text().is_empty())
		tour.next()
	assert_true(tour.is_over())
	tour.next()
	tour.skip()
	assert_eq(ended[0], 1, "finisce una volta sola")
	var other := CityTour.new(Journey.HOME)
	other.skip()
	assert_true(other.is_over())
