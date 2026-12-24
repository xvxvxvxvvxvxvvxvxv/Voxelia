class_name ZonePopulation
extends RefCounted
## Chi e che cosa c'è in una zona quando l'eroe ci entra: nemici, Campioni, chimere, forzieri, passaggi, erbe, leve.
## Regole in docs/regole/nemici.md, §1.5, §1.6 e §5.

## Quanto lontano dall'arrivo nascono i nemici, in passi: all'aperto dall'ingresso della zona, ovunque da dove compare l'eroe.
const FAR_FROM_GATE: int = 11
const FAR_FROM_HERO: int = 6
const FAR_FROM_BOSS: float = 5.0
const ROOM_FOR_THING: float = 1.5
## Una chimera su quante, in percentuale.
const CHIMERAS: int = 7
const DIGS: int = 3
## Le cose ferme che si usano, per nome nei dati. Quelle di LATER aprono con le tappe 5 e 6.
const SPOTS: Dictionary[String, StringName] = {
	"secret": ZoneThing.SECRET, "portac": ZoneThing.SECRET, "letto": ZoneThing.BED, "stash": ZoneThing.STASH, "alg": ZoneThing.NOTICE,
	"board": ZoneThing.LATER, "torre43": ZoneThing.LATER, "mest47": ZoneThing.LATER, "ani47s": ZoneThing.LATER, "dil48": ZoneThing.LATER,
	"al48": ZoneThing.LATER, "cls48b": ZoneThing.LATER, "carte47": ZoneThing.LATER,
}
## Le decorazioni dei prati e dei boschi: ciuffi e sentieri, dove si può scavare.
const WILD_GROUND: String = "₪"

## Chi c'è all'ingresso; da lì in poi l'elenco vero è quello di [Battle].
var foes: Array[Foe] = []
var things: Array[ZoneThing] = []
## I falò accesi, al centro della loro casella.
var campfires: PackedVector2Array = []

var _grid: TileGrid
var _setting: FoeSetting
var _kinds: PackedStringArray = []
var _is_boss_floor: bool = false
## Quanti ne sono nati finora: è il numero di nascita, che decide i Campioni.
var _born: int = 0


func _init(grid: TileGrid, setting: FoeSetting) -> void:
	_grid = grid
	_setting = setting


# --- le zone fisse

## Una zona dai suoi dati. [param hero_cell] è dove compare l'eroe. Nemici e quattro forzieri si rimescolano a ogni ingresso.
static func of_zone(zone: ZoneData, setting: FoeSetting, dice: SeededRandom, hero_cell: Vector2i) -> ZonePopulation:
	var made := ZonePopulation.new(zone.grid, setting)
	made._kinds = zone.definition.get("en", [])
	var loose_chests: int = 0
	for entity: ZoneData.Entity in zone.entities:
		match entity.kind:
			"po":
				made.things.append(_portal_of(entity))
			"res":
				var herb := ZoneThing.new(ZoneThing.HERB, entity.at, entity.title)
				herb.id = entity.data["r"]
				made.things.append(herb)
			"ch":
				if not entity.data.has("rich") and not entity.data.has("hc"):
					loose_chests += 1
					continue
				var chest: ZoneThing = made._add_chest(entity.at, (entity.data.get("rich", 0) as float) > 0.0)
				chest.id = entity.data.get("hc", "")
			ZoneData.ENEMY:
				if entity.data.has("boss"):
					made.foes.append(made._born_at(entity.data["t"] as String, entity.at))
		if SPOTS.has(entity.kind):
			made.things.append(_spot_of(entity))
	made._scatter(zone, dice, hero_cell, loose_chests)
	made._crown()
	return made


static func _spot_of(entity: ZoneData.Entity) -> ZoneThing:
	var spot := ZoneThing.new(SPOTS[entity.kind], entity.at, entity.title)
	spot.look = entity.data.get("look", entity.kind)
	spot.id = entity.data.get("sid", entity.data.get("t", ""))
	if spot.kind == ZoneThing.SECRET:
		spot.title = GameTables.table("segreti", "SECD")[spot.id][4]
	return spot


static func _portal_of(entity: ZoneData.Entity) -> ZoneThing:
	var portal := ZoneThing.new(ZoneThing.PORTAL, entity.at, entity.title)
	portal.to = entity.data["to"]
	portal.look = entity.data.get("st", "")
	return portal


## Sparge nemici e forzieri dove c'è posto, lontano dall'ingresso, dall'eroe e dal boss. Nell'originale un nemico poteva nascere
## sopra un forziere fisso, o addosso a chi usciva dalla Tana.
func _scatter(zone: ZoneData, dice: SeededRandom, hero_cell: Vector2i, chests: int) -> void:
	var count: int = roundi(zone.definition.get("c", 0) as float)
	if count == 0 or _kinds.is_empty():
		return
	var from_gate: PackedInt32Array = _grid.distances(zone.spawn)
	var from_hero: PackedInt32Array = _grid.distances(hero_cell)
	var boss_at: Vector2 = foes[0].at if not foes.is_empty() else Vector2.INF
	var busy: PackedVector2Array = []
	for thing: ZoneThing in things:
		busy.append(thing.at)
	var free: Array[Vector2i] = []
	for y: int in range(2, _grid.size - 2):
		for x: int in range(2, _grid.size - 2):
			var cell := Vector2i(x, y)
			var at: Vector2 = ZoneThing.middle(cell)
			if from_gate[_grid.index(cell)] > FAR_FROM_GATE and from_hero[_grid.index(cell)] > FAR_FROM_HERO \
					and at.distance_to(boss_at) > FAR_FROM_BOSS and not _is_crowded(at, busy, ROOM_FOR_THING):
				free.append(cell)
	for i: int in range(free.size() - 1, 0, -1):
		var other: int = dice.between(0, i)
		var cell: Vector2i = free[i]
		free[i] = free[other]
		free[other] = cell
	for i: int in mini(count, free.size()):
		var cell: Vector2i = free.pop_back()
		foes.append(_born_at(_kinds[dice.index(_kinds.size())], ZoneThing.middle(cell)))
	for i: int in mini(chests, free.size()):
		var cell: Vector2i = free.pop_back()
		_add_chest(ZoneThing.middle(cell), false)


static func _is_crowded(at: Vector2, busy: PackedVector2Array, room: float) -> bool:
	for other: Vector2 in busy:
		if absf(other.x - at.x) < room and absf(other.y - at.y) < room:
			return true
	return false


# --- i dungeon

## Un piano generato. [param pages] sono le pagine di diario già lette, che non ci sono più.
static func of_floor(plan: DungeonFloor, data: DungeonData, setting: FoeSetting, hero_cell: Vector2i, pages: Array = []) -> ZonePopulation:
	var made := ZonePopulation.new(plan.grid, setting)
	made._kinds = data.enemies
	made._is_boss_floor = plan.is_last
	made._add_ways(plan)
	for cell: Vector2i in plan.chests:
		made._add_chest(ZoneThing.middle(cell), false)
	if plan.lore != null and not plan.lore.id in pages:
		var page := ZoneThing.new(ZoneThing.LORE, ZoneThing.middle(plan.lore.cell), "Pagina di diario")
		page.id = plan.lore.id
		made.things.append(page)
	for i: int in plan.levers.size():
		var lever := ZoneThing.new(ZoneThing.LEVER, ZoneThing.middle(plan.levers[i]), "Leva antica")
		lever.id = "L%d" % (i + 1)
		made.things.append(lever)
	for i: int in plan.grid.decor.size():
		if plan.grid.decor[i] == DungeonGenerator.CAMPFIRE:
			made.campfires.append(ZoneThing.middle(Vector2i(i % plan.grid.size, i / plan.grid.size)))
	if plan.boss != null:
		made.foes.append(made._born_at(plan.boss.id, ZoneThing.middle(plan.boss.cell)))
	var natives: Array[Foe] = []
	for enemy: DungeonFloor.Placement in plan.enemies:
		var foe: Foe = made._born_at(enemy.id, ZoneThing.middle(enemy.cell))
		made.foes.append(foe)
		natives.append(foe)
	made._crown()
	made._clear_arrival(natives, hero_cell)
	return made


func _add_ways(plan: DungeonFloor) -> void:
	var up := ZoneThing.new(ZoneThing.PORTAL, ZoneThing.middle(plan.way_up))
	up.to = plan.way_up_to
	up.look = "exit" if plan.number == 1 else "up"
	if plan.number == 1:
		up.title = "Uscita: {0}"
		up.title_values = [ZonePopulation.zone_title(plan.way_up_to)]
	else:
		up.title = "Sali al piano {0}"
		up.title_values = [plan.number - 1]
	things.append(up)
	if plan.way_down == DungeonFloor.NOWHERE:
		return
	var down := ZoneThing.new(ZoneThing.PORTAL, ZoneThing.middle(plan.way_down), "outing.way_down")
	down.title_values = [plan.number + 1]
	down.to = plan.way_down_to
	down.look = "down"
	down.is_sealed = not plan.levers.is_empty()
	things.append(down)


## Il nome italiano di una zona o di un dungeon.
static func zone_title(zone_id: String) -> String:
	if FoeSetting.DUNGEON_MARK in zone_id:
		return GameTables.table("dungeon", "DG")[zone_id.get_slice(FoeSetting.DUNGEON_MARK, 0)]["n"]
	return ZoneData.from_file(zone_id).title


## Nell'originale la distanza si misurava dal centro della prima stanza, ma si arriva in un angolo: al secondo piano della Tana uno
## sciamano aspettava a una casella dalla scala. Chi è troppo vicino passa nel posto più vicino da cui non vede chi arriva.
func _clear_arrival(natives: Array[Foe], hero_cell: Vector2i) -> void:
	var steps: PackedInt32Array = _grid.distances(hero_cell)
	var hero: Vector2 = ZoneThing.middle(hero_cell)
	for foe: Foe in natives:
		if steps[_grid.index(Vector2i(foe.at))] > FAR_FROM_HERO:
			continue
		var best := Vector2.INF
		for cell_index: int in steps.size():
			var cell := Vector2i(cell_index % _grid.size, cell_index / _grid.size)
			if steps[cell_index] <= FAR_FROM_HERO or _grid.terrain[cell_index] != TileGrid.Tile.FLOOR or not _grid.decor[cell_index].is_empty():
				continue
			var at: Vector2 = ZoneThing.middle(cell)
			if at.distance_to(hero) <= foe.sight + 1.0 or at.distance_squared_to(foe.at) >= best.distance_squared_to(foe.at):
				continue
			if not _is_taken(at):
				best = at
		if best != Vector2.INF:
			foe.at = best


func _is_taken(at: Vector2) -> bool:
	return foes.any(func(foe: Foe) -> bool: return foe.at.distance_to(at) < 0.9) \
		or things.any(func(thing: ZoneThing) -> bool: return thing.at.distance_to(at) < 0.9)


# --- nascere

func _add_chest(at: Vector2, is_rich: bool) -> ZoneThing:
	var chest := ZoneThing.new(ZoneThing.CHEST, at, "Forziere")
	chest.is_rich = is_rich
	things.append(chest)
	return chest


## Un nemico che nasce qui, con il suo numero: può essere una chimera (solo nei dungeon), mai se è un boss.
func _born_at(kind: String, at: Vector2) -> Foe:
	var foe: Foe = _setting.make(kind)
	foe.at = at
	if _setting.is_dungeon and not foe.is_boss and _kinds.size() > 1:
		var cell := Vector2i(at)
		var mark: int = SeededRandom.hash_text("ch55|%s|%d|%d|%d|%s" % [_setting.zone, _setting.run, cell.x, cell.y, kind])
		if mark % 100 < CHIMERAS:
			var others: Array[String] = []
			for other: String in _kinds:
				if other != kind:
					others.append(other)
			foe.make_chimera(others[(mark >> 8) % others.size()])
	foe.is_champion = not foe.is_boss and _setting.is_champion(kind, _born, _is_boss_floor)
	_born += 1
	return foe


## Chi il numero ha scelto diventa Campione davvero. Nei dungeon ce n'è un massimo per piano, e una chimera non lo è mai.
func _crown() -> void:
	var left: int = _setting.most_champions(_is_boss_floor) if _setting.is_dungeon else foes.size()
	for foe: Foe in foes:
		if not foe.is_champion:
			continue
		foe.is_champion = false
		if left > 0 and foe.blend == "":
			foe.make_champion()
			left -= 1


## Un nemico che arriva dopo (un guardiano): già in allarme, con la stessa sorte di chi è nato qui.
func late_comer(kind_number: int, cell: Vector2i) -> Foe:
	var foe: Foe = _born_at(_kinds[kind_number % _kinds.size()], ZoneThing.middle(cell))
	foe.is_champion = foe.is_champion and foe.blend == ""
	if foe.is_champion:
		foe.make_champion()
	foe.is_alert = true
	return foe


# --- posti

## La prima casella libera ad anelli intorno a un punto, dall'alto a sinistra: è la regola con cui l'originale fa arrivare l'eroe
## accanto a una porta. Salta i passaggi e i personaggi.
static func beside(grid: TileGrid, around: Vector2i, among: Array[ZoneThing]) -> Vector2i:
	for ring: int in range(1, 6):
		for y: int in range(around.y - ring, around.y + ring + 1):
			for x: int in range(around.x - ring, around.x + ring + 1):
				if maxi(absi(x - around.x), absi(y - around.y)) != ring or x < 1 or y < 1 or x >= grid.size - 1 or y >= grid.size - 1:
					continue
				var cell := Vector2i(x, y)
				if TileGrid.is_walkable(grid.at(x, y)) and not among.any(func(thing: ZoneThing) -> bool:
						return thing.kind in [ZoneThing.PORTAL, ZoneThing.NPC] and thing.cell() == cell):
					return cell
	return around


## I tre punti di terra smossa di oggi. [param seed_text] contiene il giorno: con lo stesso giorno sono sempre gli stessi, e [param dug]
## sono quelli già scavati.
static func dig_spots(grid: TileGrid, seed_text: String, hero_cell: Vector2i, busy: PackedVector2Array, portals: PackedVector2Array, prefix: String, dug: Array = []) -> Array[ZoneThing]:
	var random := SeededRandom.from_text(seed_text)
	var steps: PackedInt32Array = grid.distances(hero_cell)
	var spots: Array[ZoneThing] = []
	var taken: PackedVector2Array = busy.duplicate()
	for i: int in DIGS:
		var at: Vector2 = Vector2.INF
		for attempt: int in 300:
			var cell := Vector2i(1 + random.index(grid.size - 2), 1 + random.index(grid.size - 2))
			var place: int = grid.index(cell)
			if grid.terrain[place] != TileGrid.Tile.FLOOR or steps[place] < 0:
				continue
			if not grid.decor[place].is_empty() and not grid.decor[place].begins_with(WILD_GROUND):
				continue
			var middle: Vector2 = ZoneThing.middle(cell)
			if _is_crowded(middle, taken, 1.6) or _is_crowded(Vector2(cell), portals, 4.0):
				continue
			at = middle
			break
		if at == Vector2.INF:
			continue
		var spot := ZoneThing.new(ZoneThing.DIG, at, "Terra smossa")
		spot.id = "%s|%d" % [prefix, i]
		spot.roll = random.next()
		# Anche scavata tiene il posto: le altre non si spostano.
		taken.append(at)
		if not spot.id in dug:
			spots.append(spot)
	return spots
