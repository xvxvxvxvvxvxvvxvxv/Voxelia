extends TestCase
## Le direzioni dei tasti sono quelle dello schermo, comunque sia girata la telecamera.


func _camera_right(yaw: float) -> Vector2:
	# La telecamera guarda da (sin, cos): la sua destra è a un quarto di giro.
	return Vector2(cos(deg_to_rad(yaw)), -sin(deg_to_rad(yaw)))


func test_destra_e_la_destra_dello_schermo() -> void:
	for yaw: float in [0.0, 28.0, 45.0, 90.0, 200.0, -75.0]:
		var got: Vector2 = HeroControls.on_ground(Vector2.RIGHT, yaw)
		assert_true(got.is_equal_approx(_camera_right(yaw)), "yaw %d: %s" % [yaw, got])


func test_su_si_allontana_dalla_telecamera() -> void:
	assert_true(HeroControls.on_ground(Vector2.UP, 0.0).is_equal_approx(Vector2(0.0, -1.0)))
	assert_true(HeroControls.on_ground(Vector2.UP, 45.0).is_equal_approx(Vector2(-1.0, -1.0).normalized()), "come nell'originale")
	assert_true(HeroControls.on_ground(Vector2.RIGHT, 45.0).is_equal_approx(Vector2(1.0, -1.0).normalized()), "come nell'originale")
