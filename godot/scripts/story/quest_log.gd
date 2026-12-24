class_name QuestLog
extends RefCounted
## Le missioni secondarie: chi ne offre, quelle in corso, quante volte sono state finite. Le regole sono quelle dell'originale.

signal changed
signal accepted(quest: Active)
## Un nemico, una raccolta o una chiacchierata che conta. [param found] è il nome della cosa raccolta, vuoto se non si raccoglie.
signal advanced(quest: Active, found: String)
signal delivered(quest: Active, gold: int, xp: int)

## Quante se ne tengono insieme.
const LIMIT: int = 5
const DROP_CHANCE: float = 0.55
## Il Moreau offre queste prima del suo elenco, una dopo l'altra.
const FIRST_OF_MOREAU: Array[String] = ["mo5", "mo6"]


## Una missione in corso.
class Active:
	extends RefCounted
	var id: String
	## Chi l'ha data: si consegna a lui.
	var giver: String
	var count: int = 0

	func _init(quest: String, npc_id: String, done: int = 0) -> void:
		id = quest
		giver = npc_id
		count = done

	func needed() -> int:
		return int(QuestLog.info(id).get("n", 1))

	func is_ready() -> bool:
		return count >= needed()

	func title() -> Phrase:
		return Phrase.new(QuestLog.info(id)["ti"])

	## A che punto è: «3/8», «parla con …», «torna da …».
	func progress() -> Phrase:
		var quest: Dictionary = QuestLog.info(id)
		if quest["t"] == "step":
			return Phrase.new("torna dal Moreau" if count > 0 else quest["pg"])
		if quest["t"] == "talk":
			return Phrase.new("torna da {0}", [QuestLog.person(giver)]) if count > 0 else Phrase.new("parla con {0}", [QuestLog.person(quest["to"])])
		return Phrase.new("{0}/{1}", [count, needed()])


var active: Array[Active] = []
## Quante volte è stata consegnata ogni missione.
var done: Dictionary[String, int] = {}
## Da che punto del suo elenco ricomincia ogni personaggio.
var turn: Dictionary[String, int] = {}
## I passaggi e i mestieri aperti dalle missioni («rovine», «mulino»…).
var unlocked: Array[String] = []


static func info(id: String) -> Dictionary:
	return GameTables.table("missioni", "QT")[id]


static func exists(id: String) -> bool:
	return GameTables.table("missioni", "QT").has(id)


static func person(npc_id: String) -> Phrase:
	return Phrase.new(GameTables.table("personaggi", "NPCS")[npc_id]["n"])


static func from_data(data: Dictionary) -> QuestLog:
	var quests := QuestLog.new()
	for one: Variant in Record.list(data, "active"):
		if one is not Dictionary or quests.active.size() >= LIMIT:
			continue
		quests._restore(Record.text(one, "id"), Record.text(one, "giver"), Record.whole(one, "count"))
	quests.done = Record.counts(data, "done")
	quests.turn = Record.counts(data, "turn")
	quests.unlocked = Record.names(data, "unlocked")
	return quests


func to_data() -> Dictionary:
	return {
		"active": active.map(func(quest: Active) -> Dictionary: return {"id": quest.id, "giver": quest.giver, "count": quest.count}),
		"done": done.duplicate(), "turn": turn.duplicate(), "unlocked": unlocked.duplicate(),
	}


## Rimette una missione letta da un salvataggio, se esiste ancora ed è davvero di quel personaggio.
func _restore(id: String, giver: String, count: int) -> void:
	if exists(id) and id not in _retired() and of_giver(giver) == null and (id in _quests_of(giver) or (giver == "moreau" and id in FIRST_OF_MOREAU)):
		var quest := Active.new(id, giver)
		quest.count = clampi(count, 0, quest.needed())
		active.append(quest)


# ---------------------------------------------------------------- offerte
## La missione che un personaggio offre adesso, o vuoto. Ne dà una alla volta.
func offer(npc_id: String, level: int, story: StoryProgress) -> String:
	if of_giver(npc_id) != null or is_full():
		return ""
	if npc_id == "moreau":
		for id: String in FIRST_OF_MOREAU:
			if not done.has(id) and (id == FIRST_OF_MOREAU[0] or done.has(FIRST_OF_MOREAU[0])) and _suits(id, level, story):
				return id
	var list: Array = _quests_of(npc_id)
	for i: int in list.size():
		var id: String = list[(turn.get(npc_id, 0) + i) % list.size()]
		if _suits(id, level, story):
			return id
	return ""


func _suits(id: String, level: int, story: StoryProgress) -> bool:
	var quest: Dictionary = info(id)
	if (quest.has("once") and done.has(id)) or quest.get("lv", 0) > level + 1 or id in _retired():
		return false
	if quest.has("req") and quest["req"] not in unlocked:
		return false
	var dungeons: Array = GameTables.table("missioni", "MSDG").get(id, [])
	return dungeons.is_empty() or dungeons.any(story.can_enter)


func is_full() -> bool:
	return active.size() >= LIMIT


## Quella in corso di un personaggio, o null.
func of_giver(npc_id: String) -> Active:
	for quest: Active in active:
		if quest.giver == npc_id:
			return quest
	return null


## Quanto paga, al livello di chi consegna: x oro, y esperienza.
static func reward(id: String, level: int) -> Vector2i:
	var quest: Dictionary = info(id)
	return Vector2i(roundi(quest["g"] * (1.0 + level * 0.06)), roundi(quest["x"] * (1.0 + level * 0.085)))


func accept(npc_id: String, id: String) -> bool:
	if not exists(id) or of_giver(npc_id) != null or is_full():
		return false
	var quest := Active.new(id, npc_id)
	active.append(quest)
	var list: Array = _quests_of(npc_id)
	turn[npc_id] = (list.find(id) + 1) % list.size()
	accepted.emit(quest)
	changed.emit()
	return true


## Consegna a chi l'ha data e dà il premio. Falso se non c'è niente da consegnare.
func deliver(npc_id: String, hero: HeroSheet) -> bool:
	var quest: Active = of_giver(npc_id)
	if quest == null or not quest.is_ready():
		return false
	var prize: Vector2i = reward(quest.id, hero.level)
	active.erase(quest)
	done[quest.id] = done.get(quest.id, 0) + 1
	var way: String = info(quest.id).get("unl", "")
	if not way.is_empty() and way not in unlocked:
		unlocked.append(way)
	hero.gold += prize.x
	hero.gain_xp(prize.y)
	delivered.emit(quest, prize.x, prize.y)
	changed.emit()
	return true


## La toglie: il conto si perde, e la prossima offerta di quel personaggio è un'altra.
func abandon(npc_id: String) -> bool:
	var quest: Active = of_giver(npc_id)
	if quest == null:
		return false
	active.erase(quest)
	changed.emit()
	return true


# ---------------------------------------------------------------- conteggi
## Un nemico sconfitto conta per tutte le missioni che lo vogliono, in qualunque zona.
func slain(kind: String, dice: SeededRandom) -> void:
	for quest: Active in active:
		var what: Dictionary = info(quest.id)
		if quest.is_ready() or kind not in what.get("e", []):
			continue
		if what["t"] in ["kill", "boss"]:
			_count(quest, "")
		elif what["t"] == "col" and dice.chance(what.get("ch", DROP_CHANCE)):
			_count(quest, what["it"])


## Aprire la conversazione basta, anche se dorme.
func talked(npc_id: String) -> void:
	for quest: Active in active:
		var what: Dictionary = info(quest.id)
		if what["t"] == "talk" and what["to"] == npc_id and not quest.is_ready():
			_count(quest, "")


func gathered(resource: String) -> void:
	for quest: Active in active:
		var what: Dictionary = info(quest.id)
		if what["t"] == "gat" and what["r"] == resource and not quest.is_ready():
			_count(quest, GameTables.table("oggetti", "RESN")[resource])


## Vero se qualcuno aspetta che si parli con questo personaggio.
func is_expected(npc_id: String) -> bool:
	return active.any(func(quest: Active) -> bool: return info(quest.id).get("to", "") == npc_id and not quest.is_ready())


func _count(quest: Active, found: String) -> void:
	quest.count += 1
	advanced.emit(quest, found)
	changed.emit()


static func _quests_of(npc_id: String) -> Array:
	return (GameTables.table("personaggi", "NPCS").get(npc_id, {}) as Dictionary).get("qs", [])


## Le missioni tolte quando la storia è cambiata: non si offrono e spariscono dal diario.
static func _retired() -> Array:
	return GameTables.table("missioni", "MSOLD")["$set"]
