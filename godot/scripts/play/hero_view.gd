class_name HeroView
extends FighterView
## L'eroe che si vede: a ogni mossa delle regole il suo gesto, e la scia della lama.

## Di quanto la lama esce dalla mano, in metri: da dove comincia la scia a dove finisce.
const BLADE := Vector2(0.3, 1.3)

## I gesti dell'originale e i nostri: fendente, rovescio, doppia punta, punta, dall'alto, giro, magia.
const GESTURES: Dictionary[String, StringName] = {
	"sw": &"slash_1", "bh": &"slash_2", "dl": &"stab_twice", "th": &"thrust", "ov": &"slash_3", "sp1": &"whirl", "ca": &"cast",
}

var trail := BladeTrail.new()
var _hero: HeroFighter
var _swinging: float = 0.0


func _init(fighter: HeroFighter, body: VoxelFigure) -> void:
	super(body, fighter.at, fighter.facing)
	_hero = fighter
	body.is_armed = true


func on_event(event: BattleEvent) -> void:
	match event.kind:
		&"swing":
			figure.play(GESTURES[event.what], event.seconds * event.scale, event.seconds)
			_turn = lerp_angle(_turn, atan2(event.direction.x, event.direction.y), 0.6)
			_swing(event.seconds * minf(1.0, event.scale + 0.3), Color("ffd98a") if event.is_strong else Color("f8f3e6"))
		&"lunge":
			figure.play(&"lunge", 0.1, 0.42)
			_swing(0.2, Color("bfe0ee"))
		&"roll":
			if event.what == "roll":
				figure.play(&"roll", 0.17, event.seconds + 0.04)
			trail.end()
			_swinging = 0.0
		&"charge_start":
			figure.play(&"charge", 0.45, 1.2, true)
		&"heavy":
			_play_heavy(event)
		&"hero_hurt":
			flash(Color(0.86, 0.16, 0.1, 0.45), 0.18)
			if _hero.blow == null and _hero.dash == null and not _hero.is_charging():
				figure.play(&"hurt", 0.12, 0.34)
		&"hero_died":
			figure.play(&"die", 0.5, 1.1, true)
		&"drink":
			figure.play(&"drink", 0.35, 0.8)


func _play_heavy(event: BattleEvent) -> void:
	match event.what:
		"dash":
			figure.play(&"lunge", 0.14, 0.5)
		"leap":
			figure.play(&"smash", event.seconds, event.seconds + 0.3)
		"slam":
			figure.play(&"smash", event.seconds, event.seconds + 0.34)
		"spin":
			figure.play(&"whirl", 0.14, 0.27 * maxi(1, event.amount) + 0.12)
		"nova":
			figure.play(&"cast", event.seconds, event.seconds + 0.35)
		_:
			figure.play(&"slash_3", 0.1, 0.45)
	_swing(event.seconds + (0.27 * event.amount if event.what == "spin" else 0.2), Color("ffc65a"))


func _swing(seconds: float, tone: Color) -> void:
	_swinging = seconds
	trail.begin(tone)


func show(between: float, facing: Vector2, velocity: Vector2, delta: float) -> void:
	super(between, facing, velocity, delta)
	if figure.motion() == &"charge" and not _hero.is_charging():
		figure.stop()
	if _swinging > 0.0:
		_swinging -= delta
		var hand: Node3D = figure.part(FigurePose.Part.HELD_RIGHT)
		if hand != null and _swinging > 0.0:
			var grip: Transform3D = hand.global_transform
			trail.add(grip * (Vector3.UP * BLADE.x), grip * (Vector3.UP * BLADE.y), figure.global_position)
		else:
			trail.end()
