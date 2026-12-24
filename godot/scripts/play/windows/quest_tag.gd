class_name QuestTag
extends KraftSheet
## Il cartellino di una missione, appuntato accanto a chi parla: a che punto è (un timbro), che cosa vuole, quanto paga.

const STATES: Dictionary[StringName, String] = {&"offered": "Nuova missione", &"active": "quest.active", &"ready": "quest.ready"}
const TONES: Dictionary[StringName, Color] = {&"offered": Color("9c2c1d"), &"active": Color("6b4a31"), &"ready": Color("2f6b2c")}

var _column := VBoxContainer.new()


func _init(quest: Conversation.QuestCard) -> void:
	super(Color("dcbb8a"))
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_theme_constant_override(&"separation", 4)
	_column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_column.offset_left = 26.0
	_column.offset_right = -24.0
	_column.offset_top = 18.0
	_column.offset_bottom = -20.0
	add_child(_column)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_child(top)
	var stamp := PanelContainer.new()
	stamp.theme_type_variation = &"Stamp"
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stamp.self_modulate = TONES[quest.state] / WorkshopTheme.STAMP
	stamp.add_child(ArtInterface.inked(ArtInterface.label(STATES[quest.state], &"StampText"), TONES[quest.state]))
	stamp.resized.connect(func() -> void: stamp.pivot_offset = stamp.size * 0.5)
	stamp.rotation = deg_to_rad(-2.5)
	top.add_child(stamp)
	var title: Label = _wrapped(quest.title.text(), &"Heading")
	title.add_theme_constant_override(&"line_spacing", -6)
	_column.add_child(title)
	_column.add_child(_wrapped(quest.text.text(), &"Ink"))
	if quest.progress != null:
		_column.add_child(_wrapped(tr("quest.so_far").format([quest.progress.text()]), &"InkStrong"))
	var prize := HBoxContainer.new()
	prize.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prize.add_theme_constant_override(&"separation", 10)
	_column.add_child(prize)
	prize.add_child(ArtInterface.label("quest.reward", &"Small"))
	prize.add_child(PriceMark.new(quest.reward.x))
	var gap := Control.new()
	gap.custom_minimum_size.x = 8.0
	prize.add_child(gap)
	prize.add_child(ArtInterface.label("+%d" % quest.reward.y, &"PriceText"))
	prize.add_child(InkSign.new(&"star", 28.0, Color("7a4d12"), Color("f0c65a")))
	_column.minimum_size_changed.connect(func() -> void: custom_minimum_size.y = _column.get_combined_minimum_size().y + 38.0)


func _draw() -> void:
	super()
	# Lo spillo che lo tiene fermo.
	var at := Vector2(size.x - 34.0, 28.0)
	draw_circle(at + Vector2(2.0, 4.0), 11.0, Color(0.1, 0.05, 0.02, 0.35), true, -1.0, true)
	draw_circle(at, 11.0, Color("5b3a12"), true, -1.0, true)
	draw_circle(at, 9.0, WorkshopCraft.BRASS, true, -1.0, true)
	draw_circle(at - Vector2(3.0, 3.0), 3.0, Color("fff0c0"), true, -1.0, true)


static func _wrapped(text: String, variant: StringName) -> Label:
	var node: Label = ArtInterface.label(text, variant)
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node
