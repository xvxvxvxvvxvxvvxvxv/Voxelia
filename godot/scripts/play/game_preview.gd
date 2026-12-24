class_name GamePreview
extends Node
## La partita vera da fotografare: «--foto=gioco --zona=town --ora=9 --tappa=2 --parla=marcus».
## «--posto=20,36» sposta l'eroe, «--dietro=90» lo guarda da dietro mentre è girato di tanti gradi, «--zaino» apre lo zaino. Non salva niente.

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
	if line.has("figura"):
		game.trip.watcher.step(1.0, game.trip.battle.hero.at)
		if game.trip.watcher.is_here():
			game.trip.battle.hero.at = game.trip.watcher.at + (game.trip.battle.hero.at - game.trip.watcher.at).normalized() * 4.4
		for i: int in 90:
			await get_tree().process_frame
	if line.has("posto"):
		var place: PackedFloat64Array = line.text("posto").split_floats(",")
		game.trip.battle.hero.at = ZoneThing.middle(game.trip.battle.grid.free_near(Vector2i(roundi(place[0]), roundi(place[1]))))
	if line.has("dietro"):
		game.trip.battle.hero.facing = Vector2.from_angle(deg_to_rad(line.integer("dietro", 0)))
		game.trip.director.toggle_view()
	if line.has("zaino"):
		game.trip.interface.toggle_bag()
	if line.has("parla"):
		await _meet(line.text("parla"))
	remove_from_group(PhotoMode.BUSY_GROUP)


## Va accanto a qualcuno o a qualcosa e lo usa.
func _meet(id: String) -> void:
	for thing: ZoneThing in game.trip.outing.things:
		if thing.id == id or thing.to == id:
			var front: Vector2 = thing.at + (Vector2(1.2, 1.2) if thing.kind == ZoneThing.NPC else Vector2.ZERO)
			game.trip.battle.hero.at = ZoneThing.middle(game.trip.battle.grid.free_near(Vector2i(front)))
			for i: int in 20:
				await get_tree().process_frame
			game.trip.outing.interact(thing)
			break
	for i: int in 60:
		await get_tree().process_frame
	if game.trip.windows.top() is TalkWindow:
		(game.trip.windows.top() as TalkWindow).finish_line()
