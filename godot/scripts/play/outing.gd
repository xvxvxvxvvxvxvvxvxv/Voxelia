class_name Outing
extends RefCounted
## Una visita a una zona: la battaglia, le cose del luogo e i premi. Avanza a passi fissi con [method step] e racconta con
## [signal happened]. Non conosce la storia: quello che gliene serve arriva con [Visit], quello che succede lo dice agli altri.
## Per cambiare zona se ne fa un'altra: chi ascolta [code]portal[/code] decide.

signal happened(event: OutingEvent)

const REACH: float = 1.7
const HERB_BACK: float = 75.0
const LEVER_DOWN: float = 18.0
const GUARDIANS: int = 3
## Con tanti nemici in piedi non escono altri guardiani.
const TOO_MANY: int = 40
const GATE_HINT: float = 2.6
const WARMTH: float = 1.9
## Quanta vita ridà il fuoco: parte della massima, al secondo.
const WARMTH_HEAL: float = 0.03
const WARMTH_SAFE: float = 7.0
const DIG_TIME: float = 0.65
const DIG_REST: float = 0.9
const DIG_NEAR: float = 3.2
const ASK_AFTER: float = 0.5
## Dopo quanto, in secondi veri, torna il forziere di una casa e sparisce quello che l'eroe ha buttato.
const HOUSE_CHEST_BACK: float = 600.0
const LEFT_LASTS: float = 600.0
const TOWN: String = "town"
const INCUBO: int = 3


## Quello che resta da una visita all'altra. Le grate aperte valgono solo per la sessione: non si salvano, come nell'originale.
class Memory extends RefCounted:
	var gates: Dictionary[String, bool] = {}
	## Le buche già scavate oggi.
	var dug: Array[String] = []
	## Quando è stato aperto il forziere di ogni casa, in secondi veri.
	var house_chests: Dictionary[String, float] = {}
	## Quello che l'eroe ha buttato o dissotterrato e non ha raccolto: zona → elenco di { number, item, x, y, time }.
	var left: Dictionary[String, Array] = {}
	var _last_number: int = 0

	func leave(zone_key: String, item: GearItem, at: Vector2, time: float) -> int:
		_last_number += 1
		var here: Array = left.get_or_add(zone_key, [])
		here.append({"number": _last_number, "item": item, "x": at.x, "y": at.y, "time": time})
		return _last_number

	func take(zone_key: String, number: int) -> void:
		if left.has(zone_key):
			left[zone_key] = left[zone_key].filter(func(entry: Dictionary) -> bool: return entry["number"] != number)

	func forget_old(now: float) -> void:
		for zone_key: String in left.keys():
			left[zone_key] = left[zone_key].filter(func(entry: Dictionary) -> bool: return now - (entry["time"] as float) < LEFT_LASTS)
			if left[zone_key].is_empty():
				left.erase(zone_key)

	func to_data() -> Dictionary:
		var things: Dictionary = {}
		for zone_key: String in left:
			things[zone_key] = left[zone_key].map(func(entry: Dictionary) -> Dictionary:
				return {"item": GearRecord.to_data(entry["item"] as GearItem), "x": entry["x"], "y": entry["y"], "time": entry["time"]})
		return {"dug": dug.duplicate(), "house_chests": house_chests.duplicate(), "left": things}

	static func from_data(data: Dictionary) -> Memory:
		var memory := Memory.new()
		memory.dug.assign(Record.names(data, "dug"))
		var opened: Dictionary = Record.table(data, "house_chests")
		for chest_id: String in opened:
			memory.house_chests[chest_id] = Record.number(opened, chest_id)
		var things: Dictionary = Record.table(data, "left")
		for zone_key: String in things:
			for entry: Variant in Record.list(things, zone_key):
				var item: GearItem = GearRecord.from_data((entry as Dictionary).get("item")) if entry is Dictionary else null
				if item != null:
					memory.leave(zone_key, item, Vector2(Record.number(entry, "x"), Record.number(entry, "y")), Record.number(entry, "time"))
		return memory


## Tutto quello che serve sapere per entrare.
class Visit extends RefCounted:
	## La zona da cui si arriva: si compare accanto al suo passaggio. Vuoto: al punto di partenza.
	var from: String = ""
	## Dove comparire, se chi chiama lo sa già; altrimenti lo decide [member from].
	var at := Vector2.INF
	## La tappa della storia: 0 prima del Giuramento, 1 dopo.
	var stage: int = 1
	## Quante volte questo dungeon è già stato finito.
	var run: int = 0
	var curses: Array[StringName] = []
	## I frammenti e le pagine che l'eroe ha già.
	var shards: Array = []
	var pages: Array = []
	var memory := Memory.new()
	var dice := SeededRandom.new(1)
	## Il giorno vero, per la terra smossa.
	var today: String = Time.get_date_string_from_system(true)
	## L'ora vera in secondi, per i forzieri delle case e le cose buttate.
	var clock: Callable = Time.get_unix_time_from_system


var zone_id: String
## La zona aperta, o niente se è un dungeon.
var zone: ZoneData
## Il piano, o niente se è una zona aperta.
var plan: DungeonFloor
var battle: Battle
var hero: HeroFighter
var sheet: HeroSheet
var setting: FoeSetting
## Il livello di oro e oggetti: quello dei nemici, o quello dell'eroe meno uno dove non ce ne sono.
var level: int = 1
var journey_run: int = 0
var things: Array[ZoneThing] = []
var campfires: PackedVector2Array = []
var curses: Array[StringName] = []
var loot: LootTable
var memory: Memory
## Quello che è stato raccolto in questa visita: elemento → quante essenze, raccolto → quanti.
var essences: Dictionary[StringName, int] = {}
var gathered: Dictionary[StringName, int] = {}

## Lo aggiorna chi tiene l'orologio.
var is_night: bool = false
## Chi tiene la storia dice se in una zona si può entrare: [code]func(zone_id: String) -> bool[/code]. Senza, è tutto aperto.
var can_enter := Callable()
## L'eroe è caduto: la visita è finita, manca solo [method wake].
var is_over: bool = false
## Il dungeon è finito in questa visita.
var is_cleared: bool = false
## Il boss che aspetta una scelta, o niente.
var yielded: Foe

var _visit: Visit
var _population: ZonePopulation
var _cursed_bonus: float = 0.0
var _untold: Array[OutingEvent] = []
var _is_flushing: bool = false
var _levers_told: bool = false
var _ask_at: float = -1.0
var _warm: float = 0.0
var _is_by_fire: bool = false
var _knows_digging: bool = false
var _dig_rest: float = -1.0
var _has_woken: bool = false


func _init(where: String, hero_sheet: HeroSheet, visit: Visit) -> void:
	zone_id = where
	sheet = hero_sheet
	memory = visit.memory
	journey_run = visit.run
	loot = LootTable.new(visit.dice)
	_visit = visit
	setting = FoeSetting.new(where, sheet.level, visit.stage, sheet.difficulty, visit.run)
	memory.forget_old(_time())
	var ground: TileGrid
	var arrival: Vector2i
	if setting.is_dungeon:
		curses = visit.curses.duplicate()
		setting.curses = curses
		_cursed_bonus = Curse.bonus_of(curses)
		var data: DungeonData = DungeonData.from_tables(dungeon())
		plan = DungeonGenerator.new(data).generate(setting.floor_number, visit.run, "", Curse.CROWD if Curse.HORDE in curses else 1.0)
		ground = plan.grid
		arrival = _arrival_in_dungeon()
		_population = ZonePopulation.of_floor(plan, data, setting, arrival, visit.pages)
		level = setting.level
	else:
		zone = ZoneData.from_file(where)
		ground = zone.grid
		arrival = _arrival_in_zone() if visit.at == Vector2.INF else Vector2i(visit.at)
		_population = ZonePopulation.of_zone(zone, setting, visit.dice, arrival)
		level = setting.level if _has_foes() else maxi(1, sheet.level - 1)
	things = _population.things
	campfires = _population.campfires
	battle = Battle.new(ground, sheet, visit.at if visit.at != Vector2.INF else ZoneThing.middle(arrival), visit.dice)
	battle.is_dungeon = setting.is_dungeon
	battle.setting = setting
	hero = battle.hero
	hero.is_parched = Curse.THIRST in curses
	for foe: Foe in _population.foes:
		battle.add_foe(foe)
	_restore(arrival)
	battle.happened.connect(_on_battle)


## Il dungeon di questa zona («tana»), o niente.
func dungeon() -> String:
	return zone_id.get_slice(FoeSetting.DUNGEON_MARK, 0) if setting.is_dungeon else ""


func is_outdoors() -> bool:
	return zone != null and not zone.definition.has("int")


## Una zona aperta con nemici suoi ha un livello suo.
func _has_foes() -> bool:
	return (zone.definition.get("lv0", 0) as float) > 0.0


func now() -> float:
	return battle.now()


## Il livello a cui conviene arrivare prima di entrare: quello di partenza più tre.
func recommended_level() -> int:
	return plan.level + 3 if plan != null else 0


## Le cose della visita che si chiamano così.
func of_kind(kind: StringName) -> Array[ZoneThing]:
	return things.filter(func(thing: ZoneThing) -> bool: return thing.kind == kind)


# --- entrare

func _time() -> float:
	return _visit.clock.call()


## La chiave di questo posto fra una visita e l'altra: un dungeon rigenerato è un altro posto.
func _key() -> String:
	return "%s#%d" % [zone_id, journey_run] if setting.is_dungeon else zone_id


func _arrival_in_zone() -> Vector2i:
	var doors: Array[ZoneThing] = []
	var own: ZoneThing = null
	for entity: ZoneData.Entity in zone.entities:
		if entity.kind == "po":
			var door := ZoneThing.new(ZoneThing.PORTAL, entity.at)
			doors.append(door)
			if own == null and _visit.from != "" and entity.data["to"] == _visit.from:
				own = door
		elif entity.kind == "npc":
			doors.append(ZoneThing.new(ZoneThing.NPC, entity.at))
	if own == null and FoeSetting.DUNGEON_MARK in _visit.from:
		# Dal portale del boss: nessun passaggio porta all'ultimo piano, si esce accanto all'ingresso.
		return Vector2i(ZoneLinks.of_zone(zone).arrival(_visit.from))
	return ZonePopulation.beside(zone.grid, own.cell(), doors) if own != null else zone.spawn


func _arrival_in_dungeon() -> Vector2i:
	if _visit.from != "" and _visit.from == plan.way_down_to:
		return ZonePopulation.beside(plan.grid, plan.way_down, [ZoneThing.new(ZoneThing.PORTAL, ZoneThing.middle(plan.way_up)),
			ZoneThing.new(ZoneThing.PORTAL, ZoneThing.middle(plan.way_down))])
	return plan.arrival


## Rimette a posto quello che si ricorda: grate aperte, forzieri delle case, cose lasciate, terra smossa di oggi.
func _restore(arrival: Vector2i) -> void:
	if memory.gates.has(_key()):
		_open_gate()
	for chest: ZoneThing in of_kind(ZoneThing.CHEST):
		if chest.id != "" and _time() - (memory.house_chests.get(chest.id, -HOUSE_CHEST_BACK) as float) < HOUSE_CHEST_BACK:
			things.erase(chest)
	if is_outdoors():
		_mark_digs(arrival)
	for entry: Dictionary in memory.left.get(_key(), []):
		var drop: ZoneThing = _put_drop(entry["item"], Vector2(entry["x"] as float, entry["y"] as float))
		drop.kept_as = entry["number"]


func _mark_digs(arrival: Vector2i) -> void:
	for old: String in memory.dug.duplicate():
		if not old.begins_with(_visit.today):
			memory.dug.erase(old)
	var busy: PackedVector2Array = []
	var portals: PackedVector2Array = []
	for thing: ZoneThing in things:
		busy.append(thing.at)
		if thing.kind == ZoneThing.PORTAL:
			portals.append(thing.at)
	things.append_array(ZonePopulation.dig_spots(battle.grid, "scavo|%s||%s" % [_visit.today, zone_id], arrival, busy, portals,
		"%s|%s" % [_visit.today, zone_id], memory.dug))


# --- a ogni passo

func step() -> void:
	battle.step()
	if not is_over:
		_watch_things()
		_watch_levers()
		_warm_up()
		_ask_fate()
	flush()


## Racconta quello che è successo finora. Chi ascolta può già rispondere con [method interact].
func flush() -> void:
	if _is_flushing:
		return
	_is_flushing = true
	while not _untold.is_empty():
		happened.emit(_untold.pop_front())
	_is_flushing = false


func _tell(kind: StringName, at: Vector2, values: Array = []) -> OutingEvent:
	var event := OutingEvent.new(kind, at)
	event.text = OutingEvent.WORDS.get(kind, "")
	event.values = values
	_untold.append(event)
	return event


func _watch_things() -> void:
	for thing: ZoneThing in things.duplicate():
		match thing.kind:
			ZoneThing.HERB:
				if thing.is_open and now() > thing.until:
					thing.is_open = false
					_tell(&"herb_back", thing.at).thing = thing
			ZoneThing.DIG:
				if thing.is_open and now() >= thing.until - 1e-9:
					_unearth(thing)
				elif not _knows_digging and thing.at.distance_to(hero.at) < DIG_NEAR:
					_knows_digging = true
					_tell(&"dig_near", thing.at).thing = thing


# --- interagire

## La cosa più vicina con cui si può fare qualcosa, o niente. Vale solo la distanza, come nell'originale, tranne che per il
## frammento, che passa davanti a tutto: accanto a un oggetto che non si può raccogliere, a zaino pieno, non lo si avrebbe più.
func nearest_thing() -> ZoneThing:
	var best: ZoneThing = null
	var nearest: float = REACH
	for thing: ZoneThing in things:
		var away: float = thing.at.distance_to(hero.at)
		if away < REACH and thing.kind == ZoneThing.SHARD:
			return thing
		if away < nearest and thing.is_usable():
			nearest = away
			best = thing
	return best


## Usa la cosa più vicina, o quella che si vuole purché sia a portata. Restituisce quella usata, o niente.
func interact(chosen: ZoneThing = null) -> ZoneThing:
	var thing: ZoneThing = chosen if chosen != null else nearest_thing()
	if thing == null or is_over or not thing in things or not thing.is_usable() or thing.at.distance_to(hero.at) >= REACH:
		return null
	match thing.kind:
		ZoneThing.PORTAL:
			_try_way(thing)
		ZoneThing.CHEST:
			_open_chest(thing)
		ZoneThing.DROP:
			_pick_up(thing)
		ZoneThing.LEVER:
			_pull(thing)
		ZoneThing.LORE:
			_read(thing)
		ZoneThing.SHARD:
			_take_shard(thing)
		ZoneThing.HERB:
			_gather(thing)
		ZoneThing.DIG:
			_dig(thing)
		ZoneThing.FATE:
			_tell_question()
		_:
			var event: OutingEvent = _tell(&"talk" if thing.kind == ZoneThing.NPC else &"used", thing.at)
			event.thing = thing
			event.what = thing.id
	flush()
	return thing


func _try_way(way: ZoneThing) -> void:
	if way.is_sealed:
		_tell(&"sealed", way.at).thing = way
	elif can_enter.is_valid() and not (can_enter.call(way.to) as bool):
		var refused: OutingEvent = _tell(&"closed", way.at)
		refused.thing = way
		refused.to = way.to
	elif way.is_exit:
		# amount: quante cose restano a terra; what: c'è ancora il frammento, che uscendo si perderebbe.
		var asked: OutingEvent = _tell(&"ask_leave", way.at)
		asked.thing = way
		asked.to = way.to
		asked.amount = of_kind(ZoneThing.DROP).size() + _rich_chests_left()
		asked.what = "shard" if not of_kind(ZoneThing.SHARD).is_empty() else ""
	else:
		leave_by(way)


func _rich_chests_left() -> int:
	return of_kind(ZoneThing.CHEST).filter(func(chest: ZoneThing) -> bool: return chest.is_rich and not chest.is_open).size()


## Passa davvero: dopo una domanda dell'uscita, o subito per gli altri passaggi.
func leave_by(way: ZoneThing) -> void:
	if is_over:
		return
	var event: OutingEvent = _tell(&"portal", way.at)
	event.thing = way
	event.to = way.to
	flush()


func _open_chest(chest: ZoneThing) -> void:
	chest.is_open = true
	if chest.id != "":
		memory.house_chests[chest.id] = _time()
	var gold: int = loot.chest_gold(level, chest.is_rich)
	gold += roundi(gold * _cursed_bonus)
	var opened: OutingEvent = _tell(&"chest", chest.at, [gold])
	opened.thing = chest
	opened.amount = gold
	sheet.gold += gold
	var found: Array[GearItem] = loot.chest(level, chest.is_rich)
	for i: int in found.size():
		_drop(found[i], chest.at + Vector2(i * 0.5 - 0.4, 0.5))


func _pick_up(drop: ZoneThing) -> void:
	var bag: Backpack = sheet.backpack
	if bag.is_full():
		var refused: OutingEvent = _tell(&"backpack_full", drop.at, [bag.items.size(), bag.capacity, drop.item])
		refused.thing = drop
		refused.item = drop.item
		return
	things.erase(drop)
	if drop.kept_as >= 0:
		memory.take(_key(), drop.kept_as)
	bag.items.append(drop.item)
	bag.emit_changed()
	var event: OutingEvent = _tell(&"picked_up", drop.at, [drop.item])
	event.thing = drop
	event.item = drop.item


## Butta a terra un pezzo dello zaino: resta lì dieci minuti veri, anche uscendo dalla zona. Falso se è bloccato o non c'è.
func throw_away(item: GearItem) -> bool:
	if item.locked or item.arena or not item in sheet.backpack.items:
		return false
	sheet.backpack.items.erase(item)
	sheet.backpack.emit_changed()
	_leave_for_later(item, _spot_near_hero())
	flush()
	return true


func _spot_near_hero() -> Vector2:
	for attempt: int in 10:
		var at: Vector2 = hero.at + Vector2.from_angle(loot.dice.next() * TAU) * (0.45 + loot.dice.next() * 0.35)
		if battle.grid.is_free(at):
			return at
	return hero.at


## Fa cadere un oggetto. In un muro nessuno lo prenderebbe: passa nella casella libera accanto.
func _drop(item: GearItem, at: Vector2) -> ZoneThing:
	if not battle.grid.is_free(at):
		var cell: Vector2i = ZonePopulation.beside(battle.grid, Vector2i(at), things)
		if battle.grid.is_free(ZoneThing.middle(cell)):
			at = ZoneThing.middle(cell)
	var drop: ZoneThing = _put_drop(item, at)
	var event: OutingEvent = _tell(&"dropped", at)
	event.thing = drop
	event.item = item
	return drop


func _put_drop(item: GearItem, at: Vector2) -> ZoneThing:
	var drop := ZoneThing.new(ZoneThing.DROP, at, item.name)
	drop.item = item
	things.append(drop)
	return drop


func _leave_for_later(item: GearItem, at: Vector2) -> void:
	var drop: ZoneThing = _drop(item, at)
	drop.kept_as = memory.leave(_key(), item, drop.at, _time())


func _read(page: ZoneThing) -> void:
	things.erase(page)
	var words: Array = GameTables.table("storia", "LORE")[page.id]
	var event: OutingEvent = _tell(&"lore", page.at, [words[0]])
	event.thing = page
	event.what = page.id
	event.body = words[1]


func _take_shard(shard: ZoneThing) -> void:
	things.erase(shard)
	var event: OutingEvent = _tell(&"shard", shard.at)
	event.thing = shard
	event.what = shard.id
	event.body = GameTables.table("storia", "SHT")[shard.id]


func _gather(herb: ZoneThing) -> void:
	herb.is_open = true
	herb.until = now() + HERB_BACK
	gathered[StringName(herb.id)] = (gathered.get(StringName(herb.id), 0) as int) + 1
	var event: OutingEvent = _tell(&"gathered", herb.at)
	event.thing = herb
	event.what = herb.id
	event.amount = 1


# --- terra smossa

func _dig(spot: ZoneThing) -> void:
	if now() < _dig_rest:
		return
	_dig_rest = now() + DIG_REST
	spot.is_open = true
	spot.until = now() + DIG_TIME
	_tell(&"digging", spot.at).thing = spot


func _unearth(spot: ZoneThing) -> void:
	things.erase(spot)
	memory.dug.append(spot.id)
	var found: LootTable.Find = loot.dig(spot.roll, setting.level if _has_foes() else sheet.level)
	var event: OutingEvent
	if found.item != null:
		event = _tell(&"dug_treasure" if spot.roll < 0.15 else &"dug_item", spot.at, [found.item])
		event.item = found.item
		_leave_for_later(found.item, spot.at)
	elif found.potions > 0:
		sheet.potions += found.potions
		event = _tell(&"dug_potion" if found.potions == 1 else &"dug_potions", spot.at)
		event.amount = found.potions
	else:
		sheet.gold += found.gold
		event = _tell(&"dug_gold", spot.at, [found.gold])
		event.amount = found.gold
	event.thing = spot


# --- leve e grata

func _gate() -> ZoneThing:
	for thing: ZoneThing in things:
		if thing.is_sealed:
			return thing
	return null


func _pull(lever: ZoneThing) -> void:
	if lever.is_open:
		_tell(&"lever_done", lever.at).thing = lever
		return
	if lever.until > now():
		_tell(&"lever_down", lever.at, [ceili(lever.until - now())]).thing = lever
		return
	var is_other_down: bool = of_kind(ZoneThing.LEVER).any(func(other: ZoneThing) -> bool: return other != lever and other.until > now())
	lever.until = now() + LEVER_DOWN
	var pulled: OutingEvent = _tell(&"lever", lever.at, [int(LEVER_DOWN)])
	pulled.thing = lever
	pulled.what = lever.id
	if is_other_down:
		pulled.text = OutingEvent.WORDS[&"lever_both"]
	_call_guardians(lever)


## Escono dall'ombra intorno alla leva, già in allarme.
func _call_guardians(lever: ZoneThing) -> void:
	var count: int = 0
	for i: int in GUARDIANS:
		if battle.foes.size() >= TOO_MANY:
			break
		var around := Vector2i(lever.at + Vector2.from_angle(i * 2.1 + loot.dice.next()) * 3.0)
		around = around.clampi(1, battle.grid.size - 2)
		var cell: Vector2i = ZonePopulation.beside(battle.grid, around, things)
		if not battle.grid.is_free(ZoneThing.middle(cell)):
			continue
		battle.add_foe(_population.late_comer(i, cell))
		count += 1
	if count > 0:
		_tell(&"guardians", lever.at).amount = count


func _watch_levers() -> void:
	var gate: ZoneThing = _gate()
	if gate == null:
		return
	if not _levers_told and now() >= GATE_HINT:
		_levers_told = true
		_tell(&"gate_hint", gate.at).thing = gate
	var down: int = 0
	for lever: ZoneThing in of_kind(ZoneThing.LEVER):
		if lever.until > now():
			down += 1
		elif lever.until >= 0.0:
			lever.until = -1.0
			_tell(&"lever_back", lever.at).thing = lever
	if down >= 2:
		_open_gate()
		memory.gates[_key()] = true
		_tell(&"gate_open", gate.at).thing = gate


func _open_gate() -> void:
	for thing: ZoneThing in things:
		if thing.kind == ZoneThing.LEVER:
			thing.is_open = true
		thing.is_sealed = false


# --- falò

## Vicino al fuoco la vita torna, se nessuno sta dando la caccia all'eroe lì intorno.
func _warm_up() -> void:
	var is_near: bool = false
	for fire: Vector2 in campfires:
		if fire.distance_to(hero.at) < WARMTH:
			is_near = true
			break
	if not is_near:
		_is_by_fire = false
		_warm = 0.0
		return
	for foe: Foe in battle.foes:
		if foe.is_alert and not foe.has_surrendered and foe.at.distance_to(hero.at) < WARMTH_SAFE:
			return
	if not _is_by_fire:
		_is_by_fire = true
		_tell(&"resting", hero.at)
	if sheet.life >= sheet.life_max():
		_warm = 0.0
		return
	# La vita è un numero intero: il resto si tiene da parte.
	_warm += sheet.life_max() * WARMTH_HEAL * Battle.STEP
	var whole: int = floori(_warm + 1e-6)
	if whole > 0:
		_warm = maxf(0.0, _warm - whole)
		sheet.life = mini(sheet.life_max(), sheet.life + whole)
		_tell(&"warmed", hero.at).amount = whole


# --- premi

func _on_battle(event: BattleEvent) -> void:
	match event.kind:
		&"foe_died":
			_reward(event.foe)
		&"surrender":
			yielded = event.foe
			_ask_at = now() + ASK_AFTER
			var told: OutingEvent = _tell(&"yielded", event.foe.at)
			told.foe = event.foe
			told.what = event.foe.kind
		&"parched":
			_tell(&"parched", event.at)
		&"hero_died":
			_fall()


func _reward(foe: Foe) -> void:
	var got: LootTable.Spoils = loot.spoils(foe, level, sheet.difficulty, journey_run, is_night and is_outdoors(), _cursed_bonus)
	var slain: OutingEvent = _tell(&"foe_slain", foe.at)
	slain.foe = foe
	slain.what = foe.kind
	if foe.is_boss:
		var boss: OutingEvent = _tell(&"boss_slain", foe.at, [foe.title])
		boss.foe = foe
		boss.what = foe.kind
	_tell(&"xp", foe.at).amount = got.xp
	if sheet.gain_xp(got.xp) > 0:
		_tell(&"level_up", hero.at, [sheet.level]).amount = sheet.level
	sheet.gold += got.gold
	_tell(&"gold", foe.at).amount = got.gold
	if got.potions > 0:
		sheet.potions += got.potions
		_tell(&"potion", foe.at).amount = got.potions
	if got.essences > 0:
		essences[got.element] = (essences.get(got.element, 0) as int) + got.essences
		var essence: OutingEvent = _tell(&"essence", foe.at)
		essence.what = got.element
		essence.amount = got.essences
	for i: int in got.gear.size():
		_drop(got.gear[i], foe.at + Vector2(0.7, 0.2) * i)
	if foe.is_boss and plan != null and plan.is_last and not is_cleared:
		_clear_dungeon(foe)


# --- la resa

func _ask_fate() -> void:
	if yielded == null or _ask_at < 0.0 or now() < _ask_at - 1e-9:
		return
	_ask_at = -1.0
	var thing := ZoneThing.new(ZoneThing.FATE, yielded.at, yielded.title)
	thing.id = yielded.kind
	things.append(thing)
	_tell_question()


## La domanda: chi l'ha chiusa senza rispondere la riapre parlando col boss.
func _tell_question() -> void:
	if yielded == null:
		return
	var event: OutingEvent = _tell(&"ask_fate", yielded.at)
	event.foe = yielded
	event.what = yielded.kind


func spare() -> void:
	_decide(&"spared", 1)


func finish() -> void:
	_decide(&"finished", -1)


## Il bottino è lo stesso. [code]what[/code] è il dungeon, [code]amount[/code] quanto conta per la via dell'eroe.
func _decide(choice: StringName, karma: int) -> void:
	if yielded == null or _ask_at >= 0.0 or is_over:
		return
	var foe: Foe = yielded
	yielded = null
	for thing: ZoneThing in of_kind(ZoneThing.FATE):
		things.erase(thing)
	var event: OutingEvent = _tell(choice, foe.at, [foe.title])
	event.foe = foe
	event.what = dungeon()
	event.amount = karma
	battle.settle(foe)
	battle.flush()
	flush()


## Baule ricco, frammento se manca, uscita lontana dal bottino. Dalla prossima volta il dungeon è un altro, più forte.
func _clear_dungeon(boss: Foe) -> void:
	is_cleared = true
	var cell := Vector2i(boss.at)
	if _cursed_bonus >= LootTable.CURSED_WELL:
		_drop(loot.gear(level + 2, LootTable.EPIC), boss.at + Vector2(-0.6, 0.4))
	var chest := ZoneThing.new(ZoneThing.CHEST, ZoneThing.middle(ZonePopulation.beside(battle.grid, cell, things)), "Forziere")
	chest.is_rich = true
	things.append(chest)
	_tell(&"appeared", chest.at).thing = chest
	if not dungeon() in _visit.shards:
		var place: Vector2i = ZonePopulation.beside(battle.grid, cell + Vector2i.ONE, things)
		var shard := ZoneThing.new(ZoneThing.SHARD, ZoneThing.middle(place), "Frammento della Corona")
		shard.id = dungeon()
		things.append(shard)
		_tell(&"appeared", shard.at).thing = shard
	var way_out: String = DungeonData.from_tables(dungeon()).entrance
	var exit := ZoneThing.new(ZoneThing.PORTAL, ZoneThing.middle(_exit_cell(cell)), "Uscita: {0}")
	exit.title_values = [ZonePopulation.zone_title(way_out)]
	exit.to = way_out
	exit.look = "exit"
	exit.is_exit = true
	things.append(exit)
	_tell(&"exit_open", exit.at).thing = exit
	var cleared: OutingEvent = _tell(&"cleared", boss.at, [journey_run + 2, ""])
	cleared.what = dungeon()
	cleared.amount = journey_run + 1


## Dove si apre l'uscita: ad almeno tre caselle da boss ed eroe e non sul bottino, così un tasto premuto per sbaglio non porta via.
func _exit_cell(boss: Vector2i) -> Vector2i:
	var grid: TileGrid = battle.grid
	var steps: PackedInt32Array = grid.distances(Vector2i(hero.at))
	var best := Vector2i(-1, -1)
	var best_score: float = -INF
	for y: int in range(maxi(1, boss.y - 8), mini(grid.size - 1, boss.y + 9)):
		for x: int in range(maxi(1, boss.x - 8), mini(grid.size - 1, boss.x + 9)):
			var cell := Vector2i(x, y)
			var at: Vector2 = ZoneThing.middle(cell)
			var from_boss: float = Vector2(cell).distance_to(Vector2(boss))
			var from_hero: float = at.distance_to(hero.at)
			if steps[grid.index(cell)] < 0 or from_boss < 3.0 or from_hero < 3.0:
				continue
			if things.any(func(thing: ZoneThing) -> bool: return absf(thing.at.x - at.x) < REACH and absf(thing.at.y - at.y) < REACH):
				continue
			var open_sides: int = 0
			for side: Vector2i in TileGrid.STEPS:
				if TileGrid.is_walkable(grid.at(x + side.x, y + side.y)):
					open_sides += 1
			var score: float = -absf(from_boss - 4.0) * 2.0 + minf(from_hero, 6.0) * 0.6 + open_sides
			if score > best_score:
				best_score = score
				best = cell
	return best if best.x >= 0 else ZonePopulation.beside(grid, boss, things)


# --- la caduta

func _fall() -> void:
	if is_over:
		return
	is_over = true
	var event: OutingEvent = _tell(&"hero_fell", hero.at)
	# Quanto oro costerà; con Incubo la partita finisce, e lo decide chi la tiene.
	event.amount = sheet.gold - floori(sheet.gold * HeroSheet.GOLD_KEPT[sheet.difficulty])
	event.what = "final" if sheet.difficulty == INCUBO else ""
	event.to = TOWN


## Il risveglio, quando la scena della caduta è finita: vita piena, meno oro, e un passaggio per la città. Una volta sola.
func wake() -> void:
	if not is_over or _has_woken:
		return
	_has_woken = true
	sheet.fall()
	var event: OutingEvent = _tell(&"portal", hero.at)
	event.to = TOWN
	flush()
