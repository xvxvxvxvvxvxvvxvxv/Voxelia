class_name FoeSetting
extends RefCounted
## Quanto sono forti i nemici di un posto: livello della zona, tappa della storia, difficoltà, corse già fatte.
## Le formule sono in docs/regole/nemici.md, §1.

const DUNGEON_MARK: String = "@"
const LEVELS_PER_RUN: int = 3
## Come cominciano i nomi dei posti di livello fisso, che non inseguono l'eroe: Cuore della Corona, campi di battaglia, Torre, cava.
const FIXED: Array[String] = ["cuore80", "bat_", "torre", "cava43"]
const CHAMPIONS_OUTSIDE: float = 0.04

var zone: String
var level: int
var hero_level: int
var stage: int
var difficulty: int
var run: int
var floor_number: int = 0
var is_dungeon: bool = false
## Le maledizioni accettate sulla soglia: valgono per tutti, anche per chi viene chiamato dopo.
var curses: Array[StringName] = []


func _init(where: String, hero: int, story_stage: int, difficult: int, dungeon_run: int = 0) -> void:
	zone = where
	hero_level = hero
	stage = story_stage
	difficulty = difficult
	run = dungeon_run
	is_dungeon = DUNGEON_MARK in where
	floor_number = where.get_slice(DUNGEON_MARK, 1).to_int() if is_dungeon else 0
	level = _level_for(hero)


func _level_for(hero: int) -> int:
	var start: int = ZoneData.start_level(zone)
	if is_dungeon:
		var table: Dictionary = GameTables.table("dungeon", "DG")[zone.get_slice(DUNGEON_MARK, 0)]
		start = roundi(table["lv"] as float) + LEVELS_PER_RUN * run + floor_number - 1
	elif start == 0 or FIXED.any(zone.begins_with):
		return start
	var base: int = start + 2
	return roundi(base + (hero - base) * 0.6) if hero > base else base


func make(kind: String) -> Foe:
	var foe: Foe = Foe.of_kind(kind)
	var rules: Dictionary = (GameTables.list("combattimento", "DFS") as Array)[difficulty]
	var hard: Dictionary = (GameTables.list("combattimento", "HARD") as Array)[difficulty]
	var boss: float = 1.0 if foe.is_boss else 0.0
	var tough: float = hard["hp"] if is_dungeon else 1.0 + ((hard["hp"] as float) - 1.0) * 0.75
	var fierce: float = hard["at"] if is_dungeon else 1.0 + ((hard["at"] as float) - 1.0) * 0.75
	var life: int = roundi(foe.life * (1.0 + 0.15 * level) * (1.0 + 0.07 * stage + boss * 0.06 * stage) * (rules["hp"] as float))
	foe.life = roundi(life * tough * (1.15 if foe.is_boss else 1.0))
	foe.life_max = foe.life
	foe.attack = foe.attack * (1.0 + 0.1 * level) * (rules["dm"] as float) * (1.0 + 0.05 * stage + boss * 0.04 * stage) * fierce
	foe.xp *= 1.0 + 0.3 * level
	foe.sight *= 1.15 if is_dungeon else 1.08
	if Curse.SWIFT in curses:
		foe.speed *= 1.3
		foe.pause *= 0.85
		foe.pause_rest = foe.pause
	if Curse.FURY in curses:
		foe.attack *= 1.3
	return foe


## Quanto è probabile che un nemico nasca Campione.
func champion_chance(is_boss_floor: bool) -> float:
	var chance: float = minf(0.2, 0.08 + 0.025 * run + (0.02 if is_boss_floor else 0.0)) if is_dungeon else CHAMPIONS_OUTSIDE
	return minf(0.32, chance + minf(0.12, maxf(0.0, hero_level - 5) * 0.004))


## Sempre lo stesso per lo stesso posto: chi rientra ritrova gli stessi Campioni.
func is_champion(kind: String, number: int, is_boss_floor: bool) -> bool:
	return (SeededRandom.hash_text("%s|%d|%d|%s" % [zone, run, number, kind]) % 1000) / 1000.0 < champion_chance(is_boss_floor)


func most_champions(is_boss_floor: bool) -> int:
	return 2 + floori(hero_level / 10.0) + (1 if is_boss_floor else 0)
