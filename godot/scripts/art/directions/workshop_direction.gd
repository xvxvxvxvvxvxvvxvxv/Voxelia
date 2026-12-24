class_name WorkshopDirection
extends ArtDirection
## La Bottega: il mondo è un plastico su un banco da lavoro. Obiettivo lungo, fuoco corto, luce di finestra.


func dress(stage: ArtStage) -> void:
	var is_open_air: bool = stage.place != ArtStage.DUNGEON
	paint_voxels(is_open_air, stage.cave)

	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("2a1f18")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("b9c4d8") if is_open_air else stage.cave.ambient_color
	air.ambient_light_energy = 0.62 if is_open_air else stage.cave.ambient_energy
	air.tonemap_mode = Environment.TONE_MAPPER_AGX
	air.tonemap_exposure = 1.18
	air.ssao_enabled = true
	air.ssao_radius = 0.9
	air.ssao_intensity = 3.0
	air.ssil_enabled = not is_light_renderer()
	air.ssil_intensity = 0.8
	air.glow_enabled = true
	air.glow_intensity = 0.35
	air.glow_bloom = 0.0
	air.glow_hdr_threshold = 1.3
	air.adjustment_enabled = true
	air.adjustment_contrast = 1.06
	air.adjustment_saturation = 1.14
	stage.air.environment = air

	stage.sun.light_color = Color("ffe2b8") if is_open_air else stage.cave.sun_color
	stage.sun.light_energy = lit(2.5 if is_open_air else stage.cave.sun_energy)
	stage.sun.rotation_degrees = Vector3(-46.0, -38.0, 0.0)
	stage.sun.light_angular_distance = 2.2
	stage.sun.shadow_blur = 1.4
	stage.sun.directional_shadow_max_distance = 260.0

	stage.camera.frame(17.0, 28.0, 41.0, 27.0 if is_open_air else 21.0)
	stage.camera.near = 5.0
	stage.camera.far = 900.0
	stage.sun.directional_shadow_max_distance = stage.camera.distance() + 70.0
	_set_lens(stage)
	_put_on_the_bench(stage)
	if stage.room != null:
		_dress_room(stage, air)
	elif not is_open_air:
		stage.light_lamps(30, 2.6 * stage.cave.lamps, 1.15, 4)


## Una stanza: il sole entra di taglio dalle finestre a ovest, il resto lo fanno le fiamme.
static func _dress_room(stage: ArtStage, air: Environment) -> void:
	var room: RoomLight = stage.room
	air.ambient_light_color = room.ambient_color
	air.ambient_light_energy = room.ambient_energy
	stage.sun.light_color = room.sun_color
	stage.sun.light_energy = lit(room.sun_energy)
	stage.sun.rotation_degrees = Vector3(-46.0, -52.0, 0.0)
	stage.sun.light_angular_distance = 1.2
	stage.camera.frame(17.0, 28.0, 41.0, stage.room_width(28.0, 41.0))
	stage.sun.directional_shadow_max_distance = stage.camera.distance() + 40.0
	stage.light_lamps(24, 1.5 * room.lamps, 1.2, 3)


## La materia dei voxel: di giorno la luce entra, sotto terra i pezzi che brillano contano di più.
## Con [param cave] la roccia tagliata prende il colore di quel dungeon.
static func paint_voxels(is_open_air: bool, cave: DungeonLight = null) -> void:
	var look := VoxelLook.new()
	var cut: Color = cave.cut_color if cave != null else Color("c39a68")
	look.solid = {&"occlusion": 0.7, &"saturation": 1.04, &"tint": Color(1.0, 0.985, 0.95), &"wetness": 0.0, &"glow": 1.0 if is_open_air else 1.5, &"wind": 0.6, &"cut_color": cut, &"cut_grain": 0.4, &"cut_light": 0.0 if is_open_air else 0.16}
	look.clear = {&"clarity": 0.5, &"flow": 0.7, &"deep": Color("1c5a73"), &"foam": Color("eef6f2")}
	look.apply()


func interface(hero: HeroSheet, stage: ArtStage) -> ArtInterface:
	return WorkshopInterface.new(hero, stage)


## Fuoco corto intorno al punto guardato: è quello che fa sembrare il mondo una miniatura.
static func _set_lens(stage: ArtStage) -> void:
	if is_light_renderer():
		return
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	lens.dof_blur_near_enabled = true
	lens.dof_blur_amount = 0.16
	stage.air.camera_attributes = lens
	stage.camera.lens = lens


## Con lo zaino aperto la telecamera scende sull'eroe, che si sposta a sinistra per lasciare posto al banco.
static func look_closer(stage: ArtStage, closer: bool, at_once: bool) -> void:
	var camera: OrbitCamera = stage.camera
	# Da vicino la penombra larga si sgrana: il sole diventa più piccolo.
	stage.sun.light_angular_distance = 0.5 if closer else 2.2
	if closer:
		camera.go_to(stage.hero.position + Vector3.UP * 0.86, 24.0, 15.0, 7.6, Vector2(0.302, -0.012), at_once)
	else:
		camera.go_home(stage.focus, at_once)


## Il plastico poggia su una base di legno, la base sul banco.
func _put_on_the_bench(stage: ArtStage) -> void:
	var middle: float = stage.extent * 0.5
	var wood := ShaderMaterial.new()
	wood.shader = load("res://shaders/bench_wood.gdshader")
	var plinth := ShaderMaterial.new()
	plinth.shader = wood.shader
	plinth.set_shader_parameter(&"light_tone", Color("c79a63"))
	plinth.set_shader_parameter(&"dark_tone", Color("9c7040"))
	plinth.set_shader_parameter(&"plank", 400.0)
	if stage.room != null:
		# Sotto una stanza la base segue la pianta, con un margine per i gradini.
		var base: Rect2 = stage.footprint.grow(2.9)
		var centre := Vector3(base.get_center().x, 0.0, base.get_center().y)
		stage.extras.add_child(box(Vector3(base.size.x, 1.0, base.size.y), centre + Vector3.DOWN * 1.2, plinth))
		stage.extras.add_child(box(Vector3(700.0, 2.0, 700.0), centre + Vector3.DOWN * 2.7, wood))
		return
	var is_open_air: bool = stage.place != ArtStage.DUNGEON
	var top: float = -1.05 if is_open_air else -0.42
	if is_open_air:
		stage.extras.add_child(box(Vector3(stage.extent + 3.0, 1.6, stage.extent + 3.0), Vector3(middle, top - 0.8, middle), plinth))
	stage.extras.add_child(box(Vector3(700.0, 2.0, 700.0), Vector3(middle, top - (2.6 if is_open_air else 1.0), middle), wood))
