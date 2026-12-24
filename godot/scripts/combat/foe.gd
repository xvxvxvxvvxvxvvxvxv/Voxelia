class_name Foe
extends RefCounted
## Un nemico: numeri, stato e che cosa decide di fare a ogni passo. Il corpo che si vede è un'altra cosa.

const NEAR: float = 0.9
const WINDUP: float = 0.5
const WINDUP_BOSS: float = 0.42
const GIVE_UP: float = 2.5
const PACK_DUNGEON: float = 4.5
const PACK_OUTSIDE: float = 3.2
const PARRY: float = 0.18
const PARRY_BOSS: float = 0.12
const PARRY_REST: float = 1.6
const SLOWED: float = 0.45
const SHOT_SPEED: float = 7.0
const SHOT_LIFE: float = 1.6
## Quanto si tengono lontani fra loro. Nell'originale potevano stare uno dentro l'altro.
const ELBOW_ROOM: float = 0.62

var kind: String = ""
var title: String = ""
var at := Vector2.ZERO
var facing := Vector2.DOWN
var radius: float = 0.35
var life: int = 1
var life_max: int = 1
var attack: float = 0.0
var xp: float = 0.0
## Caselle al secondo.
var speed: float = 0.0
var reach: float = 1.0
## Secondi fra un colpo e l'altro.
var pause: float = 1.0
var sight: float = 6.0
var element: StringName = &""
var is_ranged: bool = false
var is_boss: bool = false
var is_champion: bool = false
## L'altra specie di una chimera dei dungeon, o niente.
var blend: String = ""
var boss: BossMind
## Fermo e innocuo: chi si è arreso, chi aspetta la fine di una scena.
var is_passive: bool = false
var has_surrendered: bool = false
var is_alert: bool = false
## Ha già chiamato i compagni, o è stato chiamato da uno di loro.
var has_called: bool = false
var pause_rest: float = 0.0
var parry_rest: float = 0.0
var is_moving: bool = false
var velocity := Vector2.ZERO

var stunned_until: float = -1.0
var slowed_until: float = -1.0
var slow_factor: float = SLOWED
var broken_until: float = -1.0
var bleeding_until: float = -1.0
var bleed_damage: int = 0
var _bleed_clock: float = 0.0
## Fuoco o veleno addosso.
var scorched_until: float = -1.0
var scorch_damage: int = 0
var scorch_kind: StringName = &""
var _scorch_clock: float = 0.0
var wet_until: float = -1.0
## La spinta che sta scorrendo.
var push := Vector2.ZERO
var push_start: int = 0
var push_done: float = 1.0
## Il fotogramma in cui ha cominciato a preparare il colpo, -1 se non ne prepara.
var winding_since: int = -1
var _winding_attack: float = 0.0
var _way: PackedVector2Array = []
var _way_until: float = -1.0
var _way_rest: float = -1.0
var _stuck: float = 0.0


static func of_kind(which: String) -> Foe:
	var entry: Dictionary = GameTables.table("nemici", "E")[which]
	var foe := Foe.new()
	foe.kind = which
	foe.title = entry["n"]
	foe.life = roundi(entry["hp"] as float)
	foe.life_max = foe.life
	foe.attack = entry["at"]
	foe.xp = entry["xp"]
	foe.speed = entry["sp"]
	foe.reach = entry["r"]
	foe.pause = entry["cd"]
	foe.pause_rest = foe.pause
	foe.sight = entry["ag"]
	foe.is_ranged = entry.has("rng")
	foe.element = Elements.of_foe(foe.title + " " + which, entry.get("rng", "") as String)
	foe.is_boss = entry.has("boss")
	if foe.is_boss:
		foe.radius = 0.75
		foe.boss = BossMind.new(foe, entry)
	return foe


func make_champion() -> void:
	is_champion = true
	life = roundi(life * 1.9)
	life_max = life
	attack *= 1.3
	speed *= 1.1
	pause *= 0.92
	xp *= 2.5


## Metà di una specie e metà di un'altra: più vita e più esperienza, stesso attacco.
func make_chimera(other: String) -> void:
	blend = other
	life = roundi(life * 1.3)
	life_max = life
	xp = roundf(xp * 1.5)


func is_winding() -> bool:
	return winding_since >= 0


func windup_length() -> float:
	return WINDUP_BOSS if is_boss else WINDUP


## Fin dove arriva il colpo che sta preparando: è il raggio del cerchio rosso.
func strike_radius() -> float:
	return reach * 1.05 + 0.3


func is_stunned(now: float) -> bool:
	return stunned_until > now or (boss != null and boss.is_dazed(now))


## Un passo della sua testa: vede, insegue, colpisce.
func think(battle: Battle, delta: float) -> void:
	pause_rest -= delta
	parry_rest -= delta
	is_moving = false
	var before: Vector2 = at
	if not is_passive and not battle.hero.is_down:
		_act(battle, delta)
	velocity = (at - before) / delta
	if is_moving and velocity.length_squared() > 0.01:
		facing = velocity.normalized()


func _act(battle: Battle, delta: float) -> void:
	var hero: Vector2 = battle.hero.at
	var away: float = at.distance_to(hero)
	if away >= sight and not is_alert:
		return
	var was_alert: bool = is_alert
	is_alert = away < sight * GIVE_UP
	if not is_alert:
		return
	if not was_alert or not has_called:
		_call_pack(battle)
	if boss != null:
		boss.watch(battle, delta, away)
		if boss.is_charging():
			return
	if is_stunned(battle.now()):
		pause_rest = maxf(pause_rest, 0.05)
		return
	if is_winding():
		return
	if away > reach * NEAR:
		_chase(battle, hero, away, delta)
		return
	facing = (hero - at).normalized() if away > 0.0 else facing
	if pause_rest <= 0.0:
		pause_rest = pause
		if is_ranged:
			battle.shoot(self, facing * SHOT_SPEED, SHOT_LIFE, attack)
		else:
			_winding_attack = attack
			winding_since = battle.frame
			battle.tell(&"windup", self).radius = strike_radius()


func _call_pack(battle: Battle) -> void:
	if has_called:
		return
	has_called = true
	battle.tell(&"alert", self)
	var call: float = PACK_DUNGEON if battle.is_dungeon else PACK_OUTSIDE
	for other: Foe in battle.foes:
		if other != self and not other.is_alert and other.at.distance_to(at) < call:
			other.is_alert = true
			other.has_called = true
			battle.tell(&"alert", other)


func _chase(battle: Battle, goal: Vector2, away: float, delta: float) -> void:
	is_moving = true
	var step: float = speed * delta * (slow_factor if slowed_until > battle.now() else 1.0)
	if not _way.is_empty() and _way_until > battle.now():
		var next: Vector2 = _way[0]
		var left: float = at.distance_to(next)
		if left < 0.25:
			_way.remove_at(0)
		else:
			at = battle.grid.slide(at, (next - at) / left * minf(step, left))
		if goal.distance_to(at) < 1.2:
			_way.clear()
		return
	var before: Vector2 = at
	at = battle.grid.slide(at, (goal - at) / away * step)
	if before.distance_to(at) >= step * 0.55:
		_stuck = 0.0
		return
	_stuck += delta
	if _stuck > 0.3 and battle.now() >= _way_rest:
		_stuck = 0.0
		_way_rest = battle.now() + 0.8
		_way = battle.grid.path(Vector2i(at), Vector2i(goal))
		_way_until = battle.now() + 9.0


## Lo spinge via scivolando, in 0,17 secondi.
func shove(amount: Vector2, frame: int) -> void:
	push = amount
	push_start = frame
	push_done = 0.0


## Quello che gli capita addosso: spinta, sangue, spazio dai compagni.
func suffer(battle: Battle, delta: float) -> void:
	if push_done < 1.0:
		var k: float = clampf((battle.frame - push_start) * Battle.STEP / 0.17, 0.0, 1.0)
		var done: float = 1.0 - (1.0 - k) * (1.0 - k)
		at = battle.grid.slide(at, push * (done - push_done))
		push_done = done
	if bleeding_until >= battle.now():
		_bleed_clock += delta
		if _bleed_clock >= 0.5:
			_bleed_clock = 0.0
			battle.hurt_foe(self, bleed_damage, false, false, &"bleed")
	if scorched_until >= battle.now():
		_scorch_clock += delta
		if _scorch_clock >= 0.5:
			_scorch_clock = 0.0
			battle.hurt_foe(self, scorch_damage, false, false, scorch_kind)


func bleed(seconds: float, damage: int, now: float) -> void:
	bleeding_until = now + seconds
	bleed_damage = damage
	_bleed_clock = 0.0


func scorch(until: float, damage: int, what: StringName) -> void:
	scorched_until = until
	scorch_damage = damage
	scorch_kind = what


## La fine del colpo annunciato: chi è ancora dentro il cerchio lo prende.
func resolve_windup(battle: Battle) -> void:
	if not is_winding():
		return
	if is_stunned(battle.now()) or is_passive:
		winding_since = -1
		battle.tell(&"interrupted", self)
		return
	if (battle.frame - winding_since) * Battle.STEP <= windup_length() + 1e-9:
		return
	winding_since = -1
	battle.foe_strikes(self, _winding_attack)
