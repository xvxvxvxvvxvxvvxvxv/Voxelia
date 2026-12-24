@abstract
class_name ZoneBuilder
extends RefCounted
## Monta una zona dai suoi dati: terreno, edifici, decorazioni, personaggi, luci.
## Ogni luogo ha il suo costruttore, che riempie [method _compose]. Le regioni che mancano arrivano con la tappa 4.

const TILE: float = VoxelModel.TILE

var _zone: ZoneData
var _grid: TileGrid
var _batch := ModelBatch.new()
## Le cose che cambiano mentre si gioca: forzieri, erbe, terra smossa. Nella partita le disegna [ThingsView].
var _loose := ModelBatch.new()
## Quanto è girata ognuna, in radianti, per casella.
var turns: Dictionary[Vector2i, float] = {}
## Le luci fisse: [posto, raggio, colore, forza].
var lights: Array[Array] = []


func _init(zone: ZoneData) -> void:
	_zone = zone
	_grid = zone.grid
	_compose()


## Vero se la zona ha già un costruttore.
static func knows(zone_id: String) -> bool:
	return zone_id in ["town", "forest"] or InteriorBuilder.knows(zone_id)


## Il costruttore giusto per una zona.
static func of(zone: ZoneData) -> ZoneBuilder:
	match zone.id:
		"town":
			return TownBuilder.new(zone)
		"forest":
			return ForestBuilder.new(zone)
	if InteriorBuilder.knows(zone.id):
		return InteriorBuilder.new(zone)
	push_error("la zona «%s» non ha ancora un costruttore" % zone.id)
	return null


## Tutti i modelli che servono a una zona, per controllare che ci siano.
static func model_paths(zone: ZoneData) -> PackedStringArray:
	var builder: ZoneBuilder = ZoneBuilder.of(zone)
	var names: PackedStringArray = builder._batch.model_names()
	names.append_array(builder._loose.model_names())
	for who: ZoneData.Entity in zone.entities:
		if who.model != "" and not who.model in names:
			names.append(who.model)
	return names


@abstract func _compose() -> void


## Le tinte del suolo, una per casella: sfumano da una all'altra. Null dove il terreno ha un colore solo.
func soil_tint() -> Image:
	return null


## Aggiunge tutto a [param parent], tranne i nemici. Con [param for_show] il luogo è solo da guardare: ci sono anche le persone, ferme ai
## loro posti, e le cose che nella partita si muovono; senza, le mette chi la tiene.
func build(parent: Node3D, for_show: bool = true) -> void:
	_batch.build(parent)
	lights.append_array(_batch.lights())
	if not for_show:
		return
	_loose.build(parent)
	lights.append_array(_loose.lights())
	for who: ZoneData.Entity in _zone.entities:
		if who.model == "" or who.kind == ZoneData.ENEMY:
			continue
		var figure := VoxelFigure.new(VoxelModel.named(who.model), hash(who.title + str(who.at)))
		figure.position = _point(who.at.x, who.at.y)
		figure.rotation.y = _facing(who)
		figure.name = who.title.validate_node_name()
		parent.add_child(figure)


static func _point(x: float, y: float) -> Vector3:
	return Vector3(x * TILE, 0.0, y * TILE)


func _put(model_name: String, x: float, y: float, quarters: int = 0) -> void:
	_batch.add(model_name, Transform3D(Basis(Vector3.UP, quarters * PI * 0.5).orthonormalized(), _point(x, y)))


func _put_loose(model_name: String, x: float, y: float, quarters: int = 0) -> void:
	turns[Vector2i(floori(x), floori(y))] = quarters * PI * 0.5
	_loose.add(model_name, Transform3D(Basis(Vector3.UP, quarters * PI * 0.5).orthonormalized(), _point(x, y)))


## Un numero che dipende solo dalla casella: la città viene uguale ogni volta.
static func _dice(x: int, y: int, faces: int, salt: int = 0) -> int:
	return posmod(hash(Vector3i(x, y, salt)), faces)


func _place_buildings(prefix: String) -> void:
	for i: int in _zone.buildings.size():
		_put(prefix + str(i), _zone.buildings[i].footprint.position.x, _zone.buildings[i].footprint.position.y)


## Da che parte guarda un personaggio, in radianti.
func _facing(_who: ZoneData.Entity) -> float:
	return 0.0
