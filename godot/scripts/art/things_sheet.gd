class_name ThingsSheet
extends Node3D
## Il foglio delle cose che si muovono: davanti com'erano, dietro dopo averle usate. Serve a guardare forzieri, leve, grate, oggetti a terra.
## Con «--modello=cose/pagina» si guarda da vicino un modello solo, da tre lati, accanto a un eroe.


func _ready() -> void:
	WorkshopDirection.paint_voxels(true)
	($Sun as Node3D).rotation_degrees = Vector3(-42.0, 32.0, 0.0)
	if CommandLine.of_game().has("modello"):
		_show_one(VoxelModel.named(CommandLine.of_game().text("modello")))
		return
	var row: Array[ZoneThing] = []
	for is_rich: bool in [false, true]:
		var chest := ZoneThing.new(ZoneThing.CHEST, Vector2.ZERO)
		chest.is_rich = is_rich
		row.append(chest)
	for kind: StringName in [ZoneThing.LEVER, ZoneThing.HERB, ZoneThing.LORE, ZoneThing.SHARD]:
		row.append(ZoneThing.new(kind, Vector2.ZERO))
	for type: StringName in [&"swd", &"axe", &"stf"]:
		row.append(_drop(GearItem.WEAPON, type, row.size() % 4))
	row.append(_drop(GearItem.HELMET, &"helm", 1))
	var gate := ZoneThing.new(ZoneThing.PORTAL, Vector2.ZERO)
	gate.is_sealed = true
	row.append(gate)
	var exit := ZoneThing.new(ZoneThing.PORTAL, Vector2.ZERO)
	exit.is_exit = true
	row.append(exit)
	for i: int in row.size():
		for used: int in 2:
			var thing: ZoneThing = row[i]
			thing.at = Vector2((i % 6 - 2.5) * 1.3, 0.8 - used * 1.5 - (i / 6) * 3.2)
			var view := ThingView.new(thing)
			add_child(view)
			if used == 1 and thing.kind in [ZoneThing.CHEST, ZoneThing.LEVER, ZoneThing.HERB, ZoneThing.PORTAL]:
				thing.is_open = true
				thing.is_sealed = false
			elif used == 1 and thing.kind != ZoneThing.DROP:
				view.queue_free()
			for frame: int in 120:
				view.show_thing(1.0 / 60.0, 0.0, thing.at)
			thing.is_open = false
	var camera: Camera3D = $Camera
	camera.position = Vector3(0.0, 9.0, 12.0) * 1.25
	camera.look_at(Vector3(0.0, 0.5, -1.6))


func _show_one(model: VoxelModel) -> void:
	var wide: float = maxf(1.0, model.height)
	for i: int in 3:
		var body: Node3D = model.build()
		body.position.x = (i - 1.5) * wide
		body.rotation.y = [0.0, 0.9, PI][i]
		add_child(body)
	var hero := VoxelFigure.new(VoxelModel.named("personaggi/eroe"))
	hero.position.x = 1.5 * wide
	add_child(hero)
	var camera: Camera3D = $Camera
	camera.position = Vector3(0.0, 4.6, 7.0) * wide
	camera.look_at(Vector3(0.0, 0.75 * wide, 0.0))


static func _drop(slot: StringName, type: StringName, rarity: int) -> ZoneThing:
	var drop := ZoneThing.new(ZoneThing.DROP, Vector2.ZERO)
	drop.item = GearItem.new()
	drop.item.slot = slot
	drop.item.type = type
	drop.item.rarity = rarity
	return drop
