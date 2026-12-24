extends TestCase
## Nemici e boss, confrontati con i casi misurati sul gioco originale (docs/regole/nemici.md, §9).

var cases: Dictionary = Arena.measured("nemici")


func _case(id: String) -> Dictionary:
	return cases[id]


func _setting(zone: String, level: int = 1, stage: int = 1, difficulty: int = 1) -> FoeSetting:
	return FoeSetting.new(zone, level, stage, difficulty)


func test_livello_della_zona() -> void:
	for entry: Array in [["livello-zona", 1], ["livello-zona-10", 10]]:
		var wanted: Dictionary = _case(entry[0] as String)
		for zone: String in wanted:
			assert_eq(float(_setting(zone, entry[1] as int).level), wanted[zone], zone)


## I dati sono stati estratti con un eroe di livello 1: il livello scritto in ogni zona è quello che deve uscire.
func test_livello_di_ogni_zona() -> void:
	for file: String in DirAccess.get_files_at(ZoneData.FOLDER):
		var zone: String = file.get_basename()
		assert_eq(float(_setting(zone).level), ZoneData.from_file(zone).definition["lv"], zone)
	assert_eq(_setting("cuore80", 40).level, 20, "un posto di livello fisso non insegue l'eroe")


func test_livello_di_ogni_dungeon() -> void:
	var table: Dictionary = GameTables.table("dungeon", "DG")
	for id: String in table:
		var start: int = roundi(table[id]["lv"] as float)
		assert_eq(_setting(id + "@1").level, start + 2, id)
		assert_eq(FoeSetting.new(id + "@2", 1, 1, 1, 2).level, start + 9, id + " alla terza corsa")


func _numbers(kind: String, setting: FoeSetting) -> Array:
	var foe: Foe = setting.make(kind)
	return [float(foe.life_max), snappedf(foe.attack, 0.001), snappedf(foe.xp, 0.001)]


func test_vita_attacco_ed_esperienza() -> void:
	for entry: Array in [["goblin-foresta-st0", "goblin", _setting("forest", 1, 0)], ["goblin-foresta-st1", "goblin", _setting("forest")],
			["slime-incubo", "slime", _setting("forest", 1, 1, 3)], ["arciere-tana", "arciere", _setting("tana@1")]]:
		var wanted: Dictionary = _case(entry[0] as String)
		var got: Array = _numbers(entry[1] as String, entry[2] as FoeSetting)
		assert_eq(got[0], wanted["vita"], entry[0] as String)
		assert_almost_eq(got[1] as float, wanted["attacco"] as float, 0.001, entry[0] as String)
		if wanted.has("xp"):
			assert_almost_eq(got[2] as float, wanted["xp"] as float, 0.001, entry[0] as String)
	var names: Array[String] = ["facile", "normale", "difficile", "incubo"]
	for i: int in 4:
		var wanted: Array = _case("re-goblin")[names[i]]
		var got: Array = _numbers("re_goblin", _setting("tana@2", 1, 1, i))
		assert_eq(got[0], wanted[0], names[i])
		assert_almost_eq(got[1] as float, wanted[1] as float, 0.001, names[i])
	for stage: int in 2:
		var wanted: Array = _case("troll")["st%d" % stage]
		var got: Array = _numbers("troll", _setting("forest", 1, stage))
		assert_eq(got[0], wanted[0])
		assert_almost_eq(got[1] as float, wanted[1] as float, 0.001)


func test_campione() -> void:
	var foe: Foe = _setting("tana@1").make("goblin")
	foe.make_champion()
	var wanted: Dictionary = _case("campione")
	assert_eq(float(foe.life_max), wanted["vita"])
	assert_almost_eq(foe.attack, wanted["attacco"] as float, 0.001)
	assert_almost_eq(foe.xp, wanted["xp"] as float, 0.001)
	assert_almost_eq(foe.speed, wanted["velocita"] as float, 0.001)
	assert_almost_eq(foe.pause, wanted["ricarica"] as float, 0.001)


func _alarm(distance: float, wall: bool = false) -> bool:
	var arena := Arena.new()
	var goblin: Foe = arena.foe("goblin", distance)
	goblin.sight = 7.56
	if wall:
		for y: int in 48:
			arena.battle.grid.put(23, y, TileGrid.Tile.WALL)
	arena.run(1)
	return goblin.is_alert


func test_vista() -> void:
	assert_eq([_alarm(7.5), _alarm(7.6)], _case("vista-goblin")["allarme"])
	assert_eq(_alarm(5.0, true), _case("muro")["allarme"])


func test_abbandono() -> void:
	var got: Array = []
	for distance: float in [18.85, 19.1]:
		var arena := Arena.new()
		var goblin: Foe = arena.foe("goblin", distance)
		goblin.sight = 7.56
		goblin.is_alert = true
		arena.run(1)
		got.append(goblin.is_alert)
	assert_eq(got, _case("abbandono")["allarme"])


func test_branco() -> void:
	for entry: Array in [["foresta", false, [0.0, 3.0, 3.3, 6.0]], ["tana", true, [0.0, 4.4, 4.6]]]:
		var arena := Arena.new()
		arena.battle.is_dungeon = entry[1]
		var got: Array[Foe] = []
		for away: float in entry[2]:
			var goblin: Foe = arena.foe("goblin", 7.0)
			goblin.at.x += away if away > 0.0 else 0.0
			goblin.sight = 7.01
			got.append(goblin)
		arena.run(1)
		assert_eq(got.map(func(foe: Foe) -> bool: return foe.is_alert), _case("branco")[entry[0]], entry[0] as String)


func test_velocita() -> void:
	for kind: String in _case("velocita"):
		var arena := Arena.new()
		var foe: Foe = arena.foe(kind, 5.0)
		arena.run(60)
		assert_almost_eq(5.0 - foe.at.distance_to(arena.hero.at), _case("velocita")[kind] as float, 0.03, kind)


func test_avviso_e_ritmo() -> void:
	for kind: String in _case("avviso"):
		var arena := Arena.new()
		arena.sheet.life = 100000
		var foe: Foe = arena.foe(kind, 0.8)
		if foe.boss != null:
			foe.boss.is_quiet = true
		arena.until(&"windup")
		var got: Array = [arena.until(&"hero_hurt") / 60.0, 0.0]
		got[1] = arena.until(&"hero_hurt") / 60.0
		var wanted: Array = _case("avviso")[kind]
		assert_almost_eq(got[0] as float, wanted[0] as float, 0.001, kind + ", avviso")
		assert_almost_eq(got[1] as float, wanted[1] as float, 0.001, kind + ", fra due colpi")


func test_portata() -> void:
	for kind: String in _case("portata"):
		for key: String in ["preso", "mancato"]:
			var arena := Arena.new()
			var foe: Foe = arena.foe(kind, 0.8)
			if foe.boss != null:
				foe.boss.is_quiet = true
			arena.until(&"windup")
			arena.hero.at = foe.at + Vector2.LEFT * (_case("portata")[kind][key] as float)
			arena.run(32)
			assert_eq(arena.count(&"hero_hurt"), 1 if key == "preso" else 0, "%s %s" % [kind, key])


func test_schivata_perfetta() -> void:
	var got: Array = []
	for before: float in [0.05, 0.15, 0.25, 0.29, 0.35, 0.45]:
		var arena := Arena.new()
		arena.foe("goblin", 0.9)
		arena.until(&"windup")
		arena.run(31 - floori(before * 60.0 + 0.001) - 1)
		arena.hero.walk = Vector2.LEFT
		arena.hero.press_dodge()
		arena.run(35)
		got.append(arena.count(&"perfect_dodge") == 1)
		assert_eq(arena.sheet.life, 75)
	assert_eq(got, _case("schivata-perfetta")["perfetta"])


func test_danno_all_eroe() -> void:
	for armor: int in [0, 10, 30]:
		var dice := SeededRandom.new(armor + 1)
		var low: int = 1000
		var high: int = 0
		for i: int in 4000:
			var hurt: int = CombatRules.taken(20.0, armor, dice)
			low = mini(low, hurt)
			high = maxi(high, hurt)
		assert_eq([float(low), float(high)], _case("danno-eroe")["difesa%d" % armor])


func test_quanto_spesso_parano() -> void:
	for is_boss: bool in [false, true]:
		var arena := Arena.new()
		arena.battle.dice = SeededRandom.new(99)
		var foe: Foe = arena.dummy(1.0, 0.0, is_boss)
		foe.life = 100000000
		foe.life_max = 100000000
		var parried: int = 0
		for i: int in 4000:
			foe.parry_rest = 0.0
			if arena.battle.hurt_foe(foe, 100, false, true) == 20:
				parried += 1
		assert_almost_eq(parried / 4000.0, 0.12 if is_boss else 0.18, 0.02)


func test_primo_danno_da_sette_caselle() -> void:
	for kind: String in _case("primo-danno"):
		var arena := Arena.new()
		arena.sheet.life = 100000
		var foe: Foe = arena.foe(kind, 7.0)
		foe.sight = 20.0
		assert_almost_eq(arena.until(&"hero_hurt") / 60.0, _case("primo-danno")[kind] as float, 0.035, kind)


func test_boss_soglie() -> void:
	for percent: String in _case("boss-soglie"):
		var arena := Arena.new()
		var boss: Foe = arena.foe("re_goblin", 4.0, 5.0)
		boss.life_max = 1000
		boss.life = int(percent.trim_suffix("%")) * 10
		arena.run(1)
		var wanted: Dictionary = _case("boss-soglie")[percent]
		assert_eq(float(arena.battle.foes.size() - 1), wanted["goblin_chiamati"], percent)
		assert_almost_eq(boss.speed, wanted["velocita"] as float, 0.001, percent)
		assert_almost_eq(boss.pause, wanted["ricarica"] as float, 0.001, percent)


func test_boss_prime_mosse() -> void:
	var arena := Arena.new()
	arena.sheet.life = 10000000
	arena.foe("re_goblin", 4.0)
	var slams: Array = []
	var cores: Array = []
	var moves: Array = []
	for frame: int in range(1, 1100):
		var before: int = arena.log.size()
		arena.battle.step()
		for event: BattleEvent in arena.log.slice(before):
			match event.kind:
				&"mark":
					if event.what == "slam":
						slams.append(frame / 60.0)
				&"core_open":
					cores.append(frame / 60.0)
				&"boss_move":
					moves.append([event.what, frame / 60.0])
	var wanted: Dictionary = _case("boss-fase1")
	for i: int in 3:
		assert_almost_eq(slams[i] as float, wanted["schianto"][i] as float, 0.05, "schianto %d" % i)
	assert_eq(moves[0][0], "charge", "si parte dalla seconda voce")
	# nell'originale partiva anche a metà di un colpo, e andava persa: qui aspetta che finisca
	var late: float = (moves[0][1] as float) - (wanted["carica1"] as float)
	assert_true(late >= -0.05 and late <= Foe.WINDUP_BOSS + 0.05, "la Carica parte a %s" % moves[0][1])
	assert_eq(moves[1][0], "summon")
	assert_almost_eq(cores[0] as float, wanted["nucleo"][0] as float, 0.05)
	assert_almost_eq((cores[1] as float) - (cores[0] as float), 12.0, 0.05, "fra 11 e 13 secondi: con il dado a metà, 12")


func test_nucleo() -> void:
	var arena := Arena.new()
	var boss: Foe = arena.dummy(1.0, 0.0, true)
	boss.boss.core_until = 5.0
	var got: Array = []
	for i: int in 5:
		got.append(float(arena.battle.hurt_foe(boss, 10, false, true)))
	assert_eq(got, _case("nucleo")["danni"])
	assert_almost_eq(boss.boss.dazed_until, _case("nucleo")["durata"] as float, 0.001)


## Nell'originale colpire chi si è arreso dava essenze all'infinito.
func test_re_goblin_si_arrende() -> void:
	var arena := Arena.new()
	var king: Foe = arena.foe("re_goblin", 1.0)
	king.life = 10
	arena.battle.hurt_foe(king, 500, false, true)
	arena.run(10)
	assert_eq(king.life, _case("resa")["vita"] as int)
	assert_true(king.has_surrendered)
	assert_eq(arena.count(&"surrender"), 1)
	assert_eq(arena.battle.hurt_foe(king, 500, false, true), 0, "chi si è arreso non si può più colpire")
	assert_eq(arena.count(&"foe_died"), 0)
	arena.battle.settle(king)
	arena.run(1)
	assert_eq(arena.count(&"foe_died"), 1)


## Difetto dell'originale: la Carica partiva mentre il boss preparava un colpo, e restava inchiodato.
func test_la_carica_non_parte_a_meta_di_un_colpo() -> void:
	var arena := Arena.new()
	arena.sheet.life = 10000000
	var king: Foe = arena.foe("re_goblin", 1.0)
	for i: int in 900:
		arena.battle.step()
		if king.is_winding() and king.boss.is_charging():
			fail("carica e colpo insieme al passo %d" % i)
			return
	assert_true(arena.of(&"boss_move").any(func(event: BattleEvent) -> bool: return event.what == "charge"))


## Chi è già a tiro non cammina: deve girarsi lo stesso, anche mentre aspetta di colpire.
func test_a_tiro_guarda_l_eroe() -> void:
	var arena := Arena.new()
	var wolf: Foe = arena.foe("lupo", 0.9)
	wolf.facing = Vector2.RIGHT
	wolf.pause_rest = 5.0
	arena.run(3)
	assert_almost_eq(wolf.facing.x, -1.0, 0.01, "guarda verso l'eroe")
	arena.hero.at = wolf.at + Vector2(0.0, 0.9)
	arena.run(1)
	assert_almost_eq(wolf.facing.y, 1.0, 0.01, "e lo segue se gli gira attorno")


## Mentre prepara il colpo la direzione è decisa.
func test_mentre_carica_non_si_gira() -> void:
	var arena := Arena.new()
	var goblin: Foe = arena.foe("goblin", 0.9)
	assert_true(arena.until(&"windup") > 0)
	arena.hero.at = goblin.at + Vector2(0.0, 0.9)
	arena.run(2)
	assert_almost_eq(goblin.facing.x, -1.0, 0.01)
