extends StoryCase
## La figura incappucciata: si mostra una sera del suo capitolo, guarda da lontano e sparisce se ci si avvicina.

const PLAZA := Vector2(35.5, 43.5)

var watcher: Watcher
var grid: TileGrid


func _evening(hour: float) -> void:
	reach(1)
	journey.clock.minutes = hour * 60.0
	grid = ZoneData.from_file("town").grid
	watcher = Watcher.new(journey, "town", grid, SeededRandom.new(5))
	add_child(watcher)


func _wait(seconds: float, hero_at: Vector2) -> void:
	for i: int in roundi(seconds * 20.0):
		watcher.step(0.05, hero_at)


func test_la_sera_compare_lontano_e_guarda_l_eroe() -> void:
	_evening(18.0)
	_wait(2.5, PLAZA)
	assert_true(watcher.is_here(), "non è comparsa")
	var away: float = watcher.at.distance_to(PLAZA)
	assert_true(away > Watcher.TOO_CLOSE and away < 12.0, "è a %.1f caselle" % away)
	assert_true(grid.is_free(watcher.at), "sta dove si cammina")
	var looking := Vector2(sin(watcher.figure.rotation.y), cos(watcher.figure.rotation.y))
	assert_true(looking.dot((PLAZA - watcher.at).normalized()) > 0.99, "non guarda l'eroe")
	assert_almost_eq(watcher.figure.scale.y, 1.0, 0.01)


func test_da_vicino_sparisce_lascia_le_sue_parole_e_non_torna() -> void:
	_evening(18.0)
	_wait(1.5, PLAZA)
	var there: Vector2 = watcher.at
	_wait(0.1, there + Vector2(3.0, 0.0))
	assert_false(watcher.is_here())
	assert_true("messaggio: Dalla fontana, una figura incappucciata ti guarda. Quando fai un passo verso di lei, non c'è più." in log, str(log))
	_wait(3.0, PLAZA)
	assert_false(watcher.is_here(), "si vede una volta sola")


func test_di_giorno_non_c_e() -> void:
	_evening(12.0)
	_wait(3.0, PLAZA)
	assert_false(watcher.is_here())
