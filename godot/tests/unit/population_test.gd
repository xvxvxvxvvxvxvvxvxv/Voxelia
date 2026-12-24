extends TestCase
## Chi c'è in giro, e come si muove: i casi misurati sull'originale (docs/regole/mondo.md, §5 e §6) e un giorno intero di Aldoria.

const PLAZA := Vector2(35.5, 43.5)
const FAR := Vector2(-100.0, -100.0)
## Quanto spazio c'è sempre fra due persone, in caselle.
const APART: float = 0.7

var clock := WorldClock.new()
var people: Population


func _town(hour: float, seed_value: int = 1) -> Population:
	clock.minutes = hour * 60.0
	people = Population.new(ZoneData.from_file("town"), clock, SeededRandom.new(seed_value))
	return people


func _run(seconds: float, hero_at: Vector2 = FAR, delta: float = 0.05) -> void:
	for i: int in roundi(seconds / delta):
		clock.step(delta)
		people.step(delta, hero_at)


func test_abitanti_ore() -> void:
	var got: Array = [8.0, 18.9, 19.6, 20.7, 2.0, 6.7, 7.4].map(func(hour: float) -> int: return _town(hour).present.size())
	assert_eq(got, [33, 33, 28, 19, 19, 17, 33])


func test_di_notte_ci_sono_gli_stessi_dell_originale() -> void:
	var wanted: Array = StockMaker.measures("by_night").map(func(row: Array) -> String: return "%s %s %s" % [row[0], row[2], row[3]])
	var got: Array = _town(2.0).present.map(func(who: Resident) -> String: return "%s %s %s" % [who.id, who.at.x, who.at.y])
	wanted.sort()
	got.sort()
	assert_eq(got, wanted)


func test_grida() -> void:
	_town(10.0)
	var heard: Dictionary[StringName, Array] = {}
	var problems: Array = []
	people.cried.connect(func(who: Resident, line: String) -> void:
		if not line in who.cries:
			problems.append(line)
		var times: Array = heard.get_or_add(who.id, [])
		times.append(clock.minutes))
	_run(120.0, PLAZA)
	assert_empty(problems)
	assert_eq(heard.keys().size(), 2, "solo chi è entro dieci caselle: %s" % [heard.keys()])
	for id: StringName in [&"mv_pane", &"mv_fiori"] as Array[StringName]:
		var times: Array = heard.get(id, [])
		assert_true(times.size() >= 9 and times.size() <= 17, "%s grida %d volte" % [id, times.size()])
		for i: int in range(1, times.size()):
			var pause: float = (times[i] as float) - (times[i - 1] as float)
			assert_true(pause >= 6.94 and pause <= 14.06, "fra due grida %s s" % pause)
	heard.clear()
	_run(30.0, Vector2(60.5, 55.5))
	assert_eq(heard.size(), 0, "da lontano nessuno")


func test_ugo_rientra() -> void:
	_town(19.15)
	var ugo: Resident = people.find(&"ugo")
	assert_eq(ugo.at, Vector2(47.5, 30.5))
	var gone: Array = []
	people.left.connect(func(who: Resident, is_near: bool) -> void:
		if who == ugo:
			gone.append_array([clock.text(), who.at, is_near]))
	var left_at: int = 0
	while gone.is_empty() and clock.hour() < 19.5:
		_run(0.05, Vector2(50.5, 30.5))
		if left_at == 0 and ugo.velocity != Vector2.ZERO:
			left_at = ceili(clock.minutes)
	assert_eq(left_at, 19 * 60 + 13, "il primo minuto in cui è già partito")
	assert_eq(gone, ["19:16", Vector2(50.5, 26.5), true])
	assert_true(people.find(&"ugo") == null)


func test_la_mattina_si_esce_dalla_porta() -> void:
	_town(6.8)
	assert_true(people.find(&"ugo") == null)
	var from: Array[Vector2] = []
	people.came.connect(func(who: Resident) -> void:
		if who.id == &"ugo":
			from.append(who.at))
	_run(20.0)
	assert_eq(from, [Vector2(50.5, 26.5)] as Array[Vector2])
	assert_eq(people.find(&"ugo").at, Vector2(47.5, 30.5))


func test_passeggio() -> void:
	_town(10.0)
	var elsa: Resident = people.find(&"v4")
	var fastest: float = 0.0
	var before: Vector2 = elsa.at
	for i: int in 600:
		_run(0.05, PLAZA)
		fastest = maxf(fastest, elsa.at.distance_to(before) / 0.05)
		before = elsa.at
	assert_almost_eq(fastest, 1.6, 0.001)
	assert_true(elsa.at.distance_to(elsa.home) > 0.5, "si è mossa")


func test_casa_notte() -> void:
	clock.minutes = 23.0 * 60.0
	people = Population.new(ZoneData.from_file("in_house1"), clock, SeededRandom.new(1))
	assert_true(people.find(&"rosa").is_asleep)
	assert_eq(people.find(&"rosa").gesture, &"sleep")
	var snores: Array = []
	people.snored.connect(func(who: Resident) -> void: snores.append(who.id))
	_run(6.0)
	assert_eq(snores, [&"rosa", &"rosa", &"rosa"], "ogni 2,2 secondi")
	people = Population.new(ZoneData.from_file("in_smith"), clock, SeededRandom.new(1))
	assert_false(people.find(&"borin").is_asleep, "i negozi sono sempre aperti")
	people = Population.new(ZoneData.from_file("in_house2"), clock, SeededRandom.new(1))
	assert_false(people.find(&"gatto").is_asleep)
	clock.minutes = 21.0 * 60.0
	people = Population.new(ZoneData.from_file("in_house1"), clock, SeededRandom.new(1))
	assert_false(people.find(&"rosa").is_asleep)
	_run(31.0)
	assert_true(people.find(&"rosa").is_asleep, "alle 21:30")


func test_raggio() -> void:
	_town(10.0)
	var marcus: Resident = people.find(&"marcus")
	var found: Array = [1.6, 1.69, 1.7, 1.75].map(func(away: float) -> bool: return people.nearest(marcus.at + Vector2(0.0, away)) == marcus)
	assert_eq(found, [true, true, false, false])


## Da (35,5; 43,5), col passo dell'eroe, si arriva da Remo in 2,45 secondi.
func test_clic_parla() -> void:
	_town(10.0)
	var remo: Resident = people.find(&"remo")
	var way: PackedVector2Array = ZoneData.from_file("town").grid.path(Vector2i(PLAZA), Vector2i(remo.at))
	var at: Vector2 = PLAZA
	var seconds: float = 0.0
	var next: int = 0
	while at.distance_to(remo.at) > 1.25 and seconds < 10.0:
		seconds += 0.05
		var step: float = HeroFighter.WALK * 0.05
		if at.distance_to(way[next]) <= step:
			at = way[next]
			next += 1
		else:
			at = at.move_toward(way[next], step)
	assert_almost_eq(seconds, 2.45, 0.051)
	assert_almost_eq(at.distance_to(remo.at), 1.219, 0.03)


func test_chi_parla_si_ferma_e_guarda() -> void:
	_town(10.0)
	var anna: Resident = people.find(&"v0")
	while anna.velocity == Vector2.ZERO:
		_run(0.05)
	var hero: Vector2 = anna.at + Vector2(1.0, 0.0)
	people.talk_to(anna)
	var stopped: Vector2 = anna.at
	_run(20.0, hero)
	assert_eq(anna.at, stopped, "finché si parla non se ne va")
	assert_eq([anna.gesture, anna.facing], [&"talk", Vector2.RIGHT])
	people.let_go(anna)
	_run(0.5, hero)
	assert_eq(anna.at, stopped)
	_run(40.0)
	assert_true(anna.at != stopped, "poi riprende")


## Chi parla finisce la frase: rientra quando lo si lascia andare.
func test_chi_deve_rientrare_aspetta_la_fine_del_discorso() -> void:
	_town(19.15)
	var ugo: Resident = people.find(&"ugo")
	people.talk_to(ugo)
	_run(20.0, ugo.at + Vector2(1.0, 0.0))
	assert_eq(ugo.at, ugo.home)
	people.let_go(ugo)
	_run(20.0, ugo.at + Vector2(1.0, 0.0))
	assert_true(people.find(&"ugo") == null)


## Chi passa accanto viene guardato; chi dorme non guarda nessuno.
func test_si_guarda_chi_passa() -> void:
	_town(10.0)
	var remo: Resident = people.find(&"remo")
	_run(0.1, remo.at + Vector2(-2.0, 0.0))
	assert_eq(remo.facing, Vector2.LEFT)
	_run(0.1, remo.at + Vector2(-3.0, 0.0))
	assert_eq(remo.facing, remo.rest_facing)


## L'eroe fermo sulla porta non resta incastrato in nessuno, e non chiude nessuno fuori per sempre.
func test_l_eroe_sulla_porta() -> void:
	_town(19.15)
	var ugo: Resident = people.find(&"ugo")
	var closest: float = 100.0
	for i: int in 30:
		_run(0.1, Vector2(50.5, 26.5))
		if clock.minutes < 19.0 * 60.0 + 18.0:
			closest = minf(closest, ugo.at.distance_to(Vector2(50.5, 26.5)))
	assert_true(closest >= 0.9, "aspetta fuori: %s" % closest)
	_run(20.0, Vector2(50.5, 26.5))
	assert_true(people.find(&"ugo") == null)


## Un giorno intero, dalle otto alle otto, a passi di mezzo secondo e con tre città diverse: orari, porte e posti.
func test_un_giorno_intero_ad_aldoria() -> void:
	var problems: Array = []
	for seed_value: int in [1, 2, 3] as Array[int]:
		_town(8.0, seed_value)
		var grid: TileGrid = ZoneData.from_file("town").grid
		var doors: Dictionary[Vector2, bool] = {}
		for passage: ZoneLinks.Passage in ZoneLinks.of_zone(ZoneData.from_file("town")).passages:
			doors[passage.at] = passage.kind == &"door"
		var comings: Dictionary[StringName, int] = {}
		var goings: Dictionary[StringName, int] = {}
		var late: float = 0.0
		people.came.connect(func(who: Resident) -> void:
			comings[who.id] = comings.get(who.id, 0) + 1
			if who.at != Vector2(who.door) + Vector2(0.5, 0.5) or not doors.get(who.at, false):
				problems.append("%s %s compare in %s" % [clock.text(), who.id, who.at])
			if not who.is_on_duty(clock.hour()):
				problems.append("%s %s esce fuori orario" % [clock.text(), who.id]))
		people.left.connect(func(who: Resident, _is_near: bool) -> void:
			goings[who.id] = goings.get(who.id, 0) + 1
			if who.at != Vector2(who.door) + Vector2(0.5, 0.5) or not doors.get(who.at, false):
				problems.append("%s %s sparisce in %s" % [clock.text(), who.id, who.at])
			if who.is_on_duty(clock.hour()):
				problems.append("%s %s rientra in orario di lavoro" % [clock.text(), who.id]))
		var stopped: Dictionary[Resident, float] = {}
		var longest_wait: float = 0.0
		for i: int in 2880:
			clock.step(0.5)
			people.step(0.5, FAR)
			for who: Resident in people.present:
				if not grid.is_free(who.at):
					problems.append("%s %s dentro un muro: %s" % [clock.text(), who.id, who.at])
				var is_waiting: bool = who.velocity == Vector2.ZERO and who.state != Resident.State.POST
				stopped[who] = (stopped.get(who, 0.0) as float) + 0.5 if is_waiting else 0.0
				longest_wait = maxf(longest_wait, stopped[who])
				if stopped[who] > 4.0:
					problems.append("%s %s è incastrato in %s" % [clock.text(), who.id, who.at])
					stopped[who] = 0.0
				if who.state == Resident.State.HOMEWARD and who.shift != Resident.Shift.NIGHT:
					late = maxf(late, clock.minutes)
			for a: int in people.present.size():
				for b: int in range(a + 1, people.present.size()):
					if people.present[a].at.distance_to(people.present[b].at) < APART:
						problems.append("%s %s e %s nello stesso posto: %s" % [clock.text(), people.present[a].id, people.present[b].id, people.present[a].at])
		for who: Resident in people.everyone:
			var wanted: int = 0 if who.shift == Resident.Shift.ALWAYS else (4 if who.shift == Resident.Shift.NIGHT else 1)
			if comings.get(who.id, 0) != wanted or goings.get(who.id, 0) != wanted:
				problems.append("%s: esce %d volte e rientra %d" % [who.id, comings.get(who.id, 0), goings.get(who.id, 0)])
		assert_eq(people.present.size(), 33, "la mattina dopo ci sono tutti")
		assert_eq(clock.text(), "08:00")
		print("    città %d: l'ultimo rientra alle %02d:%02d, l'attesa più lunga è di %s s" % [seed_value, floori(late) / 60 % 24, floori(late) % 60, longest_wait])
	assert_empty(problems)


## Nessuno si ferma davanti a una porta o a un cancello: di lì passa l'eroe.
func test_nessuno_si_ferma_davanti_alle_porte() -> void:
	_town(8.0, 7)
	var problems: Array = []
	var links: ZoneLinks = ZoneLinks.of_zone(ZoneData.from_file("town"))
	for i: int in 1200:
		clock.minutes = 600.0
		people.step(0.5, FAR)
		for who: Resident in people.present:
			if who.strolls and who.is_settled() and who.at != who.home and links.nearest(who.at, 1.2) != null:
				problems.append("%s in %s" % [who.id, who.at])
	assert_empty(problems)


## Il tetto è mezzo millisecondo per passo; qui si controlla largo, perché il PC delle prove può essere occupato.
func test_quanto_costa() -> void:
	_town(10.0)
	var slowest: int = 0
	var total: int = 0
	for i: int in 3600:
		clock.minutes = 600.0 if i < 1800 else 19.0 * 60.0 + (i - 1800) / 20.0
		var before: int = Time.get_ticks_usec()
		people.step(1.0 / 60.0, PLAZA)
		var spent: int = Time.get_ticks_usec() - before
		total += spent
		slowest = maxi(slowest, spent)
	print("    un passo della città: %.1f µs in media, %d µs il più lento" % [total / 3600.0, slowest])
	assert_true(total / 3600.0 < 500.0, "%.1f µs a passo" % (total / 3600.0))
