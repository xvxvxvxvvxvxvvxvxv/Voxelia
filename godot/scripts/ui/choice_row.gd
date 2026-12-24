class_name ChoiceRow
extends OptionRow
## Una scelta fra poche parole, tutte in vista: quella presa è un tassello in rilievo, le altre sono piatte.

var plaques: Array[Button] = []
var chosen: int = 0


## Con [param is_own_name] le voci restano scritte così in ogni lingua («English», «Italiano»).
func _init(text: String, explanation: String, options: PackedStringArray, current: int, is_own_name: bool = false) -> void:
	super(text, explanation)
	for gap: StringName in [&"h_separation", &"v_separation"]:
		side.add_theme_constant_override(gap, 8)
	for i: int in options.size():
		var plaque := Button.new()
		plaque.text = options[i]
		plaque.focus_mode = Control.FOCUS_NONE
		plaque.mouse_entered.connect(looked_at.emit)
		if is_own_name:
			plaque.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		plaque.pressed.connect(choose.bind(i))
		plaques.append(plaque)
		side.add_child(plaque)
	chosen = clampi(current, 0, options.size() - 1)
	_refresh()


func choose(index: int) -> void:
	if index == chosen:
		return
	chosen = index
	_refresh()
	picked.emit(chosen)


func step(direction: int) -> void:
	choose(clampi(chosen + direction, 0, plaques.size() - 1))


func confirm() -> void:
	choose((chosen + 1) % plaques.size())


func _refresh() -> void:
	for i: int in plaques.size():
		plaques[i].theme_type_variation = &"PlaqueOn" if i == chosen else &"Plaque"
