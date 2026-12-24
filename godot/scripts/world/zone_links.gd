class_name ZoneLinks
extends RefCounted
## I passaggi di una zona: porte, cancelli e scale, dove portano, chi li tiene chiusi e dove si arriva venendo da un'altra zona.
## Non sa a che punto è la storia: per una porta chiusa chiede con una Callable [code](lock: StringName) -> bool[/code] se la si può aprire.
## Le regole sono in docs/regole/mondo.md, §7.

## Entro quante caselle si può usare un passaggio, o parlare con qualcuno: a 1,70 in punto non si arriva. I Vector2 hanno solo 32 bit, da qui il pelo in meno.
const REACH: float = 1.7 - 0.00001
const HALF := Vector2(0.5, 0.5)
## Il cancello si apre da solo quando l'eroe è a meno di tanto…
const GATE_NEAR: float = 3.6
## …e ogni ventesimo di secondo resta da aprire questa parte di quello che mancava.
const GATE_LEFT: float = 0.88
const LARGEST_RING: int = 5
const KINDS: Dictionary[String, StringName] = {
	"door": &"door", "cancello": &"gate", "gate": &"gate", "exit": &"exit", "up": &"stairs_up", "down": &"stairs_down", "tap": &"tapestry", "dun": &"dungeon",
}
## Le scritte con un pezzo che cambia: nelle traduzioni il pezzo è {0}.
const PATTERNS: Array[String] = ["Esci: ", "Uscita: ", "Stanza "]
const ROOM_LOCK: String = "room"
const ROOM_REFUSAL: String = "La stanza {0} non è tua: affitta una stanza alla reception, al piano terra."
const ANY_REFUSAL: String = "Il passaggio è sbarrato."
const LEVERS: StringName = &"levers"
const LEVERS_REFUSAL: String = "Una grata di ferro chiude la scala. Tira le due leve del piano nello stesso momento."


class Passage extends RefCounted:
	## [code]&"door" &"gate" &"exit" &"stairs_up" &"stairs_down" &"tapestry" &"dungeon"[/code], o [code]&"passage"[/code] per tutto il resto.
	var kind: StringName
	var at: Vector2
	## La zona dove porta: «in_smith», «tana@1».
	var to: String
	## La scritta, da tradurre, e i pezzi da metterci dentro.
	var title: String = ""
	var title_args: Array = []
	## Che cosa serve per passare: &"tana", &"rovine", &"room3", &"levers". Vuoto se è sempre aperto.
	var lock: StringName = &""
	## Quello che si legge trovandolo chiuso.
	var refusal: String = ""
	var refusal_args: Array = []
	## Il segreto da scoprire prima di passare: la prima volta si trova quello, dalla seconda si passa.
	var secret: StringName = &""
	## Un cancello, da 0 chiuso a 1 spalancato. È solo da vedere: si passa usandolo.
	var opening: float = 0.0
	## La voce nei dati, con le misure del cancello. Vuota nei dungeon.
	var source: Dictionary = {}

	func is_barred(can_open: Callable) -> bool:
		return lock != &"" and not (can_open.call(lock) as bool)

	func title_text() -> String:
		return _filled(title, title_args)

	func refusal_text() -> String:
		return _filled(refusal, refusal_args)

	func _filled(text: String, parts: Array) -> String:
		return tr(text).format(parts.map(func(part: Variant) -> Variant: return tr(part as String) if part is String else part))


var zone_id: String
var grid: TileGrid
## Da dove si parte arrivando dal nulla.
var spawn: Vector2
var passages: Array[Passage] = []
## Le caselle dove non si arriva: ci sta un passaggio o una persona.
var _busy: Dictionary[Vector2i, bool] = {}


static func of_zone(zone: ZoneData) -> ZoneLinks:
	var links := ZoneLinks.new()
	links.zone_id = zone.id
	links.grid = zone.grid
	links.spawn = Vector2(zone.spawn) + HALF
	for thing: ZoneData.Entity in zone.entities:
		if thing.kind == "npc":
			links._busy[Vector2i(thing.at)] = true
		elif thing.kind == "po":
			links._add(_from_data(thing))
	return links


## I due passaggi di un piano di dungeon.
static func of_floor(plan: DungeonFloor) -> ZoneLinks:
	var links := ZoneLinks.new()
	links.zone_id = "%s@%d" % [plan.dungeon, plan.number]
	links.grid = plan.grid
	links.spawn = Vector2(plan.arrival) + HALF
	var up := Passage.new()
	up.at = Vector2(plan.way_up) + HALF
	up.to = plan.way_up_to
	if plan.number == 1:
		up.kind = &"exit"
		up.title = "Uscita: {0}"
		up.title_args = [ZoneData.title_of(up.to)]
	else:
		up.kind = &"stairs_up"
		up.title = "Sali al piano {0}"
		up.title_args = [plan.number - 1]
	links._add(up)
	if plan.way_down != DungeonFloor.NOWHERE:
		var down := Passage.new()
		down.kind = &"stairs_down"
		down.at = Vector2(plan.way_down) + HALF
		down.to = plan.way_down_to
		down.title = "Scendi al piano {0}{1}"
		down.title_args = [plan.number + 1, ""]
		if not plan.levers.is_empty():
			down.lock = LEVERS
			down.refusal = LEVERS_REFUSAL
		links._add(down)
	return links


static func _from_data(thing: ZoneData.Entity) -> Passage:
	var passage := Passage.new()
	passage.source = thing.data
	passage.kind = KINDS.get(thing.data.get("st", ""), &"passage")
	passage.at = thing.at
	passage.to = thing.data["to"]
	passage.title = thing.title
	for start: String in PATTERNS:
		if thing.title.begins_with(start):
			passage.title = start + "{0}"
			var part: String = thing.title.trim_prefix(start)
			passage.title_args = [part.to_int() if part.is_valid_int() else part]
	if passage.kind == &"tapestry":
		passage.secret = _secret_at(passage)
	var lock: String = thing.data.get("lock", "")
	var doorway: Dictionary = GameTables.table("atto1", "A1LOCK")
	var dungeon: String = passage.to.get_slice("@", 0)
	if lock.begins_with(ROOM_LOCK):
		passage.refusal = ROOM_REFUSAL
		passage.refusal_args = [lock.trim_prefix(ROOM_LOCK).to_int()]
	elif lock != "":
		passage.refusal = thing.data.get("lockMsg", ANY_REFUSAL)
	elif "@" in passage.to and doorway.has(dungeon):
		# I dungeon della storia si aprono un capitolo alla volta.
		lock = dungeon
		passage.refusal = doorway[dungeon]
	passage.lock = StringName(lock)
	return passage


## Il segreto che sta dietro un arazzo: quello scritto per la stessa casella della galleria.
static func _secret_at(passage: Passage) -> StringName:
	var secrets: Dictionary = GameTables.table("segreti", "SECD")
	for id: String in secrets:
		var entry: Array = secrets[id]
		if entry[0] == "cas_galleria" and Vector2i(roundi(entry[1] as float), roundi(entry[2] as float)) == Vector2i(passage.at):
			return StringName(id)
	return &""


func _add(passage: Passage) -> void:
	passages.append(passage)
	_busy[Vector2i(passage.at)] = true


## Il passaggio più vicino a un punto, o null.
func nearest(from: Vector2, within: float = REACH) -> Passage:
	var best: Passage = null
	for passage: Passage in passages:
		var away: float = passage.at.distance_to(from)
		if away < within:
			within = away
			best = passage
	return best


## Il primo passaggio che porta in una zona, o null.
func to_zone(where: String) -> Passage:
	for passage: Passage in passages:
		if passage.to == where:
			return passage
	return null


## Dove compare l'eroe venendo da [param from_zone]: accanto al passaggio che riporta lì. Se ce n'è più d'uno vale quello che sta nella
## stessa parte della zona: [param was_at] è dov'era prima, da 0 a 1 sui due lati.
func arrival(from_zone: String = "", was_at := Vector2(0.5, 0.5)) -> Vector2:
	var ways: Array[Passage] = passages.filter(func(passage: Passage) -> bool: return passage.to == from_zone)
	var close_to: Vector2 = was_at * grid.size
	if ways.is_empty() and "@" in from_zone:
		# Dal portale del boss: nessun passaggio porta all'ultimo piano, si esce accanto all'ingresso del dungeon.
		var dungeon: String = from_zone.get_slice("@", 0) + "@"
		ways = passages.filter(func(passage: Passage) -> bool: return passage.to.begins_with(dungeon))
		close_to = spawn
	if ways.is_empty():
		return spawn
	var chosen: Passage = ways[0]
	for passage: Passage in ways:
		if passage.at.distance_to(close_to) < chosen.at.distance_to(close_to):
			chosen = passage
	return _beside(Vector2i(chosen.at))


## La prima casella libera intorno, anello dopo anello, da in alto a sinistra.
func _beside(cell: Vector2i) -> Vector2:
	for ring: int in range(1, LARGEST_RING + 1):
		for y: int in range(-ring, ring + 1):
			for x: int in range(-ring, ring + 1):
				var near: Vector2i = cell + Vector2i(x, y)
				if maxi(absi(x), absi(y)) != ring or near.x < 1 or near.y < 1 or near.x >= grid.size - 1 or near.y >= grid.size - 1:
					continue
				if grid.is_free(near) and not _busy.has(near):
					return Vector2(near) + HALF
	return Vector2(grid.free_near(cell)) + HALF


## Apre e chiude i cancelli intorno all'eroe.
func step(delta: float, hero_at: Vector2, can_open: Callable) -> void:
	for passage: Passage in passages:
		if passage.kind != &"gate":
			continue
		var wanted: float = 1.0 if passage.at.distance_to(hero_at) < GATE_NEAR and not passage.is_barred(can_open) else 0.0
		passage.opening = lerpf(wanted, passage.opening, pow(GATE_LEFT, delta / 0.05))
