class_name WardrobeSheet
extends Node3D
## Il foglio del guardaroba: tanti eroi vestiti in modo diverso, uno accanto all'altro. Serve a guardare armi, elmi, corazze e aspetti.
## Un eroe si scrive con pezzi uniti da «+»: [code]w:axe:2[/code] è un'ascia epica, [code]h c s[/code] sono elmo, corazza e scudo,
## [code]bag:3[/code] lo zaino più grande, [code]hs:2[/code] (o un'altra chiave dell'aspetto) una scelta. «@w» vuol dire tutte le armi, e così via.
## [codeblock]
## node godot/tools/foto.mjs guardaroba --eroe=@h+c:plate --colonne=6 --giro=20
## node godot/tools/foto.mjs guardaroba --eroe=w:swd:3+s:kite+hs:2,w:troll --gesto=smash --battuta=100
## [/codeblock]

const GAITS: Dictionary[String, float] = {"cammina": 1.8, "corre": 6.0}


func _ready() -> void:
	WorkshopDirection.paint_voxels(true)
	var line := CommandLine.of_game()
	var heroes: PackedStringArray = expanded(line.text("eroe", "@w"))
	var columns: int = line.integer("colonne", mini(heroes.size(), 6))
	var gap: float = line.integer("passo", 170) / 100.0
	var rows: int = ceili(heroes.size() / float(columns))
	for i: int in heroes.size():
		var figure: HeroFigure = hero(heroes[i])
		# Le file dietro stanno più in alto: così nessuno copre nessuno.
		figure.position = Vector3((i % columns - (columns - 1) * 0.5) * gap, 0.0, (floori(i / float(columns)) - (rows - 1) * 0.5) * gap * 2.1)
		figure.rotation_degrees.y = line.integer("giro", 25)
		figure.is_armed = line.has("pronto")
		add_child(figure)
		act(figure, line.text("gesto", ""), line.integer("battuta", 100) / 100.0)
	var pitch: float = deg_to_rad(line.integer("alzo", 24))
	var target := Vector3(0.0, line.integer("mira", 85) / 100.0, 0.0)
	var camera: Camera3D = $Camera
	var tall: float = 2.1 * cos(pitch) + (rows - 1) * gap * 2.1 * sin(pitch)
	var wide: float = maxf(columns * gap, tall * 1.78)
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = 22.0
	camera.position = target + Vector3(0.0, sin(pitch), cos(pitch)) * (wide * 0.52 / tan(deg_to_rad(11.0)) + rows * 0.8) / (line.integer("zoom", 100) / 100.0)
	camera.look_at(target)
	($Sun as Node3D).rotation_degrees = Vector3(-42.0, 32.0, 0.0)


## Porta la figura alla battuta voluta di un gesto (vuoto: sta ferma) e la lascia lì.
static func act(figure: HeroFigure, gesture: String, beat: float) -> void:
	figure.set_process(false)
	for i: int in 30:
		figure._animate(1.0 / 60.0)
	if GAITS.has(gesture):
		figure.velocity = figure.global_basis.z.normalized() * GAITS[gesture]
	elif gesture != "":
		figure.play(gesture, 0.5, 1.0, true)
	for i: int in roundi(beat * (60.0 if GAITS.has(gesture) else 30.0)):
		figure._animate(1.0 / 60.0)


static func hero(text: String) -> HeroFigure:
	var pack := Backpack.new()
	var look: Dictionary[StringName, int] = {}
	for piece: String in text.split("+", false):
		var words: PackedStringArray = piece.split(":")
		var number: int = int(words[-1]) if words.size() > 1 and words[-1].is_valid_int() else 0
		if words[0] == "bag":
			pack.capacity = HeroFigure.BAG_FIRST + HeroFigure.BAG_STEP * number
		elif words[0].length() == 1 and words.size() > 1:
			pack.worn[StringName(words[0])] = _gear(words[0], words[1], number)
		elif words.size() > 1:
			look[StringName(words[0])] = number
	var figure := HeroFigure.new(3)
	figure.set_look(look)
	figure.wear(pack)
	return figure


## «@w+hs:2» diventa un eroe per ogni arma, tutti con quei capelli.
static func expanded(text: String) -> PackedStringArray:
	var heroes: PackedStringArray = []
	for one: String in text.split(",", false):
		if not one.begins_with("@"):
			heroes.append(one)
			continue
		for type: String in types(one[1]):
			heroes.append("%s:%s%s" % [one[1], type, one.substr(2)])
	return heroes


## Tutte le forme di uno slot che l'eroe può indossare, dai modelli che ci sono.
static func types(slot: String) -> PackedStringArray:
	var prefix: String = {"w": "arma_", "h": "elmo_", "c": "corazza_", "s": "scudo_"}[slot]
	var found: PackedStringArray = []
	for file: String in ResourceLoader.list_directory(VoxelModel.FOLDER.path_join(HeroFigure.FOLDER)):
		if file.begins_with(prefix):
			found.append(file.get_basename().trim_prefix(prefix))
	return found


static func _gear(slot: String, type: String, rarity: int) -> GearItem:
	var item := GearItem.new()
	item.slot = slot
	item.type = type
	item.rarity = rarity
	var bosses: Dictionary = GameTables.table("oggetti", "UQ")
	if bosses.has(type):
		item.name = (bosses[type] as Array)[1]
		item.type = &"ham" if type == "troll" else &"axe"
	return item
