extends StoryCase
## Importare ed esportare i file [code].voxelia-eroe.json[/code] (docs/regole/storia.md, S29, S32, S34), su un file fatto dal gioco vero.

const BROKEN: String = "Il file è stato modificato o si è rovinato: il codice di controllo non torna. Non lo importo."
const NOW: float = 1781510403.0


## Un file con il codice giusto, come lo farebbe chiunque sappia fare il conto.
func _file(save: Dictionary, head: Dictionary = {}) -> String:
	var text: String = JsonText.write(save)
	var whole: Dictionary = {"formato": "voxelia-eroe", "v": 1, "modo": "story", "controllo": JsonText.checksum(text)}
	whole.merge(head, true)
	return JsonText.write(whole).trim_suffix("}") + ",\"dati\":" + text + "}"


func _with_hero(p: Dictionary, save: Dictionary = {}) -> String:
	var hero: Dictionary = {"lv": 3, "g": 10, "a1x": {"s": 0}}
	hero.merge(p, true)
	var whole: Dictionary = {"v": 4, "name": "Prova", "df": 1, "p": hero}
	whole.merge(save, true)
	return _file(whole)


func _error(text: String) -> String:
	var file: HeroFile = HeroFile.read(text)
	assert_eq(file.journey == null, file.error != null, "o la partita, o il perché")
	return file.error.text() if file.error != null else ""


func test_s34_i_file_misurati() -> void:
	for row: Dictionary in rows("S34"):
		var name: String = row["ingresso"]["file"]
		var file: HeroFile = HeroFile.read(row["ingresso"]["testo"])
		assert_eq(file.error == null, row["uscita"]["ok"], name)
		if file.error != null:
			assert_eq(file.error.text(), row["uscita"]["errore"], name)
		else:
			assert_eq(file.hero_name, row["uscita"]["nome"], name)
			assert_eq(file.level, int(row["uscita"]["livello"]), name)
			assert_eq(file.journey.hero_name, row["uscita"]["nome"], name)


func test_s32_un_eroe_della_vecchia_storia_ricomincia() -> void:
	var file: HeroFile = HeroFile.read(_file({"v": 4, "name": "Vecchio", "df": 2, "p": {"lv": 30, "g": 1234, "st": 1, "sh": ["tana"], "ap": {"sk": 3}}}))
	assert_true(file.error == null)
	assert_eq(int(file.journey.story.stage), int(expected("S32")["st"]))
	assert_eq(file.journey.hero.gold, int(expected("S32")["oro"]))
	assert_eq(file.notice != null, expected("S32")["avviso"])
	assert_eq([file.level, file.journey.hero.level, file.journey.hero.difficulty, file.journey.look[&"sk"]], [30, 1, 2, 3])
	assert_eq(file.journey.hero_name, "Vecchio")


## Tutto quello che l'originale dice di quella partita dopo averla riaperta.
func test_il_file_vero_dice_quello_che_dice_l_originale() -> void:
	var file: HeroFile = HeroFile.read(original_text())
	assert_true(file.error == null and file.notice == null)
	assert_eq(file.game, "10.1.2")
	journey = file.journey
	var truth: Dictionary = original_truth()
	var hero: HeroSheet = journey.hero
	var numbers: Dictionary = {"level": hero.level, "xp": hero.xp, "gold": hero.gold, "potions": hero.potions, "life": hero.life,
		"life_max": hero.life_max(), "attack": hero.attack(), "defense": hero.defense(), "critical": hero.critical(), "xp_needed": hero.xp_needed(),
		"capacity": hero.backpack.capacity, "kills": journey.kills, "difficulty": hero.difficulty, "stage": int(journey.story.stage),
		"step": journey.story.step, "count": journey.story.count, "karma": journey.karma}
	for field: String in numbers:
		assert_eq(numbers[field], int(truth[field]), field)
	assert_eq(journey.hero_name, truth["name"])
	assert_almost_eq(hero.clock_minutes, truth["minutes"], 1e-9)
	assert_eq(journey.objective().text(), truth["objective"])
	assert_eq(str(journey.deeds.path()), truth["path"])
	assert_eq(HeroFile.file_name(journey, "2026-06-15"), truth["file"])
	var saved: Dictionary = JSON.parse_string(JSON.stringify(journey.to_data()))
	for field: String in ["look", "runs", "wins", "lore", "secrets"]:
		assert_eq(saved[field], truth[field], field)
	assert_eq(saved["herbs"], truth["resources"])
	assert_eq(saved["story"]["chapters"], truth["chapters"])
	assert_eq(saved["story"]["shards"], truth["shards"])
	assert_eq(saved["quests"]["done"], truth["done"])
	assert_eq(journey.quests.active.map(func(quest: QuestLog.Active) -> Array: return [quest.id, quest.giver, float(quest.count)]), truth["quests"])


func test_l_equipaggiamento_del_file_vero() -> void:
	journey = HeroFile.read(original_text()).journey
	var truth: Dictionary = original_truth()
	var portrait: Callable = func(item: GearItem) -> Array: return [item.title(), str(item.type), float(item.power())]
	for slot: String in truth["worn"]:
		assert_eq(portrait.call(journey.hero.backpack.worn[StringName(slot)]), truth["worn"][slot], slot)
	assert_eq(journey.hero.backpack.items.map(portrait), truth["bag"])
	assert_eq(journey.stash.map(portrait), truth["stash"])


## Le stesse offerte, personaggio per personaggio, in tutto il mondo.
func test_le_missioni_offerte_nel_file_vero() -> void:
	journey = HeroFile.read(original_text()).journey
	var offers: Dictionary = {}
	for who: String in GameTables.table("personaggi", "NPCS"):
		var id: String = journey.quests.offer(who, journey.hero.level, journey.story)
		if not id.is_empty():
			offers[who] = id
	assert_eq(offers, original_truth()["offers"])


## Dal file dell'originale alla partita e ritorno: i dati devono essere gli stessi, campo per campo.
func test_andata_e_ritorno() -> void:
	var before: Dictionary = JSON.parse_string(original_text())["dati"]
	var written: String = HeroFile.write(HeroFile.read(original_text()).journey, NOW)
	var after: Dictionary = JSON.parse_string(written)["dati"]
	var problems: Array = []
	_differences(before, after, "dati", problems)
	assert_empty(problems, "campi diversi")
	assert_true(HeroFile.read(written).error == null)


## Lo stesso passando dal salvataggio del remake.
func test_andata_e_ritorno_con_un_salvataggio_in_mezzo() -> void:
	var saved: String = JSON.stringify(HeroFile.read(original_text()).journey.to_data(), "", false, true)
	var after: Dictionary = JSON.parse_string(HeroFile.write(Journey.from_data(JSON.parse_string(saved)), NOW))["dati"]
	var problems: Array = []
	_differences(JSON.parse_string(original_text())["dati"], after, "dati", problems)
	assert_empty(problems, "campi diversi")


## Due partite uguali, campo per campo: se non lo sono dice quale.
func _assert_same(got: Dictionary, wanted: Dictionary) -> void:
	var problems: Array = []
	_differences(JSON.parse_string(JSON.stringify(wanted, "", false, true)), JSON.parse_string(JSON.stringify(got, "", false, true)), "", problems)
	assert_empty(problems, "campi diversi")


func _differences(before: Variant, after: Variant, where: String, problems: Array) -> void:
	if before is Dictionary and after is Dictionary:
		var old: Dictionary = before
		var new: Dictionary = after
		for field: Variant in old:
			if not new.has(field):
				problems.append("%s.%s manca (era %s)" % [where, field, old[field]])
			else:
				_differences(old[field], new[field], "%s.%s" % [where, field], problems)
		for field: Variant in new:
			if not old.has(field):
				problems.append("%s.%s in più: %s" % [where, field, new[field]])
	elif before is Array and after is Array and (before as Array).size() == (after as Array).size():
		for i: int in (before as Array).size():
			_differences(before[i], after[i], "%s[%d]" % [where, i], problems)
	elif before != after:
		problems.append("%s: era %s, è %s" % [where, before, after])


func test_s29_i_campi_di_quello_che_si_esporta() -> void:
	var data: Dictionary = JSON.parse_string(HeroFile.write(journey, NOW))
	assert_eq(data.keys(), ["formato", "v", "gioco", "modo", "esportato", "eroe", "controllo", "dati"])
	assert_eq(data["esportato"], "2026-06-15T08:00:03.000Z")
	assert_eq(data["eroe"], {"nome": "Prova", "livello": 1.0, "difficolta": "Normale"})
	var save: Dictionary = data["dati"]
	assert_eq(save.keys(), expected("S29")["chiavi"])
	assert_eq([save["v"], save["name"], save["df"]], [expected("S29")["v"], expected("S29")["name"], expected("S29")["df"]])


func test_una_partita_piena_torna_uguale() -> void:
	var full: Journey = full_journey()
	var again: Journey = HeroFile.read(HeroFile.write(full, NOW)).journey
	# Quello che l'originale non sa: i secondi giocati, la stamina e le vetrine del remake (rifatte al primo ingresso). I bauli delle case e gli oggetti a terra durano dieci minuti e non viaggiano.
	again.memory.house_chests = full.memory.house_chests
	again.memory.left = full.memory.left
	again.playtime = full.playtime
	again.shops = full.shops
	again.hero.stamina = full.hero.stamina
	_assert_same(again.to_data(), full.to_data())


func test_incubo_non_si_esporta() -> void:
	journey.hero.difficulty = 3
	assert_eq(HeroFile.refusal(journey).text(), "Gli eroi in difficoltà Incubo non si esportano: la morte è permanente")
	assert_eq(HeroFile.write(journey, NOW), "")
	journey.hero.difficulty = 2
	assert_true(HeroFile.refusal(journey) == null)


func test_il_nome_del_file() -> void:
	for pair: Array in [["Ada", "Ada"], ["<>", "eroe"], ["../..\\x", "x"], ["日本", "eroe"], ["José Ñu", "Jose_Nu"], ["a-b_c", "a-b_c"], ["", "eroe"]]:
		journey.hero_name = pair[0]
		assert_eq(HeroFile.file_name(journey, "2026-06-15"), "voxelia_%s_liv1_storia_2026-06-15.voxelia-eroe.json" % pair[1])


## Ogni lettera cambiata dentro «dati» si vede.
func test_ogni_ritocco_si_scopre() -> void:
	var text: String = original_text()
	var from: int = text.find("\"dati\":") + 7
	for i: int in range(from, text.length() - 2, 97):
		var letter: String = "7" if text[i] != "7" else "8"
		assert_false(_error(text.left(i) + letter + text.substr(i + 1)).is_empty(), "lettera %d" % i)
	assert_eq(_error(text.replace("\"g\":1234", "\"g\":9234")), BROKEN)
	assert_eq(_error(text.replace("\"controllo\":\"2", "\"controllo\":\"3")), BROKEN)
	assert_eq(_error(text.replace("\"controllo\":\"2a9e797115a7b1eb\",", "")), BROKEN)


## Un programma che rimette in ordine gli spazi, o aggiunge il segno d'inizio, non cambia l'eroe. L'originale lo accetta.
func test_un_file_solo_reimpaginato_va_bene() -> void:
	assert_eq(_error(JSON.stringify(JSON.parse_string(original_text()), "  ", false, true)), "")
	assert_eq(_error("\ufeff" + original_text()), "")


func test_i_file_che_non_sono_eroi() -> void:
	var unreadable: String = "Il file non si legge: non è un file di Voxelia o è rovinato."
	var stranger: String = "Il file non è un eroe di Voxelia."
	for pair: Array in [["", unreadable], ["ciao", unreadable], ["{\"formato\":", unreadable], [original_text().left(900), unreadable], ["[]", stranger],
			["3", stranger], ["{}", stranger], ["{\"formato\":\"altro\"}", stranger],
			["{\"maps\":[{}],\"name\":\"Mio\"}", "Questo è un mondo di Voxelia Studio: si importa dal Parco giochi."],
			["{\"formato\":\"voxelia-eroe\",\"v\":1}", "Il file non dice di che modalità è l'eroe."],
			["{\"formato\":\"voxelia-eroe\",\"v\":1,\"modo\":\"story\"}", "Nel file manca l'eroe."],
			["{\"formato\":\"voxelia-eroe\",\"v\":1,\"modo\":\"story\",\"dati\":{\"p\":[]}}", "Nel file manca l'eroe."]]:
		assert_eq(_error(pair[0]), pair[1], str(pair[0]).left(60))


func test_i_file_di_altri_mondi_e_di_altre_versioni() -> void:
	assert_eq(_error(_with_hero({}, {"v": 5})), "Il salvataggio viene da una versione più nuova del gioco: aggiorna Voxelia e riprova.")
	assert_eq(_error(_with_hero({}, {"ow": 1})), "I dati dicono che è un eroe di Tomorrow, ma il file lo segna come della Storia: non lo importo.")
	assert_true(_error(_with_hero({}, {"stagione": "luglio"})).begins_with("L'eroe di un mese stagionale"))
	assert_true(_error(_file({"v": 4, "ow": 1, "p": {"lv": 3}}, {"modo": "ow"})).begins_with("È un eroe di Tomorrow"))
	assert_eq(_error(_with_hero({"lv": 10000})), "I dati dell'eroe non sono validi (livello).")
	assert_eq(_error(_with_hero({"lv": "9"})), "I dati dell'eroe non sono validi (livello).")
	assert_eq(_error(_with_hero({}, {"v": 1})), "", "i salvataggi più vecchi si leggono")


func test_un_file_enorme_si_rifiuta_subito() -> void:
	assert_eq(_error(" ".repeat(HeroFile.LARGEST_FILE + 1)), "Il file è troppo grande per essere un eroe di Voxelia")


## Il codice di controllo lo sa fare chiunque: quello che entra si ripulisce lo stesso.
func test_un_file_cattivo_con_il_codice_giusto_si_ripulisce() -> void:
	var file: HeroFile = HeroFile.read(_with_hero({
		"g": 1e300, "xp": 1e12, "pot": -4, "hp": 1e9, "gt": "domani", "kills": {"a": 1}, "ap": {"sk": 1e9, "hs": -1, "zz": 4},
		"eq": {"w": {"s": "w", "n": "<img src=x onerror=alert(1)>" + "A".repeat(500), "r": 99, "v": 1e12, "cr": 900, "up": 50, "ml": 99, "hp": 1e9, "el": "boh",
			"u": "B".repeat(5000), "x": {"y": []}}, "h": {"s": "w", "n": "Pugnale"}, "zz": {"s": "w"}},
		"inv": [null, 3, "x", {"s": "whcs", "n": "X"}, {"s": "c"}, {"s": "s", "n": "Pavese", "v": -5}],
		"q": [{"id": "c1", "npc": "marcus", "c": 1e9}, {"id": "__proto__", "npc": "marcus"}, 4], "qd": {"c1": -3}, "qi": {"marcus": 1e9},
		"st": 77, "sh": ["tana", "tana", "luna"], "lore": ["<b>"], "runs": {"tana": 1e9, "luna": 1}, "unl": {"rovine": 1, "x": 0},
		"skl": {"tutto": 1}, "bag": 99, "room": -1, "stash": {"0": 1}, "sconosciuto": "C".repeat(100), "names": ["io"], "st48": {"b": {"tana": 40}, "d": [], "g": 3},
		"a1x": {"s": 1e9, "kc": -1, "ch": {"c1": 1, "c2": 0}, "cu": 4, "leg": null}, "fish": {"trota": 2}}, {"name": "<script>alert(1)</script>"}))
	assert_true(file.error == null)
	journey = file.journey
	var hero: HeroSheet = journey.hero
	assert_eq(journey.hero_name, "scriptalert(1)")
	assert_eq(hero.gold, (1 << 53) - 1)
	assert_true(hero.xp < hero.xp_needed())
	assert_eq([hero.potions, hero.life, hero.clock_minutes, journey.kills], [0, hero.life_max(), 480.0, 0])
	assert_eq(journey.look, HeroLook.clean(journey.look))
	var sword: GearItem = hero.backpack.worn[GearItem.WEAPON]
	assert_eq([sword.rarity, sword.base, sword.critical, sword.upgrade, sword.mastery, sword.life], [4, 99999, 50, 5, 10, 9999])
	assert_true(sword.name.length() <= 96 and not sword.name.contains("<"), sword.name)
	assert_true(sword.element.is_empty())
	assert_false(sword.has_meta(GearRecord.EXTRAS), "né il campo lungo né l'oggetto annidato")
	assert_false(hero.backpack.worn.has(&"h"), "un pugnale non si mette in testa")
	assert_eq(hero.backpack.items.map(func(item: GearItem) -> Array: return [item.name, item.base]), [["Corazza", 1], ["Pavese", 1]])
	assert_eq(journey.quests.active.size(), 1)
	assert_eq(journey.quests.active[0].count, 8)
	assert_eq([journey.shards, journey.lore, journey.skills], [["tana"] as Array[String], [] as Array[String], [] as Array[String]])
	assert_eq(journey.story.chapters, ["c1"] as Array[String])
	assert_eq(journey.quests.unlocked, ["rovine"] as Array[String])
	assert_eq(journey.karma, 1)
	assert_eq(journey.carried, {"fish": {"trota": 2.0}})
	# E regge: si gioca, si salva, si esporta e si rilegge.
	journey.objective().text()
	for who: String in ["re", "marcus", "moreau", "saggio"]:
		talk(who)
	_assert_same(HeroFile.read(HeroFile.write(journey, NOW)).journey.to_data(), journey.to_data())


func test_i_campi_messi_da_parte_non_si_gonfiano() -> void:
	var file: HeroFile = HeroFile.read(_with_hero({"fish": {"x": "D".repeat(HeroFile.CARRIED_LIMIT)}}))
	assert_eq(file.journey.carried, {})
	var items: Array = []
	for i: int in 5000:
		items.append({"s": "w", "n": "Pugnale", "v": 3})
	assert_eq(HeroFile.read(_with_hero({"inv": items})).journey.hero.backpack.items.size(), HeroFile.ITEMS_LIMIT)


## JavaScript taglia i nomi a 14 unità e può lasciare mezzo emoji: scrive «\ud83d» da solo, che Godot non sa leggere.
func test_un_nome_con_mezzo_emoji_si_legge() -> void:
	var data: String = "{\"v\":4,\"name\":\"1234567890123\\ud83d\",\"df\":1,\"p\":{\"lv\":3,\"a1x\":{\"s\":0}}}"
	# Il codice dell'originale conta il testo che scrive lui, con l'escape: sono lettere normali.
	var text: String = "{\"formato\":\"voxelia-eroe\",\"v\":1,\"modo\":\"story\",\"controllo\":\"%s\",\"dati\":%s}" % [JsonText.checksum(data), data]
	var file: HeroFile = HeroFile.read(text)
	assert_true(file.error == null)
	assert_eq(file.hero_name, "1234567890123")


## L'originale scrive l'emoji dell'elemento nel nome dell'arma. Qui l'elemento ha il suo campo: il nome resta la chiave della traduzione e
## della forma, e tornando all'originale l'emoji c'è di nuovo.
func test_un_arma_con_un_elemento_tiene_il_suo_nome() -> void:
	var source: Dictionary = {"u": 5.0, "s": "w", "r": 3.0, "v": 40.0, "n": "Mannaia di Grugnak 🔥", "p": 900.0, "el": "fuoco", "elv": 2.0}
	var item: GearItem = GearRecord.from_original(source)
	assert_eq([item.name, str(item.element), item.model_name()], ["Mannaia di Grugnak", "fuoco", "oggetti/re_goblin_3"])
	assert_eq(GearRecord.to_original(item)["n"], "Mannaia di Grugnak 🔥")
