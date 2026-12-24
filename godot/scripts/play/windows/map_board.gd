class_name MapBoard
extends Control
## La tavola della mappa grande: si trascina, si ingrandisce, si sfiorano i segni. Con tastiera e controller si sposta la tavola sotto un
## mirino. I movimenti sono morbidi, ma [member center] e [member zoom] dicono subito dove si sta andando.

## È cambiato il segno sotto il puntatore o sotto il mirino (null se non ce n'è).
signal pointed_at(mark: ZoneMap.Mark)

## Pixel per casella, al massimo ingrandimento.
const CLOSEST: float = 74.0
const ZOOM_STEP: float = 1.22
const NEAR_HERO: float = 30.0
## Pixel al secondo, spostandosi con la tastiera o con la levetta.
const PAN_SPEED: float = 1050.0
const PIN: float = 26.0
const HERO: float = 40.0
## Quanto vicino si deve passare a un segno, in pixel.
const GRASP: float = 26.0
## Quanto legno si vede intorno alla zona intera, in caselle: ci stanno i nomi delle uscite a nord e a sud.
const BANK: float = 2.6
## Un nome non si scrive in una colonna più stretta di così.
const NARROWEST: float = 120.0
const WIDEST: float = 480.0
## Da che ingrandimento si leggono i nomi delle porte.
const NAMES_FROM: float = 19.0

var map: ZoneMap
var hero_at: Vector2
var facing: Vector2
var center: Vector2
var zoom: float = 0.0
var pointed: ZoneMap.Mark
## I nomi scritti adesso, e dove: per chi controlla che non si coprano.
var names: Dictionary[ZoneMap.Mark, Rect2] = {}
var _written: Dictionary[ZoneMap.Mark, String] = {}
## Vero se ci si muove con il mirino, falso con il mouse.
var is_aiming: bool = false
var _shown_center := Vector2.ZERO
var _shown_zoom: float = 0.0
var _board := Control.new()
var _names := Control.new()
var _picture: MapPicture
var _mouse := Vector2.INF
var _is_dragging: bool = false
var _clock: float = 0.0
var _tag := KraftSlip.new(Vector2(14.0, 6.0))
var _tag_title: Label = KraftSlip.written("", &"InkStrong", 420.0)
var _tag_note: Label = KraftSlip.written("", &"Small", 420.0)
var _is_whole: bool = true
## Il segno verso cui si sta andando: resta scelto finché non ci si muove da soli.
var _headed: ZoneMap.Mark


func _init(zone_map: ZoneMap, at: Vector2, toward: Vector2) -> void:
	map = zone_map
	hero_at = at
	facing = toward
	center = Vector2.ONE * map.grid.size * 0.5
	_picture = MapPicture.of(map)
	clip_contents = true
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	_board.material = _picture.material
	_board.draw.connect(_draw_board)
	_names.draw.connect(_draw_pins)
	_names.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for layer: Control in [_board, _names]:
		layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(layer)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", -4)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(_tag_title)
	lines.add_child(_tag_note)
	_tag.row.add_child(lines)
	_tag.visible = false
	add_child(_tag)
	mouse_exited.connect(func() -> void: _mouse = Vector2.INF)
	resized.connect(_on_resized)


# ---------------------------------------------------------------- comandi
## L'ingrandimento con cui la zona ci sta tutta.
func whole_zoom() -> float:
	return minf(size.x, size.y) / (map.grid.size + BANK * 2.0)


func show_all() -> void:
	_is_whole = true
	_headed = null
	zoom = whole_zoom()
	center = Vector2.ONE * map.grid.size * 0.5


## «Dove sono»: porta l'eroe in mezzo, da vicino.
func show_hero() -> void:
	go_to(hero_at)


func go_to(place: Vector2) -> void:
	_headed = null
	_is_whole = false
	zoom = maxf(zoom, minf(NEAR_HERO, CLOSEST))
	center = place
	_keep_inside()


## Ingrandisce tenendo fermo il punto [param around] (in pixel della tavola).
func zoom_by(factor: float, around: Vector2) -> void:
	var before: Vector2 = tile_under(around)
	zoom = clampf(zoom * factor, whole_zoom(), CLOSEST)
	_is_whole = is_equal_approx(zoom, whole_zoom())
	center = before - (around - size * 0.5) / zoom
	_keep_inside()


## I segni che vale la pena visitare uno per uno, dal più importante: chi chiama, il boss, frammenti e pagine, bauli, uscite, porte.
func stops() -> Array[ZoneMap.Mark]:
	var order: Array[StringName] = [&"news", &"reward", &"expected", &"boss", &"star", &"chest", &"exit", &"harvest", &"door", &"barred"]
	var found: Array[ZoneMap.Mark] = map.marks.filter(func(mark: ZoneMap.Mark) -> bool: return MapPins.name_of(mark) in order)
	found.sort_custom(func(a: ZoneMap.Mark, b: ZoneMap.Mark) -> bool:
		var first: int = order.find(MapPins.name_of(a))
		var second: int = order.find(MapPins.name_of(b))
		return first < second if first != second else a.at.distance_squared_to(hero_at) < b.at.distance_squared_to(hero_at))
	return found


func next_stop(step: int) -> void:
	var list: Array[ZoneMap.Mark] = stops()
	if list.is_empty():
		return
	var here: int = list.find(pointed)
	is_aiming = true
	var next: ZoneMap.Mark = list[posmod(here + step, list.size()) if here >= 0 else (0 if step > 0 else -1)]
	go_to(next.at)
	_headed = next
	_point(next)


# ---------------------------------------------------------------- dove cadono le cose
func spot(at: Vector2) -> Vector2:
	return (at - _shown_center) * _shown_zoom + size * 0.5


## La casella sotto un punto, con l'ingrandimento a cui si sta andando.
func tile_under(point: Vector2) -> Vector2:
	return (point - size * 0.5) / zoom + center


func _keep_inside() -> void:
	var half: Vector2 = size * 0.5 / zoom
	for axis: int in 2:
		var side: float = map.grid.size
		# Un mirino deve poter arrivare anche sul bordo: si lascia uscire mezza tavola quando ci si muove da vicino.
		var slack: float = 0.0 if _is_whole else minf(half[axis], side * 0.5)
		center[axis] = side * 0.5 if half[axis] * 2.0 >= side and _is_whole else clampf(center[axis], half[axis] - slack, side - half[axis] + slack) if half[axis] - slack < side - half[axis] + slack else side * 0.5


func _on_resized() -> void:
	if size.x <= 0.0:
		return
	if _is_whole or zoom <= 0.0:
		show_all()
		_shown_zoom = zoom
		_shown_center = center
	else:
		zoom = clampf(zoom, whole_zoom(), CLOSEST)
		_keep_inside()


# ---------------------------------------------------------------- le mani
func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	var motion := event as InputEventMouseMotion
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_is_dragging = button.pressed
		mouse_default_cursor_shape = Control.CURSOR_MOVE if button.pressed else Control.CURSOR_DRAG
	elif button != null and button.pressed and button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		is_aiming = false
		zoom_by(ZOOM_STEP if button.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / ZOOM_STEP, button.position)
	elif motion != null:
		if motion.relative.length() >= InputDevice.MOUSE_THRESHOLD:
			is_aiming = false
			_headed = null
		_mouse = motion.position
		if _is_dragging:
			_is_whole = false
			_headed = null
			center -= motion.relative / zoom
			_keep_inside()
			_shown_center = center
	elif event.is_action_pressed(&"zoom_in", true):
		_zoom_from_the_middle(ZOOM_STEP)
	elif event.is_action_pressed(&"zoom_out", true):
		_zoom_from_the_middle(1.0 / ZOOM_STEP)
	elif event.is_action_pressed(&"tab_next", true):
		next_stop(1)
	elif event.is_action_pressed(&"tab_previous", true):
		next_stop(-1)
	elif event.is_action_pressed(&"ui_accept"):
		show_hero()
	elif not _is_a_step(event):
		return
	accept_event()


func _zoom_from_the_middle(factor: float) -> void:
	is_aiming = true
	zoom_by(factor, size * 0.5)


## Le frecce qui spostano la tavola: non devono portare via il focus.
static func _is_a_step(event: InputEvent) -> bool:
	return ArtInterface.MOVES.any(func(move: StringName) -> bool: return event.is_action(move))


func _process(delta: float) -> void:
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	_clock += real
	if has_focus():
		var push: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", 0.2)
		if push != Vector2.ZERO:
			is_aiming = true
			_is_whole = false
			_headed = null
			center += push * PAN_SPEED * real / zoom
			_keep_inside()
		var pull: float = Input.get_axis(&"camera_down", &"camera_up")
		if absf(pull) > 0.2:
			_zoom_from_the_middle(pow(5.0, pull * real))
	var ease: float = 1.0 - exp(-13.0 * real)
	# Prima l'ingrandimento, poi il centro in proporzione: così il punto sotto il mouse non scivola.
	_shown_zoom = lerpf(_shown_zoom, zoom, ease)
	_shown_center = _shown_center.lerp(center, ease)
	_find_pointed()
	_board.queue_redraw()
	_names.queue_redraw()
	_place_tag()


func _find_pointed() -> void:
	var from: Vector2 = size * 0.5 if is_aiming else _mouse
	if not from.is_finite() or _is_dragging:
		_point(null)
		return
	if _headed != null:
		_point(_headed)
		return
	var best: ZoneMap.Mark = null
	var least: float = GRASP
	for mark: ZoneMap.Mark in map.marks:
		var at: Vector2 = spot(mark.at)
		if MapPins.is_calling(mark):
			at.y -= PIN * 0.6
		var away: float = at.distance_to(from) - (6.0 if MapPins.is_calling(mark) else 0.0)
		if away < least:
			least = away
			best = mark
	_point(best)


func _point(mark: ZoneMap.Mark) -> void:
	if mark == pointed:
		return
	pointed = mark
	_tag.visible = mark != null
	if mark != null:
		_tag_title.text = title_of(mark)
		_tag_note.text = note_of(mark)
		_tag_note.visible = _tag_note.text != ""
		for line: Label in [_tag_title, _tag_note]:
			KraftSlip.fold(line, 420.0)
	pointed_at.emit(mark)


func title_of(mark: ZoneMap.Mark) -> String:
	if mark.title == "":
		return tr(MapPins.TITLES[MapPins.name_of(mark)])
	return tr(mark.title).format(mark.title_args.map(func(part: Variant) -> Variant: return tr(part as String) if part is String else part))


## La riga piccola: che cosa vuol dire quel segno, se il nome non basta.
func note_of(mark: ZoneMap.Mark) -> String:
	var pin: StringName = MapPins.name_of(mark)
	return tr(MapPins.TITLES[pin]) if mark.title != "" and pin not in [&"door", &"person", &"chest", &"harvest"] else ""


func _place_tag() -> void:
	if pointed == null:
		return
	var at: Vector2 = spot(pointed.at) + Vector2(22.0, 16.0)
	if at.x + _tag.size.x > size.x - 8.0:
		at.x = spot(pointed.at).x - 22.0 - _tag.size.x
	at.y = minf(at.y, size.y - _tag.size.y - 8.0)
	_tag.position = at.clamp(Vector2(8.0, 8.0), size)


# ---------------------------------------------------------------- il disegno
func _draw_board() -> void:
	var corners: PackedVector2Array = [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]
	var places: PackedVector2Array = []
	for corner: Vector2 in corners:
		places.append(((corner - size * 0.5) / _shown_zoom + _shown_center) / map.grid.size)
	_board.draw_polygon(corners, [Color.WHITE], places, _picture.texture)


## La rosa dei venti intagliata nel legno fuori dalla zona, nel primo angolo senza nomi. Sulla mappa grande il nord è sempre in alto.
func _draw_rose() -> void:
	var edge: float = spot(Vector2.ZERO).x
	if edge < 150.0 or not _is_whole:
		return
	var radius: float = minf(edge * 0.36, 78.0)
	var around := Vector2(radius + 6.0, radius + 42.0)
	var middle := Vector2.INF
	for corner: Vector2 in [Vector2(0.0, 1.0), Vector2(0.0, 0.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0)]:
		var low: float = size.y - radius - 34.0
		var at := Vector2(edge * 0.5 if corner.x == 0.0 else size.x - edge * 0.5, low if corner.y == 1.0 else radius + 64.0)
		var box := Rect2(at - around, Vector2(around.x * 2.0, around.y + radius))
		if not names.values().any(func(other: Rect2) -> bool: return other.intersects(box)):
			middle = at
			break
	if not middle.is_finite():
		return
	_names.draw_arc(middle, radius * 0.72, 0.0, TAU, 48, Color("3d2015"), 3.0, true)
	for i: int in 8:
		var long: float = radius * (0.6 if i < 4 else 1.0)
		var out: Vector2 = Vector2.UP.rotated((i * 2 + 1 if i < 4 else (i - 4) * 2) * PI * 0.25)
		var hip: Vector2 = out.rotated(PI * 0.25) * long * 0.2
		var other: Vector2 = out.rotated(-PI * 0.25) * long * 0.2
		_names.draw_colored_polygon([middle, middle + hip, middle + out * long], Color("3d2015"))
		_names.draw_colored_polygon([middle, middle + other, middle + out * long], Color("a8764f"))
	var font: Font = get_theme_font(&"font", &"Heading")
	var letter: String = tr("compass.north")
	var wide: float = font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	_names.draw_string(font, middle + Vector2(-wide * 0.5, -radius - 8.0), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color("d9b283"))


func _draw_pins() -> void:
	_place_names()
	_draw_rose()
	var grown: float = _grown()
	var frame := Rect2(Vector2.ZERO, size).grow(PIN)
	var last: Array[ZoneMap.Mark] = []
	for mark: ZoneMap.Mark in map.marks:
		if MapPins.is_calling(mark) or mark.kind == ZoneMap.BOSS:
			last.append(mark)
		elif frame.has_point(spot(mark.at)):
			_draw_pin(mark, grown)
	_draw_names()
	_names.draw_set_transform(spot(hero_at), facing.angle())
	_names.draw_texture_rect_region(MapPins.atlas(), Rect2(-HERO * 0.5, -HERO * 0.5, HERO, HERO), MapPins.region(&"hero"))
	_names.draw_set_transform(Vector2.ZERO)
	# Un cerchio che si allarga: in una città grande bisogna trovarsi in un attimo.
	var ring: float = fposmod(_clock * 0.55, 1.0)
	_names.draw_arc(spot(hero_at), 20.0 + ring * 26.0, 0.0, TAU, 40, Color(0.98, 0.96, 0.9, (1.0 - ring) * 0.85), 3.5, true)
	for mark: ZoneMap.Mark in last:
		_draw_pin(mark, grown * (1.0 + 0.05 * sin(_clock * 4.0)) * 1.12)
	if pointed != null:
		var pin: StringName = MapPins.name_of(pointed)
		var middle: Vector2 = spot(pointed.at) - Vector2(0.0, PIN * grown * 0.62 if MapPins.is_calling(pointed) else 0.0)
		_names.draw_arc(middle, PIN * grown * MapPins.weight(pin) * 0.72 + 4.0, 0.0, TAU, 40, WorkshopWell.PENCIL, 4.0, true)
	if is_aiming and pointed == null:
		_draw_aim(size * 0.5)


func _draw_pin(mark: ZoneMap.Mark, grown: float) -> void:
	var pin: StringName = MapPins.name_of(mark)
	if pin == &"exit" and mark.toward != Vector2.ZERO:
		MapPins.draw_exit(_names, mark, spot(mark.at), PIN * MapPins.weight(pin) * grown)
	else:
		MapPins.draw_on(_names, pin, spot(mark.at), PIN * MapPins.weight(pin) * grown)


## Il mirino: quattro tacche di matita, che non coprono quello che c'è sotto.
func _draw_aim(at: Vector2) -> void:
	for turn: int in 4:
		var out: Vector2 = Vector2.RIGHT.rotated(turn * PI * 0.5)
		_names.draw_line(at + out * 9.0, at + out * 23.0, Color(0.12, 0.06, 0.03, 0.7), 8.0, true)
		_names.draw_line(at + out * 10.0, at + out * 22.0, Color("fbf6ea"), 4.0, true)


## Dove cade un segno, com'è disegnato adesso.
func pin_box(mark: ZoneMap.Mark) -> Rect2:
	var pin: StringName = MapPins.name_of(mark)
	var side: float = PIN * MapPins.weight(pin) * _grown()
	var middle: Vector2 = spot(mark.at)
	if MapPins.is_calling(mark):
		middle.y -= side * MapPins.LIFT
	return Rect2(middle - Vector2.ONE * side * 0.5, Vector2.ONE * side)


## I segni crescono un po' avvicinandosi, molto meno della tavola.
func _grown() -> float:
	return clampf(remap(_shown_zoom, 10.0, 40.0, 0.86, 1.3), 0.86, 1.3)


## I nomi dei posti, finché c'è spazio: prima le uscite, poi le porte. Un'uscita sul bordo ha il nome fuori, sul legno; se lì non ci sta si
## prova sotto, sopra e di lato. Chi coprirebbe qualcosa che conta aspetta che ci si avvicini.
func _place_names() -> void:
	names.clear()
	_written.clear()
	var font: Font = get_theme_font(&"font", &"InkStrong")
	var tall: int = _letters()
	var frame := Rect2(Vector2.ZERO, size)
	var hero := Rect2(spot(hero_at) - Vector2(22.0, 22.0), Vector2(44.0, 44.0))
	var taken: Array[Rect2] = [hero]
	var named: Array[ZoneMap.Mark] = []
	for mark: ZoneMap.Mark in map.marks:
		if MapPins.is_calling(mark) or mark.kind == ZoneMap.EXIT:
			taken.append(pin_box(mark))
		if mark.kind == ZoneMap.EXIT or mark.kind == ZoneMap.DOOR and _shown_zoom >= NAMES_FROM:
			named.append(mark)
	named.sort_custom(func(a: ZoneMap.Mark, b: ZoneMap.Mark) -> bool: return a.kind == ZoneMap.EXIT and b.kind != ZoneMap.EXIT)
	for mark: ZoneMap.Mark in named:
		if mark == pointed or not frame.grow(PIN).has_point(spot(mark.at)):
			continue
		var pin: Rect2 = pin_box(mark)
		for way: Vector2 in ([mark.toward] if mark.toward != Vector2.ZERO else []) + [Vector2.DOWN, Vector2.UP, Vector2.RIGHT, Vector2.LEFT]:
			# Di fianco si va a capo nel legno che c'è: sul bordo destro quello fra la zona e la cornice.
			var room: float = WIDEST if way.x == 0.0 else minf(WIDEST, (pin.position.x if way.x < 0.0 else size.x - pin.end.x) - 14.0)
			if room < NARROWEST:
				continue
			# «Borgo delle Ceneri · periferia di Aldoria Vecchia»: di fianco il puntino diventa un a capo.
			var text: String = title_of(mark) if way.x == 0.0 else title_of(mark).replace(" · ", "\n")
			var measure: Vector2 = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, room, tall) + Vector2(8.0, 0.0)
			var middle: Vector2 = pin.get_center() + way * (pin.size * 0.5 + measure * 0.5 + Vector2(3.0, 1.0))
			# Due uscite vicine: il nome può scivolare di lato, finché tocca ancora il suo segno.
			for slide: float in ([0.0, -0.36, 0.36] if way.x == 0.0 else [0.0]):
				var at: float = clampf(middle.x + slide * measure.x, measure.x * 0.5 + 4.0, size.x - measure.x * 0.5 - 4.0)
				var box := Rect2(Vector2(at, middle.y) - measure * 0.5, measure)
				if frame.encloses(box) and not taken.any(func(other: Rect2) -> bool: return other.intersects(box)):
					taken.append(box)
					names[mark] = box
					_written[mark] = text
					break
			if names.has(mark):
				break


func _letters() -> int:
	return roundi(get_theme_font_size(&"font_size", &"Small") * 0.92)


func _draw_names() -> void:
	var font: Font = get_theme_font(&"font", &"InkStrong")
	var tall: int = _letters()
	for mark: ZoneMap.Mark in names:
		var box: Rect2 = names[mark]
		var text: String = _written[mark]
		var at: Vector2 = box.position + Vector2(0.0, font.get_ascent(tall))
		_names.draw_multiline_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, tall, -1, 9, Color(0.14, 0.08, 0.05, 0.92))
		_names.draw_multiline_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, tall, -1, Color("fbf3dc"))
