class_name OrbitCamera
extends Camera3D
## La camera da diorama: gira intorno a un punto, si avvicina e si allontana. Si muove morbida verso i valori chiesti.

const MIN_PITCH: float = 12.0
const MAX_PITCH: float = 78.0
## Le inquadrature sono decise in 16:9. Una finestra più larga mostra più mondo ai lati, senza tagliare sopra e sotto.
const FRAMED_FOR: float = 16.0 / 9.0
## Quanto resta a fuoco davanti e dietro al punto guardato, e quanto è lunga la sfumatura: in parti della larghezza inquadrata.
const SHARP_NEAR: float = 0.17
const SHARP_FAR: float = 0.19
const FADE_NEAR: float = 0.33
const FADE_FAR: float = 0.52

var focus := Vector3.ZERO
var yaw: float = 25.0
var pitch: float = 42.0
## Quanti metri di mondo stanno nella larghezza dello schermo, all'altezza del punto guardato: lo zoom non dipende dall'obiettivo.
var span: float = 26.0
## Di quanto si sposta di lato il punto guardato, in parti dello schermo: serve quando un pannello ne copre una metà.
var shift := Vector2.ZERO
## L'obiettivo a fuoco corto, se la direzione ne usa uno: la distanza di fuoco segue la telecamera.
var lens: CameraAttributesPractical
var _angle: float = 50.0
var _home := Vector3(25.0, 42.0, 26.0)
var _shown_focus := Vector3.ZERO
var _shown_angles := Vector3.ZERO
var _shown_shift := Vector2.ZERO


## Il punto di partenza di una direzione: obiettivo in gradi, giro, alzo, larghezza inquadrata.
func frame(angle: float, around: float, up: float, wide: float) -> void:
	_angle = angle
	keep_aspect = Camera3D.KEEP_WIDTH
	_home = Vector3(around, up, wide)
	go_home(focus, true)


func reset() -> void:
	near = 0.5
	far = 600.0
	lens = null
	shift = Vector2.ZERO


func go_to(point: Vector3, around: float, up: float, wide: float, sideways: Vector2 = Vector2.ZERO, at_once: bool = false) -> void:
	focus = point
	yaw = around
	pitch = up
	span = wide
	shift = sideways
	if at_once:
		_follow(1.0)


func go_home(point: Vector3, at_once: bool = false) -> void:
	go_to(point, _home.x, _home.y, _home.z, Vector2.ZERO, at_once)


func orbit(amount: Vector2) -> void:
	yaw -= amount.x
	pitch = clampf(pitch + amount.y, MIN_PITCH, MAX_PITCH)


func zoom(factor: float) -> void:
	span = clampf(span * factor, _home.z * 0.3, _home.z * 5.0)


## La distanza dal punto guardato: più l'obiettivo è lungo, più ci si allontana.
func distance() -> float:
	return _shown_angles.z * 0.5 / tan(deg_to_rad(_angle) * 0.5)


func _process(delta: float) -> void:
	_follow(1.0 - exp(-9.0 * delta))


func _follow(amount: float) -> void:
	_shown_focus = _shown_focus.lerp(focus, amount)
	_shown_angles = _shown_angles.lerp(Vector3(yaw, pitch, span), amount)
	_shown_shift = _shown_shift.lerp(shift, amount)
	var around: float = deg_to_rad(_shown_angles.x)
	var up: float = deg_to_rad(_shown_angles.y)
	var away: float = distance()
	var window: Vector2 = get_viewport().get_visible_rect().size
	fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(_angle) * 0.5) * maxf(1.0, window.aspect() / FRAMED_FOR)))
	look_at_from_position(_shown_focus + Vector3(sin(around) * cos(up), sin(up), cos(around) * cos(up)) * away, _shown_focus)
	h_offset = _shown_shift.x * _shown_angles.z
	v_offset = _shown_shift.y * _shown_angles.z
	if lens != null:
		lens.dof_blur_near_distance = away - SHARP_NEAR * _shown_angles.z
		lens.dof_blur_far_distance = away + SHARP_FAR * _shown_angles.z
		lens.dof_blur_near_transition = FADE_NEAR * _shown_angles.z
		lens.dof_blur_far_transition = FADE_FAR * _shown_angles.z
