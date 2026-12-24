class_name StashWindow
extends StallWindow
## Il baule della stanza in affitto: sopra quello che c'è dentro, sotto lo zaino. Premendo su una cosa passa dall'altra parte.

const LANES: int = 8
const ROWS: int = 2

var services: Services
var chest: GoodsTray
var pack: GoodsTray
var main_button: Button
## Vero se si è spostato qualcosa: chiudendo conviene salvare.
var is_moved: bool = false
var _counts: Array[Label] = []
var _refusal: String = ""


func _init(work: Services, whose: Journey) -> void:
	super(whose, "", "", "")
	services = work


func _stock_up() -> void:
	tabs.hide()
	_left.hide()
	_title.text = tr("stash.name").format([journey.room])
	main_button = card.add_action(&"Primary", func() -> void: _move(_side().current()))
	chest = _lay_tray(144.0)
	pack = _lay_tray(454.0)
	for i: int in 2:
		var line := HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_theme_constant_override(&"separation", 16)
		ArtInterface.place(line, Rect2(48.0, 98.0 + i * 310.0, 884.0, 44.0))
		line.add_child(ArtInterface.label("stash.chest" if i == 0 else "stash.backpack", &"PlankTextLight"))
		_counts.append(ArtInterface.label("", &"PlankNoteLight"))
		_counts[i].auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		for text: Label in line.get_children() + [_counts[i]]:
			text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(_counts[i])
		desk.add_child(line)
	for side: GoodsTray in [chest, pack]:
		side.chosen.connect(_on_chosen.bind(side))
		side.used.connect(_move)
	# Si comincia da dove c'è qualcosa da prendere.
	_turn_to(pack if journey.stash.is_empty() else chest)


func _lay_tray(top: float) -> GoodsTray:
	var tray := GoodsTray.new(LANES, ROWS, false)
	var ratio: float = 892.0 / (tray.measure().x * GoodsCounter.UNIT)
	return add_tray(tray, Vector2((BENCH.x - 892.0) * 0.5, top), ratio)


## Il vassoio che si sta usando.
func _side() -> GoodsTray:
	return chest if chest.is_active else pack


func _refresh() -> void:
	var had_focus: bool = chest.has_focus() or pack.has_focus() or get_viewport().gui_get_focus_owner() == null
	var inside: Array[GearItem] = journey.stash.duplicate()
	inside.reverse()
	chest.lay(_as_goods(inside))
	pack.lay(_as_goods(hero.backpack.shown(&"", Backpack.Order.NEWEST)))
	_title.text = tr("stash.name").format([journey.room])
	_counts[0].text = tr("stash.count").format([journey.stash.size(), Services.STASH_SIZE])
	_counts[1].text = tr("stash.count").format([hero.backpack.items.size(), hero.backpack.capacity])
	# Finito un vassoio si passa all'altro.
	if _side().goods.is_empty() and not _other(_side()).goods.is_empty():
		_turn_to(_other(_side()))
	if had_focus and not _side().grab():
		close_button.grab_focus()
	_describe()


func _as_goods(items: Array[GearItem]) -> Array[Good]:
	var goods: Array[Good] = []
	for item: GearItem in items:
		goods.append(Good.of(item, hero.backpack.gain(item)))
	return goods


func _turn_to(side: GoodsTray) -> void:
	chest.is_active = side == chest
	pack.is_active = side == pack


func _other(side: GoodsTray) -> GoodsTray:
	return pack if side == chest else chest


func _on_chosen(_good: Good, side: GoodsTray) -> void:
	if side.has_focus():
		_turn_to(side)
		_refusal = ""
		_describe()


func _describe() -> void:
	card.wipe()
	var good: Good = _side().current()
	main_button.visible = good != null
	if good == null:
		card.add_note(tr("stash.nothing"), WorkshopTheme.INK)
		return
	card.add_title(good.name())
	card.add_kind(good.item)
	card.add_comparison(good.item, hero.backpack)
	if not _refusal.is_empty():
		card.add_note(tr(_refusal), WorkshopInterface.BAD)
	elif journey.stash.is_empty():
		card.add_note(tr("stash.empty"))
	main_button.text = "stash.take" if _side() == chest else "stash.put"


func _move(good: Good) -> void:
	if good == null:
		return
	_refusal = services.take_back(good.item) if _side() == chest else services.put_away(good.item)
	if _refusal.is_empty():
		is_moved = true
		_refresh()
	else:
		_describe()


func _link() -> void:
	super()
	if is_inside_tree() and pack != null and pack.picked_well() != null:
		chest.exit_below = pack.picked_well()


## I tasti delle linguette saltano da un vassoio all'altro.
func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if not _is_leaving and (event.is_action_pressed(&"tab_next") or event.is_action_pressed(&"tab_previous")):
		get_viewport().set_input_as_handled()
		_other(_side()).grab()


func _take_focus() -> void:
	if not _side().grab():
		super()
