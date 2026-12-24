class_name LoadingScreen
extends GameWindow
## La schermata di caricamento: sul banco si monta un pezzo del regno, un cubetto alla volta, e ogni cubetto è lavoro fatto davvero.
## [method run] fa un lavoro per fotogramma e dice sempre quale sta facendo. Finito il lavoro si entra con un tasto, o da soli dopo
## il tempo di leggere il consiglio ([LoadingPace]).

## Il lavoro è finito e la schermata è andata via: la finestra è già chiusa.
signal finished

const PAGE := Rect2(110.0, 300.0, 800.0, 470.0)
const CUBES: int = 20
const CUBE := Vector2(29.0, 34.0)
const STEP: float = 35.0
## Che cosa si monta sul banco, se chi carica non chiede altro: il castello.
const PIECE: String = "aldoria/edificio_0"
## Quanto è largo il pezzo sul banco, in unità della Bottega, qualunque cosa sia.
const WIDE: float = 14.0
const TURN: float = 34.0

var pace := LoadingPace.new()
## Quanta parte del lavoro è fatta, da 0 a 1.
var done: float = 0.0
## Per le foto: dopo tanti lavori si ferma. Meno uno: non si ferma.
var stop_after: int = -1
var _first_tip: int = randi() % 97
var _shown: float = 0.0
var _title: Phrase
var _subtitle: Phrase
var _piece: String
var _picture := SubViewport.new()
var _screen := TextureRect.new()
var _camera := OrbitCamera.new()
var _paint := ShaderMaterial.new()
var _title_label := ArtInterface.label("", &"PageTitle")
var _subtitle_label := ArtInterface.label("", &"Small")
var _work_label := ArtInterface.label("", &"InkStrong")
var _tip_label := ArtInterface.label("", &"Ink")
var _track := Control.new()
var _enter := HBoxContainer.new()
var _is_working: bool = false


## [param title]: dove si sta andando. [param piece]: il modello che si monta sul banco.
func _init(title: Phrase = null, subtitle: Phrase = null, piece: String = PIECE) -> void:
	super()
	_title = title if title != null else Phrase.new("Il Regno Perduto")
	_subtitle = subtitle
	_piece = piece
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL


func _ready() -> void:
	theme = ThemeScaler.scaled(WorkshopTheme.make(), Settings.current.text_scale)
	add_child(_picture)
	_build_bench()
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.texture = _picture.get_texture()
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)
	_build_page()
	resized.connect(_fit)
	_fit()
	_write()
	_show_progress()
	grab_focus()


## Fa i lavori in fila, uno per fotogramma. [param names]: come si chiama ognuno, nello stesso ordine.
func run(works: Array[Callable], names: PackedStringArray) -> void:
	_is_working = true
	add_to_group(PhotoMode.BUSY_GROUP)
	# Il mondo dietro si sta ancora montando: finché non è pronto non si disegna.
	var behind: Viewport = get_viewport()
	behind.disable_3d = true
	for i: int in works.size():
		if i == stop_after:
			remove_from_group(PhotoMode.BUSY_GROUP)
			return
		_work_label.text = names[i] if i < names.size() else ""
		# Prima si vede il nome, poi si fa il lavoro: mentre la schermata è ferma dice la cosa giusta.
		await get_tree().process_frame
		await get_tree().process_frame
		if not is_inside_tree() or _is_leaving:
			behind.disable_3d = false
			return
		works[i].call()
		done = (i + 1.0) / works.size()
	done = 1.0
	_is_working = false
	behind.disable_3d = false
	pace.set_ready()
	_work_label.text = "loading.ready"
	remove_from_group(PhotoMode.BUSY_GROUP)


# ---------------------------------------------------------------- il banco
func _build_bench() -> void:
	_picture.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_picture.gui_disable_input = true
	WorkshopCraft.light_up(_picture)
	var bench := ShaderMaterial.new()
	bench.shader = load("res://shaders/bench_wood.gdshader")
	bench.set_shader_parameter(&"plank", 5.0)
	_picture.add_child(ArtDirection.box(Vector3(260.0, 1.0, 200.0), Vector3(0.0, -0.5, -40.0), bench))
	var thing := MeshInstance3D.new()
	thing.mesh = VoxelModel.named(_piece).whole()
	var box: AABB = thing.mesh.get_aabb()
	var scale_down: float = WIDE / maxf(box.size.x, box.size.z)
	_paint.shader = load("res://shaders/ui/assembly.gdshader")
	_paint.set_shader_parameter(&"base", box.position.y)
	_paint.set_shader_parameter(&"tall", box.size.y)
	thing.material_override = _paint
	# Il pezzo sta su un vassoio di betulla: è un modellino, non un palazzo.
	_picture.add_child(WorkshopCraft.block(Vector3(box.size.x * scale_down + 1.6, 0.4, box.size.z * scale_down + 1.6), Vector3(0.0, 0.2, 0.0), WorkshopCraft.wood(), 0.08))
	thing.scale = Vector3.ONE * scale_down
	thing.position = Vector3(-box.get_center().x, -box.position.y, -box.get_center().z) * scale_down + Vector3.UP * 0.42
	_picture.add_child(thing)
	_picture.add_child(_camera)
	_camera.frame(26.0, TURN, 20.0, WIDE * 2.6)
	_camera.go_to(Vector3(0.0, box.size.y * scale_down * 0.45, 0.0), TURN, 20.0, WIDE * 2.6, Vector2(-0.215, 0.0), true)


func _build_page() -> void:
	var side: Control = ArtInterface.pin(Control.new(), Vector2(0.0, 0.5))
	add_child(side)
	var sheet := KraftSheet.new()
	ArtInterface.place(sheet, PAGE)
	sheet.rotation = deg_to_rad(-0.6)
	side.add_child(sheet)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", 6)
	ArtInterface.place(lines, Rect2(50.0, 40.0, PAGE.size.x - 100.0, PAGE.size.y - 80.0))
	sheet.add_child(lines)
	for label: Label in [_title_label, _subtitle_label, _tip_label, _work_label]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tip_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_track.custom_minimum_size = Vector2(CUBES * STEP, CUBE.y)
	_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track.draw.connect(_draw_cubes)
	for node: Control in [_title_label, _subtitle_label, _tip_label, _work_label, _track, _enter] as Array[Control]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_child(node)
	_enter.add_theme_constant_override(&"separation", 14)
	_enter.add_child(InputGlyph.new(&"ui_accept", 38.0))
	_enter.add_child(ArtInterface.label("loading.enter", &"Small"))
	# Tiene il suo posto anche quando non si vede: la barra non deve saltare in su all'ultimo.
	_enter.modulate.a = 0.0


func _fit() -> void:
	var zoom: Vector2 = get_viewport().get_screen_transform().get_scale()
	_picture.size = Vector2i((size * zoom).max(Vector2(64.0, 36.0)))


# ---------------------------------------------------------------- il tempo
func _process(delta: float) -> void:
	if stop_after >= 0 and not is_in_group(PhotoMode.BUSY_GROUP):
		_shown = pace.bar(done)
		_show_progress()
		return
	pace.step(delta)
	_shown = move_toward(_shown, pace.bar(done), delta * 2.0)
	_enter.modulate.a = move_toward(_enter.modulate.a, 1.0 if pace.ready_at >= 0.0 else 0.0, delta * 4.0)
	modulate.a = pace.opacity()
	_show_progress()
	if pace.is_over():
		leave()
		finished.emit()


func _show_progress() -> void:
	_track.queue_redraw()
	_tip_label.text = pace.tip(_first_tip).text()
	_paint.set_shader_parameter(&"built", _shown)
	_camera.yaw = TURN - pace.time * 1.6


func _draw_cubes() -> void:
	var filled: float = _shown * CUBES
	for i: int in CUBES:
		var box := Rect2(Vector2(i * STEP, 0.0), CUBE)
		var full: float = clampf(filled - i, 0.0, 1.0)
		_track.draw_rect(Rect2(box.position + Vector2(0.0, 4.0), box.size - Vector2(0.0, 4.0)), Color(WorkshopTheme.INK, 0.2))
		_track.draw_rect(Rect2(box.position + Vector2(0.0, 4.0), Vector2(box.size.x, 4.0)), Color(WorkshopTheme.INK, 0.25))
		if full <= 0.0:
			continue
		# Il cubetto scende nel suo posto.
		box.position.y -= (1.0 - full) * 10.0
		var paint := Color(WorkshopCraft.RED, full)
		_track.draw_rect(box, paint.darkened(0.42))
		_track.draw_rect(Rect2(box.position, Vector2(box.size.x, box.size.y - 7.0)), paint)
		_track.draw_rect(Rect2(box.position, Vector2(box.size.x, 6.0)), paint.lightened(0.28))


func _write() -> void:
	_title_label.text = _title.text()
	_subtitle_label.text = _subtitle.text() if _subtitle != null else ""
	_subtitle_label.visible = _subtitle != null


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_write()


# ---------------------------------------------------------------- le mani
## Un tasto qualunque entra, se è pronto. Niente arriva a quello che c'è sotto, e niente chiude la schermata a metà lavoro.
func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton or event is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
		if event.is_pressed() and not event.is_echo():
			pace.skip()


func _unhandled_input(_event: InputEvent) -> void:
	pass
