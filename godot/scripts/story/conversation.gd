class_name Conversation
extends RefCounted
## Una conversazione: che cosa dice un personaggio adesso e che cosa gli si può chiedere, come dati. Chi disegna la finestra mostra
## [member heading], [member line], [member quest], [member notice] e le [member options]; a ogni scelta chiama [method choose] e rilegge tutto.
## La storia, le domande e le missioni le fa lei; i mestieri (negozi, cure, letto…) li chiede fuori con [signal service_wanted].

## È cambiato qualcosa da mostrare.
signal changed
## Un mestiere da aprire o da fare: tipo, costo e soggetto sono nell'opzione.
signal service_wanted(option: TalkOption)
## La conversazione è finita. [param farewell] è il saluto, può mancare.
signal closed(farewell: Phrase)

const KING: String = "re"
const SAGE: String = "saggio"
const MOREAU: String = "moreau"
const INSPECTOR: String = "carlo"
const CAT: String = "gatto"
const GRUMP: String = "manuel"
const STORYTELLER: String = "remo"
const INN_PRICE: int = 10
const ROOM_PRICE: int = 250
const STASH_SIZE: int = 40
## Gli abitanti senza un nome loro nelle tabelle («v0»…«v7») dicono frasi comuni.
const VILLAGER: String = "v"

## Le parole del Re, a seconda di dove è arrivata la storia.
const KING_LINES: Array[String] = ["Avvicinati, eroe. Il regno ha bisogno di te.", "Hai recuperato {0} frammenti su 6. Ti mancano: {1}.",
	"Li hai trovati tutti! Presto, consegnameli.", "Il portale per la Cittadella è aperto qui, nella sala del trono. Vai, e riporta la pace.",
	"Malakar... è caduto? Raccontami tutto, Campione.",
	"Aldoria ti sarà per sempre grata, Campione. Non mi sono mai sentito così forte: sento il regno intero tra le mani."]
const SAGE_BEFORE: String = "Il Re ti attende al castello. Poi torna da me: conosco ogni angolo di questo regno."
const SAGE_HINT: String = "Il prossimo frammento? Cerca {0}, {1}. Le pagine del diario di Malakar sono sparse nei dungeon: portamele, raccontano la sua storia."
const SAGE_AFTER: String = "La Corona è quasi salva. Ricorda: ogni dungeon rinasce più forte quando il suo signore cade, e lascia tesori migliori."
const CAT_LINE: String = "Miao! Briciola fa le fusa e si struscia contro le tue gambe."
## Il mestiere di chi parla → l'opzione che apre e la sua scritta. Quelli che chiedono di più stanno in [method _trade_options].
const TRADES: Dictionary[String, Array] = {
	"shop": [&"shop", "talk.trade"], "smith": [&"smith", "talk.browse"], "alch": [&"alchemist", "talk.potions"],
	"heal": [&"heal", "talk.heal"], "bard": [&"song", "talk.song"], "sage": [&"journal", "talk.journal"],
}

## Le opzioni che fa qualcun altro, con [signal service_wanted].
const SERVICES: Array[StringName] = [&"shop", &"smith", &"upgrade", &"alchemist", &"heal", &"inn", &"song", &"sell", &"motel", &"learn", &"journal"]


## La missione di chi parla, com'è adesso.
class QuestCard:
	extends RefCounted
	var id: String
	## [code]&"offered"[/code], [code]&"active"[/code] o [code]&"ready"[/code].
	var state: StringName
	var title: Phrase
	var text: Phrase
	## Solo per quella in corso.
	var progress: Phrase
	## x monete, y esperienza, al livello di adesso.
	var reward: Vector2i


var npc_id: String
var name: Phrase
## Il mestiere sotto il nome, può mancare.
var trade: Phrase
var is_asleep: bool
## La riga sopra la battuta: il capitolo che si sta ascoltando, o la domanda fatta. Può mancare.
var heading: Phrase
## La battuta. Va fra virgolette: si legge con [method Phrase.unquoted].
var line: Phrase
## Le pagine della storia: quella che si legge (da 0) e quante sono. Zero pagine = non si sta ascoltando.
var page: int = 0
var page_count: int = 0
var quest: QuestCard
## Un avviso senza pulsanti: troppe missioni, la stanza già affittata, le regole del Maestro. Può mancare.
var notice: Phrase
var options: Array[TalkOption] = []
## Chi fa i mestieri, se c'è: [code](option: TalkOption) -> bool[/code]. Riceve ogni mestiere prima che si veda, ci mette il prezzo di oggi e
## risponde se si può davvero fare; quello che non si può non compare. Dopo averlo dato va chiamato [method refresh].
var clerk := Callable()

var _journey: Journey
var _dice: SeededRandom
var _pages: Array[Phrase] = []
var _greeting: Phrase
## La domanda aperta: il suo posto fra le [method _questions], −1 se nessuna.
var _question: int = -1
var _answer: Phrase


## [param title] è il nome che il personaggio ha in quella zona, se è diverso dal suo («Guardia della Porta Est»).
func _init(journey: Journey, who: String, asleep: bool, dice: SeededRandom, title: String = "") -> void:
	_journey = journey
	_dice = dice
	npc_id = who
	is_asleep = asleep
	name = Phrase.new(title if not title.is_empty() else _person().get("n", _villager_name(who)))
	var role: String = _person().get("role", "")
	if GameTables.table("personaggi", "DROLE").has(role):
		trade = Phrase.new(GameTables.table("personaggi", "DROLE")[role])
	_greeting = _pick_greeting()
	# Basta aprire la finestra: vale anche se dorme.
	_journey.quests.talked(npc_id)
	_refresh()


func choose(option: TalkOption) -> void:
	if not option.is_enabled:
		return
	match option.kind:
		&"listen":
			_pages = _journey.story.pages()
			page = 0
			# La storia mette da parte la domanda di prima: finita, si torna al saluto.
			_question = -1
			_answer = null
		&"next":
			page += 1
			if page >= _pages.size():
				_pages.clear()
				page = 0
				_journey.heard(npc_id)
		&"oath":
			_journey.swear()
		&"question", &"drink":
			_ask(option)
		&"quest_accept":
			_journey.accept_quest(npc_id, option.id)
		&"quest_deliver":
			_journey.deliver_quest(npc_id)
		&"tale":
			var tale: Dictionary = _tale()
			_journey.panel_opened.emit(Phrase.new(tale["ti"]), Phrase.new("Nonno Remo racconta"), Phrase.new(tale["tx"]))
		&"goodbye":
			closed.emit(_journey.manuel.farewell(_dice) if npc_id == GRUMP and not is_asleep else null)
			return
		&"song":
			_journey.told.emit(Phrase.new("Lino intona la Ballata dell'Eroe di Aldoria..."))
			service_wanted.emit(option)
		_:
			service_wanted.emit(option)
	refresh()


## Rilegge tutto dalla partita: serve dopo un mestiere, che può cambiare monete, stanza o tecniche.
func refresh() -> void:
	_refresh()
	changed.emit()


## Quello che risponde chi ha appena fatto un mestiere. Vale fino alla prossima domanda; la finestra si rifà con [method refresh].
func answer(words: Phrase) -> void:
	_question = -1
	_answer = words


## Le monete in tasca: servono a mostrare che cosa ci si può permettere.
func purse() -> int:
	return _journey.hero.gold


## La prima opzione di un tipo, o null.
func option(kind: StringName, id: String = "") -> TalkOption:
	for one: TalkOption in options:
		if one.kind == kind and (id.is_empty() or one.id == id):
			return one
	return null


# ---------------------------------------------------------------- che cosa si vede
func _refresh() -> void:
	options.clear()
	heading = null
	quest = null
	notice = null
	page_count = _pages.size()
	if is_asleep:
		line = Phrase.new("talk.asleep")
	elif page_count > 0:
		_show_page()
		return
	else:
		line = _greeting if _answer == null else _answer
		if npc_id == KING:
			line = _king_line()
		if _question >= 0:
			line = _answer
			heading = Phrase.new("Hai chiesto: «{0}»", [Phrase.new(_questions()[_question]["ask"])]) if npc_id != GRUMP else null
		_add_story()
		_add_questions()
		_add_quest()
		_add_trade()
	_ask_clerk()
	_add(&"goodbye", Phrase.new("Arrivederci"))


## I mestieri passano da chi li fa. Senza più lezioni, le regole del Maestro non servono.
func _ask_clerk() -> void:
	if not clerk.is_valid():
		return
	var had_lessons: bool = option(&"learn") != null
	options.assign(options.filter(func(one: TalkOption) -> bool: return one.kind not in SERVICES or clerk.call(one)))
	if had_lessons and option(&"learn") == null:
		notice = null


func _show_page() -> void:
	var story: StoryProgress = _journey.story
	heading = Phrase.new("story.act_one", [Phrase.new("{0} · {1}", [story.chapter_title(), story.step_title()])])
	line = _pages[page]
	_add(&"next", Phrase.new("Fine" if page == page_count - 1 else "Continua"))


func _add_story() -> void:
	var story: StoryProgress = _journey.story
	if story.teller() == npc_id:
		_add(&"listen", Phrase.new("Ascolta")).note = Phrase.new("story.act_one", [Phrase.new("{0} · {1}", [story.chapter_title(), story.step_title()])])
	if npc_id == KING and story.stage == StoryProgress.Stage.BEFORE_OATH:
		_add(&"oath", Phrase.new("Accetta la missione del Re"))


func _add_questions() -> void:
	var all: Array[Dictionary] = _questions()
	for i: int in all.size():
		var option_made: TalkOption = _add(all[i]["kind"], Phrase.new(all[i]["label"]), all[i]["legend"], all[i]["price"])
		option_made.index = i
		option_made.is_open = i == _question


func _add_quest() -> void:
	var active: QuestLog.Active = _journey.quests.of_giver(npc_id)
	var id: String = active.id if active != null else _journey.quests.offer(npc_id, _journey.hero.level, _journey.story)
	if id.is_empty():
		if _person().has("qs") and _journey.quests.is_full():
			notice = Phrase.new("Hai già 5 missioni attive: completane qualcuna.")
		return
	quest = QuestCard.new()
	quest.id = id
	quest.title = Phrase.new(QuestLog.info(id)["ti"])
	quest.text = Phrase.new(QuestLog.info(id)["tx"])
	quest.reward = QuestLog.reward(id, _journey.hero.level)
	if active == null:
		quest.state = &"offered"
		_add(&"quest_accept", Phrase.new("Accetta"), id)
	elif active.is_ready():
		quest.state = &"ready"
		_add(&"quest_deliver", Phrase.new("Consegna"), id)
	else:
		quest.state = &"active"
		quest.progress = active.progress()


func _add_trade() -> void:
	var role: String = _person().get("role", "")
	if TRADES.has(role):
		_add(TRADES[role][0], Phrase.new(TRADES[role][1]))
	match role:
		"smith":
			_add(&"upgrade", Phrase.new("talk.upgrade"))
		"inn":
			_add(&"inn", Phrase.new("talk.rest"), "", INN_PRICE)
		"buyer":
			_add(&"sell", Phrase.new("talk.sell_fish" if _person()["buy"] == "fish" else "talk.sell_harvest"), _person()["buy"])
		"motel":
			if _journey.room > 0:
				notice = Phrase.new("talk.your_room", [_journey.room, _journey.stash.size(), STASH_SIZE])
			else:
				_add(&"motel", Phrase.new("talk.rent_room"), "", ROOM_PRICE)
		"master":
			notice = Phrase.new("«ASCOLTA BENE, ALLIEVO! LE TECNICHE SI USANO CON I TASTI 1, 2, 3 E 4! OGNUNA HA UN TEMPO DI RICARICA! E NON LAMENTARTI!»")
			for skill: Dictionary in GameTables.list("combattimento", "SKL"):
				_add_skill(skill)
	if npc_id == STORYTELLER:
		_add(&"tale", Phrase.new("Ascolta una storia")).note = Phrase.new(_tale()["ti"])


func _add_skill(skill: Dictionary) -> void:
	var lesson: TalkOption = _add(&"learn", Phrase.new("talk.learn", [Phrase.new(skill["n"])]), skill["id"], int(skill["c"]))
	lesson.note = Phrase.new(skill["ds"])
	if skill["id"] in _journey.skills:
		lesson.is_enabled = false
		lesson.note = Phrase.new("talk.learned")
	elif _journey.hero.level < skill["lv"]:
		lesson.is_enabled = false
		lesson.note = Phrase.new("Serve il livello {0}", [int(skill["lv"])])


func _add(kind: StringName, label: Phrase, id: String = "", price: int = 0) -> TalkOption:
	var made := TalkOption.new(kind, label, id, price)
	options.append(made)
	return made


# ---------------------------------------------------------------- battute
func _pick_greeting() -> Phrase:
	var lines: Array = _person().get("ln", [])
	if npc_id == SAGE:
		return _sage_line()
	if npc_id == CAT:
		return Phrase.new(CAT_LINE)
	if _is_villager():
		lines = GameTables.list("dialoghi", "VLINES")
	# Qualcuno cambia battute con la città che cambia; nella prima fase è solo chi ha una voce «0».
	var phases: Dictionary = GameTables.table("storia", "ALLN").get(npc_id, {})
	lines = phases.get("0", lines)
	return Phrase.new(lines[_dice.index(lines.size())] if not lines.is_empty() else "...")


func _king_line() -> Phrase:
	return Phrase.new(KING_LINES[_journey.story.stage], [_journey.shards.size(), Phrase.list(_missing_shards())])


func _missing_shards() -> Array[Phrase]:
	var names: Array[Phrase] = []
	for id: String in GameTables.list("dungeon", "SHARDS"):
		if id not in _journey.shards:
			names.append(Phrase.new(GameTables.table("dungeon", "DG")[id]["n"]))
	return names


func _sage_line() -> Phrase:
	if _journey.story.stage == StoryProgress.Stage.BEFORE_OATH:
		return Phrase.new(SAGE_BEFORE)
	for id: String in GameTables.list("dungeon", "SHARDS"):
		if id not in _journey.shards and _journey.story.stage == StoryProgress.Stage.SHARDS:
			return Phrase.new(SAGE_HINT, [Phrase.new(GameTables.table("dungeon", "DG")[id]["n"]), Phrase.new(GameTables.table("dungeon", "DGH")[id])])
	return Phrase.new(SAGE_AFTER)


static func _tale() -> Dictionary:
	return GameTables.list("storia", "ALST")[0]


# ---------------------------------------------------------------- domande
## Le domande che si possono fare adesso: le sue di sempre, poi le leggende che la storia ha già aperto.
func _questions() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var fixed: Array = []
	match npc_id:
		KING:
			fixed = GameTables.table("dialoghi", "QA")["re"]
			if _journey.story.stage == StoryProgress.Stage.CHAMPION:
				fixed = fixed + GameTables.table("dialoghi", "QA")["re5"]
		INSPECTOR:
			fixed = GameTables.table("dialoghi", "QA")["carlo"]
		MOREAU:
			fixed = GameTables.list("dialoghi", "MQ")
		GRUMP:
			for one: Array in Grump.questions():
				var is_drink: bool = one[1] == null
				list.append({"kind": &"drink" if is_drink else &"question", "ask": one[0], "label": "talk.offer_drink" if is_drink else one[0],
					"answer": "", "legend": "", "price": Grump.DRINK_PRICE if is_drink else 0})
	for one: Array in fixed:
		list.append({"kind": &"question", "ask": one[0], "label": one[0], "answer": one[1], "legend": "", "price": 0})
	for legend: Dictionary in GameTables.list("atto1", "A1LEG"):
		var tellers: Dictionary = legend["who"]
		if tellers.has(npc_id) and _knows(legend["dopo"]):
			var one: Array = tellers[npc_id]
			list.append({"kind": &"question", "ask": one[0], "label": one[0], "answer": one[1], "legend": legend["k"], "price": 0})
	return list


## Una leggenda si può chiedere dopo un capitolo, o dal giuramento in poi.
func _knows(chapter: Variant) -> bool:
	return _journey.story.stage != StoryProgress.Stage.BEFORE_OATH if chapter == null else chapter in _journey.story.chapters


func _ask(option_chosen: TalkOption) -> void:
	_question = option_chosen.index
	if npc_id == GRUMP:
		_answer = _journey.manuel.ask(_question, _journey.playtime, _journey.hero, _dice)
		return
	_answer = Phrase.new(_questions()[_question]["answer"])
	if not option_chosen.id.is_empty() and option_chosen.id not in _journey.story.legends:
		_journey.story.legends.append(option_chosen.id)


# ---------------------------------------------------------------- chi è
func _person() -> Dictionary:
	return GameTables.table("personaggi", "NPCS").get(npc_id, {})


func _is_villager() -> bool:
	return npc_id.begins_with(VILLAGER) and _person().is_empty()


static func _villager_name(who: String) -> String:
	var names: Array = GameTables.list("personaggi", "VILL")
	var place: String = who.trim_prefix(VILLAGER)
	return names[int(place) % names.size()] if place.is_valid_int() else who
