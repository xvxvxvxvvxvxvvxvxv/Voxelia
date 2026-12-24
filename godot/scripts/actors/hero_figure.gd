class_name HeroFigure
extends VoxelFigure
## L'eroe com'è vestito davvero: l'aspetto scelto ([method set_look]) e quello che indossa ([method wear]). Ogni pezzo è uno strato con la
## sua mesh, e i colori sono tinte per istanza ([code]dye_*[/code] in voxel.gdshader): cambiare vuol dire cambiare mesh e colori ai nodi che ci
## sono già. Qui si aggiunge anche quello che i gesti da soli non sanno: lo scudo segue il braccio, le vesti si scostano dalle gambe,
## la punta dell'arma non entra nel pavimento. Le regole del gioco non passano di qui.

## È cambiato qualcosa di quello che si vede addosso.
signal dressed

const FOLDER: String = "eroe/"
const VOXEL: float = VoxelModel.VOXEL
const HEAD := FigurePose.Part.HEAD
const BODY := FigurePose.Part.BODY
const ROOT := FigurePose.Part.ROOT
const RIGHT := FigurePose.Part.ARM_RIGHT
const LEFT := FigurePose.Part.ARM_LEFT
const WEAPON := FigurePose.Part.HELD_RIGHT
const SHIELD := FigurePose.Part.HELD_LEFT
const LEGS: Array[FigurePose.Part] = [FigurePose.Part.LEG_LEFT, FigurePose.Part.LEG_RIGHT]
## Gli strati e la parte del corpo a cui stanno attaccati.
const LAYERS: Dictionary[StringName, FigurePose.Part] = {
	&"orecchie": HEAD, &"naso": HEAD, &"capelli": HEAD, &"barba": HEAD, &"elmo": HEAD, &"barba_lunga": BODY,
	&"mantello": BODY, &"coda": BODY, &"zaino": BODY, &"fronte": BODY, &"retro": BODY, &"palla": WEAPON,
}
## Le parti che una corazza rifà da capo.
const OUTFIT: Array[FigurePose.Part] = [BODY, LEFT, RIGHT, FigurePose.Part.LEG_LEFT, FigurePose.Part.LEG_RIGHT]
## Quanto è grande chi è minuto, normale o robusto.
const SIZES: Array[float] = [0.92, 1.0, 1.08]
## Da quale scelta dell'aspetto viene ogni tinta.
const DYES: Dictionary[StringName, StringName] = {
	&"dye_skin": &"sk", &"dye_hair": &"hc", &"dye_eyes": &"ec", &"dye_tunic": &"tu", &"dye_trousers": &"pa", &"dye_cape": &"ca",
}
## Posti dello zaino per ogni livello di zaino in più.
const BAG_STEP: int = 8
const BAG_FIRST: int = 24
## Sotto quest'angolo l'arma passerebbe dentro l'avambraccio.
const WRIST_MIN: float = 60.0
## Fin dove arriva il petto davanti, in voxel, con cinghie e rilievi delle corazze.
const CHEST_FRONT: float = 6.2
## Quanto è lunga la falda più lunga, in voxel.
const FLAP: float = 7.0
## A che distanza dal pugno comincia la tavola di uno scudo, in voxel.
const SHIELD_BACK: float = 2.9
## Quanta parte del giro del busto fanno anche le gambe.
const HIPS: float = 0.85
## Quanto manico, sopra e sotto il pugno, si tiene fuori dal petto insieme alla mano, in voxel.
const GUARD: float = 8.5
## Da questa lunghezza in su, in metri, un'arma si porta dritta come un bastone.
const LONG: float = 1.35

static var _wardrobe: Dictionary[String, VoxelModel] = {}
static var _outlines: Dictionary[Mesh, PackedVector3Array] = {}
static var _slices: Dictionary[Mesh, PackedVector3Array] = {}

var _layers: Dictionary[StringName, MeshInstance3D] = {}
var _aspect: Dictionary[StringName, int] = {}
var _backpack: Backpack
var _body: VoxelModel
## Dal pugno alla punta, in metri. Zero: mani vuote.
var _reach: float = 0.0
## I punti più sporgenti dell'arma, in metri dal pugno, e quelli vicini alla mano (guardia e pomolo).
var _outline: PackedVector3Array = []
var _guard: PackedVector3Array = []
var _shield_outline: PackedVector3Array = []
## I punti più sporgenti di ogni braccio e di ogni gamba, com'è vestita adesso.
var _sleeves: Dictionary[FigurePose.Part, PackedVector3Array] = {}
var _trouser: Dictionary[FigurePose.Part, PackedVector3Array] = {}
var _has_shield: bool = false
## Lo scudo guarda di qui, in radianti rispetto al petto.
var _shield_yaw: float = -0.5
var _drag: float = 0.0
var _step: float = 0.0
var _ball := Vector3.INF
var _ball_speed := Vector3.ZERO


func _init(random_seed: int = 0) -> void:
	_body = _model("corpo")
	super(_body, random_seed)
	for part: FigurePose.Part in [WEAPON, SHIELD]:
		_nodes[part] = MeshInstance3D.new()
		_nodes[part].name = FigurePose.NAMES[part]
		_rest[part] = _body.pivots[FigurePose.NAMES[part]]
		add_child(_nodes[part])
	for layer: StringName in LAYERS:
		var node := MeshInstance3D.new()
		node.name = layer
		_layers[layer] = node
		_nodes[LAYERS[layer]].add_child(node)
	set_look({})


## Carica tutto il guardaroba: da fare dietro una schermata di caricamento, così il primo cambio di vestito non legge niente dal disco.
static func warm_up() -> void:
	for file: String in ResourceLoader.list_directory(VoxelModel.FOLDER.path_join(FOLDER)):
		var piece: VoxelModel = _model(file.get_basename())
		if file.begins_with("arma_") or file.begins_with("scudo_"):
			_outline_of(piece.whole())


## Un aspetto con tutte le scelte e solo valori che esistono: tronca, stringe fra 0 e il massimo, e se manca prende quello di partenza.
static func fixed_look(wanted: Dictionary) -> Dictionary[StringName, int]:
	var starting: Dictionary = GameTables.table("aspetto", "APD")
	var fixed: Dictionary[StringName, int] = {}
	for key: String in starting:
		var value: Variant = wanted.get(StringName(key), wanted.get(key, starting[key]))
		var number: int = int(value as float) if value is float or value is int else 0
		fixed[StringName(key)] = clampi(number, 0, _choices(key).size() - 1)
	return fixed


## Il colore di una rarità sul materiale prezioso, lo stesso degli oggetti nello zaino.
static func rarity_color(rarity: int) -> Color:
	var color := Color(GameTables.list("oggetti", "RC")[clampi(rarity, 0, 4)] as String)
	match rarity:
		0:
			return Color("c4cad2")
		3:
			return color.lerp(Color("e89a20"), 0.4)
	return color.lerp(Color("dfe6ee"), 0.12)


func look() -> Dictionary[StringName, int]:
	return _aspect.duplicate()


## Cambia aspetto. Le chiavi sono quelle dell'originale (sk, hs, hc, ec, bd, tu, pa, ca, sz, hh, xh); quelle che mancano tornano di partenza.
func set_look(new_look: Dictionary) -> void:
	_aspect = fixed_look(new_look)
	# La misura sta nel nodo: chi sposta o gira l'eroe usi position e rotation, non transform.
	scale = Vector3.ONE * SIZES[_aspect[&"sz"]]
	_dress()


## Mostra quello che c'è addosso, e da qui in poi segue da solo ogni cambio. Con [code]null[/code] l'eroe resta in tunica.
func wear(backpack: Backpack) -> void:
	if _backpack != null and _backpack.changed.is_connected(_dress):
		_backpack.changed.disconnect(_dress)
	_backpack = backpack
	if _backpack != null:
		_backpack.changed.connect(_dress)
	_dress()


func has_weapon() -> bool:
	return _reach > 0.0


## Il pugno e la punta dell'arma nel mondo, per scie e scintille. Vuoto a mani vuote.
func weapon_line() -> PackedVector3Array:
	if not has_weapon():
		return []
	var node: Node3D = _nodes[WEAPON]
	var end: Vector3 = node.global_transform * Vector3(0.0, _reach, 0.0)
	if _layers[&"palla"].mesh != null:
		end = _layers[&"palla"].global_transform * Vector3(0.0, -0.4, 0.0)
	return [node.global_position, end]


## La mesh di uno strato («elmo», «capelli», «coda»…), o niente se non si vede.
func layer_mesh(layer: StringName) -> Mesh:
	return _layers[layer].mesh


static func _model(model_name: String) -> VoxelModel:
	if not _wardrobe.has(model_name):
		_wardrobe[model_name] = VoxelModel.named(FOLDER + model_name)
	return _wardrobe[model_name]


static func _choices(key: String) -> Array:
	var option: Dictionary = GameTables.table("aspetto", "APO")[key]
	return option["c"] if option.has("c") else option["o"]


static func _is_in(set_name: String, type: StringName) -> bool:
	return (GameTables.table("aspetto", set_name)["$set"] as Array).has(String(type))


func _worn(slot: StringName) -> GearItem:
	return _backpack.worn.get(slot) if _backpack != null else null


func _dress() -> void:
	var helmet: GearItem = _worn(GearItem.HELMET) if _aspect[&"hh"] == 0 else null
	var hat: StringName = helmet.type if helmet != null else &"natale" if _aspect[&"xh"] == 1 else &""
	var is_hat: bool = hat == &"natale" or _is_in("EQHAT", hat)
	var hides_face: bool = _is_in("EQFACE", hat)
	_put(&"elmo", "elmo_" + hat if hat != &"" else "")
	var face: VoxelModel = _model("viso")
	_layers[&"orecchie"].mesh = face.parts[&"orecchie"] if hat == &"" or is_hat else null
	_layers[&"naso"].mesh = null if hides_face else face.parts[&"naso"]
	var under: String = "libero" if hat == &"" else "corona" if hat == &"crn" else "cappello"
	_put(&"capelli", "capelli_%d_%s" % [_aspect[&"hs"], under] if _aspect[&"hs"] > 0 and (hat == &"" or is_hat) else "")
	_put(&"barba", "barba_%d" % _aspect[&"bd"] if _aspect[&"bd"] > 0 and not hides_face else "")
	_put(&"barba_lunga", "barba_lunga" if _aspect[&"bd"] == 2 and not hides_face else "")

	var armor: GearItem = _worn(GearItem.ARMOR)
	var outfit: VoxelModel = _body if armor == null else _model("corazza_" + armor.type)
	for part: FigurePose.Part in OUTFIT:
		(_nodes[part] as MeshInstance3D).mesh = outfit.parts[FigurePose.NAMES[part]]
	for part: FigurePose.Part in [LEFT, RIGHT]:
		_sleeves[part] = _slices_of(outfit.parts[FigurePose.NAMES[part]], -12.0, 12.0)
	for part: FigurePose.Part in LEGS:
		_trouser[part] = _slices_of(outfit.parts[FigurePose.NAMES[part]], -9.0, 0.0)
	for layer: StringName in [&"fronte", &"retro"]:
		_layers[layer].mesh = outfit.parts.get(layer)
	var has_cape: bool = _aspect[&"ca"] > 0
	_put(&"mantello", "mantello" if has_cape else "")
	_put(&"coda", "mantello" if has_cape else "", &"coda")
	var level: int = clampi((_backpack.capacity - BAG_FIRST) / BAG_STEP, 0, 3) if _backpack != null else 0
	_put(&"zaino", "zaino_%d" % level)

	var weapon: GearItem = _worn(GearItem.WEAPON)
	var arm: VoxelModel = _model("arma_" + weapon.shape()) if weapon != null else null
	(_nodes[WEAPON] as MeshInstance3D).mesh = arm.whole() if arm != null else null
	_reach = arm.whole().get_aabb().end.y if arm != null else 0.0
	_outline = _outline_of(arm.whole()) if arm != null else PackedVector3Array()
	_guard = _slices_of(arm.whole(), -GUARD, GUARD) if arm != null else PackedVector3Array()
	_layers[&"palla"].mesh = arm.parts.get(&"palla") if arm != null else null
	_layers[&"palla"].position = arm.pivots.get(&"palla", Vector3.ZERO) if arm != null else Vector3.ZERO
	_ball = Vector3.INF
	var shield: GearItem = _worn(GearItem.SHIELD)
	_has_shield = shield != null
	(_nodes[SHIELD] as MeshInstance3D).mesh = _model("scudo_" + shield.type).whole() if _has_shield else null
	_shield_outline = _outline_of(_model("scudo_" + shield.type).whole()) if _has_shield else PackedVector3Array()

	_dye(helmet, armor, weapon, shield)
	dressed.emit()


func _put(layer: StringName, model_name: String, piece: StringName = VoxelModel.WHOLE) -> void:
	_layers[layer].mesh = _model(model_name).parts[piece] if model_name != "" else null


func _dye(helmet: GearItem, armor: GearItem, weapon: GearItem, shield: GearItem) -> void:
	var tints: Dictionary[StringName, Vector3] = {}
	for dye: StringName in DYES:
		var choice: Variant = _choices(DYES[dye])[_aspect[DYES[dye]]]
		if choice != null:
			tints[dye] = _numbers(Color(choice as String))
	var rarity: Dictionary[Node3D, GearItem] = {
		_layers[&"elmo"]: helmet, _layers[&"fronte"]: armor, _layers[&"retro"]: armor, _nodes[WEAPON]: weapon, _layers[&"palla"]: weapon, _nodes[SHIELD]: shield,
	}
	for part: FigurePose.Part in OUTFIT:
		rarity[_nodes[part]] = armor
	for node: MeshInstance3D in _shown_nodes():
		_paint(node)
		for dye: StringName in tints:
			node.set_instance_shader_parameter(dye, tints[dye])
		var item: GearItem = rarity.get(node)
		if item != null:
			node.set_instance_shader_parameter(&"dye_rarity", _numbers(rarity_color(item.rarity)))


func _shown_nodes() -> Array[MeshInstance3D]:
	var all: Array[MeshInstance3D] = super()
	all.append_array(_layers.values())
	return all


## Lo shader vuole i colori così come si scrivono (sRGB): un Color verrebbe convertito per strada.
static func _numbers(color: Color) -> Vector3:
	return Vector3(color.r, color.g, color.b)


# --- il corpo ---------------------------------------------------------------------------------------------------------------

func _animate(delta: float) -> void:
	_step = delta
	super(delta)
	var is_down: bool = motion() == &"die" and beat() > 1.0
	var is_shut: bool = is_down or fposmod(_time + _phase + 1.0, 3.9) < 0.12
	(_nodes[HEAD] as MeshInstance3D).mesh = _model("viso").parts[&"chiusi"] if is_shut else _body.parts[&"hd"]


## Senza l'arma pronta la si porta bassa e in avanti; quelle lunghe dritte, come un bastone da viaggio.
func _stand() -> void:
	super()
	if is_armed or not has_weapon():
		return
	if _reach > LONG:
		_pose.add(RIGHT, Vector3(-52.0, 0.0, 6.0))
		_pose.add(WEAPON, Vector3(60.0, 0.0, 0.0))
	else:
		_pose.add(RIGHT, Vector3(-14.0, 0.0, 6.0))
		_pose.add(WEAPON, Vector3(80.0 if _layers[&"palla"].mesh != null else 112.0, 0.0, 0.0))


## Chi porta uno scudo o un'arma lunga fa oscillare meno quel braccio.
func _walk(delta: float) -> void:
	var before: Array[Vector3] = [_pose.turn[LEFT], _pose.turn[RIGHT]]
	super(delta)
	if _has_shield:
		_pose.turn[LEFT] = before[0].lerp(_pose.turn[LEFT], 0.3)
	if has_weapon() and _reach > LONG and not is_armed:
		_pose.turn[RIGHT] = before[1].lerp(_pose.turn[RIGHT], 0.35)


func _show() -> void:
	if motion() == &"die":
		_fall_forward()
	_balance_head()
	_turn_hips()
	_stay_above_ground()
	# La spinta in avanti dipende dal polso e il polso dall'altezza della mano: tre giri bastano.
	_clear_chest(LEFT, [])
	for i: int in 3:
		_clear_chest(RIGHT, _guard)
		if has_weapon():
			_guide_wrist()
	super()
	if _has_shield:
		_hang_shield()
	_part_clothes()
	if _layers[&"barba_lunga"].mesh != null:
		# Segue il mento, ma resta appoggiata al petto.
		_layers[&"barba_lunga"].position.x = clampf(sin(deg_to_rad(_pose.turn[HEAD].y)) * 4.0, -2.0, 2.0) * VOXEL
	if _layers[&"palla"].mesh != null:
		_swing_ball()


## Con lo zaino sulla schiena non si cade all'indietro: si cade in avanti, con il viso girato di lato.
func _fall_forward() -> void:
	var down: float = clampf(-_pose.turn[ROOT].x / 90.0, 0.0, 1.0)
	_pose.turn[ROOT].x *= -1.0
	_pose.shift[ROOT].z *= -1.0
	_pose.turn[RIGHT].x *= 1.0 - down
	_pose.turn[LEFT].x *= 1.0 - down
	_pose.turn[HEAD] = _pose.turn[HEAD].lerp(Vector3(0.0, 62.0, 0.0), down)
	# L'arma resta in fila col braccio steso: né sotto il petto né attraverso il viso.
	_pose.turn[WEAPON].x = lerpf(_pose.turn[WEAPON].x, 176.0, smoothstep(0.0, 0.4, down))


## La testa si piega appoggiandosi al bordo del collo, non al centro: così nuca, cappuccio e mento non entrano nelle spalle.
func _balance_head() -> void:
	var lowest: float = 6.0 if _layers[&"barba_lunga"].mesh != null else 26.0
	_pose.turn[HEAD].x = clampf(_pose.turn[HEAD].x, -16.0, lowest)
	_pose.shift[HEAD].y += absf(sin(deg_to_rad(_pose.turn[HEAD].x))) * 5.0 * VOXEL


## Le anche seguono in parte il busto che gira: così le cosce non escono dal davanti di corazze e vesti.
func _turn_hips() -> void:
	var yaw: float = _pose.turn[BODY].y * HIPS
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	for leg: FigurePose.Part in LEGS:
		var hip := Vector3(_rest[leg].x, 0.0, _rest[leg].z)
		_pose.turn[leg].y += yaw
		_pose.shift[leg] += turn * hip - hip


## Quando il corpo si rovescia (capriola, caduta) si alza quanto basta perché niente finisca sotto il pavimento.
func _stay_above_ground() -> void:
	var tilt: float = absf(wrapf(_pose.turn[ROOT].x, -180.0, 180.0))
	if tilt < 10.0:
		return
	var root: Transform3D = _turned(ROOT, _hip)
	var body: Transform3D = root * _turned(BODY, _rest[BODY])
	var head: Transform3D = body * _turned(HEAD, _rest[HEAD])
	var lowest: float = 0.0
	for side: float in [-1.0, 1.0]:
		for at: Vector3 in [Vector3(6.0 * side, 11.0, -12.0), Vector3(6.0 * side, 21.0, -12.0), Vector3(7.0 * side, 9.0, 6.0), Vector3(11.0 * side, 21.0, 4.0), Vector3(7.0 * side, 21.0, 6.0)]:
			lowest = minf(lowest, (body * (at * VOXEL)).y)
		for at: Vector3 in [Vector3(6.0 * side, 34.0, -5.0), Vector3(6.0 * side, 34.0, 5.0), Vector3(6.0 * side, 22.0, 5.0)]:
			lowest = minf(lowest, (head * (at * VOXEL)).y)
	for arm: FigurePose.Part in [LEFT, RIGHT]:
		var turned: Transform3D = body * _turned(arm, _rest[arm])
		for point: Vector3 in _sleeves[arm]:
			lowest = minf(lowest, (turned * (_rest[arm] + point)).y)
	for leg: FigurePose.Part in LEGS:
		var turned: Transform3D = root * _turned(leg, _rest[leg])
		for z: float in [-3.0, 5.0]:
			lowest = minf(lowest, (turned * (Vector3(_rest[leg].x / VOXEL, 0.0, z) * VOXEL)).y)
	_pose.shift[ROOT].y -= lowest * smoothstep(10.0, 40.0, tilt)


## Le braccia sono corte e il petto è largo: quando un braccio incrocia il corpo la spalla va avanti, così pugno e guardia gli passano davanti.
func _clear_chest(part: FigurePose.Part, held: PackedVector3Array) -> void:
	var arm: Transform3D = _turned(part, _rest[part])
	var push := Vector2.ZERO
	for point: Vector3 in _sleeves[part]:
		if point.y > -3.0 * VOXEL:
			continue # la spalla sta sempre contro il fianco
		push = push.max(_chest_push(arm * (_rest[part] + point)))
	if not held.is_empty():
		var hand: Transform3D = arm * _turned(WEAPON, _rest[WEAPON]) * Transform3D(Basis.IDENTITY, _rest[WEAPON])
		for point: Vector3 in held:
			push = push.max(_chest_push(hand * point))
	_pose.shift[part] += Vector3(push.x * signf(_rest[part].x), 0.0, push.y)
	if held.is_empty():
		return
	# Alzando un'arma dalla testa larga il braccio si scosta dal viso.
	var above: Transform3D = _turned(HEAD, _rest[HEAD]).affine_inverse() * _turned(part, _rest[part]) * _turned(WEAPON, _rest[WEAPON]) * Transform3D(Basis.IDENTITY, _rest[WEAPON])
	var aside: float = 0.0
	for point: Vector3 in _outline:
		var at: Vector3 = above * point / VOXEL
		if at.y > 21.5 and at.y < 33.5:
			aside = maxf(aside, minf(5.6 - at.x, minf(5.0 - absf(at.z), 33.5 - at.y) * 3.0))
	_pose.shift[part].x += minf(aside, 4.0) * VOXEL


## Di quanto un punto deve andare in fuori (x) o in avanti (y) per uscire dal petto. Cresce un poco alla volta da quando passa il fianco: il
## braccio non salta. In fuori va solo chi tocca lo spigolo di dietro.
static func _chest_push(at: Vector3) -> Vector2:
	var point: Vector3 = at / VOXEL
	var deep: float = 7.0 - absf(point.x)
	if point.y < 8.5 or point.y > 21.5 or deep < 0.0 or point.z < -5.2:
		return Vector2.ZERO
	if point.z < -3.5:
		return Vector2(minf(deep, 2.0), 0.0) * VOXEL
	return Vector2(0.0, clampf(minf(CHEST_FRONT - point.z, deep * 3.0), 0.0, CHEST_FRONT) * VOXEL)


## Il polso non porta mai l'arma dentro l'avambraccio né la punta, la lama o la testa del martello sotto il pavimento.
func _guide_wrist() -> void:
	var angle: float = maxf(_pose.turn[WEAPON].x, WRIST_MIN)
	var arm: Transform3D = _turned(ROOT, _hip) * _turned(BODY, _rest[BODY]) * _turned(RIGHT, _rest[RIGHT])
	var hand: float = (arm * _rest[WEAPON]).y
	var twist := Basis(Vector3.UP, deg_to_rad(_pose.turn[WEAPON].y))
	var up: Vector3 = Vector3(arm.basis.x.y, arm.basis.y.y, arm.basis.z.y)
	var is_free: bool = true
	for i: int in 2:
		for point: Vector3 in _outline:
			# L'altezza di un punto mentre il polso gira è un coseno intorno al suo angolo più alto: gli angoli buoni sono un arco solo.
			var at: Vector3 = twist * point
			var wave := Vector2(up.y * at.y + up.z * at.z, up.z * at.y - up.y * at.z)
			var needed: float = (0.03 - hand - up.x * at.x) / maxf(wave.length(), 0.001)
			if needed <= -1.0:
				continue
			is_free = is_free and needed < 1.0
			var room: float = rad_to_deg(acos(minf(needed, 1.0)))
			var off: float = wrapf(angle - rad_to_deg(wave.angle()), -180.0, 180.0)
			angle += clampf(off, -room, room) - off
	_pose.turn[WEAPON].x = angle
	if is_free and _lowest_of_weapon(arm, twist, angle) > -0.5 * VOXEL:
		return
	# Nella capriola la mano è quasi a terra e gli archi non si toccano: si prova tutto il giro e il corpo si alza di quel che manca.
	var best: float = -INF
	for i: int in 36:
		var low: float = _lowest_of_weapon(arm, twist, WRIST_MIN + i * 7.0)
		if low > best + 0.002:
			best = low
			_pose.turn[WEAPON].x = WRIST_MIN + i * 7.0
	_pose.shift[ROOT].y += clampf(-best, 0.0, 10.0 * VOXEL)


func _lowest_of_weapon(arm: Transform3D, twist: Basis, angle: float) -> float:
	var hand: Transform3D = arm * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(angle)) * twist, _rest[WEAPON])
	var lowest: float = INF
	for point: Vector3 in _outline:
		lowest = minf(lowest, (hand * point).y)
	return lowest


## I vertici più sporgenti di una mesh in un giro di direzioni: bastano loro per sapere se l'arma tocca qualcosa.
static func _outline_of(mesh: Mesh) -> PackedVector3Array:
	if _outlines.has(mesh):
		return _outlines[mesh]
	var points: PackedVector3Array = _vertices(mesh)
	var kept: Dictionary[Vector3, bool] = {}
	for i: int in 24:
		for tilt: float in [-1.2, 0.0, 1.2]:
			var way := Vector3(tilt, sin(i * TAU / 24.0), cos(i * TAU / 24.0))
			var best: Vector3 = points[0]
			for point: Vector3 in points:
				if point.dot(way) > best.dot(way):
					best = point
			kept[best] = true
	_outlines[mesh] = PackedVector3Array(kept.keys())
	return _outlines[mesh]


## I quattro angoli di ogni fetta di una mesh fra due altezze, in voxel: quello che sta vicino alla mano, senza tutti i suoi vertici.
static func _slices_of(mesh: Mesh, low: float, high: float) -> PackedVector3Array:
	if _slices.has(mesh):
		return _slices[mesh]
	var levels: Dictionary[int, Rect2] = {}
	for point: Vector3 in _vertices(mesh):
		var level: int = roundi(point.y / VOXEL * 2.0)
		if level < low * 2.0 or level > high * 2.0:
			continue
		var flat := Vector2(point.x, point.z)
		levels[level] = levels[level].expand(flat) if levels.has(level) else Rect2(flat, Vector2.ZERO)
	var corners: PackedVector3Array = []
	for level: int in levels:
		var slice: Rect2 = levels[level]
		for x: float in [slice.position.x, slice.end.x]:
			for z: float in [slice.position.y, slice.end.y]:
				corners.append(Vector3(x, level * 0.5 * VOXEL, z))
	_slices[mesh] = corners
	return corners


static func _vertices(mesh: Mesh) -> PackedVector3Array:
	var points: PackedVector3Array = []
	for surface: int in mesh.get_surface_count():
		points.append_array(mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	return points


## Lo scudo sta in piedi e di taglio rispetto al braccio: fermo copre davanti, col braccio alzato copre il fianco.
func _hang_shield() -> void:
	var body: Basis = _nodes[BODY].transform.basis
	var arm: Transform3D = _nodes[LEFT].transform
	var along: Vector3 = body.inverse() * (arm.basis * Vector3.DOWN)
	var flat := Vector2(along.x, along.z)
	var facing := Vector2(-0.5, 0.87)
	if flat.length() > 0.05:
		var across: Vector2 = flat.orthogonal().normalized()
		across *= signf(across.dot(Vector2(-1.0, 0.2)))
		facing = facing.lerp(across, smoothstep(0.12, 0.5, flat.length()))
	if motion() == &"die" and beat() > 0.5:
		facing = Vector2(-0.3, -1.0) # sopra il braccio steso, non sotto
	_shield_yaw = lerp_angle(_shield_yaw, atan2(facing.x, facing.y), 1.0 - exp(-16.0 * _step))
	var place := Transform3D(body * Basis(Vector3.UP, _shield_yaw), arm * (_rest[SHIELD] - _rest[LEFT]))
	# Se girando un bordo toccasse il petto, lo scudo si stacca quel tanto dal braccio.
	var chest: Transform3D = _nodes[BODY].transform.affine_inverse() * place
	var out: float = 0.0
	for point: Vector3 in _shield_outline:
		var at: Vector3 = (chest * point + _rest[BODY]) / VOXEL
		if at.y > 9.0 and at.y < 21.0:
			out = maxf(out, minf(7.0 - absf(at.x), 5.2 - absf(at.z)))
	place.origin += body * Vector3(-out * VOXEL, 0.0, 0.0)
	# La tavola resta davanti a pugno, bracciale e spallaccio.
	var behind: Transform3D = place.affine_inverse() * arm
	var ahead: float = 0.0
	for point: Vector3 in _sleeves[LEFT]:
		var at: Vector3 = behind * point / VOXEL
		if absf(at.x) < 6.5 and at.y > -8.0 and at.y < 9.0:
			ahead = maxf(ahead, at.z - SHIELD_BACK)
	place.origin += place.basis.z * ahead * VOXEL
	# Uno scudo alto, con le ginocchia piegate, si appoggia per terra.
	var lowest: float = 0.0
	for point: Vector3 in _shield_outline:
		lowest = minf(lowest, (place * point).y)
	place.origin.y -= lowest
	_nodes[SHIELD].transform = place


## Le falde delle vesti e la coda del mantello si scostano quanto serve alle gambe; correndo la coda si alza da sola.
func _part_clothes() -> void:
	var body: Transform3D = _nodes[BODY].transform
	var to_body: Transform3D = body.affine_inverse()
	var ahead: PackedVector2Array = []
	var behind: PackedVector2Array = []
	var forward: float = 0.0
	var backward: float = 0.0
	for leg: FigurePose.Part in LEGS:
		var place: Transform3D = to_body * _nodes[leg].transform
		var swing: float = atan2(-place.basis.y.z, place.basis.y.y)
		forward = maxf(forward, swing)
		backward = maxf(backward, -swing)
		for point: Vector3 in _trouser[leg]:
			var at: Vector3 = place * point + _rest[BODY]
			ahead.append(Vector2(at.z, at.y))
			behind.append(Vector2(-at.z, at.y))
	var waist := Vector2(5.0, 9.0) * VOXEL
	if _layers[&"fronte"].mesh != null:
		var hinge: Vector2 = waist + _lifted(ahead, waist, forward)
		_hang(&"fronte", Vector3(0.0, hinge.y, hinge.x), -forward)
	if _layers[&"retro"].mesh != null:
		var hinge: Vector2 = waist + _lifted(behind, waist, backward)
		_hang(&"retro", Vector3(0.0, hinge.y, -hinge.x), backward)
		for length: float in [0.0, 3.0, 5.0, FLAP]:
			behind.append(hinge + Vector2(sin(backward), -cos(backward)) * length * VOXEL)
	if _layers[&"coda"].mesh != null:
		var speed: float = velocity.length()
		_drag = lerpf(_drag, minf(speed * 0.12, 0.75) + sin(_time * (1.3 + speed)) * minf(0.03 + speed * 0.015, 0.1) + 0.03, 1.0 - exp(-7.0 * _step))
		var hang: float = -body.basis.get_euler().x if body.basis.y.y > 0.0 else 0.0
		var hinge := Vector2(5.0, 11.0) * VOXEL
		_hang(&"coda", Vector3(0.0, hinge.y, -hinge.x), maxf(maxf(_drag, hang), _clearance(behind, hinge, 8.0 * VOXEL, 0.0)))


func _hang(layer: StringName, hinge: Vector3, angle: float) -> void:
	_layers[layer].transform = Transform3D(Basis(Vector3.RIGHT, clampf(angle, -1.9, 1.9)), hinge - _rest[BODY])


## Una falda sta inclinata come la gamba più alta; qui di quanto si sposta in fuori perché tutti i punti le restino dietro.
## Si guarda di fianco: x è in fuori, y in alto.
static func _lifted(points: PackedVector2Array, hinge: Vector2, angle: float) -> Vector2:
	var along := Vector2(sin(angle), -cos(angle))
	var out := Vector2(cos(angle), sin(angle))
	var lift: float = 0.0
	for point: Vector2 in points:
		var away: Vector2 = point - hinge
		if away.dot(along) < (FLAP + 0.4) * VOXEL:
			lift = maxf(lift, away.dot(out) + 1.02 * VOXEL)
	return out * minf(lift, 4.0 * VOXEL)


## Di quanto deve aprirsi un telo appeso a [param hinge], lungo [param length] e spesso [param thickness], perché tutti i punti gli restino dietro.
## Si guarda di fianco: x è in fuori, y in alto.
static func _clearance(points: PackedVector2Array, hinge: Vector2, length: float, thickness: float) -> float:
	var open: float = 0.0
	for point: Vector2 in points:
		var away: Vector2 = point - hinge
		var far: float = away.length()
		if far <= thickness + 0.001 or far > length:
			continue
		open = maxf(open, atan2(away.x, -away.y) + asin(thickness / far))
	return open


## La palla del flagello pende dalla catena: ha peso, resta indietro e nei colpi si distende.
func _swing_ball() -> void:
	var ball: MeshInstance3D = _layers[&"palla"]
	var handle: Transform3D = _nodes[WEAPON].transform
	var whole: Transform3D = global_transform if is_inside_tree() else transform
	var chain: float = 7.0 * VOXEL * scale.x
	var top: Vector3 = whole * handle * ball.position
	if _ball == Vector3.INF or _step > 0.2 or _ball.distance_to(top) > 2.0:
		_ball = top + Vector3.DOWN * chain
		_ball_speed = Vector3.ZERO
	var before: Vector3 = _ball
	_ball_speed = (_ball_speed + Vector3.DOWN * 14.0 * _step) * exp(-2.2 * _step)
	_ball += _ball_speed * _step
	# Non passa dentro il corpo né sotto il pavimento.
	var side := Vector2(_ball.x - whole.origin.x, _ball.z - whole.origin.z)
	if side.length() < 0.55 and side.length() > 0.001 and _ball.y - whole.origin.y < _height:
		side = side.normalized() * 0.55
		_ball = Vector3(whole.origin.x + side.x, _ball.y, whole.origin.z + side.y)
	_ball.y = maxf(_ball.y, whole.origin.y + 0.2)
	_ball = top + (_ball - top).normalized() * chain
	if _step > 0.0001:
		_ball_speed = ((_ball - before) / _step).limit_length(16.0)
	var down: Vector3 = (whole.basis.orthonormalized() * handle.basis).inverse() * (_ball - top).normalized()
	ball.basis = Basis(Quaternion(Vector3.DOWN, down)) if down.y < 0.999 else Basis(Vector3.RIGHT, PI)
