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
