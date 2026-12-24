extends SceneTree
## Stampa la licenza di Godot e quelle delle librerie che contiene: vanno consegnate insieme al gioco.


func _init() -> void:
	print("INIZIO LICENZE")
	print(Engine.get_license_text())
	var licenses: Dictionary = Engine.get_license_info()
	for part: Dictionary in Engine.get_copyright_info():
		print("\n%s" % part["name"])
		for piece: Dictionary in part["parts"]:
			for line: String in piece["copyright"]:
				print("  © %s" % line)
			print("  Licenza: %s" % piece["license"])
	for id: String in licenses:
		print("\n\n==== %s ====\n\n%s" % [id, licenses[id]])
	print("FINE LICENZE")
	quit()
