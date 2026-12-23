class_name FigureMotion
extends RefCounted
## Un gesto: poche pose chiave su un tempo in «battute». 0 è l'inizio, 1 il momento che conta (il colpo tocca, il piede spinge),
## 2 la fine. Quanto dura ogni battuta lo decide chi lo usa: così il disegno segue sempre le regole del combattimento.

const END: float = 2.0

## Come si arriva a una chiave.
enum Ease { SMOOTH, SNAP, FALL, EVEN }

var times: PackedFloat32Array = []
var eases: PackedInt32Array = []
var poses: Array[FigurePose] = []
## Le parti che il gesto comanda; le altre continuano a camminare o a respirare.
var parts: int = 0
var loops: bool = false


## Ogni chiave è [battuta, passaggio, { parte: [giro X, Y, Z, spostamento X, Y, Z] }]. Una parte che manca resta com'era nella chiave prima.
func _init(keys: Array[Array], is_loop: bool = false) -> void:
	loops = is_loop
	for key: Array in keys:
		var pose := FigurePose.new()
		if not poses.is_empty():
			pose.copy_from(poses[-1])
		var moved: Dictionary = key[2]
		for part: FigurePose.Part in moved:
			var v: Array = moved[part]
			pose.turn[part] = Vector3(v[0] as float, v[1] as float, v[2] as float)
			pose.shift[part] = Vector3(v[3] as float, v[4] as float, v[5] as float) if v.size() > 3 else Vector3.ZERO
			parts |= 1 << part
		times.append(key[0] as float)
		eases.append(key[1] as int)
		poses.append(pose)


func sample(beat: float, into: FigurePose) -> void:
	var last: int = times.size() - 1
	var i: int = 0
	while i < last and beat >= times[i + 1]:
		i += 1
	into.copy_from(poses[i])
	if i < last:
		var step: float = (beat - times[i]) / (times[i + 1] - times[i])
		into.blend(poses[i + 1], _eased(clampf(step, 0.0, 1.0), eases[i + 1] as Ease), parts)


static func _eased(x: float, how: Ease) -> float:
	match how:
		Ease.SNAP:
			return 1.0 - pow(1.0 - x, 3.0)
		Ease.FALL:
			return x * x
		Ease.EVEN:
			return x
	return smoothstep(0.0, 1.0, x)
