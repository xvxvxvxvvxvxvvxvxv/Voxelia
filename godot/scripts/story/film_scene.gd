class_name FilmScene
extends RefCounted
## Una scena di un filmato: dove, quanto dura, che cosa si legge, come si muove la telecamera. I tempi sono dall'inizio della scena.

## La dissolvenza fra le scene. Il testo comincia quando è finita, a tante lettere al secondo.
const FADE: float = 0.6
const LETTERS_PER_SECOND: float = 40.0
const TITLE_TIME: float = 3.6
## Come le tabelle segnano un dungeon intero: «dg:tana».
const LAIR: String = "dg:"
const TITLE_RISE: float = 1.0
## I campi che nell'originale sono funzioni: ognuno è un effetto da rifare a mano.
const EFFECTS: Array[String] = ["fx", "shake", "flash", "over", "tint"]

var length: float
## Quando comincia nel filmato.
var starts: float = 0.0
## La zona che fa da scenario («town»), o vuoto se è uno sfondo inventato ([member backdrop], per esempio «mappa»).
var zone: String = ""
var backdrop: String = ""
## Un dungeon intero come scenario: conta la sala del suo signore, e tutte le posizioni partono da lui.
var lair: String = ""
var background: PackedColorArray = []
var has_stars: bool = false
## Chi non si deve vedere fra gli abitanti della zona; «*» = nessuno.
var hidden: Array[String] = []
var actors: Array[FilmActor] = []
## La musica che comincia qui, vuoto se continua quella di prima.
var music: String = ""
## La telecamera va da un punto all'altro (caselle), e l'ingrandimento con lei.
var camera_from := Vector2.ZERO
var camera_to := Vector2.ZERO
var zoom_from: float = 1.0
var zoom_to: float = 1.0
## Chi parla (può mancare) e il testo in basso.
var speaker: Phrase
var text: Phrase
## Il titolo degli ultimi [member title_time] secondi, può mancare.
var title: Phrase
var subtitle: Phrase
var title_time: float = TITLE_TIME
var is_title_big: bool = false
## Da 0 a 1: notte, tramonto, nebbia, fuoco, pioggia.
var night: float = 0.0
var dusk: float = 0.0
var fog: float = 0.0
var fire: float = 0.0
var rain: float = 0.0
## Il velo colorato sopra l'immagine. Trasparente se non c'è.
var tint := Color.TRANSPARENT
## Un ricordo: bordi scuri come in una visione.
var is_vision: bool = false
## Gli effetti da rifare a mano: tipo → il nome della funzione dell'originale («fx» → «FILMS.prologo.L[1].fx»).
var effects: Dictionary[String, String] = {}


static func from_table(data: Dictionary) -> FilmScene:
	var scene := FilmScene.new()
	scene.length = data["d"]
	scene.zone = data.get("st", "")
	if scene.zone.begins_with(LAIR):
		scene.lair = scene.zone.trim_prefix(LAIR)
		scene.zone = ""
	scene.backdrop = data.get("set", "")
	for color: String in data.get("bg", []):
		scene.background.append(Color(color))
	scene.has_stars = data.has("stars")
	scene.hidden.assign(data.get("drop", []))
	for actor: Dictionary in data.get("act", []):
		scene.actors.append(FilmActor.from_table(actor))
	scene.music = data.get("mus", "")
	scene.aim(data["cam"])
	scene.speaker = _phrase(data, "who")
	scene.text = _phrase(data, "tx")
	scene.title = _phrase(data, "title")
	scene.subtitle = _phrase(data, "sub")
	scene.title_time = data.get("tt", TITLE_TIME)
	scene.is_title_big = data.has("big")
	for mood: String in ["night", "dusk", "fog", "fire", "rain"]:
		scene.set(mood, float(data.get(mood, 0.0)))
	for effect: String in EFFECTS:
		if data.get(effect) is Dictionary:
			scene.effects[effect] = data[effect]["$code"]
	if data.get("tint") is String:
		scene.tint = _css_color(data["tint"])
	scene.is_vision = data.has("vis")
	return scene


## [param camera] è come nella tabella: uno o due punti [x, y, ingrandimento].
func aim(camera: Array) -> void:
	camera_from = Vector2(camera[0][0], camera[0][1])
	zoom_from = camera[0][2]
	camera_to = Vector2(camera[-1][0], camera[-1][1])
	zoom_to = camera[-1][2]


## Dove guarda la telecamera: x e y in caselle, z l'ingrandimento.
func camera(time: float) -> Vector3:
	var amount: float = smoothstep(0.0, length, time)
	var where: Vector2 = camera_from.lerp(camera_to, amount)
	return Vector3(where.x, where.y, lerpf(zoom_from, zoom_to, amount))


## Quante lettere del testo si leggono.
func letters(time: float) -> int:
	return mini(text.text().length(), floori(maxf(0.0, time - FADE) * LETTERS_PER_SECOND)) if text != null else 0


## Quanto è nero lo schermo: 1 = tutto.
func darkness(time: float) -> float:
	return clampf(maxf(1.0 - time / FADE, 1.0 - (length - time) / FADE), 0.0, 1.0)


func title_opacity(time: float) -> float:
	var shown: float = time - (length - title_time)
	if title == null or shown <= 0.0:
		return 0.0
	return clampf(minf(1.0, shown / TITLE_RISE) * minf(1.0, (length - time) / FADE), 0.0, 1.0)


static func _phrase(data: Dictionary, field: String) -> Phrase:
	return Phrase.new(data[field]) if data.has(field) else null


## «rgba(6,8,34,.42)» → colore.
static func _css_color(css: String) -> Color:
	var parts: PackedStringArray = css.trim_prefix("rgba(").trim_suffix(")").split(",")
	return Color8(int(parts[0]), int(parts[1]), int(parts[2]), roundi(float(parts[3]) * 255.0))
