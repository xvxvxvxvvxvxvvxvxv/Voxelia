class_name FighterView
extends RefCounted
## Il corpo di chi combatte: sta fra il passo di prima e quello di adesso, si gira morbido e lampeggia quando viene colpito.

const TURN_SPEED: float = 16.0

var figure: VoxelFigure
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _turn: float = 0.0
var _flash := Color(1.0, 1.0, 1.0, 0.0)
var _flash_fall: float = 0.0


func _init(body: VoxelFigure, at: Vector2, facing: Vector2) -> void:
	figure = body
	_from = at
	_to = at
	_turn = atan2(facing.x, facing.y)
	figure.position = VoxelModel.spot(at)
	figure.rotation.y = _turn


## Da chiamare dopo ogni passo della battaglia.
func step(at: Vector2) -> void:
	_from = _to
	_to = at


func flash(color: Color, seconds: float) -> void:
	_flash = color
	_flash_fall = color.a / seconds


## [param between] dice a che punto si è fra gli ultimi due passi, [param velocity] è in caselle al secondo.
func show(between: float, facing: Vector2, velocity: Vector2, delta: float) -> void:
	figure.position = VoxelModel.spot(_from.lerp(_to, between))
	_turn = lerp_angle(_turn, atan2(facing.x, facing.y), 1.0 - exp(-TURN_SPEED * delta))
	figure.rotation.y = _turn
	figure.velocity = VoxelModel.spot(velocity)
	if _flash_fall > 0.0:
		_flash.a = maxf(0.0, _flash.a - _flash_fall * delta)
		if _flash.a <= 0.0:
			_flash_fall = 0.0
		figure.flash(_flash)


## Il punto dove lo si colpisce: a mezza altezza.
func chest() -> Vector3:
	return figure.position + Vector3.UP * figure.height() * 0.55


func top() -> Vector3:
	return figure.position + Vector3.UP * figure.height()
