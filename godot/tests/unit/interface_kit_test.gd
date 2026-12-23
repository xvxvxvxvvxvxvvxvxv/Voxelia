extends TestCase
## I pezzi comuni alle interfacce: pittogrammi, tasti del dispositivo in uso, scelta degli oggetti.


func test_ogni_pittogramma_e_un_quadrato_di_sedici() -> void:
	var problems: Array = []
	for icon: StringName in Pictogram.names():
		var rows: PackedStringArray = Pictogram.rows(icon)
		if rows.size() != Pictogram.SIDE:
			problems.append("%s: %d righe" % [icon, rows.size()])
		for i: int in rows.size():
			if rows[i].length() != Pictogram.SIDE:
				problems.append("%s riga %d: %d colonne" % [icon, i, rows[i].length()])
	assert_empty(problems)
	assert_true(Pictogram.names().size() >= 9)


func test_il_disegno_usa_i_colori_chiesti() -> void:
	var image: Image = Pictogram.image(&"heart", Color.RED, Color.WHITE)
	assert_eq(image.get_size(), Vector2i(16, 16))
	assert_eq(image.get_pixel(0, 0).a, 0.0)
	assert_eq(image.get_pixel(8, 6), Color.RED)
	assert_eq(image.get_pixel(2, 4), Color.WHITE, "la luce")


func test_il_tasto_segue_il_dispositivo() -> void:
	assert_eq(InputGlyph.label_of(&"lunge", InputDevice.Kind.KEYBOARD), "F")
	assert_eq(InputGlyph.label_of(&"potion", InputDevice.Kind.KEYBOARD), "Q")
	assert_eq(InputGlyph.label_of(&"lunge", InputDevice.Kind.GAMEPAD), "Y")
	assert_eq(InputGlyph.label_of(&"dodge", InputDevice.Kind.GAMEPAD), "B")
	assert_eq(InputGlyph.label_of(&"attack", InputDevice.Kind.TOUCH), "", "sul telefono non ci sono tasti da mostrare")


func test_il_dispositivo_si_capisce_da_quello_che_si_tocca() -> void:
	assert_eq(InputDevice.kind_of(InputEventKey.new(), InputDevice.Kind.GAMEPAD), InputDevice.Kind.KEYBOARD)
	assert_eq(InputDevice.kind_of(InputEventJoypadButton.new(), InputDevice.Kind.KEYBOARD), InputDevice.Kind.GAMEPAD)
	assert_eq(InputDevice.kind_of(InputEventScreenTouch.new(), InputDevice.Kind.KEYBOARD), InputDevice.Kind.TOUCH)
	var drift := InputEventJoypadMotion.new()
	drift.axis_value = 0.08
	assert_eq(InputDevice.kind_of(drift, InputDevice.Kind.KEYBOARD), InputDevice.Kind.KEYBOARD, "una levetta che balla non conta")
	var still := InputEventMouseMotion.new()
	assert_eq(InputDevice.kind_of(still, InputDevice.Kind.GAMEPAD), InputDevice.Kind.GAMEPAD, "il motore manda eventi del mouse anche se il mouse è fermo")
	still.relative = Vector2(12.0, 5.0)
	assert_eq(InputDevice.kind_of(still, InputDevice.Kind.GAMEPAD), InputDevice.Kind.KEYBOARD, "chi muove il mouse vuole il mouse")


func test_il_tasto_resta_centrato_quando_cambia_dispositivo() -> void:
	var glyph := InputGlyph.new(&"dodge", 32.0)
	add_child(glyph)
	glyph.center_on(Vector2(200.0, 100.0))
	var wide: float = glyph.custom_minimum_size.x
	assert_eq(glyph.position + glyph.custom_minimum_size * 0.5, Vector2(200.0, 100.0), "Shift")
	InputDevice.current = InputDevice.Kind.GAMEPAD
	glyph.refresh()
	assert_true(glyph.custom_minimum_size.x < wide, "B è più stretto di Shift")
	assert_eq(glyph.position + glyph.custom_minimum_size * 0.5, Vector2(200.0, 100.0), "B")
	InputDevice.current = InputDevice.Kind.KEYBOARD


func test_ogni_rarita_ha_una_forma_che_si_puo_riempire() -> void:
	for rarity: int in Rarity.NAMES.size():
		assert_true(Geometry2D.triangulate_polygon(Rarity.shape(rarity, Vector2(20.0, 20.0), 10.0)).size() > 0, Rarity.NAMES[rarity])
