extends TestCase
## Il gioco si apre: la scena principale parte e arriva alla prima schermata senza errori.


func test_la_scena_principale_arriva_alla_prima_schermata() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var packed: PackedScene = load(path)
	var main: Main = packed.instantiate()
	add_child(main)
	await wait_frames(3)
	assert_true(main.current_screen != null, "c'è una schermata aperta")


func test_ogni_foto_del_catalogo_apre_una_scena_che_esiste() -> void:
	var problems: Array = []
	for shot_name: String in PhotoCatalog.names():
		var shot: PhotoShot = PhotoCatalog.shot(shot_name)
		if not ResourceLoader.exists(shot.scene_path):
			problems.append("%s: %s" % [shot_name, shot.scene_path])
	assert_empty(problems)
	assert_true(PhotoCatalog.names().size() > 0)


func test_una_foto_sconosciuta_non_fa_finta_di_niente() -> void:
	expect_error("foto sconosciuta")
	assert_true(PhotoCatalog.shot("questa_non_esiste") == null)
