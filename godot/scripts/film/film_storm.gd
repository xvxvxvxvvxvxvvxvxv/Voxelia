class_name FilmStorm
extends FilmCrown
## Il ricordo della tempesta: pioggia fuori dalle finestre, fulmini che entrano nella sala, e la Corona che pulsa di rosso.

const OUTSIDE: Array[Vector2] = [Vector2(-4.0, 8.0), Vector2(7.5, -5.0)]

var _rains: Array[FilmMotes] = []
var _dust := FilmMotes.new("dust", 4)
var _shadow := FilmMotes.new("shadow", 8)


func _init(scene: FilmScene) -> void:
	# Il primo ricordo ha la Corona sul piedistallo; dove sta lo dicono i dati, come comparsa.
	var at := Vector2(7.5, 2.6)
	for actor: FilmActor in scene.actors:
		if actor.id == "cor":
			at = actor.path[0]
	super(at + Vector2(0.0, 0.6), 0.8, true, 1.0, true)
	for i: int in OUTSIDE.size():
		var rain := FilmMotes.new("rain", 20 + i)
		rain.set_meta(&"at", OUTSIDE[i])
		add_child(rain)
		_rains.append(rain)
	add_child(_dust)
	add_child(_shadow)


func see(time: float) -> void:
	super(time)
	for rain: FilmMotes in _rains:
		rain.global_position = stage.spot(rain.get_meta(&"at") as Vector2, 5.0)
		rain.see(time + 3.0)
	_dust.global_position = stage.spot(Vector2(7.5, 6.0), 2.0)
	_dust.see(time)
	var mal: VoxelFigure = stage.cast.get("mal")
	if mal != null:
		_shadow.global_position = mal.global_position + Vector3.UP * 1.3
		_shadow.see(time, ramp(time, 4.5, 7.5) * 0.7)
	# Due bagliori ravvicinati, come un fulmine vero; il primo a 1,1 secondi e poi quando la Corona risponde.
	var bolt: float = 0.0
	for at: float in [1.1, 1.32, 5.0, 5.18, 7.3]:
		if time >= at:
			bolt += exp(-11.0 * (time - at))
	stage.air.strike(6.0 * bolt)
	stage.flash = 0.16 * minf(bolt, 1.0)
	stage.flash_tone = Color("dfe6ff")
