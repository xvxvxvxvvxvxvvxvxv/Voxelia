class_name GameCase
extends StoryCase
## Base delle prove sulla partita intera: un gioco vero su una cartella sua, e le mani di chi gioca.

## Le prove girano in più processi insieme: ognuno ha la sua cartella.
static var folder: String = "user://prove/partita_%d" % OS.get_process_id()
## Quanti millesimi si aspetta al massimo prima di dire che qualcosa non succede.
const PATIENCE: int = 9000

var game: Game
var hand := RealHand.new()
var has_left: bool = false
var films: Array[String] = []


## Un filmato che dura finché la prova non lo chiude: quelli veri hanno le loro prove.
class ShortFilm extends GameWindow:
	func _unhandled_input(event: InputEvent) -> void:
		super(event)


func before_each() -> void:
	await super()
	SaveStore.new(folder).erase()
	has_left = false
	films.clear()
	hand = RealHand.new()
	add_child(hand)


func after_each() -> void:
	SaveStore.new(folder).erase()
	DirAccess.remove_absolute(folder)
	InputDevice.current = InputDevice.Kind.KEYBOARD
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Engine.time_scale = 1.0
	await super()


## Comincia a giocare con la partita di adesso, in una zona qualunque, e aspetta che l'iride si apra.
func start(zone: String = Journey.HOME_ZONE) -> void:
	game = Game.new(journey, SaveStore.new(folder))
	game.first_zone = zone
	game.herald.make_film = func(id: String) -> GameWindow:
		films.append(id)
		return ShortFilm.new()
	game.left.connect(func() -> void: has_left = true)
	add_child(game)
	await settle()


func settle() -> void:
	# Chi parte lo fa al fotogramma dopo.
	await wait_frames(2)
	await until(func() -> bool: return not game.is_travelling, "il passaggio non finisce")


func until(is_true: Callable, otherwise: String) -> bool:
	var limit: int = Time.get_ticks_msec() + PATIENCE
	while Time.get_ticks_msec() < limit:
		if is_true.call():
			return true
		await wait_frames(1)
	fail(otherwise)
	return false


func trip() -> Expedition:
	return game.trip


func goal_tag() -> ObjectiveTag:
	return (trip().interface as WorkshopInterface).objective_tag


func top() -> GameWindow:
	return game.trip.windows.top()


## Mette l'eroe accanto a una cosa e aspetta che sia lei quella da usare.
func stand_by(thing: ZoneThing) -> void:
	var hero: HeroFighter = trip().battle.hero
	if trip().battle.grid.is_free(thing.at):
		hero.at = thing.at
	else:
		hero.at = Vector2(trip().battle.grid.free_near(Vector2i(thing.at))) + Vector2(0.5, 0.5)
	await until(func() -> bool: return trip().target == thing, "non si può usare %s: c'è %s, eroe %s, cosa %s, in attesa %s, finestra %s" % [thing.title, trip().target.title if trip().target != null else "niente", trip().battle.hero.at, thing.at, trip().is_waiting(), top()])


func way_to(zone: String) -> ZoneThing:
	for thing: ZoneThing in trip().outing.of_kind(ZoneThing.PORTAL):
		if thing.to == zone:
			return thing
	return null


## Va accanto a un passaggio e preme il tasto.
func take_way(zone: String) -> void:
	await stand_by(way_to(zone))
	await hand.key(KEY_R)


func person(id: String) -> ZoneThing:
	for thing: ZoneThing in trip().outing.of_kind(ZoneThing.NPC):
		if thing.id == id:
			return thing
	return null


## I nemici non disturbano: la prova riguarda altro.
func calm() -> void:
	for foe: Foe in trip().battle.foes:
		foe.is_passive = true
		foe.is_alert = false


func saved() -> Journey:
	return SaveStore.new(folder).load_journey()
