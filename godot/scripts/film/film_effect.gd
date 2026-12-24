@abstract
class_name FilmEffect
extends Node3D
## Un effetto di una scena: la Corona che riceve le gemme, una scheggia che cade, il muro che cresce. Nell'originale erano funzioni scritte
## dentro i dati; qui ognuno è un nodo che sa che aspetto ha a ogni secondo ([method see]).

var stage: FilmStage


@abstract func see(time: float) -> void


## Gli effetti di una scena, per chiave («prologo/1»).
static func for_scene(key: String, on_stage: FilmStage, scene: FilmScene) -> Array[FilmEffect]:
	var list: Array[FilmEffect] = []
	match key:
		"prologo/0", "giuramento/1", "giuramento/5":
			list = [FilmDrift.new("pollen")]
		"prologo/1":
			list = [FilmDrift.new("dust"), FilmGathering.new(Vector2(7.5, 4.0), 2.3)]
		"prologo/2":
			list = [FilmDrift.new("dust"), FilmCrown.new(Vector2(7.5, 4.4), 0.8, true)]
		"prologo/3":
			list = [FilmDrift.new("dust"), FilmCrown.new(Vector2(7.5, 4.4), 0.8, true, 0.7), FilmFollower.new("shadow", "mal", Vector2(1.5, 5.0))]
		"prologo/4":
			list = [FilmNightOfMist.new(scene)]
		"prologo/5":
			list = [FilmShatter.new()]
		"prologo/6":
			list = [FilmDrift.new("fireflies"), FilmFall.new(0, Vector2(27.4, 24.2))]
		"prologo/7":
			list = [FilmDrift.new("sand"), FilmFall.new(2, Vector2(44.5, 44.5))]
		"prologo/8":
			list = [FilmDrift.new("snow"), FilmFall.new(3, Vector2(25.5, 27.5))]
		"prologo/9":
			list = [FilmWall.new()]
		"prologo/10":
			list = [FilmDrift.new("pollen")]
		"giuramento/0", "giuramento/3", "giuramento/6":
			list = [FilmDrift.new("dust")]
		"giuramento/2":
			list = [FilmFollower.new("shadow", "mal", Vector2(3.0, 6.4))]
		"giuramento/4":
			list = [FilmMap.new()]
		"fr/0":
			list = [FilmRising.new(scene.lair)]
		"fr/1":
			list = [FilmStorm.new(scene)]
	for effect: FilmEffect in list:
		effect.stage = on_stage
	return list


## Il colore di una delle sei schegge.
static func shard_color(index: int) -> Color:
	return Color(GameTables.list("filmati", "FCOL")[index] as String)


## Da 0 a 1 fra due momenti, morbido.
static func ramp(time: float, from: float, to: float) -> float:
	return smoothstep(from, to, time)


## Una scheggia di cristallo del colore dato, con la sua luce.
static func make_shard(color: Color, light: float = 1.0, reach: float = 6.0) -> Node3D:
	var root: Node3D = VoxelModel.named("film/scheggia").build()
	for node: MeshInstance3D in root.get_children():
		node.set_instance_shader_parameter(&"dye_rarity", Vector3(color.r, color.g, color.b))
	var lamp := OmniLight3D.new()
	lamp.name = "lamp"
	lamp.light_color = color
	lamp.light_energy = ArtDirection.lit(light)
	lamp.omni_range = reach
	lamp.position.y = 0.6
	root.add_child(lamp)
	return root
