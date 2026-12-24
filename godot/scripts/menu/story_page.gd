class_name StoryPage
extends MenuPage
## La gemma della Storia quando una partita c'è già: la scheda dell'eroe, «Continua» e quello che si può fare con il suo salvataggio.

signal continue_wanted
signal new_wanted
signal import_wanted
signal export_wanted

const SMALL_BOX := Rect2(96.0, 150.0, 800.0, 790.0)
## Il segno del focus sporge dal bottone: senza un po' d'aria la pagina che scorre lo taglierebbe.
const AIR: int = 10

var continue_button: Button
var new_button: Button
var import_button: Button
var export_button: Button
var _bench: MenuBench
var _journey: Journey
var _buttons := VBoxContainer.new()


## [param journey] è null se il salvataggio non si apre: [param store] dice perché.
func _init(bench: MenuBench, store: SaveStore, journey: Journey) -> void:
	super("Modalità Storia", grown(SMALL_BOX, 400.0))
	_bench = bench
	_journey = journey
	var card: Dictionary = store.summary()
	var found: SaveStore.Found = store.found
	if not card.is_empty():
		body.add_child(SaveCard.new(card))
	var trouble: String = {SaveStore.Found.RECOVERED: "menu.save.recovered", SaveStore.Found.BROKEN: "menu.save.broken", SaveStore.Found.NEWER: "menu.save.newer"}.get(found, "")
	if trouble != "":
		var note := ArtInterface.label(trouble, &"InkStrong" if journey == null else &"Ink")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(note)
	var margin := MarginContainer.new()
	for edge: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(edge, AIR)
	margin.add_child(_buttons)
	_buttons.add_theme_constant_override(&"separation", 14)
	body.add_child(margin)
	body.add_theme_constant_override(&"separation", 14)
	if journey != null:
		continue_button = _button("Continua", "menu.continue.help", continue_wanted, &"Primary")
	new_button = _button("new_hero.title", "menu.new.help" if journey != null else "menu.new.fresh", new_wanted)
	import_button = _button("menu.import", "menu.import.help", import_wanted)
	if journey != null:
		export_button = _button("Esporta l'eroe", "menu.export.help", export_wanted)
		var refusal: Phrase = HeroFile.refusal(journey)
		if refusal != null:
			# Resta raggiungibile: chi ci passa sopra legge il perché.
			export_button.disabled = true
			export_button.set_meta(&"help", refusal.key)


func _ready() -> void:
	super()
	visibility_changed.connect(_arrive)
	_arrive()


func _arrive() -> void:
	if is_visible_in_tree() and _journey != null:
		_bench.stand.show_hero(_journey.look, _journey.hero.backpack)
		_bench.stand.view = MenuStand.View.TURNING
		_bench.look_at_hero((_box.position.x + _box.size.x) / maxf(1.0, get_parent_area_size().x))


func _button(text: String, help: String, wanted: Signal, variant: StringName = &"") -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = variant
	button.set_meta(&"help", help)
	button.pressed.connect(func() -> void: wanted.emit())
	for moment: Signal in [button.focus_entered, button.mouse_entered]:
		moment.connect(func() -> void: explain(button.get_meta(&"help") as String))
	_buttons.add_child(button)
	return button
