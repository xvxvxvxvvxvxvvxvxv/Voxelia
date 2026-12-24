class_name MapPins
extends RefCounted
## I segni delle mappe: pezzetti di legno dipinto, ognuno con la sua forma oltre che col suo colore. Stanno tutti in un'immagine sola,
## così anche cento segni si disegnano con un comando.

const CELL: float = 96.0
## Quanto un cartiglio sta sopra il suo punto, in parti della sua misura.
const LIFT: float = 0.42
## In ordine nell'immagine. I segni di chi chiama hanno la loro forma: il cartiglio con !, ? o puntini.
const NAMES: Array[StringName] = [
	&"door", &"exit", &"barred", &"person", &"news", &"reward", &"expected", &"foe", &"boss", &"chest", &"star", &"harvest", &"other", &"hero",
]
const _INK: String = "stroke='#2a1810' stroke-width='5' stroke-linejoin='round'"
const _SHAPES: Dictionary[StringName, String] = {
	&"door": "<path d='M16 54V28a16 16 0 0 1 32 0V54Z' fill='#3f9dc4' INK/><path d='M23 50V29a9 9 0 0 1 9-9V50Z' fill='#8fd0e6'/><circle cx='40' cy='38' r='3' fill='#2a1810'/>",
	&"exit": "<path d='M8 20H36L57 34L36 48H8Z' fill='#3f9dc4' INK/><path d='M13 25H35L46 32H13Z' fill='#8fd0e6'/>",
	&"barred": "<path d='M16 54V28a16 16 0 0 1 32 0V54Z' fill='#9c8f80' INK/><path d='M14 32H50M14 44H50' stroke='#5b3a24' stroke-width='7'/>",
	&"person": "<path d='M18 56C18 42 24 34 32 34S46 42 46 56Z' fill='#efdc9a' INK/><circle cx='32' cy='22' r='13' fill='#efdc9a' INK/><path d='M24 18a9 9 0 0 1 9-6' stroke='#fff8dc' stroke-width='4' fill='none'/>",
	&"news": "<path d='M32 60L22 46H42Z' fill='#ffc93a' INK/><circle cx='32' cy='28' r='23' fill='#ffc93a' INK/><path d='M27 13H37L35 32H29Z' fill='#2a1810'/><circle cx='32' cy='40' r='4.6' fill='#2a1810'/>",
	&"reward": "<path d='M32 60L22 46H42Z' fill='#ffc93a' INK/><circle cx='32' cy='28' r='23' fill='#ffc93a' INK/><path d='M23 22a9 9 0 1 1 13 8c-3 2-4 3-4 6' stroke='#2a1810' stroke-width='6.5' fill='none'/><circle cx='32' cy='43' r='4.2' fill='#2a1810'/>",
	&"expected": "<path d='M32 60L22 46H42Z' fill='#f3e3b4' INK/><circle cx='32' cy='28' r='23' fill='#f3e3b4' INK/><circle cx='21' cy='29' r='4' fill='#2a1810'/><circle cx='32' cy='29' r='4' fill='#2a1810'/><circle cx='43' cy='29' r='4' fill='#2a1810'/>",
	&"foe": "<path d='M32 10L56 52H8Z' fill='#d8402e' INK/><path d='M31 20L19 42H29Z' fill='#f0806c'/>",
	&"boss": "<path d='M8 52V18L20 32L32 10L44 32L56 18V52Z' fill='#b53fae' INK/><path d='M13 47V31L20 39L32 20V47Z' fill='#dc86d4'/>",
	&"chest": "<rect x='9' y='16' width='46' height='36' rx='5' fill='#e08a2c' INK/><path d='M9 30H55' stroke='#2a1810' stroke-width='5'/><rect x='26' y='25' width='12' height='13' rx='2' fill='#ffe08a' stroke='#2a1810' stroke-width='4'/>",
	&"star": "<path d='M32 6L39 24L58 25L43 37L48 56L32 45L16 56L21 37L6 25L25 24Z' fill='#fbf6ea' INK/>",
	&"harvest": "<path d='M12 54C8 26 26 10 54 10C54 38 40 58 12 54Z' fill='#8fbf52' INK/><path d='M14 52L40 25' stroke='#2a1810' stroke-width='4'/>",
	&"other": "<circle cx='32' cy='32' r='14' fill='#d8ccb8' INK/>",
	&"hero": "<path d='M58 32L12 58L22 32L12 6Z' fill='#fbf6ea' stroke='#2a1810' stroke-width='6' stroke-linejoin='round'/><path d='M50 32L20 32L15 12Z' fill='#e24a35'/>",
}
const SIGNS: Dictionary[String, StringName] = {"!": &"news", "?": &"reward", "…": &"expected"}
## Il nome di ogni segno nella legenda.
const TITLES: Dictionary[StringName, String] = {
	&"door": "Porta", &"exit": "map.way", &"barred": "map.barred", &"person": "map.person", &"news": "map.news", &"reward": "map.reward",
	&"expected": "map.expected", &"foe": "Nemico", &"boss": "map.boss", &"chest": "Forziere", &"star": "map.star", &"harvest": "map.harvest", &"other": "map.other", &"hero": "map.hero",
}

static var _atlas: ImageTexture


static func atlas() -> ImageTexture:
	if _atlas == null:
		var body: String = ""
		for i: int in NAMES.size():
			body += "<g transform='translate(%d 0)'>%s</g>" % [i * 64, _SHAPES[NAMES[i]].replace("INK", _INK)]
		var image := Image.new()
		var error: Error = image.load_svg_from_string("<svg xmlns='http://www.w3.org/2000/svg' width='%d' height='64'>%s</svg>" % [NAMES.size() * 64, body], CELL / 64.0)
		if error != OK:
			push_error("i segni della mappa non si disegnano: %s" % error_string(error))
		image.generate_mipmaps()
		_atlas = ImageTexture.create_from_image(image)
	return _atlas


## Che segno tocca a una cosa della mappa.
static func name_of(mark: ZoneMap.Mark) -> StringName:
	if mark.kind == ZoneMap.PERSON:
		return SIGNS.get(mark.sign, &"person")
	return &"barred" if mark.is_barred else mark.kind


## Chi ha qualcosa da dire: si vede di più, e anche da lontano.
static func is_calling(mark: ZoneMap.Mark) -> bool:
	return mark.kind == ZoneMap.PERSON and SIGNS.has(mark.sign)


## Quanto è grande un segno rispetto agli altri.
static func weight(pin: StringName) -> float:
	match pin:
		&"news", &"reward":
			return 1.5
		&"boss", &"star":
			return 1.35
		&"expected":
			return 1.25
		&"exit", &"door", &"barred", &"chest":
			return 1.05
	return 0.82


static func region(pin: StringName) -> Rect2:
	return Rect2(NAMES.find(pin) * CELL, 0.0, CELL, CELL)


## Un segno da solo, per la legenda.
static func picture(pin: StringName) -> AtlasTexture:
	var one := AtlasTexture.new()
	one.atlas = atlas()
	one.region = region(pin)
	return one


## Disegna l'uscita [param mark] con la freccia verso il fuori; [param yaw] è il giro della mappa in radianti.
static func draw_exit(canvas: CanvasItem, mark: ZoneMap.Mark, at: Vector2, side: float, yaw: float = 0.0) -> void:
	canvas.draw_set_transform(at, mark.toward.angle() + yaw)
	canvas.draw_texture_rect_region(atlas(), Rect2(Vector2.ONE * side * -0.5, Vector2.ONE * side), region(&"exit"))
	canvas.draw_set_transform(Vector2.ZERO)


## Disegna un segno centrato in [param at]. Un cartiglio invece poggia lì la punta.
static func draw_on(canvas: CanvasItem, pin: StringName, at: Vector2, side: float) -> void:
	var lift: float = side * LIFT if pin in [&"news", &"reward", &"expected"] else 0.0
	canvas.draw_texture_rect_region(atlas(), Rect2(at - Vector2(side * 0.5, side * 0.5 + lift), Vector2(side, side)), region(pin))
