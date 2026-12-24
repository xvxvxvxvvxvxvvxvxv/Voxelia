class_name MiniMap
extends Control
## La mappa piccola nell'angolo in alto a destra: un tassello di legno intagliato che gira con la telecamera, così «su» è sempre avanti.
## Una tavola, un comando per tutti i segni, una cornice: costa quasi niente.

const SIDE: float = 236.0
const EDGE: float = 28.0
const FRAME: float = 13.0
## Quante caselle si vedono dal centro al bordo.
const REACH: float = 12.0
const PIN: float = 21.0
const HERO: float = 30.0
## Quanto stanno dal bordo i segni di chi chiama da più lontano.
const RIM: float = 15.0

var map: ZoneMap
var _hero := Vector2.ZERO
var _facing := Vector2.DOWN
var _yaw: float = 0.0
var _sheet: Control = ArtInterface.pin(Control.new(), Vector2(1.0, 0.0))
var _window := Control.new()
var _board := Control.new()
var _pins := Control.new()
var _key := InputGlyph.new(&"map", 32.0)
var _picture: MapPicture
var _is_dirty: bool = false


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sheet)
	var plate := WoodPlank.new(WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, 0.0, 1.0)
	ArtInterface.place(plate, Rect2(ArtInterface.DESIGN.x - EDGE - SIDE, 24.0, SIDE, SIDE))
	_sheet.add_child(plate)
	ArtInterface.place(_window, Rect2(FRAME, FRAME, SIDE - FRAME * 2.0, SIDE - FRAME * 2.0))
	_window.clip_contents = true
	plate.add_child(_window)
	for layer: Control in [_board, _pins]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		_window.add_child(layer)
	_window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.draw.connect(_draw_board)
	_pins.draw.connect(_draw_pins)
	_pins.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_key.center_on(Vector2(6.0, SIDE - 6.0))
	plate.add_child(_key)
	visible = false


## Dove si è, da che parte si guarda (in caselle) e il giro della telecamera in gradi ([member OrbitCamera.yaw]). Da chiamare a ogni fotogramma;
## con [code]null[/code] la mappa sparisce.
func follow(zone_map: ZoneMap, hero_at: Vector2, facing: Vector2, yaw: float) -> void:
	visible = zone_map != null
	if zone_map == null:
		return
	if map != zone_map or _picture == null:
		map = zone_map
		_picture = MapPicture.of(map)
		_board.material = _picture.material
	_hero = hero_at
	_facing = facing
	_yaw = deg_to_rad(yaw)
	_is_dirty = true


## Un fotogramma sì e uno no, come nell'originale: l'occhio non se ne accorge.
func _process(_delta: float) -> void:
	if _is_dirty and Engine.get_process_frames() % 2 == 0:
		_is_dirty = false
		_board.queue_redraw()
		_pins.queue_redraw()


## Dove cade una casella nel riquadro, dal suo centro. È lo stesso giro dei comandi ([method HeroControls.on_ground]), al contrario.
func spot(at: Vector2) -> Vector2:
	return (at - _hero).rotated(_yaw) * (_window.size.x * 0.5 / REACH)


func _draw_board() -> void:
	if _picture == null:
		return
	var points: PackedVector2Array = []
	var places: PackedVector2Array = []
	for corner: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
		points.append(_window.size * 0.5 + corner * _window.size * 0.5)
		places.append(map.place(_hero + (corner * REACH).rotated(-_yaw)))
	_board.draw_polygon(points, [Color.WHITE], places, _picture.texture)


func _draw_pins() -> void:
	if map == null:
		return
	var middle: Vector2 = _window.size * 0.5
	var limit: float = middle.x + PIN
	var callers: Array[ZoneMap.Mark] = []
	for mark: ZoneMap.Mark in map.marks:
		if MapPins.is_calling(mark):
			callers.append(mark)
			continue
		var at: Vector2 = spot(mark.at)
		if absf(at.x) < limit and absf(at.y) < limit:
			var pin: StringName = MapPins.name_of(mark)
			if pin == &"exit" and mark.toward != Vector2.ZERO:
				MapPins.draw_exit(_pins, mark, middle + at, PIN * MapPins.weight(pin), _yaw)
			else:
				MapPins.draw_on(_pins, pin, middle + at, PIN * MapPins.weight(pin))
	_pins.draw_set_transform(middle, _facing.angle() + _yaw)
	_pins.draw_texture_rect_region(MapPins.atlas(), Rect2(-HERO * 0.5, -HERO * 0.5, HERO, HERO), MapPins.region(&"hero"))
	_pins.draw_set_transform(Vector2.ZERO)
	# Chi chiama si vede sempre: se è lontano, il segno resta sul bordo, più piccolo.
	for mark: ZoneMap.Mark in callers:
		var at: Vector2 = spot(mark.at)
		var pin: StringName = MapPins.name_of(mark)
		var side: float = PIN * MapPins.weight(pin)
		var over: float = maxf(absf(at.x), absf(at.y)) / (middle.x - RIM)
		if over > 1.0:
			_pins.draw_texture_rect_region(MapPins.atlas(), Rect2(middle + at / over - Vector2.ONE * side * 0.36, Vector2.ONE * side * 0.72), MapPins.region(pin))
		else:
			MapPins.draw_on(_pins, pin, middle + at, side)
	_draw_north(middle)


## Il nord: una lettera che gira intorno, come sulla bussola.
func _draw_north(middle: Vector2) -> void:
	var toward: Vector2 = Vector2.UP.rotated(_yaw)
	var at: Vector2 = middle + toward / maxf(absf(toward.x), absf(toward.y)) * (middle.x - 13.0)
	var font: Font = get_theme_font(&"font", &"Heading")
	var letter: String = tr("compass.north")
	var wide: float = font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	_pins.draw_circle(at, 12.0, Color("2a1810"), true, -1.0, true)
	_pins.draw_circle(at, 10.0, Color("e9dcb9"), true, -1.0, true)
	_pins.draw_string(font, at + Vector2(-wide * 0.5, 6.5), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("b23a2e"))
