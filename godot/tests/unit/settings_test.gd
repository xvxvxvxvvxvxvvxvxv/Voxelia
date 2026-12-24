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
