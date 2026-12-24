class_name ServiceDesk
extends RefCounted
## Chi fa i mestieri del regno: negozi, forgia, cure, letti, stanze, lezioni. Riceve quello che si chiede parlando ([Conversation]), apre la
## finestra giusta o fa il lavoro, e tiene i prezzi di oggi. Quello che il gioco non sa ancora fare lo toglie dalle conversazioni.
## Chi la usa la tiene viva per tutta la partita.

## Una riga da mostrare a chi non ha una conversazione aperta (il letto). Dentro una conversazione la risposta la dà chi parla.
signal told(text: String)
## Si è dormito nella propria stanza: è mattina. Se è venuto il sogno del Saggio lo dice [signal Services.slept].
signal slept
## È cambiato qualcosa che conviene salvare.
signal changed
## Il Bardo comincia a suonare, il Saggio apre il diario. Finché nessuno ascolta questi segnali le due opzioni non si vedono.
signal song_wanted
signal journal_wanted

## Il prezzo di una tecnica ha la sua sigla, e quindi la sua sorte del giorno.
const LESSON: String = "skl_"
const KEEPERS: Dictionary[StringName, StringName] = {&"shop": Shop.UGO, &"smith": Shop.BORIN, &"alchemist": Shop.MIRA, &"sell": Shop.ULRICO}
## Il campo del piccone fra le cose che porta un eroe dell'originale: così esportandolo ce l'ha ancora.
const PICKAXE: String = "pick"

var journey: Journey
var stack: WindowStack
var market: Market
var services: Services
## Il Maestro Dino insegna solo se in combattimento le tecniche si possono usare: chi le fa funzionare lo accende.
var teaches: bool = false
var _shops: Dictionary[StringName, Shop] = {}
var _dice: SeededRandom
## La conversazione in corso, se c'è: un riferimento debole.
var _talking: WeakRef = weakref(null)


func _init(whose: Journey, windows: WindowStack, dice: SeededRandom) -> void:
	journey = whose
	stack = windows
	_dice = dice
	market = Market.new(journey.clock, journey.hero)
	services = Services.new(market, dice, journey)
	_follow_story()
	journey.milestone.connect(_follow_story)
	journey.clock.day_began.connect(_on_day_began)


## I prezzi seguono la storia e la scelta fatta con il Re.
func _follow_story() -> void:
	market.stage = journey.story.stage
	market.path = journey.deeds.path()


## A mezzanotte i prezzi cambiano anche per chi sta parlando.
func _on_day_began(_day: int) -> void:
	var conversation := _talking.get_ref() as Conversation
	if conversation != null:
		conversation.refresh()


## Il negozio di qualcuno, con la vetrina di oggi com'era l'ultima volta che si è vista.
func shop_of(keeper: StringName) -> Shop:
	if not _shops.has(keeper):
		var luck := LootTable.new(_dice)
		var gear := func(level: int, at_least: int, slot: StringName, dice: SeededRandom) -> GearItem:
			luck.dice = dice
			return luck.gear(level, at_least, slot)
		var shop: Shop = Shop.from_data(Record.table(journey.shops, str(keeper)), keeper, market, gear, _dice)
		shop.sold_out = journey.sold
		shop.has_pickaxe = Record.number(journey.carried, PICKAXE) != 0.0
		shop.bought.connect(_on_bought)
		_shops[keeper] = shop
	return _shops[keeper]


# ---------------------------------------------------------------- le conversazioni
## Prende in carico una conversazione: i prezzi di oggi, solo quello che si può fare, e poi farlo. Da chiamare prima di aprire la finestra.
func attend(conversation: Conversation) -> void:
	conversation.clerk = _prepare.bind(conversation.npc_id)
	# Un riferimento debole: la conversazione non deve tenere viva se stessa.
	conversation.service_wanted.connect(_on_service_wanted.bind(weakref(conversation)))
	_talking = weakref(conversation)
	conversation.refresh()


func _on_service_wanted(option: TalkOption, from: WeakRef) -> void:
	serve(option, from.get_ref() as Conversation)


## Mette il prezzo di oggi su un'opzione. Falso se quel mestiere non si può ancora fare.
func _prepare(option: TalkOption, npc_id: String) -> bool:
	match option.kind:
		&"shop", &"smith", &"alchemist":
			return StringName(npc_id) == KEEPERS[option.kind]
		&"sell":
			return option.id == "res"
		&"heal", &"upgrade":
			return true
		&"inn":
			option.cost = Services.INN_PRICE
		&"motel":
			option.cost = services.room_price()
		&"learn":
			option.cost = market.price(LESSON + option.id, option.cost)
			if not teaches or not option.is_enabled:
				return teaches
		&"song":
			return not song_wanted.get_connections().is_empty()
		&"journal":
			return not journal_wanted.get_connections().is_empty()
		_:
			return false
	if journey.hero.gold < option.cost:
		option.is_enabled = false
		option.note = Phrase.new("shop.short_of", [PriceMark.grouped(option.cost - journey.hero.gold)])
	return true


## Fa quello che si è chiesto. La conversazione si rilegge da sola appena questo metodo finisce.
func serve(option: TalkOption, conversation: Conversation) -> void:
	match option.kind:
		&"shop", &"smith", &"alchemist", &"sell":
			_open_shop(KEEPERS[option.kind], conversation)
		&"upgrade":
			var anvil := ForgeWindow.new(services, journey, conversation.name.text(), _face_of(conversation))
			anvil.improved.connect(changed.emit)
			_open(anvil, conversation)
		&"heal":
			services.heal()
			_done(conversation, Phrase.new(Services.HEALED))
		&"inn":
			_settle(conversation, services.rest_at_inn(), Phrase.new(Services.RESTED))
		&"motel":
			_settle(conversation, services.rent_room(), Phrase.new("service.room_rented", [journey.room]))
		&"learn":
			if journey.learn(option.id, option.cost):
				_done(conversation, Phrase.new("service.learned", [Phrase.new(Journey.skill(option.id)["n"] as String)]))
		&"song":
			song_wanted.emit()
		&"journal":
			journal_wanted.emit()


func _settle(conversation: Conversation, refusal: String, answer: Phrase) -> void:
	if refusal.is_empty():
		_done(conversation, answer)
	else:
		conversation.answer(Phrase.new(refusal))


func _done(conversation: Conversation, answer: Phrase) -> void:
	conversation.answer(answer)
	changed.emit()


func _open_shop(keeper: StringName, conversation: Conversation) -> void:
	var shop: Shop = shop_of(keeper)
	var heading: String = "" if conversation.npc_id == str(keeper) else conversation.name.text()
	var stall := ShopWindow.new(shop, journey, stack, conversation.name.text(), _face_of(conversation), heading)
	stall.traded.connect(changed.emit)
	stall.closed.connect(_remember.bind(shop))
	_open(stall, conversation)
	_remember(shop)


## Comprando si spende: tornando a parlare i prezzi e quello che ci si può permettere si rileggono.
func _open(window: GameWindow, conversation: Conversation) -> void:
	var talking: WeakRef = weakref(conversation)
	stack.open(window)
	window.closed.connect(func() -> void:
		if talking.get_ref() != null:
			(talking.get_ref() as Conversation).refresh())


func _face_of(conversation: Conversation) -> String:
	var window := stack.top() as TalkWindow
	return window.model_name if window != null and window.conversation == conversation else ""


## La vetrina di un giorno dipende anche dal livello di quando la si è vista: si tiene nella partita.
func _remember(shop: Shop) -> void:
	if shop.keeper in [Shop.UGO, Shop.BORIN]:
		var seen: Dictionary = shop.to_data()
		journey.shops[str(shop.keeper)] = {"stamp": seen["stamp"], "stock_level": seen["stock_level"]}


func _on_bought(offer: Shop.Offer, _item: GearItem) -> void:
	match offer.kind:
		Shop.BAG:
			journey.bag = offer.count
		Shop.TOOL:
			journey.carried[PICKAXE] = 1.0


# ---------------------------------------------------------------- la stanza in affitto
## Il letto della propria stanza.
func sleep() -> void:
	var refusal: String = services.sleep()
	told.emit(tr(refusal if not refusal.is_empty() else Services.GOOD_MORNING))
	if refusal.is_empty():
		slept.emit()
		changed.emit()


## Il baule della propria stanza.
func open_stash() -> void:
	var chest := StashWindow.new(services, journey)
	chest.closed.connect(func() -> void:
		if chest.is_moved:
			changed.emit())
	stack.open(chest)
