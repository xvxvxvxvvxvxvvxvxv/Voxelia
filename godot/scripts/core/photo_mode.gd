class_name PhotoMode
extends Node
## Apre una scena con la finestra vera, aspetta che sia pronta, salva un'immagine ed esce.
## Si usa con «node godot/tools/foto.mjs nome» oppure a mano:
## [codeblock]
## godot --path godot -- --foto=piazza,zaino --cartella=C:/foto --dimensioni=1920x1080 --lingua=it
## [/codeblock]
## Una scena che sta ancora caricando mette un nodo nel gruppo «busy»: la foto aspetta che si svuoti.

const BUSY_GROUP: StringName = &"busy"
const DEFAULT_WAIT_FRAMES: int = 45
const LOADING_TIMEOUT_SEC: float = 120.0
const DEFAULT_FOLDER: String = "user://foto"

var _failed: bool = false


func run(line: CommandLine) -> void:
	var folder: String = line.text("cartella", ProjectSettings.globalize_path(DEFAULT_FOLDER))
	DirAccess.make_dir_recursive_absolute(folder)
	# Le preferenze cambiate per una foto non sono quelle di chi gioca.
	Settings.path = "user://impostazioni_foto.cfg"
	Game.pauses_alone = false
	get_window().size = line.size("dimensioni", get_window().size)
	if line.has("qualita"):
		Settings.current.quality = line.integer("qualita", 2) as PlayerSettings.Quality
	if line.has("scritte"):
		Settings.current.text_scale = float(line.text("scritte"))
	if line.has("visione"):
		Settings.current.color_vision = line.integer("visione", 0) as PlayerSettings.ColorVision
	for shot_name: String in line.text("foto").split(",", false):
		await _take(shot_name, folder, line.integer("attesa", DEFAULT_WAIT_FRAMES), line.integer("misura", 0))
	get_tree().quit(1 if _failed else 0)


static func output_path(folder: String, shot_name: String) -> String:
	return folder.path_join(shot_name + ".png")


## Un'immagine tutta dello stesso colore vuol dire che il motore non ha disegnato niente.
static func is_blank(image: Image) -> bool:
	var small: Image = image.duplicate()
	small.convert(Image.FORMAT_RGB8)
	small.resize(32, 32, Image.INTERPOLATE_TRILINEAR)
	var first: Color = small.get_pixel(0, 0)
	for y: int in 32:
		for x: int in 32:
			var pixel: Color = small.get_pixel(x, y)
			if absf(pixel.r - first.r) + absf(pixel.g - first.g) + absf(pixel.b - first.b) > 0.02:
				return false
	return true


func _take(shot_name: String, folder: String, wait_frames: int, measured_seconds: int) -> void:
	var shot: PhotoShot = PhotoCatalog.shot(shot_name)
	if shot == null:
		_failed = true
		return
	var packed: PackedScene = load(shot.scene_path)
	var scene: Node = packed.instantiate()
	for property: StringName in shot.setup:
		scene.set(property, shot.setup[property])
	add_child(scene)
	await _wait_until_loaded(shot_name)
	for i: int in wait_frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var path: String = output_path(folder, shot_name)
	if is_blank(image):
		push_error("la foto «%s» è vuota" % shot_name)
		_failed = true
	elif image.save_png(path) != OK:
		push_error("non riesco a salvare «%s»" % path)
		_failed = true
	else:
		print("FOTO %s %dx%d %s" % [shot_name, image.get_width(), image.get_height(), path])
	if measured_seconds > 0:
		var meter := FrameMeter.new()
		add_child(meter)
		await meter.measure(shot_name, measured_seconds)
		meter.free()
	remove_child(scene)
	scene.free()
	await get_tree().process_frame


func _wait_until_loaded(shot_name: String) -> void:
	var started: int = Time.get_ticks_msec()
	await get_tree().process_frame
	while get_tree().has_group(BUSY_GROUP) and not get_tree().get_nodes_in_group(BUSY_GROUP).is_empty():
		if Time.get_ticks_msec() - started > LOADING_TIMEOUT_SEC * 1000.0:
			push_error("la foto «%s» aspetta un caricamento che non finisce" % shot_name)
			_failed = true
			return
		await get_tree().process_frame
