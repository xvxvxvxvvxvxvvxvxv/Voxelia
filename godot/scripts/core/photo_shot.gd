class_name PhotoShot
extends RefCounted
## Una foto da fare: quale scena aprire e come prepararla.

var scene_path: String
## Proprietà da impostare sulla radice della scena prima di aggiungerla all'albero.
var setup: Dictionary[StringName, Variant]


func _init(path: String, properties: Dictionary[StringName, Variant] = {}) -> void:
	scene_path = path
	setup = properties
