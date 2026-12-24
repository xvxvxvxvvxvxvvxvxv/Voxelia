class_name PlankButton
extends Button
## Un'asse di legno da premere, con dentro quello che serve: un segno, una riga che va a capo, un prezzo. Un bottone normale tiene una
## scritta sola; questo cresce con quello che ha in [member inside].

## Quanto scende sotto il dito: come lo spessore dei bottoni del tema.
const TRAVEL: float = 4.0

var inside := MarginContainer.new()


func _init(variant: StringName = &"Plank") -> void:
	theme_type_variation = variant
	auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(inside)
	inside.minimum_size_changed.connect(_fit)
	theme_changed.connect(_fit)
	button_down.connect(_sink.bind(TRAVEL))
	button_up.connect(_sink.bind(0.0))


func _sink(by: float) -> void:
	inside.offset_top = by
	inside.offset_bottom = by


## I margini sono quelli del bottone nel tema, così la scritta dentro sta dove starebbe la sua.
func _fit() -> void:
	var style: StyleBox = get_theme_stylebox(&"normal")
	for side: Array in [[&"margin_left", SIDE_LEFT], [&"margin_right", SIDE_RIGHT], [&"margin_top", SIDE_TOP], [&"margin_bottom", SIDE_BOTTOM]]:
		inside.add_theme_constant_override(side[0] as StringName, roundi(style.get_margin(side[1] as Side)))
	custom_minimum_size.y = inside.get_combined_minimum_size().y
