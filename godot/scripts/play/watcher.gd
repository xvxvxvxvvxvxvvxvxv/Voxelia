class_name Watcher
extends Node3D
## La figura incappucciata del culto dell'Occhio: una sera, durante il suo capitolo, sta a guardare da lontano. Quando ci si avvicina non
## c'è più. Quando e dove tocca lo dice [method StoryProgress.watcher]. Le cose che il culto lascia da leggere («oggetto») sono nei luoghi
## della tappa 4: qui non si mostrano ancora.

const MODEL: String = "cose/incappucciato"
const FIGURE: String = "figura"
## A quante caselle dall'eroe compare, e sotto quante sparisce.
const AWAY: float = 6.5
const TOO_CLOSE: float = 4.0
const LOOK_AGAIN: float = 1.0
const RISE: float = 1.2
const SMOKE := Color("1d161b")

var journey: Journey
var zone: String
## Dove volano i brandelli quando sparisce. Può mancare.
var chips: ChipCloud
var at: Vector2
var figure: Node3D
var _grid: TileGrid
var _dice: SeededRandom
var _id: String = ""
var _wait: float = 0.3
var _time: float = 0.0


func _init(whose: Journey, where: String, grid: TileGrid, dice: SeededRandom) -> void:
	journey = whose
	zone = where
	_grid = grid
	_dice = dice


func is_here() -> bool:
	return figure != null


## Da chiamare a ogni fotogramma, mentre l'eroe può muoversi.
func step(delta: float, hero_at: Vector2) -> void:
	if figure == null:
		_wait -= delta
		if _wait <= 0.0:
			_wait = LOOK_AGAIN
			_appear(hero_at)
		return
	if at.distance_to(hero_at) < TOO_CLOSE:
		_vanish()
		return
	_time += delta
	figure.scale.y = maxf(0.02, smoothstep(0.0, RISE, _time))
	figure.rotation.y = atan2(hero_at.x - at.x, hero_at.y - at.y)


func _appear(hero_at: Vector2) -> void:
	var id: String = journey.story.watcher(zone, journey.clock.hour())
	if id == "" or not GameTables.list("atto1", "A1CU").any(func(one: Dictionary) -> bool: return one["id"] == id and one["tipo"] == FIGURE):
		return
	var spot: Vector2 = hero_at + Vector2.from_angle(_dice.next() * TAU) * AWAY
	var cell: Vector2i = _grid.free_near(Vector2i(spot.round()))
	# Vicino ai bordi la casella libera può finire addosso all'eroe: si riprova da un'altra parte.
	if cell.x < 0 or ZoneThing.middle(cell).distance_to(hero_at) < TOO_CLOSE + 0.5:
		return
	_id = id
	_time = 0.0
	at = ZoneThing.middle(cell)
	figure = VoxelModel.named(MODEL).build()
	figure.position = VoxelModel.spot(at)
	figure.scale.y = 0.02
	add_child(figure)


func _vanish() -> void:
	if chips != null:
		for height: float in [0.3, 0.8, 1.3]:
			chips.burst(figure.position + Vector3.UP * height, 14, SMOKE, Vector3.UP * 0.9, 0.9, 1.5, 0.25, 0.9)
	figure.queue_free()
	figure = null
	journey.watcher_met(_id)
