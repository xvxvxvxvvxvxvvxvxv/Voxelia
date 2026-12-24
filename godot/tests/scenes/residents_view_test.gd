extends TestCase
## Gli abitanti, da vedere: un corpo per chi c'è, il segno sopra la testa, il gesto giusto, e nessuno che resta quando rientra.

var journey: Journey
var people: Population
var view: ResidentsView


func _town(hour: float) -> void:
	journey = Journey.new()
	journey.clock.minutes = hour * 60.0
	people = Population.new(ZoneData.from_file("town"), journey.clock, SeededRandom.new(3))
	view = ResidentsView.new(people, journey)
	add_child(view)


func _run(seconds: float, hero_at: Vector2) -> void:
	for i: int in roundi(seconds * 20.0):
		journey.clock.step(0.05)
		people.step(0.05, hero_at)
		view.show_all(0.05, hero_at)


func test_ognuno_ha_un_corpo_al_suo_posto() -> void:
	_town(10.0)
	_run(1.0, Vector2(35.5, 43.5))
	assert_eq(view.bodies().size(), 33)
	for who: Resident in people.present:
		var body: VoxelFigure = view.body_of(who)
		var off: float = Vector2(body.position.x, body.position.z).distance_to(who.at * VoxelModel.TILE)
		assert_true(off < 0.15, "%s è a %.2f m" % [who.id, off])


func test_la_sera_chi_rientra_sparisce_e_arriva_la_ronda() -> void:
	_town(19.5)
	_run(2.0, Vector2(35.5, 43.5))
	assert_true(view.body_of(people.find(&"remo")) != null, "Remo è ancora fuori")
	_run(75.0, Vector2(35.5, 43.5))
	assert_eq(view.bodies().size(), people.present.size())
	assert_true(people.find(&"remo") == null, "Remo è a casa")
	var guard: Resident = people.find(&"ronda")
	assert_true(guard != null, "la ronda è uscita")
	assert_true(view.has_torch(guard), "con la torcia accesa")


func test_il_segno_dice_chi_ti_cerca() -> void:
	journey = Journey.new()
	people = Population.new(ZoneData.from_file("in_castle"), journey.clock, SeededRandom.new(3))
	view = ResidentsView.new(people, journey)
	add_child(view)
	_run(0.5, Vector2(5.0, 5.0))
	var king: Resident = people.find(&"re")
	assert_eq(view.mark_of(king), StoryMarks.NEWS)
	journey.swear()
	_run(1.5, Vector2(5.0, 5.0))
	assert_eq(view.mark_of(king), StoryMarks.of(journey, "re"))


func test_mentre_si_parla_il_segno_non_copre_il_viso() -> void:
	journey = Journey.new()
	people = Population.new(ZoneData.from_file("in_castle"), journey.clock, SeededRandom.new(3))
	view = ResidentsView.new(people, journey)
	add_child(view)
	_run(0.5, Vector2(5.0, 5.0))
	var king: Resident = people.find(&"re")
	assert_true(view.is_mark_shown(king))
	people.talk_to(king)
	_run(0.1, Vector2(5.0, 5.0))
	assert_false(view.is_mark_shown(king))
	people.let_go(king)
	_run(0.1, Vector2(5.0, 5.0))
	assert_true(view.is_mark_shown(king))


func test_la_torcia_non_fa_un_faro_nell_acqua() -> void:
	_town(23.0)
	_run(1.0, Vector2(35.5, 43.5))
	var guard: Resident = people.find(&"ronda")
	var torch := view.body_of(guard).find_children("*", "OmniLight3D", true, false)[0] as OmniLight3D
	assert_true(torch.light_specular <= 0.1, str(torch.light_specular))


func test_chi_dorme_ha_gli_occhi_chiusi_e_li_riapre() -> void:
	_town(10.0)
	_run(0.2, Vector2(35.5, 43.5))
	var who: Resident = people.present.filter(func(one: Resident) -> bool: return not one.is_animal and _head(one) != null and ClosedEyes.of(_head(one)) != _head(one))[0]
	var open_head: Mesh = _head(who)
	who.is_asleep = true
	view.show_all(0.05, Vector2(35.5, 43.5))
	assert_true(_head(who) == ClosedEyes.of(open_head as ArrayMesh), "dorme a occhi aperti")
	who.is_asleep = false
	view.show_all(0.05, Vector2(35.5, 43.5))
	assert_true(_head(who) == open_head, "non li riapre")


func _head(who: Resident) -> ArrayMesh:
	var part := view.body_of(who).part(FigurePose.Part.HEAD) as MeshInstance3D
	return part.mesh as ArrayMesh if part != null else null


func test_ognuno_fa_il_suo_mestiere_e_smette_per_parlare() -> void:
	journey = Journey.new()
	people = Population.new(ZoneData.from_file("in_smith"), journey.clock, SeededRandom.new(3))
	view = ResidentsView.new(people, journey)
	add_child(view)
	_run(0.5, Vector2(1.5, 1.5))
	var smith: Resident = people.find(&"borin")
	assert_eq(view.body_of(smith).motion(), &"hammer")
	people.talk_to(smith)
	_run(0.5, Vector2(1.5, 1.5))
	assert_eq(view.body_of(smith).motion(), &"talk")
	people.let_go(smith)
	_run(1.5, Vector2(1.5, 1.5))
	assert_eq(view.body_of(smith).motion(), &"hammer")


func test_ogni_abitudine_dei_dati_e_un_gesto_o_uno_star_fermi() -> void:
	var known: Array[StringName] = [&"idle", &""]
	for id: String in GameTables.table("personaggi", "NPS"):
		var habit := StringName((GameTables.table("personaggi", "NPS")[id] as String).get_slice("|", Resident.HABIT_FIELD))
		assert_true(habit in known or FigureHabits.named(habit) != null, "«%s» di %s" % [habit, id])
	for habit: StringName in FigureHabits.names():
		assert_true(FigureHabits.named(habit).loops, habit)
