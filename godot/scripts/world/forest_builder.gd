class_name ForestBuilder
extends ZoneBuilder
## La Foresta di Elmwood. Nei dati ogni casella dice da sola cosa porta: «₪», una lettera (che cosa c'è) e una cifra (che terreno ha sotto).

const MARK: String = "₪"
const BRIDGE: String = "~"
const GREAT_OAK: String = "E"
const PALISADE: String = "K"
## Una lettera, un modello: il secondo numero dice fra quante varianti scegliere (0: ce n'è una sola).
const THINGS: Dictionary[String, Array] = {
	"O": ["bosco/quercia", 4], "P": ["bosco/pino", 3], "B": ["bosco/betulla", 3], "Z": ["bosco/bordo", 3], "U": ["bosco/cespuglio", 3],
	"R": ["bosco/roccia", 3], "W": ["bosco/rovina", 3], "l": ["bosco/tronco", 2], "u": ["bosco/funghi", 2], "g": ["bosco/menhir", 2],
	"y": ["bosco/canne", 2], "k": ["bosco/ossa", 0], "a": ["bosco/altare", 0], "f": ["tana/campfire", 0], "t": ["bosco/tenda", 0],
	"e": ["tana/totem", 0], "w": ["bosco/legna", 0], "x": ["bosco/pelli", 0], "i": ["bosco/cartello", 0],
}
const TREES: String = "OPBZ"
## Quelle che si possono girare a caso senza che sembrino messe male.
const ANY_TURN: String = "OPBZURuyk"
## Le cose con cui si interagisce, al loro posto.
const ENTITIES: Dictionary[String, String] = {"res": "bosco/erba_lunare", "ch": "tana/chest", "dig": "aldoria/dig"}

enum Soil { GRASS, DIRT, SLABS }

const FLOWERS: String = "2"
const FERNS: String = "3"
const SOILS: Dictionary[String, Soil] = {"1": Soil.DIRT, "7": Soil.DIRT, "4": Soil.SLABS}
## Quanto il suolo si scurisce o si scalda, per cifra di terreno.
const TINTS: Dictionary[String, Color] = {
	"": Color(0.80, 0.92, 0.70), "2": Color(1.02, 1.04, 0.82), "3": Color(0.56, 0.74, 0.54), "6": Color(1.10, 1.02, 0.80),
	"1": Color(0.88, 0.94, 0.74), "4": Color(0.74, 0.86, 0.72), "7": Color(0.92, 0.90, 0.70),
}
const FAMILIES: Dictionary[Soil, String] = {Soil.DIRT: "terreno/sentiero_", Soil.SLABS: "terreno/prato_"}


## La lettera di un codice, vuota se dice solo il terreno.
static func thing_of(code: String) -> String:
	if not code.begins_with(MARK):
		return code
	return "" if code[1].is_valid_int() else code[1]


## La cifra del terreno, vuota se è erba qualunque. La Grande Quercia ha una cifra in più: dice quale dei suoi nove pezzi è.
static func soil_of(code: String) -> String:
	if not code.begins_with(MARK):
		return ""
	var place: int = 1 if code[1].is_valid_int() else (3 if code[1] == GREAT_OAK else 2)
	return code[place] if code.length() > place else ""


static func knows(thing: String) -> bool:
	return THINGS.has(thing) or thing in [BRIDGE, GREAT_OAK, PALISADE]


func _compose() -> void:
	_lay_ground()
	_place_buildings("bosco/edificio_")
	_place_things()
	_place_entities()


func soil_tint() -> Image:
	var image := Image.create_empty(_grid.size, _grid.size, false, Image.FORMAT_RGBF)
	for y: int in _grid.size:
		for x: int in _grid.size:
			image.set_pixel(x, y, TINTS[soil_of(_code(x, y))])
	return image


func _code(x: int, y: int) -> String:
	return _grid.decor[_grid.index(Vector2i(x, y))]


func _thing(x: int, y: int) -> String:
	return thing_of(_code(x, y)) if _grid.has(x, y) else ""


func _lay_ground() -> void:
	var size: int = _grid.size
	var land: PackedByteArray = []
	var covers: Dictionary[Soil, PackedByteArray] = {}
	land.resize(size * size)
	for soil: Soil in FAMILIES:
		covers[soil] = PackedByteArray()
		covers[soil].resize(size * size)
	for i: int in size * size:
		var is_water: bool = _grid.terrain[i] == TileGrid.Tile.WATER or _grid.decor[i] == BRIDGE
		land[i] = 0 if is_water else 1
		var soil: Soil = SOILS.get(soil_of(_grid.decor[i]), Soil.GRASS)
		if soil != Soil.GRASS:
			covers[soil][i] = 1
	for y: int in range(-1, size):
		for x: int in range(-1, size):
			var shore: int = CornerTiles.mask_at(land, size, x, y)
			if shore != CornerTiles.FULL:
				_lay("terreno/sponda_", shore, x, y, 2)
				continue
			var dirt: int = CornerTiles.mask_at(covers[Soil.DIRT], size, x, y)
			var slabs: int = CornerTiles.mask_at(covers[Soil.SLABS], size, x, y)
			# Dove sentiero e lastre si toccano la mattonella è tutta di pietra o terra: in mezzo non cresce una riga d'erba.
			if slabs != 0:
				_lay(FAMILIES[Soil.SLABS], slabs | dirt, x, y, 4)
			else:
				_lay(FAMILIES[Soil.DIRT], dirt, x, y, 4)
			if (dirt | slabs) == 0:
				_grow(x, y)


func _lay(family: String, mask: int, x: int, y: int, variants: int) -> void:
	var piece: Vector2i = CornerTiles.piece_for(mask)
	# L'erba piena è la stessa per tutte le famiglie.
	var kind: String = "terreno/prato_" if mask == 0 and family != "terreno/sponda_" else family
	_batch.add("%s%d_%d" % [kind, piece.x, _dice(x, y, variants)], CornerTiles.place(x, y, piece.y))


## L'erba alta, i fiori e le felci: dipendono dal terreno della casella.
func _grow(x: int, y: int) -> void:
	if not _grid.has(x, y):
		return
	var soil: String = soil_of(_code(x, y))
	var luck: int = _dice(x, y, 100, 7)
	var place: Transform3D = CornerTiles.place(x, y, _dice(x, y, 4, 5))
	if soil == FERNS and luck < 34 and _is_soft(x, y):
		_batch.add("bosco/felce_%d" % _dice(x, y, 3, 3), place)
	elif soil == FLOWERS and luck < 80:
		_batch.add("terreno/ciuffi_%d" % _dice(x, y, 6, 3), place)
	elif luck < 40:
		_batch.add("terreno/ciuffi_%d" % (6 + _dice(x, y, 2, 3)), place)


## Una felce arriva alle ginocchia: sta solo dove intorno non ci sono già cose piantate.
func _is_soft(x: int, y: int) -> bool:
	for offset: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE] as Array[Vector2i]:
		if _thing(x + offset.x, y + offset.y) != "":
			return false
	return true


func _place_things() -> void:
	for y: int in _grid.size:
		for x: int in _grid.size:
			var thing: String = _thing(x, y)
			match thing:
				"":
					continue
				BRIDGE:
					_place_bridge(x, y)
				PALISADE:
					_place_palisade(x, y)
				GREAT_OAK:
					if _code(x, y)[2] == "4":
						_put("bosco/grande_quercia", x + 0.5, y + 0.5)
				_:
					_place_one(thing, x, y)


func _place_one(thing: String, x: int, y: int) -> void:
	if not THINGS.has(thing):
		push_error("codice sconosciuto nella foresta: «%s»" % thing)
		return
	# Verso sud e verso est, da dove si guarda, il bosco finisce con i cespugli: gli alberi coprirebbero la vista.
	if thing == "Z" and (x == _grid.size - 1 or y == _grid.size - 1):
		thing = "U"
	# Nel folto, dove non si arriva e non si vede dentro, basta un albero ogni due caselle: le chiome si toccano lo stesso.
	if thing in TREES and _is_deep(x, y) and (x + y) % 2 == 1:
		return
	var entry: Array = THINGS[thing]
	var model_name: String = entry[0]
	var variants: int = entry[1]
	if variants > 0:
		model_name += "_%d" % _dice(x, y, variants)
	_put(model_name, x + 0.5, y + 0.5, _dice(x, y, 4, 1) if thing in ANY_TURN else 0)


## Una casella di bosco circondata da altro bosco, a due passi da ogni posto dove si cammina.
func _is_deep(x: int, y: int) -> bool:
	for near_y: int in range(y - 2, y + 3):
		for near_x: int in range(x - 2, x + 3):
			if _grid.has(near_x, near_y) and not _thing(near_x, near_y) in TREES + "U":
				return false
			if _grid.has(near_x, near_y) and _thing(near_x, near_y) == "":
				return false
	return true


## Il sentiero passa sul ponte da ovest a est: il parapetto sta dove il ponte finisce di lato.
func _place_bridge(x: int, y: int) -> void:
	_put("bosco/ponte_%d" % _dice(x, y, 2), x + 0.5, y + 0.5)
	if _thing(x - 1, y) != BRIDGE:
		_put("bosco/soglia", x, y + 0.5)
	if _thing(x + 1, y) != BRIDGE:
		_put("bosco/soglia", x + 1.0, y + 0.5, 2)
	if _thing(x, y - 1) != BRIDGE:
		_put("bosco/parapetto", x + 0.5, y + 0.1)
	if _thing(x, y + 1) != BRIDGE:
		_put("bosco/parapetto", x + 0.5, y + 0.9)


func _place_palisade(x: int, y: int) -> void:
	_put("bosco/palo", x + 0.5, y + 0.5)
	for quarters: int in 4:
		var step: Vector2i = [Vector2i.RIGHT, Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN][quarters]
		if _thing(x + step.x, y + step.y) == PALISADE:
			_put("bosco/palizzata", x + 0.5, y + 0.5, quarters)


func _place_entities() -> void:
	for who: ZoneData.Entity in _zone.entities:
		if ENTITIES.has(who.kind):
			_put_loose(ENTITIES[who.kind], who.at.x, who.at.y)
