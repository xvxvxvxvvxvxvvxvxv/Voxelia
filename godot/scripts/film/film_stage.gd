class_name FilmStage
extends SubViewport
## Il teatro dei filmati: un mondo a parte, con i luoghi già montati, le comparse, la luce e la telecamera. Non conta il tempo da solo:
## chi lo usa gli dice quale scena e a che secondo ([method enter], [method see]). Quello che si vede dipende solo da lì.

const LENS: float = 30.0

## Quanto trema la terra (metri) e quanto è forte il lampo: li riempiono gli effetti a ogni fotogramma.
var shake: float = 0.0
var flash: float = 0.0
var flash_tone := Color.WHITE
var camera := OrbitCamera.new()
var air := FilmAir.new()
var sets: Dictionary[String, FilmSet] = {}
## Le comparse della scena che si vede, per nome.
var cast: Dictionary[String, VoxelFigure] = {}
var scene: FilmScene
var _film: Film
var _journey: Journey
var _world := Node3D.new()
var _casts: Array[Dictionary] = []
var _effects: Array[Array] = []
var _index: int = -1
var _direction: Dictionary = {}
var _cut: Dictionary = {}
var _before: float = 0.0
var _materials: Array[Dictionary] = []


func _init(film: Film, journey: Journey) -> void:
	_film = film
	_journey = journey
	own_world_3d = true
	audio_listener_enable_3d = false
	gui_disable_input = true
	render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_world)
	_world.add_child(air)
	_world.add_child(camera)
	# Il posto lo decide il filmato a ogni fotogramma: niente inseguimenti morbidi.
	camera.set_process(false)
	if not ArtDirection.is_light_renderer():
		var lens := CameraAttributesPractical.new()
		lens.dof_blur_far_enabled = true
		lens.dof_blur_near_enabled = true
		lens.dof_blur_amount = 0.09
		camera.attributes = lens
		camera.lens = lens
	for i: int in film.scenes.size():
		_casts.append({})
		_effects.append([])


func _enter_tree() -> void:
	_remember_materials()


## I lavori da fare prima di cominciare, uno per fotogramma: un luogo alla volta, poi chi recita.
func works() -> Array[Callable]:
	var list: Array[Callable] = []
	for place: String in _places():
		list.append(_build_place.bind(place))
	for i: int in _film.scenes.size():
		list.append(_build_cast.bind(i))
	return list


func work_names() -> PackedStringArray:
	var names: PackedStringArray = []
	for place: String in _places():
		names.append("film.work.place")
	for i: int in _film.scenes.size():
		names.append("film.work.cast")
	return names


func _places() -> PackedStringArray:
	var places: PackedStringArray = []
	for one: FilmScene in _film.scenes:
		if FilmSet.place_of(one) not in places:
			places.append(FilmSet.place_of(one))
	return places


func _build_place(place: String) -> void:
	_remember_materials()
	if sets.has(place):
		return
	var built := FilmSet.new(place)
	sets[place] = built
	built.hide()
	built.process_mode = Node.PROCESS_MODE_DISABLED
	_world.add_child(built)


func _build_cast(index: int) -> void:
	for actor: FilmActor in _film.scenes[index].actors:
		var figure: VoxelFigure = _figure(actor, _film.scenes[index])
		if figure == null:
			continue
		figure.hide()
		figure.process_mode = Node.PROCESS_MODE_DISABLED
		_casts[index][actor.id] = figure
		_world.add_child(figure)
	for effect: FilmEffect in FilmEffect.for_scene(FilmShots.key_of(_film, index), self, _film.scenes[index]):
		effect.hide()
		_effects[index].append(effect)
		_world.add_child(effect)


## Il corpo di una comparsa. Gli oggetti di scena li fanno gli effetti.
func _figure(actor: FilmActor, where: FilmScene) -> VoxelFigure:
	if actor.who.is_empty():
		return null
	if actor.who == "hero":
		var hero := HeroFigure.new(7)
		if _journey != null:
			hero.set_look(_journey.look)
			hero.wear(_journey.hero.backpack)
		return hero
	for model_name: String in ["personaggi/" + actor.who, "personaggi/%s_%s" % [actor.who, where.zone], "personaggi/%s_town" % actor.who, "nemici/" + actor.who] as Array[String]:
		if ResourceLoader.exists(VoxelModel.path_of(model_name)):
			return VoxelFigure.new(VoxelModel.named(model_name), hash(actor.id))
	push_warning("la comparsa «%s» non ha un corpo" % actor.who)
	return null


# ---------------------------------------------------------------- una scena
func enter(index: int) -> void:
	if _index >= 0:
		_leave()
	_index = index
	scene = _film.scenes[index]
	_direction = FilmShots.of(_film, index)
	cast.clear()
	cast.merge(_casts[index])
	var place: FilmSet = _place()
	place.show()
	place.process_mode = Node.PROCESS_MODE_INHERIT
	var hidden: Array[String] = scene.hidden.duplicate()
	hidden.assign(hidden + (_direction.get("hide", []) as Array))
	place.hide_people(hidden)
	for actor: FilmActor in scene.actors:
		if cast.has(actor.id):
			var figure: VoxelFigure = cast[actor.id]
			figure.show()
			figure.process_mode = Node.PROCESS_MODE_INHERIT
			figure.stop()
			if actor.gesture == "hammer":
				figure.play(&"hammer", 0.34, 0.86)
	for effect: FilmEffect in _effects[index]:
		effect.show()
	_cut = {}
	_before = -1.0
	see(0.0)


func _leave() -> void:
	var place: FilmSet = _place()
	place.hide()
	place.process_mode = Node.PROCESS_MODE_DISABLED
	for figure: VoxelFigure in cast.values():
		figure.hide()
		figure.process_mode = Node.PROCESS_MODE_DISABLED
	for effect: FilmEffect in _effects[_index]:
		effect.hide()


func _place() -> FilmSet:
	return sets[FilmSet.place_of(scene)]


## Un punto della scena, in caselle, portato nel mondo.
func spot(at: Vector2, height: float = 0.0) -> Vector3:
	return VoxelModel.spot(at + _place().origin, height)


## Mostra la scena al secondo [param time].
func see(time: float) -> void:
	shake = 0.0
	flash = 0.0
	flash_tone = Color.WHITE
	for actor: FilmActor in scene.actors:
		if cast.has(actor.id):
			_move(actor, cast[actor.id], time)
	_aim(time)
	for effect: FilmEffect in _effects[_index]:
		effect.see(time)
	air.flicker(time + _index * 10.0)
	_tremble(time)
	_before = time


func _move(actor: FilmActor, figure: VoxelFigure, time: float) -> void:
	var at: Vector2 = actor.at(time)
	var going: Vector2 = (actor.at(time + 0.03) - actor.at(time - 0.03)) / 0.06 * VoxelModel.TILE
	figure.position = spot(at)
	figure.velocity = Vector3(going.x, 0.0, going.y)
	var wanted: float = atan2(going.x, going.y) if going.length() > 0.12 else _facing(actor, at, figure.rotation.y)
	figure.rotation.y = wanted if _before < 0.0 else lerp_angle(figure.rotation.y, wanted, 1.0 - exp(-7.0 * maxf(time - _before, 0.0)))
	_vanish(figure, 1.0 - actor.opacity(time))
	if actor.is_talking(time) and figure.motion() == &"":
		figure.play(&"talk", 1.1, 2.3)
	for gesture: Array in _direction.get("gestures", []):
		if gesture[0] == actor.id and _before < (gesture[1] as float) and time >= (gesture[1] as float):
			figure.play(StringName(gesture[2] as String), gesture[3] as float, gesture[4] as float, gesture[5] as bool)


static func _vanish(figure: VoxelFigure, amount: float) -> void:
	if amount <= 0.0 and not figure.has_meta(&"vanishing"):
		return
	figure.set_meta(&"vanishing", true)
	figure.visible = amount < 1.0
	for node: Node in figure.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).set_instance_shader_parameter(&"vanish", amount)
		(node as MeshInstance3D).set_instance_shader_parameter(&"flash", figure.get_meta(&"rim", Color(0.55, 0.25, 1.0, 0.0)) as Color)


func _facing(actor: FilmActor, at: Vector2, now: float) -> float:
	match actor.facing:
		"N":
			return PI
		"S":
			return 0.0
		"E":
			return PI * 0.5
		"W":
			return -PI * 0.5
		"cam":
			var toward: Vector3 = camera.global_position - spot(at) if camera.is_inside_tree() else Vector3.BACK
			return clampf(atan2(toward.x, toward.z), -0.9, 0.9)
		"":
			return now if _before >= 0.0 else _first_way(actor)
	if actor.facing.contains(","):
		return atan2(float(actor.facing.get_slice(",", 0)), float(actor.facing.get_slice(",", 1)))
	for other: FilmActor in scene.actors:
		if other.id == actor.facing:
			var way: Vector2 = other.at(maxf(_before, 0.0)) - at
			return atan2(way.x, way.y)
	return now


## Chi sta per partire guarda già dove va.
static func _first_way(actor: FilmActor) -> float:
	if actor.path.size() < 2:
		return 0.0
	var way: Vector2 = actor.path[1] - actor.path[0]
	return atan2(way.x, way.y)


# ---------------------------------------------------------------- telecamera
func _aim(time: float) -> void:
	if _direction.is_empty():
		var there: Vector3 = scene.camera(time)
		if _cut.is_empty():
			_cut = {"data": true}
			air.wear(FilmAir.mood_of(scene), _place(), spot(Vector2(there.x, there.y)))
		# L'originale mostra più o meno 24 caselle a ingrandimento 1; qui si sta più bassi e più vicini.
		camera.go_to(spot(Vector2(there.x, there.y), 1.0), 14.0, 14.0, 13.0 / there.z, Vector2.ZERO, true)
		return
	var found: Array = FilmShots.cut_at(_direction, time, scene.length)
	var cut: Dictionary = found[0]
	var values: PackedFloat32Array = FilmShots.view(cut, found[1] as float, time)
	var at := Vector2(values[0], values[1])
	if cut.has("with"):
		for actor: FilmActor in scene.actors:
			if actor.id == cut["with"]:
				at += actor.at(time)
	var target: Vector3 = spot(at, values[2])
	if cut != _cut:
		_cut = cut
		camera.lens_angle = cut.get("lens", LENS)
		camera.sharp = cut.get("sharp", 1.0)
		air.wear(_direction["mood"] as String, _place(), target, _direction.get("changes", {}) as Dictionary)
	camera.go_to(target, values[3], values[4], values[5], Vector2.ZERO, true)


func _tremble(time: float) -> void:
	var amount: float = shake * Settings.current.shake
	camera.position += Vector3(sin(time * 61.0), sin(time * 53.0 + 1.0), sin(time * 47.0 + 2.0)) * amount


# ---------------------------------------------------------------- la materia è di tutti
## I materiali dei voxel sono uno per tutto il gioco: finito il filmato devono tornare com'erano. Si guardano al primo lavoro e non alla
## nascita: nel frattempo può essersi aperta la zona da ritrovare dopo.
func _remember_materials() -> void:
	if not _materials.is_empty():
		return
	for material: ShaderMaterial in [VoxelLook.solid_material, VoxelLook.figure_material, VoxelLook.clear_material] as Array[ShaderMaterial]:
		var kept: Dictionary = {}
		for uniform: Dictionary in material.shader.get_shader_uniform_list():
			var key := StringName(uniform["name"] as String)
			kept[key] = material.get_shader_parameter(key)
		_materials.append(kept)


func give_back_materials() -> void:
	var all: Array[ShaderMaterial] = [VoxelLook.solid_material, VoxelLook.figure_material, VoxelLook.clear_material]
	for i: int in _materials.size():
		for key: StringName in _materials[i]:
			all[i].set_shader_parameter(key, _materials[i][key])
