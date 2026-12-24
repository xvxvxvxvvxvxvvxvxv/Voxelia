class_name NewHeroPage
extends MenuPage
## Il foglio dove nasce un eroe: nome, difficoltà e aspetto. L'eroe vero sta sul piatto del banco e cambia sotto gli occhi.

## È nato un eroe. Non è ancora salvato: ci pensa chi riceve il segnale.
signal born(journey: Journey)
## Si vuole portare un eroe dal gioco originale, invece di farne uno nuovo.
signal import_wanted

## L'ordine delle scelte: dal corpo ai vestiti. Le chiavi sono quelle di [HeroLook].
const ORDER: Array[StringName] = [&"sz", &"sk", &"ec", &"hs", &"hc", &"bd", &"tu", &"pa", &"ca", &"hh", &"xh"]
const CLOTHES: Array[StringName] = [&"tu", &"pa", &"ca"]
const FACE: Array[StringName] = [&"sk", &"ec", &"hs", &"hc", &"bd"]
const CLOAK: StringName = &"ca"
const FIRST_DIFFICULTY: int = 1
const DECEMBER: int = 12

var name_row: WordRow
var difficulty_row: ChoiceRow
var strip := DifficultyStrip.new()
var rows: Dictionary[StringName, OptionRow] = {}
var look: Dictionary[StringName, int] = HeroLook.standard()
var board: LetterBoard
var random_button := Button.new()
var begin_button := Button.new()
var _bench: MenuBench
var _dice: SeededRandom
var _backpack: Backpack = HeroSheet.newborn().backpack


## [param with_import]: in fondo c'è anche «Porta un eroe dall'originale» (quando non c'è ancora nessuna partita, e quindi nessun altro posto).
func _init(bench: MenuBench, with_import: bool = false) -> void:
	super("new_hero.title")
	_bench = bench
	_dice = SeededRandom.new(randi())
	name_row = WordRow.new("Nome", "new_hero.name.help", "new_hero.name.hint", Journey.NAME_LIMIT)
	name_row.board_wanted.connect(_open_board)
	_add(name_row, &"")
	var levels: PackedStringArray = []
	for level: Dictionary in GameTables.list("combattimento", "DFS"):
		levels.append(level["n"] as String)
	difficulty_row = ChoiceRow.new("Difficoltà", "", levels, FIRST_DIFFICULTY)
	difficulty_row.picked.connect(func(_index: int) -> void: _show_difficulty())
	_add(difficulty_row, &"")
	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 14)
	margin.add_theme_constant_override(&"margin_bottom", 10)
	margin.add_child(strip)
	body.add_child(margin)
	for key: StringName in ORDER:
		# Il cappellino si sceglie solo a dicembre, come nell'originale.
		if key != HeroLook.CHRISTMAS_HAT or Time.get_date_dict_from_system()["month"] == DECEMBER:
			_add(_row_of(key), key)
	if with_import:
		var bring := Button.new()
		bring.text = "menu.import"
		bring.theme_type_variation = &"Quiet"
		bring.pressed.connect(import_wanted.emit)
		bring.focus_entered.connect(explain.bind("menu.import.help"))
		bring.mouse_entered.connect(explain.bind("menu.import.help"))
		body.add_child(bring)
	random_button.text = "new_hero.random"
	random_button.pressed.connect(_throw_dice)
	random_button.focus_entered.connect(_look_at.bind(&""))
	random_button.focus_entered.connect(explain.bind("new_hero.random.help"))
	foot.add_child(random_button)
	begin_button.text = "new_hero.begin"
	begin_button.theme_type_variation = &"Primary"
	begin_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	begin_button.pressed.connect(_begin)
	begin_button.focus_entered.connect(_look_at.bind(&""))
	begin_button.focus_entered.connect(explain.bind("new_hero.begin.help"))
	foot.add_child(begin_button)
	_show_difficulty()


func _ready() -> void:
	super()
	visibility_changed.connect(_arrive)
	_arrive()


## Quando il foglio torna in vista (dopo una conferma annullata) sul piatto torna il suo eroe.
func _arrive() -> void:
	if is_visible_in_tree():
		_bench.stand.show_hero(look, _backpack)
		_look_at(&"")


func _add(row: OptionRow, key: StringName) -> void:
	row.looked_at.connect(func() -> void:
		explain(row.help))
	row.focus_entered.connect(_look_at.bind(key))
	body.add_child(row)


func _row_of(key: StringName) -> OptionRow:
	var options: Array = HeroLook.choices(key)
	var title: String = HeroLook.title(key).key
	var help: String = "new_hero.%s.help" % key
	var is_color: bool = options.any(func(option: Variant) -> bool: return option is String and (option as String).begins_with("#"))
	var row: OptionRow
	if is_color:
		row = SwatchRow.new(title, help, options, look[key], key in CLOTHES)
	else:
		# «Sì» nell'originale ha accanto un disegnino: qui le faccine non si usano.
		var words := PackedStringArray(options.map(func(option: String) -> String: return option.get_slice(" ", 0)))
		row = ChoiceRow.new(title, help, words, look[key])
	row.picked.connect(func(index: int) -> void:
		look[key] = index
		_bench.stand.dress(look)
		_look_at(key))
	rows[key] = row
	return row


## La telecamera segue la scelta: da vicino per il viso, di spalle per il mantello.
func _look_at(key: StringName) -> void:
	_bench.look_at_hero(covered(), key in FACE)
	_bench.stand.view = MenuStand.View.BACK if key == CLOAK else MenuStand.View.FACE if key in FACE else MenuStand.View.TURNING


## La parte dello schermo che sta sotto il foglio.
func covered() -> float:
	return (_box.position.x + _box.size.x) / maxf(1.0, get_parent_area_size().x)


func _show_difficulty() -> void:
	var level: int = difficulty_row.chosen
	strip.show_difficulty(level)
	difficulty_row.help = "new_hero.difficulty.%d" % level
	explain(difficulty_row.help)


func _throw_dice() -> void:
	look = HeroLook.random(_dice, look)
	for key: StringName in rows:
		# Le righe si aggiornano da sole; i vestiti si cambiano una volta sola, qui sotto.
		rows[key].set_block_signals(true)
		if rows[key] is SwatchRow:
			(rows[key] as SwatchRow).choose(look[key])
		else:
			(rows[key] as ChoiceRow).choose(look[key])
		rows[key].set_block_signals(false)
	_bench.stand.dress(look)
	_bench.stand.whirl()


func _begin() -> void:
	born.emit(Journey.newborn(name_row.text(), look, difficulty_row.chosen))


# ---------------------------------------------------------------- la cassetta delle lettere
func _open_board() -> void:
	board = LetterBoard.new(name_row.text(), Journey.NAME_LIMIT, "new_hero.name.hint")
	board.written.connect(name_row.write)
	board.closed.connect(func() -> void: board = null)
	(get_parent() as WindowStack).open(board)

