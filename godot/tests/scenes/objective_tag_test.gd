extends StoryCase
## Il cartellino dell'obiettivo e l'ora.

var tag: ObjectiveTag
var root: Control


func before_each() -> void:
	super()
	root = Control.new()
	root.theme = WorkshopTheme.make()
	add_child(root)
	tag = ObjectiveTag.new()
	root.add_child(tag)


func _pass(seconds: float) -> void:
	for i: int in ceili(seconds / 0.05):
		tag._process(0.05)


func test_senza_obiettivo_non_c_e() -> void:
	assert_eq(tag.shown_goal(), PackedStringArray())
	tag.show_goal(journey.objective())
	assert_eq(tag.shown_goal(), PackedStringArray(["", "Parla con il Re Aldric nel castello (nord-ovest)"]), "il primo si vede subito")
	tag.show_goal(null)
	assert_eq(tag.shown_goal(), PackedStringArray())


func test_quando_cambia_cade_il_timbro_poi_si_legge_quello_nuovo() -> void:
	tag.show_goal(journey.objective())
	journey.swear()
	tag.show_goal(journey.objective())
	assert_true(tag.is_stamping())
	assert_eq(tag.shown_goal()[1], "Parla con il Re Aldric nel castello (nord-ovest)", "il timbro cade su quello vecchio")
	_pass(1.3)
	assert_false(tag.is_stamping())
	assert_eq(tag.shown_goal(), PackedStringArray(["Atto I", "Il Ciambellano Orsino vuole parlarti, nella sala del trono"]))


func test_un_conto_che_avanza_non_si_timbra() -> void:
	reach(3)
	tag.show_goal(journey.objective())
	slay(["goblin"], "forest")
	tag.show_goal(journey.objective())
	assert_false(tag.is_stamping())
	assert_true(tag.shown_goal()[1].ends_with("(1/6)"), tag.shown_goal()[1])


func test_cambiando_lingua_si_riscrive() -> void:
	reach(1)
	tag.show_goal(journey.objective())
	tag.show_time(journey.clock)
	TranslationServer.set_locale("en")
	await wait_frames(2)
	assert_eq(tag.shown_goal()[0], "Act I")
	assert_eq(tag.shown_time(), "08:00 Day 1")


## Ogni obiettivo della storia, nelle due lingue e con le scritte al massimo, sta dentro il suo foglio e lontano dal vassoio.
func test_ogni_obiettivo_sta_nel_foglio() -> void:
	var problems: Array = []
	for scale: float in [1.0, PlayerSettings.MAX_TEXT_SCALE]:
		root.theme = ThemeScaler.scaled(WorkshopTheme.make(), scale)
		for language: String in ["it", "en"]:
			TranslationServer.set_locale(language)
			for chapter: Dictionary in GameTables.list("atto1", "A1C"):
				for step: Dictionary in chapter["passi"]:
					tag.show_goal(null)
					tag.show_goal(Phrase.new("story.act_one", [Phrase.new(step["ob"])]))
					tag.show_time(journey.clock)
					await wait_frames(2)
					var body: Label = tag._body
					var needed: float = body.position.y + body.size.y + tag._lines.position.y
					if body.get_line_count() * body.get_line_height() - 3 * body.get_line_count() > body.size.y + 8.0 or needed > tag._tag.size.y:
						problems.append("%s: %s" % [language, body.text])
					if tag.area().end.y > 400.0 or tag.area().end.x > 930.0:
						problems.append("troppo grande %s: %s" % [tag.area(), body.text])
	assert_empty(problems)


func test_l_ora_si_riscrive_solo_quando_cambia() -> void:
	assert_eq(tag.shown_time(), "")
	journey.clock_minutes = 1440.0 * 2 + 21 * 60 + 5
	tag.show_time(journey.clock)
	assert_eq(tag.shown_time(), "21:05 Giorno 3")
