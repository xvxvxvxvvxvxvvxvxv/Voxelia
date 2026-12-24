extends TestCase
## Le animazioni: i piedi non scivolano, i colpi arrivano quando devono, i gesti finiscono dove sono cominciati.


func _figure(model: String = "personaggi/eroe") -> VoxelFigure:
	var figure := VoxelFigure.new(VoxelModel.named(model), 3)
	add_child(figure)
	figure.set_process(false)
	return figure


## Mentre un piede è a terra va all'indietro, rispetto al corpo, quanto il corpo va avanti: camminando la differenza è piccola.
func test_camminando_i_piedi_non_scivolano() -> void:
	var figure: VoxelFigure = _figure()
	figure.velocity = Vector3(0.0, 0.0, 1.8)
	for i: int in 60:
		figure._animate(1.0 / 60.0)
	var worst: float = 0.0
	var foot := func(leg: FigurePose.Part) -> Vector3: return figure.part(leg).transform * Vector3(0.0, -0.45, 0.0)
	var slid: float = 0.0
	var walked: float = 0.0
	for i: int in 240:
		var lower: FigurePose.Part = FigurePose.Part.LEG_LEFT if (foot.call(FigurePose.Part.LEG_LEFT) as Vector3).y < (foot.call(FigurePose.Part.LEG_RIGHT) as Vector3).y else FigurePose.Part.LEG_RIGHT
		var before: Vector3 = foot.call(lower)
		figure._animate(1.0 / 60.0)
		var after: Vector3 = foot.call(lower)
		walked += 1.8 / 60.0
		slid += (after.z - before.z) + 1.8 / 60.0
		worst = maxf(worst, absf(slid))
	assert_true(worst < walked * 0.12, "in %.1f metri i piedi scivolano di %.2f" % [walked, worst])


func test_i_passi_si_contano() -> void:
	var figure: VoxelFigure = _figure()
	var steps: Array = []
	figure.stepped.connect(func(_at: Vector3, strength: float) -> void: steps.append(strength))
	for i: int in 60:
		figure._animate(1.0 / 60.0)
	assert_empty(steps, "da fermi non si fanno passi")
	figure.velocity = Vector3(0.0, 0.0, 1.8)
	for i: int in 120:
		figure._animate(1.0 / 60.0)
	assert_true(steps.size() >= 6 and steps.size() <= 14, "due secondi di cammino, passi: %d" % steps.size())


## Al momento dell'impatto l'arma è davanti e lontana; prima e dopo no.
func test_al_momento_del_colpo_la_punta_e_davanti() -> void:
	for motion: StringName in [&"slash_1", &"slash_2", &"slash_3", &"lunge", &"whirl", &"smash"]:
		var figure: VoxelFigure = _figure()
		figure.is_armed = true
		figure.play(motion, 0.2, 0.5)
		var tip := func() -> Vector3: return figure.part(FigurePose.Part.HELD_RIGHT).transform * Vector3(0.0, 0.9, 0.0)
		var lowest: float = 1.0
		for i: int in 20:
			figure._animate(0.01)
		var at_contact: Vector3 = tip.call()
		assert_almost_eq(figure.beat(), 1.0, 0.02, motion)
		if motion != &"whirl":
			assert_true(at_contact.z > 0.95, "%s: la punta è a %s" % [motion, at_contact])
		assert_true(at_contact.y > 0.0 and at_contact.y < 1.5, "%s: la punta è alta %.2f" % [motion, at_contact.y])
		for i: int in 28:
			figure._animate(0.01)
			lowest = minf(lowest, (tip.call() as Vector3).y)
		assert_true(lowest > -0.05, "%s: dopo il colpo l'arma entra nel pavimento, %.2f" % [motion, lowest])
		figure.free()


func test_un_gesto_finito_torna_alla_posa_di_prima() -> void:
	for motion: StringName in FigureMotions.names():
		if FigureMotions.named(motion).loops or motion in [&"die", &"kneel", &"charge"]:
			continue
		var figure: VoxelFigure = _figure()
		figure.is_armed = motion not in [&"shoot", &"cast", &"hurt"]
		var ended: Array = []
		figure.finished.connect(func(what: StringName) -> void: ended.append(what))
		var biggest: float = 0.0
		figure.play(motion, 0.2, 0.5)
		var before: Vector3 = Vector3.INF
		for i: int in 120:
			figure._animate(1.0 / 120.0)
			var hand: Vector3 = figure.part(FigurePose.Part.ARM_LEFT).transform * Vector3(0.0, -0.4, 0.0)
			if before != Vector3.INF:
				biggest = maxf(biggest, hand.distance_to(before))
			before = hand
		assert_eq(ended, [motion])
		assert_eq(figure.motion(), &"")
		assert_true(biggest < 0.34, "%s: la mano salta di %.2f metri in un fotogramma" % [motion, biggest])
		var upright: Vector3 = figure.part(FigurePose.Part.BODY).transform.basis.y
		assert_true(upright.y > 0.97, "%s: finisce storto, %s" % [motion, upright])
		figure.free()


func test_chi_non_ha_gambe_si_muove_lo_stesso() -> void:
	var figure: VoxelFigure = _figure("nemici/ratto")
	figure.velocity = Vector3(0.0, 0.0, 3.0)
	var highest: float = 0.0
	for i: int in 60:
		figure._animate(1.0 / 60.0)
		highest = maxf(highest, figure.part(FigurePose.Part.ROOT).transform.origin.y)
	assert_true(highest > 0.01)
	figure.play(&"pounce", 0.2, 0.5)
	for i: int in 20:
		figure._animate(0.01)
	assert_true(figure.part(FigurePose.Part.ROOT).transform.origin.z > 0.2, "il balzo va in avanti")


func test_ogni_mossa_della_catena_ha_il_suo_gesto() -> void:
	for type: String in GameTables.table("combattimento", "CBW"):
		for blow: WeaponMoves.Blow in WeaponMoves.of(StringName(type)).blows:
			assert_true(HeroView.GESTURES.has(blow.gesture) and FigureMotions.named(HeroView.GESTURES[blow.gesture]) != null, "%s: %s" % [type, blow.gesture])
