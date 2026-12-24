class_name SampleJourney
extends RefCounted
## Una partita d'esempio per foto e prove, fatta succedere passando dalle regole vere: niente campi scritti a mano.


## Atto I a metà del primo capitolo: si dà la caccia ai predoni della strada, con quattro missioni in corso.
static func on_the_road() -> Journey:
	var journey := _begun()
	var dice := SeededRandom.new(4)
	for i: int in 4:
		journey.slain("goblin", "forest", dice)
	for i: int in 3:
		journey.slain("lupo", "forest", dice)
	return journey


## Dopo la Tana: un frammento, due pagine, qualche segreto, Grugnak risparmiato.
static func after_the_lair() -> Journey:
	var journey := on_the_road()
	var dice := SeededRandom.new(5)
	journey.slain("goblin", "forest", dice)
	journey.slain("arciere", "forest", dice)
	journey.heard("marcus")
	journey.entered("tana@1")
	journey.read_page("tana1")
	journey.read_page("tana2")
	journey.judge("tana", true)
	journey.finish_dungeon("tana")
	journey.take_shard("tana")
	for secret: String in ["c1", "c13", "e4", "c6"]:
		journey.find_secret(secret)
	journey.answer_dilemma("2026-06-15", true)
	journey.answer_dilemma("2026-06-16", true)
	journey.answer_dilemma("2026-06-17", false)
	journey.clock_minutes = WorldClock.DAY * 4 + 18 * 60 + 40
	journey.playtime = 3 * 3600 + 25 * 60
	return journey


static func _begun() -> Journey:
	var journey := Journey.new(HeroSheet.sample())
	journey.hero_name = "Elira"
	journey.look = HeroLook.clean({"hs": 2, "hc": 3, "ca": 1})
	journey.swear()
	journey.heard("ciambellano")
	journey.heard("marcus")
	journey.entered("forest")
	for one: Array in [["marcus", "c1"], ["tommaso", "t1"], ["mira", "m1"], ["gilda", "g2"]]:
		journey.accept_quest(one[0] as String, one[1] as String)
	journey.quests.talked("gatto")
	journey.playtime = 5400.0
	return journey


## La mappa di una zona con dentro tutto quello che la partita ci metterebbe: passaggi, abitanti al loro posto con i segni della storia, nemici.
static func map_of(zone_id: String, journey: Journey) -> ZoneMap:
	var is_open := func(lock: StringName) -> bool: return journey.story.can_enter(str(lock)) if lock == &"tana" else false
	if "@" in zone_id:
		var plan: DungeonFloor = DungeonGenerator.new(DungeonData.from_tables(zone_id.get_slice("@", 0))).generate(zone_id.get_slice("@", 1).to_int(), 0)
		var cave: ZoneMap = ZoneMap.of_floor(plan)
		cave.show_passages(ZoneLinks.of_floor(plan), is_open)
		var things: Array[ZoneMap.Mark] = []
		for chest: Vector2i in plan.chests:
			things.append(ZoneMap.Mark.new(ZoneMap.CHEST, Vector2(chest) + Vector2(0.5, 0.5), "Forziere"))
		if plan.lore != null:
			things.append(ZoneMap.Mark.new(ZoneMap.STAR, Vector2(plan.lore.cell) + Vector2(0.5, 0.5), "Pagina di diario"))
		cave.show_things(things)
		var setting := FoeSetting.new(zone_id, journey.hero.level, 0, 1)
		var foes: Array[Foe] = []
		for who: DungeonFloor.Placement in plan.enemies + ([plan.boss] if plan.boss != null else []):
			foes.append(_foe(setting, who.id, Vector2(who.cell) + Vector2(0.5, 0.5)))
		cave.show_foes(foes)
		return cave
	var zone: ZoneData = ZoneData.from_file(zone_id)
	var map := ZoneMap.new(zone)
	map.show_passages(ZoneLinks.of_zone(zone), is_open)
	var people := Population.new(zone, journey.clock, SeededRandom.new(1))
	people.arrange()
	map.show_residents(people, signs(people, journey))
	var setting := FoeSetting.new(zone_id, journey.hero.level, 0, 1)
	var foes: Array[Foe] = []
	var herbs: Array[ZoneMap.Mark] = []
	for who: ZoneData.Entity in zone.entities:
		if who.kind == ZoneData.ENEMY:
			foes.append(_foe(setting, who.enemy, who.at))
		elif who.kind == "ch":
			herbs.append(ZoneMap.Mark.new(ZoneMap.CHEST, who.at, "Forziere"))
		elif who.kind == "res":
			herbs.append(ZoneMap.Mark.new(ZoneMap.HARVEST, who.at, who.title))
	map.show_foes(foes)
	map.show_things(herbs)
	return map


static func signs(people: Population, journey: Journey) -> Dictionary[StringName, String]:
	var found: Dictionary[StringName, String] = {}
	for who: Resident in people.present:
		var mark: StringName = StoryMarks.of(journey, str(who.id))
		if mark != StoryMarks.NONE:
			found[who.id] = str(mark)
	return found


static func _foe(setting: FoeSetting, kind: String, at: Vector2) -> Foe:
	var foe: Foe = setting.make(kind)
	foe.at = at
	return foe
