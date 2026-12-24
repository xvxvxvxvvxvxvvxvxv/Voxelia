class_name StoryProgress
extends RefCounted
## A che punto è la storia: il giuramento, i passi dell'Atto I (contati su tutti i capitoli, come nell'originale), i frammenti.
## Le si racconta che cosa succede ([method heard], [method entered], [method slain]…) e lei va avanti se era quello che aspettava.

signal changed
## Un passo finito con un racconto da leggere (le tracce nel fango, il sacchetto di monete).
signal page_found(title: Phrase, text: Phrase)
signal counted(goal: Phrase, count: int, needed: int)
## Un capitolo finito: si apre un dungeon.
signal chapter_done(title: Phrase, dungeon: String)
## Un passo che apre un passaggio («rovine»: il cancello ovest).
signal way_opened(id: String)

enum Stage { BEFORE_OATH, SHARDS, ALL_SHARDS, CITADEL, KING_FALLEN, CHAMPION }

const SHARD_COUNT: int = 6
## Le funzioni «fine» dell'originale: [capitolo, passo] → il passaggio che si apre.
const WAYS: Dictionary[Vector2i, String] = {Vector2i(1, 2): "rovine"}
const NOWHERE := Vector2i(-1, -1)

var stage: Stage = Stage.BEFORE_OATH
var step: int = 0
## Quanti nemici o oggetti, nel passo di adesso.
var count: int = 0
## I capitoli finiti («c1»), i frammenti nell'ordine in cui si trovano.
var chapters: Array[String] = []
var shards: Array[String] = []
## Le figure incappucciate già viste e le leggende già chieste.
var figures: Array[String] = []
var legends: Array[String] = []


static func from_data(data: Dictionary) -> StoryProgress:
	var story := StoryProgress.new()
	story.stage = clampi(Record.whole(data, "stage"), 0, Stage.CHAMPION) as Stage
	story.step = maxi(0, Record.whole(data, "step"))
	story.count = maxi(0, Record.whole(data, "count"))
	story.chapters = Record.names(data, "chapters")
	story.shards = Record.names(data, "shards").filter(func(id: String) -> bool: return id in GameTables.list("dungeon", "SHARDS"))
	story.figures = Record.names(data, "figures")
	story.legends = Record.names(data, "legends")
	return story


func to_data() -> Dictionary:
	return {"stage": stage, "step": step, "count": count, "chapters": chapters.duplicate(), "shards": shards.duplicate(),
		"figures": figures.duplicate(), "legends": legends.duplicate()}


## Il giuramento davanti al Re.
func swear() -> bool:
	if stage != Stage.BEFORE_OATH:
		return false
	stage = Stage.SHARDS
	changed.emit()
	return true


# ---------------------------------------------------------------- il passo di adesso
## Capitolo e passo. [constant NOWHERE] prima del giuramento e a storia finita.
func place() -> Vector2i:
	if stage == Stage.BEFORE_OATH:
		return NOWHERE
	var left: int = step
	var all: Array = _chapters()
	for chapter: int in all.size():
		var steps: int = (all[chapter]["passi"] as Array).size()
		if left < steps:
			return Vector2i(chapter, left)
		left -= steps
	return NOWHERE


func chapter_title() -> Phrase:
	var at: Vector2i = place()
	return Phrase.new(_chapters()[at.x]["ti"]) if at != NOWHERE else null


func step_title() -> Phrase:
	return Phrase.new(_step()["ti"]) if place() != NOWHERE else null


## Vero se il passo si può fare: qualche capitolo comincia solo con il frammento di quello prima.
func is_ready() -> bool:
	var at: Vector2i = place()
	if at == NOWHERE:
		return false
	if not _step().has("req"):
		return true
	return shards.size() >= SHARD_COUNT if at.x == _chapters().size() - 1 else _shard_wanted() in shards


## Chi ha qualcosa da raccontare adesso. Vuoto se nessuno.
func teller() -> String:
	return _step()["who"] if is_ready() and _step()["t"] == "talk" else ""


## Il racconto di [method teller], diviso in pagine sulle righe vuote.
func pages() -> Array[Phrase]:
	var list: Array[Phrase] = []
	if not teller().is_empty():
		for page: String in (_step()["tx"] as String).split("\n\n", false):
			list.append(Phrase.new(page))
	return list


## La cosa da fare adesso, senza il nome dell'atto.
func goal() -> Phrase:
	if place() != NOWHERE:
		return _step_goal()
	match stage:
		Stage.BEFORE_OATH:
			return Phrase.new("Parla con il Re Aldric nel castello (nord-ovest)")
		Stage.SHARDS:
			return Phrase.new("Recupera i frammenti della Corona: {0}/6", [shards.size()])
		Stage.ALL_SHARDS:
			return Phrase.new("Riporta i sei frammenti al Re Aldric")
		Stage.CITADEL:
			return Phrase.new("Entra nel portale della sala del trono e sconfiggi Malakar nella Cittadella del Vuoto")
		Stage.KING_FALLEN:
			return Phrase.new("Torna dal Re Aldric")
	return Phrase.new("Storia completata! I dungeon continuano a rigenerarsi, sempre più forti.")


## L'obiettivo com'è scritto a schermo: «Atto I · …».
func objective() -> Phrase:
	return Phrase.new("story.act_one", [goal()]) if place() != NOWHERE else goal()


func _step_goal() -> Phrase:
	var now: Dictionary = _step()
	if not is_ready():
		var wanted: String = _shard_wanted()
		return Phrase.new(now["rq"]) if wanted.is_empty() else \
				Phrase.new("Recupera il frammento: {0}", [Phrase.new(GameTables.table("dungeon", "DG")[wanted]["n"])])
	var text := Phrase.new(now["ob"])
	return Phrase.new("{0} ({1}/{2})", [text, count, int(now["n"])]) if now["t"] in ["kill", "col"] else text


# ---------------------------------------------------------------- che cosa succede
## L'ultima pagina del racconto di un personaggio.
func heard(npc_id: String) -> bool:
	if npc_id.is_empty() or npc_id != teller():
		return false
	_advance()
	return true


func entered(zone: String) -> bool:
	return _reached("go", zone)


## Si è in una zona di notte: qualche passo è una veglia.
func kept_vigil(zone: String) -> bool:
	return _reached("notte", zone)


func _reached(kind: String, zone: String) -> bool:
	if not is_ready() or _step()["t"] != kind or _step()["z"] != zone:
		return false
	_tell_and_advance()
	return true


## Un nemico sconfitto. [param dice] serve solo ai passi che raccolgono qualcosa da chi cade.
func slain(kind: String, zone: String, dice: SeededRandom) -> bool:
	if not is_ready() or _step()["t"] not in ["kill", "col"]:
		return false
	var now: Dictionary = _step()
	if kind not in now["e"] or (now.has("z") and now["z"] != _base(zone)):
		return false
	if now["t"] == "col" and not dice.chance(now.get("ch", 0.6)):
		return false
	count += 1
	counted.emit(Phrase.new(now.get("it", now["ob"])), count, int(now["n"]))
	if count >= int(now["n"]):
		_tell_and_advance()
	else:
		changed.emit()
	return true


## Un frammento raccolto. Falso se c'era già.
func took_shard(id: String) -> bool:
	if id in shards or id not in GameTables.list("dungeon", "SHARDS"):
		return false
	shards.append(id)
	if shards.size() >= SHARD_COUNT and stage == Stage.SHARDS:
		stage = Stage.ALL_SHARDS
	changed.emit()
	return true


## I dungeon della storia si aprono finendo il loro capitolo. Il resto del mondo non è affar suo.
func can_enter(zone: String) -> bool:
	return closed_reason(zone) == null


## Perché una porta è chiusa, o null se è aperta.
func closed_reason(zone: String) -> Phrase:
	var dungeon: String = _base(zone)
	for chapter: Dictionary in _chapters():
		if chapter["dg"] == dungeon and chapter["id"] not in chapters:
			return Phrase.new(GameTables.table("atto1", "A1LOCK")[dungeon])
	return null


# ---------------------------------------------------------------- il culto dell'Occhio
## L'apparizione che tocca adesso in una zona, o vuoto: una figura che ti guarda e sparisce, o una cosa lasciata lì da leggere.
## Si vede una volta sola, durante il suo capitolo. Il tipo («figura», «oggetto») e il testo sono nella tabella A1CU.
func watcher(zone: String, hour: float) -> String:
	var at: Vector2i = place()
	if at == NOWHERE:
		return ""
	for one: Dictionary in GameTables.list("atto1", "A1CU"):
		if one["cap"] == _chapters()[at.x]["id"] and one["z"] == _base(zone) and one["id"] not in figures and _is_time(one["quando"], hour):
			return one["id"]
	return ""


## Segna un'apparizione come vista e restituisce il suo testo. Null se era già vista.
func met_watcher(id: String) -> Phrase:
	for one: Dictionary in GameTables.list("atto1", "A1CU"):
		if one["id"] == id and id not in figures:
			figures.append(id)
			return Phrase.new(one["tx"])
	return null


static func _is_time(when: String, hour: float) -> bool:
	match when:
		"sera":
			return hour >= 17.0 and hour < 21.0
		"notte":
			return hour >= 21.0 or hour < 5.0
		"giorno":
			return hour >= 7.0 and hour < 18.0
	return true


# ---------------------------------------------------------------- dentro
func _tell_and_advance() -> void:
	var now: Dictionary = _step()
	page_found.emit(Phrase.new(now["ti"]), Phrase.new(now["tx"]))
	_advance()


func _advance() -> void:
	var at: Vector2i = place()
	var chapter: Dictionary = _chapters()[at.x]
	step += 1
	count = 0
	if WAYS.has(at):
		way_opened.emit(WAYS[at])
	if at.y == (chapter["passi"] as Array).size() - 1:
		chapters.append(chapter["id"])
		chapter_done.emit(Phrase.new(chapter["ti"]), chapter["dg"])
	changed.emit()


func _step() -> Dictionary:
	var at: Vector2i = place()
	return _chapters()[at.x]["passi"][at.y]


## Il frammento che manca per cominciare il capitolo: quello del dungeon aperto dal capitolo prima. Vuoto per l'ultimo, che li vuole tutti.
func _shard_wanted() -> String:
	var at: Vector2i = place()
	return "" if at.x == _chapters().size() - 1 else _chapters()[at.x - 1]["dg"]


static func _chapters() -> Array:
	return GameTables.list("atto1", "A1C")


## Il nome senza il piano: «tana@2» → «tana».
static func _base(zone: String) -> String:
	return zone.get_slice("@", 0)
