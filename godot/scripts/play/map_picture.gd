class_name MapPicture
extends RefCounted
## La pianta di una zona come tavola di legno intagliata: un punto per casella con il colore e l'altezza. Il rilievo lo fa lo shader
## «carved_map». Una zona si prepara una volta sola.

const WATER: float = 0.12
const PATH: float = 0.34
const GROUND: float = 0.4
const TUFT: float = 0.45
const TREE: float = 0.55
const HOUSE: float = 0.8
const WALL: float = 0.7
## Le decorazioni della città che sono alberi, siepi, cespugli o fiori. Le altre sono cose da niente: un puntino di legno.
const TOWN_TREES: String = "r"
const TOWN_GREEN: String = "hoj"
const PLANTS: String = "OPBZU"
const LEAVES: Dictionary[String, Color] = {"O": Color("6f8f45"), "P": Color("4c7350"), "B": Color("a3a54c"), "Z": Color("b5653a"), "U": Color("7f9a4d")}
const GRASS := Color("c3bd80")
const MEADOW: Dictionary[String, Color] = {"": Color("b9b878"), "2": Color("cfc584"), "3": Color("9fa968"), "6": Color("cbb87c"), "1": Color("bfb67c"), "4": Color("b4b58a"), "7": Color("c4ae78")}
const STREET := Color("e2cda2")
const STONE := Color("a99a88")
const RIVER := Color("4f8ba6")
const WOOD := Color("9a6d45")
const LAVA := Color("c8532c")
const CAVE_FLOOR := Color("d9bd8c")
const CAVE_ROCK := Color("6b4530")
const VOID := Color("3a2418")

static var _made: Dictionary[int, MapPicture] = {}
static var _shader: Shader = preload("res://shaders/ui/carved_map.gdshader")

var texture: ImageTexture
var material := ShaderMaterial.new()


## La tavola di una mappa. Finché la mappa è quella, non la rifà.
static func of(map: ZoneMap) -> MapPicture:
	var id: int = map.grid.get_instance_id()
	if not _made.has(id):
		# Se ne tengono poche: la zona, i suoi interni, il piano di prima.
		if _made.size() >= 6:
			_made.erase(_made.keys()[0])
		_made[id] = MapPicture.new(map)
	return _made[id]


func _init(map: ZoneMap) -> void:
	var is_cave: bool = "@" in map.zone_id
	texture = ImageTexture.create_from_image(_drawn(map, is_cave))
	material.shader = _shader
	material.set_shader_parameter(&"board", texture)
	material.set_shader_parameter(&"side", float(map.grid.size))
	material.set_shader_parameter(&"bank", CAVE_ROCK if is_cave else Color("7c5237"))
	material.set_shader_parameter(&"under_trees", MEADOW["3"] if not is_cave else CAVE_FLOOR)


static func _drawn(map: ZoneMap, is_cave: bool) -> Image:
	var grid: TileGrid = map.grid
	var picture: Image = Image.create_empty(grid.size, grid.size, false, Image.FORMAT_RGBA8)
	for y: int in grid.size:
		for x: int in grid.size:
			var i: int = y * grid.size + x
			picture.set_pixel(x, y, _cave_cell(grid.terrain[i]) if is_cave else _land_cell(grid.terrain[i], grid.decor[i]))
	for building: ZoneData.Building in map.buildings:
		_roof(picture, building)
	return picture


static func _cell(color: Color, height: float) -> Color:
	return Color(color, height)


static func _cave_cell(tile: int) -> Color:
	match tile:
		TileGrid.Tile.WATER:
			return _cell(RIVER, WATER)
		TileGrid.Tile.VOID:
			return _cell(VOID, 0.0)
		TileGrid.Tile.WALL, TileGrid.Tile.BUILDING:
			return _cell(CAVE_ROCK, 0.75)
		TileGrid.Tile.DECOR:
			return _cell(WOOD, TUFT)
	return _cell(CAVE_FLOOR, GROUND)


static func _land_cell(tile: int, code: String) -> Color:
	var thing: String = ForestBuilder.thing_of(code)
	var meadow: Color = MEADOW.get(ForestBuilder.soil_of(code), GRASS)
	if thing == ForestBuilder.BRIDGE:
		return _cell(WOOD.lightened(0.15), GROUND)
	match tile:
		TileGrid.Tile.WATER:
			return _cell(RIVER, WATER)
		TileGrid.Tile.PATH, TileGrid.Tile.CARPET:
			return _cell(STREET, PATH)
		TileGrid.Tile.BUILDING:
			return _cell(Color("a06a4a"), HOUSE)
		TileGrid.Tile.VOID:
			return _cell(VOID, 0.0)
		TileGrid.Tile.WALL, TileGrid.Tile.DECOR:
			if code.begins_with(ForestBuilder.MARK):
				if thing in LEAVES and thing != "":
					return _cell(LEAVES[thing], TREE)
				return _cell(meadow, GROUND) if thing == "" else _cell(STONE if thing in "RWgE" else WOOD, TUFT if thing != ForestBuilder.GREAT_OAK else HOUSE)
			if code in TOWN_TREES and code != "":
				return _cell(LEAVES["O"], TREE)
			if code in TOWN_GREEN and code != "":
				return _cell(LEAVES["U"], TUFT)
			if code != "":
				return _cell(WOOD, TUFT)
			return _cell(STONE, WALL) if tile == TileGrid.Tile.WALL else _cell(meadow, GROUND)
	return _cell(meadow, GROUND)


## Un tetto a due spioventi: la falda verso la luce è più chiara, e in mezzo c'è il colmo.
static func _roof(picture: Image, building: ZoneData.Building) -> void:
	var box: Rect2i = building.footprint.intersection(Rect2i(Vector2i.ZERO, picture.get_size()))
	# Verso i toni della Bottega: vernice su legno, non colori puri.
	var paint: Color = building.tint.lerp(Color("b98d58"), 0.22)
	paint = paint.lightened(maxf(0.0, 0.42 - paint.get_luminance()) * 0.55)
	var is_wide: bool = box.size.x >= box.size.y
	for y: int in range(box.position.y, box.end.y):
		for x: int in range(box.position.x, box.end.x):
			var across: float = (y - box.position.y + 0.5) / box.size.y if is_wide else (x - box.position.x + 0.5) / box.size.x
			var tone: Color = paint.lightened(0.16) if across < 0.5 else paint.darkened(0.12)
			picture.set_pixel(x, y, _cell(tone, HOUSE))
