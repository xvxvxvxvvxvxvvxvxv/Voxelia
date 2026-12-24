extends TestCase
## L'eroe vestito: ogni pezzo ha la sua forma e i suoi colori, l'arma sta nella mano e in nessun gesto passa dentro il corpo o il pavimento.

const VOXEL: float = VoxelModel.VOXEL
const HAND := FigurePose.Part.HELD_RIGHT
const FOLDERS: Dictionary[StringName, String] = {&"w": "arma", &"h": "elmo", &"c": "corazza", &"s": "scudo"}
## I gesti che si fanno con l'arma in pugno.
const FIGHTING: Array[StringName] = [&"slash_1", &"slash_2", &"slash_3", &"thrust", &"stab_twice", &"charge", &"whirl", &"lunge", &"smash", &"cast", &"kneel", &"cheer", &"talk", &"use", &"drink", &"hurt", &"stunned", &"die"]


func _types(slot: StringName) -> Array:
	return GameTables.table("aspetto", "EQT")[String(slot)]


func _item(slot: StringName, type: StringName, rarity: int = 0, item_name: String = "") -> GearItem:
	var item := GearItem.new()
	item.slot = slot
	item.type = type
	item.rarity = rarity
	item.name = item_name
	return item


func _hero(items: Array[GearItem] = []) -> HeroFigure:
	var pack := Backpack.new()
	for item: GearItem in items:
		pack.worn[item.slot] = item
	var hero := HeroFigure.new(3)
	add_child(hero)
	hero.set_process(false)
	hero.wear(pack)
	return hero


func _step(hero: HeroFigure, frames: int) -> void:
	for i: int in frames:
		hero._animate(1.0 / 60.0)


func _dye(node: Node3D, dye: StringName) -> Color:
	var value: Vector3 = (node as MeshInstance3D).get_instance_shader_parameter(dye)
	return Color(value.x, value.y, value.z)


## Ogni forma con ogni rarità: addosso (una mesh, cinque tinte) e nello zaino (cinque modelli).
func test_ogni_forma_e_rarita_si_puo_indossare() -> void:
	for slot: StringName in GearItem.SLOTS:
		for type: String in _types(slot):
			assert_true(ResourceLoader.exists(VoxelModel.path_of("eroe/%s_%s" % [FOLDERS[slot], type])), type)
			var hero: HeroFigure = _hero()
			var seen: Array[Color] = []
			for rarity: int in 5:
				var item: GearItem = _item(slot, type, rarity)
				assert_true(ResourceLoader.exists(VoxelModel.path_of(item.model_name())), item.model_name())
				hero._backpack.wear(item)
				var node: Node3D = {
					&"w": hero.part(HAND), &"s": hero.part(FigurePose.Part.HELD_LEFT), &"c": hero.part(FigurePose.Part.BODY), &"h": hero._layers[&"elmo"],
				}[slot]
				assert_true((node as MeshInstance3D).mesh != null, "%s %s" % [slot, type])
				assert_false(_dye(node, &"dye_rarity") in seen, "%s: due rarità dello stesso colore" % type)
				seen.append(_dye(node, &"dye_rarity"))
			hero.free()


func test_segue_lo_zaino_da_solo_e_lascia_quello_vecchio() -> void:
	var hero: HeroFigure = _hero()
	var first: Backpack = hero._backpack
	assert_false(hero.has_weapon())
	first.items.append(_item(&"s", &"kite", 1))
	first.wear(first.items[0])
	assert_true((hero.part(FigurePose.Part.HELD_LEFT) as MeshInstance3D).mesh != null)
	first.take_off(&"s")
	assert_true((hero.part(FigurePose.Part.HELD_LEFT) as MeshInstance3D).mesh == null)
	hero.wear(Backpack.new())
	first.wear(_item(&"w", &"axe"))
	assert_false(hero.has_weapon(), "lo zaino di prima non comanda più")
	hero.wear(null)
	hero.free()


func test_le_armi_dei_capi_hanno_la_loro_forma() -> void:
	for boss: String in ["troll", "re_goblin"]:
		var item_name: String = (GameTables.table("oggetti", "UQ")[boss] as Array)[1]
		var hero: HeroFigure = _hero([_item(&"w", &"ham", 3, item_name)])
		assert_eq((hero.part(HAND) as MeshInstance3D).mesh, VoxelModel.named("eroe/arma_" + boss).whole(), item_name)
		hero.free()


func test_l_aspetto_cambia_colori_e_pezzi() -> void:
	var hero: HeroFigure = _hero()
	hero.set_look({&"sk": 5, &"hs": 5, &"hc": 4, &"bd": 2, &"tu": 1, &"ca": 3, &"sz": 2, &"ec": 99})
	assert_eq(hero.look()[&"ec"], 5, "una scelta che non esiste si stringe all'ultima")
	assert_almost_eq(hero.scale.x, 1.08, 0.001)
	assert_true(_dye(hero.part(FigurePose.Part.HEAD), &"dye_skin").is_equal_approx(Color("5c3a1e")))
	assert_true(_dye(hero._layers[&"capelli"], &"dye_hair").is_equal_approx(Color("c0502a")))
	assert_true(_dye(hero.part(FigurePose.Part.BODY), &"dye_tunic").is_equal_approx(Color("a83a3a")))
	assert_eq(hero.layer_mesh(&"capelli"), VoxelModel.named("eroe/capelli_5_libero").whole())
	assert_true(hero.layer_mesh(&"barba_lunga") != null)
	assert_true(hero.layer_mesh(&"coda") != null)
	hero.set_look({})
	assert_true(hero.layer_mesh(&"mantello") == null)
	assert_true(hero.layer_mesh(&"barba") == null)
	hero.free()


## Le stesse regole dell'originale: sotto un cappello si vedono i capelli, sotto un elmo no, sotto una maschera neanche la barba.
func test_un_elmo_copre_quello_che_deve() -> void:
	var hero: HeroFigure = _hero([_item(&"h", &"helm")])
	hero.set_look({&"bd": 1})
	assert_true(hero.layer_mesh(&"capelli") == null)
	assert_true(hero.layer_mesh(&"barba") != null)
	hero._backpack.wear(_item(&"h", &"hgil"))
	assert_eq(hero.layer_mesh(&"capelli"), VoxelModel.named("eroe/capelli_1_cappello").whole())
	hero._backpack.wear(_item(&"h", &"mask"))
	assert_true(hero.layer_mesh(&"barba") == null)
	assert_true(hero.layer_mesh(&"naso") == null)
	hero.set_look({&"bd": 1, &"hh": 1})
	assert_true(hero.layer_mesh(&"elmo") == null, "l'elmo nascosto")
	assert_eq(hero.layer_mesh(&"capelli"), VoxelModel.named("eroe/capelli_1_libero").whole())
	hero.set_look({&"xh": 1, &"hh": 1})
	assert_eq(hero.layer_mesh(&"elmo"), VoxelModel.named("eroe/elmo_natale").whole())
	hero.free()


func test_lo_zaino_cresce_con_i_posti() -> void:
	var hero: HeroFigure = _hero()
	for level: int in 4:
		hero._backpack.capacity = 24 + 8 * level
		hero._backpack.emit_changed()
		assert_eq(hero.layer_mesh(&"zaino"), VoxelModel.named("eroe/zaino_%d" % level).whole())
	hero.free()


## Il perno dell'arma resta nel pugno in ogni gesto e il manico è lungo la y dell'arma.
func test_l_arma_non_esce_mai_dal_pugno() -> void:
	var hero: HeroFigure = _hero([_item(&"w", &"axe"), _item(&"s", &"kite")])
	hero.is_armed = true
	for motion: StringName in FigureMotions.names():
		hero.play(motion, 0.3, 0.8)
		for i: int in 50:
			_step(hero, 1)
			var arm: Transform3D = hero.part(FigurePose.Part.ARM_RIGHT).transform
			var hand: Vector3 = arm * (hero._rest[HAND] - hero._rest[FigurePose.Part.ARM_RIGHT])
			assert_true(hand.distance_to(hero.part(HAND).position) < 0.001, motion)
	hero.free()


## Tutti i vertici di ogni arma, in ogni gesto e in ogni passo, restano fuori da testa, busto, zaino e pavimento.
func test_nessuna_arma_attraversa_il_corpo_o_il_pavimento() -> void:
	var worst: Dictionary[String, float] = {}
	var weapons: Array[GearItem] = []
	for type: String in _types(&"w"):
		weapons.append(_item(&"w", type))
	for boss: String in ["troll", "re_goblin"]:
		weapons.append(_item(&"w", &"ham", 3, (GameTables.table("oggetti", "UQ")[boss] as Array)[1]))
	for item: GearItem in weapons:
		var hero: HeroFigure = _hero([item])
		var points: PackedVector3Array = _corners((hero.part(HAND) as MeshInstance3D).mesh)
		for motion: StringName in FIGHTING + [&"", &"cammina", &"corre"] as Array[StringName]:
			for armed: bool in [true, false]:
				hero.is_armed = armed
				hero.velocity = Vector3(0.0, 0.0, 1.8 if motion == &"cammina" else 5.0 if motion == &"corre" else 0.0)
				hero.stop()
				if motion in FIGHTING:
					hero.play(motion, 0.3, 0.7, true)
				for i: int in 24:
					_step(hero, 2)
					_note(worst, "%s %s %s" % [motion, "pronta" if armed else "portata", item.type if item.name == "" else item.name], hero, points)
		hero.free()
	var found: PackedStringArray = []
	for key: String in worst:
		found.append("%s: %.1f voxel" % [key, worst[key]])
	assert_empty(Array(found), "\n".join(found))


## Chi viene colpito lampeggia tutto, vestiti compresi, e il foro che apre i muri davanti all'eroe non buca nemmeno il cappello.
func test_lampo_e_materiale_dei_corpi_arrivano_a_ogni_strato() -> void:
	var hero: HeroFigure = _hero([_item(&"w", &"axe"), _item(&"h", &"hood"), _item(&"c", &"robe"), _item(&"s", &"kite")])
	hero.set_look({&"ca": 1, &"bd": 2})
	hero.flash(Color(1.0, 0.0, 0.0, 0.5))
	var shown: Array[Node] = hero.find_children("*", "MeshInstance3D", true, false)
	for node: MeshInstance3D in shown:
		if node.mesh == null:
			continue
		assert_eq(node.get_instance_shader_parameter(&"flash"), Color(1.0, 0.0, 0.0, 0.5), node.name)
		for surface: int in node.mesh.get_surface_count():
			assert_true(node.get_active_material(surface) != VoxelLook.solid_material, node.name)


## Pugni, maniche e scudi: con ogni corazza e ogni scudo, in ogni gesto in piedi, non entrano nel petto, nella testa o nello zaino.
func test_braccia_e_scudi_non_attraversano_il_corpo() -> void:
	var dressings: Array[GearItem] = []
	for slot: StringName in [&"c", &"s"] as Array[StringName]:
		for type: String in _types(slot):
			dressings.append(_item(slot, type))
	var worst: Dictionary[String, float] = {}
	for item: GearItem in dressings:
		var hero: HeroFigure = _hero([item, _item(&"w", &"swd")])
		hero.is_armed = true
		var checked: Array[FigurePose.Part] = [FigurePose.Part.ARM_LEFT, FigurePose.Part.ARM_RIGHT]
		if item.slot == &"s":
			checked.append(FigurePose.Part.HELD_LEFT)
		var points: Dictionary[FigurePose.Part, PackedVector3Array] = {}
		for part: FigurePose.Part in checked:
			points[part] = _corners((hero.part(part) as MeshInstance3D).mesh)
			if part != FigurePose.Part.HELD_LEFT:
				# La spalla sta sempre contro il fianco: conta dall'avambraccio in giù.
				points[part] = PackedVector3Array(Array(points[part]).filter(func(point: Vector3) -> bool: return point.y < -3.5 * VOXEL))
		for motion: StringName in FigureMotions.names() + [&"", &"cammina", &"corre"] as Array[StringName]:
			# «beast_» è di chi ha quattro zampe: l'eroe non lo fa mai.
			if motion in [&"die", &"roll", &"pounce"] or motion.begins_with("beast_"):
				continue
			hero.velocity = Vector3(0.0, 0.0, 1.8 if motion == &"cammina" else 5.0 if motion == &"corre" else 0.0)
			hero.stop()
			if FigureMotions.named(motion) != null:
				hero.play(motion, 0.3, 0.7, true)
			for i: int in 24:
				_step(hero, 2)
				for part: FigurePose.Part in checked:
					_note(worst, "%s %s %s" % [motion, FigurePose.NAMES[part], item.type], hero, points[part], part)
		hero.free()
	var found: PackedStringArray = []
	for key: String in worst:
		found.append("%s: %.1f voxel" % [key, worst[key]])
	assert_empty(Array(found), "\n".join(found))


func _corners(mesh: Mesh) -> PackedVector3Array:
	var all: Dictionary[Vector3, bool] = {}
	for surface: int in mesh.get_surface_count():
		for point: Vector3 in mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
			all[point] = true
	return PackedVector3Array(all.keys())


func _note(worst: Dictionary[String, float], key: String, hero: HeroFigure, points: PackedVector3Array, which: FigurePose.Part = HAND) -> void:
	var weapon: Transform3D = hero.part(which).transform
	var boxes: Array[AABB] = [AABB(Vector3(-7.0, 0.0, -5.0), Vector3(14.0, 12.0, 10.0)), AABB(Vector3(-5.0, 2.0, -11.0), Vector3(10.0, 8.0, 5.0)), AABB(Vector3(-5.0, 0.0, -4.0), Vector3(10.0, 11.0, 8.0))]
	var homes: Array[Transform3D] = []
	for part: FigurePose.Part in [FigurePose.Part.BODY, FigurePose.Part.BODY, FigurePose.Part.HEAD]:
		homes.append(hero.part(part).transform.affine_inverse() * weapon)
	for point: Vector3 in points:
		var deep: float = -(weapon * point).y / VOXEL
		for i: int in 3:
			var at: Vector3 = homes[i] * point / VOXEL
			var inside: Vector3 = (at - boxes[i].position).min(boxes[i].end - at)
			deep = maxf(deep, minf(inside.x, minf(inside.y, inside.z)))
		if deep > 0.6:
			worst[key] = maxf(worst.get(key, 0.0), deep)
