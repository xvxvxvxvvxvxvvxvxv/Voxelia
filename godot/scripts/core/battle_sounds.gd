class_name BattleSounds
extends RefCounted
## Fa sentire quello che succede in una [Battle]: quale suono, dove e con quanto ritardo, perché il colpo cada quando cade il danno.
## Che cosa suona lo dice [method cues], che non tocca né scene né altoparlanti.

const TILE: float = 1.6
const HARD: Array[String] = [
	"golem_cr", "golem_magma", "granchio", "scarabeo", "cavaliere", "cavaliere_vuoto", "anubi", "sfinge", "guerriero48", "guardia_reale",
	"sentinella88", "automa88", "guardia88", "aldric88", "vv_aldric", "vv_cieco", "a3_cav", "a3_corr_r", "spettro_cristallo", "lupo_cristallo", "ragno",
]
## Legno, e ossa: un colpo secco senza carne.
const DRY: Array[String] = ["radice88", "rovo88", "tomo88", "scheletro", "cavaliere_ossa", "sepolto88"]
## Chi tira frecce. Gli altri che colpiscono da lontano lanciano magie.
const ARCHERS: Array[String] = ["arciere"]
## Pistole e mitragliatrici: il loro sparo non c'è ancora, e una freccia al suo posto sarebbe una bugia.
const GUNNERS: Array[String] = ["pirata_pistola", "bandito_w", "soldato", "mitragliatrice"]


class Cue extends RefCounted:
	var sound: StringName
	var delay: float

	func _init(which: StringName, wait: float = 0.0) -> void:
		sound = which
		delay = maxf(0.0, wait)


var _battle: Battle
var _world: Node3D
var _director: AudioDirector


## Ascolta [param battle]; i suoni nascono dentro [param world], in caselle da 1,6 metri.
func _init(battle: Battle, world: Node3D, director: AudioDirector) -> void:
	_battle = battle
	_world = world
	_director = director
	battle.happened.connect(_on_happened)


func stop() -> void:
	_battle.happened.disconnect(_on_happened)


func _on_happened(event: BattleEvent) -> void:
	for cue: Cue in cues(event, _director.catalog):
		_director.play_at(cue.sound, Vector3(event.at.x * TILE, 1.0, event.at.y * TILE), cue.delay, _world)


## I suoni di un fatto. Ogni file dice dopo quanto arriva il suo colpo: chi parte prima del danno aspetta la differenza.
static func cues(event: BattleEvent, catalog: AudioCatalog) -> Array[Cue]:
	var list: Array[Cue] = []
	match event.kind:
		&"swing":
			# «ca» è il gesto del bastone: lì suona il dardo.
			if event.what != "ca":
				list.append(_falling(&"fendente_pesante" if event.is_strong else &"fendente", event.seconds * event.scale, catalog))
		&"heavy":
			list.append(_falling(&"affondo" if event.what == "dash" else &"colpo_caricato", event.seconds, catalog))
		&"lunge":
			list.append(_falling(&"affondo", event.seconds, catalog))
		&"hit":
			# Fuoco, veleno e scintille fanno danno ma non sono un colpo d'arma.
			if event.what.is_empty():
				list.append(Cue.new(_blow_on(event.foe)))
				if event.is_critical:
					list.append(Cue.new(&"critico"))
		&"parry", &"immune":
			list.append(Cue.new(&"parata"))
		&"bolt", &"chain":
			list.append(Cue.new(&"magia"))
		&"shot":
			if not event.foe.kind in GUNNERS:
				list.append(Cue.new(&"arco" if event.foe.kind in ARCHERS else &"magia"))
		&"windup", &"charge_warning":
			list.append(Cue.new(&"avviso_nemico"))
		&"whiff":
			list.append(Cue.new(&"fendente"))
		&"perfect_dodge":
			list.append(Cue.new(&"schivata_perfetta"))
		&"perfect_blow":
			list.append(Cue.new(&"colpo_perfetto"))
		&"roll":
			list.append(Cue.new(&"capriola"))
		&"hero_hurt":
			list.append(Cue.new(&"eroe_colpito"))
		&"drink":
			list.append(Cue.new(&"pozione"))
		&"foe_died":
			list.append(Cue.new(&"morte_nemico"))
	return list


static func _falling(sound: StringName, contact: float, catalog: AudioCatalog) -> Cue:
	return Cue.new(sound, contact - catalog.sounds[sound].impact)


static func _blow_on(foe: Foe) -> StringName:
	if foe.kind in HARD:
		return &"colpo_metallo"
	return &"colpo_legno" if foe.kind in DRY else &"colpo_carne"
