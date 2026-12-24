class_name TalkShowcase
extends Gallery
## Le finestre del gioco davanti al posto dove si aprono, con una partita d'esempio: serve alle foto e a provarle a mano (F6).
## Le scritte ingrandite si vedono con [code]--testo=160[/code].

## Le finestre col banco coprono metà schermo: chi si guarda sta nell'altra metà.
const BESIDE: Array[StringName] = [&"ugo", &"borin", &"mira", &"vendi", &"ulrico", &"potenzia", &"baule"]
## Per ogni foto: il posto e chi c'è. Dove sta e che faccia ha lo dicono i dati della zona.
const SCENES: Dictionary[StringName, Array] = {
	&"re": ["in_castle", "re"],
	&"pagina": ["in_castle", "ciambellano"],
	&"missione": ["in_smith", "borin"],
	&"domande": ["town", "moreau"],
	&"maestro": ["in_caserma", "dino"],
	&"dorme": ["in_house1", "rosa"],
	&"scelta": ["dungeon", ""],
	&"diario": ["in_castle", "re"],
	&"lapide": ["town", "moreau"],
	&"gatto": ["in_house2", "gatto"],
	&"ugo": ["town", "ugo"],
	&"borin": ["in_smith", "borin"],
	&"mira": ["in_alch", "mira"],
	&"vendi": ["town", "ugo"],
	&"ulrico": ["in_capanna", "cacciatore"],
	&"potenzia": ["in_smith", "borin"],
	&"affitto": ["in_motel", "portiere"],
	&"cura": ["in_temple", "lia"],
	&"baule": ["in_stanza4", ""],
}

@export var window: StringName = &"re"
var journey: Journey
var stack := WindowStack.new()
var _who: String = ""
var _model: String = ""
var _desk: ServiceDesk


func _ready() -> void:
	if SCENES.has(window):
		place = StringName(SCENES[window][0] as String)
		_who = SCENES[window][1]
	Settings.current.text_scale = CommandLine.of_game().integer("testo", 100) / 100.0
	super()
	journey = Journey.new(HeroSheet.sample())
	journey.hero_name = "Ada"
	if interface == null:
		return
	for old: Node in interface.root.get_children():
		if old is CanvasItem:
			(old as CanvasItem).hide()
	interface.root.add_child(stack)
	_look_at_them()
	_desk = ServiceDesk.new(journey, stack, SeededRandom.new(5))
	# Le lezioni nel gioco sono ancora spente: qui si guarda come starebbero.
	_desk.teaches = window == &"maestro"
	_open()


func _look_at_them() -> void:
	var at := Vector2(stage.focus.x, stage.focus.z) / VoxelModel.TILE
	var wanted: Array = ["nid", _who] if not _who.is_empty() else ["k", "stash"]
	if window != &"scelta":
		for one: ZoneData.Entity in ZoneData.from_file(str(place)).entities:
			if one.data.get(wanted[0], "") == wanted[1]:
				at = one.at
				_model = one.model
	stage.camera.go_to(VoxelModel.spot(at, 0.9), stage.camera.yaw, stage.camera.pitch - 4.0, 12.0, StallWindow.ASIDE if window in BESIDE else TalkWindow.ASIDE, true)


func _open() -> void:
	match window:
		&"scelta":
			var lord := Phrase.new("Grugnak, Re dei Goblin")
			var words := Phrase.new("«Basta… hai vinto. Fa' di me quello che vuoi.» La sua arma è a terra. Il bottino è lo stesso, ma quello che scegli resta nella storia{0}.", [""])
			stack.open(AskWindow.new(Phrase.new("ask.surrender", [lord]).text(), words.text(), ["Risparmialo", "Finiscilo"], -1,
					["Giurerà di non fare più del male e diventerà un tuo alleato ad Aldoria.", "Il regno sarà più sicuro, e la tua fama di guerriero crescerà."]))
		&"diario":
			var page: Array = GameTables.table("storia", "LORE")["piramide1"]
			stack.open(PageWindow.of(Phrase.new(page[0] as String), Phrase.new("journal.page", [5, 12]), Phrase.new(page[1] as String), &"skull"))
		&"lapide":
			var secret: Array = GameTables.table("segreti", "SECD").values()[2]
			stack.open(PageWindow.new(secret[4] as String, secret[5] as String, &"grave"))
		&"ugo", &"borin", &"mira", &"vendi", &"ulrico":
			_trade()
		&"potenzia":
			_give_upgrades()
			_serve(&"upgrade")
		&"cura":
			_serve(&"heal")
		&"affitto":
			_talk()
		&"baule":
			_fill_chest()
			_desk.open_stash()
		_:
			_talk()


func _trade() -> void:
	journey.swear()
	journey.herbs.assign({"legna": 14, "mela": 6, "lunare": 3, "ferro": 9, "gemma": 1, "grano": 22, "uova": 4})
	_serve(ServiceDesk.KEEPERS.find_key(StringName(_who)))
	if window == &"vendi":
		(stack.top() as ShopWindow).show_mode(ShopWindow.SELL)


## Parla con qualcuno e gli chiede un mestiere, come farebbe chi gioca.
func _serve(kind: StringName) -> void:
	_talk()
	var talk: Conversation = (stack.top() as TalkWindow).conversation
	talk.choose(talk.option(kind))
	var talking := stack.top() as TalkWindow
	if talking != null:
		talking.finish_line()


func _give_upgrades() -> void:
	var steps: Array[int] = [2, 0, 5, 1]
	for slot: StringName in journey.hero.backpack.worn:
		journey.hero.backpack.worn[slot].upgrade = steps[GearItem.SLOTS.find(slot)]


func _fill_chest() -> void:
	journey.room = 4
	var luck := LootTable.new(SeededRandom.new(8))
	for i: int in 19:
		journey.stash.append(luck.gear(6))


func _talk() -> void:
	if window != &"re":
		journey.swear()
	var talk := Conversation.new(journey, _who, window == &"dorme", SeededRandom.new(3))
	_desk.attend(talk)
	var talking := TalkWindow.new(talk, _model)
	stack.open(talking)
	if window == &"pagina":
		talk.choose(talk.option(&"listen"))
		talk.choose(talk.option(&"next"))
	talking.finish_line()
