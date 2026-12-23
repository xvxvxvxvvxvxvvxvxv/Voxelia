class_name Showcase
extends Node3D
## La vetrina dei modelli: li mette in fila e li inquadra. Serve a guardarli mentre si costruiscono.
## [codeblock]
## node godot/tools/foto.mjs vetrina --modello=aldoria/edificio_12,aldoria/edificio_13 --giro=35 --alzo=30 --pavimento=-60
## [/codeblock]

@onready var _camera: Camera3D = $Camera
@onready var _sun: DirectionalLight3D = $Sun


func _ready() -> void:
	VoxelLook.new().apply()
	var line := CommandLine.of_game()
	var cursor: float = 0.0
	var tallest: float = 0.0
	var deepest: float = 0.0
	var triangles: int = 0
	for path: String in line.text("modello", "aldoria/edificio_12").split(",", false):
		var model: VoxelModel = VoxelModel.named(path)
		if model == null:
			push_error("manca il modello %s" % path)
			continue
		var node: Node3D = model.build()
		var box := AABB()
		for child: Node in node.get_children():
			var mesh_node := child as MeshInstance3D
			var part: AABB = mesh_node.mesh.get_aabb()
			part.position += mesh_node.position
			box = part if box.size == Vector3.ZERO else box.merge(part)
		node.position = Vector3(cursor - box.position.x, 0.0, -box.get_center().z)
		add_child(node)
		cursor += box.size.x + maxf(0.3, box.size.x * 0.12)
		tallest = maxf(tallest, box.end.y)
		deepest = maxf(deepest, box.size.z)
		triangles += model.triangle_count()
	($Ground as Node3D).position.y = line.integer("pavimento", 0) / 100.0
	print("MISURA triangoli %d" % triangles)
	_frame(cursor, tallest, deepest, line)


func _frame(width: float, height: float, depth: float, line: CommandLine) -> void:
	var yaw: float = deg_to_rad(line.integer("giro", 30))
	var pitch: float = deg_to_rad(line.integer("alzo", 28))
	var zoom: float = line.integer("zoom", 100) / 100.0
	var target := Vector3(width * 0.5, height * 0.5, 0.0)
	var direction := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var span: float = maxf(width * cos(yaw) + depth * absf(sin(yaw)), (height * cos(pitch) + depth * sin(pitch)) * 1.78)
	_camera.fov = 25.0
	_camera.keep_aspect = Camera3D.KEEP_WIDTH
	_camera.position = target + direction * (span * 0.56 / tan(deg_to_rad(12.5)) + depth * 0.5) / zoom
	_camera.look_at(target)
	_sun.rotation_degrees = Vector3(-48.0, 30.0 + rad_to_deg(yaw) - 70.0, 0.0)
