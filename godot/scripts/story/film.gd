class_name Film
extends RefCounted
## Un filmato pronto da mostrare: le scene in fila. Saltarlo chiude tutto il filmato, non la scena.

## Le strisce nere del cinema: quanta parte dello schermo prende ognuna, e in quanto tempo arrivano.
const BAR: float = 0.085
const BAR_TIME: float = 1.2
## Un filmato alla volta: quello dopo parte dopo questa pausa.
const PAUSE_BETWEEN: float = 0.35

var id: String
var title: Phrase
var music: String = ""
var scenes: Array[FilmScene] = []


func _init(film_id: String, film_title: Phrase, first_music: String) -> void:
	id = film_id
	title = film_title
	music = first_music


func add(scene: FilmScene) -> void:
	scene.starts = length()
	scenes.append(scene)


func length() -> float:
	return scenes[-1].starts + scenes[-1].length if not scenes.is_empty() else 0.0


## La scena che si vede dopo [param time] secondi, −1 a filmato finito. Il suo tempo è [code]time - scene.starts[/code].
func scene_at(time: float) -> int:
	for i: int in scenes.size():
		if time <= scenes[i].starts + scenes[i].length:
			return i
	return -1


func bar(time: float) -> float:
	return BAR * smoothstep(0.0, BAR_TIME, time)
