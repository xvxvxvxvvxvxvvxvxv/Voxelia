class_name BossMind
extends RefCounted
## Quello che un boss ha in più: fasi, furia, mosse in lista, Schianto e nucleo scoperto (docs/regole/nemici.md, §3).
## Due differenze volute dall'originale: la Carica si annuncia, e non parte mai a metà di un colpo.

const PHASE_MOVES: Array[Array] = [[], ["rain", "charge"], ["nova", "charge", "rain"]]
const PHASE_HASTE: Array[float] = [1.0, 0.85, 0.68]
## Chi, a vita finita, si arrende invece di morire.
const SURRENDERS: Array[String] = ["re_goblin"]
const CORE_OPEN: float = 3.0
const DAZED: float = 3.0
const HITS_TO_DAZE: int = 4
const CHARGE_WARNING: float = 0.42
const CHARGE_SPEED: float = 10.0
const TOO_FAR: float = 14.0

var phase: int = 1
var is_enraged: bool = false
var is_desperate: bool = false
var core_until: float = -1.0
var dazed_until: float = -1.0
var immune_until: float = -1.0
## Per le prove: nessuna mossa speciale.
var is_quiet: bool = false
var has_been_seen: bool = false
var charge_direction := Vector2.ZERO
var _foe: Foe
var _moves: Array = []
var _summons: String = ""
var _slams: bool = false
var _slam_rest: float = 4.0
var _move_rest: float = 4.0
var _turn: int = 0
var _core_at: float = -1.0
var _core_hits: int = 0
var _charge_warning: float = 0.0
var _charge_left: float = 0.0
var _charge_struck: bool = false


func _init(foe: Foe, entry: Dictionary) -> void:
	_foe = foe
	_summons = entry.get("sum", "")
	_slams = entry.has("slam")
	_moves = GameTables.table("nemici", "BAB").get(foe.kind, ["nova", "slam2"])


func is_core_open(now: float) -> bool:
	return core_until > now


func is_dazed(now: float) -> bool:
	return dazed_until > now


func is_immune(now: float) -> bool:
	return immune_until > now


## Vero da quando annuncia la Carica a quando si ferma.
func is_charging() -> bool:
	return _charge_warning > 0.0 or _charge_left > 0.0


## Un colpo sul nucleo scoperto: al quarto resta stordito.
func core_struck(battle: Battle) -> void:
	_core_hits += 1
	if _core_hits < HITS_TO_DAZE:
		return
	core_until = -1.0
	_core_hits = 0
	dazed_until = battle.now() + DAZED
	_charge_warning = 0.0
	_charge_left = 0.0
	battle.tell(&"dazed", _foe).seconds = DAZED


func watch(battle: Battle, delta: float, away: float) -> void:
	if not has_been_seen:
		has_been_seen = true
		battle.tell(&"boss_seen", _foe)
	if is_quiet:
		return
	_change(battle)
	_open_core(battle)
	_slam_rest -= delta
	if is_dazed(battle.now()):
		_move_rest = maxf(_move_rest, 0.4)
		return
	if _slams and _slam_rest <= 0.0 and away < 5.0:
		_slam_rest = 5.0 if is_enraged else 7.0
		battle.mark(_foe.at, 2.6, 1.1, _foe.attack * 1.5, "slam")
	if _charge(battle, delta):
		return
	if away > TOO_FAR:
		return
	_move_rest -= delta
	if _move_rest <= 0.0 and not _foe.is_winding():
		_make_move(battle, away)


func _change(battle: Battle) -> void:
	var part: float = _foe.life / float(_foe.life_max)
	var wanted: int = 1 if part > 0.66 else 2 if part > 0.33 else 3
	if not is_enraged and part < 0.5:
		is_enraged = true
		_foe.speed *= 1.3
		_foe.pause *= 0.7
		battle.tell(&"enraged", _foe)
		_summon(battle, 3, 1.7)
	if wanted > phase:
		phase = wanted
		immune_until = battle.now() + 1.4
		_move_rest = maxf(_move_rest, 1.6)
		core_until = -1.0
		dazed_until = -1.0
		_core_hits = 0
		battle.tell(&"phase", _foe).amount = phase
		if phase == 3 and battle.foes.size() < 16:
			_summon(battle, 2, 2.0)
	if not is_desperate and part <= 0.25:
		is_desperate = true
		_foe.speed *= 1.12
		_foe.pause *= 0.85
		_move_rest = minf(_move_rest, 1.2)


func _open_core(battle: Battle) -> void:
	var now: float = battle.now()
	if _core_at < 0.0:
		_core_at = now + 4.0
	if is_core_open(now) or is_dazed(now) or is_immune(now) or now < _core_at:
		return
	core_until = now + CORE_OPEN
	_core_at = now + CORE_OPEN + 8.0 + battle.dice.next() * 2.0
	_core_hits = 0
	battle.tell(&"core_open", _foe).seconds = CORE_OPEN


func _charge(battle: Battle, delta: float) -> bool:
	if _charge_warning > 0.0:
		_charge_warning -= delta
		return true
	if _charge_left <= 0.0:
		return false
	_charge_left -= delta
	_foe.is_moving = true
	_foe.at = battle.grid.slide(_foe.at, charge_direction * CHARGE_SPEED * delta)
	if not _charge_struck and _foe.at.distance_to(battle.hero.at) < 1.3:
		_charge_struck = true
		battle.hurt_hero(_foe.attack * 1.4, _foe)
	return true


func _make_move(battle: Battle, away: float) -> void:
	var list: Array = _moves + PHASE_MOVES[phase - 1]
	_turn += 1
	var move: String = list[_turn % list.size()]
	_move_rest = ((3.1 if is_desperate else 3.8 if is_enraged else 5.4) + 1.1 * battle.dice.next()) * PHASE_HASTE[phase - 1]
	var hero: Vector2 = battle.hero.at
	battle.tell(&"boss_move", _foe).what = move.get_slice(":", 0)
	match move.get_slice(":", 0):
		"charge":
			charge_direction = (hero - _foe.at).normalized() if away > 0.0 else _foe.facing
			_foe.facing = charge_direction
			_charge_warning = CHARGE_WARNING
			_charge_left = minf(0.7, away / CHARGE_SPEED + 0.15)
			_charge_struck = false
			var warned: BattleEvent = battle.tell(&"charge_warning", _foe)
			warned.direction = charge_direction
			warned.radius = _charge_left * CHARGE_SPEED
			warned.seconds = CHARGE_WARNING
		"slam2":
			for i: int in 3:
				battle.mark(_foe.at.lerp(hero, i * 0.5), 2.0, 1.0 + i * 0.25, _foe.attack * 1.3, "quake")
		"rain":
			for i: int in 8 if is_enraged else 5:
				var where: Vector2 = hero + Vector2(battle.dice.next() - 0.5, battle.dice.next() - 0.5) * 6.0
				battle.mark(where, 1.3, 1.0 + battle.dice.next() * 0.8, _foe.attack, "rain")
			battle.mark(hero, 1.3, 1.2, _foe.attack, "rain")
		"nova":
			var count: int = 16 if is_enraged else 12
			for i: int in count:
				battle.shoot(_foe, Vector2.from_angle(i * TAU / count) * 6.0, 2.0, _foe.attack * 0.8)
		"summon":
			if battle.foes.size() <= 18:
				_summon(battle, 3, 1.8)


func _summon(battle: Battle, count: int, away: float) -> void:
	if _summons == "":
		return
	for i: int in count:
		var cell: Vector2i = battle.grid.free_near(Vector2i(_foe.at + Vector2.from_angle(i * 2.1) * away))
		if cell.x < 0:
			continue
		var helper: Foe = battle.setting.make(_summons) if battle.setting != null else Foe.of_kind(_summons)
		helper.at = Vector2(cell) + Vector2(0.5, 0.5)
		helper.is_alert = true
		helper.has_called = true
		battle.add_foe(helper)
		battle.tell(&"summoned", helper)
