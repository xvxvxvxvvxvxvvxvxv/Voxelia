class_name TapestryDirection
extends ArtDirection
## L'Arazzo: il mondo è tessuto. Vista quasi senza prospettiva, luce a gradini, pochi colori tinti con le erbe.


## Le lane: robbia, guado, reseda e i loro incroci, più lana grezza e noce.
const DYES: PackedStringArray = [
	"f0e6cc", "dccaa2", "bfa67a", "957a55", "6b5238", "3a2c22", "b8402f", "8a2c28", "dd9562", "e6b64e", "bd8a30",
	"9aac52", "67894a", "3f6340", "74a0ab", "3f6f90", "2b4766", "8a6484",
]


func title() -> String:
	return "art.tapestry"


func interface(hero: HeroSheet, stage: ArtStage) -> ArtInterface:
	return TapestryInterface.new(hero, stage)


func dress(stage: ArtStage) -> void:
	var is_town: bool = stage.place == ArtStage.TOWN
	var linen := Color("e6d7b4")
	var night := Color("1f2b40")
	var look := VoxelLook.new()
	look.shader = load("res://shaders/voxel_woven.gdshader")
	look.solid = {&"wind": 0.5, &"glow": 0.5, &"dyes": _palette(), &"cut_color": thread("7d2f2a") if is_town else thread("5e2424")}
	look.clear_shader = load("res://shaders/voxel_woven_water.gdshader")
	look.clear = {&"clarity": 0.1, &"flow": 0.4, &"deep": Color("33597a"), &"foam": Color("e9dfc4")}
	look.apply()

	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = linen if is_town else night
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color.WHITE
	air.ambient_light_energy = 0.0
	air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	air.fog_enabled = true
	air.fog_mode = Environment.FOG_MODE_DEPTH
	air.fog_light_color = air.background_color
	air.fog_sun_scatter = 0.0
	stage.air.environment = air
	stage.sun.light_color = Color.WHITE
	stage.sun.light_energy = 1.0
	stage.sun.light_angular_distance = 0.0
	stage.sun.shadow_blur = 0.4
	stage.sun.rotation_degrees = Vector3(-50.0, -20.0, 0.0)
	stage.camera.frame(9.0, 45.0, 35.26, 30.0 if is_town else 24.0)
	stage.camera.near = 60.0
	stage.camera.far = 700.0
	var away: float = stage.camera.distance()
	air.fog_depth_begin = away + 22.0
	air.fog_depth_end = away + 62.0
	air.fog_density = 1.0
	stage.sun.directional_shadow_max_distance = away + 60.0
	if not is_town:
		stage.light_lamps(24, 1.0, 1.2)


## Come vettori e non come colori: lo shader li vuole così come sono scritti, senza conversioni.
static func _palette() -> PackedVector3Array:
	var threads: PackedVector3Array = []
	for dye: String in DYES:
		threads.append(thread(dye))
	return threads


static func thread(dye: String) -> Vector3:
	var color := Color(dye)
	return Vector3(color.r, color.g, color.b)
