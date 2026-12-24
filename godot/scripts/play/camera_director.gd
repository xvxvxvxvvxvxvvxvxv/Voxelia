class_name CameraDirector
extends Node
## Chi muove la telecamera durante il gioco: segue l'eroe, guarda un po' avanti, si allarga e tiene tutto a fuoco quando si combatte.
## Due viste: il plastico dall'alto e, con B, da dietro l'eroe.

enum View { DIORAMA, BEHIND }

const STICK_SPEED := Vector2(150.0, 70.0)
const DRAG_SPEED: float = 0.25
## Da dietro: obiettivo largo, inclinazione e distanza dell'originale (57°, 35,5°, 13 m) un po' più basse e vicine.
const BEHIND_ANGLE: float = 72.0
const BEHIND_PITCH: float = 24.0
const BEHIND_SPAN: float = 9.5
## Quanto guarda avanti chi cammina, in secondi di strada.
const AHEAD: float = 0.28
## Entro quante caselle un nemico in allarme allarga l'inquadratura.
const FIGHT_NEAR: float = 9.0

var view: View = View.DIORAMA
## Con lo zaino aperto l'inquadratura è di un altro.
var is_held: bool = false:
	set(value):
		if is_held and not value:
			_camera.lens_angle = BEHIND_ANGLE if view == View.BEHIND else _camera.home_angle()
		is_held = value
		if value:
			_camera.lens_angle = _camera.home_angle()
		_grab_mouse()
## In una stanza il punto guardato resta al centro, e segue l'eroe solo per questa parte: 1 è seguirlo del tutto.
var pull: float = 1.0
var middle := Vector3.ZERO
var _camera: OrbitCamera
var _battle: Battle
var _diorama := Vector3.ZERO
var _behind := Vector3(0.0, BEHIND_PITCH, BEHIND_SPAN)
var _yaw: float = 0.0
var _pitch: float = 0.0
var _span: float = 0.0
var _fight: float = 0.0


func _init(camera: OrbitCamera, battle: Battle) -> void:
	_camera = camera
	_battle = battle
	_diorama = camera.home()
	_yaw = _diorama.x
	_pitch = _diorama.y
	_span = _diorama.z


func toggle_view() -> void:
	if view == View.DIORAMA:
		_diorama = Vector3(_yaw, _pitch, _span)
		view = View.BEHIND
		var facing: Vector2 = _battle.hero.facing
		_yaw = rad_to_deg(atan2(-facing.x, -facing.y))
		_pitch = _behind.y
		_span = _behind.z
	else:
		_behind = Vector3(_yaw, _pitch, _span)
		view = View.DIORAMA
		_yaw = _diorama.x
		_pitch = _diorama.y
		_span = _diorama.z
	_camera.lens_angle = BEHIND_ANGLE if view == View.BEHIND else _camera.home_angle()
	# Il giro più corto: senza, la telecamera farebbe il giro del mondo.
	_yaw = _camera.yaw + wrapf(_yaw - _camera.yaw, -180.0, 180.0)
	_grab_mouse()


func _grab_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if view == View.BEHIND and not is_held else Input.MOUSE_MODE_VISIBLE


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if is_held:
		return
	var motion := event as InputEventMouseMotion
	if motion != null and (motion.button_mask & MOUSE_BUTTON_MASK_RIGHT or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED):
		_turn(motion.relative * DRAG_SPEED * (1.0 if view == View.DIORAMA else 0.6))
	elif event.is_action_pressed(&"zoom_in"):
		_zoom(0.88)
	elif event.is_action_pressed(&"zoom_out"):
		_zoom(1.14)
	elif event.is_action_pressed(&"toggle_view"):
		toggle_view()
	else:
		return
	get_viewport().set_input_as_handled()


func _turn(amount: Vector2) -> void:
	_yaw -= amount.x
	var low: float = 24.0 if view == View.DIORAMA else 4.0
	_pitch = clampf(_pitch + amount.y, low, OrbitCamera.MAX_PITCH)


func _zoom(factor: float) -> void:
	var normal: float = _camera.home().z if view == View.DIORAMA else BEHIND_SPAN
	_span = clampf(_span * factor, normal * 0.5, normal * (1.9 if view == View.DIORAMA else 1.7))


## Una spinta della visuale nella direzione del colpo, in metri: torna da sola.
func kick(direction: Vector2, metres: float) -> void:
	_camera.kick(Vector3(direction.x, 0.0, direction.y) * metres * _nearness())


func shake(strength: float) -> void:
	_camera.shake(strength * _nearness())


## Da vicino lo stesso scossone si vede di più.
func _nearness() -> float:
	return _camera.span / maxf(1.0, _camera.home().z)


## [param real] sono secondi veri: la telecamera non si ferma con i colpi.
func follow(real: float, hero: Vector3) -> void:
	if is_held:
		return
	var stick: Vector2 = Input.get_vector(&"camera_left", &"camera_right", &"camera_up", &"camera_down")
	if stick != Vector2.ZERO:
		_turn(Vector2(-stick.x, stick.y) * STICK_SPEED * -real * Vector2(1.0, -1.0))
	var fighter: HeroFighter = _battle.hero
	var enemies := Vector2.ZERO
	var count: int = 0
	for foe: Foe in _battle.foes:
		if foe.is_alert and foe.at.distance_to(fighter.at) < FIGHT_NEAR:
			enemies += foe.at - fighter.at
			count += 1
	_fight = move_toward(_fight, 1.0 if count > 0 else 0.0, real * 1.6)
	var ahead: Vector2 = fighter.velocity.limit_length(6.0) * AHEAD
	if count > 0:
		ahead += (enemies / count) * 0.22
	if view == View.BEHIND:
		ahead *= 0.35
		if fighter.lock != null:
			var to: Vector2 = fighter.lock.at - fighter.at
			_yaw += wrapf(rad_to_deg(atan2(-to.x, -to.y)) - _yaw, -180.0, 180.0) * (1.0 - exp(-5.0 * real))
	var rise: float = 0.9 if view == View.DIORAMA else 1.35
	var wide: float = _span * (1.0 + 0.1 * smoothstep(0.0, 1.0, _fight))
	_camera.sharp = lerpf(1.0, 3.2, clampf(maxf(_fight, fighter.velocity.length() / 3.0), 0.0, 1.0)) if view == View.DIORAMA else 8.0
	var looked: Vector3 = hero + Vector3(ahead.x, 0.0, ahead.y) * VoxelModel.TILE + Vector3.UP * rise
	if pull < 1.0 and view == View.DIORAMA:
		looked = middle.lerp(looked, pull)
	_camera.go_to(looked, _yaw, _pitch, wide, Vector2.ZERO)
