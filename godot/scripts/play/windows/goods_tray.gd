class_name GoodsTray
extends Node3D
## Un vassoio di betulla foderato di panno: vaschette in fila e, se serve, un ripiano davanti a ognuna per il cartellino del prezzo.
## Se le cose sono più delle vaschette si scorre una fila alla volta. Sta su un [GoodsCounter], che gli dà telecamera e comandi.

## È cambiata la cosa scelta (nessuna: null).
signal chosen(good: Good)
## Si è premuto su quella scelta: comprarla, venderla, spostarla.
signal used(good: Good)

const WELL: float = 3.0
const WALL: float = 0.32
const DEPTH: float = 1.1
const RIM: float = 0.7
const SHELF: float = 1.02
const LIFT: float = 1.3

var columns: int
var rows: int
var has_shelf: bool
var goods: Array[Good] = []
var wells: Array[GoodsWell] = []
var bar := VScrollBar.new()
## Quello guardato per ultimo, anche se il focus è altrove.
var picked: int = -1
## Con due vassoi sul banco, solo in quello che si sta usando la cosa scelta è cerchiata e sollevata.
var is_active: bool = true:
	set(value):
		if value != is_active:
			is_active = value
			for i: int in wells.size():
				wells[i].is_picked = is_active and i + _top * columns == picked
			wake()
## Chi sta sotto il vassoio: ci si va scendendo dall'ultima fila di cose.
var exit_below: Control:
	set(value):
		exit_below = value
		_link()
var _top: int = 0
var _things: Array[MeshInstance3D] = []
var _is_mouse: bool = false


func _init(across: int, down: int, with_shelf: bool = true) -> void:
	columns = across
	rows = down
	has_shelf = with_shelf
	_build()
	for i: int in columns * rows:
		var well := GoodsWell.new()
		well.focus_entered.connect(_on_focus.bind(i))
		well.pressed.connect(_on_pressed.bind(i))
		well.gui_input.connect(_on_well_input.bind(i))
		wells.append(well)
	bar.step = 1.0
	bar.focus_mode = Control.FOCUS_NONE
	bar.value_changed.connect(func(value: float) -> void: _scroll_to(roundi(value)))


func row_pitch() -> float:
	return WELL + WALL + (SHELF if has_shelf else 0.0)


## Le misure fuori tutto, sponde comprese.
func measure() -> Vector2:
	return Vector2(columns * (WELL + WALL) - WALL, rows * row_pitch() - (0.0 if has_shelf else WALL)) + Vector2.ONE * RIM * 2.0


## Il centro di una vaschetta. L'origine del vassoio è il suo angolo in alto a sinistra.
func seat(index: int) -> Vector3:
	return Vector3(RIM + WELL * 0.5 + (index % columns) * (WELL + WALL), 0.0, RIM + WELL * 0.5 + (index / columns) * row_pitch())


func _build() -> void:
	var birch: ShaderMaterial = WorkshopCraft.wood()
	var cross: ShaderMaterial = WorkshopCraft.wood(WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, Vector3.BACK)
	var full: Vector2 = measure()
	var inner: Vector2 = full - Vector2.ONE * RIM * 2.0
	add_child(WorkshopCraft.block(Vector3(full.x - 0.2, 0.3, full.y - 0.2), Vector3(full.x * 0.5, -0.25, full.y * 0.5), WorkshopCraft.felt()))
	for side: int in 2:
		add_child(WorkshopCraft.block(Vector3(full.x, DEPTH + 0.5, RIM), Vector3(full.x * 0.5, DEPTH * 0.5 - 0.15, RIM * 0.5 + side * (full.y - RIM)), birch, 0.12))
		add_child(WorkshopCraft.block(Vector3(RIM, DEPTH + 0.44, inner.y), Vector3(RIM * 0.5 + side * (full.x - RIM), DEPTH * 0.5 - 0.15, full.y * 0.5), cross, 0.1))
	for column: int in range(1, columns):
		add_child(WorkshopCraft.block(Vector3(WALL, DEPTH, inner.y), Vector3(RIM + column * (WELL + WALL) - WALL * 0.5, DEPTH * 0.5, full.y * 0.5), cross, 0.05))
	for row: int in rows:
		var front: float = RIM + row * row_pitch() + WELL
		if not has_shelf and row == rows - 1:
			break
		var deep: float = WALL + (SHELF if has_shelf else 0.0)
		for column: int in columns:
			# L'ultimo ripiano finisce sotto la sponda, senza toccarne la faccia.
			add_child(WorkshopCraft.block(Vector3(WELL, DEPTH - 0.08, deep - (0.02 if row == rows - 1 else 0.0)), Vector3(seat(column).x, DEPTH * 0.5 - 0.04, front + deep * 0.5), birch, 0.05))


# ---------------------------------------------------------------- le cose dentro
## Mette in mostra un elenco. Resta scelta la cosa allo stesso posto, o l'ultima se l'elenco si è accorciato.
func lay(new_goods: Array[Good]) -> void:
	goods = new_goods
	picked = clampi(maxi(picked, 0), 0, goods.size() - 1) if not goods.is_empty() else -1
	bar.max_value = lines()
	bar.page = rows
	bar.visible = lines() > rows
	_top = clampi(_top, 0, maxi(0, lines() - rows))
	bar.set_value_no_signal(_top)
	_fill()
	chosen.emit(current())


func lines() -> int:
	return ceili(goods.size() / float(columns))


func current() -> Good:
	return goods[picked] if picked >= 0 else null


## La vaschetta della cosa scelta, o null se non si vede.
func picked_well() -> GoodsWell:
	var place: int = picked - _top * columns
	return wells[place] if picked >= 0 and place >= 0 and place < wells.size() else null


## Dà il focus alla cosa scelta. Falso se il vassoio è vuoto.
func grab() -> bool:
	if goods.is_empty():
		return false
	_show_row(picked / columns)
	wells[picked - _top * columns].grab_focus()
	return true


func has_focus() -> bool:
	return wells.any(func(well: GoodsWell) -> bool: return well.has_focus())


func _fill() -> void:
	for thing: MeshInstance3D in _things:
		thing.free()
	_things.clear()
	for i: int in wells.size():
		var place: int = i + _top * columns
		var good: Good = goods[place] if place < goods.size() else null
		wells[i].is_picked = is_active and place == picked
		wells[i].show_good(good)
		if good != null and not good.is_sold and not good.model.is_empty():
			_set_down(good, i, place)
	_link()
	wake()


## Scendendo non si salta mai una fila mezza vuota, e dall'ultima si esce dove si deve.
func _link() -> void:
	for i: int in wells.size():
		var goal: Control = exit_below
		var place: int = i + _top * columns
		if place / columns < lines() - 1 and i + columns < wells.size():
			goal = wells[mini(place + columns, goods.size() - 1) - _top * columns]
		wells[i].focus_neighbor_bottom = wells[i].get_path_to(goal) if goal != null and goal.is_inside_tree() and wells[i].is_inside_tree() else ^""


## Coricata sul panno: sta nella vaschetta e tocca il fondo.
func _set_down(good: Good, index: int, place: int) -> void:
	var thing := MeshInstance3D.new()
	thing.mesh = good.mesh()
	var turn: Basis = good.pose()
	var box: AABB = Transform3D(turn, Vector3.ZERO) * thing.mesh.get_aabb()
	var ratio: float = WELL * (0.94 if good.item != null else 0.82) / maxf(box.size.x, box.size.z)
	if good.item != null:
		ratio = minf(ratio, 1.45)
	thing.transform = Transform3D(turn.scaled(Vector3.ONE * ratio), Vector3(-box.get_center().x, -box.position.y, -box.get_center().z) * ratio - Vector3.UP * 0.06)
	thing.position += seat(index)
	thing.set_meta(&"rest", thing.position)
	thing.set_meta(&"place", place)
	if is_active and place == picked:
		thing.position.y += LIFT
	add_child(thing)
	_things.append(thing)


## Quella scelta si solleva, le altre tornano giù. Vero finché qualcosa si muove.
func settle(delta: float) -> bool:
	var is_moving: bool = false
	for thing: MeshInstance3D in _things:
		var goal: float = (thing.get_meta(&"rest") as Vector3).y + (LIFT if is_active and thing.get_meta(&"place") == picked else 0.0)
		if absf(thing.position.y - goal) > 0.004:
			thing.position.y = lerpf(thing.position.y, goal, 1.0 - exp(-12.0 * delta))
			is_moving = true
	return is_moving


func wake() -> void:
	if get_parent() != null and get_parent().has_meta(&"counter"):
		(get_parent().get_meta(&"counter") as GoodsCounter).wake()


# ---------------------------------------------------------------- come si usa
func _on_focus(index: int) -> void:
	var place: int = index + _top * columns
	if place >= goods.size():
		return
	picked = place
	is_active = true
	for i: int in wells.size():
		wells[i].is_picked = i == index
	wake()
	chosen.emit(current())


## Col mouse il primo clic sceglie e il doppio usa; da tastiera e controller ci si è già sopra, e premere usa.
func _on_pressed(index: int) -> void:
	if index + _top * columns < goods.size() and not _is_mouse:
		used.emit(goods[index + _top * columns])


func _on_well_input(event: InputEvent, index: int) -> void:
	var button := event as InputEventMouseButton
	if button != null:
		_is_mouse = true
		if button.pressed and button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_scroll_to(_top + (1 if button.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1))
			wells[index].accept_event()
		elif button.double_click and button.button_index == MOUSE_BUTTON_LEFT and current() != null:
			used.emit.call_deferred(current())
		return
	if not event is InputEventMouse:
		_is_mouse = false
	# Al bordo, se ce n'è ancora, si scorre invece di uscire dal vassoio.
	var way: int = 1 if event.is_action_pressed(&"ui_down", true) else (-1 if event.is_action_pressed(&"ui_up", true) else 0)
	var row: int = index / columns + way
	if way != 0 and (row < 0 or row >= rows) and _top + way >= 0 and _top + way <= lines() - rows:
		wells[index].accept_event()
		picked = clampi(picked + way * columns, 0, goods.size() - 1)
		_scroll_to(_top + way)
		grab()


func _show_row(line: int) -> void:
	if line < _top:
		_scroll_to(line)
	elif line >= _top + rows:
		_scroll_to(line - rows + 1)


func _scroll_to(line: int) -> void:
	var goal: int = clampi(line, 0, maxi(0, lines() - rows))
	if goal == _top:
		return
	var had_focus: bool = has_focus()
	_top = goal
	bar.set_value_no_signal(_top)
	if had_focus:
		picked = clampi(picked, _top * columns, mini(goods.size(), (_top + rows) * columns) - 1)
	_fill()
	if had_focus:
		wells[picked - _top * columns].grab_focus()
		chosen.emit(current())
