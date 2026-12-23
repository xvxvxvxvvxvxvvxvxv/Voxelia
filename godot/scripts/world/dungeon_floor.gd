class_name DungeonFloor
extends RefCounted
## Un piano di dungeon generato: terreno, stanze e che cosa c'è dentro. Solo dati: chi lo mostra è un'altra cosa.

const NOWHERE := Vector2i(-1, -1)


## Una stanza e il suo compito («fungaia», «cappella»…).
class Room extends RefCounted:
	var area: Rect2i
	var center: Vector2i
	var shape: String = "rect"
	var kind: String = ""
	var cells: Array[Vector2i] = []


## Qualcuno o qualcosa con un nome, al suo posto.
class Placement extends RefCounted:
	var id: String
	var cell: Vector2i

	func _init(what: String, where: Vector2i) -> void:
		id = what
		cell = where


var dungeon: String = ""
var number: int = 1
## Quante volte il dungeon è già stato finito: a ogni ciclo i piani cambiano e i nemici crescono.
var run: int = 0
## Il livello dei nemici prima di tenere conto dell'eroe.
var level: int = 1
var is_last: bool = false

var grid: TileGrid
## Lo stile del pavimento di ogni casella, vuoto dove è quello semplice.
var floor_styles: PackedStringArray = []
var rooms: Array[Room] = []
## La stanza in fondo, dove sta il boss o la scala che scende.
var sanctuary := Rect2i()

## Dove compare l'eroe che arriva dall'alto.
var arrival: Vector2i = NOWHERE
var way_up: Vector2i = NOWHERE
var way_up_to: String = ""
var way_down: Vector2i = NOWHERE
var way_down_to: String = ""

var boss: Placement = null
var enemies: Array[Placement] = []
var chests: Array[Vector2i] = []
## Le torce stanno negli angoli delle stanze, in caselle con la virgola.
var torches: PackedVector2Array = []
var lore: Placement = null
## Le due leve che aprono la grata della scala. Vuoto se la scala è aperta.
var levers: Array[Vector2i] = []
