class_name CityTour
extends RefCounted
## Il giro della città, la prima volta che si arriva ad Aldoria: sette tappe con un testo, la telecamera che ci va e un segno a terra.

signal stage_changed(index: int)
signal finished

## Ogni tappa resta un po' oltre la sua durata; la telecamera ci arriva in questo tempo.
const LINGER: float = 0.4
const TRAVEL: float = 1.5

## La tappa di adesso; dopo l'ultima è uguale al loro numero.
var index: int = 0

var _time: float = 0.0
var _hero_at: Vector2
var _from: Vector3


func _init(hero_at: Vector2, zoom: float = 1.0) -> void:
	_hero_at = hero_at
	_from = Vector3(hero_at.x, hero_at.y, zoom)


static func count() -> int:
	return GameTables.list("varie", "TOURS").size()


func is_over() -> bool:
	return index >= count()


func title() -> Phrase:
	return Phrase.new(_stage()["ti"])


func text() -> Phrase:
	return Phrase.new(_stage()["tx"])


## Il segno a terra. [constant Vector2.INF] se questa tappa non ne ha.
func mark() -> Vector2:
	var at: Variant = _stage().get("mk")
	return Vector2(at[0], at[1]) if at is Array else Vector2.INF


## Dove guarda la telecamera: x e y in caselle, z l'ingrandimento. L'ultima tappa torna sull'eroe.
func camera() -> Vector3:
	var stage: Dictionary = _stage()
	var target := Vector3(stage["x"] if stage["x"] != null else _hero_at.x, stage["y"] if stage["y"] != null else _hero_at.y, stage["z"])
	return _from.lerp(target, smoothstep(0.0, TRAVEL, _time))


func step(delta: float) -> void:
	if is_over():
		return
	_time += delta
	if _time > _stage()["d"] + LINGER:
		next()


## «Avanti»: passa subito alla tappa dopo.
func next() -> void:
	if is_over():
		return
	_from = camera()
	_time = 0.0
	index += 1
	if is_over():
		finished.emit()
	else:
		stage_changed.emit(index)


func skip() -> void:
	if not is_over():
		index = count()
		finished.emit()


func _stage() -> Dictionary:
	return GameTables.list("varie", "TOURS")[mini(index, count() - 1)]
