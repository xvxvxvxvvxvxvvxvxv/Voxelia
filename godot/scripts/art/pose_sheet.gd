class_name PoseSheet
extends Node3D
## Il foglio delle pose: un gesto visto a sei battute diverse, una figura per battuta. Serve a guardare le animazioni senza un video.
## [codeblock]
## node godot/tools/foto.mjs pose --gesto=slash_1,slash_3 --modello=personaggi/eroe
## node godot/tools/foto.mjs pose --gesto=cammina,corre
## node godot/tools/foto.mjs pose --gesto=fa_hammer,fa_guard --modello=personaggi/borin_in_smith   (quello che fa la gente)
## node godot/tools/foto.mjs pose --gesto=charge,whirl --eroe=w:hal:2+c:robe   (l'eroe vestito, scritto come in WardrobeSheet)
## [/codeblock]

const BEATS: Array[float] = [0.0, 0.55, 0.85, 1.0, 1.3, 1.7]
const GAITS: Dictionary[String, float] = {"cammina": 1.8, "corre": 6.0}


func _ready() -> void:
	WorkshopDirection.paint_voxels(true)
	var line := CommandLine.of_game()
	var model: VoxelModel = VoxelModel.named(line.text("modello", "personaggi/eroe"))
	var dressed: String = line.text("eroe", "")
	var row: int = 0
	var gestures: PackedStringArray = line.text("gesto", "slash_1,slash_2,slash_3").split(",", false)
	for gesture: String in gestures:
		for i: int in BEATS.size():
			var figure: VoxelFigure = VoxelFigure.new(model, 3) if dressed.is_empty() else WardrobeSheet.hero(dressed)
			figure.position = Vector3((i - 2.5) * maxf(1.75, model.height), 0.0, (row - (gestures.size() - 1) * 0.5) * 2.3)
			figure.rotation.y = 0.6
			add_child(figure)
			figure.is_armed = true
			_freeze(figure, gesture, i)
		row += 1
	($Sun as Node3D).rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	var camera: Camera3D = $Camera
	var wide: float = maxf(11.5 * maxf(1.0, model.height / 1.75), gestures.size() * 4.0) * 100.0 / line.integer("zoom", 100)
	camera.position = Vector3(0.0, 0.8, 0.0) + Vector3(0.0, 0.45, 1.0).normalized() * wide * 1.2
	camera.look_at(Vector3(0.0, 0.8, 0.0))


func _freeze(figure: VoxelFigure, gesture: String, index: int) -> void:
	figure.set_process(false)
	var steps: int = 60
	if GAITS.has(gesture):
		figure.velocity = figure.global_basis.z * GAITS[gesture]
		steps = 60 + index * 3
	elif gesture.begins_with("fa_"):
		# Un'abitudine: un giro intero diviso in sei.
		figure.is_armed = false
		var habit := StringName(gesture.trim_prefix("fa_"))
		figure.keep_busy(habit)
		steps = roundi(FigureHabits.seconds(habit) * 60.0 * (1.0 + index / 6.0))
	else:
		figure.play(gesture, 1.0, 2.0, true)
		steps = roundi(BEATS[index] * 60.0)
	for i: int in steps:
		figure._animate(1.0 / 60.0)
