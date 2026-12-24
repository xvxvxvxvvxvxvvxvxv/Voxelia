extends TestCase
## Una visita a una zona: premi, bauli, leve, falò, terra smossa, resa e caduta, con gli stessi numeri misurati sul gioco originale.

var cases: Dictionary = Arena.measured("nemici")
var log: Array[OutingEvent] = []
## L'ora vera delle prove, in secondi.
var clock: float = 1000.0


func before_each() -> void:
	log.clear()
	clock = 1000.0


func _visit() -> Outing.Visit:
	var visit := Outing.Visit.new()
	visit.today = "2026-06-15"
	visit.clock = func() -> float: return clock
	return visit


func _enter(zone: String, from: String = "", sheet: HeroSheet = null, visit: Outing.Visit = null) -> Outing:
	if visit == null:
		visit = _visit()
	visit.from = from
	var outing := Outing.new(zone, sheet if sheet != null else HeroSheet.newborn(), visit)
	outing.happened.connect(log.append)
	return outing


func _count(kind: StringName) -> int:
	return _of(kind).size()


func _of(kind: StringName) -> Array[OutingEvent]:
	return log.filter(func(event: OutingEvent) -> bool: return event.kind == kind)


func _run(outing: Outing, seconds: float) -> void:
	for i: int in roundi(seconds * 60.0):
		outing.step()


## Usa una cosa dopo esserci andato accanto con un salto.
func _use(outing: Outing, thing: ZoneThing) -> void:
	outing.hero.at = thing.at
	assert_true(outing.interact(thing) == thing, "si usa %s" % thing.kind)


## Una zona senza nemici, per provare le cose con calma.
func _calm(zone: String, from: String = "", sheet: HeroSheet = null, visit: Outing.Visit = null) -> Outing:
	var outing: Outing = _enter(zone, from, sheet, visit)
	outing.battle.foes.clear()
	return outing


# --- le frasi

func test_le_frasi_si_traducono() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	var ours: Translation = load("res://i18n/ui.en.po")
	var missing: Array[String] = []
	for kind: StringName in OutingEvent.WORDS:
		var key: String = OutingEvent.WORDS[kind]
		if key != "{0}" and english.get_message(key).is_empty() and ours.get_message(key).is_empty():
			missing.append(key)
	for title: String in ["Forziere", "Leva antica", "Pagina di diario", "Frammento della Corona", "Uscita: {0}", "Sali al piano {0}", "Terra smossa"]:
		if english.get_message(title).is_empty():
			missing.append(title)
	for curse: Curse in Curse.all():
		if english.get_message(curse.title).is_empty() or english.get_message(curse.text).is_empty():
			missing.append(curse.title)
	assert_empty(missing)


func test_una_frase_con_i_valori_dentro() -> void:
	var event := OutingEvent.new(&"chest", Vector2.ZERO)
	event.text = "prova {0} e {1}"
	event.values = [12, "xyz"]
	assert_eq(event.message(), "prova 12 e xyz")
	assert_eq(OutingEvent.new(&"xp", Vector2.ZERO).message(), "")


# --- a portata

func test_raggio() -> void:
	var outing: Outing = _calm("in_house1")
	outing.things.clear()
	outing.things.append(ZoneThing.person("marcus", "Marcus", Vector2(20.5, 20.5)))
	var got: Array = []
	for away: float in [1.6, 1.69, 1.7, 1.75]:
		outing.hero.at = Vector2(20.5 + away, 20.5)
		got.append(outing.nearest_thing() != null)
	assert_eq(got, [true, true, false, false])
	assert_true(outing.interact() == null, "troppo lontano")
	outing.hero.at = Vector2(21.5, 20.5)
	outing.interact()
	assert_eq([_count(&"talk"), log[0].what], [1, "marcus"])


func test_vince_il_piu_vicino() -> void:
	var outing: Outing = _calm("in_house1")
	for entry: Array in [[1.4, 1.2, ZoneThing.CHEST], [1.2, 1.4, ZoneThing.NPC]]:
		outing.things.clear()
		outing.things.append(ZoneThing.person("marcus", "Marcus", outing.hero.at + Vector2(entry[0] as float, 0)))
		outing.things.append(ZoneThing.new(ZoneThing.CHEST, outing.hero.at - Vector2(entry[1] as float, 0), "Forziere"))
		assert_eq(outing.nearest_thing().kind, entry[2])


# --- passaggi

func test_la_tana_e_chiusa_finche_la_storia_non_lo_dice() -> void:
	var outing: Outing = _calm("forest")
	var den: ZoneThing = outing.of_kind(ZoneThing.PORTAL).filter(func(way: ZoneThing) -> bool: return way.to == "tana@1")[0]
	outing.can_enter = func(_zone: String) -> bool: return false
	_use(outing, den)
	assert_eq([_count(&"closed"), _count(&"portal"), log[0].to], [1, 0, "tana@1"])
	outing.can_enter = func(zone: String) -> bool: return zone == "tana@1"
	_use(outing, den)
	assert_eq([_count(&"portal"), _of(&"portal")[0].to], [1, "tana@1"])


# --- nemici

func test_un_nemico_lascia_il_suo() -> void:
	for is_night: bool in [false, true]:
		log.clear()
		var outing: Outing = _enter("forest")
		outing.is_night = is_night
		var goblin: Foe = outing.battle.foes.filter(func(foe: Foe) -> bool: return foe.kind == "goblin" and not foe.is_champion)[0]
		var before: int = outing.sheet.gold
		outing.battle.hurt_foe(goblin, 100000, false, false)
		outing.step()
		assert_eq([_count(&"foe_slain"), _of(&"xp")[0].amount], [1, 23 if is_night else 19])
		assert_eq(outing.sheet.gold - before, _of(&"gold")[0].amount)
		assert_eq(outing.of_kind(ZoneThing.DROP).size(), _count(&"dropped"))


func test_di_notte_nei_dungeon_non_cambia_niente() -> void:
	var got: Array = []
	for is_night: bool in [false, true]:
		log.clear()
		var outing: Outing = _enter("tana@1")
		outing.is_night = is_night
		outing.battle.hurt_foe(outing.battle.foes[-1], 100000, false, false)
		outing.step()
		got.append(_of(&"xp")[0].amount)
	assert_eq(got[0], got[1])


func test_salire_di_livello() -> void:
	var outing: Outing = _enter("forest")
	outing.battle.hurt_foe(outing.battle.foes[0], 100000, false, false)
	outing.step()
	assert_eq([_count(&"boss_slain"), _count(&"level_up"), _of(&"level_up")[0].amount], [1, 1, outing.sheet.level])
	assert_true(outing.sheet.level > 1 and outing.sheet.life == outing.sheet.life_max())
	assert_true(_of(&"dropped").any(func(event: OutingEvent) -> bool: return event.item.name == "Clava del Troll"))
	assert_false(outing.is_cleared, "il Troll non è la fine di un dungeon")
	assert_true(outing.essences[&"terra"] >= 4)


func test_rientrando_i_nemici_tornano() -> void:
	var visit: Outing.Visit = _visit()
	var sheet: HeroSheet = HeroSheet.newborn()
	var outing: Outing = _enter("tana@1", "forest", sheet, visit)
	var got: Array = [float(outing.battle.foes.size())]
	for i: int in 5:
		outing.battle.hurt_foe(outing.battle.foes[0], 100000, false, false)
	outing.step()
	got.append(float(outing.battle.foes.size()))
	got.append(float(_enter("tana@1", "forest", sheet, visit).battle.foes.size()))
	assert_eq(got, cases["rientro"]["nemici"])
	var forest: Outing = _enter("forest", "", sheet, visit)
	forest._drop(forest.loot.gear(3), forest.hero.at)
	var on_ground: Array = [float(forest.of_kind(ZoneThing.DROP).size())]
	forest.battle.hurt_foe(forest.battle.foes[0], 100000, false, false)
	forest = _enter("forest", "", sheet, visit)
	on_ground.append(float(forest.of_kind(ZoneThing.DROP).size()))
	assert_eq(on_ground, cases["rientro"]["oggetti_a_terra"])
	assert_eq(forest.battle.foes[0].kind == "troll", cases["rientro"]["troll_ricompare"])


# --- bauli e oggetti

func test_un_baule() -> void:
	var outing: Outing = _calm("tana@1")
	var chest: ZoneThing = outing.of_kind(ZoneThing.CHEST)[0]
	_use(outing, chest)
	assert_eq([_count(&"chest"), outing.sheet.gold], [1, 30 + _of(&"chest")[0].amount])
	assert_true(_count(&"dropped") in [1, 2])
	assert_true(outing.interact(chest) == null, "si apre una volta sola")
	for drop: ZoneThing in outing.of_kind(ZoneThing.DROP):
		assert_true(outing.battle.grid.is_free(drop.at) and drop.at.distance_to(chest.at) < 2.5)


func test_raccogliere_e_zaino_pieno() -> void:
	var outing: Outing = _calm("tana@1")
	var bag: Backpack = outing.sheet.backpack
	var changes: Array[int] = [0]
	bag.changed.connect(func() -> void: changes[0] += 1)
	outing._drop(outing.loot.gear(4), outing.hero.at)
	var drop: ZoneThing = outing.of_kind(ZoneThing.DROP)[0]
	while not bag.is_full():
		bag.items.append(outing.loot.gear(1))
	_use(outing, drop)
	assert_eq([_count(&"backpack_full"), _count(&"picked_up"), outing.of_kind(ZoneThing.DROP).size(), changes[0]], [1, 0, 1, 0])
	assert_eq(_of(&"backpack_full")[0].values.slice(0, 2), [bag.capacity, bag.capacity])
	bag.items.pop_back()
	_use(outing, drop)
	assert_eq([_count(&"picked_up"), outing.of_kind(ZoneThing.DROP).size(), changes[0]], [1, 0, 1])
	assert_true(bag.items[-1] == drop.item)


func test_quello_che_si_butta_resta_dieci_minuti() -> void:
	var visit: Outing.Visit = _visit()
	var outing: Outing = _calm("forest", "", null, visit)
	var bag: Backpack = outing.sheet.backpack
	var item: GearItem = outing.loot.gear(3)
	assert_false(outing.throw_away(item), "non è nello zaino")
	bag.items.append(item)
	item.locked = true
	assert_false(outing.throw_away(item), "è bloccato")
	item.locked = false
	item.arena = true
	assert_false(outing.throw_away(item), "è vinto nell'arena")
	item.arena = false
	assert_true(outing.throw_away(item) and bag.items.is_empty())
	assert_eq(_count(&"dropped"), 1)
	clock += 599.0
	visit.memory = Outing.Memory.from_data(JSON.parse_string(JSON.stringify(visit.memory.to_data())))
	outing = _calm("forest", "", outing.sheet, visit)
	assert_eq(outing.of_kind(ZoneThing.DROP).map(func(drop: ZoneThing) -> String: return drop.item.name), [item.name], "c'è ancora, anche dopo un salvataggio")
	assert_eq(_calm("tana@1", "", outing.sheet, visit).of_kind(ZoneThing.DROP).size(), 0, "ma non altrove")
	_use(outing, outing.of_kind(ZoneThing.DROP)[0])
	assert_eq(_calm("forest", "", outing.sheet, visit).of_kind(ZoneThing.DROP).size(), 0, "raccolto una volta")
	outing.throw_away(bag.items[0])
	clock += 601.0
	assert_eq(_calm("forest", "", outing.sheet, visit).of_kind(ZoneThing.DROP).size(), 0, "dopo dieci minuti è sparito")


func test_il_forziere_di_una_casa_torna() -> void:
	var visit: Outing.Visit = _visit()
	var outing: Outing = _enter("in_house1", "", null, visit)
	_use(outing, outing.of_kind(ZoneThing.CHEST)[0])
	clock += 590.0
	assert_eq(_enter("in_house1", "", null, visit).of_kind(ZoneThing.CHEST).size(), 0)
	clock += 20.0
	assert_eq(_enter("in_house1", "", null, visit).of_kind(ZoneThing.CHEST).size(), 1)


# --- erbe, pagine, terra smossa

func test_le_erbe_ricrescono() -> void:
	var outing: Outing = _calm("forest")
	var herb: ZoneThing = outing.of_kind(ZoneThing.HERB)[0]
	_use(outing, herb)
	assert_eq([_count(&"gathered"), log[0].what, outing.gathered[&"lunare"]], [1, "lunare", 1])
	assert_true(outing.interact(herb) == null)
	_run(outing, 74.9)
	assert_eq(_count(&"herb_back"), 0)
	_run(outing, 0.2)
	assert_eq(_count(&"herb_back"), 1)
	_use(outing, herb)
	assert_eq(outing.gathered[&"lunare"], 2)


func test_una_pagina_di_diario() -> void:
	var outing: Outing = _calm("tana@1")
	_use(outing, outing.of_kind(ZoneThing.LORE)[0])
	assert_eq([_count(&"lore"), log[0].what, outing.of_kind(ZoneThing.LORE).size()], [1, "tana1", 0])
	assert_true(log[0].body.length() > 40)


func test_scavare() -> void:
	var visit: Outing.Visit = _visit()
	var outing: Outing = _calm("forest", "", null, visit)
	var spot: ZoneThing = outing.of_kind(ZoneThing.DIG)[0]
	spot.roll = 0.364
	outing.hero.at = spot.at + Vector2(0.4, 0)
	outing.step()
	assert_eq(_count(&"dig_near"), 1)
	_use(outing, spot)
	assert_eq(_count(&"digging"), 1)
	_run(outing, 0.6)
	assert_eq([outing.sheet.potions, _count(&"dug_potion")], [3, 0])
	_run(outing, 0.05)
	assert_eq([outing.sheet.potions, _count(&"dug_potion"), outing.of_kind(ZoneThing.DIG).size()], [4, 1, 2])
	assert_eq(_calm("forest", "", null, visit).of_kind(ZoneThing.DIG).size(), 2, "resta scavata tutto il giorno")
	visit.today = "2026-06-16"
	assert_eq(_calm("forest", "", null, visit).of_kind(ZoneThing.DIG).size(), 3)
	assert_empty(visit.memory.dug)


func test_un_tesoro_sepolto_si_ritrova() -> void:
	var visit: Outing.Visit = _visit()
	var outing: Outing = _calm("forest", "", null, visit)
	var spot: ZoneThing = outing.of_kind(ZoneThing.DIG)[1]
	spot.roll = 0.1
	_use(outing, spot)
	_run(outing, 0.7)
	assert_eq([_count(&"dug_treasure"), _of(&"dug_treasure")[0].item.rarity], [1, 3])
	assert_eq(_calm("forest", "", null, visit).of_kind(ZoneThing.DROP).size(), 1)


# --- leve

func _levers(waiting: float, visit: Outing.Visit = null) -> Outing:
	var outing: Outing = _enter("tana@1", "forest", null, visit)
	outing.battle.foes.clear()
	_use(outing, outing.of_kind(ZoneThing.LEVER)[0])
	assert_eq(outing.battle.foes.map(func(foe: Foe) -> String: return foe.kind), cases["leve"]["guardiani"])
	assert_true(outing.battle.foes.all(func(foe: Foe) -> bool: return foe.is_alert and outing.battle.grid.is_free(foe.at)))
	outing.battle.foes.clear()
	_run(outing, waiting)
	_use(outing, outing.of_kind(ZoneThing.LEVER)[1])
	outing.battle.foes.clear()
	outing.step()
	return outing


func test_le_due_leve_insieme_aprono_la_grata() -> void:
	var outing: Outing = _levers(17.0)
	assert_eq([_count(&"gate_open") == 1, _count(&"guardians")], [cases["leve"]["grata_aperta"], 2])
	assert_eq([_count(&"gate_hint"), _count(&"lever_back")], [1, 0])
	_use(outing, outing.of_kind(ZoneThing.LEVER)[0])
	assert_eq(_count(&"lever_done"), 1)
	_use(outing, outing.of_kind(ZoneThing.PORTAL)[1])
	assert_eq(_of(&"portal")[0].to, "tana@2")


func test_troppo_tardi_e_poi_si_riprova() -> void:
	var visit: Outing.Visit = _visit()
	var outing: Outing = _levers(18.1, visit)
	assert_eq([_count(&"gate_open"), _count(&"lever_back")], [0, 1])
	var stairs: ZoneThing = outing.of_kind(ZoneThing.PORTAL)[1]
	_use(outing, stairs)
	assert_eq([_count(&"sealed"), _count(&"portal")], [1, 0])
	_use(outing, outing.of_kind(ZoneThing.LEVER)[1])
	assert_eq(_count(&"lever_down"), 1)
	_use(outing, outing.of_kind(ZoneThing.LEVER)[0])
	outing.step()
	assert_eq(_count(&"gate_open"), 1)
	outing = _calm("tana@1", "forest", null, visit)
	assert_false(outing.of_kind(ZoneThing.PORTAL)[1].is_sealed, "al rientro resta aperta")
	visit.run = 1
	assert_true(_calm("tana@1", "forest", null, visit).of_kind(ZoneThing.PORTAL)[1].is_sealed, "ma non nel dungeon rigenerato")


func test_non_escono_guardiani_se_ce_ne_sono_gia_tanti() -> void:
	var outing: Outing = _enter("tana@1")
	while outing.battle.foes.size() < 39:
		outing.battle.add_foe(outing.setting.make("ratto"))
	_use(outing, outing.of_kind(ZoneThing.LEVER)[0])
	assert_eq([outing.battle.foes.size(), _of(&"guardians")[0].amount], [40, 1])


# --- falò

func test_il_falo() -> void:
	var got: Array = []
	for away: float in [1.5, 1.85, 1.95, 2.2]:
		var outing: Outing = _calm("tana@1")
		(outing.sheet.backpack.worn[GearItem.WEAPON] as GearItem).life = 25
		outing.sheet.life = 10
		outing.hero.at = outing.campfires[0] + Vector2(0, away)
		_run(outing, 1.0)
		got.append(outing.sheet.life - 10)
	assert_eq(got, [3, 3, 0, 0])
	assert_eq(_count(&"resting"), 2)


func test_il_falo_non_scalda_chi_e_inseguito() -> void:
	var outing: Outing = _calm("tana@1")
	outing.sheet.life = 10
	outing.hero.at = outing.campfires[0] + Vector2(0, 1.0)
	var foe: Foe = outing.setting.make("ratto")
	foe.at = outing.hero.at + Vector2(0, 5)
	foe.is_passive = true
	foe.is_alert = true
	outing.battle.add_foe(foe)
	_run(outing, 1.0)
	assert_eq(outing.sheet.life, 10)
	foe.is_alert = false
	_run(outing, 2.0)
	assert_true(outing.sheet.life > 10)


# --- la resa

func _beat_king(visit: Outing.Visit) -> Outing:
	var sheet: HeroSheet = HeroSheet.newborn()
	sheet.level = 8
	sheet.life = sheet.life_max()
	var outing: Outing = _enter("tana@2", "tana@1", sheet, visit)
	var king: Foe = outing.battle.foes[0]
	outing.battle.foes.assign([king])
	outing.hero.at = king.at + Vector2(-1.5, 0)
	outing.battle.hurt_foe(king, 100000, false, false)
	return outing


func test_grugnak_si_arrende() -> void:
	for is_mercy: bool in [true, false]:
		log.clear()
		var outing: Outing = _beat_king(_visit())
		var king: Foe = outing.battle.foes[0]
		outing.step()
		outing.spare()
		assert_eq([float(king.life), _count(&"yielded"), _count(&"ask_fate"), _count(&"spared")], [cases["resa"]["vita"], 1, 0, 0], "prima della domanda non si sceglie")
		_run(outing, cases["resa"]["finestra_aperta_a"] as float)
		assert_eq([_count(&"ask_fate"), _count(&"xp"), outing.is_cleared], [1, 0, false])
		_use(outing, outing.of_kind(ZoneThing.FATE)[0])
		assert_eq(_count(&"ask_fate"), 2, "chi ha chiuso la domanda la riapre")
		if is_mercy:
			outing.spare()
		else:
			outing.finish()
		outing.finish()
		assert_eq([_count(&"spared"), _count(&"finished")], [1, 0] if is_mercy else [0, 1], "si sceglie una volta")
		assert_eq((_of(&"spared") + _of(&"finished"))[0].amount, 1 if is_mercy else -1)
		assert_eq(float(_of(&"xp")[0].amount), cases["resa"]["xp"])
		assert_true(outing.is_cleared and outing.yielded == null and outing.battle.foes.is_empty())
		assert_eq([_count(&"cleared"), float(_of(&"cleared")[0].amount), _of(&"cleared")[0].what], [1, cases["resa"]["corsa"], "tana"])
		assert_eq(outing.of_kind(ZoneThing.SHARD).size() == 1, cases["resa"]["frammento"])
		var rich: Array[ZoneThing] = outing.of_kind(ZoneThing.CHEST).filter(func(chest: ZoneThing) -> bool: return chest.is_rich)
		assert_eq(rich.size() == 1, cases["resa"]["baule_ricco"])
		var axes: Array[OutingEvent] = _of(&"dropped").filter(func(event: OutingEvent) -> bool: return event.item.name == "Mannaia di Grugnak")
		assert_eq([axes.size(), float(axes[0].item.base)], [1, cases["resa"]["mannaia"]])
		assert_eq(outing.of_kind(ZoneThing.FATE).size(), 0)


func test_dopo_la_vittoria() -> void:
	var visit: Outing.Visit = _visit()
	var outing: Outing = _beat_king(visit)
	_run(outing, 0.7)
	outing.spare()
	var exit: ZoneThing = outing.of_kind(ZoneThing.PORTAL)[-1]
	assert_eq([exit.is_exit, exit.to], [true, "forest"])
	assert_true(exit.at.distance_to(outing.hero.at) >= 3.0 and outing.battle.grid.path(Vector2i(outing.hero.at), exit.cell()).size() > 0)
	for thing: ZoneThing in outing.things:
		assert_true(thing == exit or thing.at.distance_to(exit.at) >= Outing.REACH, "l'uscita non sta sul bottino")
	_use(outing, exit)
	assert_eq([_count(&"ask_leave"), _count(&"portal"), _of(&"ask_leave")[0].what], [1, 0, "shard"])
	assert_eq(_of(&"ask_leave")[0].amount, outing.of_kind(ZoneThing.DROP).size() + 1)
	_use(outing, outing.of_kind(ZoneThing.SHARD)[0])
	assert_eq([_count(&"shard"), _of(&"shard")[0].what, _of(&"shard")[0].body.is_empty()], [1, "tana", false])
	outing.leave_by(exit)
	assert_eq(_of(&"portal")[0].to, "forest")
	log.clear()
	visit.shards = ["tana"]
	visit.run = 1
	outing = _beat_king(visit)
	_run(outing, 0.7)
	outing.finish()
	assert_eq([outing.of_kind(ZoneThing.SHARD).size(), _of(&"cleared")[0].amount], [0, 2], "il frammento si trova una volta sola")


# --- la caduta

func test_la_morte() -> void:
	var names: Array[String] = ["facile", "normale", "difficile"]
	for difficulty: int in names.size():
		log.clear()
		var sheet: HeroSheet = HeroSheet.newborn()
		sheet.gold = 1000
		sheet.difficulty = difficulty
		var outing: Outing = _enter("forest", "", sheet)
		outing.wake()
		assert_eq(log.size(), 0, "chi è in piedi non si risveglia")
		outing.hero.untouchable = 0.0
		for i: int in 3:
			outing.battle.hurt_hero(100000.0)
			outing.step()
		assert_eq([_count(&"hero_fell"), outing.is_over, sheet.gold], [1, true, 1000], "si racconta una volta sola")
		assert_eq(float(1000 - _of(&"hero_fell")[0].amount), cases["morte"][names[difficulty]])
		assert_true(outing.interact() == null)
		outing.wake()
		outing.wake()
		assert_eq([float(sheet.gold), sheet.life, _count(&"portal"), _of(&"portal")[0].to], [cases["morte"][names[difficulty]], sheet.life_max(), 1, cases["morte"]["zona"]])
		assert_eq(_enter("town", "", sheet).hero.at, Vector2(35.5, 43.5))


func test_con_incubo_e_la_fine() -> void:
	var sheet: HeroSheet = HeroSheet.newborn()
	sheet.difficulty = 3
	var outing: Outing = _enter("forest", "", sheet)
	outing.battle.hurt_hero(100000.0)
	outing.step()
	assert_eq(_of(&"hero_fell")[0].what, "final")


# --- maledizioni

func test_maledizioni() -> void:
	assert_eq(Curse.all().map(func(curse: Curse) -> StringName: return curse.id), [Curse.SWIFT, Curse.FURY, Curse.HORDE, Curse.THIRST])
	var plain: Outing = _enter("tana@1")
	var visit: Outing.Visit = _visit()
	visit.curses = [Curse.SWIFT, Curse.FURY, Curse.HORDE, Curse.THIRST]
	var cursed: Outing = _enter("tana@1", "", null, visit)
	assert_eq([plain.battle.foes.size(), cursed.battle.foes.size()], [22, 33])
	var before: Foe = plain.setting.make("goblin")
	var after: Foe = cursed.setting.make("goblin")
	assert_almost_eq(after.speed / before.speed, 1.3, 0.001)
	assert_almost_eq(after.attack / before.attack, 1.3, 0.001)
	assert_almost_eq(after.pause / before.pause, 0.85, 0.001)
	cursed.battle.foes.clear()
	cursed.sheet.life = 10
	cursed.hero.drink()
	cursed.step()
	assert_eq([_count(&"parched"), cursed.sheet.life, cursed.sheet.potions], [1, 10, 3])
	_use(cursed, cursed.of_kind(ZoneThing.CHEST)[0])
	assert_true(_of(&"chest")[0].amount > 0)


## Quello che chiede la storia durante il racconto non si perde e non si ripete.
func test_si_puo_rispondere_mentre_si_ascolta() -> void:
	var outing: Outing = _beat_king(_visit())
	outing.happened.connect(func(event: OutingEvent) -> void:
		if event.kind == &"ask_fate":
			outing.spare())
	_run(outing, 0.7)
	assert_eq([_count(&"ask_fate"), _count(&"spared"), _count(&"cleared")], [1, 1, 1])


## Dal portale che si apre dopo Grugnak (ultimo piano) si esce accanto alla Tana, e i nemici non nascono addosso all'eroe.
func test_uscendo_dal_portale_del_boss_non_c_e_nessuno_addosso() -> void:
	var forest: ZoneData = ZoneData.from_file("forest")
	var there: Vector2 = ZoneLinks.of_zone(forest).arrival("tana@2")
	for luck: int in 40:
		var visit: Outing.Visit = _visit()
		visit.from = "tana@2"
		visit.dice = SeededRandom.new(luck)
		assert_true(Outing.new("forest", HeroSheet.newborn(), visit).hero.at.distance_to(there) < 3.0, "si compare lontano dalla Tana")
		visit.at = there
		var outing := Outing.new("forest", HeroSheet.newborn(), visit)
		var steps: PackedInt32Array = outing.battle.grid.distances(Vector2i(there))
		for foe: Foe in outing.battle.foes:
			if not foe.is_boss and steps[outing.battle.grid.index(Vector2i(foe.at))] <= ZonePopulation.FAR_FROM_HERO:
				fail("un nemico nasce a %d passi (seme %d)" % [steps[outing.battle.grid.index(Vector2i(foe.at))], luck])
				return


## A zaino pieno un oggetto caduto accanto non si raccoglie: se prendesse lui il tasto, il frammento non si potrebbe più avere.
func test_il_frammento_ha_la_precedenza_su_quel_che_gli_sta_accanto() -> void:
	var outing: Outing = _calm("forest")
	var shard := ZoneThing.new(ZoneThing.SHARD, outing.hero.at + Vector2(0.9, 0.0), "Frammento della Corona")
	outing._drop(outing.loot.gear(3), outing.hero.at)
	outing.things.append(shard)
	assert_true(outing.nearest_thing() == shard, "davanti c'è il frammento")
	shard.at = outing.hero.at + Vector2(Outing.REACH + 0.1, 0.0)
	assert_eq(outing.nearest_thing().kind, ZoneThing.DROP, "se è lontano si raccoglie l'oggetto")
