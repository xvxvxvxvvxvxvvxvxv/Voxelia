class_name HeroControls
extends Node
## Dai tasti, dal mouse e dalle levette alle intenzioni dell'eroe. Le direzioni sono quelle dello schermo.

## Sotto questa spinta la levetta è ferma.
const DEAD_ZONE: float = 0.2

## Vuole usare quello che ha davanti.
signal interact_wanted

var hero: HeroFighter
var camera: OrbitCamera
var is_enabled: bool = true:
	set(value):
		if is_enabled and not value and hero != null:
			let_go()
		is_enabled = value


func _init(fighter: HeroFighter, view: OrbitCamera) -> void:
	hero = fighter
	camera = view


## Una direzione dello schermo (destra x, giù y) portata sul terreno, in caselle, con la telecamera girata di [param yaw] gradi.
static func on_ground(stick: Vector2, yaw: float) -> Vector2:
	var around: float = deg_to_rad(yaw)
	return Vector2(cos(around), -sin(around)) * stick.x + Vector2(sin(around), cos(around)) * stick.y


## Dove punta il mouse sul terreno, in caselle, o [constant Vector2.INF] se guarda il cielo.
static func pointed(view: Camera3D, cursor: Vector2) -> Vector2:
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(view.project_ray_origin(cursor), view.project_ray_normal(cursor))
	if hit == null:
		return Vector2.INF
	var at: Vector3 = hit
	return Vector2(at.x, at.z) / VoxelModel.TILE


## Lascia tutti i tasti: si apre una finestra, o l'eroe cade.
func let_go() -> void:
	hero.walk = Vector2.ZERO
	hero.wants_run = false
	hero.charge = 0.0
	hero.charging_since = -1.0
	hero.release_attack()


func _process(_delta: float) -> void:
	if not is_enabled:
		return
	hero.walk = on_ground(Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", DEAD_ZONE), camera.yaw)
	hero.wants_run = Input.is_action_pressed(&"dodge")


func _unhandled_input(event: InputEvent) -> void:
	if not is_enabled or event.is_echo():
		return
	if event.is_action_pressed(&"attack"):
		_aim(event)
		hero.press_attack()
	elif event.is_action_released(&"attack"):
		if hero.is_charging():
			_aim(event)
		hero.release_attack()
	elif event.is_action_pressed(&"dodge"):
		hero.press_dodge()
	elif event.is_action_pressed(&"lunge"):
		hero.lunge()
	elif event.is_action_pressed(&"potion"):
		hero.drink()
	elif event.is_action_pressed(&"interact"):
		interact_wanted.emit()
	elif event.is_action_pressed(&"lock_target"):
		hero.lock_next()
	else:
		return
	get_viewport().set_input_as_handled()


## Col mouse si colpisce verso il cursore, con la levetta verso dove si spinge. Da tastiera decide lo sguardo dell'eroe.
func _aim(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		var at: Vector2 = pointed(camera, click.position)
		if at != Vector2.INF and not at.is_equal_approx(hero.at):
			hero.aim_at(at - hero.at)
	elif click != null:
		hero.aim_at(on_ground(Vector2.UP, camera.yaw))
	elif hero.walk != Vector2.ZERO:
		hero.aim_at(hero.walk)
