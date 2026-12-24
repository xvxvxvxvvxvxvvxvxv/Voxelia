class_name Population
extends RefCounted
## Chi c'è in una zona e come ci si muove: chi esce la mattina e rientra la sera, chi passeggia, chi dorme, chi grida dal banco.
## Solo regole: la scena ascolta i segnali e mette le figure dove dice [Resident]. Le regole sono in docs/regole/mondo.md, §5 e §6.
##
## Due persone non sono mai nella stessa casella: chi si muove prenota quella dove mette il piede e lascia l'altra solo quando è arrivato.

signal cried(who: Resident, line: String)
## Russa: «z z Z».
signal snored(who: Resident)
## Compare sulla porta di casa.
signal came(who: Resident)
## Sparisce sulla porta di casa. Se [param is_near] l'eroe la sente chiudersi.
signal left(who: Resident, is_near: bool)

const SPEED: float = 1.6
const LONGEST_STEP: float = 0.25
## Ogni quanto si guarda l'orologio.
const LOOK_AT_CLOCK: float = 0.4
const STROLL_REACH: int = 6
const STROLL_STEPS: int = 14
const GRAZE_STEPS: int = 6
const EARSHOT: float = 10.0
const DOOR_HEARD: float = 8.0
## Entro quante caselle uno alza gli occhi sull'eroe.
const NOTICE: float = 2.6
const TALK_STOP: float = 6.0
const SNORE_EVERY: float = 2.2
## Chi trova la strada occupata aspetta un attimo, poi le gira intorno. L'eroe fermo su una porta, alla lunga, non conta più.
const PATIENCE: float = 0.8
const LONG_PATIENCE: float = 5.0
const HALF := Vector2(0.5, 0.5)
const TOWN: String = "town"
## Da dove parte la ronda, ognuno in un angolo della piazza, e la porta da cui esce.
const PATROL_POSTS: Array[Vector2i] = [Vector2i(33, 31), Vector2i(38, 40), Vector2i(35, 32), Vector2i(30, 36)]
const PATROL_DOOR: String = "in_caserma"
## Al centro della piazza: chi sta lì intorno guarda da quella parte.
const PLAZA := Vector2(36.0, 36.0)
const PLAZA_REACH: float = 12.0
## Le case dove di notte si dorme, e quando.
const BEDROOMS: Array[String] = ["in_house", "in_villa", "in_casa_p"]
const BEDTIME: float = 21.5
const WAKE_UP: float = 6.0
const CLUTTER: Array[String] = ["po", "npc", "en", "dig", "ins50", "a1sign", "secret"]

var zone_id: String
## Tutti quelli che ci abitano, anche chi adesso è in casa.
var everyone: Array[Resident] = []
## Chi si vede adesso.
var present: Array[Resident] = []

var _clock: WorldClock
var _dice: SeededRandom
var _size: int
var _terrain: PackedByteArray
## Chi occupa ogni casella, null dove è libera.
var _taken: Array[Resident] = []
## Le caselle dove non ci si ferma a passeggio: porte, cancelli, i posti degli altri.
var _kept: PackedByteArray = []
## Cerca le strade: muri, arredi e gente ferma si aggirano.
var _finder := AStarGrid2D.new()
var _has_shifts: bool
var _has_beds: bool
var _until_clock: float = 0.0
var _until_snore: float = 0.0
var _hero := Vector2.INF
var _hero_cell := Vector2i(-1, -1)
## Al massimo una strada nuova per passo: così nessun fotogramma ne paga dieci.
var _can_plan: bool = true


func _init(zone: ZoneData, clock: WorldClock, dice: SeededRandom) -> void:
	zone_id = zone.id
	_clock = clock
	_dice = dice
	_size = zone.grid.size
	_terrain = zone.grid.terrain
	_taken.resize(_size * _size)
	_kept.resize(_size * _size)
	_has_shifts = (GameTables.table("zone", "NIGHTZ")["$set"] as Array).has(zone_id)
	_has_beds = BEDROOMS.any(func(start: String) -> bool: return zone_id.begins_with(start))
	for entity: ZoneData.Entity in zone.entities:
		if entity.kind == "npc":
			everyone.append(Resident.from_entity(entity))
	if zone_id == TOWN:
		for i: int in PATROL_POSTS.size():
			var guard: Resident = Resident.patrol(Vector2(PATROL_POSTS[i]) + HALF)
			guard.model += "" if i == 0 else "_%d" % (i + 1)
			everyone.append(guard)
	_open_streets(zone)
	_assign_homes(zone)
	arrange()


# --- preparare la zona

func _open_streets(zone: ZoneData) -> void:
	_finder.region = Rect2i(0, 0, _size, _size)
	_finder.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_finder.update()
	for i: int in _terrain.size():
		if TileGrid.WALKABLE[_terrain[i]] == 0:
			_finder.set_point_solid(Vector2i(i % _size, i / _size))
	for who: Resident in everyone:
		_kept[_index(Vector2i(who.home))] = 1
	for thing: ZoneData.Entity in zone.entities:
		var cell := Vector2i(thing.at)
		if thing.kind == "po":
			for near: Vector2i in _around(cell):
				_kept[_index(near)] = 1
		elif not thing.kind in CLUTTER and _is_open(cell):
			_kept[_index(cell)] = 1
			_finder.set_point_solid(cell)


## A ognuno la sua porta: la più vicina al suo posto, fra quelle aperte da cui si può arrivare a piedi.
func _assign_homes(zone: ZoneData) -> void:
	var doors: Array[ZoneLinks.Passage] = ZoneLinks.of_zone(zone).passages.filter(func(passage: ZoneLinks.Passage) -> bool:
		return passage.kind == &"door" and passage.lock == &"" and _is_open(Vector2i(passage.at)))
	for who: Resident in everyone:
		if zone_id == TOWN and not who.has_own_facing:
			var to_plaza: Vector2 = PLAZA - who.home
			if to_plaza.length() < PLAZA_REACH:
				who.rest_facing = to_plaza.normalized()
				who.facing = who.rest_facing
		if not _has_shifts:
			who.shift = Resident.Shift.ALWAYS
		if who.shift == Resident.Shift.ALWAYS:
			continue
		var nearest: Array[ZoneLinks.Passage] = doors.duplicate()
		nearest.sort_custom(func(a: ZoneLinks.Passage, b: ZoneLinks.Passage) -> bool:
			return a.at.distance_squared_to(who.home) < b.at.distance_squared_to(who.home))
		if who.shift == Resident.Shift.NIGHT:
			nearest = doors.filter(func(passage: ZoneLinks.Passage) -> bool: return passage.to == PATROL_DOOR)
		for passage: ZoneLinks.Passage in nearest:
			if not _finder.get_id_path(Vector2i(who.home), Vector2i(passage.at)).is_empty():
				who.door = Vector2i(passage.at)
				break
		if who.door == DungeonFloor.NOWHERE:
			# Senza una porta raggiungibile resta fuori: meglio che sparire in mezzo alla strada.
			push_warning("%s non ha una porta dove rientrare" % who.title)
			who.shift = Resident.Shift.ALWAYS


## Rimette tutti dove devono stare a quest'ora, come quando si entra nella zona.
func arrange() -> void:
	for who: Resident in present.duplicate():
		_free(who)
	present.clear()
	for who: Resident in everyone:
		who.route = []
		who.steps_done = 0
		who.velocity = Vector2.ZERO
		who.is_talking = false
		who.hold = 0.0
		who.waited = 0.0
		who.facing = who.rest_facing
		who.pause = 1.0 + _dice.next() * 3.0
		who.cry_in = 2.0 + _dice.next() * 6.0
		who.state = Resident.State.AWAY
		if who.is_on_duty(_clock.hour()):
			who.state = Resident.State.POST
			_place(who, Vector2i(who.home))
			_be_still(who, true)
	_check_beds()


# --- cercare e parlare

## La persona con questo id fra chi si vede adesso, o null.
func find(id: StringName) -> Resident:
	for who: Resident in present:
		if who.id == id:
			return who
	return null


## La persona più vicina a un punto, o null.
func nearest(from: Vector2, within: float = ZoneLinks.REACH) -> Resident:
	var best: Resident = null
	for who: Resident in present:
		var away: float = who.at.distance_to(from)
		if away < within:
			within = away
			best = who
	return best


## Si ferma dov'è e guarda l'eroe finché non si chiama [method let_go].
func talk_to(who: Resident) -> void:
	who.is_talking = true
	who.talked = 0.0
	who.velocity = Vector2.ZERO
	_be_still(who, true)


## Il discorso è finito: riprende quello che faceva, ma non prima di sei secondi da quando si era fermato.
func let_go(who: Resident) -> void:
	who.is_talking = false
	who.hold = maxf(1.0, TALK_STOP - who.talked)


# --- il tempo che passa

## Un passo di [param delta] secondi, dopo che l'orologio è già andato avanti. I passi lunghi vengono spezzati.
func step(delta: float, hero_at: Vector2) -> void:
	_hero = hero_at
	_hero_cell = Vector2i(hero_at.floor())
	while delta > 0.0001:
		var part: float = minf(delta, LONGEST_STEP)
		delta -= part
		_advance(part)


func _advance(delta: float) -> void:
	_can_plan = true
	_until_clock -= delta
	if _until_clock <= 0.0:
		_until_clock = LOOK_AT_CLOCK
		if _has_shifts:
			_check_shifts()
		_check_beds()
	if _has_beds:
		_snore(delta)
	# Alla rovescia: chi rientra esce dall'elenco mentre lo si scorre.
	for i: int in range(present.size() - 1, -1, -1):
		_live(present[i], delta)


func _check_shifts() -> void:
	var hour: float = _clock.hour()
	for who: Resident in everyone:
		if who.shift == Resident.Shift.ALWAYS:
			continue
		var is_on_duty: bool = who.is_on_duty(hour)
		if who.state == Resident.State.AWAY:
			if is_on_duty and _taken[_index(who.door)] == null and _hero_cell != who.door:
				_come_out(who)
		elif is_on_duty == (who.state == Resident.State.HOMEWARD) and not who.is_talking and who.hold <= 0.0:
			who.state = Resident.State.OUTWARD if is_on_duty else Resident.State.HOMEWARD
			who.goal = Vector2i(who.home) if is_on_duty else who.door
			_drop_route(who)
			who.waited = PATIENCE


func _check_beds() -> void:
	if not _has_beds:
		return
	var hour: float = _clock.hour()
	for who: Resident in everyone:
		who.is_asleep = who.id != Resident.CAT and (hour >= BEDTIME or hour < WAKE_UP)


func _snore(delta: float) -> void:
	_until_snore -= delta
	if _until_snore > 0.0:
		return
	_until_snore = SNORE_EVERY
	for who: Resident in present:
		if who.is_asleep:
			snored.emit(who)


func _come_out(who: Resident) -> void:
	who.state = Resident.State.OUTWARD
	who.goal = Vector2i(who.home)
	who.waited = PATIENCE
	_place(who, who.door)
	came.emit(who)


func _go_in(who: Resident) -> void:
	_free(who)
	present.erase(who)
	who.state = Resident.State.AWAY
	who.velocity = Vector2.ZERO
	left.emit(who, who.at.distance_to(_hero) < DOOR_HEARD)


# --- una persona

func _live(who: Resident, delta: float) -> void:
	if not who.cries.is_empty():
		_cry(who, delta)
	if who.is_talking:
		who.talked += delta
		_look_around(who)
		return
	if who.hold > 0.0:
		who.hold -= delta
		_look_around(who)
		return
	if who.is_walking():
		if who.is_still:
			_be_still(who, false)
		_walk(who, delta)
		if who.is_walking():
			return
	else:
		who.velocity = Vector2.ZERO
	match who.state:
		Resident.State.POST:
			_rest(who, delta)
		Resident.State.HOMEWARD when who.cell == who.goal:
			_go_in(who)
		Resident.State.OUTWARD when who.cell == who.goal:
			who.state = Resident.State.POST
			who.pause = 1.0 + _dice.next() * 3.0
		_:
			who.waited += delta
			if who.waited >= PATIENCE:
				_plan(who)


func _rest(who: Resident, delta: float) -> void:
	if not who.is_still:
		_be_still(who, true)
	_look_around(who)
	if not who.strolls:
		return
	who.pause -= delta
	if who.pause <= 0.0 and _can_plan:
		who.pause = 2.0 + _dice.next() * 5.0
		_choose_stroll(who)
		if not who.is_walking() and _kept[_index(who.cell)] == 1 and who.at != who.home:
			who.pause = 0.25 # qui è d'intralcio: riprova subito


## Guarda l'eroe se è vicino, altrimenti dalla sua parte.
func _look_around(who: Resident) -> void:
	var toward: Vector2 = _hero - who.at
	if not who.is_asleep and toward.length_squared() < NOTICE * NOTICE and not who.habit in Resident.ABSORBED:
		if toward != Vector2.ZERO:
			who.facing = toward.normalized()
	elif who.at == who.home:
		who.facing = who.rest_facing


func _cry(who: Resident, delta: float) -> void:
	who.cry_in -= delta
	if who.cry_in > 0.0 or who.is_talking or who.at.distance_to(_hero) >= EARSHOT:
		return
	who.cry_in = 7.0 + _dice.next() * 7.0
	cried.emit(who, who.cries[_dice.index(who.cries.size())])


## Una casella di strada a caso lì intorno, dove non dia fastidio a nessuno.
func _choose_stroll(who: Resident) -> void:
	var to: Vector2i = who.cell + Vector2i(_dice.index(STROLL_REACH * 2 + 1) - STROLL_REACH, _dice.index(STROLL_REACH * 2 + 1) - STROLL_REACH)
	if to.x < 1 or to.y < 1 or to.x >= _size - 1 or to.y >= _size - 1:
		return
	var ground: int = _terrain[_index(to)]
	if (ground != TileGrid.Tile.PATH and not (who.grazes and ground == TileGrid.Tile.FLOOR)) or not _can_stop(to):
		return
	_be_still(who, false)
	var way: Array[Vector2i] = _find(who.cell, to)
	way.resize(mini(way.size(), GRAZE_STEPS if who.grazes else STROLL_STEPS))
	# Una passeggiata troppo lunga si ferma a metà: anche lì il posto deve andar bene.
	while not way.is_empty() and not _can_stop(way[-1]):
		way.pop_back()
	_follow(who, way)


# --- camminare

func _walk(who: Resident, delta: float) -> void:
	var from: Vector2 = who.at
	var reach: float = SPEED * delta
	while reach > 0.0:
		if who.next_cell == who.cell:
			if who.steps_done >= who.route.size():
				break
			if not _claim(who, who.route[who.steps_done]):
				_give_way(who, delta)
				break
			who.steps_done += 1
		var target: Vector2 = Vector2(who.next_cell) + HALF
		var away: float = who.at.distance_to(target)
		if away > reach:
			who.at = who.at.move_toward(target, reach)
			break
		who.at = target
		reach -= away
		_taken[_index(who.cell)] = null
		who.cell = who.next_cell
	var moved: Vector2 = who.at - from
	who.velocity = moved / delta
	if moved != Vector2.ZERO:
		who.facing = moved.normalized()
		who.waited = 0.0


## Prenota la casella dove si sta per mettere il piede. Falso se c'è qualcuno.
func _claim(who: Resident, cell: Vector2i) -> bool:
	if _taken[_index(cell)] != null or (cell == _hero_cell and who.waited < LONG_PATIENCE):
		return false
	if cell.x != who.cell.x and cell.y != who.cell.y:
		# In diagonale ci si potrebbe incrociare a metà con chi fa la diagonale opposta.
		var other: Resident = _taken[_index(Vector2i(cell.x, who.cell.y))]
		if other != null and other == _taken[_index(Vector2i(who.cell.x, cell.y))]:
			return false
	_taken[_index(cell)] = who
	who.next_cell = cell
	return true


## Ha trovato la strada occupata: aspetta un attimo, poi cerca un altro giro. Chi andava a spasso ci rinuncia.
func _give_way(who: Resident, delta: float) -> void:
	who.waited += delta
	if who.waited < PATIENCE or not _can_plan:
		return
	if who.state == Resident.State.POST:
		_drop_route(who)
		if not _can_stop(who.cell):
			who.pause = 0.0
	elif who.goal != who.route[who.steps_done]:
		_plan(who)


## La strada verso dove deve andare, girando intorno a chi ha davanti. Se è chiusa si sposta di lato e ci riprova.
func _plan(who: Resident) -> void:
	if not _can_plan:
		return
	if who.is_still:
		_be_still(who, false)
	var way: Array[Vector2i] = _find(who.next_cell, who.goal)
	var blocked: Array[Vector2i] = []
	if not way.is_empty() and way[0] != who.goal and _is_blocked(who, way[0]):
		for near: Vector2i in _around(who.next_cell):
			if near != who.goal and _is_blocked(who, near) and not _finder.is_point_solid(near):
				_finder.set_point_solid(near)
				blocked.append(near)
		way = _find(who.next_cell, who.goal)
		for near: Vector2i in blocked:
			_finder.set_point_solid(near, false)
		if way.is_empty():
			way = _step_aside(who)
	_follow(who, way)


func _is_blocked(who: Resident, cell: Vector2i) -> bool:
	var other: Resident = _taken[_index(cell)]
	return (other != null and other != who) or (cell == _hero_cell and who.waited < LONG_PATIENCE)


func _step_aside(who: Resident) -> Array[Vector2i]:
	var free: Array[Vector2i] = _around(who.next_cell).filter(func(near: Vector2i) -> bool:
		return (near.x == who.next_cell.x or near.y == who.next_cell.y) and _is_open(near) and not _is_blocked(who, near) and not _finder.is_point_solid(near))
	var way: Array[Vector2i] = []
	if not free.is_empty():
		way.append(free[_dice.index(free.size())])
	return way


func _find(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	_can_plan = false
	return _finder.get_id_path(from, to).slice(1)


func _follow(who: Resident, way: Array[Vector2i]) -> void:
	who.route = way
	who.steps_done = 0
	who.waited = 0.0


## Finisce il passo che sta facendo e poi si ferma.
func _drop_route(who: Resident) -> void:
	who.route = []
	who.steps_done = 0


# --- le caselle

func _place(who: Resident, cell: Vector2i) -> void:
	who.cell = cell
	who.next_cell = cell
	who.at = Vector2(cell) + HALF
	_drop_route(who)
	_taken[_index(cell)] = who
	present.append(who)


func _free(who: Resident) -> void:
	_be_still(who, false)
	_taken[_index(who.cell)] = null
	_taken[_index(who.next_cell)] = null


## Chi sta fermo è un ostacolo: gli altri ci girano intorno.
func _be_still(who: Resident, still: bool) -> void:
	if who.is_still == still:
		return
	who.is_still = still
	_finder.set_point_solid(who.cell, still)
	_finder.set_point_solid(who.next_cell, still)


## Vero se a spasso ci si può fermare qui.
func _can_stop(cell: Vector2i) -> bool:
	return _kept[_index(cell)] == 0 and _taken[_index(cell)] == null and cell != _hero_cell and not _finder.is_point_solid(cell)


func _is_open(cell: Vector2i) -> bool:
	return _finder.is_in_boundsv(cell) and TileGrid.WALKABLE[_terrain[_index(cell)]] == 1


func _around(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in range(cell.y - 1, cell.y + 2):
		for x: int in range(cell.x - 1, cell.x + 2):
			if x >= 0 and y >= 0 and x < _size and y < _size:
				cells.append(Vector2i(x, y))
	return cells


func _index(cell: Vector2i) -> int:
	return cell.y * _size + cell.x
