class_name HeroFile
extends RefCounted
## Il file [code].voxelia-eroe.json[/code] del gioco originale: lo legge, lo controlla e ne fa una partita; e ne scrive uno che
## l'originale accetta. Il codice serve contro i file rovinati, non contro chi bara: per questo quello che entra si ripulisce sempre.

const FORMAT: String = "voxelia-eroe"
const EXTENSION: String = ".voxelia-eroe.json"
const FILE_VERSION: int = 1
## La versione dell'originale con cui i file sono stati provati, e quella dei suoi salvataggi.
const GAME: String = "10.1.2"
const SAVE_VERSION: int = 4
const LARGEST_FILE: int = 25 * 1024 * 1024
const NIGHTMARE: int = 3
## I campi dell'originale che il remake non usa ancora: si tengono da parte così come sono. Tutto il resto si butta.
const CARRIED: Array[String] = ["hc", "seen", "fish", "rod", "egg", "dream", "pick", "secR1", "secR2", "te", "s7", "key", "tru",
	"vdp", "vprop", "vdug", "vcult", "vn", "vl", "vld", "navw", "frec", "bat", "sea", "rep", "pets", "pet", "seal", "seal0", "bst", "cb19", "mal", "a3",
	"a88", "alc", "ani47", "bac48", "cav", "crt47", "dep55", "disc", "dugH", "egg47", "egg55", "ess55", "ev46b", "ev46d", "iv86", "kd", "lav47",
	"mest", "nt86", "ol48", "th86", "tit48", "unl48", "vv", "x47"]
## Un eroe vero ne ha qualche migliaio di lettere: di più, il file è stato gonfiato.
const CARRIED_LIMIT: int = 262144
## Quanti pezzi si tengono al massimo fra zaino e baule: molti più di quanti ne permetta il gioco.
const ITEMS_LIMIT: int = 500
## I pezzi dell'Atto I che il remake non usa ancora (Tolomino e la Gazzetta).
const CARRIED_ACT: Array[String] = ["tol", "np"]
const OLD_STORY: String = "Voxelia 8.18 ha una Storia nuova dall'inizio: le partite della Storia di prima non si possono continuare. Le schegge della Corona, Tomorrow e i tuoi mondi restano."

## La partita letta, o null se il file non va bene.
var journey: Journey
## Perché il file non va bene. Null se va bene.
var error: Phrase
## Una cosa da dire a chi importa, anche se è andato tutto bene. Null se non c'è niente da dire.
var notice: Phrase
## Quello che c'è scritto nel file, da mostrare prima di importare: un eroe della vecchia Storia ricomincia dal livello 1.
var game: String = ""
var hero_name: String = ""
var level: int = 0
var difficulty: int = 1


# ---------------------------------------------------------------- leggere
static func read(text: String) -> HeroFile:
	var file := HeroFile.new()
	if text.to_utf8_buffer().size() > LARGEST_FILE:
		file.error = Phrase.new("Il file è troppo grande per essere un eroe di Voxelia")
		return file
	var parsed: Variant = _parse(text.trim_prefix("\ufeff"))
	var data: Dictionary = parsed if parsed is Dictionary else {}
	if parsed == null:
		file.error = Phrase.new("Il file non si legge: non è un file di Voxelia o è rovinato.")
	else:
		file.error = _problem(text, data)
	if file.error == null:
		file.game = Record.text(data, "gioco")
		file._open(data["dati"])
	return file


## I controlli dell'originale, nello stesso ordine e con gli stessi messaggi.
static func _problem(text: String, data: Dictionary) -> Phrase:
	if Record.text(data, "formato") != FORMAT:
		return Phrase.new("Questo è un mondo di Voxelia Studio: si importa dal Parco giochi." if data.get("maps") and data.get("name")
				else "Il file non è un eroe di Voxelia.")
	if Record.number(data, "v") != FILE_VERSION:
		return Phrase.new("Il file viene da una versione più nuova del gioco: aggiorna Voxelia e riprova.")
	var mode: String = Record.text(data, "modo")
	if mode not in ["story", "ow"]:
		return Phrase.new("Il file non dice di che modalità è l'eroe.")
	var save: Dictionary = Record.table(data, "dati")
	if save.get("p") is not Dictionary:
		return Phrase.new("Nel file manca l'eroe.")
	if save.get("stagione"):
		return Phrase.new("save.seasonal")
	if not _is_intact(text, save, Record.text(data, "controllo")):
		return Phrase.new("Il file è stato modificato o si è rovinato: il codice di controllo non torna. Non lo importo.")
	if Record.whole(save, "v") > SAVE_VERSION:
		return Phrase.new("Il salvataggio viene da una versione più nuova del gioco: aggiorna Voxelia e riprova.")
	if Record.whole(save, "df") == NIGHTMARE:
		return Phrase.new("È un eroe in difficoltà Incubo: con la morte permanente non si importa.")
	var level: float = Record.number(save["p"], "lv")
	if level < 1.0 or level > HeroSheet.LEVEL_LIMIT:
		return Phrase.new("I dati dell'eroe non sono validi (livello).")
	if mode == "story" and save.get("ow"):
		return Phrase.new("I dati dicono che è un eroe di Tomorrow, ma il file lo segna come della Storia: non lo importo.")
	return Phrase.new("save.tomorrow_hero") if mode == "ow" else null


## Il codice si calcola sul testo esatto di «dati». Se qualcuno ha solo riordinato gli spazi del file il testo non torna, ma quello che
## c'è scritto sì: l'originale lo accetta, e anche noi.
static func _is_intact(text: String, save: Dictionary, wanted: String) -> bool:
	return JsonText.checksum(JsonText.member(text, "dati")) == wanted or JsonText.checksum(JsonText.write(save)) == wanted


## Null se non è JSON. Un nome tagliato a metà di un emoji lascia mezzo carattere, che JavaScript scrive e Godot non legge: si toglie.
static func _parse(text: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(text) == OK:
		return parser.data
	var half := RegEx.create_from_string("(?i)\\\\ud[89ab][0-9a-f]{2}(?!\\\\ud[c-f])|(?<!\\\\ud[89ab][0-9a-f]{2})\\\\ud[c-f][0-9a-f]{2}")
	return parser.data if parser.parse(half.sub(text, "", true)) == OK else null


func _open(save: Dictionary) -> void:
	var p: Dictionary = save["p"]
	hero_name = Journey.clean_name("", Record.text(save, "name"))
	level = Record.whole(p, "lv")
	difficulty = clampi(Record.whole(save, "df", 1), 0, NIGHTMARE)
	# Prima della 8.18 la Storia era un'altra: si ricomincia, con lo stesso nome e lo stesso aspetto.
	if p.get("a1x") is not Dictionary:
		journey = Journey.newborn(hero_name, HeroLook.clean(p.get("ap")), difficulty)
		notice = Phrase.new(OLD_STORY)
		return
	var act: Dictionary = p["a1x"]
	var choices: Dictionary = Record.table(p, "st48")
	var gifts: Dictionary = Record.table(choices, "g")
	var gift_day: String = str(gifts.keys()[-1]) if not gifts.is_empty() else ""
	journey = Journey.from_data({
		"name": hero_name, "look": p.get("ap"), "kills": p.get("kills"), "runs": p.get("runs"), "wins": p.get("done"), "lore": p.get("lore"),
		"secrets": _keys(p, "sec"), "herbs": p.get("res"), "films_seen": _keys(p, "fsn"), "skills": _keys(p, "skl"), "room": p.get("room"),
		"nights": p.get("slp"), "has_dreamt": p.get("dreamt"), "memory": {"dug": _keys(p, "dug")},
		"bag": p.get("bag"), "sold": _keys(p, "sold"), "stash": _gear(Record.list(p, "stash")), "carried": _carried(p, act),
		"hero": {"level": p.get("lv"), "xp": p.get("xp"), "gold": p.get("g"), "potions": p.get("pot"), "clock_minutes": p.get("gt"),
			"difficulty": difficulty, "backpack": _gear(Record.list(p, "inv")), "worn": _worn(Record.table(p, "eq"))},
		"story": {"stage": p.get("st"), "step": act.get("s"), "count": act.get("kc"), "chapters": _keys(act, "ch"), "shards": p.get("sh"),
			"figures": _keys(act, "cu"), "legends": _keys(act, "leg")},
		"quests": {"active": Record.list(p, "q").filter(func(one: Variant) -> bool: return one is Dictionary).map(_quest), "done": p.get("qd"),
			"turn": p.get("qi"), "unlocked": _keys(p, "unl")},
		"deeds": {"lords": choices.get("b"), "dilemmas": choices.get("d"), "gift_day": gift_day, "givers": _keys(gifts, gift_day)},
	})
	# La vita si rilegge per ultima: quella massima dipende dalla via, che prima non si conosceva.
	journey.hero.life = clampi(Record.whole(p, "hp", journey.hero.life_max()), 1, journey.hero.life_max())


## L'originale tiene molti elenchi come dizionari di 1: {"c1": 1}.
static func _keys(data: Dictionary, field: String) -> Array:
	var marks: Dictionary = Record.table(data, field)
	return marks.keys().filter(func(id: Variant) -> bool: return true if marks[id] else false)


static func _quest(one: Dictionary) -> Dictionary:
	return {"id": one.get("id"), "giver": one.get("npc"), "count": one.get("c")}


static func _gear(items: Array) -> Array:
	return items.slice(0, ITEMS_LIMIT).map(GearRecord.from_original).filter(func(item: GearItem) -> bool: return item != null).map(GearRecord.to_data)


static func _worn(slots: Dictionary) -> Dictionary:
	var worn: Dictionary = {}
	for slot: StringName in GearItem.SLOTS:
		var item: GearItem = GearRecord.from_original(slots.get(str(slot)))
		if item != null and item.slot == slot:
			worn[str(slot)] = GearRecord.to_data(item)
	return worn


static func _carried(p: Dictionary, act: Dictionary) -> Dictionary:
	var kept: Dictionary = {}
	for field: String in CARRIED:
		if p.get(field) != null:
			kept[field] = p[field]
	# Quelli mai usati (vuoti o a zero) si rimettono da soli scrivendo.
	for field: String in CARRIED_ACT:
		if act.get(field):
			kept["a1x." + field] = act[field]
	return kept if JsonText.write(kept).length() <= CARRIED_LIMIT else {}


# ---------------------------------------------------------------- scrivere
## Perché una partita non si può esportare, o null.
static func refusal(from: Journey) -> Phrase:
	return Phrase.new("Gli eroi in difficoltà Incubo non si esportano: la morte è permanente") if from.hero.difficulty == NIGHTMARE else null


## Il testo del file. Vuoto se la partita non si può esportare. [param now] è il momento, in secondi dal 1970.
static func write(from: Journey, now: float) -> String:
	if refusal(from) != null:
		return ""
	var hero: HeroSheet = from.hero
	var save: Dictionary = {"v": SAVE_VERSION, "name": from.hero_name, "code": "", "df": hero.difficulty, "t": int(now * 1000.0), "gnd": {}, "p": _hero(from)}
	var text: String = JsonText.write(save, JsonText.SAFE)
	var head: Dictionary = {
		"formato": FORMAT, "v": FILE_VERSION, "gioco": GAME, "modo": "story", "esportato": Time.get_datetime_string_from_unix_time(int(now)) + ".000Z",
		"eroe": {"nome": from.hero_name, "livello": hero.level, "difficolta": GameTables.list("combattimento", "DFS")[hero.difficulty]["n"]},
		"controllo": JsonText.checksum(text),
	}
	# «dati» si attacca così com'è: è il testo su cui è stato fatto il codice.
	return JsonText.write(head).trim_suffix("}") + ",\"dati\":" + text + "}"


static func _hero(from: Journey) -> Dictionary:
	var hero: HeroSheet = from.hero
	var story: StoryProgress = from.story
	var kept: Dictionary = from.carried.duplicate(true)
	var act: Dictionary = {"s": story.step, "kc": story.count, "ch": _marks(story.chapters), "cu": _marks(story.figures), "leg": _marks(story.legends),
		"tol": {}, "np": 0}
	for field: String in CARRIED_ACT:
		if kept.has("a1x." + field):
			act[field] = kept["a1x." + field]
			kept.erase("a1x." + field)
	var worn: Dictionary = {}
	for slot: StringName in GearItem.SLOTS:
		if hero.backpack.worn.get(slot) != null:
			worn[str(slot)] = GearRecord.to_original(hero.backpack.worn[slot])
	var p: Dictionary = {
		"lv": hero.level, "xp": hero.xp, "g": hero.gold, "pot": hero.potions, "hp": hero.life, "eq": worn,
		"inv": hero.backpack.items.map(GearRecord.to_original),
		"q": from.quests.active.map(func(quest: QuestLog.Active) -> Dictionary: return {"id": quest.id, "npc": quest.giver, "c": quest.count}),
		"qd": from.quests.done, "qi": from.quests.turn, "st": story.stage, "sh": story.shards, "lore": from.lore, "runs": from.runs, "done": from.wins,
		"kills": from.kills, "gt": from.clock_minutes, "ap": from.look, "unl": _marks(from.quests.unlocked), "res": from.herbs, "bag": from.bag,
		"skl": _marks(from.skills), "sec": _marks(from.secrets), "room": from.room, "stash": from.stash.map(GearRecord.to_original),
		"sold": _marks(from.sold), "st48": {"b": from.deeds.lords, "d": from.deeds.dilemmas, "g": _gifts(from.deeds)}, "a1x": act,
		"fsn": _marks(from.films_seen), "dug": _marks(from.memory.dug),
	}
	if from.nights > 0:
		p["slp"] = from.nights
	if from.has_dreamt:
		p["dreamt"] = 1
	p.merge(kept)
	return p


static func _marks(names: Array[String]) -> Dictionary:
	var marks: Dictionary = {}
	for name: String in names:
		marks[name] = 1
	return marks


static func _gifts(deeds: Deeds) -> Dictionary:
	return {deeds.gift_day: _marks(deeds.givers)} if not deeds.gift_day.is_empty() else {}


## Il nome del file, come lo fa l'originale: «Èroe d'Oro!» → [code]voxelia_Eroe_d_Oro_liv5_storia_2026-06-15.voxelia-eroe.json[/code].
static func file_name(from: Journey, date: String) -> String:
	var plain: String = _without_accents(from.hero_name if not from.hero_name.is_empty() else "eroe")
	plain = RegEx.create_from_string("[^A-Za-z0-9_\\-]+").sub(plain, "_", true)
	plain = RegEx.create_from_string("^_+|_+$").sub(plain, "", true)
	return "voxelia_%s_liv%d_storia_%s%s" % [plain if not plain.is_empty() else "eroe", from.hero.level, date, EXTENSION]


## Godot non scompone le lettere accentate: bastano quelle che si scrivono in Europa occidentale.
static func _without_accents(text: String) -> String:
	const ACCENTED: String = "ÀÁÂÃÄÅàáâãäåÇçÈÉÊËèéêëÌÍÎÏìíîïÑñÒÓÔÕÖòóôõöÙÚÛÜùúûüÝýÿŠšŽž"
	const PLAIN: String = "AAAAAAaaaaaaCcEEEEeeeeIIIIiiiiNnOOOOOoooooUUUUuuuuYyySsZz"
	var plain: String = ""
	for letter: String in text:
		var place: int = ACCENTED.find(letter)
		plain += PLAIN[place] if place >= 0 else letter
	return plain
