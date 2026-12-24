class_name RealHand
extends Node
## Le mani di chi gioca, per le prove: tasti, pulsanti e clic passano da [Input] come quelli veri.


func key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		await send(event)


## Scrive una parola, una lettera alla volta, come dalla tastiera.
func write(text: String) -> void:
	for letter: String in text:
		for pressed: bool in [true, false]:
			var event := InputEventKey.new()
			event.keycode = OS.find_keycode_from_string(letter.to_upper()) if letter != " " else KEY_SPACE
			event.physical_keycode = event.keycode
			event.unicode = letter.unicode_at(0) if pressed else 0
			event.pressed = pressed
			await send(event)


func pad(index: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = pressed
		event.pressure = 1.0 if pressed else 0.0
		await send(event)


func click(target: Control) -> void:
	await click_at(target, target.size * 0.5)


## Porta il puntatore su [param spot], misurato dentro [param target], e fa clic lì: se davanti c'è altro, il clic va a lui.
func click_at(target: Control, spot: Vector2) -> void:
	var where: Vector2 = get_viewport().get_final_transform() * target.get_global_transform_with_canvas() * spot
	var motion := InputEventMouseMotion.new()
	motion.position = where
	motion.global_position = where
	motion.relative = Vector2(5.0, 0.0)
	await send(motion)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0 as MouseButtonMask
		event.position = where
		event.global_position = where
		event.pressed = pressed
		await send(event)


## Uno scatto della rotella sopra [param target].
func wheel(target: Control, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
	event.pressed = true
	event.position = get_viewport().get_final_transform() * target.get_global_transform_with_canvas() * (target.size * 0.5)
	event.global_position = event.position
	await send(event)


func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await get_tree().process_frame
