class_name VoxelLook
extends Resource
## Come la luce tocca i voxel: una riga per materia, nello stesso ordine di `MATERIAL` in `tools/voxel/griglia.mjs`.

const NAMES: PackedStringArray = [
	"vernice", "pietra", "intonaco", "legno", "tegola", "stoffa", "cuoio", "metallo", "oro", "foglia",
	"erba", "pelle", "capelli", "terra", "osso", "gemma", "fuoco", "vetro", "acqua", "taglio",
]
static var solid_material: ShaderMaterial = preload("res://resources/voxel/materials/solid.tres")
## I corpi hanno il loro materiale: il taglio che apre muri e chiome non deve toccarli.
static var figure_material: ShaderMaterial = solid_material.duplicate()
static var clear_material: ShaderMaterial = preload("res://resources/voxel/materials/clear.tres")

## Ruvidità, metallo, riflesso, grana per voxel.
@export var look: PackedVector4Array = [
	Vector4(0.62, 0.0, 0.45, 0.07), Vector4(0.88, 0.0, 0.35, 0.13), Vector4(0.94, 0.0, 0.25, 0.05), Vector4(0.72, 0.0, 0.4, 0.13),
	Vector4(0.7, 0.0, 0.45, 0.10), Vector4(0.95, 0.0, 0.2, 0.08), Vector4(0.66, 0.0, 0.45, 0.10), Vector4(0.36, 0.6, 0.6, 0.06),
	Vector4(0.34, 0.45, 0.8, 0.06), Vector4(0.80, 0.0, 0.3, 0.17), Vector4(0.90, 0.0, 0.25, 0.15), Vector4(0.62, 0.0, 0.4, 0.035),
	Vector4(0.75, 0.0, 0.35, 0.13), Vector4(0.96, 0.0, 0.2, 0.14), Vector4(0.7, 0.0, 0.4, 0.07), Vector4(0.10, 0.0, 0.7, 0.05),
	Vector4(0.9, 0.0, 0.2, 0.10), Vector4(0.05, 0.0, 0.6, 0.0), Vector4(0.08, 0.0, 0.6, 0.0), Vector4(0.95, 0.0, 0.2, 0.05),
]
## Usura dei bordi, macchie larghe, smusso, giunto fra i cubetti.
@export var wear: PackedVector4Array = [
	Vector4(0.45, 0.05, 0.6, 0.05), Vector4(0.40, 0.10, 0.7, 0.05), Vector4(0.22, 0.05, 0.5, 0.03), Vector4(0.42, 0.10, 0.6, 0.05),
	Vector4(0.42, 0.07, 0.7, 0.05), Vector4(0.18, 0.05, 0.4, 0.05), Vector4(0.40, 0.08, 0.6, 0.04), Vector4(0.55, 0.05, 0.9, 0.05),
	Vector4(0.55, 0.05, 0.9, 0.06), Vector4(0.30, 0.10, 0.6, 0.10), Vector4(0.22, 0.12, 0.5, 0.08), Vector4(0.10, 0.02, 0.6, 0.04),
	Vector4(0.25, 0.05, 0.6, 0.06), Vector4(0.20, 0.12, 0.5, 0.05), Vector4(0.35, 0.06, 0.6, 0.04), Vector4(0.60, 0.05, 1.0, 0.10),
	Vector4(0.0, 0.0, 0.0, 0.0), Vector4(0.0, 0.0, 0.0, 0.0), Vector4(0.0, 0.0, 0.0, 0.0), Vector4(0.10, 0.05, 0.3, 0.02),
]
## Lo shader dei voxel solidi: di solito quello con la luce vera.
@export var shader: Shader = preload("res://shaders/voxel.gdshader")
@export var clear_shader: Shader = preload("res://shaders/voxel_clear.gdshader")
## Altri parametri dello shader dei voxel (occlusione, bagnato, tinta…).
@export var solid: Dictionary[StringName, Variant] = {}
## Parametri dell'acqua e del vetro.
@export var clear: Dictionary[StringName, Variant] = {}


## Dà al suolo le tinte di una zona larga [param extent] metri. Senza immagine il suolo torna di un colore solo.
static func tint_soil(image: Image, extent: float) -> void:
	solid_material.set_shader_parameter(&"soil_extent", 0.0 if image == null else extent)
	solid_material.set_shader_parameter(&"soil_tint", null if image == null else ImageTexture.create_from_image(image))


## Apre muri e chiome fra la telecamera e [param center], in un cerchio largo [param radius] metri. Zero richiude.
## [param to_the_ground] toglie tutto fino al suolo, anche a un passo dall'eroe: serve con le rocce, che dentro sono vuote.
static func open_view(center: Vector3, radius: float, to_the_ground: bool = false) -> void:
	solid_material.set_shader_parameter(&"opening_depth", 0.74 if to_the_ground else 0.35)
	solid_material.set_shader_parameter(&"opening_front", 0.45 if to_the_ground else 1.1)
	solid_material.set_shader_parameter(&"opening", Vector4(center.x, center.y, center.z, radius))


## Quanto brillano vetri e fiamme: di notte di più. [param evening], da 0 a 1, accende le finestre di chi è in casa.
static func shine(amount: float, evening: float = 0.0) -> void:
	solid_material.set_shader_parameter(&"evening", evening)
	solid_material.set_shader_parameter(&"glow", amount)
	figure_material.set_shader_parameter(&"glow", amount)


## Tutti i modelli usano gli stessi due materiali: cambiandoli cambia tutto il mondo.
func apply() -> void:
	for material: ShaderMaterial in [solid_material, figure_material]:
		material.shader = shader
		material.set_shader_parameter(&"look", look)
		material.set_shader_parameter(&"wear", wear)
		for key: StringName in solid:
			material.set_shader_parameter(key, solid[key])
	clear_material.shader = clear_shader
	for key: StringName in clear:
		clear_material.set_shader_parameter(key, clear[key])
