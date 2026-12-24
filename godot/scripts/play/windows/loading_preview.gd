class_name LoadingPreview
extends CanvasLayer
## La schermata di caricamento da fotografare, ferma a metà di un lavoro vero: montare i luoghi del prologo.

const FAR: int = 9

var _stage: FilmStage


func _ready() -> void:
	var stack := WindowStack.new()
	add_child(stack)
	_stage = FilmStage.new(Films.of(Films.PROLOGUE), Journey.newborn("Lyra", {}, 1))
	var screen := LoadingScreen.new(Phrase.new("Aldoria"), Phrase.new("Il Regno Perduto"))
	screen.stop_after = FAR
	screen._first_tip = 1
	stack.open(screen)
	screen.run(_stage.works(), _stage.work_names())


func _exit_tree() -> void:
	_stage.give_back_materials()
	_stage.free()
