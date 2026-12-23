class_name Main
extends Node
## Il primo nodo del gioco: legge la riga di comando e apre la schermata giusta.

const FIRST_SCREEN: String = "res://scenes/ui/foundation_screen.tscn"

## La schermata aperta in questo momento.
var current_screen: Node


func _ready() -> void:
	var line := CommandLine.of_game()
	if line.has("lingua"):
		Settings.current.language = line.text("lingua")
	if line.has("foto"):
		var photo := PhotoMode.new()
		current_screen = photo
		add_child(photo)
		photo.run(line)
		return
	open(FIRST_SCREEN)


func open(scene_path: String) -> void:
	if current_screen != null:
		current_screen.queue_free()
	var packed: PackedScene = load(scene_path)
	current_screen = packed.instantiate()
	add_child(current_screen)
