class_name DifficultyStrip
extends HFlowContainer
## Che cosa cambia davvero con una difficoltà: cinque numeri presi dalle stesse tabelle che usa il combattimento, e il segno che dice se è
## un bene (foglia) o un male (mattone) per chi gioca.

const GOOD := Color("2f6b3f")
const BAD := Color("a32f22")
const ICON: float = 34.0
## Cinque in fila con le scritte normali; più grandi, vanno a capo.
const WIDE: float = 152.0
## Il segno, la didascalia, il campo della tabella e se averne di più conviene.
const EFFECTS: Array[Array] = [
	[&"heart", "difficulty.life", "hp", false], [&"attack", "difficulty.damage", "dm", false], [&"bag", "difficulty.loot", "lt", true],
	[&"crown", "difficulty.xp", "x", true]]

var values: Array[Label] = []


func _init() -> void:
	add_theme_constant_override(&"h_separation", 10)
	for effect: Array in EFFECTS:
		_entry(effect[0] as StringName, effect[1] as String)
	_entry(&"coin", "difficulty.fall")


func show_difficulty(index: int) -> void:
	var rules: Dictionary = GameTables.list("combattimento", "DFS")[index]
	for i: int in EFFECTS.size():
		var change: int = roundi(((rules[EFFECTS[i][2]] as float) - 1.0) * 100.0)
		values[i].text = "difficulty.same" if change == 0 else "%s%d%%" % ["+" if change > 0 else "−", absi(change)]
		_ink(values[i], 0 if change == 0 else 1 if (change > 0) == (EFFECTS[i][3] as bool) else -1)
	var fall: Label = values.back()
	var lost: int = roundi((1.0 - HeroSheet.GOLD_KEPT[index]) * 100.0)
	fall.text = "difficulty.fall.end" if rules.has("pm") else "difficulty.fall.free" if lost == 0 else Phrase.new("difficulty.fall.gold", [lost]).text()
	_ink(fall, 1 if lost == 0 else -1)


func _entry(icon: StringName, caption: String) -> void:
	var entry := VBoxContainer.new()
	entry.add_theme_constant_override(&"separation", 0)
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entry.custom_minimum_size.x = WIDE
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 8)
	var picture := TextureRect.new()
	picture.texture = Pictogram.texture(icon, WorkshopTheme.INK, Color(WorkshopTheme.INK, 0.35))
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.custom_minimum_size = Vector2(ICON, ICON)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(picture)
	var number := ArtInterface.label("", &"InkStrong")
	number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(number)
	values.append(number)
	entry.add_child(line)
	var name_label := ArtInterface.label(caption, &"Small")
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry.add_child(name_label)
	add_child(entry)


static func _ink(label: Label, verdict: int) -> void:
	ArtInterface.inked(label, GOOD if verdict > 0 else BAD if verdict < 0 else WorkshopTheme.INK)
