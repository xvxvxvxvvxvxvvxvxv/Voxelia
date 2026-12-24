class_name QualityLevel
extends RefCounted
## Quanto lavoro si dà alla scheda video. La materia e la luce restano le stesse: cambiano la risoluzione del 3D, le ombre e gli
## effetti che una grafica integrata non regge.

const Quality := PlayerSettings.Quality
const SCALE: Dictionary[int, float] = {Quality.LOW: 0.6, Quality.MEDIUM: 0.8, Quality.HIGH: 1.0}
const SUN_SHADOW: Dictionary[int, int] = {Quality.LOW: 2048, Quality.MEDIUM: 4096, Quality.HIGH: 8192}
const SOFTNESS: Dictionary[int, RenderingServer.ShadowQuality] = {
	Quality.LOW: RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, Quality.MEDIUM: RenderingServer.SHADOW_QUALITY_SOFT_LOW, Quality.HIGH: RenderingServer.SHADOW_QUALITY_SOFT_HIGH,
}
## Da quale livello in su si accende ogni effetto.
const EFFECTS: Dictionary[StringName, int] = {&"ssao_enabled": Quality.MEDIUM, &"ssil_enabled": Quality.HIGH}
const LENS: Dictionary[StringName, int] = {&"dof_blur_far_enabled": Quality.MEDIUM, &"dof_blur_near_enabled": Quality.MEDIUM}


## Le grafiche integrate dal nome: con Direct3D 12 quelle con un po' di memoria riservata si dichiarano dedicate. Le Radeon integrate
## finiscono con «Graphics»; le Intel dedicate sono le Arc A e B con il numero.
const INTEGRATED: String = "(?i)radeon(?!.*\\bpro\\b).*graphics\\s*$|intel(?!.*\\barc\\b.*\\b(a\\d{3}|b[5-9]\\d{2}))|adreno|qualcomm|microsoft basic"


## Al primo avvio: una grafica integrata parte leggera, il resto parte bene.
static func suggested() -> Quality:
	return suggested_for(RenderingServer.get_video_adapter_type(), RenderingServer.get_video_adapter_name())


static func suggested_for(type: RenderingDevice.DeviceType, adapter: String) -> Quality:
	if RegEx.create_from_string(INTEGRATED).search(adapter) != null:
		return Quality.LOW
	match type:
		RenderingDevice.DEVICE_TYPE_DISCRETE_GPU:
			return Quality.HIGH
		RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
			return Quality.LOW
	return Quality.MEDIUM


static func apply(window: Window, level: Quality) -> void:
	window.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if level == Quality.HIGH or ArtDirection.is_light_renderer() else Viewport.SCALING_3D_MODE_FSR
	window.scaling_3d_scale = SCALE[level]
	window.msaa_3d = Viewport.MSAA_4X if level == Quality.HIGH else Viewport.MSAA_2X
	RenderingServer.directional_shadow_atlas_set_size(SUN_SHADOW[level], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SOFTNESS[level])
	RenderingServer.positional_soft_shadow_filter_set_quality(SOFTNESS[level])


static func tame(air: Environment, level: Quality) -> void:
	_tame(air, EFFECTS, level)


static func tame_lens(lens: CameraAttributes, level: Quality) -> void:
	if lens is CameraAttributesPractical:
		_tame(lens, LENS, level)


## Spegne sotto il livello e, risalendo, riaccende solo quello che la scena aveva acceso.
static func _tame(thing: Resource, switches: Dictionary[StringName, int], level: Quality) -> void:
	for property: StringName in switches:
		var is_on: bool = thing.get(property)
		if not thing.has_meta(property):
			thing.set_meta(property, is_on)
		thing.set(property, (thing.get_meta(property) as bool) and level >= switches[property])
