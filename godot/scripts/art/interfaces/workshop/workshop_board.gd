class_name WorkshopBoard
extends SubViewport
## La vita e la fatica in cubetti di legno, il livello su un disco d'ottone, le mosse su quattro gettoni intarsiati.

const CUBES: int = 10
const STEP: float = 1.12
const LIFE_Z: float = -0.62
const STAMINA_Z: float = 0.98
const TOKEN: float = 2.5
const TOKENS_X: float = 4.4

var camera := Camera3D.new()
var _bars := Node3D.new()
var _tokens: Dictionary[StringName, Node3D] = {}


func _init(measure: Vector2i) -> void:
	size = measure
	transparent_bg = true
	WorkshopCraft.light_up(self)
	var birch: ShaderMaterial = WorkshopCraft.wood()
	var dark: ShaderMaterial = WorkshopCraft.wood(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK)
	# La riga dei cubetti: un'asse scura con due sponde chiare.
	var wide: float = CUBES * STEP + 0.5
	var middle: float = _cube_x(0) + (CUBES - 1) * STEP * 0.5
	add_child(WorkshopCraft.block(Vector3(wide, 0.3, 3.3), Vector3(middle, -0.35, 0.15), dark))
	for z: float in [-1.55, 0.42, 1.72]:
		add_child(WorkshopCraft.block(Vector3(wide, 0.62, 0.3), Vector3(middle, -0.05, z), birch))
	for side: float in [-1.0, 1.0]:
		add_child(WorkshopCraft.block(Vector3(0.36, 0.78, 3.6), Vector3(middle + side * (wide * 0.5 + 0.12), -0.02, 0.09), birch))
	add_child(_bars)
	var disc := MeshInstance3D.new()
	var round := CylinderMesh.new()
	round.top_radius = 1.62
	round.bottom_radius = 1.72
	round.height = 0.42
	round.radial_segments = 48
	disc.mesh = round
	disc.material_override = WorkshopCraft.brass()
	disc.position = level_spot()
	add_child(disc)
	for i: int in ArtInterface.SKILLS.size():
		_add_token(ArtInterface.SKILLS[i], Vector3(TOKENS_X + i * (TOKEN + 0.4), 0.0, 0.1))
	# Senza prospettiva: la riga è larga cinque volte la sua altezza e ai lati i pezzi verrebbero storti.
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 6.2
	var tilt: float = deg_to_rad(36.0)
	add_child(camera)
	camera.position = Vector3(0.0, cos(tilt), sin(tilt)) * 40.0
	camera.rotation = Vector3(-PI * 0.5 + tilt, 0.0, 0.0)


static func _cube_x(index: int) -> float:
	return -9.3 + index * STEP


static func level_spot() -> Vector3:
	return Vector3(-12.45, -0.2, 0.1)


func _add_token(skill: StringName, at: Vector3) -> void:
	const TONES: Dictionary[StringName, Color] = {&"attack": WorkshopCraft.RED, &"lunge": WorkshopCraft.BLUE, &"dodge": Color("b8691f"), &"potion": Color("4f8a5b")}
	var token := Node3D.new()
	token.position = at
	token.add_child(WorkshopCraft.block(Vector3(TOKEN, 0.6, TOKEN), Vector3.ZERO, WorkshopCraft.wood(), 0.14))
	token.add_child(WorkshopCraft.block(Vector3(TOKEN - 0.5, 0.12, TOKEN - 0.5), Vector3(0.0, 0.3, 0.0), WorkshopCraft.painted(TONES[skill]), 0.04))
	var icon: Node3D = WorkshopCraft.inlay(skill, TOKEN - 0.85, 0.16, WorkshopCraft.painted(WorkshopCraft.CHALK), WorkshopCraft.painted(Color("d8c9a8")))
	icon.position.y = 0.36
	token.add_child(icon)
	add_child(token)
	_tokens[skill] = token


## Dove finisce sullo schermo un punto del ripiano.
func spot(place: Vector3) -> Vector2:
	return camera.unproject_position(place)


func token_spot(skill: StringName) -> Vector2:
	return spot(_tokens[skill].position + Vector3(0.0, 0.0, TOKEN * 0.5))


func show_bars(life: float, stamina: float) -> void:
	for old: Node in _bars.get_children():
		old.free()
	_add_row(life, LIFE_Z, Vector3(0.98, 0.98, 1.0), WorkshopCraft.RED)
	_add_row(stamina, STAMINA_Z, Vector3(0.98, 0.5, 0.72), WorkshopCraft.MUSTARD)
	render_target_update_mode = SubViewport.UPDATE_ONCE


## L'ultimo cubetto è segato a misura: si legge anche il decimo di decimo.
func _add_row(part: float, z: float, cube: Vector3, color: Color) -> void:
	var filled: float = clampf(part, 0.0, 1.0) * CUBES
	var paint: ShaderMaterial = WorkshopCraft.painted(color)
	for i: int in ceili(filled):
		var share: float = minf(1.0, filled - i)
		if share < 0.08:
			break
		var wide: float = cube.x * share
		_bars.add_child(WorkshopCraft.block(Vector3(wide, cube.y, cube.z), Vector3(_cube_x(i) - (cube.x - wide) * 0.5, cube.y * 0.5 - 0.2, z), paint, 0.09))
