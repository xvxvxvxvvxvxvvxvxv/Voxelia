extends StoryCase
## Il salvataggio su disco: scrittura sicura, copia di riserva, file rovinati, versioni (docs/regole/storia.md §10, S40).

var folder: String = "user://saves_test_%d_%d" % [OS.get_process_id(), get_instance_id()]
var store: SaveStore


func before_each() -> void:
	super()
	store = SaveStore.new(folder)


func after_each() -> void:
	super()
	store.erase()
	if DirAccess.dir_exists_absolute(folder):
		DirAccess.remove_absolute(folder)


func _path(name: String) -> String:
	return folder.path_join(name)


func _write(name: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(_path(name), FileAccess.WRITE)
	file.store_string(text)
	file.close()


## Salva la partita con tanto oro, per riconoscerla.
func _save(gold: int) -> void:
	journey.hero.gold = gold
	assert_eq(store.save(journey), OK)


## Quanto oro ha la partita che si apre; −1 se non se ne apre nessuna.
func _gold(expected_found: SaveStore.Found, what: String) -> int:
	var opened: Journey = SaveStore.new(folder).load_journey()
	store.load_journey()
	assert_eq(store.found, expected_found, what)
	return opened.hero.gold if opened != null else -1


func test_senza_salvataggi() -> void:
	assert_false(store.exists())
	assert_eq(_gold(SaveStore.Found.NOTHING, "niente"), -1)
	assert_eq(store.summary(), {})


func test_si_salva_e_si_ricarica_uguale() -> void:
	journey = full_journey()
	assert_eq(store.save(journey), OK)
	assert_true(store.exists())
	assert_eq(store.load_journey().to_data(), journey.to_data())
	assert_eq(store.found, SaveStore.Found.GOOD)
	assert_false(FileAccess.file_exists(_path(SaveStore.FRESH)), "il file nuovo ha preso il posto del vecchio")


func test_la_scheda_per_il_menu() -> void:
	journey = full_journey()
	store.save(journey)
	var card: Dictionary = store.summary()
	assert_eq([card["name"], card["level"], card["difficulty"], card["gold"]], ["Ada", journey.hero.level, 2, journey.hero.gold])
	assert_almost_eq(card["saved_at"], Time.get_unix_time_from_system(), 5.0)
	assert_eq(card["shards"], 1)


func test_un_file_rovinato_apre_la_riserva() -> void:
	_save(100)
	_save(200)
	assert_eq(_gold(SaveStore.Found.GOOD, "intero"), 200)
	var good: String = FileAccess.get_file_as_string(_path(SaveStore.FILE))
	for broken: String in ["", "{", good.left(good.length() / 2), good.replace("\"gold\":200", "\"gold\":999999"), "[]", "null", good + "x",
			"{\"format\":\"altro\"}"]:
		_write(SaveStore.FILE, broken)
		assert_eq(_gold(SaveStore.Found.RECOVERED, "rovinato: " + broken.left(20)), 100)
	var zeros: FileAccess = FileAccess.open(_path(SaveStore.FILE), FileAccess.WRITE)
	zeros.store_buffer(PackedByteArray([0, 0, 0, 0]))
	zeros.close()
	assert_eq(_gold(SaveStore.Found.RECOVERED, "pieno di zeri"), 100)


## Il file rovinato non cancella la riserva buona quando si torna a salvare.
func test_salvare_sopra_un_file_rovinato_tiene_la_riserva() -> void:
	_save(100)
	_save(200)
	_write(SaveStore.FILE, "rovinato")
	_save(300)
	assert_eq(_gold(SaveStore.Found.GOOD, "nuovo"), 300)
	_write(SaveStore.FILE, "rovinato")
	assert_eq(_gold(SaveStore.Found.RECOVERED, "riserva"), 100)


func test_tutto_rovinato_lo_dice() -> void:
	_save(100)
	_save(200)
	_write(SaveStore.FILE, "x")
	_write(SaveStore.SPARE, "y")
	assert_eq(_gold(SaveStore.Found.BROKEN, "tutti e due"), -1)
	assert_true(store.exists(), "il file c'è: chi disegna il menu deve poterlo dire")


## Il computer si spegne in ogni punto del cambio: c'è sempre una partita da aprire.
func test_interrotto_in_ogni_punto() -> void:
	_save(100)
	_save(200)
	# Mentre scriveva il file nuovo.
	_write(SaveStore.FRESH, "{\"format\":\"voxelia-remake-save\",\"ver")
	assert_eq(_gold(SaveStore.Found.GOOD, "nuovo a metà"), 200)
	# Dopo aver messo via il vecchio, prima di mettere il nuovo al suo posto.
	var newest: String = FileAccess.get_file_as_string(_path(SaveStore.FILE))
	_write(SaveStore.FRESH, newest)
	DirAccess.rename_absolute(_path(SaveStore.FILE), _path(SaveStore.SPARE))
	assert_eq(_gold(SaveStore.Found.RECOVERED, "fra i due scambi"), 200)
	_save(300)
	assert_eq(_gold(SaveStore.Found.GOOD, "e si riparte"), 300)


func test_dove_non_si_puo_scrivere_lo_dice() -> void:
	expect_error("Could not create directory")
	var blocked := SaveStore.new("res://project.godot/saves")
	assert_true(blocked.save(journey) != OK)
	assert_false(blocked.exists())


# ---------------------------------------------------------------- versioni
func test_una_partita_vecchia_passa_da_ogni_versione() -> void:
	_save(100)
	var passed: Array[int] = []
	store.version = 3
	store.migrations[1] = func(old: Dictionary) -> Dictionary:
		passed.append(1)
		old["hero"]["gold"] = old["hero"]["gold"] + 1
		return old
	store.migrations[2] = func(old: Dictionary) -> Dictionary:
		passed.append(2)
		old["hero"]["gold"] = old["hero"]["gold"] * 2
		return old
	assert_eq(store.load_journey().hero.gold, 202)
	assert_eq(passed, [1, 2] as Array[int])
	assert_eq(store.found, SaveStore.Found.GOOD)


func test_un_salvataggio_di_un_gioco_piu_nuovo_non_si_tocca() -> void:
	store.version = 9
	_save(500)
	store.version = SaveStore.VERSION
	assert_true(store.load_journey() == null)
	assert_eq(store.found, SaveStore.Found.NEWER)
	assert_eq(store.save(journey), ERR_ALREADY_EXISTS)
	assert_false(store.step(SaveStore.AUTOSAVE, journey))
	store.version = 9
	assert_eq(store.load_journey().hero.gold, 500, "è ancora lì")
	store.version = SaveStore.VERSION
	store.erase()
	assert_eq(store.save(journey), OK, "chi conferma ricomincia")


## Chi conferma di sostituire una partita di un gioco più nuovo la perde solo se quella nuova è davvero sul disco.
func test_sostituire_una_partita_piu_nuova() -> void:
	store.version = 9
	_save(500)
	store.version = SaveStore.VERSION
	# Qui non si può scrivere: al posto del file nuovo c'è una cartella.
	DirAccess.make_dir_recursive_absolute(_path(SaveStore.FRESH))
	assert_true(store.replace(journey) != OK)
	DirAccess.remove_absolute(_path(SaveStore.FRESH))
	store.version = 9
	assert_eq(store.load_journey().hero.gold, 500, "quella di prima è ancora lì")
	store.version = SaveStore.VERSION
	journey.hero.gold = 77
	assert_eq(store.replace(journey), OK)
	assert_eq(store.load_journey().hero.gold, 77)
	assert_eq(store.found, SaveStore.Found.GOOD)


## Tutti i passaggi fino alla versione di adesso ci sono: chi cambia [constant SaveStore.VERSION] deve scriverne uno.
func test_nessun_passaggio_manca() -> void:
	for from: int in range(1, SaveStore.VERSION):
		assert_true(SaveStore.new().migrations.has(from), "manca il passaggio dalla versione %d" % from)
	assert_eq(store.version, SaveStore.VERSION)


# ---------------------------------------------------------------- da solo
func test_s40_ogni_venti_secondi() -> void:
	var saves: int = 0
	for i: int in int(rows("S40")[0]["ingresso"]["secondi_di_gioco"]) * 60:
		if store.step(1.0 / 60.0, journey):
			saves += 1
	assert_eq(saves, int(expected("S40")["salvataggi"]))


func test_dopo_un_salvataggio_i_venti_secondi_ricominciano() -> void:
	assert_false(store.step(15.0, journey))
	assert_eq(store.save(journey), OK)
	assert_false(store.step(15.0, journey))
	assert_true(store.step(5.0, journey))


## Le cose importanti chiedono di salvare subito.
func test_i_momenti_che_non_si_devono_perdere() -> void:
	var count: Array[int] = [0]
	journey.milestone.connect(func() -> void: count[0] += 1)
	for one: Array in [["giuramento", func() -> void: journey.swear()], ["passo", func() -> void: listen("ciambellano")],
			["missione presa", func() -> void: journey.accept_quest("marcus", "c1")], ["scelta", func() -> void: journey.judge("tana", true)],
			["frammento", func() -> void: journey.take_shard("tana")], ["pagina", func() -> void: journey.read_page("tana1")],
			["segreto", func() -> void: journey.find_secret("c1")], ["dungeon finito", func() -> void: journey.finish_dungeon("tana")],
			["caduta", func() -> void: journey.fall()], ["cambio di zona", func() -> void: journey.entered("town")]]:
		var before: int = count[0]
		(one[1] as Callable).call()
		assert_true(count[0] > before, one[0])


# ---------------------------------------------------------------- l'originale
func test_un_eroe_importato_si_salva_e_si_riesporta() -> void:
	var file: HeroFile = store.import_hero(original_text())
	assert_true(file.error == null)
	assert_false(store.exists(), "importare non salva: prima si chiede conferma")
	assert_eq(store.save(file.journey), OK)
	var exported: String = store.export_hero(store.load_journey())
	var bag: Array = JSON.parse_string(original_text())["dati"]["p"]["inv"]
	assert_false(bag.is_empty())
	assert_eq(JSON.parse_string(exported)["dati"]["p"]["inv"], bag)


func test_cancellare_toglie_anche_la_riserva() -> void:
	_save(1)
	_save(2)
	store.erase()
	assert_false(store.exists())
	assert_empty(Array(DirAccess.get_files_at(folder)))
