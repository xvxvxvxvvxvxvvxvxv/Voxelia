class_name VoxelFigure
extends Node3D
## Un personaggio a voxel in piedi: respira, sposta il peso e ogni tanto guarda altrove.
## Provvisorio: alla tappa 3 lo sostituisce il componente di animazione vero (cammino, attacco, schivata).

var _parts: Dictionary[StringName, Node3D] = {}
var _rest: Dictionary[StringName, Vector3] = {}
var _phase: float = 0.0
var _seed: int = 0
var _time: float = 0.0


func _init(model: VoxelModel, random_seed: int = 0) -> void:
	_seed = absi(random_seed)
	_phase = (_seed % 628) * 0.01
	var built: Node3D = model.build()
	for piece: Node in built.get_children():
		_adopt(piece)
	built.free()


func _adopt(node: Node) -> void:
	node.get_parent().remove_child(node)
	add_child(node)
	var piece := node as Node3D
	_parts[StringName(piece.name)] = piece
	_rest[StringName(piece.name)] = piece.position


## Una parte del corpo («hd», «ar»…), o niente se il modello non ce l'ha.
func part(group: StringName) -> Node3D:
	return _parts.get(group)


func _ready() -> void:
	_pose()


func _process(delta: float) -> void:
	_time += delta
	_pose()


func _pose() -> void:
	var breath: float = sin(_time * 1.9 + _phase)
	var weight: float = sin(_time * 0.6 + _phase * 2.0)
	_move(&"bd", Vector3(0.0, breath * 0.008, 0.0), Vector3(0.0, weight * 0.05, 0.0))
	_move(&"hd", Vector3(0.0, breath * 0.012, 0.0), Vector3(breath * 0.02, _glance(), 0.0))
	_move(&"al", Vector3(0.0, breath * 0.01, 0.0), Vector3(-0.10 + weight * 0.05, 0.0, -0.07 - breath * 0.015))
	_move(&"ar", Vector3(0.0, breath * 0.01, 0.0), Vector3(0.08 - weight * 0.05, 0.0, 0.07 + breath * 0.015))


func _move(part: StringName, shift: Vector3, turn: Vector3) -> void:
	if _parts.has(part):
		_parts[part].position = _rest[part] + shift
		_parts[part].rotation = turn


## Ogni quattro secondi circa cambia direzione dello sguardo, con un movimento morbido.
func _glance() -> float:
	var beat: float = _time * 0.25 + _phase
	var now: float = (hash(floori(beat) + _seed) % 100 - 50) * 0.011
	var before: float = (hash(floori(beat) - 1 + _seed) % 100 - 50) * 0.011
	return lerpf(before, now, smoothstep(0.0, 0.25, fposmod(beat, 1.0)))
