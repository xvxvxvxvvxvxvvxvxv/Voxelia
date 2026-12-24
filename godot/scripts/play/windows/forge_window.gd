class_name ForgeWindow
extends StallWindow
## L'incudine di Borin: i quattro pezzi che si indossano, e che cosa guadagnano a passarci sopra. Sul ripiano davanti a ognuno ci sono
## cinque buchi: ogni potenziamento ci mette un cubetto rosso. I conti li fa [Services].

## Un pezzo è migliorato: conviene salvare.
signal improved

const CUBE: float = 0.4
const STEP: float = 0.52
## Da dove cade il cubetto nuovo, e quanto ci mette.
const DROP: float = 5.0
const FALL: float = 0.42

var services: Services
var tray: GoodsTray
var main_button: Button
## I cubetti messi, pezzo per pezzo.
var _cubes: Array[Array] = [[], [], [], []]


func _init(work: Services, whose: Journey, who: String, model_name: String = "") -> void:
	super(whose, who, model_name, "smith.name")
	services = work


func _stock_up() -> void:
	tabs.hide()
	say("")
	main_button = card.add_action(&"Primary", _improve)
	main_button.text = "smith.upgrade"
	tray = GoodsTray.new(4, 1)
	var ratio: float = 892.0 / (tray.measure().x * GoodsCounter.UNIT)
	add_tray(tray, Vector2((BENCH.x - tray.measure().x * GoodsCounter.UNIT * ratio) * 0.5, 306.0), ratio)
	tray.chosen.connect(_describe)
	tray.used.connect(func(_good: Good) -> void: _improve())
	for slot: int in GearItem.SLOTS.size():
		for i: int in Services.UPGRADES:
			tray.add_child(WorkshopCraft.block(Vector3(CUBE + 0.1, 0.04, CUBE + 0.1), _spot(slot, i), WorkshopCraft.painted(Color("6b4a2e")), 0.01))
	_set_table()
	journey.clock.day_began.connect(_on_day_began)


func _on_leave() -> void:
	journey.clock.day_began.disconnect(_on_day_began)


## A mezzanotte cambia il prezzo: la scheda si rilegge e lo si dice.
func _on_day_began(_day: int) -> void:
	say(tr("smith.changed"))
	_refresh()


## Sul banco, sopra il vassoio: il martello con i lingotti e i cubetti pronti da mettere.
func _set_table() -> void:
	var tools := MeshInstance3D.new()
	tools.mesh = VoxelModel.named("merce/forgia_1").whole()
	var box: AABB = tools.mesh.get_aabb()
	var ratio: float = 4.5 / maxf(box.size.x, box.size.z)
	tools.scale = Vector3.ONE * ratio
	tools.position = counter.on_table(Vector2(-250.0, -352.0)) - Vector3(0.0, 0.4 + box.position.y * ratio, 0.0)
	tools.rotation.y = deg_to_rad(24.0)
	counter.table.add_child(tools)
	var spare: Array[Vector3] = [Vector3.ZERO, Vector3(1.15, 0.0, 0.35), Vector3(-0.2, 0.0, 1.2), Vector3(1.0, 0.0, 1.5), Vector3(0.5, 0.86, 0.7), Vector3(2.4, 0.0, 1.0)]
	for i: int in spare.size():
		var cube: MeshInstance3D = WorkshopCraft.block(Vector3.ONE * 0.84, counter.on_table(Vector2(215.0, -352.0)) * Vector3(1.0, 0.0, 1.0) + spare[i] + Vector3.UP * 0.02, WorkshopCraft.painted(WorkshopCraft.RED), 0.07)
		cube.rotation.y = i * 0.9
		counter.table.add_child(cube)


## Il posto di un cubetto sul ripiano, all'altezza del legno.
func _spot(slot: int, index: int) -> Vector3:
	var deep: float = GoodsTray.WALL + GoodsTray.SHELF
	return tray.seat(slot) + Vector3((index - (Services.UPGRADES - 1) * 0.5) * STEP, GoodsTray.DEPTH - 0.07, (GoodsTray.WELL + deep) * 0.5)


# ---------------------------------------------------------------- che cosa si legge
func _refresh() -> void:
	var had_focus: bool = tray.has_focus() or get_viewport().gui_get_focus_owner() == null
	var goods: Array[Good] = []
	for slot: StringName in GearItem.SLOTS:
		var item: GearItem = hero.backpack.worn.get(slot)
		goods.append(Good.of(item) if item != null else Good.missing(ArtInterface.SLOT_ICONS[slot]))
	tray.lay(goods)
	_put_cubes()
	if had_focus:
		tray.grab()
	tell_news([tr("smith.note")])


func _describe(good: Good) -> void:
	card.wipe()
	main_button.visible = false
	if good.item == null:
		card.add_title(tr(ArtInterface.SLOT_NAMES[GearItem.SLOTS[tray.picked]]))
		card.add_note(tr("smith.wear_first"), WorkshopTheme.INK)
		return
	var item: GearItem = good.item
	var better: GearItem = item.duplicate()
	var is_best: bool = item.upgrade >= Services.UPGRADES
	card.add_title(item.title())
	card.add_kind(item)
	if not is_best:
		better.upgrade += 1
		better.price = floori(item.price * Services.UPGRADED_VALUE + 0.5)
	card.add_step("Attacco" if item.slot == GearItem.WEAPON else "Difesa", item.power(), better.power())
	card.add_step("smith.worth", item.price, better.price)
	card.add_note(tr("smith.steps").format([item.upgrade, Services.UPGRADES]), WorkshopTheme.INK)
	if is_best:
		card.add_note(tr(Services.BEST_ALREADY), Color("8a5a10"), &"star")
		return
	var cost: int = services.upgrade_price(item)
	card.set_price(cost, hero.gold >= cost)
	if hero.gold < cost:
		card.add_note(tr("shop.short_of").format([PriceMark.grouped(cost - hero.gold)]), PriceMark.POOR)
	main_button.visible = true
	main_button.theme_type_variation = &"Primary" if hero.gold >= cost else &"Button"


# ---------------------------------------------------------------- il lavoro
func _improve() -> void:
	var item: GearItem = tray.current().item
	if item == null:
		return
	var refusal: String = services.upgrade(item.slot)
	if not refusal.is_empty():
		say(tr(refusal), true)
		return
	say(tr("smith.done").format([tr(item.name), item.upgrade]))
	_refresh()
	if item.upgrade >= Services.UPGRADES:
		tray.grab()
	improved.emit()


## Aggiunge i cubetti che mancano: quelli che c'erano già all'apertura ci sono e basta, gli altri cadono al loro posto.
func _put_cubes() -> void:
	for slot: int in _cubes.size():
		var item: GearItem = tray.goods[slot].item
		while _cubes[slot].size() < (item.upgrade if item != null else 0):
			var rest: Vector3 = _spot(slot, _cubes[slot].size()) + Vector3.UP * (CUBE * 0.5 + 0.015)
			var cube: MeshInstance3D = WorkshopCraft.block(Vector3.ONE * CUBE, rest, WorkshopCraft.painted(WorkshopCraft.RED), 0.04)
			tray.add_child(cube)
			_cubes[slot].append(cube)
			if is_node_ready():
				_drop(cube, rest)


func _drop(cube: MeshInstance3D, rest: Vector3) -> void:
	cube.position = rest + Vector3.UP * DROP
	var fall: Tween = create_tween()
	fall.tween_property(cube, ^"position", rest, FALL).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	fall.parallel().tween_method(func(_part: float) -> void: tray.wake(), 0.0, 1.0, FALL + 0.05)
