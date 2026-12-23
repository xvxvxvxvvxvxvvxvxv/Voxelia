class_name WorkshopCraft
extends RefCounted
## I pezzi di legno, panno e ottone con cui è fatta l'interfaccia della Bottega. Una unità è il lato di un cubetto.

const BIRCH_LIGHT := Color("e6c794")
const BIRCH_DARK := Color("c08f52")
const WALNUT_LIGHT := Color("6b4530")
const WALNUT_DARK := Color("46291a")
const FELT := Color("2f5a45")
const RED := Color("c23b2c")
const MUSTARD := Color("e0a63a")
const BLUE := Color("2f6f8f")
const CHALK := Color("f3eee2")
const BRASS := Color("d9a441")

static var _wood_shader: Shader = preload("res://shaders/ui/toy_wood.gdshader")
static var _felt_shader: Shader = preload("res://shaders/ui/felt.gdshader")


static func wood(light: Color = BIRCH_LIGHT, dark: Color = BIRCH_DARK, along: Vector3 = Vector3.RIGHT) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = _wood_shader
	material.set_shader_parameter(&"light_tone", light)
	material.set_shader_parameter(&"dark_tone", dark)
	material.set_shader_parameter(&"along", along)
	return material


static func painted(color: Color) -> ShaderMaterial:
	var material: ShaderMaterial = wood(color, color.darkened(0.3))
	material.set_shader_parameter(&"paint", 1.0)
	material.set_shader_parameter(&"gloss", 0.9)
	return material


static func felt(color: Color = FELT) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = _felt_shader
	material.set_shader_parameter(&"tone", color)
	return material


static func brass() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = BRASS
	material.metallic = 0.35
	material.metallic_specular = 0.8
	material.roughness = 0.3
	material.clearcoat_enabled = true
	material.clearcoat = 0.6
	material.clearcoat_roughness = 0.2
	return material


## Un blocco con gli spigoli smussati: senza smusso il legno sembra plastica.
static func block(size: Vector3, at: Vector3, material: Material, bevel: float = 0.06) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = chamfered(size, minf(bevel, minf(size.x, minf(size.y, size.z)) * 0.3))
	node.material_override = material
	node.position = at
	return node


static func chamfered(size: Vector3, bevel: float) -> ArrayMesh:
	var half: Vector3 = size * 0.5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Il vertice di un angolo che sta sulla faccia di un asse.
	var corner: Callable = func(signs: Vector3, axis: int) -> Vector3:
		var point: Vector3 = half - Vector3.ONE * bevel
		point[axis] = half[axis]
		return point * signs
	var face: Callable = func(points: Array[Vector3]) -> void:
		var normal: Vector3 = (points[1] - points[0]).cross(points[2] - points[0]).normalized()
		var middle := Vector3.ZERO
		for point: Vector3 in points:
			middle += point
		var outward: bool = normal.dot(middle) > 0.0
		tool.set_normal(normal if outward else -normal)
		for i: int in range(1, points.size() - 1):
			# In Godot la faccia davanti è quella con i vertici in senso orario.
			for j: int in ([0, i + 1, i] if outward else [0, i, i + 1]):
				tool.add_vertex(points[j])
	for axis: int in 3:
		var b: int = (axis + 1) % 3
		var c: int = (axis + 2) % 3
		for side: float in [-1.0, 1.0]:
			var quad: Array[Vector3] = []
			for pair: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var signs := Vector3.ZERO
				signs[axis] = side
				signs[b] = pair.x
				signs[c] = pair.y
				quad.append(corner.call(signs, axis))
			face.call(quad)
			# Lo spigolo fra questa faccia e quella accanto.
			for other: float in [-1.0, 1.0]:
				var strip: Array[Vector3] = []
				for step: Vector2 in [Vector2(axis, -1), Vector2(axis, 1), Vector2(b, 1), Vector2(b, -1)]:
					var signs := Vector3.ZERO
					signs[axis] = side
					signs[b] = other
					signs[c] = step.y
					strip.append(corner.call(signs, int(step.x)))
				face.call(strip)
	for i: int in 8:
		var signs := Vector3(1.0 if i & 1 else -1.0, 1.0 if i & 2 else -1.0, 1.0 if i & 4 else -1.0)
		face.call([corner.call(signs, 0), corner.call(signs, 1), corner.call(signs, 2)] as Array[Vector3])
	return tool.commit()


## Un pittogramma a rilievo: un cubetto per ogni punto. Sta sdraiato, con il lato lungo [param side].
static func inlay(icon: StringName, side: float, thick: float, fill: Material, light: Material) -> Node3D:
	var root := Node3D.new()
	var step: float = side / Pictogram.SIDE
	var spots: Dictionary[String, PackedVector2Array] = {"#": [], "+": []}
	var rows: PackedStringArray = Pictogram.rows(icon)
	for y: int in Pictogram.SIDE:
		for x: int in Pictogram.SIDE:
			if spots.has(rows[y][x]):
				spots[rows[y][x]].append(Vector2(x, y))
	for tone: String in spots:
		if spots[tone].is_empty():
			continue
		var cube := BoxMesh.new()
		cube.size = Vector3(step, thick if tone == "#" else thick * 0.6, step)
		cube.material = fill if tone == "#" else light
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.mesh = cube
		many.instance_count = spots[tone].size()
		for i: int in spots[tone].size():
			var spot: Vector2 = spots[tone][i]
			many.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3((spot.x - 7.5) * step, cube.size.y * 0.5, (spot.y - 7.5) * step)))
		var node := MultiMeshInstance3D.new()
		node.multimesh = many
		root.add_child(node)
	return root


## Luce di finestra da sinistra, uguale per ogni pezzo dell'interfaccia: così sembrano stare sullo stesso banco.
static func light_up(frame: SubViewport) -> void:
	frame.own_world_3d = true
	frame.msaa_3d = Viewport.MSAA_4X
	frame.positional_shadow_atlas_size = 0
	var window := DirectionalLight3D.new()
	window.rotation_degrees = Vector3(-52.0, -48.0, 0.0)
	window.light_color = Color("ffe6c2")
	window.light_energy = 1.9
	window.light_angular_distance = 1.6
	# Nel renderer leggero una luce con ombra si somma dopo, già in sRGB, e la betulla diventa bianca con qualunque intensità.
	window.shadow_enabled = not ArtDirection.is_light_renderer()
	window.shadow_blur = 1.6
	window.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	window.directional_shadow_max_distance = 160.0
	frame.add_child(window)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color("1a120d")
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("a9b3c6")
	air.ambient_light_energy = 0.75
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.tonemap_white = 3.0
	var world := WorldEnvironment.new()
	world.environment = air
	frame.add_child(world)
