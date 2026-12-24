class_name HeroFighter
extends RefCounted
## L'eroe in battaglia: cammina, corre, colpisce, carica, rotola. Riceve intenzioni («voglio colpire»), non tasti.
## Tempi e misure sono quelli dell'originale: docs/regole/combattimento.md, §3–§8.

const WALK: float = 3.9
const RUN: float = 5.85
const RUN_COST: float = 16.0
const HOLD_TO_RUN: float = 0.24
## Quanto spazio gli serve davanti camminando.
const BODY: float = 0.24
const SLOW_STRIKING: float = 0.35
const SLOW_CHARGING: float = 0.45
const CHAIN_WINDOW: float = 0.65
const QUEUE_LIFE: float = 0.6
const PERFECT_LATE: float = 0.2
const PERFECT_EARLY: float = 0.22
const CUT_TO_BLOW: float = 0.64
const CUT_TO_WALK: float = 0.7
const CHARGE_AFTER: float = 0.3
const LOCK_FIND: float = 12.0
const LOCK_LOSE: float = 15.0
const REST_AFTER: float = 0.65
const REST_STILL: float = 42.0
const REST_WALKING: float = 30.0
const BREATH_BACK: float = 0.3
const POTION_HEAL: float = 0.35
const POTION_REST: float = 2.5
const DODGE_REST: float = 0.42
const PERFECT_DODGE: float = 0.3
const COUNTER_TIME: float = 1.6
const STAGGER: float = 0.32


## Una mossa della catena in corso.
class CurrentBlow extends RefCounted:
	var move: WeaponMoves.Blow
	var step: int
	var start: int
	var direction: Vector2
	var target: Foe
	var is_perfect: bool
	var has_landed: bool = false


## Uno spostamento che comanda lui: capriola, affondo, scatto, salto.
class Dash extends RefCounted:
	var kind: StringName
	var left: float
	var speed: float
	var direction: Vector2
	var factor: float = 0.0
	var struck: Array[Foe] = []
	## Il caricato di cui fa parte, o niente.
	var heavy: WeaponMoves.Heavy


## Il passo avanti che accompagna ogni colpo.
class StepForward extends RefCounted:
	var direction: Vector2
	var length: float
	var start: int
	var seconds: float
	var done: float = 0.0


## Un colpo caricato che arriva dopo: terremoto, atterraggio, nova, giri.
class LateBlow extends RefCounted:
	var kind: StringName
	var due: float
	var blow: WeaponMoves.Blow
	var factor: float
	var turns: int = 1
	## Dove cade; [constant Vector2.INF] se segue l'eroe.
	var place := Vector2.INF
	var is_counter: bool = false


class Bolt extends RefCounted:
	var at: Vector2
	var direction: Vector2
	var left: float
	var factor: float
	var move: WeaponMoves.Blow


var at := Vector2.ZERO
var facing := Vector2.DOWN
## Dove vuole andare, lunghezza fino a 1.
var walk := Vector2.ZERO
var wants_run: bool = false
var is_running: bool = false
var velocity := Vector2.ZERO
var is_down: bool = false

var blow: CurrentBlow
var dash: Dash
var step_forward: StepForward
var late: Array[LateBlow] = []
var bolts: Array[Bolt] = []
var lock: Foe
## Il nemico con cui sta combattendo: lo guarda anche senza averlo bloccato.
var rival: Foe
## Da quando sta caricando, in secondi, o -1.
var charging_since: float = -1.0
var charge: float = 0.0

var untouchable: float = 0.0
var counter: float = 0.0
var sure_critical: float = 0.0
var dodge_rest: float = 0.0
var lunge_rest: float = 0.0
var heavy_rest: float = 0.0
var potion_rest: float = 0.0
var is_breathless: bool = false
## La maledizione della gola secca: niente pozioni.
var is_parched: bool = false
## Quanta ne ha spesa in tutto: serve alle prove.
var stamina_spent: float = 0.0

var _battle: Battle
var _sheet: HeroSheet
var _last_step: int = -1
var _blow_end: float = -9.0
var _queued_at: float = -1.0
var _pressed_at: float = -9.0
var _is_held: bool = false
var _spent_at: float = -9.0
var _aim := Vector2.ZERO
var _aim_until: float = -1.0
var _wants_dodge: bool = false
var _dodged_at: float = -9.0
var _dodged_from := Vector2.INF
var _rival_until: float = -1.0
var _run_since: float = -1.0


func _init(battle: Battle, sheet: HeroSheet, where: Vector2) -> void:
	_battle = battle
	_sheet = sheet
	at = where
	sheet.stamina = sheet.stamina_max()


func moves() -> WeaponMoves:
	var weapon: GearItem = _sheet.backpack.worn.get(GearItem.WEAPON)
	return WeaponMoves.of(weapon.type if weapon != null else &"swd")


func has_queued() -> bool:
	return _queued_at >= 0.0


func is_charging() -> bool:
	return charging_since >= 0.0


# --- quello che vuole fare

## Il mouse indica dove colpire; vale per poco.
func aim_at(direction: Vector2) -> void:
	_aim = direction.normalized()
	_aim_until = _battle.now() + 0.7


func press_attack() -> void:
	if is_down or dash != null:
		return
	if blow == null and _is_tired():
		return
	_is_held = true
	if blow != null:
		if not has_queued():
			_pressed_at = _battle.now()
			_queued_at = _battle.now()
		return
	_pressed_at = _battle.now()
	var since: float = _battle.now() - _blow_end
	var is_chain: bool = _last_step >= 0 and since < CHAIN_WINDOW
	start_blow((_last_step + 1) % 3 if is_chain else 0, is_chain and since < PERFECT_LATE)


func release_attack() -> void:
	_is_held = false
	if not is_charging():
		return
	charging_since = -1.0
	if not is_down and dash == null:
		heavy(charge)
	charge = 0.0


func press_dodge() -> void:
	_wants_dodge = true


func lunge() -> void:
	if is_down or lunge_rest > 0.0 or dash != null:
		return
	var move: WeaponMoves.Lunge = moves().lunge
	var target: Foe = _nearest(7.0)
	var direction: Vector2 = _toward(target)
	dash = _dash(&"lunge", 0.16, move.reach / 0.16, direction)
	dash.factor = move.factor
	lunge_rest = move.rest
	facing = direction
	_drop_blow()
	_battle.say(&"lunge", at, direction).seconds = 0.16


func drink() -> void:
	if is_down or potion_rest > 0.0 or _sheet.potions <= 0 or _sheet.life >= _sheet.life_max():
		return
	if is_parched:
		_battle.say(&"parched", at)
		return
	_sheet.potions -= 1
	potion_rest = POTION_REST
	_battle.say(&"drink", at)
	heal(roundi(_sheet.life_max() * POTION_HEAL))


func heal(amount: int) -> void:
	var before: int = _sheet.life
	_sheet.life = maxi(before, mini(_sheet.life_max(), before + amount))
	if _sheet.life > before:
		_battle.say(&"healed", at).amount = amount


## Dal più vicino al più lontano, poi libero.
func lock_next() -> void:
	var near: Array[Foe] = _battle.nearest_foes(at, LOCK_FIND, 100)
	var next: int = near.find(lock) + 1 if lock != null else 0
	lock = near[next] if next < near.size() else null
	_battle.tell(&"lock", lock)


# --- le mosse

func start_blow(step: int, is_perfect: bool = false) -> void:
	_queued_at = -1.0
	if _is_tired():
		return
	var kit: WeaponMoves = moves()
	blow = CurrentBlow.new()
	blow.move = kit.blows[step]
	blow.step = step
	blow.start = _battle.frame
	blow.target = _choose_target(blow.move.reach)
	blow.direction = _toward(blow.target) if blow.target != null else (_aim if _aim_until > _battle.now() else facing)
	blow.is_perfect = is_perfect
	_last_step = step
	facing = blow.direction
	spend(kit.cost * (1.3 if step == 2 else 1.0))
	step_forward = _step_for(blow)
	var event: BattleEvent = _battle.say(&"swing", at, blow.direction)
	event.amount = step
	event.what = blow.move.gesture
	event.seconds = blow.move.length
	event.scale = blow.move.contact
	event.is_strong = step == 2
	if is_perfect:
		_battle.say(&"perfect_blow", at)


func _step_for(current: CurrentBlow) -> StepForward:
	var length: float = 0.62 if current.step == 2 else 0.38
	if current.is_perfect:
		length += 0.1
	if current.target != null:
		length = clampf(current.target.at.distance_to(at) - current.target.radius - 0.55, 0.0, length)
	if length <= 0.02:
		return null
	var forward := StepForward.new()
	forward.direction = current.direction
	forward.length = length
	forward.start = _battle.frame
	forward.seconds = current.move.length * maxf(0.3, current.move.contact)
	return forward


func heavy(amount: float) -> void:
	if _is_tired():
		return
	spend(26.0 + 14.0 * amount)
	_drop_blow()
	_last_step = -1
	var move: WeaponMoves.Heavy = moves().heavy
	var strong: float = move.blow.factor * (0.65 + 0.85 * amount)
	var target: Foe = _choose_target(move.blow.reach)
	var direction: Vector2 = _toward(target) if target != null else (_aim if _aim_until > _battle.now() else facing)
	facing = direction
	heavy_rest = move.rest
	var event: BattleEvent = _battle.say(&"heavy", at, direction)
	event.what = move.kind
	event.amount = move.turns
	event.radius = move.blow.reach
	event.is_strong = true
	match move.kind:
		&"dash":
			var length: float = minf(move.blow.reach, target.at.distance_to(at) + 1.2) if target != null else move.blow.reach
			dash = _dash(&"dash", 0.22, length / 0.22, direction)
			dash.factor = strong
			dash.heavy = move
			untouchable = maxf(untouchable, 0.32)
			event.seconds = 0.22
		&"leap":
			var landing: Vector2 = at + direction * move.blow.reach
			if target != null and target.at.distance_to(at) <= move.blow.reach + 0.5:
				landing = target.at - direction * 0.6
			dash = _dash(&"leap", 0.42, landing.distance_to(at) / 0.42, direction)
			dash.factor = 0.35
			untouchable = maxf(untouchable, 0.57)
			event.seconds = 0.42
			_add_late(&"leap", 0.42, move, strong, move.landing)
		&"slam":
			event.seconds = 0.38
			_add_late(&"slam", 0.38, move, strong, move.blow.reach)
		&"spin":
			event.seconds = 0.12
			_add_late(&"spin", 0.12, move, strong, move.blow.reach).turns = move.turns
		&"nova":
			event.seconds = 0.32
			var near: bool = target != null and target.at.distance_to(at) <= 6.5
			_add_late(&"nova", 0.32, move, strong, move.blow.reach).place = target.at if near else at + direction * 3.0
		&"wave":
			event.seconds = 0.1
			var struck := Strike.new(self)
			for foe: Foe in _battle.foes.duplicate():
				if WeaponMoves.covers(move.blow, foe, at, direction):
					struck.land(foe, move.blow, strong, direction)
			struck.finish(direction, 0.1, true)


func _add_late(kind: StringName, wait: float, move: WeaponMoves.Heavy, strong: float, reach: float) -> LateBlow:
	var coming := LateBlow.new()
	coming.kind = kind
	coming.due = _battle.now() + wait
	coming.blow = move.blow
	coming.factor = strong
	if not is_equal_approx(reach, move.blow.reach):
		coming.blow = _with_reach(move.blow, reach)
	late.append(coming)
	return coming


static func _with_reach(source: WeaponMoves.Blow, reach: float) -> WeaponMoves.Blow:
	var copy := WeaponMoves.Blow.new()
	for field: String in ["name", "shape", "angle", "width", "factor", "push", "pull", "drain", "bleed", "stun", "broken", "slow"]:
		copy.set(field, source.get(field))
	copy.reach = reach
	return copy


func _dash(kind: StringName, seconds: float, speed: float, direction: Vector2) -> Dash:
	var made := Dash.new()
	made.kind = kind
	made.left = seconds
	made.speed = speed
	made.direction = direction
	return made


func _dodge() -> void:
	_wants_dodge = false
	if is_down or dash != null or dodge_rest > 0.0 or _is_tired():
		return
	_drop_blow()
	charging_since = -1.0
	charge = 0.0
	var is_roll: bool = walk != Vector2.ZERO
	var direction: Vector2 = walk.normalized() if is_roll else -(_toward(lock) if lock != null else facing)
	dash = _dash(&"roll" if is_roll else &"backstep", 0.34 if is_roll else 0.18, 7.6 if is_roll else 7.0, direction)
	untouchable = 0.36 if is_roll else 0.22
	dodge_rest = DODGE_REST
	spend(20.0 if is_roll else 12.0)
	_dodged_at = _battle.now()
	_dodged_from = at
	if is_roll:
		facing = direction
	var event: BattleEvent = _battle.say(&"roll", at, direction)
	event.what = dash.kind
	event.seconds = dash.left


func _drop_blow() -> void:
	blow = null
	_queued_at = -1.0
	step_forward = null


# --- stamina

func spend(amount: float) -> void:
	stamina_spent += minf(amount, _sheet.stamina)
	_sheet.stamina = maxf(0.0, _sheet.stamina - amount)
	_spent_at = _battle.now()
	if _sheet.stamina <= 0.0:
		is_breathless = true


func _is_tired() -> bool:
	if _has_breath():
		is_breathless = false
		return false
	_battle.say(&"tired", at)
	return true


func _has_breath() -> bool:
	return _sheet.stamina > 0.0 and (not is_breathless or _sheet.stamina >= _sheet.stamina_max() * BREATH_BACK)


## L'eroe cade: quello che stava per colpire non colpisce più.
func collapse() -> void:
	is_down = true
	_drop_blow()
	late.clear()
	bolts.clear()
	dash = null
	charging_since = -1.0
	charge = 0.0
	_is_held = false
	_wants_dodge = false


# --- a ogni passo

## La prima metà: tempi, spostamenti, cammino. Dopo tocca ai nemici.
func move(delta: float) -> void:
	for rest: StringName in [&"untouchable", &"sure_critical", &"dodge_rest", &"lunge_rest", &"heavy_rest", &"potion_rest", &"counter"]:
		set(rest, maxf(0.0, (get(rest) as float) - delta))
	var before: Vector2 = at
	_slide_dash(delta)
	if walk != Vector2.ZERO and dash == null and not is_down:
		var pace: float = WALK * clampf(walk.length(), 0.35, 1.0)
		if blow != null:
			pace *= SLOW_STRIKING
		if is_charging():
			pace *= SLOW_CHARGING
		at = _battle.grid.slide(at, walk.normalized() * pace * delta, BODY)
		if blow == null:
			facing = walk.normalized()
	velocity = (at - before) / delta


## La seconda metà: i colpi che arrivano, la stamina, lo sguardo.
func act(delta: float) -> void:
	var before: Vector2 = at
	_advance_blow()
	_advance_charge()
	_land_late()
	_fly_bolts(delta)
	_run(delta)
	_rest(delta)
	if lock != null and (not lock in _battle.foes or lock.at.distance_to(at) > LOCK_LOSE):
		lock = null
		_battle.tell(&"lock", null)
	if _wants_dodge:
		_dodge()
	_step_forward()
	_cut_tail()
	_look()
	velocity += (at - before) / delta


func _slide_dash(delta: float) -> void:
	if dash == null:
		return
	dash.left -= delta
	at = _battle.grid.slide(at, dash.direction * dash.speed * delta)
	if dash.factor > 0.0:
		for foe: Foe in _battle.foes.duplicate():
			# Un nemico che scoppia può far cadere l'eroe a metà dello scatto.
			if dash == null:
				return
			if foe in dash.struck or foe.at.distance_to(at) >= 1.4:
				continue
			dash.struck.append(foe)
			if dash.kind != &"leap":
				_battle.freeze(0.05, dash.direction, true)
			var roll: CombatRules.Roll = _roll(dash.factor)
			var dealt: int = _battle.hurt_foe(foe, roll.damage, roll.is_critical, true, &"", dash.direction)
			if dash == null or not foe in _battle.foes:
				continue
			if not foe.is_boss:
				foe.shove(dash.direction * (0.5 + (dash.heavy.blow.push if dash.heavy != null else 0.0)), _battle.frame)
			if dash.heavy != null:
				# Lo stato passa con un colpo da zero, come nell'originale: il sangue vale 1 a battito.
				_leave_marks(foe, dash.heavy.blow, 0, dealt)
	if dash != null and dash.left <= 0.0:
		dash = null


func _advance_blow() -> void:
	if blow == null:
		return
	var k: float = (_battle.frame - blow.start) * Battle.STEP / blow.move.length
	if not blow.has_landed and k >= blow.move.contact:
		blow.has_landed = true
		_land(blow)
	if k < 1.0 or blow == null:
		return
	var step: int = blow.step
	var queued: float = _queued_at
	_end_blow()
	if queued >= 0.0 and _battle.now() - queued < QUEUE_LIFE:
		start_blow((step + 1) % 3, _battle.now() - queued < PERFECT_EARLY)


func _end_blow() -> void:
	blow = null
	step_forward = null
	_queued_at = -1.0
	_blow_end = _battle.now()


## Dopo il colpo la coda si salta: chi ha già premuto parte con la mossa dopo, chi si muove cammina.
func _cut_tail() -> void:
	if blow == null or not blow.has_landed or dash != null:
		return
	var elapsed: float = (_battle.frame - blow.start) * Battle.STEP
	var k: float = elapsed / blow.move.length
	if k >= CUT_TO_BLOW and has_queued() and _battle.now() - _queued_at < QUEUE_LIFE:
		var landed: float = blow.start * Battle.STEP + blow.move.length * blow.move.contact
		var is_perfect: bool = _queued_at >= landed - 0.01 and _battle.now() - _queued_at < PERFECT_EARLY
		var next: int = (blow.step + 1) % 3
		_end_blow()
		start_blow(next, is_perfect)
	elif k >= CUT_TO_WALK and not has_queued() and walk != Vector2.ZERO:
		_end_blow()


## Tutti quelli presi da un solo colpo: contrattacco, fermo immagine e strattone valgono una volta.
class Strike extends RefCounted:
	var hits: int = 0
	var is_counter: bool = false
	var _hero: HeroFighter

	func _init(hero: HeroFighter) -> void:
		_hero = hero
		is_counter = hero.counter > 0.0

	func land(foe: Foe, move: WeaponMoves.Blow, factor: float, direction: Vector2, from: Vector2 = Vector2.INF) -> void:
		hits += 1
		_hero._hurt(foe, move, factor * (CombatRules.COUNTER if is_counter else 1.0), direction, _hero.at if from == Vector2.INF else from)

	func finish(direction: Vector2, seconds: float, is_strong: bool) -> void:
		if hits == 0:
			return
		if is_counter:
			_hero.counter = 0.0
			_hero._battle.say(&"counter", _hero.at)
		if seconds > 0.0:
			_hero._battle.freeze(seconds, direction, is_strong)


func _land(current: CurrentBlow) -> void:
	var move: WeaponMoves.Blow = current.move
	var factor: float = move.factor * (CombatRules.PERFECT if current.is_perfect else 1.0)
	var struck := Strike.new(self)
	match move.shape:
		WeaponMoves.BOLT:
			var bolt := Bolt.new()
			bolt.at = at + current.direction * 0.4
			bolt.direction = current.direction
			bolt.left = move.reach
			bolt.factor = factor
			bolt.move = move
			bolts.append(bolt)
			_battle.say(&"bolt", bolt.at, current.direction)
			return
		WeaponMoves.CHAIN:
			var from: Vector2 = at
			var seen: Array[Foe] = []
			var next: Foe = current.target if current.target in _battle.foes and current.target.at.distance_to(at) <= move.reach else _nearest(move.reach)
			while next != null and seen.size() <= move.jumps:
				var jump: BattleEvent = _battle.tell(&"chain", next)
				jump.direction = next.at - from
				seen.append(next)
				from = next.at
				struck.land(next, move, factor * (1.0 if seen.size() == 1 else 0.7), current.direction)
				var after: Array[Foe] = _battle.nearest_foes(from, 3.6, 1, seen)
				next = after[0] if not after.is_empty() else null
		_:
			for foe: Foe in _battle.foes.duplicate():
				if WeaponMoves.covers(move, foe, at, current.direction):
					struck.land(foe, move, factor, current.direction)
	var is_strong: bool = current.step == 2 or move.factor >= 1.4
	var event: BattleEvent = _battle.say(&"sweep", at, current.direction)
	event.what = move.shape
	event.radius = move.reach
	event.scale = move.angle
	event.amount = struck.hits
	event.is_strong = is_strong
	struck.finish(current.direction, (0.085 if is_strong else 0.05) + (0.02 if current.is_perfect else 0.0), is_strong)


func _roll(factor: float) -> CombatRules.Roll:
	var made: CombatRules.Roll = CombatRules.roll(_sheet.attack(), factor, _sheet.critical(), sure_critical > 0.0, _battle.dice)
	if made.is_critical:
		sure_critical = 0.0
	return made


func _hurt(foe: Foe, move: WeaponMoves.Blow, factor: float, direction: Vector2, from: Vector2) -> void:
	if not foe in _battle.foes:
		return
	var roll: CombatRules.Roll = _roll(factor)
	var is_third: bool = blow != null and blow.step == 2
	var dealt: int = _battle.hurt_foe(foe, roll.damage, roll.is_critical, true, &"", direction, is_third or move.factor >= 1.4)
	set_rival(foe)
	if not foe in _battle.foes or foe.is_passive and foe.has_surrendered:
		return
	if not foe.is_boss:
		var away: Vector2 = (foe.at - from).normalized()
		var push: Vector2 = (away * 0.6 + direction * 0.4) * move.push
		if move.pull > 0.0 and foe.at.distance_to(from) > 1.1:
			push = -away * minf(move.pull, foe.at.distance_to(from) - 1.0)
		if push.length() < 0.16:
			push += (direction if direction != Vector2.ZERO else away) * (0.16 - push.length())
		foe.shove(push, _battle.frame)
		if is_third and dealt > 0:
			foe.stunned_until = maxf(foe.stunned_until, _battle.now() + STAGGER)
	_leave_marks(foe, move, roll.damage, dealt)


func _leave_marks(foe: Foe, move: WeaponMoves.Blow, rolled: int, dealt: int) -> void:
	var now: float = _battle.now()
	var short: float = 0.35 if foe.is_boss else 1.0
	if move.stun > 0.0:
		foe.stunned_until = maxf(foe.stunned_until, now + move.stun * short)
		_battle.tell(&"state", foe).what = "stun"
	if move.bleed > 0.0:
		foe.bleed(move.bleed, maxi(1, roundi(rolled * 0.12)), now)
		_battle.tell(&"state", foe).what = "bleed"
	if move.broken > 0.0:
		foe.broken_until = now + move.broken
		_battle.tell(&"state", foe).what = "broken"
	if move.slow > 0.0:
		foe.slowed_until = now + move.slow * short
		foe.slow_factor = Foe.SLOWED
		_battle.tell(&"state", foe).what = "slow"
	if move.drain > 0.0 and dealt > 0 and not is_down:
		heal(maxi(1, roundi(dealt * move.drain)))


func _advance_charge() -> void:
	var now: float = _battle.now()
	var held: float = now - _pressed_at
	if not is_charging() and _is_held and held > CHARGE_AFTER + 1e-9 and held < 2.0 and dash == null and heavy_rest <= 0.0 and not is_down and _has_breath():
		charging_since = now
		charge = 0.0
		_queued_at = -1.0
		_battle.say(&"charge_start", at)
	if is_charging():
		var before: float = charge
		charge = clampf((now - charging_since - 0.25) / 0.9, 0.0, 1.0)
		if charge >= 1.0 and before < 1.0:
			_battle.say(&"charge_full", at)


func _land_late() -> void:
	for coming: LateBlow in late.duplicate():
		if _battle.now() < coming.due - 1e-9:
			continue
		var center: Vector2 = at if coming.place == Vector2.INF else coming.place
		var struck := Strike.new(self)
		struck.is_counter = struck.is_counter or coming.is_counter
		for foe: Foe in _battle.foes.duplicate():
			if WeaponMoves.covers(coming.blow, foe, center, Vector2.DOWN):
				struck.land(foe, coming.blow, coming.factor, Vector2.ZERO, center)
		coming.is_counter = struck.is_counter and struck.hits > 0
		var event: BattleEvent = _battle.say(&"burst", center)
		event.what = coming.kind
		event.radius = coming.blow.reach
		event.amount = struck.hits
		event.is_strong = true
		struck.finish(facing, 0.05 if coming.kind == &"spin" else 0.1, true)
		coming.turns -= 1
		if coming.turns > 0:
			coming.due = _battle.now() + 0.27
		else:
			late.erase(coming)


func _fly_bolts(delta: float) -> void:
	for bolt: Bolt in bolts.duplicate():
		bolt.at += bolt.direction * 12.0 * delta
		bolt.left -= 12.0 * delta
		if not _battle.grid.is_free(bolt.at):
			bolt.left = 0.0
		else:
			for foe: Foe in _battle.foes:
				if foe.at.distance_to(bolt.at) < 0.45 + foe.radius * 0.5:
					var struck := Strike.new(self)
					struck.land(foe, bolt.move, bolt.factor, bolt.direction)
					struck.finish(bolt.direction, 0.0, false)
					bolt.left = 0.0
					break
		if bolt.left <= 0.0:
			_battle.say(&"bolt_end", bolt.at)
			bolts.erase(bolt)


func _run(delta: float) -> void:
	is_running = false
	if not wants_run:
		_run_since = -1.0
		return
	if _run_since < 0.0:
		_run_since = _battle.now()
	if walk == Vector2.ZERO or dash != null or blow != null or is_breathless or is_down or is_charging() or _sheet.stamina <= 0.0:
		return
	is_running = true
	at = _battle.grid.slide(at, walk.normalized() * (RUN - WALK) * delta, BODY)
	spend(RUN_COST * delta)
	if is_breathless:
		_battle.say(&"tired", at)


func _rest(delta: float) -> void:
	if is_running or blow != null or is_charging() or dash != null or _battle.now() - _spent_at <= REST_AFTER + 1e-9:
		return
	var most: float = _sheet.stamina_max()
	_sheet.stamina = minf(most, _sheet.stamina + delta * (REST_WALKING if walk != Vector2.ZERO else REST_STILL))
	if is_breathless and _sheet.stamina >= most * BREATH_BACK:
		is_breathless = false


func _step_forward() -> void:
	if step_forward == null:
		return
	if blow == null or dash != null or is_down:
		step_forward = null
		return
	var k: float = clampf((_battle.frame - step_forward.start) * Battle.STEP / step_forward.seconds, 0.0, 1.0)
	var done: float = 1.0 - (1.0 - k) * (1.0 - k)
	at = _battle.grid.slide(at, step_forward.direction * (done - step_forward.done) * step_forward.length)
	step_forward.done = done
	if k >= 1.0:
		step_forward = null


# --- verso chi

func set_rival(foe: Foe) -> void:
	rival = foe
	_rival_until = _battle.now() + 6.0


func _look() -> void:
	if is_down or is_running or (dash != null and dash.kind != &"backstep"):
		return
	if blow != null:
		facing = blow.direction
		return
	var foe: Foe = _opponent()
	if foe != null and foe.at.distance_to(at) > 0.05:
		facing = _toward(foe)


func _opponent() -> Foe:
	if lock != null:
		return lock
	if rival != null and rival in _battle.foes and _rival_until > _battle.now() and rival.at.distance_to(at) < 6.5:
		return rival
	var best: Foe = null
	var nearest: float = 4.5
	for foe: Foe in _battle.foes:
		if foe.is_alert and not foe.is_passive and foe.at.distance_to(at) < nearest:
			nearest = foe.at.distance_to(at)
			best = foe
	return best


func _toward(foe: Foe) -> Vector2:
	if foe == null or foe.at.is_equal_approx(at):
		return facing
	return (foe.at - at).normalized()


func _nearest(within: float) -> Foe:
	var near: Array[Foe] = _battle.nearest_foes(at, within, 1)
	return near[0] if not near.is_empty() else null


func _choose_target(reach: float) -> Foe:
	if lock != null and lock.at.distance_to(at) < reach + 7.0:
		return lock
	var is_aiming: bool = _aim_until > _battle.now()
	var look: Vector2 = _aim if is_aiming else facing
	var cone: float = 0.82 if is_aiming else 0.7
	var best: Foe = null
	var best_score: float = -1.0
	for foe: Foe in _battle.foes:
		var away: float = foe.at.distance_to(at)
		if foe.has_surrendered or away > reach + 1.3 or away < 0.01:
			continue
		var score: float = (foe.at - at).dot(look) / away - away * 0.02
		if score > cone and score > best_score:
			best_score = score
			best = foe
	return best


## Vero se la capriola è partita proprio all'ultimo, da dentro il cerchio di [param foe].
func dodged_perfectly(foe: Foe) -> bool:
	var reach: float = foe.strike_radius()
	return not is_down and _battle.now() - _dodged_at < PERFECT_DODGE - 1e-9 and _dodged_from.distance_to(foe.at) <= reach + 0.2 \
		and (untouchable > 0.0 or foe.at.distance_to(at) > reach)
