class_name RoomLight
extends RefCounted
## Che luce c'è in una stanza: quanto sole entra, di che colore è la penombra, quanto contano le fiamme.

## Le stanze buie sono quelle dell'originale (tabella DARKZ): lì la luce la fanno le candele e l'eroe.
const DARK: PackedStringArray = ["cas_prigioni", "cas_passaggio", "cas_cripta", "tav_cantina", "tem_cripta"]
## Il carattere di ogni luogo: [sole, forza del sole, penombra, forza della penombra, forza delle fiamme].
const MOODS: Dictionary[String, Array] = {
	"": ["ffe2b8", 1.75, "b9b4c4", 0.62, 1.0],
	"in_castle": ["ffe6bc", 1.7, "a4b0d4", 0.55, 1.15],
	"in_smith": ["ffcf9a", 0.7, "8d7f8e", 0.5, 1.7],
	"in_tavern": ["ffcf94", 1.1, "b09a94", 0.55, 1.25],
	"in_temple": ["fff0d2", 2.3, "c9cede", 0.72, 0.9],
	"in_alch": ["f6ecc0", 1.5, "a9bda4", 0.6, 1.2],
	"in_house2": ["dfe2dc", 1.3, "a3a8b4", 0.6, 0.8],
	"in_library": ["ffe0b0", 1.3, "a9a4b4", 0.55, 1.1],
	"in_osservatorio": ["cdd6ff", 1.1, "8f9ac8", 0.6, 1.2],
	"in_casino": ["ffcfa0", 0.8, "9a86a4", 0.55, 1.4],
	"casino_vip": ["ffcfa0", 0.8, "9a86a4", 0.55, 1.4],
	"cas_cucine": ["ffdcae", 1.3, "b4a8a4", 0.58, 1.2],
	"cas_archivio": ["ffdcae", 1.0, "a8a0a0", 0.55, 1.2],
	"lib_archivio": ["ffdcae", 0.8, "9c98a4", 0.5, 1.3],
	"oss_cupola": ["c4ceff", 1.0, "8a94c8", 0.6, 1.2],
}
const DARK_MOOD: Array = ["a9bcff", 0.4, "8088ac", 0.42, 1.5]

var sun_color: Color
var sun_energy: float
var ambient_color: Color
var ambient_energy: float
## Moltiplica le luci dei modelli.
var lamps: float
var is_dark: bool


static func of(zone_id: String) -> RoomLight:
	var light := RoomLight.new()
	light.is_dark = zone_id in DARK
	var mood: Array = DARK_MOOD if light.is_dark else MOODS.get(zone_id, MOODS[""])
	light.sun_color = Color(mood[0] as String)
	light.sun_energy = mood[1]
	light.ambient_color = Color(mood[2] as String)
	light.ambient_energy = mood[3]
	light.lamps = mood[4]
	return light
