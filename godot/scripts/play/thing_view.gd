class_name ThingView
extends Node3D
## Una cosa del luogo, da vedere: il suo modello, com'è adesso (aperta, abbassata, colta) e il movimento per arrivarci.
## Non decide niente: guarda la [ZoneThing] e l'orologio della visita.

const LID_OPEN: float = -108.0
const ARM_UP: float = 32.0
const ARM_DOWN: float = -46.0
## Di quanto sale la mezza grata di sotto; quella di sopra fa metà strada.
const BARS_UP: float = 1.35
const DIG_SEEN: float = 5.0
## Le armi con la testa pesante o senza lama stanno appoggiate dritte; le altre piantate per la punta.
const UPRIGHT: Array[StringName] = [&"stf", &"ham", &"mzc", &"wrh", &"fla", &"run", &"axe"]
## Un'arma a terra mostra il piatto della lama a chi guarda.
const BROADSIDE: float = 118.0
const POP: float = 0.35

var thing: ZoneThing
## È stata presa: sta sparendo.
var is_leaving: bool = false
var is_gone: bool = false
var _model: String = ""
var _parts: Dictionary[StringName, MeshInstance3D] = {}
var _body := Node3D.new()
## Da 0 (chiusa, su) a 1 (aperta, giù).
var _open: float = 0.0
var _age: float = 0.0
var _left: float = 0.0


func _init(what: ZoneThing, turn: float = 0.0) -> void:
	thing = what
	position = VoxelModel.spot(thing.at)
	add_child(_body)
	_dress()
	_body.rotation.y += turn
	_open = 1.0 if _is_open(0.0) else 0.0
	_pose()


## Il modello di una cosa, vuoto se si vede già nel fondale o è una persona.
static func model_of(what: ZoneThing) -> String:
	match what.kind:
		ZoneThing.PORTAL:
			return "cose/uscita" if what.is_exit else "cose/grata" if what.is_sealed else ""
		ZoneThing.CHEST:
			return "cose/forziere_ricco" if what.is_rich else "cose/forziere"
		ZoneThing.DROP:
			return "eroe/arma_" + what.item.shape() if what.item.slot == GearItem.WEAPON else "cose/fagotto"
		ZoneThing.LEVER:
			return "cose/leva"
		ZoneThing.LORE:
			return "cose/pagina"
		ZoneThing.SHARD:
			return "cose/frammento"
		ZoneThing.HERB:
			return "cose/erba_colta" if what.is_open else "bosco/erba_lunare"
		ZoneThing.DIG:
			return "aldoria/dig"
	return ""


func part(which: StringName) -> MeshInstance3D:
	return _parts.get(which)


## Quanto è alta, in metri: lì sopra si scrive il nome.
func height() -> float:
	match thing.kind:
		ZoneThing.PORTAL:
			return 2.3
		ZoneThing.DROP, ZoneThing.LEVER, ZoneThing.SHARD:
			return 1.2
	return 0.9


func _dress() -> void:
	_model = model_of(thing)
	for old: MeshInstance3D in _parts.values():
		old.queue_free()
	_parts.clear()
	var model: VoxelModel = VoxelModel.named(_model)
	for which: StringName in model.parts:
		var node := MeshInstance3D.new()
		node.mesh = model.parts[which]
		node.position = model.pivots.get(which, Vector3.ZERO)
		if thing.kind == ZoneThing.DROP:
			VoxelFigure._paint(node)
			var tone: Color = HeroFigure.rarity_color(thing.item.rarity)
			node.set_instance_shader_parameter(&"dye_rarity", Vector3(tone.r, tone.g, tone.b))
		_parts[which] = node
		_body.add_child(node)
	if thing.kind == ZoneThing.DROP and thing.item.slot == GearItem.WEAPON:
		_plant(model)


## Un'arma piantata nel terreno per la punta, un po' storta.
func _plant(model: VoxelModel) -> void:
	var box: AABB = model.whole().get_aabb()
	var lean: float = 12.0 + hash(thing.at) % 14
	if thing.item.type in UPRIGHT:
		_body.position.y = -box.position.y * cos(deg_to_rad(lean))
		_body.rotation_degrees = Vector3(lean, BROADSIDE, 0.0)
	else:
		_body.position.y = (box.end.y - 0.22) * cos(deg_to_rad(lean))
		_body.rotation_degrees = Vector3(180.0 - lean, BROADSIDE, 0.0)


func _is_open(now: float) -> bool:
	match thing.kind:
		ZoneThing.CHEST:
			return thing.is_open
		ZoneThing.LEVER:
			return thing.is_open or thing.until > now
		ZoneThing.PORTAL:
			return not thing.is_sealed and not thing.is_exit
	return false


func leave() -> void:
	is_leaving = true
	_left = 0.2


## A ogni fotogramma: [param now] è l'orologio della visita, [param hero_at] dov'è l'eroe, in caselle.
func show_thing(delta: float, now: float, hero_at: Vector2) -> void:
	_age += delta
	if is_leaving:
		_left -= delta
		_body.scale = Vector3.ONE * maxf(0.02, _left / 0.2)
		_body.position.y += delta * 2.5
		is_gone = _left <= 0.0
		return
	if thing.kind == ZoneThing.HERB and model_of(thing) != _model:
		_dress()
	if thing.kind == ZoneThing.DIG:
		visible = hero_at.distance_to(thing.at) < DIG_SEEN
	# Il forziere scatta, la grata è pesante.
	var speed: float = 0.8 if thing.kind == ZoneThing.PORTAL else 2.6
	_open = move_toward(_open, 1.0 if _is_open(now) else 0.0, speed * delta)
	_pose()


func _pose() -> void:
	match thing.kind:
		ZoneThing.CHEST:
			_parts[&"coperchio"].rotation_degrees.x = LID_OPEN * _bounce(_open)
		ZoneThing.LEVER:
			_parts[&"braccio"].rotation_degrees.z = lerpf(ARM_UP, ARM_DOWN, _bounce(_open))
		ZoneThing.PORTAL when thing.is_exit:
			_body.scale = Vector3.ONE * maxf(0.02, _bounce(clampf(_age / 0.7, 0.0, 1.0)))
			_parts[&"velo"].scale = Vector3(1.0 + 0.03 * sin(_age * 2.3), 1.0 + 0.02 * sin(_age * 3.1), 1.0)
		ZoneThing.PORTAL:
			var raised: float = smoothstep(0.0, 1.0, _open)
			_parts[&"basso"].position.y = BARS_UP * raised
			_parts[&"alto"].position.y = BARS_UP * 0.35 * raised
		ZoneThing.LORE:
			_body.position.y = 0.3 + 0.05 * sin(_age * 1.8)
			_body.rotation = Vector3(0.75, 0.4 + 0.35 * sin(_age * 0.7), 0.0)
		ZoneThing.SHARD:
			_body.position.y = 0.35 + 0.08 * sin(_age * 1.6)
			_body.rotation.y = 0.45 + 0.5 * sin(_age * 0.9) # la gemma resta dalla parte di chi guarda
		ZoneThing.DROP:
			_body.scale = Vector3.ONE * maxf(0.02, _bounce(clampf(_age / POP, 0.0, 1.0)))


## Arriva un po' oltre e torna: legno e ferro non si fermano di colpo.
static func _bounce(t: float) -> float:
	return 1.0 + 2.2 * pow(t - 1.0, 3.0) + 1.2 * pow(t - 1.0, 2.0)
