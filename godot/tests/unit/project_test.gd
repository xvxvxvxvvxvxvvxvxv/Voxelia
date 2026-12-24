extends TestCase
## Regole che valgono per tutto il progetto: gli script si caricano, sono tipizzati, le scene si aprono.

## Codice di altri: non segue le nostre regole.
const FOREIGN: PackedStringArray = ["res://addons"]


func test_tutti_gli_script_si_caricano() -> void:
	var problems: Array = []
	var scripts: PackedStringArray = _files("res://", ["gd"])
	for path: String in scripts:
		var script: GDScript = load(path)
		if script == null:
			problems.append(path)
	assert_empty(problems)
	assert_true(scripts.size() > 3, "ha trovato gli script del progetto")


func test_tutte_le_scene_e_le_risorse_si_aprono() -> void:
	var problems: Array = []
	for path: String in _files("res://", ["tscn", "tres", "gdshader", "scn", "res"]):
		if load(path) == null:
			problems.append(path)
	assert_empty(problems)


func test_gli_avvisi_sui_tipi_sono_errori() -> void:
	const ERROR_LEVEL: int = 2
	for warning: String in ["untyped_declaration", "inference_on_variant", "unsafe_method_access", "unsafe_property_access"]:
		var level: int = ProjectSettings.get_setting("debug/gdscript/warnings/" + warning)
		assert_eq(level, ERROR_LEVEL, warning)


func test_la_scena_principale_esiste() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene")
	assert_true(ResourceLoader.exists(main_scene), main_scene)


## Il tema predefinito di Godot non deve comparire mai: il progetto ha il suo.
func test_c_e_un_tema_nostro_con_un_font_nostro() -> void:
	var path: String = ProjectSettings.get_setting("gui/theme/custom")
	assert_true(ResourceLoader.exists(path), "gui/theme/custom: «%s»" % path)
	if not ResourceLoader.exists(path):
		return
	var theme: Theme = load(path)
	assert_true(theme.default_font != null, "font predefinito")
	if theme.default_font == null:
		return
	var missing: Array = []
	for letter: String in "àèéìíîòóùúÀÈÉÌÒÙçñäöüß«»“”‘’—–…·×°€":
		if not theme.default_font.has_char(letter.unicode_at(0)):
			missing.append(letter)
	assert_empty(missing, "caratteri mancanti nel font")


func _files(folder: String, extensions: PackedStringArray) -> PackedStringArray:
	var found: PackedStringArray = []
	if folder.trim_suffix("/") in FOREIGN or FileAccess.file_exists(folder.path_join(".gdignore")):
		return found
	for file: String in DirAccess.get_files_at(folder):
		if file.get_extension() in extensions:
			found.append(folder.path_join(file))
	for sub: String in DirAccess.get_directories_at(folder):
		if not sub.begins_with("."):
			found.append_array(_files(folder.path_join(sub), extensions))
	return found


## Godot tiene un puntatore nudo a chi ha creato una lambda: se la si rimanda a fine fotogramma e lui intanto se ne va, il gioco
## si chiude di colpo. Un metodo rimandato, invece, viene solo saltato.
func test_nessuna_lambda_si_rimanda_a_fine_fotogramma() -> void:
	var found: Array[String] = []
	var late := RegEx.create_from_string("\\)\\s*\\.call_deferred\\(|func\\([^\\n]*CONNECT_DEFERRED|^\\s*[^\\n(]*\\), CONNECT_DEFERRED")
	for path: String in _files("res://scripts", ["gd"]):
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
		for i: int in lines.size():
			if late.search(lines[i]) != null:
				found.append("%s:%d" % [path, i + 1])
	assert_empty(found)
