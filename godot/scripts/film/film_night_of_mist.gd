class_name FilmNightOfMist
extends FilmEffect
## La notte della nebbia: esce dalle pietre del quartiere vecchio, dietro chi scappa, e in fondo qualcosa brucia.

const FIRES: Array[Vector2] = [Vector2(94.5, 18.8), Vector2(90.0, 23.4), Vector2(99.0, 21.0)]
const VEILS: int = 13
## Da quando si vede in faccia chi scappa, e chi.
const CLOSE_UP: float = 4.7
const FACE: String = "f3"

var _veils := ShaderMaterial.new()
var _embers := FilmMotes.new("embers")
var _flames: Array[FilmMotes] = []
var _glows: Array[OmniLight3D] = []
var _last: FilmActor


func _init(scene: FilmScene) -> void:
	for actor: FilmActor in scene.actors:
		if actor.id == FACE:
			_last = actor
	_veils.shader = load("res://shaders/film/mist.gdshader")
	_veils.set_shader_parameter(&"tone", Color("8d9cd0"))
	_veils.set_shader_parameter(&"thickness", 0.5)
	for i: int in VEILS:
		var sheet := QuadMesh.new()
		sheet.size = Vector2(30.0, 5.4)
		sheet.material = _veils
		var node := MeshInstance3D.new()
		node.mesh = sheet
		node.set_instance_shader_parameter(&"seed", i * 1.7)
		node.set_meta(&"at", Vector2(76.0 + i * 2.1, 20.8 + 1.2 * sin(i * 2.4)))
		node.rotation.y = PI * 0.5 + 0.3 * sin(i * 1.9)
		add_child(node)
	add_child(_embers)
	for i: int in FIRES.size():
		var fire := FilmMotes.new("flames", 11 + i)
		add_child(fire)
		_flames.append(fire)
		var glow := OmniLight3D.new()
		glow.light_color = Color("ff7a28")
		glow.omni_range = 26.0
		glow.omni_attenuation = 1.1
		add_child(glow)
		_glows.append(glow)


func see(time: float) -> void:
	_veils.set_shader_parameter(&"clock", time)
	for node: Node in get_children():
		if node.has_meta(&"at"):
			var at: Vector2 = node.get_meta(&"at")
			# La nebbia avanza dietro a chi scappa.
			at.x += 3.0 - time * 0.8
			(node as Node3D).position = stage.spot(at, 2.1)
			# Quando la telecamera corre davanti a loro, la nebbia è solo alle spalle.
			(node as Node3D).visible = time < CLOSE_UP or at.x > _last.at(time).x + 1.6
	_embers.position = stage.spot(Vector2(84.0, 20.8), 4.0)
	_embers.see(time + 9.0)
	for i: int in FIRES.size():
		_flames[i].position = stage.spot(FIRES[i], 3.6)
		_flames[i].see(time + i * 3.0)
		_glows[i].position = stage.spot(FIRES[i], 4.6)
		_glows[i].light_energy = ArtDirection.lit(5.0) * (0.85 + 0.15 * sin(time * 11.0 + i * 2.0) * sin(time * 6.3 + i))
	stage.shake = 0.07 * ramp(time, 2.0, 2.2) * (1.0 - ramp(time, 2.6, 3.4))
