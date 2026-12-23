@abstract
class_name ArtDirection
extends RefCounted
## Una proposta di aspetto per tutto il gioco: come si vede il mondo e come è fatta l'interfaccia.

## La chiave del nome, per le traduzioni.
@abstract func title() -> String


## Veste il palco: materia, luce, aria, obiettivo.
@abstract func dress(stage: ArtStage) -> void


## HUD e zaino di questa direzione.
@abstract func interface(hero: HeroSheet, stage: ArtStage) -> ArtInterface


## Vero se si usa il renderer leggero: niente nebbia volumetrica, riflessi, sfocatura dell'obiettivo.
static func is_light_renderer() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility"


## La forza di una luce del mondo. Il renderer leggero somma in sRGB le luci con ombra: a pari energia il mondo verrebbe troppo chiaro.
## Le piccole scene delle interfacce lì non hanno ombre, e non ne hanno bisogno.
static func lit(energy: float) -> float:
	return energy * (0.68 if is_light_renderer() else 1.0)


static func plain_material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material


static func box(size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	return node
