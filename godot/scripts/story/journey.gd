class_name Journey
extends RefCounted
## La partita: tutto quello che si salva. Tiene l'eroe, la storia, le missioni, le scelte, e fa da portavoce: le cose successe si
## raccontano a lei, e lei dice che cosa mostrare. Non disegna, non suona e non scrive file ([SaveStore]).

## È successo qualcosa che non si deve perdere: conviene salvare.
signal milestone
## Una riga di messaggio in basso.
signal told(message: Phrase)
## Un cartello: titolo e riga sotto (può mancare).
signal announced(title: Phrase, text: Phrase)
## Un testo da leggere con calma. [param note] è la riga piccola sotto il titolo, può mancare.
signal panel_opened(title: Phrase, note: Phrase, text: Phrase)
## Un filmato da mostrare, una volta sola per partita: l'identificativo per [method Films.of]. Il pannello che arriva insieme aspetta la fine.
signal film_wanted(id: String)

const NAME_LIMIT: int = 14
const NO_NAME: String = "Eroe"
## Dove ricomincia ogni partita: la zona e la casella non si salvano, come nell'originale.
const HOME_ZONE: String = "town"
const HOME := Vector2(35.5, 43.5)
const OATH_FILM: String = "giuramento"
const ARRIVAL_FILM: String = "a1_arrivo"
const SHARD_FILM: String = "fr_"
const PLAIN_BAG: int = 24
const SECRET_XP: int = 25
## I premi per chi trova tutti i segreti del castello, e tutti i segreti.
const CASTLE_PRIZE: int = 400
const SECRETS_PRIZE: int = 1000

var hero: HeroSheet
var hero_name: String = NO_NAME
var look: Dictionary[StringName, int] = {}
var story: StoryProgress
var quests: QuestLog
var deeds: Deeds
## L'orologio del mondo: il solo che c'è, legge e scrive l'ora sulla scheda dell'eroe.
var clock: WorldClock
## I minuti di gioco dall'inizio: 480 = giorno 1, ore 8.
var clock_minutes: float:
	get:
		return hero.clock_minutes
	set(value):
		hero.clock_minutes = value
## I secondi veri passati a giocare.
var playtime: float = 0.0
var kills: int = 0
## Il ciclo di ogni dungeon (cresce a ogni vittoria) e quante volte è stato vinto.
var runs: Dictionary[String, int] = {}
var wins: Dictionary[String, int] = {}
var shards: Array[String]:
	get:
		return story.shards
var karma: int:
	get:
		return deeds.karma()
## Le pagine del diario di Malakar, nell'ordine in cui si trovano, e i segreti letti.
var lore: Array[String] = []
var secrets: Array[String] = []
## Tutto quello che si raccoglie: erbe, legna, grano…
var herbs: Dictionary[String, int] = {}
var films_seen: Array[String] = []
## Le tecniche imparate dal Maestro Dino.
var skills: Array[String] = []
## La stanza del motel (0 = nessuna) e il suo baule.
var room: int = 0
var stash: Array[GearItem] = []
## Quante notti si è dormito, e se il sogno del Saggio è già venuto.
var nights: int = 0
var has_dreamt: bool = false
## Quello che il mondo ricorda fra una visita e l'altra: scavi, bauli delle case, oggetti lasciati a terra.
var memory := Outing.Memory.new()
## Lo zaino comprato, dal posto 0 di BAGS: decide quanti oggetti ci stanno.
var bag: int = 0:
	set(value):
		bag = clampi(value, 0, _bags().size() - 1)
		hero.backpack.capacity = PLAIN_BAG + int(_bags()[bag]["s"])
## Le merci uniche già comprate.
var sold: Array[String] = []
## Che cosa ricorda ogni mercante della sua vetrina di oggi (vedi [method Shop.to_data]): con [member sold], ricaricando non si trova merce diversa.
var shops: Dictionary = {}
## Quello che un eroe importato dall'originale porta con sé e il remake non usa ancora: torna uguale quando lo si esporta.
var carried: Dictionary = {}
var manuel := Grump.new()


func _init(sheet: HeroSheet = null, progress: StoryProgress = null, log: QuestLog = null, choices: Deeds = null) -> void:
	hero = sheet if sheet != null else HeroSheet.newborn()
	clock = WorldClock.new(hero)
	story = progress if progress != null else StoryProgress.new()
	quests = log if log != null else QuestLog.new()
	deeds = choices if choices != null else Deeds.new()
	look = HeroLook.standard()
	story.page_found.connect(_on_page_found)
	story.counted.connect(_on_counted)
	story.chapter_done.connect(_on_chapter_done)
	story.way_opened.connect(_on_way_opened)
	quests.accepted.connect(_on_quest_accepted)
	quests.advanced.connect(_on_quest_advanced)
	quests.delivered.connect(_on_quest_delivered)
	_follow_path()


## Una partita nuova. [param typed_name] è quello che si è scritto, anche vuoto.
static func newborn(typed_name: String, chosen_look: Dictionary[StringName, int], difficulty: int) -> Journey:
	var journey := Journey.new()
	journey.hero_name = clean_name(typed_name)
	journey.look = HeroLook.clean(chosen_look)
	journey.hero.difficulty = clampi(difficulty, 0, 3)
	return journey


## Il nome come lo tiene l'originale: senza spazi ai lati, «Eroe» se non c'è, senza segni di marcatura, al massimo 14 caratteri.
static func clean_name(typed: String, saved: String = "") -> String:
	var wanted: String = typed.strip_edges()
	if wanted.is_empty():
		wanted = saved if not saved.is_empty() else NO_NAME
	return clip(wanted.replace("<", "").replace(">", "").strip_escapes(), NAME_LIMIT)


## Taglia come JavaScript, che conta due per i caratteri fuori dal piano base (gli emoji). Qui però non resta mai un mezzo carattere.
static func clip(text: String, units: int) -> String:
	var used: int = 0
	for i: int in text.length():
		used += 2 if text.unicode_at(i) > 0xFFFF else 1
		if used > units:
			return text.left(i)
	return text


# ---------------------------------------------------------------- salvataggio
static func from_data(data: Dictionary) -> Journey:
	var journey := Journey.new(HeroSheet.from_data(Record.table(data, "hero")), StoryProgress.from_data(Record.table(data, "story")),
			QuestLog.from_data(Record.table(data, "quests")), Deeds.from_data(Record.table(data, "deeds")))
	journey.hero_name = clean_name("", Record.text(data, "name"))
	journey.look = HeroLook.clean(data.get("look"))
	journey.playtime = maxf(0.0, Record.number(data, "playtime"))
	journey.kills = maxi(0, Record.whole(data, "kills"))
	journey.runs = _known(Record.counts(data, "runs"), GameTables.table("dungeon", "DG"))
	journey.wins = _known(Record.counts(data, "wins"), GameTables.table("dungeon", "DG"))
	journey.lore = Record.names(data, "lore").filter(func(id: String) -> bool: return GameTables.table("storia", "LORE").has(id))
	journey.secrets = Record.names(data, "secrets").filter(func(id: String) -> bool: return _all_secrets().has(id))
	journey.herbs = _known(Record.counts(data, "herbs"), GameTables.table("oggetti", "RESN"))
	journey.films_seen = Record.names(data, "films_seen")
	journey.skills = Record.names(data, "skills").filter(func(id: String) -> bool: return not skill(id).is_empty())
	journey.room = clampi(Record.whole(data, "room"), 0, Services.ROOMS)
	journey.nights = maxi(0, Record.whole(data, "nights"))
	journey.has_dreamt = Record.number(data, "has_dreamt") != 0.0
	journey.memory = Outing.Memory.from_data(Record.table(data, "memory"))
	for one: Variant in Record.list(data, "stash"):
		var item: GearItem = GearRecord.from_data(one)
		if item != null:
			journey.stash.append(item)
	journey.bag = Record.whole(data, "bag")
	journey.sold = Record.names(data, "sold")
	journey.shops = _clean_shops(Record.table(data, "shops"))
	journey.carried = Record.table(data, "carried")
	journey._follow_path()
	return journey


func to_data() -> Dictionary:
	var looks: Dictionary = {}
	for key: StringName in look:
		looks[str(key)] = look[key]
	return {
		"name": hero_name, "look": looks, "hero": hero.to_data(), "story": story.to_data(), "quests": quests.to_data(), "deeds": deeds.to_data(),
		"playtime": playtime, "kills": kills, "runs": runs.duplicate(), "wins": wins.duplicate(), "lore": lore.duplicate(),
		"secrets": secrets.duplicate(), "herbs": herbs.duplicate(), "films_seen": films_seen.duplicate(), "skills": skills.duplicate(),
		"room": room, "nights": nights, "has_dreamt": has_dreamt, "memory": memory.to_data(), "stash": stash.map(GearRecord.to_data), "bag": bag, "sold": sold.duplicate(),
		"shops": shops.duplicate(true), "carried": carried.duplicate(true),
	}


## Un mercante sconosciuto o una riga rovinata si lasciano perdere: al peggio la vetrina si rifà.
static func _clean_shops(saved: Dictionary) -> Dictionary:
	var kept: Dictionary = {}
	for keeper: StringName in [Shop.UGO, Shop.BORIN]:
		var one: Dictionary = Record.table(saved, str(keeper))
		if one.get("stamp") is String:
			kept[str(keeper)] = {"stamp": one["stamp"], "stock_level": maxi(1, Record.whole(one, "stock_level", 1))}
	return kept


## Toglie i nomi che nelle tabelle non ci sono.
static func _known(counts: Dictionary[String, int], names: Dictionary) -> Dictionary[String, int]:
	for id: String in counts.keys():
		if not names.has(id):
			counts.erase(id)
	return counts


# ---------------------------------------------------------------- il tempo
## Un secondo vero è un minuto di gioco. Da non chiamare durante i filmati e i menu, che fermano il mondo.
func step(delta: float) -> void:
	playtime += delta
	clock.step(delta)


# ---------------------------------------------------------------- la storia
func objective() -> Phrase:
	return story.objective()


## Si accetta la missione del Re: il filmato del giuramento, poi le sue parole da rileggere.
func swear() -> bool:
	if not story.swear():
		return false
	want_film(OATH_FILM)
	panel_opened.emit(Phrase.new("La missione del Re"), null, Phrase.new(GameTables.table("storia", "STORY")["intro"]))
	milestone.emit()
	return true


## L'ultima pagina letta di chi racconta la storia.
func heard(npc_id: String) -> void:
	if story.heard(npc_id):
		milestone.emit()


## Si entra in una zona («forest», «tana@1»).
func entered(zone: String) -> void:
	story.entered(zone)
	milestone.emit()


## Un nemico sconfitto: conta per le missioni e per la storia.
func slain(kind: String, zone: String, dice: SeededRandom) -> void:
	kills += 1
	quests.slain(kind, dice)
	if story.slain(kind, zone, dice) and story.count == 0:
		milestone.emit()


## Una cosa raccolta: un'erba, un ramo.
func gathered(resource: String) -> void:
	herbs[resource] = herbs.get(resource, 0) + 1
	quests.gathered(resource)


## Che cosa si è fatto del signore di un dungeon che si arrende.
func judge(dungeon: String, is_spared: bool) -> void:
	var before: StringName = deeds.path()
	deeds.lords[dungeon] = 1 if is_spared else -1
	var lord: Phrase = Phrase.new(GameTables.table("nemici", "E")[GameTables.table("dungeon", "DG")[dungeon]["boss"]]["n"])
	if is_spared:
		announced.emit(Phrase.new("Hai risparmiato {0}", [lord]), Phrase.new("Lo ritroverai nella Casa degli alleati, ad Aldoria"))
	else:
		announced.emit(Phrase.new("Hai finito {0}", [lord]), Phrase.new("Il regno è più sicuro, e la tua fama di guerriero cresce"))
	_path_may_change(before)
	milestone.emit()


## Risponde al dilemma del Viandante. Restituisce null se è andata, altrimenti perché non si può.
func answer_dilemma(day: String, is_kind: bool) -> Phrase:
	var before: StringName = deeds.path()
	var refusal: Phrase = deeds.answer(day, is_kind, hero)
	if refusal == null:
		told.emit(Phrase.new("Il Viandante sorride: «Il regno ha bisogno di gente come te.»" if is_kind else "Il Viandante annuisce piano: «Anche questa è una scelta.»"))
		_path_may_change(before)
		milestone.emit()
	return refusal


## Il dono quotidiano di un signore risparmiato.
func take_gift(day: String, dungeon: String) -> int:
	var coins: int = deeds.take_gift(day, dungeon, hero)
	if coins > 0:
		var lord: String = GameTables.table("nemici", "E")[GameTables.table("dungeon", "DG")[dungeon]["boss"]]["n"]
		told.emit(Phrase.new("{0} ti regala {1} monete e una pozione", [Phrase.new(lord), coins]))
		milestone.emit()
	return coins


## Un dungeon finito: al prossimo ingresso si rigenera, più forte.
func finish_dungeon(dungeon: String) -> void:
	wins[dungeon] = wins.get(dungeon, 0) + 1
	runs[dungeon] = runs.get(dungeon, 0) + 1
	told.emit(Phrase.new("Dungeon completato! Al prossimo ingresso si rigenererà, più forte (ciclo {0}{1}).", [runs[dungeon] + 1, ""]))
	milestone.emit()


## Un frammento raccolto: il pannello, e il filmato con il suo ricordo.
func take_shard(dungeon: String) -> bool:
	if not story.took_shard(dungeon):
		return false
	var text := Phrase.new(GameTables.table("storia", "SHT")[dungeon])
	if shards.size() == StoryProgress.SHARD_COUNT:
		text = Phrase.new("{0}\n\n{1}", [text, Phrase.new("Hai tutti e sei i frammenti! Riportali al Re Aldric, nel castello di Aldoria.")])
	want_film(SHARD_FILM + dungeon)
	panel_opened.emit(Phrase.new("Frammento della Corona ({0}/6)", [shards.size()]), null, text)
	milestone.emit()
	return true


## Una pagina del diario di Malakar. Si può rileggere; vero la prima volta.
func read_page(id: String) -> bool:
	var pages: Dictionary = GameTables.table("storia", "LORE")
	var is_new: bool = id not in lore
	if is_new:
		lore.append(id)
	panel_opened.emit(Phrase.new(pages[id][0]), Phrase.new("journal.page", [lore.size(), pages.size()]), Phrase.new(pages[id][1]))
	if is_new:
		milestone.emit()
	return is_new


## Una figura incappucciata avvicinata, o quello che ha lasciato, letto.
func watcher_met(id: String) -> void:
	var line: Phrase = story.met_watcher(id)
	if line != null:
		told.emit(line)
		milestone.emit()


## Un segreto da leggere. Si può rileggere; vero la prima volta, che dà esperienza.
func find_secret(id: String) -> bool:
	var all: Dictionary = _all_secrets()
	var title := Phrase.new(all[id][4])
	panel_opened.emit(title, null, Phrase.new(all[id][5]))
	if id in secrets:
		return false
	secrets.append(id)
	gain_xp(SECRET_XP)
	announced.emit(Phrase.new("Segreto scoperto"), Phrase.new("{0} · {1}/{2}", [title, secrets.size(), all.size()]))
	if id.begins_with("c") and GameTables.list("segreti", "SECC").all(secrets.has):
		hero.gold += CASTLE_PRIZE
		announced.emit(Phrase.new("I segreti del castello"), Phrase.new("Hai scoperto tutto ciò che il castello nascondeva · +400 oro"))
	if secrets.size() == all.size():
		hero.gold += SECRETS_PRIZE
		announced.emit(Phrase.new("Custode dei segreti di Aldoria"), Phrase.new("Hai trovato tutti i {0} segreti · +1000 oro", [all.size()]))
	milestone.emit()
	return true


## Chiede un filmato, se in questa partita non si è già visto.
func want_film(id: String) -> bool:
	if id in films_seen:
		return false
	films_seen.append(id)
	# Il giuramento e l'arrivo ad Aldoria sono un filmato solo.
	if id == OATH_FILM:
		films_seen.append(ARRIVAL_FILM)
	film_wanted.emit(id)
	return true


# ---------------------------------------------------------------- l'eroe
func gain_xp(amount: int) -> void:
	if hero.gain_xp(amount) > 0:
		_tell_level()


## La caduta. Vero se la partita finisce (Incubo): il salvataggio lo cancella chi lo tiene.
func fall() -> bool:
	var rules: Dictionary = GameTables.list("combattimento", "DFS")[hero.difficulty]
	if rules.has("pm"):
		return true
	hero.fall()
	milestone.emit()
	return false


## I dati di una tecnica, o vuoto se non esiste.
static func skill(id: String) -> Dictionary:
	for one: Dictionary in GameTables.list("combattimento", "SKL"):
		if one["id"] == id:
			return one
	return {}


## Impara una tecnica, pagandola [param price] (il prezzo del giorno).
func learn(id: String, price: int) -> bool:
	if id in skills or hero.level < skill(id)["lv"] or hero.gold < price:
		return false
	hero.gold -= price
	skills.append(id)
	milestone.emit()
	return true


# ---------------------------------------------------------------- le missioni
func accept_quest(npc_id: String, id: String) -> bool:
	return quests.accept(npc_id, id)


func deliver_quest(npc_id: String) -> bool:
	var before: int = hero.level
	if not quests.deliver(npc_id, hero):
		return false
	if hero.level > before:
		_tell_level()
	return true


func abandon_quest(npc_id: String) -> bool:
	return quests.abandon(npc_id)


# ---------------------------------------------------------------- dentro
func _path_may_change(before: StringName) -> void:
	_follow_path()
	if deeds.path() != before:
		var way: Dictionary = GameTables.table("storia", "STP")[str(deeds.path())]
		announced.emit(Phrase.new(way["n"]), Phrase.new(way["d"]))


func _follow_path() -> void:
	hero.life_factor = deeds.life_factor()
	hero.life = mini(hero.life, hero.life_max())


func _tell_level() -> void:
	told.emit(Phrase.new("Livello {0}! Attacco e vita aumentati.", [hero.level]))


func _on_page_found(title: Phrase, text: Phrase) -> void:
	panel_opened.emit(title, null, text)


func _on_counted(goal: Phrase, count: int, needed: int) -> void:
	told.emit(Phrase.new("{0}: {1}/{2}", [goal, count, needed]))


func _on_chapter_done(title: Phrase, dungeon: String) -> void:
	announced.emit(Phrase.new("story.act_one", [title]), Phrase.new("story.now_open", [Phrase.new(GameTables.table("dungeon", "DG")[dungeon]["n"])]))


func _on_way_opened(id: String) -> void:
	if id not in quests.unlocked:
		quests.unlocked.append(id)


func _on_quest_accepted(quest: QuestLog.Active) -> void:
	announced.emit(Phrase.new("Missione accettata"), quest.title())
	milestone.emit()


func _on_quest_advanced(quest: QuestLog.Active, found: String) -> void:
	if QuestLog.info(quest.id)["t"] == "talk":
		told.emit(Phrase.new("Missione aggiornata: {0} — torna da {1}", [quest.title(), QuestLog.person(quest.giver)]))
	else:
		told.emit(Phrase.new("{0}: {1}/{2}", [quest.title() if found.is_empty() else Phrase.new(found), quest.count, quest.needed()]))


func _on_quest_delivered(quest: QuestLog.Active, gold: int, xp: int) -> void:
	told.emit(Phrase.new("Missione completata: {0} (+{1} oro, +{2} XP)", [quest.title(), gold, xp]))
	milestone.emit()


static func _all_secrets() -> Dictionary:
	return GameTables.table("segreti", "SECD")


static func _bags() -> Array:
	return GameTables.list("oggetti", "BAGS")
