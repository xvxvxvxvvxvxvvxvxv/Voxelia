extends Node
## Autoload [code]Settings[/code]: tiene le preferenze del giocatore e le applica al motore.
## Le modifiche valgono subito; finiscono su disco solo con [method save].

const PATH: String = "user://impostazioni.cfg"

## Dove si salvano. Le prove lo spostano, per non toccare le preferenze di chi gioca.
var path: String = PATH
var current: PlayerSettings = PlayerSettings.new()
## Il tema del gioco com'è stato disegnato, prima di ingrandire le scritte.
var base_theme: Theme:
	set(value):
		base_theme = value
		_apply(&"text_scale")
## Il filtro per chi distingue male i colori: sta sopra a tutto, e se non serve non c'è.
var _filter := CanvasLayer.new()
var _filter_paint := ShaderMaterial.new()


## Quanta parte dello schermo prende la finestra, e quanto spazio lasciarle intorno per la barra del titolo e i bordi.
const WINDOW_SHARE: float = 0.94
const TITLE_BAR: int = 48
const WINDOW_EDGE: int = 8
const WINDOW_SHAPE: float = 16.0 / 9.0


func _ready() -> void:
	_build_filter()
	_fit_window()
	var is_first_time: bool = not FileAccess.file_exists(path)
	current = PlayerSettings.load_from(path)
	if is_first_time:
		current.quality = QualityLevel.suggested()
	restore(current)
	base_theme = ThemeDB.get_project_theme()
	get_tree().node_added.connect(_on_node_added)


## Mette in uso queste preferenze al posto di quelle di adesso.
func restore(settings: PlayerSettings) -> void:
	if current.changed.is_connected(_apply):
		current.changed.disconnect(_apply)
	var was_fullscreen: bool = get_window().mode == Window.MODE_FULLSCREEN
	current = settings
	current.changed.connect(_apply)
	for key: StringName in [&"language", &"color_vision", &"quality", &"text_scale"]:
		_apply(key)
	if current.fullscreen != was_fullscreen:
		_apply(&"fullscreen")


## Chi chiude la finestra con il foglio delle impostazioni aperto le ritrova come le aveva messe.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()


## La finestra 16:9 più grande che sta comoda in questa parte di schermo, con la sua barra.
static func window_for(usable: Rect2i) -> Rect2i:
	var room: Rect2i = usable.grow_individual(-WINDOW_EDGE, -TITLE_BAR, -WINDOW_EDGE, -WINDOW_EDGE)
	var width: float = minf(room.size.x, room.size.y * WINDOW_SHAPE) * WINDOW_SHARE
	var size := Vector2i(roundi(width), roundi(width / WINDOW_SHAPE))
	return Rect2i(room.position + (room.size - size) / 2, size)


## Dentro l'editor, o senza schermo, la finestra non è nostra; e chi l'ha chiesta di una misura («--resolution») la tiene.
func _fit_window() -> void:
	var window: Window = get_window()
	var standard := Vector2i(ProjectSettings.get_setting("display/window/size/window_width_override") as int, ProjectSettings.get_setting("display/window/size/window_height_override") as int)
	if window.size != standard or DisplayServer.get_name() == "headless" or Engine.is_embedded_in_editor() or window.mode != Window.MODE_WINDOWED:
		return
	var place: Rect2i = window_for(DisplayServer.screen_get_usable_rect(window.current_screen))
	window.size = place.size
	window.position = place.position


func save() -> void:
	var error: Error = current.save_to(path)
	if error != OK:
		push_error("non riesco a salvare le impostazioni: %s" % error_string(error))


func _apply(key: StringName) -> void:
	match key:
		&"language":
			TranslationServer.set_locale(current.language)
		&"text_scale":
			if base_theme != null:
				get_window().theme = ThemeScaler.scaled(base_theme, current.text_scale)
		&"color_vision":
			_filter.visible = current.color_vision != PlayerSettings.ColorVision.NORMAL
			_filter_paint.set_shader_parameter(&"kind", int(current.color_vision))
		&"quality":
			QualityLevel.apply(get_window(), current.quality)
			for node: Node in get_tree().root.find_children("*", "WorldEnvironment", true, false):
				_tame(node)
		&"fullscreen":
			get_window().mode = Window.MODE_FULLSCREEN if current.fullscreen else Window.MODE_WINDOWED


## Chi apre una scena non deve ricordarsi della qualità: ogni aria nuova passa di qui.
func _on_node_added(node: Node) -> void:
	if node is WorldEnvironment:
		_tame.call_deferred(node)


func _tame(node: Variant) -> void:
	# La chiamata arriva a fine fotogramma: la scena può essersene già andata.
	if not is_instance_valid(node) or not (node as Node).is_inside_tree():
		return
	var world := node as WorldEnvironment
	if world.environment != null:
		QualityLevel.tame(world.environment, current.quality)
	for lens: CameraAttributes in [world.camera_attributes, _lens_in_use()]:
		if lens != null:
			QualityLevel.tame_lens(lens, current.quality)


func _lens_in_use() -> CameraAttributes:
	var camera: Camera3D = get_viewport().get_camera_3d()
	return camera.attributes if camera != null else null


func _build_filter() -> void:
	_filter.layer = 120
	_filter.visible = false
	_filter_paint.shader = load("res://shaders/ui/color_vision.gdshader")
	var sheet := ColorRect.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.material = _filter_paint
	_filter.add_child(sheet)
	add_child(_filter)
