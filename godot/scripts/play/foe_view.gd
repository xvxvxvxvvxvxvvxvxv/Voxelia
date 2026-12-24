class_name FoeView
extends FighterView
## Un nemico che si vede: prepara il colpo sotto gli occhi del giocatore, con il cerchio rosso che si riempie ai suoi piedi.

## Quanto prima del tiro un arciere tende l'arco: le regole non danno preavviso, il corpo sì.
const DRAW_TIME: float = 0.45
const AFTER_DEATH: float = 1.1
## Oltre questa distanza dall'eroe, in caselle, il corpo sta fermo: non lo guarda nessuno.
const FAR: float = 26.0
## Un lupo è lungo: nelle regole è un cerchio, qui il muso deve fermarsi davanti all'eroe. Di quanto sta indietro il corpo, in metri.
const BEAST_SETBACK: float = 0.55

var foe: Foe
var ring: GroundRing
var is_gone: bool = false
var _dying: float = 0.0
var _is_drawing: bool = false


func _init(who: Foe, body: VoxelFigure) -> void:
	super(body, who.at, who.facing)
	foe = who
	if who.is_champion:
		body.scale = Vector3.ONE * 1.14


static func model_of(who: Foe, zone: String) -> VoxelModel:
	var local: String = "nemici/%s_%s" % [who.kind, zone.get_slice("@", 0)]
	return VoxelModel.named(local if ResourceLoader.exists(VoxelModel.path_of(local)) else "nemici/" + who.kind)


func _has_legs() -> bool:
	return figure.has_part(FigurePose.Part.LEG_LEFT) and not _is_beast()


func _is_beast() -> bool:
	return foe.kind == "lupo"


## Il gesto adatto al corpo: chi ha quattro zampe ha i suoi.
func _gesture(motion: StringName) -> StringName:
	return StringName("beast_" + motion) if _is_beast() else motion


func on_event(event: BattleEvent) -> void:
	match event.kind:
		&"windup":
			var wait: float = foe.windup_length()
			figure.play(&"smash" if _has_legs() else &"pounce", wait, wait + 0.36)
			_drop_ring()
			ring = GroundRing.new(event.radius * VoxelModel.TILE, GroundRing.RED)
			figure.get_parent().add_child(ring)
		&"strike", &"whiff", &"interrupted":
			_drop_ring()
			if event.kind == &"interrupted":
				figure.stop(0.08)
		&"shot":
			if figure.motion() not in [&"shoot", &"cast"] or figure.beat() < 0.6:
				figure.play(_ranged_motion(), 0.03, 0.4)
			_is_drawing = false
		&"hit", &"bleed":
			flash(Color(1.0, 0.95, 0.86, 0.42 if event.kind == &"hit" else 0.18), 0.12)
			if not foe.is_winding() and not foe.is_boss and event.kind == &"hit" and _dying <= 0.0:
				figure.play(_gesture(&"hurt") if _has_legs() or _is_beast() else &"pounce", 0.09, 0.28)
		&"dazed":
			figure.play(_gesture(&"stunned"), 0.5, 1.0)
		&"boss_move":
			if event.what in ["rain", "nova", "summon"]:
				figure.play(&"cast", 0.4, 0.9)
			elif event.what == "slam2":
				figure.play(&"smash", 0.7, 1.2)
		&"charge_warning":
			figure.play(&"charge", 0.4, 0.45)
		&"phase", &"enraged":
			figure.play(&"cheer", 0.5, 1.1)
		&"surrender":
			_drop_ring()
			figure.play(&"kneel", 0.5, 1.0, true)
		&"foe_died":
			_drop_ring()
			figure.play(_gesture(&"die"), 0.32, 0.7, true)
			_dying = AFTER_DEATH


func _ranged_motion() -> StringName:
	return &"shoot" if foe.kind == "arciere" else &"cast"


func _drop_ring() -> void:
	if ring != null:
		ring.queue_free()
		ring = null


func free_nodes() -> void:
	_drop_ring()
	figure.queue_free()


func show_foe(between: float, battle: Battle, delta: float) -> void:
	var is_near: bool = _to.distance_to(battle.hero.at) < FAR
	figure.visible = is_near
	figure.process_mode = Node.PROCESS_MODE_INHERIT if is_near else Node.PROCESS_MODE_DISABLED
	if _dying > 0.0:
		_dying -= delta
		# Chi cade affonda nel plastico: niente corpi che spariscono di colpo.
		if _dying < 0.35:
			figure.position.y = -0.5 * (1.0 - _dying / 0.35)
			figure.scale = Vector3.ONE * maxf(0.05, _dying / 0.35)
		is_gone = _dying <= 0.0
		return
	if not is_near:
		return
	show(between, foe.facing, foe.velocity, delta)
	var ground: Vector3 = figure.position
	if _is_beast():
		figure.position -= figure.basis.z.normalized() * BEAST_SETBACK
	figure.is_armed = foe.is_alert and not foe.is_ranged and _has_legs()
	figure.gaze = VoxelModel.spot(battle.hero.at, 1.3) if foe.is_alert else Vector3.INF
	if foe.is_stunned(battle.now()):
		if figure.motion() == &"":
			figure.play(_gesture(&"stunned"), 0.5, 1.0)
	elif figure.motion() == _gesture(&"stunned"):
		figure.stop()
	if foe.is_ranged and foe.is_alert and not _is_drawing and foe.pause_rest < DRAW_TIME and foe.pause_rest > 0.05 and foe.at.distance_to(battle.hero.at) <= foe.reach:
		_is_drawing = true
		figure.play(_ranged_motion(), foe.pause_rest, foe.pause_rest + 0.4)
	elif _is_drawing and figure.motion() == &"":
		_is_drawing = false
	if ring != null:
		ring.position = ground + Vector3.UP * 0.05
		ring.fill = clampf((battle.frame - foe.winding_since + between) * Battle.STEP / foe.windup_length(), 0.0, 1.0) if foe.is_winding() else 1.0
