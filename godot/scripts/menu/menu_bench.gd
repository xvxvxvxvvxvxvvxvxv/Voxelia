class_name MenuBench
extends Node3D
## Il banco del falegname dove comincia Voxelia: la Corona su un piatto girevole, il titolo in cubetti di legno e, più in là, i pezzi del
## regno che aspettano di essere montati. Tutto il menu si svolge qui: cambia solo dove guarda la telecamera.

enum Spot { CROWN, HERO }

const CROWN_AT := Vector3(0.0, 0.32, 0.0)
const HERO_AT := Vector3(11.0, 0.0, 1.0)
## Di quanto la gemma scelta sta girata verso il foglio, invece che dritta in faccia.
const TOWARDS_PAGE: float = 0.32
const YAW: float = 6.0
const CROWN_SPAN: float = 9.0

var camera := OrbitCamera.new()
var crown: Node3D
var hero_plate := Node3D.new()
## Vero quando si guarda il piatto dell'eroe, e quindi lo si può girare.
var is_on_hero: bool = false
## Chi sta sul piatto dell'eroe.
var stand := MenuStand.new()
## Il titolo con la sua mensola: si toglie quando davanti c'è un foglio.
var title: Node3D
var _crown_plate := Node3D.new()
var _gems: Array[MeshInstance3D] = []
var _lamps: Array[OmniLight3D] = []
var _colors: Array[Color] = []
var _angle: float = 0.0
var _shown_angle: float = 0.0
var _chosen: int = 0
var _heat: PackedFloat32Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _clock: float = 0.0


func _ready() -> void:
	WorkshopDirection.paint_voxels(true)
	VoxelLook.tint_soil(null, 0.0)
	VoxelLook.open_view(Vector3.ZERO, 0.0)
	_add_light()
	_add_bench()
	_add_crown()
	_add_title()
	_add_pieces()
	add_child(hero_plate)
	hero_plate.position = HERO_AT
	hero_plate.add_child(_turntable(1.15))
	stand.position.y = 0.32
	stand.front = deg_to_rad(YAW)
	hero_plate.add_child(stand)
	add_child(camera)
	camera.frame(24.0, YAW, 11.0, CROWN_SPAN)
	look_at_spot(Spot.CROWN, true)
	if not ArtDirection.is_light_renderer():
		var lens := CameraAttributesPractical.new()
		lens.dof_blur_far_enabled = true
		lens.dof_blur_amount = 0.1
		camera.attributes = lens
		camera.lens = lens


func look_at_spot(spot: Spot, at_once: bool = false) -> void:
	is_on_hero = spot == Spot.HERO
	if spot == Spot.CROWN:
		camera.go_to(CROWN_AT + Vector3(0.0, 1.62, 0.0), YAW, 11.0, CROWN_SPAN, Vector2(-0.2, -0.015), at_once)
	else:
		camera.go_to(HERO_AT + Vector3(0.0, 1.05, 0.0), YAW, 9.0, 5.0, Vector2(-0.16, 0.0), at_once)


## Guarda l'eroe: tutto intero, o da vicino per scegliere viso e capelli. [param covered] è la parte dello schermo, da sinistra, che sta
## sotto il foglio: l'eroe si mette in mezzo a quella libera.
func look_at_hero(covered: float, is_close: bool = false, at_once: bool = false) -> void:
	is_on_hero = true
	var aside := Vector2(-covered * 0.5, 0.0)
	if is_close:
		camera.go_to(HERO_AT + Vector3(0.0, 1.62, 0.0), YAW, 5.0, 3.1, aside, at_once)
	else:
		camera.go_to(HERO_AT + Vector3(0.0, 1.12, 0.0), YAW, 9.0, 5.0, aside, at_once)


func set_gems(gems: Array[CrownChoice.Gem]) -> void:
	for i: int in gems.size():
		_colors.append(gems[i].color)
		_lamps[i].light_color = gems[i].color.lerp(Color.WHITE, 0.12)
		if gems[i].is_broken:
			_lamps[i].set_meta(&"dim", true)


## La gemma [param index] viene davanti; [param angle] è il giro intero della corona.
func show_gem(index: int, angle: float, at_once: bool = false) -> void:
	_chosen = index
	_angle = angle
	if at_once:
		_shown_angle = angle
		_heat[index] = 1.0


## Dove si vede sullo schermo la gemma scelta, in pixel della finestra.
func gem_on_screen() -> Vector2:
	var out := Vector3.RIGHT.rotated(Vector3.UP, -_chosen * TAU / 6.0)
	return camera.unproject_position(crown.global_transform * (out * 1.45 + Vector3.UP * 0.4))


func _process(delta: float) -> void:
	_clock += delta
	_shown_angle = lerpf(_shown_angle, _angle, 1.0 - exp(-6.0 * delta))
	# Un respiro appena visibile: la corona è appoggiata, non gira da sola mentre si legge.
	crown.rotation.y = _shown_angle - PI * 0.5 + deg_to_rad(YAW) - TOWARDS_PAGE + sin(_clock * 0.5) * 0.02
	for i: int in _gems.size():
		_heat[i] = move_toward(_heat[i], 1.0 if i == _chosen else 0.0, delta * 2.2)
		var warm: float = _heat[i] * (0.35 if _lamps[i].has_meta(&"dim") else 1.0) * (0.93 + 0.07 * sin(_clock * 2.6))
		_lamps[i].light_energy = ArtDirection.lit(1.0) * warm
		_lamps[i].visible = warm > 0.01
		if not _colors.is_empty():
			_gems[i].set_instance_shader_parameter(&"flash", Color(_colors[i], warm * 0.55))


# ---------------------------------------------------------------- i pezzi
func _add_light() -> void:
	var window := DirectionalLight3D.new()
	window.light_color = Color("ffdcae")
	window.light_energy = ArtDirection.lit(2.3)
	window.rotation_degrees = Vector3(-38.0, -56.0, 0.0)
	# Da vicino la penombra larga si sgrana in puntini: qui il bordo è sfumato e basta.
	window.light_angular_distance = 0.0
	window.shadow_normal_bias = 1.6
	window.shadow_enabled = true
	window.shadow_blur = 1.5
	window.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	window.directional_shadow_max_distance = 70.0
	add_child(window)
	# La crociera della finestra: non si vede, ma la sua ombra attraversa il banco.
	var dark := StandardMaterial3D.new()
	var toward: Basis = Basis.from_euler(window.rotation_degrees * PI / 180.0)
	for bar: Array in [[Vector3(0.45, 40.0, 0.3), Vector3(4.6, 0.0, 0.0)], [Vector3(0.45, 40.0, 0.3), Vector3(-5.2, 0.0, 0.0)], [Vector3(40.0, 0.45, 0.3), Vector3(0.0, 4.4, 0.0)], [Vector3(40.0, 0.45, 0.3), Vector3(0.0, -3.4, 0.0)]]:
		var piece: MeshInstance3D = ArtDirection.box(bar[0] as Vector3, Vector3.ZERO, dark)
		piece.transform = Transform3D(toward, toward * (Vector3(0.0, 0.0, 24.0) + (bar[1] as Vector3)))
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		add_child(piece)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("1c1410")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("a9b4cc")
	air.ambient_light_energy = 0.42
	air.tonemap_mode = Environment.TONE_MAPPER_AGX
	air.tonemap_exposure = 1.15
	air.ssao_enabled = true
	air.ssao_radius = 0.5
	air.ssao_intensity = 2.4
	air.glow_enabled = true
	air.glow_intensity = 0.4
	air.glow_hdr_threshold = 1.2
	air.adjustment_enabled = true
	air.adjustment_contrast = 1.07
	air.adjustment_saturation = 1.12
	air.fog_enabled = true
	air.fog_light_color = Color("2b1d14")
	air.fog_mode = Environment.FOG_MODE_DEPTH
	air.fog_depth_begin = 26.0
	air.fog_depth_end = 62.0
	var world := WorldEnvironment.new()
	world.environment = air
	add_child(world)


func _add_bench() -> void:
	var wood := ShaderMaterial.new()
	wood.shader = load("res://shaders/bench_wood.gdshader")
	wood.set_shader_parameter(&"plank", 3.1)
	add_child(ArtDirection.box(Vector3(160.0, 1.0, 90.0), Vector3(0.0, -0.5, -20.0), wood))


## Un piatto tornito: due dischi di legno e un filo d'ottone.
static func _turntable(radius: float) -> Node3D:
	var root := Node3D.new()
	for ring: Array in [[radius * 1.12, 0.14, 0.07, WorkshopCraft.wood(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK)], [radius * 1.03, 0.05, 0.165, WorkshopCraft.brass()], [radius, 0.13, 0.255, WorkshopCraft.wood()]]:
		var disc := CylinderMesh.new()
		disc.top_radius = ring[0]
		disc.bottom_radius = ring[0]
		disc.height = ring[1]
		disc.radial_segments = 72
		var node := MeshInstance3D.new()
		node.mesh = disc
		node.material_override = ring[3] as Material
		node.position.y = ring[2]
		root.add_child(node)
	return root


func _add_crown() -> void:
	_crown_plate.add_child(_turntable(1.75))
	add_child(_crown_plate)
	crown = VoxelModel.named("menu/corona").build()
	crown.position = CROWN_AT
	add_child(crown)
	for i: int in 6:
		var gem: MeshInstance3D = crown.get_node("g%d" % i)
		_gems.append(gem)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3.RIGHT.rotated(Vector3.UP, -i * TAU / 6.0) * 2.0 + Vector3.UP * 0.5
		lamp.omni_range = 3.4
		lamp.omni_attenuation = 1.3
		crown.add_child(lamp)
		_lamps.append(lamp)


func _add_title() -> void:
	title = BlockLetters.new("VOXELIA", 0.128)
	title.position = Vector3(-6.15, 2.1, -1.5)
	title.rotation.y = deg_to_rad(YAW)
	add_child(title)
	# Una mensola su due ritti: le lettere stanno sopra il foglio, mai dietro.
	var walnut: ShaderMaterial = WorkshopCraft.wood(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK)
	var width: float = (title as BlockLetters).width
	title.add_child(WorkshopCraft.block(Vector3(width + 0.9, 0.16, 0.8), Vector3(width * 0.5, -0.08, 0.0), walnut, 0.03))
	for side: float in [0.1, width - 0.1]:
		title.add_child(WorkshopCraft.block(Vector3(0.2, 1.9, 0.6), Vector3(side, -1.1, 0.0), walnut, 0.03))


## I pezzi del regno in fondo al banco, fuori fuoco: dicono dove si sta per andare.
func _add_pieces() -> void:
	for piece: Array in [
			["aldoria/edificio_13", Vector3(-5.5, 0.0, -30.0), 12.0], ["natura/albero_0", Vector3(-13.5, 0.0, -25.0), 0.0],
			["natura/albero_1", Vector3(5.5, 0.0, -21.0), 80.0], ["arredi/lamp", Vector3(3.4, 0.0, -9.5), 0.0],
			["arredi/crate_0", Vector3(4.4, 0.0, -2.9), 24.0], ["arredi/barrel_0", Vector3(6.0, 0.0, -4.0), 0.0]]:
		var node: Node3D = VoxelModel.named(piece[0] as String).build()
		node.position = piece[1]
		node.rotation_degrees.y = piece[2]
		add_child(node)
