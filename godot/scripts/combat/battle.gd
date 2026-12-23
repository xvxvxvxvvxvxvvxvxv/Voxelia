class_name Battle
extends RefCounted
## Lo scontro fra l'eroe e i nemici di una zona, in caselle e a passi fissi di un sessantesimo di secondo. Solo regole: non sa di
## scene, tasti e suoni. Quello che succede lo racconta con [signal happened].

signal happened(event: BattleEvent)

const STEP: float = 1.0 / 60.0
const SHOT_HIT: float = 0.45


## Una freccia o una scintilla nemica.
class Shot extends RefCounted:
	var owner: Foe
	var at: Vector2
	var velocity: Vector2
	var left: float
	var damage: float


## Un cerchio a terra che scoppia fra poco.
class GroundMark extends RefCounted:
	var at: Vector2
	var radius: float
	var left: float
	var total: float
	var damage: float
	var what: String


var grid: TileGrid
var sheet: HeroSheet
var hero: HeroFighter
var foes: Array[Foe] = []
var shots: Array[Shot] = []
var marks: Array[GroundMark] = []
var dice: SeededRandom
var frame: int = 0
var is_dungeon: bool = false
## Quanto sono forti i rinforzi che arrivano a metà scontro.
var setting: FoeSetting
var _untold: Array[BattleEvent] = []


func _init(ground: TileGrid, hero_sheet: HeroSheet, where: Vector2, luck: SeededRandom) -> void:
	grid = ground
	sheet = hero_sheet
	dice = luck
	hero = HeroFighter.new(self, hero_sheet, where)


## In secondi, contati a passi interi: così due secondi sono sempre 120 passi.
func now() -> float:
	return frame * STEP


func add_foe(foe: Foe) -> void:
	if foe.is_boss and foe.boss == null:
		foe.boss = BossMind.new(foe, {})
	foes.append(foe)


func step() -> void:
	frame += 1
	hero.move(STEP)
	for foe: Foe in foes.duplicate():
		foe.think(self, STEP)
	_spread_out()
	_fly_shots()
	_burn_marks()
	for foe: Foe in foes.duplicate():
		foe.suffer(self, STEP)
	hero.act(STEP)
	for foe: Foe in foes.duplicate():
		foe.resolve_windup(self)
	flush()


# --- raccontare

## Un fatto che riguarda un nemico, o l'eroe con [code]null[/code]. Chi lo chiama lo può completare: parte alla fine del passo.
func tell(kind: StringName, foe: Foe) -> BattleEvent:
	var event := BattleEvent.new(kind, foe)
	if foe == null:
		event.at = hero.at
	_untold.append(event)
	return event


func say(kind: StringName, at: Vector2, direction: Vector2 = Vector2.ZERO) -> BattleEvent:
	var event: BattleEvent = tell(kind, null)
	event.at = at
	event.direction = direction
	return event


## Racconta quello che è successo finora.
func flush() -> void:
	while not _untold.is_empty():
		var telling: Array[BattleEvent] = _untold
		_untold = []
		for event: BattleEvent in telling:
			happened.emit(event)


## Il fermo immagine di un colpo a segno, con lo strattone della visuale.
func freeze(seconds: float, direction: Vector2, is_strong: bool) -> void:
	var event: BattleEvent = say(&"slow", hero.at, direction)
	event.scale = 0.04
	event.seconds = seconds
	event.is_strong = is_strong


# --- chi c'è intorno

## I nemici che si possono colpire, dal più vicino, al massimo [param count].
func nearest_foes(from: Vector2, within: float, count: int, except: Array[Foe] = []) -> Array[Foe]:
	var near: Array[Foe] = foes.filter(func(foe: Foe) -> bool:
		return not foe.has_surrendered and foe.at.distance_to(from) < within and not foe in except)
	near.sort_custom(func(a: Foe, b: Foe) -> bool: return a.at.distance_squared_to(from) < b.at.distance_squared_to(from))
	return near.slice(0, count)


# --- danni

## Un danno a un nemico, nell'ordine dell'originale: elemento, nucleo, corazza spezzata, immunità, parata. Restituisce quello che resta.
## [param is_direct] è un colpo dell'eroe; sangue e fuoco non si parano e non fanno maestria.
func hurt_foe(foe: Foe, damage: int, is_critical: bool, is_direct: bool, source: StringName = &"", direction: Vector2 = Vector2.ZERO, is_strong: bool = false) -> int:
	if foe.has_surrendered or not foe in foes:
		return 0
	var weapon: GearItem = sheet.backpack.worn.get(GearItem.WEAPON)
	if is_direct and weapon != null:
		var factor: float = Elements.factor(weapon.element, foe.element)
		if factor != 1.0:
			damage = maxi(1, roundi(damage * factor))
	if foe.boss != null and foe.boss.is_immune(now()):
		tell(&"immune", foe)
		return 0
	if foe.boss != null:
		if foe.boss.is_core_open(now()):
			damage *= 2
			foe.boss.core_struck(self)
		elif foe.boss.is_dazed(now()):
			damage = roundi(damage * 1.5)
	if foe.broken_until > now():
		damage = roundi(damage * CombatRules.BROKEN)
	if is_direct:
		if weapon != null and weapon.practice():
			tell(&"mastery", null).amount = weapon.mastery
		if foe.parry_rest <= 0.0 and dice.next() <= (Foe.PARRY_BOSS if foe.is_boss else Foe.PARRY):
			foe.parry_rest = Foe.PARRY_REST
			damage = roundi(damage * CombatRules.PARRIED)
			tell(&"parry", foe)
	foe.life -= damage
	foe.is_alert = true
	var event: BattleEvent = tell(&"bleed" if source == &"bleed" else &"hit", foe)
	event.amount = damage
	event.is_critical = is_critical
	event.is_strong = is_strong
	event.direction = direction
	event.what = source
	if foe.life <= 0:
		_fell(foe)
	elif is_direct and weapon != null and weapon.element != &"" and dice.chance(Elements.chance(weapon.element_level)):
		Elements.strike(self, foe, weapon.element, weapon.element_level, damage)
	return damage


func _fell(foe: Foe) -> void:
	foe.life = 0
	foe.winding_since = -1
	if foe.kind in BossMind.SURRENDERS:
		foe.life = 1
		foe.has_surrendered = true
		foe.is_passive = true
		tell(&"surrender", foe)
		return
	foes.erase(foe)
	tell(&"foe_died", foe)


## Chiude i conti con chi si è arreso, risparmiato o no.
func settle(foe: Foe) -> void:
	if not foe.has_surrendered or not foe in foes:
		return
	foes.erase(foe)
	tell(&"foe_died", foe)


func foe_strikes(foe: Foe, attack: float) -> void:
	tell(&"strike", foe)
	if hero.dodged_perfectly(foe):
		hero.counter = HeroFighter.COUNTER_TIME
		hero.set_rival(foe)
		tell(&"perfect_dodge", foe).at = hero.at
		var event: BattleEvent = say(&"slow", hero.at)
		event.scale = 0.3
		event.seconds = 0.5
	elif foe.at.distance_to(hero.at) > foe.strike_radius():
		tell(&"whiff", foe)
	else:
		hero.set_rival(foe)
		hurt_hero(attack, foe)


func hurt_hero(attack: float, foe: Foe = null) -> void:
	if hero.is_down:
		return
	if hero.untouchable > 0.0:
		hero.sure_critical = 3.0
		tell(&"dodged", null)
		return
	var damage: int = CombatRules.taken(attack, sheet.defense(), dice)
	sheet.life = maxi(0, sheet.life - damage)
	var event: BattleEvent = tell(&"hero_hurt", null)
	event.amount = damage
	event.foe = foe
	event.direction = (hero.at - foe.at).normalized() if foe != null else Vector2.ZERO
	if sheet.life <= 0:
		hero.is_down = true
		tell(&"hero_died", null)


# --- cose che volano e cose che scoppiano

func shoot(foe: Foe, velocity: Vector2, seconds: float, damage: float) -> void:
	var shot := Shot.new()
	shot.owner = foe
	shot.at = foe.at
	shot.velocity = velocity
	shot.left = seconds
	shot.damage = damage
	shots.append(shot)
	tell(&"shot", foe).direction = velocity


func mark(where: Vector2, radius: float, seconds: float, damage: float, what: String) -> void:
	var made := GroundMark.new()
	made.at = where
	made.radius = radius
	made.left = seconds
	made.total = seconds
	made.damage = damage
	made.what = what
	marks.append(made)
	var event: BattleEvent = say(&"mark", where)
	event.what = what
	event.radius = radius
	event.seconds = seconds


func _fly_shots() -> void:
	for shot: Shot in shots.duplicate():
		shot.left -= STEP
		shot.at += shot.velocity * STEP
		if not grid.is_free(shot.at):
			shot.left = 0.0
		elif shot.at.distance_to(hero.at) < SHOT_HIT and not hero.is_down:
			shot.left = 0.0
			hurt_hero(shot.damage, shot.owner)
		if shot.left <= 0.0:
			say(&"shot_end", shot.at)
			shots.erase(shot)


func _burn_marks() -> void:
	for made: GroundMark in marks.duplicate():
		made.left -= STEP
		if made.left > 0.0:
			continue
		marks.erase(made)
		var event: BattleEvent = say(&"mark_burst", made.at)
		event.what = made.what
		event.radius = made.radius
		if made.at.distance_to(hero.at) < made.radius:
			hurt_hero(made.damage)


## Chi insegue si fa largo fra i compagni, piano: nell'originale finivano tutti nello stesso punto.
func _spread_out() -> void:
	var awake: Array[Foe] = foes.filter(func(foe: Foe) -> bool: return foe.is_alert and not foe.is_passive and not foe.is_winding())
	for i: int in awake.size():
		for j: int in range(i + 1, awake.size()):
			var apart: Vector2 = awake[j].at - awake[i].at
			var room: float = Foe.ELBOW_ROOM + (awake[i].radius + awake[j].radius - 0.7)
			var away: float = apart.length()
			if away >= room:
				continue
			var nudge: Vector2 = (apart / away if away > 0.001 else Vector2.from_angle(i * 2.4)) * minf(1.3 * STEP, (room - away) * 0.5)
			if not awake[i].is_boss:
				awake[i].at = grid.slide(awake[i].at, -nudge)
			if not awake[j].is_boss:
				awake[j].at = grid.slide(awake[j].at, nudge)
