class_name GoodsCounter
extends Control
## Il banco di noce visto dall'alto, con uno o più vassoi sopra. Copre tutto il suo riquadro; i vassoi si misurano dal centro, così
## in una finestra più alta restano in mezzo e si vede solo più legno. Disegna solo quando qualcosa si muove.

## Quanti pixel di progetto è lungo il lato di un cubetto, sul piano del banco.
const UNIT: float = 42.5
const TILT: float = 11.0
const AWAY: float = 96.0

var trays: Array[GoodsTray] = []
## Quello che c'è sul banco oltre ai vassoi.
var table := Node3D.new()
var _frame := SubViewport.new()
var _view := TextureRect.new()
var _camera := Camera3D.new()
## Dov'è l'angolo di ogni vassoio, dal centro del riquadro, in pixel di progetto.
var _corners: Array[Vector2] = []
var _awake: int = 3


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	WorkshopCraft.light_up(_frame)
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	_view.texture = _frame.get_texture()
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	table.set_meta(&"counter", self)
	_frame.add_child(table)
	_frame.add_child(_camera)
	_camera.far = 300.0
	var tilt: float = deg_to_rad(TILT)
	_camera.position = Vector3(0.0, cos(tilt), sin(tilt)) * AWAY
	_camera.rotation = Vector3(-PI * 0.5 + tilt, 0.0, 0.0)
	var bench := MeshInstance3D.new()
	var top := BoxMesh.new()
	top.size = Vector3(90.0, 1.0, 90.0)
	bench.mesh = top
	var planks := ShaderMaterial.new()
	planks.shader = load("res://shaders/bench_wood.gdshader")
	planks.set_shader_parameter(&"light_tone", Color("5d3d2b"))
	planks.set_shader_parameter(&"dark_tone", Color("38231a"))
	planks.set_shader_parameter(&"plank", 6.6)
	bench.material_override = planks
	bench.position.y = -0.9
	_frame.add_child(bench)
	resized.connect(_fit)
	visibility_changed.connect(wake)


func _ready() -> void:
	get_window().size_changed.connect(_fit)
	_fit()


## Appoggia un vassoio con l'angolo in alto a sinistra in [param corner], in pixel di progetto dal centro del banco.
func add_tray(tray: GoodsTray, corner: Vector2, ratio: float = 1.0) -> GoodsTray:
	tray.scale = Vector3.ONE * ratio
	table.add_child(tray)
	trays.append(tray)
	_corners.append(corner)
	for well: GoodsWell in tray.wells:
		add_child(well)
	add_child(tray.bar)
	_fit()
	return tray


func clear() -> void:
	for tray: GoodsTray in trays:
		for well: GoodsWell in tray.wells:
			well.queue_free()
		tray.bar.queue_free()
		tray.queue_free()
	trays.clear()
	_corners.clear()


func wake() -> void:
	_awake = 3
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED


func _process(delta: float) -> void:
	for tray: GoodsTray in trays:
		if tray.settle(delta):
			_awake = 3
	if _awake > 0:
		_awake -= 1
		_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS if _awake > 0 else SubViewport.UPDATE_DISABLED


# ---------------------------------------------------------------- dal banco allo schermo e ritorno
## Il punto del piano, all'altezza [param high], che si vede in [param spot] (pixel di progetto dal centro).
func on_table(spot: Vector2, high: float = 0.0) -> Vector3:
	var ray: Vector3 = _camera.basis * Vector3(spot.x, -spot.y, -AWAY * UNIT)
	return _camera.position + ray * ((high - _camera.position.y) / ray.y)


## Dove si vede un punto del banco, in pixel di progetto dentro questo riquadro.
func on_screen(point: Vector3) -> Vector2:
	var seen: Vector3 = _camera.transform.affine_inverse() * point
	return size * 0.5 + Vector2(seen.x, -seen.y) * AWAY * UNIT / -seen.z


func _fit() -> void:
	if size.x < 8.0 or size.y < 8.0 or not is_inside_tree():
		return
	# Il 3D si disegna con i pixel veri della finestra.
	_frame.size = Vector2i((size * get_viewport().get_stretch_transform().get_scale()).ceil())
	_camera.fov = rad_to_deg(2.0 * atan(size.y * 0.5 / (AWAY * UNIT)))
	for i: int in trays.size():
		_place(trays[i], _corners[i])
	wake()


func _place(tray: GoodsTray, corner: Vector2) -> void:
	var ratio: float = tray.scale.x
	tray.position = on_table(corner, GoodsTray.DEPTH * ratio) * Vector3(1.0, 0.0, 1.0)
	var half: float = GoodsTray.WELL * 0.5
	for i: int in tray.wells.size():
		var middle: Vector3 = tray.seat(i) + Vector3.UP * GoodsTray.DEPTH
		var first: Vector2 = on_screen(tray.transform * (middle + Vector3(-half, 0.0, -half)))
		var last: Vector2 = on_screen(tray.transform * (middle + Vector3(half, 0.0, half)))
		var low: Vector2 = on_screen(tray.transform * (middle + Vector3(half, 0.0, half + GoodsTray.WALL * 0.5 + (GoodsTray.SHELF if tray.has_shelf else 0.0))))
		ArtInterface.place(tray.wells[i], Rect2(first, Vector2(last.x - first.x, low.y - first.y if tray.has_shelf else last.y - first.y)))
		tray.wells[i].hollow = last - first
	var full: Vector2 = tray.measure()
	var head: Vector2 = on_screen(tray.transform * Vector3(full.x, GoodsTray.DEPTH, GoodsTray.RIM))
	var foot: Vector2 = on_screen(tray.transform * Vector3(full.x, GoodsTray.DEPTH, full.y - GoodsTray.RIM))
	ArtInterface.place(tray.bar, Rect2(head.x - GoodsTray.RIM * 0.5 * ratio * UNIT - 6.0, head.y, 12.0, foot.y - head.y))
