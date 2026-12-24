class_name DayLight
extends Node3D
## La luce del plastico secondo l'ora del mondo: il sole gira e si scalda, la sera si accendono i lampioni, di notte entra la luna.
## A mezzogiorno è la luce di [WorkshopDirection], che resta il riferimento. Sotto terra cambia niente.

const NOON := Color("ffe2b8")
const LOW_SUN := Color("ff9850")
const MOON := Color("93abff")
const NIGHT_AIR := Color("6076bc")
const DUSK_AIR := Color("d9a79c")
const BENCH := Color("2a1f18")
const BENCH_AT_NIGHT := Color("0f0d16")
const SUN: float = 2.5
const MOONLIGHT: float = 0.6
const AIR := Color("b9c4d8")
const AIR_ENERGY: float = 0.62
const NIGHT_AIR_ENERGY: float = 0.46
## Il sole va da est a ovest, e a metà strada sta dove lo vuole la Bottega.
const SUN_TURN := Vector2(20.0, -96.0)
const MOON_TURN := Vector2(12.0, -88.0)
## Fra queste ore la luce che fa ombra è il sole; fuori, la luna. Al cambio sono spenti tutti e due.
const SUN_HOURS := Vector2(5.7, 19.9)

var stage: ArtStage
var clock: WorldClock
var lamps: LampPool
var _shown: float = -1.0
var _shown_glow: float = -1.0


## Da creare dopo che la direzione ha vestito il palco.
func _init(on_stage: ArtStage, world_clock: WorldClock) -> void:
	stage = on_stage
	clock = world_clock
	if stage.plan != null:
		lamps = LampPool.new(stage.lights(), 30, 2.6 * stage.cave.lamps, 1.15, 4)
	elif stage.room != null:
		lamps = LampPool.new(stage.lights(), 24, 1.5 * stage.room.lamps, 1.2, 3)
	else:
		lamps = LampPool.new(stage.lights(), 26, 2.4, 1.35, 3)
	add_child(lamps)


func _exit_tree() -> void:
	VoxelLook.shine(1.0)


## Vero quando la luce dipende dall'ora.
func has_hours() -> bool:
	return stage.plan == null and (stage.room == null or not stage.room.is_dark)


## A ogni fotogramma: [param focus] è il punto guardato, in metri.
func show_all(delta: float, focus: Vector3) -> void:
	# Un decimo di minuto di gioco non si vede: la luce si tocca solo quando serve.
	if has_hours() and absf(clock.minutes - _shown) > 0.05:
		_shown = clock.minutes
		if stage.room != null:
			_light_room()
		else:
			_light_sky()
	lamps.follow(delta, focus)


## Quanto è alto il sole nella luce di tutti, da 0 a 1.
func sunshine() -> float:
	var hour: float = clock.hour()
	return smoothstep(5.9, 7.4, hour) * (1.0 - smoothstep(18.0, 19.6, hour))


func moonshine() -> float:
	var hour: float = clock.hour()
	return smoothstep(20.2, 21.6, hour) if hour > 12.0 else 1.0 - smoothstep(4.4, 5.5, hour)


func _light_sky() -> void:
	var hour: float = clock.hour()
	var dark: float = clock.darkness()
	var warm: float = clock.glow()
	var sun: DirectionalLight3D = stage.sun
	if hour >= SUN_HOURS.x and hour < SUN_HOURS.y:
		var path: float = clock.sun_path()
		sun.rotation_degrees = Vector3(-(17.0 + 29.0 * sin(PI * clampf(path, 0.0, 1.0))), lerpf(SUN_TURN.x, SUN_TURN.y, path), 0.0)
		sun.light_color = NOON.lerp(LOW_SUN, warm)
		sun.light_energy = ArtDirection.lit(SUN * sunshine())
	else:
		sun.rotation_degrees = Vector3(-50.0, lerpf(MOON_TURN.x, MOON_TURN.y, clock.moon_path()), 0.0)
		sun.light_color = MOON
		sun.light_energy = ArtDirection.lit(MOONLIGHT * moonshine())
	var air: Environment = stage.air.environment
	air.ambient_light_color = AIR.lerp(DUSK_AIR, warm * 0.6).lerp(NIGHT_AIR, dark)
	air.ambient_light_energy = lerpf(AIR_ENERGY, NIGHT_AIR_ENERGY, dark)
	air.background_color = BENCH.lerp(BENCH_AT_NIGHT, dark)
	lamps.strength = smoothstep(0.05, 0.7, dark)
	# Il riflesso nell'acqua di una luce bassa è un faro bianco in mezzo alla fontana.
	sun.light_specular = 0.5 * clampf(sin(PI * clock.sun_path()), 0.0, 1.0) if sunshine() > 0.0 else 0.0
	_shine(lamps.strength)


## In una stanza il sole entra dalle finestre: la sera resta la luce delle fiamme, più calda e più forte.
func _light_room() -> void:
	var room: RoomLight = stage.room
	var dark: float = clock.darkness()
	var day: float = sunshine()
	stage.sun.light_color = room.sun_color.lerp(LOW_SUN, clock.glow() * 0.7) if day > 0.0 else MOON
	stage.sun.light_energy = ArtDirection.lit(room.sun_energy * day if day > 0.0 else 0.35 * moonshine())
	var air: Environment = stage.air.environment
	air.ambient_light_color = room.ambient_color.lerp(NIGHT_AIR, dark * 0.6)
	air.ambient_light_energy = room.ambient_energy * lerpf(1.0, 0.85, dark)
	air.background_color = BENCH.lerp(BENCH_AT_NIGHT, dark)
	lamps.strength = lerpf(1.0, 1.35, dark)


func _shine(evening: float) -> void:
	if absf(evening - _shown_glow) > 0.01:
		_shown_glow = evening
		VoxelLook.shine(lerpf(1.0, 1.7, evening), evening)
