class_name StoryCase
extends TestCase
## Base delle prove sulla storia: i casi misurati sull'originale e una partita che annota tutto quello che dice.

const CASES: String = "res://tests/data/regole/storia.json"
## La partita vera, giocata ed esportata dall'originale, e che cosa ne dice l'originale stesso quando la reimporta.
const ORIGINAL_FILE: String = "res://tests/data/eroi/meta_avventura.voxelia-eroe.json"
const ORIGINAL_TRUTH: String = "res://tests/data/eroi/meta_avventura.atteso.json"
## Gli abitanti della fetta, zona per zona (solo quelli con cui si parla).
const PLACES: Array[String] = ["town", "in_castle", "cas_appartamenti", "cas_archivio", "cas_armeria", "cas_consiglio", "cas_cucine",
	"cas_prigioni", "in_library", "lib_archivio", "in_tavern", "tav_camere", "in_smith", "in_alch", "in_temple", "in_house1", "in_house2",
	"in_house3", "in_panetteria", "in_sartoria", "in_caserma", "bar_dorm", "in_scuderia", "in_osservatorio", "oss_cupola", "in_municipio",
	"mun_piano", "in_motel", "in_motel2", "in_serraglio", "in_gazzetta", "in_capanna"]

var dice := LoadedDice.new(0.0)
var journey: Journey
## Che cosa ha detto la partita, in italiano: «pannello: …», «cartello: …», «messaggio: …», «filmato: …».
var log: Array[String] = []

var _language_before: String = ""


func before_each() -> void:
	_language_before = TranslationServer.get_locale()
	TranslationServer.set_locale("it")
	follow(Journey.newborn("Prova", HeroLook.standard(), 1))


func after_each() -> void:
	TranslationServer.set_locale(_language_before)


func follow(new_journey: Journey) -> void:
	journey = new_journey
	journey.told.connect(func(message: Phrase) -> void: log.append("messaggio: " + message.text()))
	journey.announced.connect(func(title: Phrase, _text: Phrase) -> void: log.append("cartello: " + title.text()))
	journey.panel_opened.connect(func(title: Phrase, _note: Phrase, _text: Phrase) -> void: log.append("pannello: " + title.text()))
	journey.film_wanted.connect(func(id: String) -> void: log.append("filmato: " + id))


## Che cosa ci si aspetta in un caso misurato: le righe, ognuna con «ingresso» e «uscita».
static func rows(id: String) -> Array:
	for one: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(CASES))["casi"]:
		if one["id"] == id:
			return one["righe"] if one.has("righe") else [one]
	return []


static func expected(id: String) -> Dictionary:
	return rows(id)[0]["uscita"]


## Confronta lo stato della storia con quello misurato.
func assert_state(id: String) -> void:
	var wanted: Dictionary = expected(id)
	var story: StoryProgress = journey.story
	if wanted.has("st"):
		assert_eq(int(story.stage), int(wanted["st"]), id + ": st")
	if wanted.has("s"):
		assert_eq(story.step, int(wanted["s"]), id + ": passo")
	if wanted.has("kc"):
		assert_eq(story.count, int(wanted["kc"]), id + ": conto")
	if wanted.has("cap"):
		assert_eq(Array(story.chapters, TYPE_NIL, "", null), wanted["cap"], id + ": capitoli")
	if wanted.has("obiettivo"):
		assert_eq(journey.objective().text(), wanted["obiettivo"], id + ": obiettivo")
	if wanted.has("pannello"):
		assert_true(("pannello: " + str(wanted["pannello"])) in log, "%s: pannello, invece %s" % [id, log])


func talk(who: String, asleep: bool = false) -> Conversation:
	return Conversation.new(journey, who, asleep, dice)


## Ascolta un racconto fino in fondo. Restituisce quante pagine aveva.
func listen(who: String) -> int:
	var talking: Conversation = talk(who)
	if talking.option(&"listen") == null:
		return 0
	talking.choose(talking.option(&"listen"))
	var pages: int = talking.page_count
	for i: int in pages:
		talking.choose(talking.option(&"next"))
	return pages


func slay(kinds: Array, zone: String) -> void:
	for kind: String in kinds:
		journey.slain(kind, zone, dice)


## La storia fino a un passo dell'Atto I (0–5), con le stesse azioni del gioco.
func reach(step: int) -> void:
	journey.swear()
	if step > 0:
		listen("ciambellano")
	if step > 1:
		listen("marcus")
	if step > 2:
		journey.entered("forest")
	if step > 3:
		slay(["goblin", "goblin", "goblin", "arciere", "arciere", "arciere"], "forest")
	if step > 4:
		listen("marcus")


static func original_text() -> String:
	return FileAccess.get_file_as_string(ORIGINAL_FILE)


static func original_truth() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(ORIGINAL_TRUTH))


## I personaggi della fetta: [zona, chi, nome in quella zona].
static func inhabitants() -> Array[Array]:
	var found: Array[Array] = []
	for place: String in PLACES:
		var zone: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/world/zones/%s.json" % place))
		for one: Dictionary in zone["entities"]:
			if one["k"] == "npc":
				found.append([place, one["nid"], one.get("n", "")])
	return found


## Una partita con dentro qualcosa in ogni campo.
static func full_journey() -> Journey:
	var full: Journey = Journey.newborn("Ada", HeroLook.clean([3, 2, 1, 2, 1, 4, 1, 3, 2, 1, 1]), 2)
	full.hero.level = 7
	full.hero.gold = 4321
	full.hero.life = 33
	full.hero.stamina = 12.25
	full.swear()
	for i: int in 3:
		full.story.count = i
	full.story.step = 3
	full.accept_quest("marcus", "c1")
	full.quests.done["t1"] = 2
	full.quests.unlocked.append("rovine")
	full.judge("tana", true)
	full.judge("cripta", true)
	full.judge("piramide", true)
	full.answer_dilemma("2026-06-15", false)
	full.take_gift("2026-06-15", "tana")
	full.finish_dungeon("tana")
	full.take_shard("tana")
	full.read_page("tana1")
	full.find_secret("c1")
	full.gathered("lunare")
	full.step(1234.56789)
	full.kills = 12
	full.room = 3
	full.bag = 2
	full.skills.append(GameTables.list("combattimento", "SKL")[0]["id"])
	full.sold.append("mappa")
	full.shops = {"borin": {"stamp": "borin#1#2#1", "stock_level": 7}}
	full.carried = {"cb19": 1.0, "fish": {"trota": 2.0}}
	var sword := GearItem.new()
	sword.name = "Mannaia di Grugnak"
	sword.type = &"axe"
	sword.base = 55
	sword.rarity = 3
	sword.critical = 6
	sword.upgrade = 2
	sword.set_meta(GearRecord.EXTRAS, {"u": "abc"})
	full.stash.append(sword)
	full.nights = 7
	full.has_dreamt = true
	full.memory.dug.append("2026-12-24|forest|3")
	full.memory.house_chests["in_house1:0"] = 700.5
	full.memory.leave("tana@1", sword, Vector2(3.5, 4.0), 610.0)
	full.hero.backpack.items.append(sword.duplicate())
	return full
