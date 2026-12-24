extends TestCase
## Le impostazioni del giocatore: valori di partenza, limiti, salvataggio su disco.

const FOLDER: String = "user://prove"

var _path: String


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_path = FOLDER.path_join("impostazioni_%d.cfg" % Time.get_ticks_usec())


func after_each() -> void:
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(_path)


func test_l_inglese_e_la_lingua_di_partenza() -> void:
	assert_eq(PlayerSettings.new().language, "en")


func test_salva_e_ricarica_gli_stessi_valori() -> void:
	var saved := PlayerSettings.new()
	saved.language = "it"
	saved.text_scale = 1.25
	saved.color_vision = PlayerSettings.ColorVision.DEUTERANOPIA
	assert_eq(saved.save_to(_path), OK)
	var loaded := PlayerSettings.load_from(_path)
	assert_eq(loaded.language, "it")
	assert_almost_eq(loaded.text_scale, 1.25, 0.0001)
	assert_eq(loaded.color_vision, PlayerSettings.ColorVision.DEUTERANOPIA)


func test_senza_file_usa_i_valori_di_partenza() -> void:
	assert_eq(PlayerSettings.load_from(_path).language, "en")


func test_i_valori_fuori_misura_vengono_riportati_nei_limiti() -> void:
	var settings := PlayerSettings.new()
	settings.text_scale = 9.0
	assert_almost_eq(settings.text_scale, PlayerSettings.MAX_TEXT_SCALE, 0.0001)
	settings.text_scale = 0.01
	assert_almost_eq(settings.text_scale, PlayerSettings.MIN_TEXT_SCALE, 0.0001)
	settings.language = "klingon"
	assert_eq(settings.language, "en")


## Un file rovinato (o cambiato a mano) non deve impedire al gioco di partire.
func test_un_file_rovinato_non_blocca_il_gioco() -> void:
	var file := FileAccess.open(_path, FileAccess.WRITE)
	file.store_string("[gioco]\nlanguage=42\ntext_scale=\"grande\"\ncolor_vision=99\n")
	file.close()
	var loaded := PlayerSettings.load_from(_path)
	assert_eq(loaded.language, "en")
	assert_almost_eq(loaded.text_scale, 1.0, 0.0001)
	assert_eq(loaded.color_vision, PlayerSettings.ColorVision.NORMAL)


func test_ogni_cambio_avvisa_una_volta_sola() -> void:
	var settings := PlayerSettings.new()
	var seen: Array[StringName] = []
	settings.changed.connect(func(key: StringName) -> void: seen.append(key))
	settings.text_scale = 1.1
	settings.text_scale = 1.1
	assert_eq(seen, [&"text_scale"] as Array[StringName])


func test_qualita_e_scosse_si_salvano() -> void:
	var saved := PlayerSettings.new()
	saved.quality = PlayerSettings.Quality.LOW
	saved.shake = 0.3
	saved.fullscreen = true
	saved.save_to(_path)
	var loaded := PlayerSettings.load_from(_path)
	assert_eq(loaded.quality, PlayerSettings.Quality.LOW)
	assert_almost_eq(loaded.shake, 0.3, 0.0001)
	assert_true(loaded.fullscreen)


func test_la_qualita_toglie_solo_quello_che_deve() -> void:
	var air := Environment.new()
	air.ssao_enabled = true
	air.ssil_enabled = true
	var lens := CameraAttributesPractical.new()
	lens.dof_blur_far_enabled = true
	QualityLevel.tame(air, PlayerSettings.Quality.LOW)
	QualityLevel.tame_lens(lens, PlayerSettings.Quality.LOW)
	assert_false(air.ssao_enabled or air.ssil_enabled or lens.dof_blur_far_enabled, "bassa: niente di costoso")
	QualityLevel.tame(air, PlayerSettings.Quality.HIGH)
	QualityLevel.tame_lens(lens, PlayerSettings.Quality.HIGH)
	assert_true(air.ssao_enabled and air.ssil_enabled and lens.dof_blur_far_enabled, "alta: torna com'era")


## Chi non usa un effetto non se lo ritrova acceso alzando la qualità.
func test_la_qualita_non_accende_quello_che_era_spento() -> void:
	var air := Environment.new()
	QualityLevel.tame(air, PlayerSettings.Quality.LOW)
	QualityLevel.tame(air, PlayerSettings.Quality.HIGH)
	assert_false(air.ssao_enabled or air.ssil_enabled)


func test_la_musica_nuova_e_quella_di_partenza() -> void:
	assert_eq(PlayerSettings.new().music_style, PlayerSettings.MusicStyle.NEW)


func test_salva_e_ricarica_musica_e_volumi() -> void:
	var saved := PlayerSettings.new()
	saved.music_style = PlayerSettings.MusicStyle.ORIGINAL
	for index: int in PlayerSettings.VOLUMES.size():
		saved.set(PlayerSettings.VOLUMES[index], index * 0.15)
	assert_eq(saved.save_to(_path), OK)
	var loaded := PlayerSettings.load_from(_path)
	assert_eq(loaded.music_style, PlayerSettings.MusicStyle.ORIGINAL)
	for index: int in PlayerSettings.VOLUMES.size():
		var volume: float = loaded.get(PlayerSettings.VOLUMES[index])
		assert_almost_eq(volume, index * 0.15, 0.0001, PlayerSettings.VOLUMES[index])


func test_i_volumi_restano_fra_zero_e_uno_e_avvisano_una_volta() -> void:
	for key: StringName in PlayerSettings.VOLUMES:
		var settings := PlayerSettings.new()
		var seen: Array[StringName] = []
		settings.changed.connect(func(which: StringName) -> void: seen.append(which))
		settings.set(key, 7.0)
		settings.set(key, 1.0)
		var high: float = settings.get(key)
		assert_almost_eq(high, 1.0, 0.0001, key)
		settings.set(key, -3.0)
		var low: float = settings.get(key)
		assert_almost_eq(low, 0.0, 0.0001, key)
		settings.set(key, NAN)
		var none: float = settings.get(key)
		assert_almost_eq(none, 0.0, 0.0001, key)
		assert_eq(seen, [key, key] as Array[StringName], key)


func test_volumi_rovinati_nel_file_tornano_a_quelli_di_partenza() -> void:
	var file := FileAccess.open(_path, FileAccess.WRITE)
	file.store_string("[gioco]\nmusic_style=12\nmusic_volume=\"forte\"\neffects_volume=9\n")
	file.close()
	var loaded := PlayerSettings.load_from(_path)
	assert_eq(loaded.music_style, PlayerSettings.MusicStyle.NEW)
	assert_almost_eq(loaded.music_volume, PlayerSettings.new().music_volume, 0.0001)
	assert_almost_eq(loaded.effects_volume, 1.0, 0.0001)


## Con Direct3D 12 anche una grafica integrata si presenta come dedicata: conta il nome.
func test_la_qualita_del_primo_avvio_guarda_il_nome_della_scheda() -> void:
	const DISCRETE := RenderingDevice.DEVICE_TYPE_DISCRETE_GPU
	for adapter: String in ["AMD Radeon(TM) 860M Graphics", "AMD Radeon(TM) Graphics", "AMD Radeon(TM) RX Vega 11 Graphics", "Intel(R) UHD Graphics 620", "Intel(R) Iris(R) Xe Graphics", "Intel(R) Arc(TM) Graphics", "Microsoft Basic Render Driver"]:
		assert_eq(QualityLevel.suggested_for(DISCRETE, adapter), PlayerSettings.Quality.LOW, adapter)
	for adapter: String in ["NVIDIA GeForce RTX 5060 Laptop GPU", "AMD Radeon RX 6600", "AMD Radeon RX Vega 64", "Radeon Pro W6800", "Intel(R) Arc(TM) A770 Graphics", "Intel(R) Arc(TM) B580 Graphics"]:
		assert_eq(QualityLevel.suggested_for(DISCRETE, adapter), PlayerSettings.Quality.HIGH, adapter)
	assert_eq(QualityLevel.suggested_for(RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU, "Scheda sconosciuta"), PlayerSettings.Quality.LOW)
	assert_eq(QualityLevel.suggested_for(RenderingDevice.DEVICE_TYPE_OTHER, "Scheda sconosciuta"), PlayerSettings.Quality.MEDIUM)


func test_la_finestra_sta_nello_schermo_con_la_sua_barra() -> void:
	for screen: Vector2i in [Vector2i(1280, 672), Vector2i(1366, 728), Vector2i(1440, 852), Vector2i(1920, 1032), Vector2i(3440, 1392), Vector2i(3840, 2112), Vector2i(1080, 1872)]:
		var usable := Rect2i(Vector2i(0, 48), screen)
		var place: Rect2i = Settings.window_for(usable)
		assert_true(usable.grow_individual(-8, -40, -8, -8).encloses(place), "%s in %s" % [place, usable])
		assert_almost_eq(place.size.x / float(place.size.y), 16.0 / 9.0, 0.01)
	assert_true(Settings.window_for(Rect2i(0, 0, 3840, 2112)).size.x > 3000, "su uno schermo 4K non è un francobollo")


func test_chiudendo_la_finestra_si_salvano_anche_le_preferenze() -> void:
	var path_before: String = Settings.path
	var before: PlayerSettings = Settings.current
	Settings.path = "user://prove_chiusura_%d.cfg" % Time.get_ticks_usec()
	Settings.restore(PlayerSettings.new())
	Settings.current.music_volume = 0.25
	Settings.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_almost_eq(PlayerSettings.load_from(Settings.path).music_volume, 0.25, 0.001)
	if FileAccess.file_exists(Settings.path):
		DirAccess.remove_absolute(Settings.path)
	Settings.path = path_before
	Settings.restore(before)
