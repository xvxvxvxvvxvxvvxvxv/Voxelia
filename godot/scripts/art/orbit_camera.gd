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
## L'obiettivo, in gradi. Cambia piano, tenendo ferma la larghezza inquadrata.
var lens_angle: float = 50.0
## Quanto si allunga la zona nitida: 1 è la miniatura, di più quando si combatte.
var sharp: float = 1.0
var _home := Vector3(25.0, 42.0, 26.0)
var _shown_focus := Vector3.ZERO
var _shown_angles := Vector3.ZERO
var _shown_shift := Vector2.ZERO
var _shown_angle: float = 50.0
var _shown_sharp: float = 1.0
var _home_angle: float = 50.0
var _kick := Vector3.ZERO
var _shake: float = 0.0
var _shake_clock: float = 0.0


## Il punto di partenza di una direzione: obiettivo in gradi, giro, alzo, larghezza inquadrata.
func frame(angle: float, around: float, up: float, wide: float) -> void:
	_home_angle = angle
	lens_angle = angle
	keep_aspect = Camera3D.KEEP_WIDTH
	_home = Vector3(around, up, wide)
	go_home(focus, true)


func reset() -> void:
	near = 0.5
	far = 600.0
	lens = null
	shift = Vector2.ZERO
	sharp = 1.0


## Giro, alzo e larghezza di partenza.
func home() -> Vector3:
	return _home


func home_angle() -> float:
	return _home_angle


## Uno strattone in metri: la visuale torna al suo posto da sola.
func kick(amount: Vector3) -> void:
	_kick += amount


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength * Settings.current.shake)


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
	return _shown_angles.z * 0.5 / tan(deg_to_rad(_shown_angle) * 0.5)


func _process(delta: float) -> void:
	# I colpi fermano il mondo, non lo sguardo: qui conta il tempo vero.
	var real: float = minf(delta / maxf(Engine.time_scale, 0.001), 0.1)
	_kick *= exp(-7.7 * real)
	_shake = maxf(0.0, _shake - 2.2 * _shake * real * 3.0 - 0.02 * real)
	_shake_clock += real
	_follow(1.0 - exp(-9.0 * real))


func _follow(amount: float) -> void:
	_shown_focus = _shown_focus.lerp(focus, amount)
	_shown_angles = _shown_angles.lerp(Vector3(yaw, pitch, span), amount)
	_shown_shift = _shown_shift.lerp(shift, amount)
	_shown_angle = lerpf(_shown_angle, lens_angle, amount)
	_shown_sharp = lerpf(_shown_sharp, sharp, amount * 0.4 if amount < 1.0 else 1.0)
	var around: float = deg_to_rad(_shown_angles.x)
	var up: float = deg_to_rad(_shown_angles.y)
	var away: float = distance()
	var window: Vector2 = get_viewport().get_visible_rect().size
	fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(_shown_angle) * 0.5) * maxf(1.0, window.aspect() / FRAMED_FOR)))
	# Il piano vicino segue la distanza: da lontano la profondità deve bastare, da vicino non deve tagliare le spalle.
	near = clampf(away * 0.06, 0.08, 5.0)
	var trembling := Vector3(sin(_shake_clock * 61.0), sin(_shake_clock * 53.0 + 1.0), sin(_shake_clock * 47.0 + 2.0)) * _shake
	var target: Vector3 = _shown_focus + _kick + trembling
	look_at_from_position(target + Vector3(sin(around) * cos(up), sin(up), cos(around) * cos(up)) * away, target)
	h_offset = _shown_shift.x * _shown_angles.z
	v_offset = _shown_shift.y * _shown_angles.z
	if lens != null:
		lens.dof_blur_near_distance = maxf(0.02, away - SHARP_NEAR * _shown_sharp * _shown_angles.z)
		lens.dof_blur_far_distance = away + SHARP_FAR * _shown_sharp * _shown_angles.z
		lens.dof_blur_near_transition = minf(FADE_NEAR * _shown_sharp * _shown_angles.z, away)
		lens.dof_blur_far_transition = FADE_FAR * _shown_sharp * _shown_angles.z
