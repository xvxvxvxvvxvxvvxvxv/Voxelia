class_name ArtStage
extends Node3D
## Il palco su cui si prova l'aspetto del gioco: un luogo, l'eroe, l'inquadratura di partenza. Luce, aria e materia le mette [ArtDirection].

const TOWN: StringName = &"town"
const DUNGEON: StringName = &"dungeon"
const FOREST: StringName = &"forest"
## Il giro della Tana che ha l'accampamento più ricco: scelto guardando i primi sessanta.
const DUNGEON_RUN: int = 6

var place: StringName = TOWN
## Per giocarci: la zona scelta, senza figure ferme. Vuota se il palco serve solo a guardare.
var live_zone: String = ""
var plan: DungeonFloor
var zone: ZoneData
var world := Node3D.new()
## Quello che aggiunge una direzione: si butta quando si passa a un'altra.
var extras := Node3D.new()
var camera := OrbitCamera.new()
var sun := DirectionalLight3D.new()
var air := WorldEnvironment.new()
var hero: HeroFigure
## Il punto che si guarda, in metri.
var focus := Vector3.ZERO
## Dove manda la missione: ci punta la bussola.
var goal := Vector3.ZERO
## La misura della mappa, in metri.
var extent: float = 0.0
## La luce della stanza, se il luogo è un interno; null all'aperto e nel dungeon.
var room: RoomLight
## La luce del dungeon, se il luogo è un piano; null altrove.
var cave: DungeonLight
## La pianta di un interno, in metri: ci sta sotto la base di legno.
var footprint := Rect2()
## Quanto sono alti i suoi muri di fondo, in metri.
var wall_height: float = 0.0
## Quanto sono girate le cose che si muovono, per casella.
var turns: Dictionary[Vector2i, float] = {}
var _lights: Array[Array] = []


func _init(which: StringName) -> void:
	place = which


## Il palco di una zona da giocare. Per i piani dei dungeon serve [param floor_plan].
static func live(zone_id: String, floor_plan: DungeonFloor = null) -> ArtStage:
	var stage := ArtStage.new(DUNGEON if floor_plan != null else StringName(zone_id))
	stage.live_zone = zone_id
	stage.plan = floor_plan
	return stage


func _ready() -> void:
	add_child(world)
	add_child(extras)
	add_child(sun)
	add_child(air)
	add_child(camera)
	VoxelLook.tint_soil(null, 0.0)
	if live_zone != "":
		_build_live()
		camera.focus = focus
		return
	match place:
		TOWN:
			_build_town()
		FOREST:
			_build_forest()
		DUNGEON:
			_build_dungeon()
		_:
			_build_interior(place)
	camera.focus = focus


func _build_live() -> void:
	if plan != null:
		cave = DungeonLight.of(DungeonData.from_tables(plan.dungeon).theme)
		var caves := DungeonBuilder.new(plan)
		caves.build(world, false)
		_lights = caves.lights
		extent = plan.grid.size * VoxelModel.TILE
		focus = _tile(plan.arrival.x + 0.5, plan.arrival.y + 0.5)
		return
	zone = ZoneData.from_file(live_zone)
	var builder: ZoneBuilder = ZoneBuilder.of(zone)
	builder.build(world, false)
	_lights = builder.lights
	turns = builder.turns
	if builder is InteriorBuilder:
		_measure_room(builder as InteriorBuilder)
	extent = zone.grid.size * VoxelModel.TILE
	if builder.soil_tint() != null:
		VoxelLook.tint_soil(builder.soil_tint(), extent)
	focus = _tile(zone.spawn.x + 0.5, zone.spawn.y + 0.5)


func _build_town() -> void:
	var zone: ZoneData = ZoneData.from_file("town")
	var builder: ZoneBuilder = ZoneBuilder.of(zone)
	builder.build(world)
	_lights = builder.lights
	extent = zone.grid.size * VoxelModel.TILE
	focus = _tile(36.0, 38.4)
	goal = _tile(8.5, 12.5)
	_add_hero(_tile(37.4, 42.3), 0.45)


func _build_forest() -> void:
	var zone: ZoneData = ZoneData.from_file("forest")
	var builder: ZoneBuilder = ZoneBuilder.of(zone)
	builder.build(world)
	_lights = builder.lights
	extent = zone.grid.size * VoxelModel.TILE
	VoxelLook.tint_soil(builder.soil_tint(), extent)
	for who: ZoneData.Entity in zone.entities:
		if who.kind == ZoneData.ENEMY:
			var enemy := VoxelFigure.new(VoxelModel.named(who.model), hash(who.at))
			enemy.position = _tile(who.at.x, who.at.y)
			enemy.rotation.y = hash(who.at) % 628 * 0.01
			world.add_child(enemy)
	var line := CommandLine.of_game()
	focus = _tile(line.integer("x", 34), line.integer("y", 15))
	goal = _tile(54.5, 52.5)
	_add_hero(focus + _tile(0.5, 0.5), 0.45)


func _build_dungeon() -> void:
	plan = DungeonGenerator.new(DungeonData.from_tables("tana")).generate(1, DUNGEON_RUN)
	cave = DungeonLight.of("cave")
	var builder := DungeonBuilder.new(plan)
	builder.build(world)
	_lights = builder.lights
	extent = plan.grid.size * VoxelModel.TILE
	focus = _tile(38.2, 31.4)
	goal = _tile(plan.way_down.x + 0.5, plan.way_down.y + 0.5)
	_add_hero(_tile(38.4, 30.6), 2.5)


## Una zona interna qualunque, per id («in_castle»): l'eroe è appena entrato e si inquadra tutta la stanza.
func _build_interior(zone_id: String) -> void:
	var zone: ZoneData = ZoneData.from_file(zone_id)
	var builder := ZoneBuilder.of(zone) as InteriorBuilder
	builder.build(world)
	_lights = builder.lights
	_measure_room(builder)
	extent = zone.grid.size * VoxelModel.TILE
	var middle: Vector2 = footprint.get_center()
	focus = Vector3(middle.x + 0.2, wall_height * 0.2, middle.y + 0.2)
	# Si entra dal primo passaggio dei dati.
	goal = _tile(zone.spawn.x + 0.5, zone.spawn.y + 0.5)
	for who: ZoneData.Entity in zone.entities:
		if who.kind == ZoneData.PASSAGE:
			var step: Vector2 = builder.threshold_of(who)
			goal = _tile(step.x, step.y)
			break
	var inwards: Vector2 = middle - Vector2(goal.x, goal.z)
	_add_hero(goal, atan2(inwards.x, inwards.y))


func _measure_room(builder: InteriorBuilder) -> void:
	room = builder.light
	footprint = Rect2(Vector2(builder.floor_area.position) * VoxelModel.TILE, Vector2(builder.floor_area.size) * VoxelModel.TILE)
	wall_height = builder.wall_height


## Le luci fisse del luogo: [posto, raggio, colore, forza].
func lights() -> Array[Array]:
	return _lights


## Quanti metri servono da un lato all'altro perché una stanza ci stia tutta, vista dalla Bottega in 16:9.
func room_width(yaw: float, pitch: float) -> float:
	var turn: float = deg_to_rad(yaw)
	var across: float = footprint.size.x * cos(turn) + footprint.size.y * sin(turn)
	var deep: float = (footprint.size.x * sin(turn) + footprint.size.y * cos(turn)) * sin(deg_to_rad(pitch)) + (wall_height + 1.6) * cos(deg_to_rad(pitch))
	return maxf(across, deep * 16.0 / 9.0) + 2.5


func _add_hero(at: Vector3, turn: float) -> void:
	hero = HeroFigure.new(7)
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


## Solo per i luoghi da guardare: in quelli da giocare le accende [LampPool].
## Accende le [param count] luci fisse più vicine al punto guardato. Le prime [param with_shadow] fanno ombra.
func light_lamps(count: int, energy: float, reach: float = 1.0, with_shadow: int = 0, saturation: float = 1.0) -> void:
	if live_zone != "":
		return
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
