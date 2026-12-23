class_name GlassDirection
extends ArtDirection
## La Vetrata: comanda la luce. Sole basso, aria che si vede, pietra bagnata, colori di vetro.


func title() -> String:
	return "art.glass"


func interface(hero: HeroSheet, stage: ArtStage) -> ArtInterface:
	return GlassInterface.new(hero, stage)


func dress(stage: ArtStage) -> void:
	var is_town: bool = stage.place == ArtStage.TOWN
	var look := VoxelLook.new()
	look.solid = {&"occlusion": 0.6, &"saturation": 1.12, &"tint": Color.WHITE, &"wetness": 0.75 if is_town else 0.45, &"glow": 1.6 if is_town else 2.2, &"wind": 1.2, &"cut_color": Color("0b0a12") if is_town else Color("0c0f26")}
	look.clear = {&"clarity": 0.62, &"flow": 1.2, &"deep": Color("0c3a63"), &"foam": Color("dff2ff")}
	look.apply()

	var air := Environment.new()
	air.tonemap_mode = Environment.TONE_MAPPER_ACES
	air.tonemap_white = 8.0
	air.glow_enabled = true
	air.glow_intensity = 0.7
	air.glow_strength = 1.05
	air.glow_bloom = 0.02
	air.glow_hdr_threshold = 1.1
	air.ssao_enabled = true
	air.ssao_radius = 1.2
	air.ssao_intensity = 2.2
	air.ssr_enabled = not is_light_renderer()
	air.ssr_max_steps = 48
	air.adjustment_enabled = true
	air.adjustment_saturation = 1.12
	air.adjustment_contrast = 1.05
	if is_town:
		var heaven := ProceduralSkyMaterial.new()
		heaven.sky_top_color = Color("3a6fb5")
		heaven.sky_horizon_color = Color("ffd9a0")
		heaven.ground_horizon_color = Color("ffd9a0")
		heaven.ground_bottom_color = Color("5a5468")
		heaven.sky_curve = 0.18
		var sky := Sky.new()
		sky.sky_material = heaven
		air.sky = sky
		air.background_mode = Environment.BG_SKY
		air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		air.ambient_light_color = Color("7d94dc")
		air.ambient_light_energy = 0.7
		air.fog_enabled = true
		air.fog_light_color = Color("ffcf96")
		air.fog_light_energy = 0.55
		air.fog_density = 0.0016
		air.fog_sun_scatter = 0.12
	else:
		air.background_mode = Environment.BG_COLOR
		air.background_color = Color("05060d")
		air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		air.ambient_light_color = Color("8fa2e6")
		air.ambient_light_energy = 1.05
		air.tonemap_exposure = 1.25
	if not is_light_renderer():
		air.volumetric_fog_enabled = true
		air.volumetric_fog_density = 0.0045 if is_town else 0.035
		air.volumetric_fog_albedo = Color("fff0d8") if is_town else Color("a9b6ff")
		air.volumetric_fog_anisotropy = 0.62 if is_town else 0.2
		air.volumetric_fog_length = 90.0
		air.volumetric_fog_ambient_inject = 0.1
	stage.air.environment = air

	stage.sun.light_color = Color("ffc98a") if is_town else Color("9db4ff")
	stage.sun.light_energy = lit(3.6 if is_town else 0.95)
	stage.sun.light_volumetric_fog_energy = 1.6 if is_town else 0.3
	stage.sun.rotation_degrees = Vector3(-24.0, 128.0, 0.0) if is_town else Vector3(-52.0, 150.0, 0.0)
	stage.sun.light_angular_distance = 0.6
	stage.sun.shadow_blur = 1.0
	stage.camera.frame(48.0, 14.0 if is_town else 24.0, 17.0 if is_town else 36.0, 19.0 if is_town else 17.0)
	stage.camera.focus = stage.focus + Vector3.UP * (1.6 if is_town else 0.0)
	stage.sun.directional_shadow_max_distance = 110.0
	stage.light_lamps(24 if is_town else 34, 2.2 if is_town else 3.0, 1.0 if is_town else 1.3, 0 if is_town else 5, 0.82)
