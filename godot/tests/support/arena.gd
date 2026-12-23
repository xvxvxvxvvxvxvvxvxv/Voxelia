class_name Arena
extends RefCounted
## Una battaglia in una stanza vuota, per provare le regole senza scene: un passo alla volta, con i dadi truccati e tutto quello che
## succede scritto in [member log].

const MIDDLE := Vector2(20.5, 20.5)

var dice := LoadedDice.new()
var battle: Battle
var hero: HeroFighter
var sheet: HeroSheet
var log: Array[BattleEvent] = []


## Livello 1 con un'arma di valore 94: attacco 100.
func _init(weapon: StringName = &"swd", power: int = 94, side: int = 48) -> void:
	sheet = HeroSheet.new()
	sheet.wear_starting_gear()
	var blade: GearItem = sheet.backpack.worn[GearItem.WEAPON]
	blade.type = weapon
	blade.base = power
	battle = Battle.new(TileGrid.filled(side, TileGrid.Tile.FLOOR), sheet, MIDDLE, dice)
	hero = battle.hero
	hero.facing = Vector2.RIGHT
	battle.happened.connect(log.append)


## Un bersaglio che non fa niente e non muore.
func dummy(distance: float, degrees: float = 0.0, is_boss: bool = false) -> Foe:
	var foe := Foe.new()
	foe.kind = "prova"
	foe.at = hero.at + Vector2.from_angle(deg_to_rad(degrees)) * distance
	foe.life = 100000
	foe.life_max = 100000
	foe.is_boss = is_boss
	foe.radius = 0.75 if is_boss else 0.35
	foe.is_passive = true
	foe.parry_rest = 1e9
	battle.add_foe(foe)
	return foe


## Un nemico vero, con i numeri dell'originale.
func foe(kind: String, distance: float, attack: float = 10.0) -> Foe:
	var made: Foe = Foe.of_kind(kind)
	made.at = hero.at + Vector2(distance, 0.0)
	made.attack = attack
	made.life = 100000
	made.life_max = 100000
	battle.add_foe(made)
	return made


func run(frames: int) -> void:
	for i: int in frames:
		battle.step()


## Fa passi finché non succede qualcosa di quel tipo; restituisce quanti, o -1.
func until(kind: StringName, limit: int = 600) -> int:
	var before: int = count(kind)
	for i: int in limit:
		battle.step()
		if count(kind) > before:
			return i + 1
	return -1


func of(kind: StringName) -> Array[BattleEvent]:
	return log.filter(func(event: BattleEvent) -> bool: return event.kind == kind)


func count(kind: StringName) -> int:
	return of(kind).size()


func amounts(kind: StringName) -> Array:
	return of(kind).map(func(event: BattleEvent) -> int: return event.amount)


## Un caso misurato sul gioco originale, dai file di tests/data/regole.
static func measured(system: String) -> Dictionary:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/data/regole/%s.json" % system))
	var cases: Dictionary = {}
	for one: Dictionary in source["casi"]:
		cases[one["n"] as int if one.has("n") else one["id"]] = one["atteso"]
	return cases
