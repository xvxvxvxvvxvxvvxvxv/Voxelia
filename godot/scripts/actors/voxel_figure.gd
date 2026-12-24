class_name VoxelFigure
extends Node3D
## Il corpo di un personaggio o di un nemico. Chi lo muove gli dice quanto va veloce ([member velocity]) e quali gesti fa ([method play]);
## qui si decide come: passi lunghi quanto la strada fatta, peso, respiro, sguardo. Le regole del gioco non passano di qui.

## Un piede tocca terra: a questo si attaccano polvere e rumore dei passi.
signal stepped(at: Vector3, strength: float)
signal finished(motion: StringName)

## Da quanto si va così forte che fra un passo e l'altro si vola un po'.
const RUN_SPEED: float = 3.4
## L'altezza dell'anca di chi ha fatto da modello ai gesti: gli spostamenti si adattano a chi è più basso o più alto.
const DRAWN_HIP: float = 0.45
const BLEND_IN: float = 0.07
const BLEND_OUT: float = 0.16

## Metri al secondo, nel mondo.
var velocity := Vector3.ZERO
## Verso dove guarda la testa, in metri, o [constant Vector3.INF] se guarda dove le pare.
var gaze := Vector3.INF
## Con l'arma pronta: il braccio sta avanti anche da fermo.
var is_armed: bool = false
var _nodes: Array[Node3D] = []
var _rest: PackedVector3Array = []
var _hip := Vector3.ZERO
var _leg: float = 0.4
var _height: float = 1.6
var _seed: int = 0
var _phase: float = 0.0
var _time: float = 0.0
var _stride: float = 0.0
var _gait: float = 0.0
var _lean := Vector2.ZERO
var _look := Vector2.ZERO
var _pose := FigurePose.new()
var _wanted := FigurePose.new()
var _left := FigurePose.new()
var _motion: FigureMotion
var _motion_name: StringName = &""
var _clock: float = 0.0
var _contact: float = 0.0
var _length: float = 0.0
var _is_held: bool = false
## Quanto resta della posa di prima quando un gesto finisce o ne comincia un altro.
var _fade: float = 0.0
var _fade_length: float = 1.0
var _fade_parts: int = 0
## La testa com'è di solito, finché gli occhi sono chiusi.
var _open_head: Mesh


func _init(model: VoxelModel, random_seed: int = 0) -> void:
	_seed = absi(random_seed)
	_phase = (_seed % 628) * 0.01
	_nodes.resize(FigurePose.COUNT)
	_rest.resize(FigurePose.COUNT)
	_height = maxf(model.height, 0.3)
	for name: StringName in model.parts:
		var part: int = maxi(FigurePose.NAMES.find(name), FigurePose.Part.ROOT)
		var node := MeshInstance3D.new()
		node.name = name
		node.mesh = model.parts[name]
		_paint(node)
		_nodes[part] = node
		_rest[part] = model.pivots.get(name, Vector3.ZERO)
		add_child(node)
	_hip = _rest[FigurePose.Part.BODY]
	if has_part(FigurePose.Part.LEG_LEFT):
		_leg = maxf(_rest[FigurePose.Part.LEG_LEFT].y, 0.15)


func _ready() -> void:
	_animate(0.0)


func _process(delta: float) -> void:
	_animate(delta)


func has_part(part: FigurePose.Part) -> bool:
	return _nodes[part] != null


## La mesh di una parte, o niente se il modello non ce l'ha.
func part(which: FigurePose.Part) -> Node3D:
	return _nodes[which]


## Chiude gli occhi o li riapre. Chi non li ha, o porta l'elmo, resta com'è.
func close_eyes(closed: bool) -> void:
	var head := part(FigurePose.Part.HEAD) as MeshInstance3D
	if head == null or closed == (_open_head != null) or not head.mesh is ArrayMesh:
		return
	if closed:
		_open_head = head.mesh
		head.mesh = ClosedEyes.of(head.mesh as ArrayMesh)
	else:
		head.mesh = _open_head
		_open_head = null
	_paint(head)


## Un lampo di colore su tutto il corpo: bianco per chi viene colpito. L'alfa è la forza.
func flash(color: Color) -> void:
	for node: MeshInstance3D in _shown_nodes():
		node.set_instance_shader_parameter(&"flash", color)


## Tutto quello che si vede di questo corpo.
func _shown_nodes() -> Array[MeshInstance3D]:
	var all: Array[MeshInstance3D] = []
	for node: Node3D in _nodes:
		if node != null:
			all.append(node as MeshInstance3D)
	return all


## I corpi usano il materiale dei corpi. Va ridato quando cambia la mesh.
static func _paint(node: MeshInstance3D) -> void:
	if node.mesh == null:
		return
	for surface: int in node.mesh.get_surface_count():
		if node.mesh.surface_get_material(surface) == VoxelLook.solid_material:
			node.set_surface_override_material(surface, VoxelLook.figure_material)


func height() -> float:
	return _height


## Fa un gesto: [param contact] secondi per arrivare al momento che conta, [param length] in tutto.
## Con [param hold] l'ultima posa resta finché non arriva un altro gesto.
func play(motion: StringName, contact: float, length: float, hold: bool = false) -> void:
	_start(motion, FigureMotions.named(motion), BLEND_IN, contact, length, hold)


## Fa e rifà quello che uno fa stando al suo posto ([FigureHabits]). Se quell'abitudine non ha un gesto sta fermo.
func keep_busy(habit: StringName) -> void:
	var gesture: FigureMotion = FigureHabits.named(habit)
	if gesture == null:
		stop()
		return
	var seconds: float = FigureHabits.seconds(habit)
	_start(habit, gesture, BLEND_OUT, seconds * 0.5, seconds, false)
	# Due che fanno lo stesso mestiere non vanno a tempo.
	_clock = seconds * (_seed % 97) / 97.0


func _start(motion: StringName, how: FigureMotion, blend: float, contact: float, length: float, hold: bool) -> void:
	if how == null:
		push_error("gesto sconosciuto: %s" % motion)
		return
	_keep_pose(blend)
	_motion = how
	_motion_name = motion
	_contact = maxf(contact, 0.001)
	_length = maxf(length, _contact + 0.001)
	_is_held = hold
	_clock = 0.0


func stop(blend: float = BLEND_OUT) -> void:
	if _motion != null:
		_keep_pose(blend)
		_motion = null
		_motion_name = &""


func motion() -> StringName:
	return _motion_name


## A che battuta è il gesto in corso: 1 è il momento del colpo.
func beat() -> float:
	if _motion == null:
		return 0.0
	return _clock / _contact if _clock < _contact else 1.0 + (_clock - _contact) / (_length - _contact)


func _keep_pose(blend: float) -> void:
	_left.copy_from(_pose)
	# Un giro completo finisce dove è cominciato: senza, il corpo si srotolerebbe all'indietro.
	for i: int in FigurePose.COUNT:
		_left.turn[i] = Vector3(wrapf(_left.turn[i].x, -180.0, 180.0) if i == FigurePose.Part.ROOT else _left.turn[i].x, wrapf(_left.turn[i].y, -180.0, 180.0), _left.turn[i].z)
	_fade = blend
	_fade_length = blend
	_fade_parts = (1 << FigurePose.COUNT) - 1


func _animate(delta: float) -> void:
	_time += delta
	_pose.clear()
	_stand()
	_walk(delta)
	if _motion != null:
		_gesture(delta)
	if _fade > 0.0:
		_fade -= delta
		_pose.blend(_left, smoothstep(0.0, 1.0, maxf(_fade, 0.0) / _fade_length), _fade_parts)
	_show()


## Fermo ma vivo: respira, sposta il peso, ogni tanto guarda altrove.
func _stand() -> void:
	var breath: float = sin(_time * 1.9 + _phase)
	var weight: float = sin(_time * 0.6 + _phase * 2.0)
	_pose.add(FigurePose.Part.BODY, Vector3(0.0, weight * 2.8, 0.0), Vector3(0.0, breath * 0.008, 0.0))
	var look: Vector2 = _glance_angles()
	_pose.add(FigurePose.Part.HEAD, Vector3(breath * 1.2 + look.x, look.y, 0.0))
	_pose.add(FigurePose.Part.ARM_LEFT, Vector3(-5.0 + weight * 3.0, 0.0, -4.0 - breath))
	if is_armed:
		_pose.add(FigurePose.Part.ARM_RIGHT, Vector3(-20.0 - breath, 0.0, 10.0))
		_pose.add(FigurePose.Part.HELD_RIGHT, Vector3(60.0, 0.0, 0.0))
	else:
		_pose.add(FigurePose.Part.ARM_RIGHT, Vector3(4.0 - weight * 3.0, 0.0, 4.0 + breath))


func _walk(delta: float) -> void:
	var local: Vector3 = global_basis.inverse() * velocity if is_inside_tree() else velocity
	var speed: float = Vector2(local.x, local.z).length()
	_gait = move_toward(_gait, clampf(speed / 0.6, 0.0, 1.0), delta * 9.0)
	_lean = _lean.lerp(Vector2(local.z, local.x) * 2.6, 1.0 - exp(-10.0 * delta))
	if _gait <= 0.001:
		return
	var swing: float = deg_to_rad(lerpf(24.0, 50.0, clampf(speed / (RUN_SPEED * 1.6), 0.0, 1.0)))
	var flight: float = maxf(0.0, speed / RUN_SPEED - 1.0) * 0.9
	# Un ciclo sono due passi: la strada che fanno le gambe, più quella fatta in aria correndo.
	var cycle: float = 4.0 * _leg * sin(swing) * (1.0 + flight)
	var before: float = _stride
	_stride = fposmod(_stride + speed * delta / maxf(cycle, 0.05), 1.0)
	if (before < 0.25 and _stride >= 0.25) or (before < 0.75 and _stride >= 0.75):
		stepped.emit(global_position, clampf(speed / RUN_SPEED, 0.3, 1.5))
	var wave: float = sin(_stride * TAU)
	var angle: float = rad_to_deg(swing) * _gait
	var ahead: float = local.z / maxf(speed, 0.01)
	var aside: float = local.x / maxf(speed, 0.01)
	# La gamba d'appoggio tocca sempre terra: a metà passo è dritta e l'anca sale, alla fine è aperta e l'anca scende. Correndo si aggiunge il volo.
	var push: float = cos(_stride * TAU)
	var hop: float = (_leg * (cos(wave * swing * _gait) - 1.0)) + absf(push) * 0.10 * minf(flight, 1.4) * _gait * (_height / 1.6)
	var lift: float = _leg * 0.22 * _gait
	if not has_part(FigurePose.Part.LEG_LEFT):
		# Chi non ha gambe che si muovono da sole (ratti, lupi) galoppa con tutto il corpo.
		_pose.add(FigurePose.Part.ROOT, Vector3(wave * 5.0 * _gait, 0.0, 0.0), Vector3(0.0, absf(push) * 0.10 * _gait * _height, 0.0))
		return
	_pose.add(FigurePose.Part.LEG_LEFT, Vector3(wave * angle * ahead, 0.0, -wave * angle * aside * 0.7), Vector3(0.0, maxf(0.0, -push) * lift, 0.0))
	_pose.add(FigurePose.Part.LEG_RIGHT, Vector3(-wave * angle * ahead, 0.0, wave * angle * aside * 0.7), Vector3(0.0, maxf(0.0, push) * lift, 0.0))
	_pose.add(FigurePose.Part.ARM_LEFT, Vector3(-wave * angle * 0.8 * ahead, 0.0, -6.0 * _gait))
	_pose.add(FigurePose.Part.ARM_RIGHT, Vector3(wave * angle * (0.3 if is_armed else 0.8) * ahead, 0.0, 4.0 * _gait))
	_pose.add(FigurePose.Part.BODY, Vector3(_lean.x, wave * 7.0 * _gait, -_lean.y * 0.5))
	_pose.add(FigurePose.Part.HEAD, Vector3(-_lean.x * 0.7, -wave * 6.0 * _gait, 0.0))
	_pose.add(FigurePose.Part.ROOT, Vector3.ZERO, Vector3(0.0, hop, 0.0))


func _gesture(delta: float) -> void:
	_clock += delta
	if _clock >= _length:
		if _motion.loops:
			_clock = fposmod(_clock, _length)
		elif _is_held:
			_clock = _length
		else:
			var ended: StringName = _motion_name
			_motion.sample(FigureMotion.END, _wanted)
			_pose.blend(_wanted, 1.0, _motion.parts)
			stop()
			finished.emit(ended)
			return
	_motion.sample(beat(), _wanted)
	_wanted.scale_shifts(_hip.y / DRAWN_HIP if _hip.y > 0.0 else 1.0)
	_pose.blend(_wanted, 1.0, _motion.parts)


## Testa, braccia e quello che tengono seguono il busto; le gambe no.
func _show() -> void:
	var root: Transform3D = _turned(FigurePose.Part.ROOT, _hip)
	if _nodes[FigurePose.Part.ROOT] != null:
		_nodes[FigurePose.Part.ROOT].transform = root
	var body: Transform3D = root * _turned(FigurePose.Part.BODY, _rest[FigurePose.Part.BODY])
	for i: int in range(1, FigurePose.COUNT):
		if _nodes[i] == null:
			continue
		var above: Transform3D = body
		var pivot: Vector3 = _rest[i]
		match i:
			FigurePose.Part.BODY, FigurePose.Part.LEG_LEFT, FigurePose.Part.LEG_RIGHT:
				above = root
			FigurePose.Part.HELD_RIGHT:
				above = body * _turned(FigurePose.Part.ARM_RIGHT, _rest[FigurePose.Part.ARM_RIGHT])
			FigurePose.Part.HELD_LEFT:
				above = body * _turned(FigurePose.Part.ARM_LEFT, _rest[FigurePose.Part.ARM_LEFT])
		_nodes[i].transform = above * _turned(i as FigurePose.Part, pivot) * Transform3D(Basis.IDENTITY, pivot)


## Il giro di una parte intorno al suo perno, scritto nelle misure del modello fermo.
func _turned(part: FigurePose.Part, pivot: Vector3) -> Transform3D:
	var turn: Vector3 = _pose.turn[part] * (PI / 180.0)
	var basis_now: Basis = Basis.from_euler(turn)
	if part >= FigurePose.Part.HELD_RIGHT:
		# Chi impugna fa girare l'arma prima intorno al suo manico (Y), poi col polso (X): così il filo va dalla parte del colpo.
		basis_now = Basis(Vector3.RIGHT, turn.x) * Basis(Vector3.UP, turn.y) * Basis(Vector3.BACK, turn.z)
	return Transform3D(Basis.IDENTITY, pivot + _pose.shift[part]) * Transform3D(basis_now, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -pivot)


func _glance_angles() -> Vector2:
	var wanted := Vector2(0.0, _glance())
	if gaze != Vector3.INF and is_inside_tree():
		var to: Vector3 = to_local(gaze) - Vector3(0.0, _height * 0.8, 0.0)
		wanted = Vector2(clampf(-rad_to_deg(atan2(to.y, Vector2(to.x, to.z).length())), -30.0, 30.0), clampf(rad_to_deg(atan2(to.x, to.z)), -65.0, 65.0))
	_look = _look.lerp(wanted, 0.12)
	return _look


## Ogni quattro secondi circa cambia direzione dello sguardo, con un movimento morbido.
func _glance() -> float:
	var beat_now: float = _time * 0.25 + _phase
	var now: float = (hash(floori(beat_now) + _seed) % 100 - 50) * 0.63
	var before: float = (hash(floori(beat_now) - 1 + _seed) % 100 - 50) * 0.63
	return lerpf(before, now, smoothstep(0.0, 0.25, fposmod(beat_now, 1.0)))
