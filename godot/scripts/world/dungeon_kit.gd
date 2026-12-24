class_name DungeonKit
extends RefCounted
## I pezzi con cui si monta un dungeon: ogni tema ha la sua cartella di modelli, e i codici dei piani vogliono dire la stessa cosa
## ovunque. Un tema nuovo è una cartella in più: quante varianti ha un pezzo si vede dai modelli che ci sono.

## La Tana, da dove si prende quello che un tema non ha di suo.
const COMMON: String = "tana/"
const FOLDERS: Dictionary[String, String] = {"cave": COMMON}
const OTHERS: String = "dungeon/"
## I codici dei piani, uguali a quelli dell'originale, e il pezzo che ci va.
const PIECES: Dictionary[String, String] = {
	",": "campfire", "m": "log", "{": "bones", "b": "../arredi/barrel", "k": "../arredi/crate",
	"ⓐ": "column", "ⓑ": "wisps", "ⓒ": "cerchio", "ⓓ": "islet", "ⓔ": "portale", "ⓕ": "brazier", "ⓘ": "bones", "ⓥ": "goldpile", "ⓩ": "crystals",
	"1": "totem", "2": "toadstool", "3": "cage", "ⓖ": "hut", "ⓗ": "spit", "ⓙ": "mushrooms", "ⓚ": "minecart", "ⓛ": "stalagmite",
	"4": "tomb", "5": "candles", "ⓜ": "sarcophagus", "ⓝ": "niche", "ⓞ": "pew", "ⓠ": "candelabrum", "ⓡ": "bookshelf", "ⓢ": "cell",
	"6": "stele", "7": "offering", "ⓣ": "idol", "ⓦ": "vase", "ⓧ": "spikes", "ⓨ": "royal_sarcophagus",
	"8": "shards", "9": "icicle", "Ⓐ": "spire", "Ⓑ": "frozen", "Ⓒ": "web",
	"0": "firebowl", "!": "chain", "A": "cold_anvil", "Ⓓ": "anvil", "Ⓔ": "hook", "Ⓕ": "obsidian", "Ⓖ": "furnace",
	"%": "small_coral", "?": "weed", "Ⓗ": "coral", "Ⓘ": "wreck", "Ⓙ": "sunken_column", "Ⓚ": "clam", "Ⓛ": "kelp", "Ⓜ": "jellyfish",
	"<": "void_crystal", ">": "rift", "Ⓝ": "bookshelf", "Ⓞ": "rune_pillar", "Ⓟ": "mirror", "Ⓠ": "void_island",
	"p": "plant", "Ⓡ": "serpent", "Ⓢ": "vine_pillar", "Ⓣ": "jade_lamp", "Ⓤ": "basin",
}
## Quelli che si possono girare a caso senza che sembrino messi male.
const ANY_TURN: String = "ⓐⓓm2{ⓘⓙⓛⓥⓩbk89ⒶⒻ%?ⒽⓁ<ⓆⓦⓂ"

static var _kits: Dictionary[String, DungeonKit] = {}

var folder: String
var _variants: Dictionary[String, PackedStringArray] = {}


static func of(theme: String) -> DungeonKit:
	if not _kits.has(theme):
		var kit := DungeonKit.new()
		kit.folder = FOLDERS.get(theme, OTHERS + theme + "/")
		_kits[theme] = kit
	return _kits[theme]


## I dungeon che hanno già i loro modelli.
static func built() -> PackedStringArray:
	var ready: PackedStringArray = []
	var dungeons: Dictionary = GameTables.table("dungeon", "DG")
	for id: String in dungeons:
		if DungeonKit.of(dungeons[id]["th"] as String)._has("fianco"):
			ready.append(id)
	return ready


static func is_built(dungeon: String) -> bool:
	return dungeon in built()


## I modelli di un pezzo: uno solo, o le sue varianti numerate. Se il tema non ce l'ha si guarda nella Tana.
func variants(piece: String) -> PackedStringArray:
	if not _variants.has(piece):
		var found: PackedStringArray = _in_folder(folder, piece)
		_variants[piece] = found if not found.is_empty() or folder == COMMON else _in_folder(COMMON, piece)
		if _variants[piece].is_empty():
			push_error("nessun modello per «%s» in %s" % [piece, folder])
	return _variants[piece]


## La variante numero [param number], che può essere più grande di quante ce ne sono.
func pick(piece: String, number: int) -> String:
	var all: PackedStringArray = variants(piece)
	return "" if all.is_empty() else all[number % all.size()]


## Vero se il tema ha questo pezzo nella sua cartella.
func _has(piece: String) -> bool:
	return not _in_folder(folder, piece).is_empty()


static func _in_folder(where: String, piece: String) -> PackedStringArray:
	var base: String = (where + piece).simplify_path()
	if ResourceLoader.exists(VoxelModel.path_of(base)):
		return [base]
	var found: PackedStringArray = []
	while ResourceLoader.exists(VoxelModel.path_of("%s_%d" % [base, found.size()])):
		found.append("%s_%d" % [base, found.size()])
	return found
