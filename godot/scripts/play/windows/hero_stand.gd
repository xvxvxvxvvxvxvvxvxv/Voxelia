class_name HeroStand
extends TextureRect
## L'eroe com'è vestito adesso, su un piatto girevole. Si gira piano da solo, o trascinandolo con il mouse.

const SPEED: float = 0.22

var _studio := SubViewport.new()
var _plate := Node3D.new()
var _figure: HeroFigure
var _push: float = 0.0


func _init(journey: Journey, measure: Vector2i) -> void:
	custom_minimum_size = measure
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	_studio.size = measure
	_studio.transparent_bg = true
	WorkshopCraft.light_up(_studio)
	crisp(_studio)
	add_child(_studio)
	texture = _studio.get_texture()
	_studio.add_child(_plate)
	for ring: Array in [[0.74, 0.1, -0.05, WorkshopCraft.wood()], [0.84, 0.09, -0.15, WorkshopCraft.wood(WorkshopCraft.WALNUT_LIGHT, WorkshopCraft.WALNUT_DARK)]]:
		var disc := CylinderMesh.new()
		disc.top_radius = ring[0]
		disc.bottom_radius = ring[0]
		disc.height = ring[1]
		disc.radial_segments = 64
		var node := MeshInstance3D.new()
		node.mesh = disc
		node.material_override = ring[3] as Material
		node.position.y = ring[2]
		_plate.add_child(node)
	_figure = HeroFigure.new(3)
	_figure.set_look(journey.look)
	_figure.wear(journey.hero.backpack)
	_plate.add_child(_figure)
	_plate.rotation.y = 0.42
	var camera := Camera3D.new()
	camera.fov = 36.0
	_studio.add_child(camera)
	camera.position = Vector3(0.12, 1.48, 5.0)
	camera.rotation.x = -0.15
	visibility_changed.connect(_refresh)


func _ready() -> void:
	_refresh()


## Sui voxel visti da vicino la penombra larga del banco si sgrana in puntini: qui il bordo dell'ombra è sfumato e basta.
static func crisp(studio: SubViewport) -> void:
	for node: Node in studio.get_children():
		var lamp := node as DirectionalLight3D
		if lamp != null:
			lamp.light_angular_distance = 0.0
			lamp.shadow_normal_bias = 1.6
			lamp.directional_shadow_max_distance = 40.0


## Dietro un'altra finestra non si disegna.
func _refresh() -> void:
	_studio.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_visible_in_tree() else SubViewport.UPDATE_DISABLED


func _gui_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion != null and motion.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_plate.rotation.y += motion.relative.x * 0.012
		_push = 0.0
		accept_event()


func _process(delta: float) -> void:
	_push = move_toward(_push, 1.0, delta * 0.4)
	_plate.rotation.y += SPEED * _push * delta / maxf(Engine.time_scale, 0.001)
