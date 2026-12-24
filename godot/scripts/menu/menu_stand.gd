class_name MenuStand
extends Node3D
## L'eroe in piedi sul piatto girevole del banco. Gira piano da solo; si volta quando si sceglie il viso o il mantello, e si gira a mano.

enum View { TURNING, FACE, BACK }

## In quanti secondi fa un giro da solo.
const ROUND: float = 15.0
## Quanto resta fermo dove lo si è messo con le mani.
const PATIENCE: float = 4.0
const STICK_SPEED: float = 3.4

## L'eroe vero, con quello che indossa. Nasce la prima volta che serve: il guardaroba si legge dal disco.
var hero: HeroFigure
## Da che parte sta chi guarda, in radianti.
var front: float = 0.0
var view: View = View.TURNING
var _angle: float = 0.0
## Dove lo stanno portando le mani: ci arriva piano, così anche uno scatto dei tasti gira morbido.
var _push: float = 0.0
var _whirl: float = 0.0
var _left_alone: float = PATIENCE
var _clock: float = 0.0


func show_hero(look: Dictionary[StringName, int], backpack: Backpack) -> void:
	if hero == null:
		hero = HeroFigure.new(7)
		add_child(hero)
		_angle = front
	hero.set_look(look)
	hero.wear(backpack)
	hero.show()


func hide_hero() -> void:
	if hero != null:
		hero.hide()


## Cambia solo l'aspetto, con un piccolo sussulto: si capisce che la scelta è arrivata.
func dress(look: Dictionary[StringName, int]) -> void:
	hero.set_look(look)
	var full: Vector3 = hero.scale
	hero.scale = full * Vector3(1.05, 0.95, 1.05)
	create_tween().tween_property(hero, ^"scale", full, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Un giro intero di corsa: si usa quando cambia tutto insieme.
func whirl() -> void:
	_whirl = TAU


## Lo si gira con le mani: per un po' resta come lo si è messo.
func turn_by(radians: float) -> void:
	_push += radians
	_left_alone = 0.0


func _process(delta: float) -> void:
	_clock += delta
	_left_alone += delta
	_whirl *= exp(-5.0 * delta)
	var stick: float = Input.get_axis(&"camera_left", &"camera_right") if hero != null and hero.is_visible_in_tree() else 0.0
	if stick != 0.0:
		turn_by(stick * STICK_SPEED * delta)
	var part: float = _push * (1.0 - exp(-12.0 * delta))
	_push -= part
	_angle += part
	if _left_alone >= PATIENCE:
		if view == View.TURNING:
			_angle += delta * TAU / ROUND
		else:
			var goal: float = front + (PI if view == View.BACK else 0.0) + sin(_clock * 0.7) * 0.3
			_angle = lerp_angle(_angle, goal, 1.0 - exp(-5.0 * delta))
	rotation.y = _angle + _whirl
