class_name AudioDirector
extends Node
## Autoload [code]Audio[/code]: musica a strati, suoni con varianti, volumi. Non decide quando suonare: glielo dicono la zona e la battaglia.

signal track_changed(track: StringName)
signal state_changed(state: StringName)

const MASTER: StringName = &"Master"
const MUSIC: StringName = &"Music"
const EFFECTS: StringName = &"Effects"
const AMBIENCE: StringName = &"Ambience"
const VOICES: StringName = &"Voices"
const INTERFACE: StringName = &"Interface"
## Quale preferenza regola quale canale.
const VOLUME_OF: Dictionary[StringName, StringName] = {
	MASTER: &"master_volume", MUSIC: &"music_volume", EFFECTS: &"effects_volume", AMBIENCE: &"ambience_volume", VOICES: &"voices_volume",
	INTERFACE: &"interface_volume",
}
## Quanto si abbassa la musica mentre qualcuno parla, e in quanto tempo.
const DUCK: float = -9.0
const DUCK_TIME: float = 0.4
const MUTE: float = -80.0
## Fin dove si sente un suono nel mondo, in metri, e fin dove resta pieno.
const HEARING: float = 48.0
const NEAR: float = 9.0
## Quanto aspettare, chiudendo il gioco, che il filo dell'audio lasci la musica: in millisecondi.
const LAST_BREATH: int = 60

var catalog: AudioCatalog
## Il brano che si sente adesso, o niente.
var deck: MusicDeck
var is_ducked: bool = false
var _wanted_track: StringName = &""
var _wanted_state: StringName = &""
var _duck: float = 0.0
var _duck_tween: Tween
var _dice := RandomNumberGenerator.new()
var _bags: Dictionary[StringName, Array] = {}
var _last: Dictionary[StringName, int] = {}
var _playing: Dictionary[StringName, Array] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	catalog = AudioCatalog.read()
	Settings.current.changed.connect(_on_setting_changed)
	for channel: StringName in VOLUME_OF:
		_set_channel(channel)


## L'audio va avanti per conto suo: se il gioco si chiude mentre suona qualcosa, i brani restano in uso (succedeva una volta su due).
func _exit_tree() -> void:
	if deck != null:
		deck.free()
		deck = null
	OS.delay_msec(LAST_BREATH)


# --- musica

## Fa partire un brano; se è già quello, cambia solo stato. L'altro sfuma mentre questo entra.
func play_music(track: StringName, state: StringName = &"", fade: float = 1.2) -> void:
	if not track in catalog.tracks:
		push_error("brano sconosciuto: %s" % track)
		return
	if track == _wanted_track and deck != null:
		set_music_state(state)
		return
	_wanted_track = track
	_wanted_state = catalog.tracks[track].valid_state(state)
	_put_on(Settings.current.music_style == PlayerSettings.MusicStyle.ORIGINAL, fade)
	track_changed.emit(track)


## Cambia gli strati del brano che suona, dall'inizio della prossima battuta: esplorazione, notte, fasi di un boss.
func set_music_state(state: StringName) -> void:
	if deck == null:
		return
	var valid: StringName = deck.track.valid_state(state)
	if valid == _wanted_state:
		return
	_wanted_state = valid
	if deck.mix != null:
		deck.mix.ask(valid)
	state_changed.emit(valid)


func stop_music(fade: float = 1.2) -> void:
	_wanted_track = &""
	_wanted_state = &""
	if deck != null:
		deck.leave(fade)
		deck = null


func music_track() -> StringName:
	return _wanted_track


func music_state() -> StringName:
	return _wanted_state


## Abbassa la musica finché si parla.
func set_ducked(on: bool) -> void:
	if on == is_ducked:
		return
	is_ducked = on
	if _duck_tween != null:
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_method(func(value: float) -> void:
		_duck = value
		_set_channel(MUSIC), _duck, DUCK if on else 0.0, DUCK_TIME)


func _put_on(play_original: bool, fade: float) -> void:
	if deck != null:
		deck.leave(fade)
	deck = MusicDeck.new(catalog.tracks[_wanted_track], _wanted_state, play_original)
	add_child(deck)
	deck.start(minf(fade, 0.6))


# --- suoni

## Un suono senza posto: interfaccia, avvisi.
func play(sound: StringName, channel: StringName = EFFECTS, delay: float = 0.0, volume_db: float = 0.0) -> AudioStreamPlayer:
	if not _knows(sound):
		return null
	var player := AudioStreamPlayer.new()
	player.stream = load(next_variant(sound))
	player.bus = channel
	player.pitch_scale = _pitch(sound)
	player.volume_db = _volume(sound) + volume_db
	add_child(player)
	_launch(sound, player, delay)
	return player


## Un suono in un punto del mondo. [param world] è un nodo della scena 3D da cui viene; senza, vale la finestra principale.
func play_at(sound: StringName, where: Vector3, delay: float = 0.0, world: Node = null, channel: StringName = EFFECTS) -> AudioStreamPlayer3D:
	if not _knows(sound):
		return null
	var player := AudioStreamPlayer3D.new()
	player.stream = load(next_variant(sound))
	player.bus = channel
	player.pitch_scale = _pitch(sound)
	player.volume_db = _volume(sound)
	player.unit_size = NEAR
	player.max_distance = HEARING
	player.max_db = 3.0
	(world if world != null else self).add_child(player)
	player.global_position = where
	_launch(sound, player, delay)
	return player


## Il file da suonare. Escono tutte le varianti in ordine sparso prima di ricominciare, e mai due volte di fila la stessa.
func next_variant(sound: StringName) -> String:
	var files: PackedStringArray = catalog.sounds[sound].files
	var bag: Array = _bags.get_or_add(sound, [])
	if bag.is_empty():
		for index: int in files.size():
			bag.insert(_dice.randi_range(0, bag.size()), index)
		# Si pesca dal fondo: l'ultima del giro prima non può essere la prima di questo.
		if files.size() > 1 and bag[-1] == _last.get(sound, -1):
			bag.push_front(bag.pop_back())
	var chosen: int = bag.pop_back()
	_last[sound] = chosen
	return files[chosen]


func _knows(sound: StringName) -> bool:
	if sound in catalog.sounds:
		return true
	push_error("suono sconosciuto: %s" % sound)
	return false


func _pitch(sound: StringName) -> float:
	var spread: float = catalog.sounds[sound].pitch_spread
	return 1.0 + _dice.randf_range(-spread, spread)


func _volume(sound: StringName) -> float:
	var spread: float = catalog.sounds[sound].volume_spread
	return _dice.randf_range(-spread, spread)


func _launch(sound: StringName, player: Node, delay: float) -> void:
	var others: Array = _playing.get_or_add(sound, [])
	while others.size() >= catalog.sounds[sound].voices:
		(others.pop_front() as Node).queue_free()
	others.append(player)
	player.tree_exiting.connect(func() -> void: others.erase(player))
	player.connect(&"finished", player.queue_free)
	if delay <= 0.0:
		player.call(&"play")
		return
	var wait: Tween = player.create_tween()
	wait.tween_interval(delay)
	wait.tween_callback(Callable(player, &"play"))


# --- volumi

static func to_db(volume: float) -> float:
	# Al quadrato: a metà corsa si sente circa la metà, non «quasi uguale».
	return maxf(MUTE, linear_to_db(volume * volume))


func _on_setting_changed(key: StringName) -> void:
	if key == &"music_style":
		if deck != null:
			_put_on(Settings.current.music_style == PlayerSettings.MusicStyle.ORIGINAL, 1.2)
		return
	var channel: Variant = VOLUME_OF.find_key(key)
	if channel != null:
		_set_channel(channel as StringName)


func _set_channel(channel: StringName) -> void:
	var volume: float = Settings.current.get(VOLUME_OF[channel])
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(channel), to_db(volume) + (_duck if channel == MUSIC else 0.0))
	AudioServer.set_bus_mute(AudioServer.get_bus_index(channel), volume <= 0.0)
