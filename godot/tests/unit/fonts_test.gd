extends TestCase
## Ogni font del gioco nasce da un originale con la sua licenza libera, e ha tutte le lettere che servono.

const ORIGINALS: String = "res://resources/fonts/originali"
const FONTS: String = "res://resources/fonts"
const NEEDED: String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789àèéìíîòóùúÀÈÉÌÒÙçñäöüß«»“”‘’—–…·×%+-/:;,.!?()[]"


func test_ogni_font_ha_la_licenza_ofl() -> void:
	var problems: Array = []
	var families: PackedStringArray = DirAccess.get_directories_at(ORIGINALS)
	for family: String in families:
		var license: String = FileAccess.get_file_as_string(ORIGINALS.path_join(family).path_join("OFL.txt"))
		if not "SIL Open Font License" in license and not "SIL OPEN FONT LICENSE" in license:
			problems.append("%s senza OFL.txt" % family)
	assert_empty(problems)
	assert_true(families.size() > 0)


func test_ogni_originale_ha_la_sua_risorsa_aggiornata() -> void:
	var problems: Array = []
	for family: String in DirAccess.get_directories_at(ORIGINALS):
		for file: String in DirAccess.get_files_at(ORIGINALS.path_join(family)):
			if file.get_extension() != "ttf":
				continue
			var resource_path: String = FONTS.path_join(file.get_basename() + ".res")
			if not ResourceLoader.exists(resource_path):
				problems.append("manca %s: rilancia tools/importa_font.gd" % resource_path)
				continue
			var font: FontFile = load(resource_path)
			if font.data != FileAccess.get_file_as_bytes(ORIGINALS.path_join(family).path_join(file)):
				problems.append("%s è vecchio: rilancia tools/importa_font.gd" % resource_path)
	assert_empty(problems)


func test_ogni_font_ha_tutte_le_lettere() -> void:
	var problems: Array = []
	var fonts: int = 0
	for file: String in DirAccess.get_files_at(FONTS):
		if file.get_extension() != "res":
			continue
		fonts += 1
		var font: FontFile = load(FONTS.path_join(file))
		var missing: String = ""
		for letter: String in NEEDED:
			if not font.has_char(letter.unicode_at(0)):
				missing += letter
		if not missing.is_empty():
			problems.append("%s: mancano «%s»" % [file, missing])
	assert_empty(problems)
	assert_true(fonts > 0)
