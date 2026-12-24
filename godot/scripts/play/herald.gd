class_name Herald
extends Node
## Mostra una cosa alla volta fra quelle che la storia vuole raccontare: filmati e pagine, nell'ordine in cui arrivano. Un filmato chiude le
## finestre aperte; una pagina si apre sopra a quella con cui si sta parlando. In mezzo a uno scontro le pagine aspettano un momento di calma.

## Sta per aprirsi qualcosa: chi ha lo zaino aperto lo chiuda.
signal opening
signal film_changed(is_on: bool)

## Per quanto si aspetta, al massimo, che lo scontro finisca.
const PATIENCE: float = 6.0

var windows: WindowStack
## [code]func(id: String) -> GameWindow[/code]: chi sa fare un filmato. Senza, o se restituisce null, si passa oltre.
var make_film := Callable()
## [code]func() -> bool[/code]: vero se adesso si può leggere in pace.
var is_calm := Callable()
## Fermo: si sta cambiando zona.
var is_held: bool = false
var _queue: Array[Item] = []
var _open: GameWindow


class Item extends RefCounted:
	var film: String = ""
	var page: Callable
	## Secondi veri prima di cominciare, e quanto si aspetta ancora la calma.
	var wait: float = 0.0
	var patience: float = PATIENCE


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func add_film(id: String) -> void:
	var item := Item.new()
	item.film = id
	# Il frammento si vede salire prima che cominci il suo ricordo.
	item.wait = Films.SHARD_DELAY if id.begins_with(Journey.SHARD_FILM) else 0.0
	_queue.append(item)


func add_page(title: Phrase, note: Phrase, text: Phrase) -> void:
	var item := Item.new()
	item.page = PageWindow.of.bind(title, note, text, seal_of(title, note))
	_queue.append(item)


## Vero se c'è qualcosa in vista o in attesa.
func is_busy() -> bool:
	return is_showing() or not _queue.is_empty()


func is_showing() -> bool:
	return _open != null


## Il sigillo dice da dove viene una pagina.
static func seal_of(title: Phrase, note: Phrase) -> StringName:
	if note != null:
		return &"skull" if note.key == "journal.page" else &""
	if title.key.begins_with("Frammento della Corona") or title.key == "La missione del Re":
		return &"crown"
	var secrets: Dictionary = GameTables.table("segreti", "SECD")
	return &"" if secrets.values().any(func(one: Array) -> bool: return one[4] == title.key) else &"story"


func _process(delta: float) -> void:
	if _queue.is_empty() or is_held or is_showing() or windows == null:
		return
	var next: Item = _queue[0]
	var real: float = delta / maxf(Engine.time_scale, 0.001)
	next.wait -= real
	if next.wait > 0.0:
		return
	if next.film != "":
		_queue.pop_front()
		_start_film(next.film)
		return
	if not windows.is_open() and next.patience > 0.0 and is_calm.is_valid() and not (is_calm.call() as bool):
		next.patience -= real
		return
	_queue.pop_front()
	_show(next.page.call() as GameWindow)


func _start_film(id: String) -> void:
	var film: GameWindow = make_film.call(id) as GameWindow if make_film.is_valid() else null
	if film == null:
		return
	windows.close_all()
	film.closed.connect(film_changed.emit.bind(false))
	film_changed.emit(true)
	_show(film)


func _show(window: GameWindow) -> void:
	opening.emit()
	_open = window
	window.closed.connect(func() -> void: _open = null)
	windows.open(window)
