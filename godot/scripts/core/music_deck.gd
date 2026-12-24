class_name MusicDeck
extends AudioStreamPlayer
## Un brano che suona: gli strati partono insieme e restano insieme al campione. Il [AudioDirector] ne tiene due quando si passa da un brano all'altro.

const SILENCE: float = -80.0

var track: AudioCatalog.Track
var mix: MusicMix
var is_original: bool = false
var _layers: AudioStreamSynchronized
var _level: float = 1.0
var _fade: Tween


func _init(of_track: AudioCatalog.Track, state: StringName, play_original: bool) -> void:
	track = of_track
	is_original = play_original
	bus = AudioDirector.MUSIC
	if play_original:
		stream = _looping(track.original)
		return
	mix = MusicMix.new(track, state)
	_layers = AudioStreamSynchronized.new()
	_layers.stream_count = track.files.size()
	for index: int in track.files.size():
		_layers.set_sync_stream(index, _looping(track.files[index]))
	stream = _layers
	_apply()


func start(fade_in: float, from: float = 0.0) -> void:
	_set_level(0.0 if fade_in > 0.0 else 1.0)
	play(from)
	if mix != null:
		mix.jump(from)
	_slide(1.0, fade_in)


## Sfuma e poi sparisce.
func leave(fade_out: float) -> void:
	_slide(0.0, fade_out)
	_fade.tween_callback(queue_free)


func _process(_delta: float) -> void:
	if mix == null or not playing:
		return
	mix.follow(get_playback_position())
	_apply()


func _apply() -> void:
	for index: int in mix.gains.size():
		_layers.set_sync_stream_volume(index, maxf(SILENCE, linear_to_db(mix.gains[index])))


func _slide(to: float, seconds: float) -> void:
	if _fade != null:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_method(_set_level, _level, to, maxf(seconds, 0.001))


func _set_level(value: float) -> void:
	_level = value
	volume_db = maxf(SILENCE, linear_to_db(value))


static func _looping(path: String) -> AudioStream:
	var loaded: AudioStreamOggVorbis = load(path)
	loaded.loop = true
	return loaded
