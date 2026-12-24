class_name FilmWall
extends FilmEffect
## Il cancello del quartiere vecchio che si chiude, un mattone alla volta, da sinistra a destra e dal basso.

const FROM := Vector2(1.3, 51.5)
const COURSES: int = 11
const BRICK := Vector3(0.5, 0.35, 0.8)
const PER_COURSE: int = 6
const FALL: float = 0.28
## L'originale finiva dopo 7,6 secondi.
const TOTAL: float = 7.6

var _bricks: Array[Node3D] = []
var _spots: PackedVector3Array = []
var _pile: Node3D
var _dust := FilmMotes.new("dust", 3)


func _init() -> void:
	for course: int in COURSES:
		var is_shifted: bool = course % 2 == 1
		# Una fila sì e una no comincia con un mezzo mattone: i giunti non si toccano mai.
		for i: int in PER_COURSE + (1 if is_shifted else 0):
			var brick: Node3D = VoxelModel.named("film/mattone_%d" % ((course * 5 + i * 3) % 4)).build()
			var z: float = (i + 0.5) * BRICK.z
			if is_shifted:
				var is_end: bool = i == 0 or i == PER_COURSE
				brick.scale.z = 0.5 if is_end else 1.0
				z = 0.25 * BRICK.z if i == 0 else PER_COURSE * BRICK.z - 0.25 * BRICK.z if i == PER_COURSE else i * BRICK.z
			add_child(brick)
			_bricks.append(brick)
			_spots.append(Vector3(0.0, course * BRICK.y, z))
	_pile = VoxelModel.named("film/mattoni").build()
	add_child(_pile)
	add_child(_dust)


func see(time: float) -> void:
	position = stage.spot(FROM)
	_pile.position = Vector3(2.4, 0.0, -1.1)
	_pile.rotation.y = 0.4
	for i: int in _bricks.size():
		var lands: float = (i + 1) / float(_bricks.size()) * TOTAL + 0.2
		var left: float = clampf((lands - time) / FALL, 0.0, 1.0)
		_bricks[i].visible = left < 1.0
		_bricks[i].position = _spots[i] + Vector3(0.5 * left, 0.9 * left * left, 0.0)
	_dust.position = Vector3(1.6, 1.6, 2.4)
	_dust.see(time, 0.6)
