class_name OrbitCamera
extends Camera3D
## La camera da diorama: gira intorno a un punto, si avvicina e si allontana. Si muove morbida verso i valori chiesti.

const MIN_PITCH: float = 12.0
const MAX_PITCH: float = 78.0

var focus := Vector3.ZERO
var yaw: float = 25.0
var pitch: float = 42.0
## Quanti metri di mondo stanno nella larghezza dello schermo, all'altezza del punto guardato: lo zoom non dipende dall'obiettivo.
var span: float = 26.0
var _home := Vector3(25.0, 42.0, 26.0)
var _shown := Vector4.ZERO


## Il punto di partenza di una direzione: obiettivo in gradi, giro, alzo, larghezza inquadrata.
func frame(lens: float, around: float, up: float, wide: float) -> void:
	fov = lens
	keep_aspect = Camera3D.KEEP_WIDTH
	yaw = around
	pitch = up
	span = wide
	_home = Vector3(around, up, wide)
	_shown = Vector4(yaw, pitch, span, 1.0)
	_place()


func reset() -> void:
	near = 0.5
	far = 600.0
	v_offset = 0.0
	h_offset = 0.0


func orbit(amount: Vector2) -> void:
	yaw -= amount.x
	pitch = clampf(pitch + amount.y, MIN_PITCH, MAX_PITCH)


func zoom(factor: float) -> void:
	span = clampf(span * factor, _home.z * 0.3, _home.z * 5.0)


## La distanza dal punto guardato: più l'obiettivo è lungo, più ci si allontana.
func distance() -> float:
	return _shown.z * 0.5 / tan(deg_to_rad(fov) * 0.5)


func _process(delta: float) -> void:
	_shown = _shown.lerp(Vector4(yaw, pitch, span, 1.0), 1.0 - exp(-12.0 * delta))
	_place()


func _place() -> void:
	var around: float = deg_to_rad(_shown.x)
	var up: float = deg_to_rad(_shown.y)
	var direction := Vector3(sin(around) * cos(up), sin(up), cos(around) * cos(up))
	position = focus + direction * distance()
	look_at_from_position(position, focus)
