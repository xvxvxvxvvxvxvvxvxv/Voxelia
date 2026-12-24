class_name Autopilot
extends RefCounted
## Gioca da solo una visita, con le stesse intenzioni che darebbe un giocatore: cammina, colpisce, beve, interagisce. Serve a provare che
## una zona si possa finire davvero.

const THINK_EVERY: int = 12
const CLOSE: float = 0.9

var outing: Outing
var log: Array[OutingEvent] = []
var steps: int = 0
var _way: PackedVector2Array = []
var _goal := Vector2.INF


func _init(visit: Outing) -> void:
	outing = visit
	outing.happened.connect(log.append)


func count(kind: StringName) -> int:
	return of(kind).size()


func of(kind: StringName) -> Array[OutingEvent]:
	return log.filter(func(event: OutingEvent) -> bool: return event.kind == kind)


## Un passo: chi è vicino si combatte, se no si va verso [param goal].
func drive(goal: Vector2, is_fighting: bool = true) -> void:
	var hero: HeroFighter = outing.hero
	hero.release_attack()
	if outing.sheet.life < outing.sheet.life_max() * 0.5:
		hero.drink()
	var foe: Foe = _threat() if is_fighting else null
	if foe != null:
		var away: float = foe.at.distance_to(hero.at)
		if away < 1.5:
			hero.walk = Vector2.ZERO
			hero.aim_at(foe.at - hero.at)
			hero.press_attack()
		else:
			_walk_to(foe.at)
	else:
		_walk_to(goal)
	outing.step()
	steps += 1


func _threat() -> Foe:
	var best: Foe = null
	var nearest: float = 9.0
	for foe: Foe in outing.battle.foes:
		var away: float = foe.at.distance_to(outing.hero.at)
		if foe.is_alert and not foe.has_surrendered and away < nearest:
			nearest = away
			best = foe
	return best


func _walk_to(goal: Vector2) -> void:
	var hero: HeroFighter = outing.hero
	if goal.distance_to(_goal) > 0.6 or steps % THINK_EVERY == 0:
		_goal = goal
		_way = outing.battle.grid.path(Vector2i(hero.at), Vector2i(goal))
		# Nella casella giusta la strada è vuota: restano gli ultimi centimetri.
		if _way.is_empty():
			_way.append(goal)
		else:
			_way[-1] = goal
	while not _way.is_empty() and _way[0].distance_to(hero.at) < 0.2:
		_way.remove_at(0)
	hero.walk = (_way[0] - hero.at).normalized() if not _way.is_empty() else Vector2.ZERO


## Va fino a una cosa e la usa. Falso se non ci riesce in tempo.
func use(thing: ZoneThing, is_fighting: bool = true, limit: int = 6000) -> bool:
	for i: int in limit:
		if thing.at.distance_to(outing.hero.at) < CLOSE and (not is_fighting or _threat() == null):
			return outing.interact(thing) == thing
		if outing.is_over:
			return false
		drive(thing.at, is_fighting)
	return false


## Va a cercare i nemici uno per uno, dal più vicino, finché non ne resta nessuno in piedi.
func clean(limit: int = 60000) -> bool:
	for i: int in limit:
		var left: Array[Foe] = outing.battle.nearest_foes(outing.hero.at, INF, 1)
		if left.is_empty():
			return true
		if outing.is_over:
			return false
		drive(left[0].at)
	return false


## Raccoglie tutto quello che c'è, indossando il meglio e buttando il resto quando lo zaino è pieno.
func collect(kind: StringName) -> bool:
	for thing: ZoneThing in outing.of_kind(kind):
		if not thing.is_usable():
			continue
		if outing.sheet.backpack.is_full():
			outing.sheet.backpack.items.clear()
		if not use(thing):
			return false
		outing.sheet.backpack.wear_best()
	return true
