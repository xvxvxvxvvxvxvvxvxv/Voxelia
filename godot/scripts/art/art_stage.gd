class_name ArtStage
extends Node3D
## Il palco delle tre direzioni artistiche: lo stesso mondo, lo stesso eroe, la stessa inquadratura di partenza.
## Ogni direzione lo veste a modo suo: luce, aria, obiettivo, materia.

const TOWN: StringName = &"town"
const DUNGEON: StringName = &"dungeon"
## Il giro della Tana che ha l'accampamento più ricco: scelto guardando i primi sessanta.
const DUNGEON_RUN: int = 6

var place: StringName = TOWN
var world := Node3D.new()
## Quello che aggiunge una direzione: si butta quando si passa a un'altra.
var extras := Node3D.new()
var camera := OrbitCamera.new()
var sun := DirectionalLight3D.new()
var air := WorldEnvironment.new()
var hero: VoxelFigure
## Il punto che si guarda, in metri.
var focus := Vector3.ZERO
## Dove manda la missione: ci punta la bussola.
var goal := Vector3.ZERO
## La misura della mappa, in metri.
var extent: float = 0.0
var _lights: Array[Array] = []


func _init(which: StringName) -> void:
	place = which


func _ready() -> void:
	add_child(world)
	add_child(extras)
	add_child(sun)
	add_child(air)
	add_child(camera)
	if place == TOWN:
		_build_town()
	else:
		_build_dungeon()
	camera.focus = focus


func _build_town() -> void:
	var zone: ZoneData = ZoneData.from_file("town")
	var builder := ZoneBuilder.new(zone)
	builder.build(world)
	_lights = builder.lights
	extent = zone.grid.size * VoxelModel.TILE
	focus = _tile(36.0, 38.4)
	goal = _tile(8.5, 12.5)
	_add_hero(_tile(37.4, 42.3), 0.45)


func _build_dungeon() -> void:
	var plan: DungeonFloor = DungeonGenerator.new(DungeonData.from_tables("tana")).generate(1, DUNGEON_RUN)
	var builder := DungeonBuilder.new(plan)
	builder.build(world)
	_lights = builder.lights
	extent = plan.grid.size * VoxelModel.TILE
	focus = _tile(38.2, 31.4)
	goal = _tile(plan.way_down.x + 0.5, plan.way_down.y + 0.5)
	_add_hero(_tile(38.4, 30.6), 2.5)


func _add_hero(at: Vector3, turn: float) -> void:
	hero = VoxelFigure.new(VoxelModel.named("personaggi/eroe"), 7)
	hero.position = at
	hero.rotation.y = turn
	world.add_child(hero)


static func _tile(x: float, y: float) -> Vector3:
	return Vector3(x * VoxelModel.TILE, 0.0, y * VoxelModel.TILE)


func undress() -> void:
	for child: Node in extras.get_children():
		child.free()
	air.environment = null
	air.camera_attributes = null
	camera.reset()
	camera.focus = focus
	sun.visible = true
	sun.shadow_enabled = true


## Accende le [param count] luci fisse più vicine al punto guardato. Le prime [param with_shadow] fanno ombra.
func light_lamps(count: int, energy: float, reach: float = 1.0, with_shadow: int = 0, saturation: float = 1.0) -> void:
	var near: Array[Array] = _lights.duplicate()
	near.sort_custom(func(a: Array, b: Array) -> bool:
		return (a[0] as Vector3).distance_squared_to(focus) < (b[0] as Vector3).distance_squared_to(focus))
	for i: int in mini(count, near.size()):
		var lamp := OmniLight3D.new()
		var tone: Color = near[i][2]
		tone.s = clampf(tone.s * saturation, 0.0, 1.0)
		lamp.position = near[i][0]
		lamp.omni_range = (near[i][1] as float) * reach
		lamp.light_color = tone
		lamp.light_energy = (near[i][3] as float) * ArtDirection.lit(energy)
		lamp.omni_attenuation = 1.4
		# Nel renderer leggero ogni ombra è un passaggio in più, e si vede il taglio netto.
		lamp.shadow_enabled = i < with_shadow and not ArtDirection.is_light_renderer()
		lamp.light_size = 0.12
		extras.add_child(lamp)
