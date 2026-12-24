class_name FilmDrift
extends FilmEffect
## Quello che galleggia nell'aria intorno a dove si guarda.

var _motes: FilmMotes


func _init(kind: String) -> void:
	_motes = FilmMotes.new(kind)
	add_child(_motes)


func see(time: float) -> void:
	# La scatola segue il punto guardato a scatti di mezzo metro: i granelli non sembrano attaccati alla telecamera.
	_motes.position = (stage.camera.focus * 2.0).round() * 0.5 + Vector3.UP * 1.2
	_motes.see(time + 20.0)
