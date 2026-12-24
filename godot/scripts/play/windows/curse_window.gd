class_name CurseWindow
extends MenuPage
## Sulla soglia di un dungeon: quali maledizioni accettare, e quanto bottino in più danno.

## [param enters] falso: si resta fuori.
signal decided(enters: bool, curses: Array[StringName])

## Da questa somma in su il boss lascia anche un oggetto epico.
const RICH: float = LootTable.CURSED_WELL

var toggles: Dictionary[StringName, ChoiceRow] = {}
var plain_button := Button.new()
var cursed_button := Button.new()
var _curses: Array[Curse] = Curse.all()
var _chosen: Dictionary[StringName, bool] = {}
var _sum: Label = ArtInterface.label("", &"InkStrong")
var _is_decided: bool = false


## [param accepted] sono quelle della volta prima.
func _init(place: String, accepted: Array[StringName] = []) -> void:
	super("curses.title")
	var intro: Label = ArtInterface.label("curses.intro", &"Ink")
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var where: Label = ArtInterface.label(place, &"Heading")
	body.add_child(where)
	body.add_child(intro)
	for curse: Curse in _curses:
		_chosen[curse.id] = curse.id in accepted
		var row := ChoiceRow.new(curse.title, curse.text, ["settings.off", "settings.on"], int(_chosen[curse.id]))
		row.picked.connect(func(at: int) -> void:
			_chosen[curse.id] = at == 1
			_add_up())
		row.looked_at.connect(func() -> void: explain("%s %s" % [tr(curse.text), tr("curses.bonus").format([roundi(curse.bonus * 100.0)])]))
		toggles[curse.id] = row
		body.add_child(row)
	_sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sum.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	body.add_child(_sum)
	var answers := VBoxContainer.new()
	answers.add_theme_constant_override(&"separation", 16)
	body.add_child(answers)
	for entry: Array in [[plain_button, "Entra senza maledizioni", &"Primary"], [cursed_button, "Entra maledetto", &"Button"]]:
		var button: Button = entry[0]
		button.text = entry[1]
		button.theme_type_variation = entry[2]
		answers.add_child(button)
	plain_button.pressed.connect(func() -> void: _decide(true, []))
	cursed_button.pressed.connect(func() -> void: _decide(true, chosen()))
	back.text = "Resta fuori"
	_add_up()


## Si comincia dalla risposta più semplice: chi non vuole pensarci preme e va.
func _ready() -> void:
	super()
	_add_up()
	plain_button.grab_focus()


func chosen() -> Array[StringName]:
	var list: Array[StringName] = []
	for curse: Curse in _curses:
		if _chosen[curse.id]:
			list.append(curse.id)
	return list


func _add_up() -> void:
	var bonus: float = Curse.bonus_of(chosen())
	cursed_button.disabled = chosen().is_empty()
	_sum.text = tr("Nessuna maledizione") if chosen().is_empty() else tr("curses.bonus").format([roundi(bonus * 100.0)])
	if bonus >= RICH:
		_sum.text += " " + tr("curses.rich")


func _decide(enters: bool, list: Array[StringName]) -> void:
	if _is_decided:
		return
	_is_decided = true
	leave()
	decided.emit(enters, list)


func _on_leave() -> void:
	if not _is_decided:
		_is_decided = true
		decided.emit(false, [] as Array[StringName])
