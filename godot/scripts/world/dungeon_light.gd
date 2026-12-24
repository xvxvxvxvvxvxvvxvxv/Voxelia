class_name DungeonLight
extends RefCounted
## Che luce c'è in un dungeon: il chiarore che scende dal banco, la penombra, le fiamme e il colore della roccia tagliata.

## Il carattere di ogni tema: [luce dall'alto, forza, penombra, forza, fiamme, taglio della roccia].
## Quelli dei dungeon non ancora costruiti sono un punto di partenza: si regolano guardando le foto.
const MOODS: Dictionary[String, Array] = {
	"cave": ["ffe2b8", 0.55, "8d8aa0", 0.5, 1.0, "c39a68"],
	"crypt": ["b4c6f0", 0.5, "7f8cb4", 0.5, 1.05, "8f93a4"],
	"pyr": ["ffdc9c", 0.8, "a8987c", 0.5, 1.0, "d8b474"],
	"ice": ["d0e8ff", 0.8, "8aa8d0", 0.62, 0.9, "a9c4d8"],
	"fire": ["ffb088", 0.4, "8a6468", 0.42, 1.25, "7a4a3a"],
	"sea": ["a0ece0", 0.55, "5c94a0", 0.55, 1.0, "5a8a88"],
	"void": ["c8a8ff", 0.45, "7468a8", 0.5, 1.1, "5c4a80"],
	"jade": ["c8ffd8", 0.6, "6c9c88", 0.5, 1.0, "5a9478"],
	"fonderia88": ["ffb888", 0.4, "8a6a60", 0.42, 1.25, "7a5a48"],
	"giardini88": ["d0ffe8", 0.7, "78a894", 0.55, 0.9, "6a9a80"],
	"archivio88": ["b8b0ff", 0.5, "7c78b0", 0.5, 1.1, "6a6494"],
	"trono88": ["c8e4ff", 0.55, "7c90b0", 0.5, 1.05, "7c8aa4"],
}

var sun_color: Color
var sun_energy: float
var ambient_color: Color
var ambient_energy: float
## Moltiplica le luci dei modelli.
var lamps: float
var cut_color: Color


static func of(theme: String) -> DungeonLight:
	var light := DungeonLight.new()
	var mood: Array = MOODS.get(theme, MOODS["cave"])
	light.sun_color = Color(mood[0] as String)
	light.sun_energy = mood[1]
	light.ambient_color = Color(mood[2] as String)
	light.ambient_energy = mood[3]
	light.lamps = mood[4]
	light.cut_color = Color(mood[5] as String)
	return light
