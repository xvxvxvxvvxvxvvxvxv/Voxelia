class_name Gallery
extends Node3D
## L'aspetto del gioco dal vivo, su una piazza e un dungeon veri. T cambia luogo.
## La camera si gira trascinando con il tasto destro e si avvicina con la rotella.

@export var place: StringName = ArtStage.TOWN
@export var bag_open: bool = false

var stage: ArtStage
var interface: ArtInterface
var _direction := WorkshopDirection.new()


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	_open_place()
	remove_from_group(PhotoMode.BUSY_GROUP)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		if key.keycode == KEY_T:
			var places: Array[StringName] = [ArtStage.TOWN, ArtStage.DUNGEON, ArtStage.FOREST]
			place = places[(places.find(place) + 1) % places.size()]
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
	if interface != null:
		interface.free()
	stage.undress()
	_direction.dress(stage)
	var sheet: HeroSheet = HeroSheet.sample()
	stage.hero.wear(sheet.backpack)
	# Per fotografare i tasti del controller: --dispositivo=controller
	if CommandLine.of_game().text("dispositivo") == "controller":
		InputDevice.current = InputDevice.Kind.GAMEPAD
	if not CommandLine.of_game().has("senza-interfaccia"):
		interface = _direction.interface(sheet, stage)
		interface.bag_open = bag_open
		add_child(interface)
	# Per guardare da vicino mentre si lavora: --larghezza=6 sono sei metri da un lato all'altro, --casella=7x2 il punto (se manca, l'eroe).
	var wide: int = CommandLine.of_game().integer("larghezza", 0)
	if wide > 0:
		var point: Vector3 = stage.hero.position
		if CommandLine.of_game().has("casella"):
			var cell: Vector2i = CommandLine.of_game().size("casella", Vector2i.ZERO)
			point = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5) * VoxelModel.TILE
		stage.camera.go_to(point + Vector3.UP * 0.9, stage.camera.yaw, stage.camera.pitch, wide, Vector2.ZERO, true)
