class_name ReplacePage
extends MenuPage
## Prima di sostituire una partita si chiede due volte, come nell'originale. Il bottone già scelto è sempre quello che non tocca niente; il
## secondo si sblocca dopo un attimo, così un doppio clic non passa per sbaglio, e se non si decide in tempo la partita resta.

signal confirmed
## Non si è cancellato niente. [param why] è quello che conviene dire.
signal kept(why: Phrase)

const SMALL_BOX := Rect2(96.0, 250.0, 860.0, 560.0)
const LOCK: float = 1.5
const PATIENCE: float = 12.0

var danger := Button.new()
var step: int = 1
var _journey: Journey
var _bench: MenuBench
var _reason: String
var _left: float = PATIENCE
var _fuse: Control


## [param reason] dice perché si sostituisce, [param yes] è il bottone che va avanti. [param journey] è la partita che si perde, null se il
## salvataggio non si apre.
func _init(bench: MenuBench, store: SaveStore, journey: Journey, reason: Phrase, yes: String) -> void:
	super("Sovrascrivere la partita?", grown(SMALL_BOX, 560.0))
	_bench = bench
	_journey = journey
	body.add_theme_constant_override(&"separation", 18)
	_text(reason.text(), &"Ink")
	var card: Dictionary = store.summary()
	if card.is_empty():
		_text("menu.replace.unreadable", &"InkStrong")
	else:
		body.add_child(SaveCard.new(card, true))
	_text("menu.replace.warning", &"InkStrong")
	back.text = "menu.replace.keep"
	danger.text = yes
	danger.theme_type_variation = &"Quiet"
	danger.pressed.connect(_go_on)
	foot.add_child(danger)


func _ready() -> void:
	super()
	# Il tempo comincia a correre solo dalla seconda domanda.
	set_process(false)
	# Il primo comando è «tieni la partita»: chi preme due volte senza leggere non perde niente.
	back.grab_focus()
	if _journey != null:
		_bench.stand.show_hero(_journey.look, _journey.hero.backpack)
		_bench.stand.view = MenuStand.View.FACE
		_bench.look_at_hero((_box.position.x + _box.size.x) / maxf(1.0, get_parent_area_size().x))


func _text(text: String, variant: StringName) -> void:
	var label := ArtInterface.label(text, variant)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(label)


func _go_on() -> void:
	if step == 2:
		# Prima ci si toglie: chi riceve la conferma parla al foglio che c'era sotto.
		set_process(false)
		super.leave()
		confirmed.emit()
		return
	step = 2
	for old: Node in body.get_children():
		old.queue_free()
	_text("menu.replace.last", &"Big")
	var who := Phrase.new("I dati di questa partita")
	if _journey != null:
		who = Phrase.new("I dati di {0} (livello {1})", [_journey.hero_name, _journey.hero.level])
	_text(Phrase.new("menu.replace.forever", [who]).text(), &"InkStrong")
	_fuse = Control.new()
	_fuse.custom_minimum_size.y = 30.0
	_fuse.draw.connect(_draw_fuse)
	body.add_child(_fuse)
	danger.text = "Cancella i dati"
	danger.theme_type_variation = &"Primary"
	danger.disabled = true
	back.text = "Annulla"
	back.grab_focus()
	set_process(true)


func _process(delta: float) -> void:
	_left -= delta
	danger.disabled = _left > PATIENCE - LOCK
	_fuse.queue_redraw()
	if _left <= 0.0:
		_give_up(Phrase.new("Tempo scaduto: nessun dato cancellato."))


## Il tempo che resta: un filo rosso che si accorcia verso il suo chiodo.
func _draw_fuse() -> void:
	var middle: float = _fuse.size.y * 0.5
	var end := Vector2(14.0 + (_fuse.size.x - 28.0) * maxf(_left, 0.0) / PATIENCE, middle)
	_fuse.draw_line(Vector2(14.0, middle), Vector2(_fuse.size.x - 14.0, middle), Color(WorkshopTheme.INK, 0.2), 3.0, true)
	WorkshopThread.draw(_fuse, Vector2(14.0, middle), end)


func leave() -> void:
	_give_up(Phrase.new("Annullato: nessun dato cancellato."))


func _give_up(why: Phrase) -> void:
	if _is_leaving:
		return
	set_process(false)
	super.leave()
	kept.emit(Phrase.new("{0} {1}", [why, Phrase.new("La tua partita è al sicuro.")]))
