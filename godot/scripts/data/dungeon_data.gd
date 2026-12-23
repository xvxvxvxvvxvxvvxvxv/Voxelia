class_name DungeonData
extends Resource
## Un dungeon: chi ci abita, quanto è profondo e come sono fatte le sue stanze.

@export var id: String = ""
## Il nome in italiano, che è anche la chiave della traduzione.
@export var title: String = ""
@export var level: int = 1
@export var floors: int = 1
@export var enemies: PackedStringArray = []
@export var boss: String = ""
## La zona da cui si entra.
@export var entrance: String = ""
@export var theme: String = ""
## I piani in cui si trova una pagina di diario.
@export var lore_floors: PackedInt32Array = []

@export_group("Stanze")
## Forme e compiti possibili: una forma scritta due volte esce il doppio.
@export var room_shapes: PackedStringArray = []
@export var room_kinds: PackedStringArray = []
## Il pavimento più comune.
@export var floor_style: String = ""
## Se il tema ha acqua, lava o vuoto con cui riempire le fosse.
@export var has_pits: bool = false
## Gli arredi sparsi dove c'è spazio, un codice per carattere.
@export var scattered_props: String = ""


## Mette insieme le tabelle dell'originale: DG, TH, DS55, DPROP, LORE.
static func from_tables(dungeon_id: String) -> DungeonData:
	var source: Dictionary = GameTables.table("dungeon", "DG")[dungeon_id]
	var data := DungeonData.new()
	data.id = dungeon_id
	data.title = source["n"]
	data.level = roundi(source["lv"] as float)
	data.floors = roundi(source["fls"] as float)
	data.enemies = source["en"]
	data.boss = source["boss"]
	data.entrance = source["ent"]
	data.theme = source["th"]
	var style: Dictionary = GameTables.table("dungeon", "DS55")[data.theme]
	data.room_shapes = style["sh"]
	data.room_kinds = style["ty"]
	data.floor_style = style["fl"]
	var colors: Dictionary = GameTables.table("zone", "TH")[data.theme]
	data.has_pits = colors.has("pool")
	data.scattered_props = GameTables.table("dungeon", "DPROP").get(data.theme, "")
	var lore: Dictionary = GameTables.table("storia", "LORE")
	for number: int in range(1, data.floors + 1):
		if lore.has(dungeon_id + str(number)):
			data.lore_floors.append(number)
	return data
