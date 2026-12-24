class_name Portrait
extends Control
## Un ritratto in 3D dal vivo: una cassetta di betulla foderata di panno, e dentro, a mezzo busto, la figura che parla.
## Disegna solo quando si vede. Chi lo mette in una finestra gli dà posto e misura.

## Quanto è alta la cassetta, in metri: ci sta un busto con un po' d'aria sopra la testa.
const TALL: float = 1.3
const RAIL: float = 0.075
const FRONT: float = 0.52
const BACK: float = -0.62
## Lo spessore della cornice davanti.
const EDGE: float = 0.1
const LENS: float = 17.0
## L'aria sopra la testa.
const AIR: float = 0.17
## Di quanto si gira chi parla, verso il foglio con le sue parole.
const TURN: float = 17.0
## Chi è più basso di così non ha un busto da ritrarre: si mostra intero.
const BEAST: float = 1.0
## Un gesto di chi parla dura così, da capo a fondo.
const GESTURE: float = 1.7

var figure: VoxelFigure
var felt: Color = WorkshopCraft.FELT
var _frame := SubViewport.new()
var _view := TextureRect.new()
var _box := Node3D.new()
var _camera := Camera3D.new()
var _key := DirectionalLight3D.new()
var _air := Environment.new()
var _talking: float = 0.0


func _init(panel: Color = WorkshopCraft.FELT) -> void:
	felt = panel
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.own_world_3d = true
	_frame.transparent_bg = true
	_frame.msaa_3d = Viewport.MSAA_4X
	_frame.positional_shadow_atlas_size = 0
	_frame.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_frame)
	var shade := Panel.new()
	var soft := StyleBoxFlat.new()
	soft.bg_color = Color(0.08, 0.04, 0.02, 0.5)
	soft.shadow_color = Color(0.08, 0.04, 0.02, 0.5)
	soft.shadow_size = 18
	soft.shadow_offset = Vector2(4.0, 9.0)
	shade.add_theme_stylebox_override(&"panel", soft)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_view.texture = _frame.get_texture()
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	_light_up()
	_frame.add_child(_box)
	_camera.fov = LENS
	_camera.near = 0.5
	_camera.far = 20.0
	_frame.add_child(_camera)
	resized.connect(_fit)
	visibility_changed.connect(_rest)


func _ready() -> void:
	get_window().size_changed.connect(_fit)
	_fit()
	_rest()


func _exit_tree() -> void:
	_frame.render_target_update_mode = SubViewport.UPDATE_DISABLED


## Il mezzo busto di un modello del catalogo («personaggi/re_in_castle»).
func show_model(model_name: String, random_seed: int = 0) -> void:
	show_figure(VoxelFigure.new(VoxelModel.named(model_name), random_seed))


## Una figura già pronta: l'eroe con addosso le sue cose. Da qui in poi è del ritratto.
func show_figure(new_figure: VoxelFigure) -> void:
	if figure != null:
		figure.queue_free()
	figure = new_figure
	_frame.add_child(figure)
	var body: AABB = _box_of(figure, false)
	if body.size.y * figure.scale.y < BEAST:
		_seat_beast(body)
	else:
		var head: float = _box_of(figure, true).end.y * figure.scale.y
		var closer: float = clampf(1.5 / maxf(head, 0.3), 0.8, 1.3)
		figure.scale *= closer
		figure.position = Vector3(0.0, TALL - RAIL - AIR - head * closer, 0.0)
		figure.rotation.y = deg_to_rad(TURN)
	figure.gaze = _camera.position


## Un gatto non è un mezzo busto: sta tutto nella cassetta, seduto sul fondo e di tre quarti.
func _seat_beast(body: AABB) -> void:
	var closer: float = minf((TALL - RAIL * 2.0 - AIR) / body.size.y, 1.0 / maxf(body.size.x, body.size.z))
	figure.scale = Vector3.ONE * closer
	figure.rotation.y = deg_to_rad(38.0)
	var middle: Vector3 = figure.basis * body.get_center()
	figure.position = Vector3(-middle.x, RAIL - body.position.y * closer, -middle.z - 0.05)


## Parla per un po': la testa accompagna le parole e ogni tanto una mano.
func talk(seconds: float) -> void:
	_talking = seconds
	if figure != null and seconds > 0.0 and figure.motion() != &"talk":
		figure.play(&"talk", GESTURE * 0.5, GESTURE)


## Smette subito, finendo il gesto con calma.
func hush() -> void:
	_talking = 0.0
	if figure != null and figure.motion() == &"talk":
		figure.stop(0.35)


## Chi dorme sta in penombra, a occhi chiusi e con la testa sul petto.
func sleep() -> void:
	_key.light_energy *= 0.32
	_key.light_color = Color("a9bcff")
	_air.ambient_light_energy *= 0.7
	if figure != null:
		figure.gaze = figure.position + Vector3(0.6, 0.6, 2.0)
		var head := figure.part(FigurePose.Part.HEAD) as MeshInstance3D
		if head != null and head.mesh is ArrayMesh:
			head.mesh = ClosedEyes.of(head.mesh as ArrayMesh)
			VoxelFigure._paint(head)


func _process(delta: float) -> void:
	if _talking <= 0.0:
		return
	_talking -= delta
	if _talking > 0.4 and figure != null and figure.motion() == &"":
		figure.play(&"talk", GESTURE * 0.5, GESTURE)


## Lo spazio che occupa una figura, o solo la sua testa con quello che ci porta sopra, nelle misure del modello.
static func _box_of(who: VoxelFigure, only_head: bool) -> AABB:
	var head: Node = who.part(FigurePose.Part.HEAD) if only_head else null
	var pieces: Array[Node] = (head if head != null else who as Node).find_children("*", "MeshInstance3D", true, false)
	if head != null:
		pieces.append(head)
	var box := AABB()
	for piece: MeshInstance3D in pieces:
		if piece.mesh != null:
			var room: AABB = who.global_transform.affine_inverse() * piece.global_transform * piece.mesh.get_aabb()
			box = room if box.size == Vector3.ZERO else box.merge(room)
	return box


## Il 3D si disegna con i pixel veri della finestra: sul 4K il ritratto resta nitido.
func _fit() -> void:
	if not is_inside_tree() or size.x < 8.0 or size.y < 8.0:
		return
	var ratio: Vector2 = get_viewport().get_stretch_transform().get_scale()
	_frame.size = Vector2i((size * ratio).ceil())
	_build_box(TALL * size.x / size.y)


func _rest() -> void:
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED


## La cassetta arriva fino ai bordi dell'immagine: il listello davanti taglia la figura a mezzo busto.
func _build_box(wide: float) -> void:
	for old: Node in _box.get_children():
		old.free()
	var away: float = TALL * 0.5 / tan(deg_to_rad(LENS * 0.5)) + FRONT
	_camera.position = Vector3(0.0, TALL * 0.5, away)
	if figure != null:
		figure.gaze = _camera.position
	var deep: float = FRONT - EDGE - BACK
	var middle: float = (FRONT - EDGE + BACK) * 0.5
	# Le pareti si incastrano una nell'altra: fra due tavole accostate passerebbe un filo di luce.
	# Davanti una cornice di betulla, dentro pareti di noce: il legno chiaro resta un bordo e non ruba la luce al viso.
	for side: float in [-1.0, 1.0]:
		_box.add_child(WorkshopCraft.block(Vector3(RAIL, TALL - RAIL * 2.0, EDGE), Vector3(side * (wide - RAIL) * 0.5, TALL * 0.5, FRONT - EDGE * 0.5), _wood(Vector3.UP, WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK), 0.012))
		_box.add_child(WorkshopCraft.block(Vector3(wide, RAIL, EDGE), Vector3(0.0, TALL * 0.5 + side * (TALL - RAIL) * 0.5, FRONT - EDGE * 0.5), _wood(Vector3.RIGHT, WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK), 0.012))
		_box.add_child(WorkshopCraft.block(Vector3(RAIL, TALL - RAIL, deep), Vector3(side * (wide - RAIL) * 0.5, TALL * 0.5, middle), _wood(Vector3.BACK, Color("7d5237"), Color("5b3823")), 0.004))
		_box.add_child(WorkshopCraft.block(Vector3(wide, RAIL, deep), Vector3(0.0, TALL * 0.5 + side * (TALL - RAIL) * 0.5, middle), _wood(Vector3.BACK, Color("7d5237"), Color("5b3823")), 0.004))
	var cloth: ShaderMaterial = WorkshopCraft.felt(felt)
	cloth.set_shader_parameter(&"grain", 9.0)
	_box.add_child(WorkshopCraft.block(Vector3(wide - RAIL, TALL - RAIL, 0.04), Vector3(0.0, TALL * 0.5, BACK + 0.02), cloth, 0.004))


static func _wood(along: Vector3, light: Color, dark: Color) -> ShaderMaterial:
	var wood: ShaderMaterial = WorkshopCraft.wood(light, dark, along)
	# Il legno del banco è pensato in cubetti, la cassetta in metri: gli anelli si stringono.
	wood.set_shader_parameter(&"rings", 45.0)
	return wood


## Luce da studio: una finestra calda davanti a sinistra, un filo di luce fredda dietro che stacca la figura dal panno.
func _light_up() -> void:
	_key.rotation_degrees = Vector3(-34.0, -38.0, 0.0)
	_key.light_color = Color("ffe3ba")
	_key.light_energy = ArtDirection.lit(1.9)
	_key.shadow_enabled = not ArtDirection.is_light_renderer()
	_key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_key.directional_shadow_max_distance = 12.0
	_key.shadow_blur = 1.4
	_frame.add_child(_key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-28.0, 142.0, 0.0)
	rim.light_color = Color("bcd0ff")
	rim.light_energy = 0.7
	_frame.add_child(rim)
	_air.background_mode = Environment.BG_COLOR
	_air.background_color = Color("1a120d")
	_air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_air.ambient_light_color = Color("b3b0c0")
	_air.ambient_light_energy = 0.62
	_air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_air.tonemap_white = 3.0
	var world := WorldEnvironment.new()
	world.environment = _air
	_frame.add_child(world)
