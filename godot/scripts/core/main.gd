class_name Main
extends Node
## Il primo nodo del gioco: legge la riga di comando e porta dal menu alla partita e ritorno.

const MENU: String = "res://scenes/menu/main_menu.tscn"
const MENU_MUSIC: StringName = &"menu"

## La schermata aperta in questo momento.
var current_screen: Node
## Dove sta la partita. Le prove ne usano un altro.
var store := SaveStore.new()
## Caricamento e prologo stanno qui, davanti a tutto.
var stack := WindowStack.new()
var _front := CanvasLayer.new()


func _ready() -> void:
	_front.layer = 90
	add_child(_front)
	_front.add_child(stack)
	var line := CommandLine.of_game()
	if line.has("lingua"):
		Settings.current.language = line.text("lingua")
	if line.has("foto"):
		var photo := PhotoMode.new()
		current_screen = photo
		add_child(photo)
		photo.run(line)
		return
	open_menu()


func open_menu() -> void:
	var menu: MainMenu = (load(MENU) as PackedScene).instantiate()
	menu.store = store
	menu.journey_chosen.connect(_play)
	menu.quit_wanted.connect(get_tree().quit)
	_show(menu)
	Audio.play_music(MENU_MUSIC)


## Dietro la schermata di caricamento si apre Aldoria e, se la partita è nuova, si montano i luoghi del prologo.
func _play(journey: Journey, is_new: bool) -> void:
	var game := Game.new(journey, store)
	game.starts_alone = false
	var film: FilmPlayer = FilmPlayer.new(Films.of(Films.PROLOGUE), journey) if is_new else null
	# Prima il mondo e poi il filmato, che ne prende in prestito i colori e li rimette com'erano.
	var works: Array[Callable] = [_show.bind(game)]
	var names: PackedStringArray = ["loading.work.world"]
	if film != null:
		journey.films_seen.append(Films.PROLOGUE)
		works.append_array(film.works())
		names.append_array(film.work_names())
		film.music_wanted.connect(func(track: String) -> void: game.sounds.play_film_music(track))
		film.finished.connect(game.begin)
	var loading := LoadingScreen.new(Phrase.new(ZoneData.title_of(Journey.HOME_ZONE)), Phrase.new("Il Regno Perduto"))
	loading.finished.connect(func() -> void:
		if film != null:
			stack.open(film)
			loading.leave()
		else:
			game.begin())
	game.left.connect(open_menu)
	stack.open(loading)
	loading.run(works, names)


func _show(screen: Node) -> void:
	if current_screen != null:
		# Via subito: per un altro fotogramma cambierebbe ancora musica e tempo.
		remove_child(current_screen)
		current_screen.queue_free()
	current_screen = screen
	add_child(screen)
