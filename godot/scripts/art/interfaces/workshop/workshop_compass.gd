class_name WorkshopCompass
extends SubViewport
## Una bussola da tasca d'ottone. La rosa segue la telecamera, la bandierina rossa dice da che parte andare.

var _dial := Node3D.new()
var _flag := Node3D.new()


func _init(side: int) -> void:
	size = Vector2i.ONE * side
	transparent_bg = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	WorkshopCraft.light_up(self)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 2.05
	torus.outer_radius = 2.55
	torus.rings = 64
	ring.mesh = torus
	ring.material_override = WorkshopCraft.brass()
	add_child(ring)
	var face := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 2.2
	disc.bottom_radius = 2.2
	disc.height = 0.2
	disc.radial_segments = 48
	face.mesh = disc
	face.material_override = ArtDirection.plain_material(Color("e9dcb9"), 0.85)
	face.position.y = -0.18
	add_child(face)
	add_child(_dial)
	var ink: StandardMaterial3D = ArtDirection.plain_material(Color("3a2a1e"))
	var red: ShaderMaterial = WorkshopCraft.painted(WorkshopCraft.RED)
	for i: int in 16:
		var long: float = 0.42 if i % 4 == 0 else 0.2
		var tick := Node3D.new()
		tick.rotation.y = TAU * i / 16.0
		tick.add_child(ArtDirection.box(Vector3(0.09, 0.04, long), Vector3(0.0, -0.06, -1.95 + long * 0.5), ink))
		_dial.add_child(tick)
	for i: int in 4:
		var letter := Label3D.new()
		letter.text = "compass.%s" % ["north", "west", "south", "east"][i]
		letter.font = load("res://resources/fonts/averia_serif_libre_bold.res")
		letter.font_size = 96
		letter.pixel_size = 0.0088
		letter.outline_size = 0
		letter.modulate = Color("b23a2e") if i == 0 else Color("3a2a1e")
		var turn: float = TAU * i / 4.0
		letter.position = Vector3(-sin(turn), 0.0, -cos(turn)) * 1.18
		letter.rotation = Vector3(-PI * 0.5, turn, 0.0)
		_dial.add_child(letter)
	# L'ago: due punte, una rossa e una chiara.
	add_child(_flag)
	_flag.add_child(WorkshopCraft.block(Vector3(0.2, 0.12, 1.5), Vector3(0.0, 0.16, -0.75), red, 0.03))
	var head := MeshInstance3D.new()
	var tip := PrismMesh.new()
	tip.size = Vector3(0.66, 0.62, 0.12)
	head.mesh = tip
	head.material_override = red
	head.rotation.x = -PI * 0.5
	head.position = Vector3(0.0, 0.16, -1.72)
	_flag.add_child(head)
	_flag.add_child(WorkshopCraft.block(Vector3(0.2, 0.12, 0.8), Vector3(0.0, 0.16, 0.4), WorkshopCraft.painted(Color("51606b")), 0.03))
	var pin := MeshInstance3D.new()
	var knob := SphereMesh.new()
	knob.radius = 0.24
	knob.height = 0.4
	pin.mesh = knob
	pin.material_override = WorkshopCraft.brass()
	pin.position.y = 0.22
	add_child(pin)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.4
	var tilt: float = deg_to_rad(16.0)
	camera.position = Vector3(0.0, cos(tilt), sin(tilt)) * 20.0
	camera.rotation.x = -PI * 0.5 + tilt
	add_child(camera)


## [param yaw] è il giro della telecamera, [param toward] la direzione della meta nel mondo.
func point(yaw: float, toward: Vector3) -> void:
	_dial.rotation.y = -yaw
	_flag.rotation.y = atan2(-toward.x, -toward.z) - yaw
