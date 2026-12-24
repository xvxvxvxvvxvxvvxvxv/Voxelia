class_name ZoneData
extends Resource
## Una zona del mondo com'è nei dati estratti: terreno, edifici, decorazioni e chi ci sta.

const FOLDER: String = "res://data/world/zones"
const INDEX: String = "res://data/world/index.json"
## Dove finiscono i modelli di ogni raccolta dell'originale.
const MODEL_FOLDERS: Dictionary[String, String] = {"personaggio": "personaggi/", "nemico": "nemici/"}
const ENEMY: String = "en"
## Un passaggio verso un'altra zona, e lo stato di quello che porta fuori.
const PASSAGE: String = "po"
const EXIT: String = "exit"


## Un edificio: la pianta in caselle e dove porta la sua porta.
class Building extends RefCounted:
	var footprint: Rect2i
	var door_x: int = -1
	var leads_to: String = ""
	## Il colore del tetto, o dei muri se un tetto non ce l'ha.
	var tint := Color("a06a4a")


## Un personaggio o una cosa con cui si interagisce, al suo posto in caselle (il centro di una casella ha la virgola).
class Entity extends RefCounted:
	var kind: String
	var title: String
	var at: Vector2
	## Per un nemico, la sua specie («goblin»).
	var enemy: String = ""
	## Il modello a voxel, vuoto se la cosa non ne ha uno suo.
	var model: String = ""
	## La voce intera com'è nei dati: dove porta un passaggio, che cosa si raccoglie, se un forziere è ricco.
	var data: Dictionary = {}
	## Dei passaggi: che cosa è («exit», «door», «up», «down», «tap»), da che parte sta («n», «s», «e», «w») e in che zona porta.
	var state: String = ""
	var face: String = ""
	var leads_to: String = ""
	## Che cosa si vede di un segreto: «note», «book», «box».
	var look: String = ""


@export var id: String = ""
## Il nome in italiano, che è anche la chiave della traduzione.
@export var title: String = ""
@export var spawn := Vector2i.ZERO
@export var grid: TileGrid
## Livello, nemici, boss e il resto della scheda della zona, come nell'originale.
@export var definition: Dictionary = {}
## Le caselle con una decorazione che nell'originale stanno sopra un sentiero.
@export var path_under_decor: PackedInt32Array = []
var buildings: Array[Building] = []
var entities: Array[Entity] = []


static var _index: Dictionary = {}


## Il nome di una zona senza caricarla, che è anche la chiave della traduzione.
static func title_of(zone_id: String) -> String:
	return _entry(zone_id).get("name", "")


## Vero per una stanza o un'altra zona al chiuso.
static func is_interior(zone_id: String) -> bool:
	return _entry(zone_id).get("interior", false)


## Il livello da cui partono i nemici di una zona aperta, prima di tenere conto dell'eroe. Zero dove non se ne incontrano.
static func start_level(zone_id: String) -> int:
	return roundi(_entry(zone_id).get("level", 0) as float)


static func _entry(zone_id: String) -> Dictionary:
	if _index.is_empty():
		_index = JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	return _index.get(zone_id, {})


static func from_file(zone_id: String) -> ZoneData:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FOLDER.path_join(zone_id + ".json")))
	var zone := ZoneData.new()
	zone.id = zone_id
	zone.title = source["name"]
	zone.definition = source["definition"]
	var spawn_cell: Array = source["spawn"]
	zone.spawn = Vector2i(roundi(spawn_cell[0] as float), roundi(spawn_cell[1] as float))
	zone.grid = TileGrid.filled(roundi(source["size"] as float), TileGrid.Tile.FLOOR)
	zone.grid.terrain = "".join(source["terrain"] as Array).to_ascii_buffer()
	for i: int in zone.grid.terrain.size():
		zone.grid.terrain[i] -= 48 # da carattere a numero
	var decor: Dictionary = source["decor"]
	for code: String in decor:
		for cell: float in decor[code]:
			zone.grid.decor[roundi(cell)] = code
	for cell: float in source.get("path_under_decor", []):
		zone.path_under_decor.append(roundi(cell))
	for entry: Dictionary in source["buildings"]:
		zone.buildings.append(_building(entry))
	for entry: Dictionary in source["entities"]:
		zone.entities.append(_entity(entry))
	return zone


static func _building(entry: Dictionary) -> Building:
	var building := Building.new()
	building.footprint = Rect2i(_int(entry, "x"), _int(entry, "y"), _int(entry, "w"), _int(entry, "h"))
	building.leads_to = entry.get("to", "")
	building.tint = Color(entry.get("roof", entry.get("wall", building.tint.to_html())) as String)
	# In qualche copia della città nei ricordi la porta non c'è: nei dati è nulla.
	building.door_x = _int(entry, "dx") if entry.get("dx") != null else -1
	return building


static func _entity(entry: Dictionary) -> Entity:
	var entity := Entity.new()
	entity.kind = entry["k"]
	entity.enemy = entry.get("t", "") if entity.kind == ENEMY else ""
	entity.data = entry
	entity.title = entry.get("n", "")
	entity.at = Vector2(entry["px"] as float, entry["py"] as float)
	entity.state = _text(entry, "st")
	# Chi esce esce verso chi guarda: nei dati l'uscita non dice da che parte sta.
	entity.face = _text(entry, "face") if entry.has("face") else ("s" if entity.state == EXIT else "")
	entity.leads_to = _text(entry, "to")
	entity.look = _text(entry, "look")
	var look: Dictionary = entry.get("m", {}) if entry.get("m") is Dictionary else {}
	if look.has("$model"):
		var model_id: String = look["$model"]
		# I nomi dei file non possono avere «@» e «.»: li cambia anche tools/voxel/catalogo.mjs.
		entity.model = MODEL_FOLDERS.get(model_id.get_slice("/", 0), "personaggi/") + model_id.get_slice("/", 1).replace("@", "_").replace(".", "_")
	return entity


static func _int(entry: Dictionary, key: String) -> int:
	return roundi(entry.get(key, 0) as float)


static func _text(entry: Dictionary, key: String) -> String:
	var value: Variant = entry.get(key)
	return value if value is String else ""
