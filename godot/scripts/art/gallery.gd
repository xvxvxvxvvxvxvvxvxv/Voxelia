class_name Gallery
extends Node3D
## Le tre direzioni artistiche dal vivo, sullo stesso mondo. Tasti: 1, 2, 3 cambiano direzione, T cambia luogo.
## La camera si gira trascinando con il tasto destro e si avvicina con la rotella.

@export_range(1, 3) var direction: int = 1
@export var place: StringName = ArtStage.TOWN
@export var bag_open: bool = false

var stage: ArtStage
var _directions: Array[ArtDirection] = [WorkshopDirection.new(), GlassDirection.new(), TapestryDirection.new()]


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	_open_place()
	remove_from_group(PhotoMode.BUSY_GROUP)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		if key.keycode >= KEY_1 and key.keycode <= KEY_3:
			direction = key.keycode - KEY_0
			_dress()
		elif key.keycode == KEY_T:
			place = ArtStage.DUNGEON if place == ArtStage.TOWN else ArtStage.TOWN
			_open_place()
	var motion := event as InputEventMouseMotion
	if motion != null and motion.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		stage.camera.orbit(motion.relative * 0.25)
	if event.is_action_pressed(&"zoom_in"):
		stage.camera.zoom(0.88)
	elif event.is_action_pressed(&"zoom_out"):
		stage.camera.zoom(1.14)


func _open_place() -> void:
	if stage != null:
		remove_child(stage)
		stage.free()
	stage = ArtStage.new(place)
	add_child(stage)
	_dress()


func _dress() -> void:
	stage.undress()
	_directions[direction - 1].dress(stage)
	# Per guardare da vicino mentre si lavora: --larghezza=6 sono sei metri da un lato all'altro.
	var wide: int = CommandLine.of_game().integer("larghezza", 0)
	if wide > 0:
		stage.camera.focus = stage.hero.position + Vector3.UP * 0.9
		stage.camera.span = wide
