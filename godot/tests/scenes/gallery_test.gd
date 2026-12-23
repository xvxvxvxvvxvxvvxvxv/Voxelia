extends TestCase
## La galleria delle tre direzioni usata come farebbe una persona: tasti e pulsanti veri, non funzioni chiamate a mano.

const GALLERY: String = "res://scenes/art/gallery.tscn"
const NAMES: PackedStringArray = ["", "WorkshopInterface", "GlassInterface", "TapestryInterface"]

var gallery: Gallery


func before_each() -> void:
	gallery = (load(GALLERY) as PackedScene).instantiate()
	gallery.place = ArtStage.DUNGEON
	add_child(gallery)
	await wait_frames(2)


func after_each() -> void:
	InputDevice.current = InputDevice.Kind.KEYBOARD


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		await _send(event)


func _button(index: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = pressed
		event.pressure = 1.0 if pressed else 0.0
		await _send(event)


func _send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_frames(1)


func _shown() -> String:
	return (gallery.interface.get_script() as Script).get_global_name()


func test_i_tasti_cambiano_direzione_luogo_e_zaino() -> void:
	assert_eq(_shown(), NAMES[1])
	for number: int in [2, 3, 1]:
		await _key((KEY_0 + number) as Key)
		assert_eq(_shown(), NAMES[number])
		await _key(KEY_I)
		assert_true(gallery.interface.bag_open, "I apre lo zaino: %s" % NAMES[number])
		await _key(KEY_I)
		assert_false(gallery.interface.bag_open, "I lo richiude: %s" % NAMES[number])
		await _key(KEY_I)
		await _key(KEY_ESCAPE)
		assert_false(gallery.interface.bag_open, "Esc lo richiude: %s" % NAMES[number])
	await _key(KEY_T)
	assert_eq(gallery.place, ArtStage.TOWN)
	assert_eq(_shown(), NAMES[1])


## La croce a sinistra apre lo zaino, ma dentro serve a muoversi: arrivati al bordo non deve richiuderlo.
func test_con_il_controller_si_gira_lo_zaino_senza_chiuderlo() -> void:
	for number: int in [1, 2, 3]:
		await _key((KEY_0 + number) as Key)
		await _button(JOY_BUTTON_DPAD_LEFT)
		assert_true(gallery.interface.bag_open, "la croce lo apre: %s" % NAMES[number])
		await create_tween().tween_interval(0.7).finished
		var closed_by: Array = []
		for direction: JoyButton in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN]:
			for step: int in 14:
				await _button(direction)
				if not gallery.interface.bag_open:
					closed_by.append("%s: pulsante %d, passo %d" % [NAMES[number], direction, step + 1])
					gallery.interface.toggle_bag()
					break
		assert_empty(closed_by, "la croce non deve chiudere lo zaino")
		await _button(JOY_BUTTON_B)
		assert_false(gallery.interface.bag_open, "B lo chiude: %s" % NAMES[number])


func _open(number: int) -> void:
	await _key((KEY_0 + number) as Key)
	await _button(JOY_BUTTON_DPAD_LEFT)
	await create_tween().tween_interval(0.7).finished


## I comandi. Nella Vetrata anche i riquadri che non si premono sono finestre di vetro, e quelli non prendono il focus.
func _buttons() -> Array[Button]:
	var found: Array[Button] = []
	for node: Node in gallery.interface.root.find_children("*", "Button", true, false):
		var button := node as Button
		if button.is_visible_in_tree() and button.focus_mode == Control.FOCUS_ALL:
			found.append(button)
	return found


func _button_saying(texts: PackedStringArray) -> Button:
	for button: Button in _buttons():
		if button.text in texts:
			return button
	return null


## Dopo ogni azione il punto scelto c'è ancora e si vede: chi usa il controller non ha altro per orientarsi.
func test_con_il_controller_si_filtra_si_equipaggia_e_si_blocca_senza_perdere_il_focus() -> void:
	var lost: Array = []
	for number: int in [1, 2, 3]:
		await _open(number)
		var interface: ArtInterface = gallery.interface
		var check_focus := func(after: String) -> void:
			var focus: Control = get_viewport().gui_get_focus_owner()
			if focus == null or not focus.is_visible_in_tree():
				lost.append("%s, dopo %s" % [NAMES[number], after])
		check_focus.call("l'apertura")
		await _button(JOY_BUTTON_RIGHT_SHOULDER)
		assert_eq(interface.filter, &"w", "R1 passa alle armi: %s" % NAMES[number])
		check_focus.call("il filtro")
		await _button(JOY_BUTTON_LEFT_SHOULDER)
		assert_eq(interface.filter, &"", "L1 torna a tutto: %s" % NAMES[number])
		interface.choose(interface.most_useful())
		await wait_frames(2)
		for worn: bool in [true, false]:
			_button_saying(["Equipaggia", "Togli"]).grab_focus()
			await _button(JOY_BUTTON_A)
			assert_eq(interface.is_worn(interface.selected), worn, "A equipaggia e toglie: %s" % NAMES[number])
			check_focus.call("equipaggia" if worn else "togli")
		var order: Button = interface.get(&"_order")
		order.grab_focus()
		for turn: int in 2:
			await _button(JOY_BUTTON_A)
			assert_eq(get_viewport().gui_get_focus_owner(), order, "«Ordina» si preme più volte di fila: %s" % NAMES[number])
		assert_eq(interface.order, Backpack.Order.POWER, NAMES[number])
		var locked: bool = interface.selected.locked
		_button_saying(["bag.lock", "bag.unlock"]).grab_focus()
		await _button(JOY_BUTTON_A)
		assert_eq(interface.selected.locked, not locked, "A blocca: %s" % NAMES[number])
		check_focus.call("blocca")
	assert_empty(lost, "il punto scelto non si perde")


## Il puntatore al centro di ogni bottone trova quel bottone, non qualcosa che gli sta davanti. Poi un clic vero.
func test_con_il_mouse_si_arriva_a_ogni_bottone() -> void:
	var problems: Array = []
	for number: int in [1, 2, 3]:
		await _open(number)
		for button: Button in _buttons():
			await _point(button)
			var under: Control = get_viewport().gui_get_hovered_control()
			if under != button:
				problems.append("%s: su «%s» %s c'è %s" % [NAMES[number], button.text if button.text else button.tooltip_text, button.global_position, under])
		var interface: ArtInterface = gallery.interface
		interface.choose(interface.most_useful())
		await wait_frames(2)
		var wear: Button = _button_saying(["Equipaggia"])
		await _point(wear)
		await _click(wear)
		assert_true(interface.is_worn(interface.selected), "un clic equipaggia: %s" % NAMES[number])
	assert_empty(problems)


func _center(button: Button) -> Vector2:
	return get_viewport().get_final_transform() * button.get_global_transform_with_canvas() * (button.size * 0.5)


func _point(button: Button) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = _center(button)
	motion.global_position = motion.position
	motion.relative = Vector2(5.0, 0.0)
	await _send(motion)


func _click(button: Button) -> void:
	var where: Vector2 = _center(button)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0 as MouseButtonMask
		event.position = where
		event.global_position = where
		event.pressed = pressed
		await _send(event)
