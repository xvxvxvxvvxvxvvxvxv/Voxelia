extends TestCase
## La luce che segue l'ora, e le lampade che seguono l'eroe.

var stage: ArtStage
var clock: WorldClock
var day: DayLight


func _open(zone: String, hour: float) -> void:
	stage = ArtStage.live(zone)
	add_child(stage)
	WorkshopDirection.new().dress(stage)
	clock = WorldClock.at(1, hour)
	day = DayLight.new(stage, clock)
	add_child(day)
	day.show_all(5.0, stage.focus)


func _brightness() -> float:
	var air: Environment = stage.air.environment
	return stage.sun.light_energy * stage.sun.light_color.get_luminance() + air.ambient_light_energy * air.ambient_light_color.get_luminance()


func test_a_mezzogiorno_c_e_la_luce_della_bottega_e_di_notte_molto_meno() -> void:
	_open("in_house1", 12.5)
	var noon: float = _brightness()
	clock.minutes = 23.0 * 60.0
	day.show_all(5.0, stage.focus)
	assert_true(_brightness() < noon * 0.55, "notte %.2f, giorno %.2f" % [_brightness(), noon])
	assert_true(_brightness() > 0.08, "di notte si deve vedere dove si va")


func test_fuori_il_sole_gira_e_di_notte_c_e_la_luna() -> void:
	_open("town", 9.0)
	var morning: Vector3 = stage.sun.rotation
	assert_true(day.lamps.lit_count() == 0, "di giorno i lampioni sono spenti")
	clock.minutes = 17.0 * 60.0
	day.show_all(5.0, stage.focus)
	assert_true(absf(stage.sun.rotation.y - morning.y) > 0.5, "il sole si è mosso")
	clock.minutes = 23.0 * 60.0
	day.show_all(5.0, stage.focus)
	assert_true(stage.sun.light_color.b > stage.sun.light_color.r, "la luna è fredda")
	assert_true(day.lamps.lit_count() > 4, "di notte i lampioni sono accesi")


## Fra il sole e la luna la direzione cambia di colpo: in quel momento la luce dev'essere spenta.
func test_le_ombre_non_saltano_mai() -> void:
	_open("town", 0.0)
	var before: Vector3 = -stage.sun.global_basis.z
	for minute: int in 1440:
		clock.minutes = minute + 1.0
		day.show_all(1.0 / 60.0, stage.focus)
		var now: Vector3 = -stage.sun.global_basis.z
		if now.angle_to(before) > 0.02:
			assert_true(stage.sun.light_energy < 0.03, "alle %s la luce salta con forza %.2f" % [clock.text(), stage.sun.light_energy])
		before = now


func test_le_lampade_accese_sono_quelle_vicine_all_eroe() -> void:
	var lights: Array[Array] = []
	for i: int in 200:
		lights.append([Vector3(i * 2.0, 1.0, 0.0), 6.0, Color.ORANGE, 1.0])
	var pool := LampPool.new(lights, 10, 1.0)
	add_child(pool)
	pool.follow(5.0, Vector3.ZERO)
	assert_eq(pool.lit_count(), 10)
	assert_true(pool.is_lit(Vector3(0.0, 1.0, 0.0)))
	for i: int in 200:
		pool.follow(0.05, Vector3(300.0, 0.0, 0.0))
	assert_true(pool.is_lit(Vector3(300.0, 1.0, 0.0)), "la lampada accanto all'eroe è accesa")
	assert_false(pool.is_lit(Vector3(0.0, 1.0, 0.0)), "quella lontana no")
	assert_true(pool.lit_count() <= 10)


func test_nessuna_lampada_si_accende_di_colpo() -> void:
	var lights: Array[Array] = [[Vector3.ZERO, 6.0, Color.ORANGE, 1.0], [Vector3(40.0, 0.0, 0.0), 6.0, Color.ORANGE, 1.0]]
	var pool := LampPool.new(lights, 1, 1.0)
	add_child(pool)
	pool.follow(5.0, Vector3.ZERO)
	var full: float = pool.energy_at(Vector3.ZERO)
	var last: float = 0.0
	for i: int in 120:
		pool.follow(1.0 / 60.0, Vector3(40.0, 0.0, 0.0))
		var now: float = pool.energy_at(Vector3(40.0, 0.0, 0.0))
		assert_true(now - last < full * 0.2, "salto di %.2f" % (now - last))
		last = now
	assert_almost_eq(last, full, 0.01)


func test_una_stanza_vera_ha_la_sua_luce_anche_nella_partita() -> void:
	_open("in_castle", 12.0)
	assert_true(stage.room != null)
	assert_true(stage.footprint.has_area())
	assert_true(stage.wall_height > 0.5)
	assert_true(day.lamps.lit_count() > 0, "nelle stanze le candele sono sempre accese")
