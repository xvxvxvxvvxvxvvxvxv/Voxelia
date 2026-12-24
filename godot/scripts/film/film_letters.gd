class_name FilmLetters
extends SubViewport
## Una parola in cubetti di legno che cadono uno sull'altro finché si legge: è il titolo del gioco, fatto come il gioco. Fondo trasparente.

const LENS: float = 18.0
## Quanto dura la caduta di un cubetto, e in quanto tempo partono tutti.
const DROP: float = 0.55
const SPREAD: float = 1.25
const TALL: float = 16.0

var _word: BlockLetters
var _many: MultiMesh
var _homes: Array[Transform3D] = []
var _late: PackedFloat32Array = []


func _init(text: String) -> void:
	WorkshopCraft.light_up(self)
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for node: Node in get_children():
		if node is WorldEnvironment:
			(node as WorldEnvironment).environment.background_mode = Environment.BG_CLEAR_COLOR
	_word = BlockLetters.new(text, 1.0)
	_word.position = Vector3(-_word.width * 0.5, -BlockLetters.ROWS * 0.5, 0.0)
	add_child(_word)
	_many = (_word.get_child(0) as MultiMeshInstance3D).multimesh
	var dice := SeededRandom.from_text(text)
	for i: int in _many.instance_count:
		var home: Transform3D = _many.get_instance_transform(i)
		_homes.append(home)
		# Prima le file in basso, e da sinistra a destra: la parola si costruisce come un muro.
		_late.append((home.origin.x / _word.width * 0.62 + home.origin.y / BlockLetters.ROWS * 0.26 + dice.next() * 0.12) * SPREAD)
	var camera := Camera3D.new()
	camera.fov = LENS
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	add_child(camera)
	camera.position = Vector3(0.0, 3.4, (_word.width + 4.0) * 0.5 / tan(deg_to_rad(LENS * 0.5)))
	camera.rotation.x = -atan(3.4 / camera.position.z)


## Quanto è larga la parola rispetto a quanto è alta l'immagine che la contiene.
func aspect() -> float:
	return (_word.width + 4.0) / TALL


## Da metà immagine al piede delle lettere, in parti della sua altezza: sopra c'è lo spazio per cadere.
func foot() -> float:
	return (BlockLetters.ROWS * 0.5 + 0.6) / TALL


func see(time: float) -> void:
	for i: int in _homes.size():
		var left: float = clampf(1.0 - (time - _late[i]) / DROP, 0.0, 1.0)
		var place: Transform3D = _homes[i]
		if time < _late[i]:
			place.basis = Basis.from_scale(Vector3.ZERO)
		else:
			# Cade, e all'ultimo rimbalza di un niente.
			var bounce: float = 0.12 * sin(minf(1.0, (time - _late[i] - DROP) / 0.22) * PI) if time > _late[i] + DROP else 0.0
			place.origin += Vector3(0.0, 5.0 * left * left + bounce, 2.0 * left)
			place.basis = Basis.from_euler(Vector3(left * 2.0, left * 1.2, 0.0))
		_many.set_instance_transform(i, place)
