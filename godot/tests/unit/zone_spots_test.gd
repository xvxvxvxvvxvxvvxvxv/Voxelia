extends TestCase
## Le cose ferme delle zone che non sono né bottino né passaggi: segreti, letto, baule, manifesti, e i luoghi che apriranno più avanti.


func _visit(zone: String, at := Vector2.INF) -> Outing:
	var visit := Outing.Visit.new()
	visit.at = at
	return Outing.new(zone, HeroSheet.newborn(), visit)


func _used(outing: Outing, kind: StringName) -> OutingEvent:
	var thing: ZoneThing = outing.of_kind(kind)[0]
	outing.hero.at = thing.at
	var got: Array[OutingEvent] = []
	outing.happened.connect(func(event: OutingEvent) -> void: got.append(event))
	outing.interact(thing)
	return got[0] if not got.is_empty() else null


func test_un_segreto_dice_quale() -> void:
	var event: OutingEvent = _used(_visit("bar_dorm"), ZoneThing.SECRET)
	assert_eq(event.kind, &"used")
	assert_eq(event.what, "e5")
	assert_eq(event.thing.title, GameTables.table("segreti", "SECD")["e5"][4])


func test_la_stanza_ha_letto_e_baule() -> void:
	var room: Outing = _visit("in_stanza1")
	assert_eq(_used(room, ZoneThing.BED).kind, &"used")
	assert_eq(_used(_visit("in_stanza1"), ZoneThing.STASH).kind, &"used")


func test_i_manifesti_si_leggono_e_i_luoghi_non_ancora_aperti_lo_dicono() -> void:
	var town: Outing = _visit("town")
	assert_eq(town.of_kind(ZoneThing.NOTICE).size(), 5)
	assert_true(town.of_kind(ZoneThing.LATER).any(func(thing: ZoneThing) -> bool: return thing.title == "Torre della Corona"))


func test_con_le_persone_si_parla() -> void:
	var town: Outing = _visit("town")
	var who := ZoneThing.person("ugo", "Ugo", town.hero.at)
	town.things.append(who)
	var got: Array[OutingEvent] = []
	town.happened.connect(func(event: OutingEvent) -> void: got.append(event))
	town.interact(who)
	assert_eq(got[0].kind, &"talk")
	assert_eq(got[0].what, "ugo")
