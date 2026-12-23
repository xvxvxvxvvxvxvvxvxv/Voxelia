extends SceneTree
## Trasforma i font originali (resources/fonts/originali/<famiglia>/*.ttf) in risorse .res.
## Così il tema del progetto si apre anche in una copia appena scaricata, prima che Godot importi i file.
## Si rilancia quando si aggiunge o si aggiorna un font:
## [codeblock]
## godot --headless --path godot --script res://tools/importa_font.gd
## [/codeblock]

const ORIGINALS: String = "res://resources/fonts/originali"
const FONTS: String = "res://resources/fonts"


func _initialize() -> void:
	var failed: bool = false
	for family: String in DirAccess.get_directories_at(ORIGINALS):
		for file: String in DirAccess.get_files_at(ORIGINALS.path_join(family)):
			if file.get_extension() != "ttf":
				continue
			var font := FontFile.new()
			font.data = FileAccess.get_file_as_bytes(ORIGINALS.path_join(family).path_join(file))
			font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
			font.hinting = TextServer.HINTING_LIGHT
			font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
			var path: String = FONTS.path_join(file.get_basename() + ".res")
			var error: Error = ResourceSaver.save(font, path, ResourceSaver.FLAG_COMPRESS)
			print("%s → %s: %s" % [family, path, error_string(error)])
			failed = failed or error != OK
	quit(1 if failed else 0)
