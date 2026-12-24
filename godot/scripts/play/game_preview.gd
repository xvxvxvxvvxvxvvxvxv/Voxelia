class_name GamePreview
extends Node
## La partita vera da fotografare: «--foto=gioco --zona=town --ora=9 --tappa=2 --parla=marcus». Non salva niente.

var game: Game


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	var line := CommandLine.of_game()
	var journey: Journey = Journey.newborn("Ada", HeroLook.standard(), 1)
	journey.clock.minutes = line.integer("ora", 9) * 60.0
	if line.integer("tappa", 0) > 0:
		journey.swear()
		journey.story.step = line.integer("tappa", 1) - 1
	game = Game.new(journey)
	game.first_zone = line.text("zona", Journey.HOME_ZONE)
	add_child(game)
	while game.is_travelling:
		await get_tree().process_frame
	if line.has("parla"):
		await _meet(line.text("parla"))
	remove_from_group(PhotoMode.BUSY_GROUP)


## Va accanto a qualcuno o a qualcosa e lo usa.
func _meet(id: String) -> void:
	for thing: ZoneThing in game.trip.outing.things:
		if thing.id == id or thing.to == id:
			game.trip.battle.hero.at = Vector2(game.trip.battle.grid.free_near(Vector2i(thing.at))) + Vector2(0.5, 0.5)
			await get_tree().process_frame
			game.trip.outing.interact(thing)
			break
	for i: int in 60:
		await get_tree().process_frame
	if game.trip.windows.top() is TalkWindow:
		(game.trip.windows.top() as TalkWindow).finish_line()
