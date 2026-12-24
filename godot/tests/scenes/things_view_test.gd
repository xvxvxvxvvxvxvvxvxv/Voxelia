extends TestCase
## Le cose del luogo, da vedere: ognuna ha il suo modello, si apre quando la si usa e sparisce quando la si prende.

var outing: Outing
var view: ThingsView


func _open(zone: String) -> void:
	var visit := Outing.Visit.new()
	visit.today = "2026-06-15"
	outing = Outing.new(zone, HeroSheet.newborn(), visit)
	outing.battle.foes.clear()
	view = ThingsView.new(outing)
	add_child(view)


func _use(thing: ZoneThing) -> void:
	outing.hero.at = thing.at
	assert_true(outing.interact(thing) == thing, "si usa %s" % thing.kind)


## Fa passare il tempo da vedere, senza aspettarlo.
func _watch(seconds: float) -> void:
	for i: int in ceili(seconds * 60.0):
		view.show_all(1.0 / 60.0)


func test_ogni_cosa_della_tana_ha_un_corpo() -> void:
	_open("tana@1")
	_watch(0.1)
	for kind: StringName in [ZoneThing.CHEST, ZoneThing.LEVER, ZoneThing.LORE]:
		for thing: ZoneThing in outing.of_kind(kind):
			assert_true(view.has_view(thing), String(kind))
			assert_almost_eq(view.view_of(thing).position.distance_to(VoxelModel.spot(thing.at)), 0.0, 0.01)


func test_il_coperchio_si_alza_solo_quando_si_apre() -> void:
	_open("tana@1")
	var chest: ZoneThing = outing.of_kind(ZoneThing.CHEST)[0]
	_watch(1.0)
	var lid: Node3D = view.view_of(chest).part(&"coperchio")
	assert_almost_eq(lid.rotation_degrees.x, 0.0, 0.1)
	_use(chest)
	_watch(1.5)
	assert_true(lid.rotation_degrees.x < -90.0, "aperto di %.0f gradi" % lid.rotation_degrees.x)


func test_quello_che_si_raccoglie_sparisce() -> void:
	_open("tana@1")
	var chest: ZoneThing = outing.of_kind(ZoneThing.CHEST)[0]
	while outing.of_kind(ZoneThing.DROP).is_empty():
		chest.is_open = false
		_use(chest)
	_watch(0.5)
	var drop: ZoneThing = outing.of_kind(ZoneThing.DROP)[0]
	assert_true(view.has_view(drop))
	_use(drop)
	_watch(1.0)
	assert_false(view.has_view(drop))


func test_la_leva_scende_e_poi_torna_su() -> void:
	_open("tana@1")
	var levers: Array[ZoneThing] = outing.of_kind(ZoneThing.LEVER)
	if levers.is_empty():
		_close()
		_open("tana@2")
		levers = outing.of_kind(ZoneThing.LEVER)
	assert_eq(levers.size(), 2)
	_watch(0.5)
	var arm: Node3D = view.view_of(levers[0]).part(&"braccio")
	var up: float = arm.rotation_degrees.z
	_use(levers[0])
	_watch(1.0)
	assert_true(absf(arm.rotation_degrees.z - up) > 50.0, "si è mossa di %.0f" % (arm.rotation_degrees.z - up))
	outing.battle.foes.clear()
	for i: int in 19 * 60:
		outing.step()
	_watch(1.0)
	assert_almost_eq(arm.rotation_degrees.z, up, 0.5)


func test_la_grata_si_alza_con_le_due_leve() -> void:
	_open("tana@1")
	var gate: Array[ZoneThing] = outing.things.filter(func(thing: ZoneThing) -> bool: return thing.is_sealed)
	if gate.is_empty():
		_close()
		_open("tana@2")
		gate = outing.things.filter(func(thing: ZoneThing) -> bool: return thing.is_sealed)
	assert_eq(gate.size(), 1)
	_watch(0.5)
	var bars: Node3D = view.view_of(gate[0]).part(&"basso")
	var low: float = bars.position.y
	for lever: ZoneThing in outing.of_kind(ZoneThing.LEVER):
		_use(lever)
	outing.battle.foes.clear()
	outing.step()
	_watch(2.0)
	assert_true(bars.position.y > low + 1.2, "salita di %.2f" % (bars.position.y - low))


func test_l_erba_colta_lascia_i_gambi_e_ricresce() -> void:
	_open("forest")
	var herb: ZoneThing = outing.of_kind(ZoneThing.HERB)[0]
	_watch(0.1)
	var whole: Mesh = view.view_of(herb).part(VoxelModel.WHOLE).mesh
	_use(herb)
	_watch(0.1)
	assert_true(view.view_of(herb).part(VoxelModel.WHOLE).mesh != whole, "resta uguale")
	outing.battle.foes.clear()
	for i: int in 76 * 60:
		outing.step()
	_watch(0.1)
	assert_true(view.view_of(herb).part(VoxelModel.WHOLE).mesh == whole, "non è ricresciuta")


func test_la_terra_smossa_si_vede_solo_da_vicino() -> void:
	_open("forest")
	var spot: ZoneThing = outing.of_kind(ZoneThing.DIG)[0]
	outing.hero.at = spot.at + Vector2(9.0, 0.0)
	_watch(0.1)
	assert_false(view.view_of(spot).visible)
	outing.hero.at = spot.at + Vector2(3.0, 0.0)
	_watch(0.1)
	assert_true(view.view_of(spot).visible)


## Un'arma si riconosce da lontano: a terra sta l'arma vera, il resto è un fagotto. Il nastro dice la rarità.
func test_a_terra_le_armi_sono_armi_e_il_resto_un_fagotto() -> void:
	_open("forest")
	var axe := GearItem.new()
	axe.type = &"axe"
	axe.rarity = 2
	var helmet := GearItem.new()
	helmet.slot = GearItem.HELMET
	helmet.type = &"helm"
	for item: GearItem in [axe, helmet]:
		outing.sheet.backpack.items.append(item)
		assert_true(outing.throw_away(item))
	_watch(0.6)
	var drops: Array[ZoneThing] = outing.of_kind(ZoneThing.DROP)
	assert_eq(ThingView.model_of(drops[0]), "eroe/arma_axe")
	assert_eq(ThingView.model_of(drops[1]), "cose/fagotto")
	var dye: Vector3 = view.view_of(drops[0]).part(VoxelModel.WHOLE).get_instance_shader_parameter(&"dye_rarity")
	var tone: Color = HeroFigure.rarity_color(2)
	assert_almost_eq(dye.distance_to(Vector3(tone.r, tone.g, tone.b)), 0.0, 0.01)


## Le cose che cambiano non stanno anche nel fondale: se no il forziere aperto ne avrebbe uno chiuso dentro.
func test_il_fondale_di_una_partita_non_ha_le_cose_che_cambiano() -> void:
	for zone_id: String in ["forest", "in_castle"]:
		var builder: ZoneBuilder = ZoneBuilder.of(ZoneData.from_file(zone_id))
		var world := Node3D.new()
		add_child(world)
		builder.build(world, false)
		for node: Node in world.get_children():
			assert_false(node is VoxelFigure, "%s: %s sta nel fondale" % [zone_id, node.name])
			assert_false(String(node.name).begins_with("tana_chest") or String(node.name).begins_with("bosco_erba_lunare"), node.name)
		remove_child(world)
		world.free()


func _close() -> void:
	remove_child(view)
	view.free()
