extends TestCase
## Da dove si passa e dove si arriva, confrontati con l'originale (docs/regole/mondo.md, §7).

const DEN: String = "tana"

var _language_before: String = TranslationServer.get_locale()


func after_each() -> void:
	TranslationServer.set_locale(_language_before)


func _links(zone_id: String) -> ZoneLinks:
	if zone_id.begins_with(DEN):
		return ZoneLinks.of_floor(DungeonGenerator.new(DungeonData.from_tables(DEN)).generate(zone_id.get_slice("@", 1).to_int()))
	return ZoneLinks.of_zone(ZoneData.from_file(zone_id))


## Le chiavi che si hanno: tutte, o nessuna.
func _all(_lock: StringName) -> bool:
	return true


func _none(_lock: StringName) -> bool:
	return false


func test_arrivi() -> void:
	var known: Dictionary[String, ZoneLinks] = {}
	var problems: Array = []
	var measured: Array = StockMaker.measures("arrivals")
	assert_eq(measured.size(), 88, "passaggi misurati")
	for row: Array in measured:
		for zone_id: String in [row[0], row[3]]:
			if not known.has(zone_id):
				known[zone_id] = _links(zone_id)
		var from: ZoneLinks = known[row[0]]
		var passage: ZoneLinks.Passage = from.nearest(Vector2(row[1] as float, row[2] as float), 0.01)
		if passage == null or passage.to != row[3]:
			problems.append("%s: manca il passaggio per %s" % [row[0], row[3]])
			continue
		var got: Vector2 = known[row[3]].arrival(from.zone_id, passage.at / from.grid.size)
		if got != Vector2(row[4] as float, row[5] as float):
			problems.append("%s -> %s: %s invece di (%s, %s)" % [row[0], row[3], got, row[4], row[5]])
	assert_empty(problems)


func test_senza_provenienza_si_parte_dal_principio() -> void:
	var town: ZoneLinks = _links("town")
	assert_eq(town.arrival(), Vector2(35.5, 43.5))
	assert_eq(town.arrival("chissà"), Vector2(35.5, 43.5))


## Dopo il boss si esce dal piano 2: nella Foresta nessun passaggio porta lì, si arriva accanto alla Tana.
func test_dal_portale_del_boss_si_esce_accanto_alla_tana() -> void:
	assert_eq(_links("forest").arrival("tana@2"), Vector2(53.5, 51.5))


func test_raggio() -> void:
	var town: ZoneLinks = _links("town")
	var door := Vector2(41.5, 24.5)
	var found: Array = [1.6, 1.69, 1.7, 1.75].map(func(away: float) -> bool: return town.nearest(door + Vector2(0.0, away)) != null)
	assert_eq(found, [true, true, false, false])


func test_tana_chiusa() -> void:
	var den: ZoneLinks.Passage = _links("forest").to_zone("tana@1")
	assert_eq(den.lock, &"tana")
	assert_true(den.is_barred(_none))
	assert_eq(den.refusal, "Un'ombra ti sbarra la strada: non sai ancora dove portano i carri. Parla con il Capitano Marcus, alla porta nord.")


func test_tana_aperta() -> void:
	assert_false(_links("forest").to_zone("tana@1").is_barred(_all))
	assert_eq(_links("tana@1").arrival("forest"), Vector2(5.5, 36.5))


func test_le_altre_porte_chiuse() -> void:
	var town: ZoneLinks = _links("town")
	var barred: Array = town.passages.filter(func(passage: ZoneLinks.Passage) -> bool: return passage.is_barred(_none))
	assert_eq(barred.map(func(passage: ZoneLinks.Passage) -> String: return passage.to), ["rovine"], "in città è chiuso solo il Borgo")
	var room: ZoneLinks.Passage = _links("in_motel2").to_zone("in_stanza4")
	TranslationServer.set_locale("it")
	assert_eq(room.lock, &"room4")
	assert_eq(room.refusal_text(), "La stanza 4 non è tua: affitta una stanza alla reception, al piano terra.")
	var stairs: ZoneLinks.Passage = _links("tana@1").to_zone("tana@2")
	assert_eq([stairs.lock, stairs.refusal.left(15)], [&"levers", "Una grata di fe"])
	assert_eq(_links("tana@2").to_zone("tana@1").lock, &"")


## L'arazzo non è una porta chiusa: la prima volta si scopre un segreto.
func test_l_arazzo() -> void:
	var tapestry: ZoneLinks.Passage = _links("cas_galleria").to_zone("cas_passaggio")
	assert_eq([tapestry.kind, tapestry.secret, tapestry.lock], [&"tapestry", &"c2", &""])


func test_cancello() -> void:
	var town: ZoneLinks = _links("town")
	var gate: ZoneLinks.Passage = town.to_zone("forest")
	for i: int in 20:
		town.step(0.05, gate.at + Vector2(0.0, 5.0), _none)
	assert_almost_eq(gate.opening, 0.0, 0.0001)
	for i: int in 20:
		town.step(0.05, gate.at + Vector2(0.0, 3.5), _none)
	assert_almost_eq(gate.opening, 0.922, 0.0005)
	var smooth: ZoneLinks = _links("town")
	for i: int in 60:
		smooth.step(1.0 / 60.0, gate.at + Vector2(0.0, 3.5), _none)
	assert_almost_eq(smooth.to_zone("forest").opening, 0.922, 0.0005, "a ogni frequenza lo stesso")
	var ruins: ZoneLinks.Passage = town.to_zone("rovine")
	town.step(1.0, ruins.at, _none)
	assert_almost_eq(ruins.opening, 0.0, 0.0001, "un cancello chiuso non si apre da solo")


## Ogni scritta di un passaggio ha la sua traduzione.
func test_i_nomi_si_traducono() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	var missing: Dictionary[String, bool] = {}
	var zones: Dictionary[String, bool] = {}
	for row: Array in StockMaker.measures("arrivals"):
		zones[row[0] as String] = true
	for zone_id: String in zones:
		for passage: ZoneLinks.Passage in _links(zone_id).passages:
			for key: String in [passage.title, passage.refusal] + passage.title_args.filter(func(part: Variant) -> bool: return part is String):
				if key != "" and key != "???" and english.get_message(key) == &"":
					missing[key] = true
	assert_empty(missing.keys())
