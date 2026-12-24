class_name SaveStore
extends RefCounted
## Il salvataggio dell'eroe della Storia, uno solo. Si scrive un file nuovo, si rilegge, e solo allora prende il posto del vecchio, che
## resta come copia di riserva: se il computer si spegne a metà una partita buona c'è sempre. Un file rovinato si riconosce dalla
## sua impronta, e si apre la riserva.

## Com'è andata l'ultima lettura.
enum Found { NOTHING, GOOD, RECOVERED, BROKEN, NEWER }

const FOLDER: String = "user://saves"
const FILE: String = "hero.json"
const FRESH: String = "hero.json.new"
const SPARE: String = "hero.json.bak"
## Dove aspetta la partita di un gioco più nuovo mentre la nuova si scrive.
const ASIDE: String = "hero.json.newer"
const FORMAT: String = "voxelia-remake-save"
## Da aumentare ogni volta che cambia il significato di un campo, aggiungendo il passaggio in [member migrations].
const VERSION: int = 1
## Ogni quanti secondi di gioco si salva da soli.
const AUTOSAVE: float = 20.0

var folder: String
var version: int = VERSION
## Da ogni versione a quella dopo: [code]func(journey: Dictionary) -> Dictionary[/code].
var migrations: Dictionary[int, Callable] = {}
var found: Found = Found.NOTHING

var _since_save: float = 0.0


func _init(in_folder: String = FOLDER) -> void:
	folder = in_folder


func exists() -> bool:
	return [FILE, FRESH, SPARE].any(func(name: String) -> bool: return FileAccess.file_exists(_path(name)))


# ---------------------------------------------------------------- scrivere
## Non scrive sopra la partita di un gioco più nuovo ([constant ERR_ALREADY_EXISTS]): prima bisogna chiedere, e chiamare [method erase].
func save(journey: Journey) -> Error:
	var old: Found = _state_of(FILE)
	if old == Found.NEWER:
		return ERR_ALREADY_EXISTS
	var text: String = JSON.stringify(journey.to_data(), "", false, true)
	var whole: String = "{\"format\":\"%s\",\"version\":%d,\"saved_at\":%d,\"check\":\"%s\",\"journey\":%s}" % [
		FORMAT, version, floori(Time.get_unix_time_from_system()), text.sha256_text(), text]
	DirAccess.make_dir_recursive_absolute(folder)
	var file: FileAccess = FileAccess.open(_path(FRESH), FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(whole)
	file.close()
	if FileAccess.get_file_as_string(_path(FRESH)) != whole:
		return ERR_FILE_CANT_WRITE
	# Un file rovinato non prende mai il posto della riserva buona.
	if old == Found.GOOD:
		var kept: Error = DirAccess.rename_absolute(_path(FILE), _path(SPARE))
		if kept != OK:
			return kept
	var swapped: Error = DirAccess.rename_absolute(_path(FRESH), _path(FILE))
	if swapped == OK:
		_since_save = 0.0
	return swapped


## Come [method save], ma prende il posto anche della partita di un gioco più nuovo: chi gioca ha già detto di sì. Se non si riesce a scrivere,
## quella vecchia resta dov'era.
func replace(journey: Journey) -> Error:
	if _state_of(FILE) != Found.NEWER:
		return save(journey)
	var moved: Error = DirAccess.rename_absolute(_path(FILE), _path(ASIDE))
	if moved != OK:
		return moved
	var error: Error = save(journey)
	if error != OK:
		DirAccess.rename_absolute(_path(ASIDE), _path(FILE))
		return error
	DirAccess.remove_absolute(_path(ASIDE))
	return OK


## Fa passare il tempo di gioco e salva quando è ora. Vero se ha salvato.
func step(delta: float, journey: Journey) -> bool:
	_since_save += delta
	if _since_save < AUTOSAVE:
		return false
	var rest: float = _since_save - AUTOSAVE
	var is_saved: bool = save(journey) == OK
	_since_save = fmod(rest, AUTOSAVE)
	return is_saved


func erase() -> void:
	for name: String in [FILE, FRESH, SPARE]:
		if FileAccess.file_exists(_path(name)):
			DirAccess.remove_absolute(_path(name))


# ---------------------------------------------------------------- leggere
## La partita salvata, o null. [member found] dice com'è andata: con RECOVERED conviene avvisare che manca l'ultimo pezzo.
func load_journey() -> Journey:
	var data: Dictionary = _best()
	return Journey.from_data(data) if not data.is_empty() else null


## Quello che serve al menu senza aprire la partita: name, level, difficulty, gold, shards (quanti), stage, chapter ([Phrase], o null fuori
## dai capitoli), goal ([Phrase]), day, playtime (secondi), saved_at. Vuoto se non c'è.
func summary() -> Dictionary:
	var data: Dictionary = _best()
	if data.is_empty():
		return {}
	var hero: Dictionary = Record.table(data, "hero")
	var story: StoryProgress = StoryProgress.from_data(Record.table(data, "story"))
	return {"name": Record.text(data, "name"), "level": Record.whole(hero, "level", 1), "difficulty": Record.whole(hero, "difficulty", 1),
		"gold": Record.whole(hero, "gold"), "shards": story.shards.size(), "stage": int(story.stage), "chapter": story.chapter_title(), "goal": story.goal(),
		"day": WorldClock.new(HeroSheet.from_data(hero)).day(), "playtime": maxf(0.0, Record.number(data, "playtime")), "saved_at": Record.whole(data, "saved_at")}


## Il file di sempre; se è rovinato o manca, quello nuovo rimasto a metà del cambio; poi la riserva.
func _best() -> Dictionary:
	found = Found.NOTHING
	for name: String in [FILE, FRESH, SPARE]:
		if not FileAccess.file_exists(_path(name)):
			continue
		var data: Dictionary = _read(name)
		if found == Found.NEWER:
			return {}
		if not data.is_empty():
			found = Found.GOOD if name == FILE else Found.RECOVERED
			return data
		found = Found.BROKEN
	return {}


## Com'è un file, senza toccare [member found].
func _state_of(name: String) -> Found:
	if not FileAccess.file_exists(_path(name)):
		return Found.NOTHING
	var last: Found = found
	found = Found.BROKEN
	var is_good: bool = not _read(name).is_empty()
	var state: Found = Found.GOOD if is_good else found
	found = last
	return state


## Il contenuto di un file, portato alla versione di adesso. Vuoto se è rovinato; vuoto e NEWER se viene da un gioco più nuovo.
func _read(name: String) -> Dictionary:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(_path(name))
	# Se manca la corrente mentre si scrive, il disco spesso lascia un file pieno di zeri.
	if bytes.has(0):
		return {}
	var text: String = bytes.get_string_from_utf8()
	var parser := JSON.new()
	if parser.parse(text) != OK or parser.data is not Dictionary or Record.text(parser.data, "format") != FORMAT:
		return {}
	var whole: Dictionary = parser.data
	var body: String = text.substr(text.find("\"journey\":") + 10).trim_suffix("}")
	if body.sha256_text() != Record.text(whole, "check") or whole.get("journey") is not Dictionary:
		return {}
	var from: int = Record.whole(whole, "version")
	if from > version:
		found = Found.NEWER
		return {}
	var journey: Dictionary = whole["journey"]
	for step_from: int in range(from, version):
		if not migrations.has(step_from):
			return {}
		journey = migrations[step_from].call(journey)
	journey["saved_at"] = whole.get("saved_at")
	return journey


func _path(name: String) -> String:
	return folder.path_join(name)


# ---------------------------------------------------------------- l'eroe del gioco originale
## Legge un file [code].voxelia-eroe.json[/code]. Non salva niente: prima si chiede conferma, se c'è già una partita.
func import_hero(text: String) -> HeroFile:
	return HeroFile.read(text)


## Il testo del file per l'originale. Vuoto se la partita non si può esportare ([method HeroFile.refusal] dice perché).
func export_hero(journey: Journey) -> String:
	return HeroFile.write(journey, Time.get_unix_time_from_system())
