class_name WeaponMoves
extends RefCounted
## Le mosse di un tipo di arma: catena di tre colpi, colpo caricato, affondo. I numeri vengono dalle tabelle dell'originale.

const ARC: StringName = &"arc"
const CIRCLE: StringName = &"circ"
const LINE: StringName = &"line"
const BOLT: StringName = &"proj"
const CHAIN: StringName = &"chain"
const WAVE: StringName = &"wave"
## A quale famiglia di affondo appartiene ogni tipo. Nell'originale si cercava nel nome dell'oggetto.
const LUNGE_FAMILY: Dictionary[StringName, String] = {
	&"dag": "Pugnale", &"swd": "Spada", &"kat": "Spada", &"sci": "Spada", &"gsw": "Spada", &"stc": "Stocco", &"spr": "Lancia", &"tri": "Lancia",
	&"hal": "Lancia", &"drl": "Lancia", &"axe": "Ascia", &"bip": "Ascia", &"ham": "Martello", &"mzc": "Martello", &"fla": "Martello",
	&"wrh": "Martello", &"stf": "Bastone", &"run": "Bastone", &"scy": "Falce", &"gla": "Falce",
}


## Un colpo: la forma che prende e che cosa lascia addosso.
class Blow extends RefCounted:
	var name: String
	var shape: StringName
	var reach: float
	## In gradi, per gli archi.
	var angle: float = 120.0
	var width: float = 0.8
	var factor: float
	var length: float
	## A che parte della durata arriva il colpo.
	var contact: float
	## Il gesto dell'originale: sw, bh, th, ov, sp1, dl, ca.
	var gesture: String
	var push: float = 0.0
	var pull: float = 0.0
	var jumps: int = 0
	var drain: float = 0.0
	## Secondi di sangue, stordimento, corazza spezzata, rallentamento.
	var bleed: float = 0.0
	var stun: float = 0.0
	var broken: float = 0.0
	var slow: float = 0.0


## Il colpo caricato: dash, leap, slam, spin, wave o nova.
class Heavy extends RefCounted:
	var kind: StringName
	var rest: float
	var turns: int = 1
	var landing: float = 0.0
	var blow: Blow


class Lunge extends RefCounted:
	var name: String
	var reach: float
	var factor: float
	var rest: float


static var _made: Dictionary[StringName, WeaponMoves] = {}

var type: StringName
var cost: float
var blows: Array[Blow] = []
var heavy: Heavy
var lunge: Lunge
var tint: Color


static func of(weapon: StringName) -> WeaponMoves:
	if not _made.has(weapon):
		_made[weapon] = WeaponMoves.new(weapon)
	return _made[weapon]


func _init(weapon: StringName) -> void:
	var book: Dictionary = GameTables.table("combattimento", "CBW")
	type = weapon if book.has(weapon) else &"swd"
	var entry: Dictionary = book[type]
	var rgb: PackedFloat64Array = (entry["c"] as String).split_floats(",")
	tint = Color(rgb[0] / 255.0, rgb[1] / 255.0, rgb[2] / 255.0)
	cost = GameTables.table("combattimento", "STW").get(type, 14.0)
	for source: Dictionary in entry["c3"]:
		var blow: Blow = _blow(source)
		blow.shape = StringName(source["sh"] as String)
		blow.length = source["d"]
		blow.contact = source["h"]
		blow.gesture = source["p"]
		blow.jumps = roundi(source.get("ch", 0.0) as float)
		blows.append(blow)
	var strong: Dictionary = entry["hv"]
	heavy = Heavy.new()
	heavy.kind = StringName(strong["k"] as String)
	heavy.rest = strong["cd"]
	heavy.turns = roundi(strong.get("n2", 1.0) as float)
	heavy.landing = strong.get("ar", 0.0)
	heavy.blow = _blow(strong)
	heavy.blow.shape = WAVE if heavy.kind == WAVE else CIRCLE
	if not strong.has("kb") and heavy.kind != &"dash":
		heavy.blow.push = 0.6
	var family: Dictionary = GameTables.table("combattimento", "LG")[LUNGE_FAMILY[type]]
	lunge = Lunge.new()
	lunge.name = family["n"]
	lunge.reach = family["r"]
	lunge.factor = family["m"]
	lunge.rest = family["cd"]


static func _blow(source: Dictionary) -> Blow:
	var blow := Blow.new()
	blow.name = source["n"]
	blow.reach = source["r"]
	blow.angle = source.get("a", 120.0)
	blow.width = source.get("w", 0.8)
	blow.factor = source["m"]
	blow.push = source.get("kb", 0.0)
	blow.pull = source.get("pull", 0.0)
	blow.drain = source.get("ls", 0.0)
	var leaves: Dictionary = source.get("st", {})
	blow.bleed = leaves.get("bld", 0.0)
	blow.stun = leaves.get("stn", 0.0)
	blow.broken = leaves.get("vul", 0.0)
	blow.slow = leaves.get("slw", 0.0)
	return blow


## Vero se [param foe] sta nella forma del colpo dato da [param from] verso [param direction].
static func covers(blow: Blow, foe: Foe, from: Vector2, direction: Vector2) -> bool:
	var to: Vector2 = foe.at - from
	var away: float = to.length()
	match blow.shape:
		CIRCLE:
			return away <= blow.reach + foe.radius
		ARC, WAVE:
			if away > blow.reach + foe.radius:
				return false
			return away < 0.7 or to.dot(direction) / away >= cos(deg_to_rad(blow.angle * 0.5))
		LINE:
			var along: float = to.dot(direction)
			return along > -0.4 and along <= blow.reach + foe.radius and absf(to.cross(direction)) <= blow.width * 0.5 + foe.radius
	return false
