class_name InteriorBuilder
extends ZoneBuilder
## Una stanza come casa di bambola: il guscio (pavimento, muri, finestre, passaggi) è un modello già pronto fatto da tools/voxel/modelli/stanze.mjs;
## qui si mettono gli arredi, leggendo i codici dell'originale. Le caselle vicine con lo stesso codice diventano un mobile solo.

## Il motel ha sei camere uguali: stessa pianta, stesso guscio.
const MOTEL_ROOM: String = "in_stanza"
const SHELL: String = "stanze/"
## Da dove guarda la camera, in gradi: nessuno le volta le spalle più di così.
const VIEW_YAW: float = 28.0
const MOST_AWAY: float = 42.0

## Tutte le stanze raggiungibili da Aldoria.
const ROOMS: PackedStringArray = [
	"in_castle", "in_smith", "in_tavern", "in_temple", "in_alch", "in_house1", "in_house2", "in_house3", "in_library", "in_caserma", "in_capanna",
	"in_panetteria", "in_sartoria", "cas_galleria", "cas_consiglio", "cas_cucine", "cas_appartamenti", "in_municipio", "in_osservatorio", "in_scuderia",
	"in_motel", "in_casino", "in_gazzetta", "in_serraglio", "lib_archivio", "tav_camere", "tav_cantina", "tem_cripta", "casino_vip", "bar_dorm",
	"oss_cupola", "mun_piano", "in_motel2", "cas_armeria", "cas_passaggio", "cas_archivio", "cas_prigioni", "cas_cripta",
	"in_stanza1", "in_stanza2", "in_stanza3", "in_stanza4", "in_stanza5", "in_stanza6",
]

## Come si legge una riga: [contro un muro alto, in mezzo alla stanza, quante varianti, quante caselle al massimo, quarti di giro in mezzo].
## Nei nomi {w} e {h} sono le misure in caselle e {k} la variante. Zero caselle: tutto il gruppo è un mobile solo; una: un mobile per casella.
const THINGS: Dictionary[String, Array] = {
	"p": ["mobili/pianta_{k}", "", 3, 1], "T": ["mobili/tavolino_{k}", "", 2, 1], "S": ["mobili/libreria_{w}", "mobili/scaffale_{w}_{k}", 2, 0],
	"b": ["arredi/barrel_{k}", "", 2, 1], "k": ["arredi/crate_{k}", "", 3, 1], "B": ["mobili/letto_{w}x{h}_{k}", "", 4, 0], "F": ["mobili/camino_0", "", 0, 1],
	"n": ["mobili/panca_{w}", "", 0, 0, 2], "w": ["mobili/rastrelliera_{w}", "", 0, 2], "H": ["mobili/scrittoio_1", "", 0, 1], "0": ["mobili/scrittoio_2", "", 0, 0],
	"Y": ["mobili/busto_{k}", "", 2, 1], "ʘ": ["mobili/mappe", "", 0, 0], "ŝ": ["mobili/rotoli", "", 0, 1], "m": ["mobili/sgabello", "", 0, 1],
	"_": ["mobili/cassettone", "", 0, 1], "ɱ": ["mobili/armadio_1", "", 0, 1], "<": ["mobili/armadio_2", "", 0, 0], "$": ["mobili/divano", "", 0, 0], "o": ["mobili/fioriera", "", 0, 1],
	"!": ["mobili/stendardo", "", 0, 1], "*": ["mobili/candelabro", "", 0, 1], "ċ": ["mobili/candele", "", 0, 1], "|": ["mobili/pendola", "", 0, 1], ",": ["tana/brazier", "", 0, 1],
	"ŧ": ["mobili/armatura_0", "", 0, 1], "7": ["mobili/armatura_1", "", 0, 1], "8": ["mobili/castello_{k}", "", 2, 1], "E": ["arredi/dummy", "", 0, 1], "A": ["fucina/incudine", "", 0, 1],
	"P": ["erbe/calderone", "", 0, 1], "1": ["forno/forno", "", 0, 1], "2": ["forno/scaffale_{w}", "", 0, 0], "i": ["forno/farina_{k}", "", 2, 1],
	"3": ["sartoria/manichino_{k}", "", 4, 1], "4": ["sartoria/macchina_{k}", "", 2, 1], "ȼ": ["cucina/stufa", "", 0, 0],
	"Ƚ": ["gazzetta/pile", "", 0, 0], "Ɋ": ["gazzetta/pressa", "", 0, 0], "9": ["stalla/divisorio_{h}", "", 0, 0], ":": ["stalla/mangiatoia", "", 0, 1], "y": ["stalla/fieno_{k}", "", 2, 1], "d": ["stalla/selle", "", 0, 1],
	"Ş": ["serraglio/scaffale_{k}", "", 2, 0], "ȹ": ["serraglio/nido_{k}", "", 2, 1], "ƀ": ["serraglio/banco", "", 0, 0], "ħ": ["stalla/fieno_1", "", 0, 1], "ȸ": ["stalla/mangiatoia", "", 0, 1],
	"Ѫ": ["serraglio/altare", "", 0, 1], "Ѡ": ["serraglio/vasca", "", 0, 1], "ɐ": ["serraglio/palo", "", 0, 1],
	"M": ["casino/slot_{k}", "", 3, 1], "R": ["casino/roulette", "", 0, 0], "Q": ["casino/carte", "", 0, 0], "Z": ["casino/dadi", "", 0, 1],
	"5": ["cielo/telescopio", "", 0, 1], "6": ["cielo/globo", "", 0, 1], "ʭ": ["cripta/tomba_{k}", "", 3, 1], "ø": ["cripta/sarcofago", "", 0, 0], "ğ": ["cripta/guardiana", "", 0, 1],
	"ƥ": ["castello/ritratto_{k}", "", 3, 1], "ƪ": ["castello/ritratto_3", "", 0, 1], "ǁ": ["cella/pagliericcio", "", 0, 1], "ɯ": ["cella/macerie_{k}", "", 2, 1],
}
## Quello che in una stanza vuol dire un'altra cosa: lo stesso codice è una colonna nel castello e una pianta in casa.
const HERE: Dictionary[String, Dictionary] = {
	"in_castle": {"K": ["castello/troni", "", 0, 0], "p": ["castello/colonna", "", 0, 1], "T": ["castello/consolle", "", 0, 1], "S": ["mobili/libreria_reale_{w}", "", 0, 0]},
	"in_smith": {"F": ["fucina/forgia", "", 0, 0], "k": ["fucina/carbone", "", 0, 0], "b": ["fucina/tempra", "", 0, 0], "C": ["fucina/banco", "", 0, 1]},
	"in_tavern": {"b": ["taverna/botti_{w}", "", 0, 0], "C": ["taverna/bancone", "", 0, 0], "T": ["taverna/tavolo_{k}", "", 3, 0]},
	"in_temple": {"X": ["tempio/altare", "", 0, 0], "n": ["tempio/panca", "", 0, 0, 2], "p": ["tempio/gigli", "", 0, 1]},
	"in_alch": {"S": ["erbe/scaffale", "", 0, 0], "C": ["erbe/bancone", "", 0, 0]},
	"in_house1": {"T": ["mobili/tavolo_famiglia", "", 0, 0], "S": ["mobili/credenza_{w}", "", 0, 0]},
	"in_house2": {"T": ["mobili/tavolo_rotto", "", 0, 0], "S": ["mobili/scaffale_rotto", "", 0, 0]},
	"in_house3": {"S": ["mobili/credenza_{w}", "", 0, 0]},
	"in_library": {"T": ["mobili/lettura_{k}", "", 2, 0]},
	"in_caserma": {"T": ["mobili/mensa_{w}", "", 0, 0]},
	"in_capanna": {"T": ["mobili/tavolo_famiglia", "", 0, 0], "S": ["mobili/credenza_{w}", "", 0, 0]},
	"in_panetteria": {"T": ["forno/impasto", "", 0, 0], "C": ["forno/bancone_{w}", "", 0, 0]},
	"in_sartoria": {"C": ["sartoria/bancone", "", 0, 0], "S": ["sartoria/stoffe", "", 0, 0]},
	"cas_consiglio": {"T": ["castello/consiglio", "", 0, 0], "n": ["castello/seggi_{w}", "", 0, 0], "F": ["mobili/camino_1", "", 0, 1], "S": ["mobili/libreria_reale_{w}", "", 0, 0]},
	"cas_cucine": {"T": ["cucina/tavolo_{k}", "", 2, 0], "C": ["cucina/piano_{w}", "", 0, 0], "p": ["cucina/erbe", "", 0, 1]},
	"cas_appartamenti": {"B": ["mobili/letto_1x1_1", "", 0, 0], "T": ["mobili/telo_1", "", 0, 1], "ɯ": ["mobili/telo_{k}", "", 3, 1], "F": ["mobili/camino_1", "", 0, 1]},
	"cas_armeria": {"T": ["castello/tavolo_armi", "", 0, 0]},
	"in_municipio": {"K": ["municipio/seggio", "", 0, 0], "0": ["municipio/banco", "", 0, 0], "C": ["municipio/sportello_{k}", "", 2, 0], "!": ["mobili/stendardo_verde", "", 0, 1]},
	"mun_piano": {"F": ["mobili/camino_1", "", 0, 1]},
	"in_osservatorio": {"_": ["mobili/cassettone_basso", "", 0, 1]},
	"in_motel": {"n": ["motel/divani_{k}", "", 2, 0], "C": ["motel/reception", "", 0, 0], "T": ["motel/tavolino", "", 0, 0]},
	"in_casino": {"C": ["casino/bar", "", 0, 0]},
	"casino_vip": {"C": ["casino/bar", "", 0, 0], "T": ["mobili/tavolino_2", "", 0, 1], "n": ["mobili/poltrona", "", 0, 1]},
	"in_gazzetta": {"T": ["gazzetta/tavolo_{w}_{k}", "", 2, 0], "S": ["gazzetta/scaffale", "", 0, 0], "ʘ": ["mobili/leggio", "", 0, 1]},
	"tav_cantina": {"b": ["taverna/botti_{w}", "arredi/barrel_{k}", 2, 1]},
	"tem_cripta": {"X": ["cripta/altare", "", 0, 0]},
	"bar_dorm": {"k": ["mobili/baule", "", 0, 1]},
	"oss_cupola": {"6": ["cielo/armillare", "", 0, 0]},
}
## Singoli mobili che la regola non sa: caselle, modello.
const EXCEPTIONS: Dictionary[String, Dictionary] = {
	"cas_appartamenti": {Rect2i(1, 1, 2, 2): "mobili/letto_reale"},
	"in_osservatorio": {Rect2i(5, 1, 2, 1): "cielo/telescopio_grande"},
	"cas_cripta": {Rect2i(6, 11, 2, 1): "cripta/tomba_lunga"},
}
const FENCE: String = "Ǯ"
const BARS: String = "ǂ"
## Le cose posate che non fermano il passo.
const LOOSE: Dictionary[String, String] = {"ch": "tana/chest", "carte47": "taverna/carte", "stash": "mobili/baule", "mest47": "fucina/banco"}
## Le copie della Gazzetta sparse per la redazione, una girata diversa dall'altra.
const NEWSPAPER: String = "a1gz"
const SECRETS: Dictionary[String, String] = {"note": "segreti/nota", "book": "segreti/libro", "box": "segreti/cassetta"}


## Un arredo posato: quale modello, su quali caselle, girato di quanti quarti.
class Furnishing extends RefCounted:
	var model: String
	var cells: Rect2i
	var quarters: int = 0
	var place: Transform3D


## Gli arredi, uno per uno. Le caselle dicono anche che cosa ferma il passo.
var furnishings: Array[Furnishing] = []
## Il rettangolo dove si sta, in caselle, senza l'uscita.
var floor_area: Rect2i
var light: RoomLight
## Quanto sono alti i muri a nord e a ovest, in metri.
var wall_height: float = 0.0
var _things: Dictionary[String, Array] = {}


static func ids() -> PackedStringArray:
	return ROOMS


static func knows(zone_id: String) -> bool:
	return zone_id in ROOMS


func _compose() -> void:
	light = RoomLight.of(_zone.id)
	floor_area = _measure()
	_things = THINGS.duplicate()
	_things.merge(HERE.get(_kind(), {}) as Dictionary, true)
	_put(SHELL + _kind(), 0.0, 0.0)
	wall_height = VoxelModel.named(SHELL + _kind()).height
	var done: Dictionary[Vector2i, bool] = {}
	for y: int in _grid.size:
		for x: int in _grid.size:
			var code: String = _code(x, y)
			if code != "" and not done.has(Vector2i(x, y)):
				_furnish(code, _group(code, x, y, done))
	_place_loose()


func soil_tint() -> Image:
	return null


## Dove si ritrova chi è appena entrato da un passaggio: la casella libera lì accanto più vicina al centro della stanza.
func threshold_of(way: ZoneData.Entity) -> Vector2:
	var door := Vector2i(way.at.floor())
	var centre: Vector2 = Vector2(floor_area.position) + Vector2(floor_area.size) * 0.5
	var best: Vector2 = way.at
	var nearest: float = INF
	for y: int in range(door.y - 1, door.y + 2):
		for x: int in range(door.x - 1, door.x + 2):
			var spot := Vector2(x + 0.5, y + 0.5)
			var far: float = spot.distance_to(centre)
			if Vector2i(x, y) != door and _is_free(x, y) and far < nearest:
				nearest = far
				best = spot
	return best


func _is_free(x: int, y: int) -> bool:
	if not _grid.has(x, y) or not _is_floor(x, y) or _code(x, y) != "":
		return false
	for who: ZoneData.Entity in _zone.entities:
		if who.at.distance_to(Vector2(x + 0.5, y + 0.5)) < 0.8:
			return false
	return true


## Verso dove guarda chi abita la stanza: il centro, ma senza dare le spalle a chi gioca. Chi sta dietro un banco guarda i clienti.
func facing_of(who: ZoneData.Entity) -> float:
	return _facing(who)


func _facing(who: ZoneData.Entity) -> float:
	var view: float = deg_to_rad(VIEW_YAW)
	var to_centre: Vector2 = Vector2(floor_area.position) + Vector2(floor_area.size) * 0.5 - who.at
	var turn: float = view if to_centre.length() < 1.0 else atan2(to_centre.x, to_centre.y)
	for distance: int in range(1, 4):
		if _code(floori(who.at.x), floori(who.at.y) + distance) in ["C", "0", "ƀ", "A"]:
			turn = 0.0
			break
	return view + clampf(wrapf(turn - view, -PI, PI), -deg_to_rad(MOST_AWAY), deg_to_rad(MOST_AWAY))


func _kind() -> String:
	return MOTEL_ROOM + "1" if _zone.id.begins_with(MOTEL_ROOM) else _zone.id


func _code(x: int, y: int) -> String:
	return _grid.decor[_grid.index(Vector2i(x, y))] if _grid.has(x, y) else ""


## La casella dell'uscita sta dentro il muro sud: non conta come pavimento.
func _measure() -> Rect2i:
	var area := Rect2i()
	for y: int in _grid.size:
		for x: int in _grid.size:
			if _grid.at(x, y) in [TileGrid.Tile.WALL, TileGrid.Tile.VOID] or _is_exit(x, y):
				continue
			var cell := Rect2i(x, y, 1, 1)
			area = cell if area.size == Vector2i.ZERO else area.merge(cell)
	return area


func _is_exit(x: int, y: int) -> bool:
	for who: ZoneData.Entity in _zone.entities:
		if who.kind == ZoneData.PASSAGE and who.state == ZoneData.EXIT and Vector2i(who.at.floor()) == Vector2i(x, y):
			return true
	return false


## Il rettangolo più largo di caselle con lo stesso codice, a partire da quella in alto a sinistra.
func _group(code: String, x: int, y: int, done: Dictionary[Vector2i, bool]) -> Rect2i:
	var wide: int = 1
	while _code(x + wide, y) == code and not done.has(Vector2i(x + wide, y)):
		wide += 1
	var deep: int = 1
	while range(wide).all(func(step: int) -> bool: return _code(x + step, y + deep) == code):
		deep += 1
	for row: int in deep:
		for column: int in wide:
			done[Vector2i(x + column, y + row)] = true
	return Rect2i(x, y, wide, deep)


func _furnish(code: String, cells: Rect2i) -> void:
	var exceptions: Dictionary = EXCEPTIONS.get(_kind(), {})
	if exceptions.has(cells):
		_set_down(exceptions[cells] as String, cells, 0)
		return
	if code == FENCE:
		_fence(cells)
		return
	if code == BARS:
		_bars(cells)
		return
	if not _things.has(code):
		push_error("in «%s» il codice «%s» non ha un arredo" % [_zone.id, code])
		return
	var rule: Array = _things[code]
	var most: int = rule[3]
	var runs_down: bool = _quarters(cells, 0) % 2 == 1
	if code == "b" and _kind() == "tav_cantina":
		most = 3 if cells.position.y == floor_area.position.y or cells.size.x > 1 else 1
	for piece: Rect2i in _split(cells, most, runs_down):
		_furnish_piece(rule, piece, cells)


## Un gruppo lungo diventa più mobili uguali in fila.
static func _split(cells: Rect2i, most: int, runs_down: bool) -> Array[Rect2i]:
	var pieces: Array[Rect2i] = []
	if most == 0:
		pieces.append(cells)
	elif most == 1:
		for y: int in cells.size.y:
			for x: int in cells.size.x:
				pieces.append(Rect2i(cells.position + Vector2i(x, y), Vector2i.ONE))
	else:
		var long: int = cells.size.y if runs_down else cells.size.x
		for start: int in range(0, long, most):
			var size: int = mini(most, long - start)
			pieces.append(Rect2i(cells.position + Vector2i(0, start), Vector2i(cells.size.x, size)) if runs_down else Rect2i(cells.position + Vector2i(start, 0), Vector2i(size, cells.size.y)))
	return pieces


func _furnish_piece(rule: Array, cells: Rect2i, group: Rect2i) -> void:
	var quarters: int = _quarters(cells, rule[4] as int if rule.size() > 4 else 0)
	var is_by_wall: bool = quarters == 1 or (quarters == 0 and cells.position.y == floor_area.position.y)
	var pattern: String = rule[0] if is_by_wall or rule[1] == "" else rule[1]
	var across: Vector2i = Vector2i(cells.size.y, cells.size.x) if quarters % 2 == 1 else cells.size
	var kinds: int = rule[2]
	var variant: int = 0
	if kinds > 0:
		variant = posmod(cells.position.x * 3 + cells.position.y * 5 + floori(cells.position.x / 4.0), kinds)
	var model_name: String = pattern.format({"w": across.x, "h": across.y, "k": variant})
	match model_name:
		"castello/colonna" when quarters == 3:
			model_name = "castello/colonna_segata" # a est, verso chi guarda, la colonna è segata come il muro
		"castello/seggi_8" when group.position.y > 3:
			quarters = 2
	_set_down(model_name, cells, quarters)


## Contro quale muro sta: di quanti quarti si gira perché il davanti guardi la stanza.
func _quarters(cells: Rect2i, free: int) -> int:
	if cells.position.y == floor_area.position.y:
		return 0
	if cells.size.x == 1 and cells.position.x == floor_area.position.x:
		return 1
	if cells.size.x == 1 and cells.end.x == floor_area.end.x:
		return 3
	if cells.size.y == 1 and cells.end.y == floor_area.end.y:
		return 2
	return free


func _set_down(model_name: String, cells: Rect2i, quarters: int) -> void:
	var thing := Furnishing.new()
	thing.model = model_name
	thing.cells = cells
	thing.quarters = quarters
	var middle: Vector2 = Vector2(cells.position) + Vector2(cells.size) * 0.5
	thing.place = Transform3D(Basis(Vector3.UP, quarters * PI * 0.5).orthonormalized(), _point(middle.x, middle.y))
	furnishings.append(thing)
	_batch.add(model_name, thing.place)


## I recinti del serraglio: un paletto per casella e mezza staccionata verso ogni vicino.
func _fence(cells: Rect2i) -> void:
	for y: int in range(cells.position.y, cells.end.y):
		for x: int in range(cells.position.x, cells.end.x):
			_set_down("serraglio/paletto", Rect2i(x, y, 1, 1), 0)
			for quarters: int in 4:
				var step: Vector2i = [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN][quarters]
				if _code(x + step.x, y + step.y) == FENCE:
					_set_down("serraglio/staccionata", Rect2i(x, y, 1, 1), quarters)


## Le sbarre delle celle: dove la fila si interrompe c'è la porta, aperta.
func _bars(cells: Rect2i) -> void:
	for x: int in range(cells.position.x, cells.end.x):
		var y: int = cells.position.y
		_set_down("cella/sbarre", Rect2i(x, y, 1, 1), 0)
		if not _is_floor(x - 1, y):
			_set_down("cella/stipite", Rect2i(x, y, 1, 1), 0)
		if not _is_floor(x + 1, y):
			_set_down("cella/stipite", Rect2i(x, y, 1, 1), 2)
		if _code(x + 1, y) == "" and _code(x + 2, y) == BARS and _is_floor(x + 1, y):
			_set_down("cella/porta", Rect2i(x + 1, y, 1, 1), 0)


func _is_floor(x: int, y: int) -> bool:
	return not _grid.at(x, y) in [TileGrid.Tile.WALL, TileGrid.Tile.VOID]


func _place_loose() -> void:
	for who: ZoneData.Entity in _zone.entities:
		if who.kind == NEWSPAPER:
			var turn: int = _dice(floori(who.at.x), floori(who.at.y), 628)
			_batch.add("gazzetta/foglio_%d" % (turn % 2), Transform3D(Basis(Vector3.UP, turn * 0.01), _point(who.at.x, who.at.y)))
		elif who.kind == "ch":
			_put_loose(LOOSE[who.kind], who.at.x, who.at.y, _loose_quarters(who))
		elif LOOSE.has(who.kind):
			_batch.add(LOOSE[who.kind], Transform3D(Basis(Vector3.UP, _loose_quarters(who) * PI * 0.5).orthonormalized(), _point(who.at.x, who.at.y)))
		elif who.kind == "secret" and SECRETS.has(who.look):
			_batch.add(SECRETS[who.look], Transform3D(Basis(Vector3.UP, 0.4), _point(who.at.x, who.at.y)))


## Un baule accostato a un muro guarda la stanza, come i mobili.
func _loose_quarters(who: ZoneData.Entity) -> int:
	return _quarters(Rect2i(Vector2i(who.at.floor()), Vector2i.ONE), 0)
