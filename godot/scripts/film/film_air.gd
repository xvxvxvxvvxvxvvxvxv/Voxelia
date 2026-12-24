class_name FilmAir
extends Node3D
## La luce e l'aria di una scena: sole o luna, cielo, foschia, lampioni. Ogni scena ha un umore ([constant MOODS]); chi non ce l'ha scritto a
## mano nella regia lo prende dai numeri dell'originale (notte, tramonto, nebbia, fuoco).

const LAMPS: int = 14
const WITH_SHADOW: int = 3
## Per ogni umore quello che cambia rispetto alla mattina.
const MORNING: Dictionary = {
	"sun": "ffdca8", "sun_force": 2.7, "sun_turn": Vector2(-24.0, -62.0), "fill": "a9bbd8", "fill_force": 0.6, "zenith": "4f8fd0", "horizon": "f3dfbd", "halo": "ffd08a", "halo_force": 0.5,
	"disc": "fff3d0", "disc_side": 0.0, "stars": 0.0, "near": 26.0, "far": 420.0, "thick": 0.9, "lamps": 0.0, "exposure": 1.12, "contrast": 1.06, "saturation": 1.14, "volume": 0.006, "glow": 1.0,
}
const MOODS: Dictionary[String, Dictionary] = {
	"morning": {},
	"dusk": {"sun": "ff9a52", "sun_force": 2.6, "sun_turn": Vector2(-13.0, 112.0), "fill": "8f8fc0", "fill_force": 0.52, "zenith": "44568f", "horizon": "f0a070", "halo": "ff8a3a", "halo_force": 0.7, "near": 16.0, "far": 240.0, "lamps": 1.1, "volume": 0.012},
	"dawn": {"sun": "ffc27e", "sun_force": 2.5, "sun_turn": Vector2(-15.0, 152.0), "fill": "a5b0dc", "fill_force": 0.6, "zenith": "5a8ccc", "horizon": "ffd2a0", "halo": "ffb060", "halo_force": 0.7, "near": 20.0, "far": 330.0, "lamps": 0.5, "volume": 0.01},
	"night": {"sun": "9db8ff", "sun_force": 0.95, "sun_turn": Vector2(-32.0, -34.0), "fill": "5a6cae", "fill_force": 0.5, "zenith": "0a1230", "horizon": "27376b", "halo": "6f8fe0", "halo_force": 0.16, "disc": "e9efff", "disc_side": 0.05, "stars": 1.0,
		"near": 22.0, "far": 230.0, "lamps": 2.6, "exposure": 1.25, "volume": 0.012, "saturation": 1.1, "glow": 1.6},
	"wild_night": {"sun": "a6c0ff", "sun_force": 1.15, "sun_turn": Vector2(-36.0, 40.0), "fill": "6076b4", "fill_force": 0.55, "zenith": "0b1434", "horizon": "304680", "halo": "6f8fe0", "halo_force": 0.16, "disc": "e9efff", "disc_side": 0.05, "stars": 1.0,
		"near": 20.0, "far": 260.0, "lamps": 2.2, "exposure": 1.25, "volume": 0.01, "glow": 1.6},
	"fog_night": {"sun": "93a5d8", "sun_force": 0.5, "sun_turn": Vector2(-40.0, 60.0), "fill": "56649a", "fill_force": 0.5, "zenith": "171d38", "horizon": "4a5680", "halo": "ff7a30", "halo_force": 0.2, "stars": 0.0,
		"near": 6.0, "far": 62.0, "thick": 0.96, "lamps": 2.8, "exposure": 1.22, "volume": 0.035, "glow": 1.8},
	"hall": {"sun": "ffd89c", "sun_force": 2.6, "sun_turn": Vector2(-38.0, -58.0), "fill": "9aa4cc", "fill_force": 0.46, "zenith": "14100e", "horizon": "14100e", "halo_force": 0.0, "near": 24.0, "far": 90.0, "lamps": 1.8, "volume": 0.02, "exposure": 1.15, "glow": 1.3},
	"hall_night": {"sun": "8fa8ff", "sun_force": 1.3, "sun_turn": Vector2(-38.0, -58.0), "fill": "4a5694", "fill_force": 0.42, "zenith": "080a16", "horizon": "080a16", "halo_force": 0.0, "near": 20.0, "far": 80.0, "lamps": 1.5, "volume": 0.02, "exposure": 1.25, "glow": 1.7},
	"lair": {"sun": "ffcf9a", "sun_force": 0.35, "sun_turn": Vector2(-60.0, 30.0), "fill": "7f7aa0", "fill_force": 0.45, "zenith": "0e0a0c", "horizon": "0e0a0c", "halo_force": 0.0, "near": 16.0, "far": 70.0, "lamps": 2.6, "volume": 0.02, "exposure": 1.2, "glow": 1.6},
	"map": {"sun": "ffdca8", "sun_force": 1.7, "sun_turn": Vector2(-52.0, -48.0), "fill": "8f9ac4", "fill_force": 0.42, "zenith": "0c0a10", "horizon": "0c0a10", "halo_force": 0.0, "near": 60.0, "far": 160.0, "lamps": 0.0, "volume": 0.0, "exposure": 1.1, "glow": 1.4},
}

var sun := DirectionalLight3D.new()
var air := Environment.new()
## Una seconda luce per lampi e fulmini.
var bolt := DirectionalLight3D.new()
var _sky := ShaderMaterial.new()
var _lamps: Array[OmniLight3D] = []
var _force: PackedFloat32Array = []
var _clock: float = 0.0


func _init() -> void:
	sun.shadow_enabled = true
	sun.shadow_blur = 1.4
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_blend_splits = true
	add_child(sun)
	bolt.visible = false
	bolt.light_color = Color("dfe6ff")
	bolt.rotation_degrees = Vector3(-50.0, 20.0, 0.0)
	add_child(bolt)
	_sky.shader = load("res://shaders/film/sky.gdshader")
	var dome := Sky.new()
	dome.sky_material = _sky
	dome.radiance_size = Sky.RADIANCE_SIZE_32
	air.background_mode = Environment.BG_SKY
	air.sky = dome
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.tonemap_mode = Environment.TONE_MAPPER_AGX
	air.ssao_enabled = true
	air.ssao_radius = 0.7
	air.ssao_intensity = 2.8
	air.ssil_enabled = not ArtDirection.is_light_renderer()
	air.ssil_intensity = 0.8
	air.glow_enabled = true
	air.glow_intensity = 0.5
	air.glow_bloom = 0.0
	air.glow_hdr_threshold = 1.2
	air.adjustment_enabled = true
	air.fog_enabled = true
	air.fog_mode = Environment.FOG_MODE_DEPTH
	air.fog_sky_affect = 0.0
	air.fog_sun_scatter = 0.12
	air.volumetric_fog_length = 70.0
	air.volumetric_fog_anisotropy = 0.55
	var world := WorldEnvironment.new()
	world.environment = air
	add_child(world)
	for i: int in LAMPS:
		var lamp := OmniLight3D.new()
		lamp.omni_attenuation = 1.4
		lamp.light_size = 0.1
		# Senza riflesso: contro il muro a cui è appeso, un lume farebbe un tondo bianco.
		lamp.light_specular = 0.0
		lamp.visible = false
		# Nel renderer leggero ogni ombra è un passaggio in più.
		lamp.shadow_enabled = i < WITH_SHADOW and not ArtDirection.is_light_renderer()
		add_child(lamp)
		_lamps.append(lamp)
		_force.append(0.0)


## L'umore che verrebbe dai numeri dell'originale.
static func mood_of(scene: FilmScene) -> String:
	if not scene.lair.is_empty():
		return "lair"
	if scene.backdrop == FilmSet.MAP:
		return "map"
	var is_dark: bool = scene.night > 0.3 or scene.tint.a > 0.35
	if ZoneData.is_interior(scene.zone):
		return "hall_night" if is_dark else "hall"
	if scene.fog > 0.4:
		return "fog_night"
	if is_dark:
		return "night" if scene.zone == "town" else "wild_night"
	return "dusk" if scene.dusk > 0.4 else "dawn" if scene.dusk > 0.0 else "morning"


## Veste [param place] con un umore. I lampioni accesi sono quelli più vicini a [param focus].
func wear(mood: String, place: FilmSet, focus: Vector3, changes: Dictionary = {}) -> void:
	var look: Dictionary = MORNING.duplicate()
	look.merge(MOODS[mood], true)
	look.merge(changes, true)
	WorkshopDirection.paint_voxels(not place.is_indoors)
	VoxelLook.solid_material.set_shader_parameter(&"glow", look["glow"])
	VoxelLook.figure_material.set_shader_parameter(&"glow", look["glow"])
	VoxelLook.tint_soil(place.soil, place.extent)
	VoxelLook.open_view(Vector3.ZERO, 0.0)
	var turn: Vector2 = look["sun_turn"]
	sun.rotation_degrees = Vector3(turn.x, turn.y, 0.0)
	sun.light_color = _color(look, "sun")
	sun.light_energy = ArtDirection.lit(look["sun_force"] as float)
	sun.light_angular_distance = 0.6
	sun.directional_shadow_max_distance = 75.0 if place.is_indoors else 150.0
	air.ambient_light_color = _color(look, "fill")
	air.ambient_light_energy = look["fill_force"]
	air.tonemap_exposure = look["exposure"]
	air.adjustment_contrast = look["contrast"]
	air.adjustment_saturation = look["saturation"]
	air.fog_light_color = _color(look, "horizon")
	air.fog_depth_begin = look["near"]
	air.fog_depth_end = look["far"]
	air.fog_depth_curve = 1.0
	air.fog_density = look["thick"]
	var volume: float = look["volume"]
	air.volumetric_fog_enabled = volume > 0.0 and not ArtDirection.is_light_renderer()
	air.volumetric_fog_density = volume
	air.volumetric_fog_albedo = _color(look, "horizon").lerp(Color.WHITE, 0.6)
	_sky.set_shader_parameter(&"zenith", _color(look, "zenith"))
	_sky.set_shader_parameter(&"horizon", _color(look, "horizon"))
	_sky.set_shader_parameter(&"halo", _color(look, "halo"))
	_sky.set_shader_parameter(&"halo_force", look["halo_force"])
	_sky.set_shader_parameter(&"disc", _color(look, "disc"))
	_sky.set_shader_parameter(&"disc_side", look["disc_side"])
	_sky.set_shader_parameter(&"stars", look["stars"])
	_sky.set_shader_parameter(&"star_way", look.get("star_way", sun.basis.z))
	_light_lamps(place, focus, look["lamps"] as float)


func strike(force: float) -> void:
	bolt.visible = force > 0.01
	bolt.light_energy = ArtDirection.lit(force)


static func _color(look: Dictionary, key: String) -> Color:
	return Color(look[key] as String)


func _light_lamps(place: FilmSet, focus: Vector3, force: float) -> void:
	var near: Array[Array] = place.lamps.duplicate()
	near.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector3).distance_squared_to(focus) < (b[0] as Vector3).distance_squared_to(focus))
	for i: int in LAMPS:
		var is_lit: bool = force > 0.0 and i < near.size()
		_lamps[i].visible = is_lit
		_force[i] = 0.0
		if is_lit:
			_lamps[i].position = near[i][0]
			_lamps[i].omni_range = (near[i][1] as float) * 1.25
			_lamps[i].light_color = near[i][2]
			_force[i] = (near[i][3] as float) * ArtDirection.lit(force)


## Le fiamme non stanno mai ferme.
func flicker(clock: float) -> void:
	for i: int in LAMPS:
		if _force[i] > 0.0:
			_lamps[i].light_energy = _force[i] * (0.9 + 0.1 * sin(clock * 9.0 + i * 2.4) * sin(clock * 5.3 + i))
