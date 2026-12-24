extends TestCase
## Gli orari di ogni abitante, confrontati con quelli misurati (docs/regole/mondo.md, §5).

const TIMES: Dictionary[String, Array] = {
	"tommaso": ["07:03", "20:21"], "araldo": ["06:43", "20:01"], "ugo": ["06:53", "19:13"], "nino": ["07:18", "20:36"], "moreau": ["06:32", "19:50"],
	"remo": ["06:50", "20:08"], "mv_frutta": ["06:56", "19:15"], "mv_pesce": ["06:54", "19:14"], "mv_pane": ["06:49", "19:10"], "mv_fiori": ["06:58", "19:17"],
	"v0": ["06:44", "20:02"], "v1": ["06:34", "19:52"], "v2": ["07:14", "20:32"], "v3": ["07:07", "20:25"], "v4": ["06:52", "20:10"],
	"v5": ["07:07", "20:25"], "v6": ["07:07", "20:25"], "v7": ["06:44", "20:02"],
}

var people: Array[Resident] = Population.new(ZoneData.from_file("town"), WorldClock.new(), LoadedDice.new()).everyone


func _of(id: String) -> Resident:
	for who: Resident in people:
		if who.id == id:
			return who
	return null


func test_a_che_ora_si_esce_e_si_rientra() -> void:
	for id: String in TIMES:
		var who: Resident = _of(id)
		var changes: Array = []
		var was: bool = who.is_on_duty(0.0)
		for minute: int in 1440:
			var now: bool = who.is_on_duty(minute / 60.0)
			if now != was:
				changes.append("%02d:%02d" % [minute / 60, minute % 60])
			was = now
		assert_eq(changes, TIMES[id], id)


func test_chi_non_se_ne_va_mai() -> void:
	var always: Array = people.filter(func(who: Resident) -> bool: return who.shift == Resident.Shift.ALWAYS)
	assert_eq(always.size(), 15)
	assert_eq(people.filter(func(who: Resident) -> bool: return who.shift == Resident.Shift.NIGHT).size(), 4, "la ronda")


func test_chi_e() -> void:
	var ugo: Resident = _of("ugo")
	assert_eq([ugo.title, ugo.role, ugo.habit, ugo.model], ["Mercante Ugo", &"shop", &"shout", "personaggi/ugo_town"])
	assert_eq(Array(_of("mv_pane").cries), ["Pane caldo!", "Focacce al rosmarino!", "Ciambelle!"])
	assert_true(_of("v0").strolls)
	assert_true(_of("recluta").strolls)
	assert_false(_of("remo").strolls)
	var patrol: Resident = _of("ronda")
	assert_eq([patrol.title, patrol.strolls, patrol.has_torch, patrol.habit], ["Guardia di ronda", true, true, &"guard"])


## Lo stesso ritardo e la stessa porta dell'originale, tranne due: la ronda esce dalla caserma, e il Moreau dalla Gazzetta, che è la porta più vicina
## ma nell'originale veniva aggiunta alla città quando le case erano già state assegnate.
func test_ritardi_e_porte_sono_quelli_misurati() -> void:
	var problems: Array = []
	for row: Array in StockMaker.measures("by_day"):
		if (row[5] as float) < 0.0:
			continue
		var who: Resident = _of(row[0] as String)
		if absf(who.lateness - (row[4] as float)) > 0.0001 or (who.door != Vector2i(roundi(row[5] as float), roundi(row[6] as float)) and who.id != &"moreau"):
			problems.append("%s: %s %s, misurato %s" % [who.id, who.lateness, who.door, row.slice(4)])
	assert_empty(problems)
	assert_eq(_of("ronda").door, Vector2i(8, 33))
	assert_eq(_of("moreau").door, Vector2i(7, 59))
