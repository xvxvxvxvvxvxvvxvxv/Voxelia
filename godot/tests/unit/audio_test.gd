extends TestCase
## I file dell'audio come li sente il gioco: ci sono tutti, gli strati stanno insieme, il giro si chiude senza scatti.
## Le misure di volume le fa tools/audio; qui si controlla che il motore non le cambi.

const LOUDEST: float = 0.8913  # −1 dBTP

var _catalog: AudioCatalog


func before_each() -> void:
	_catalog = AudioCatalog.read()


func test_ci_sono_tre_brani_e_venti_suoni() -> void:
	assert_eq(_catalog.tracks.keys(), [&"aldoria", &"grugnak", &"menu"] as Array[StringName])
	assert_eq(_catalog.sounds.size(), 20)


func test_ogni_file_del_catalogo_esiste() -> void:
	var missing: Array = []
	for track: AudioCatalog.Track in _catalog.tracks.values():
		for path: String in track.files + PackedStringArray([track.original]):
			if not ResourceLoader.exists(path):
				missing.append(path)
	for sound: AudioCatalog.Sound in _catalog.sounds.values():
		for path: String in sound.files:
			if not ResourceLoader.exists(path):
				missing.append(path)
		if not sound.original.is_empty() and not ResourceLoader.exists(sound.original):
			missing.append(sound.original)
	assert_empty(missing)


func test_i_suoni_frequenti_hanno_almeno_quattro_varianti() -> void:
	var few: Array = []
	for sound: AudioCatalog.Sound in _catalog.sounds.values():
		if sound.files.size() < (3 if sound.voices == 1 else 4):
			few.append("%s: %d" % [sound.id, sound.files.size()])
	assert_empty(few)


## Nel confronto nessuno dei due lati deve vincere perché è più forte.
func test_i_due_lati_del_confronto_sono_forti_uguale() -> void:
	for sound: AudioCatalog.Sound in _catalog.sounds.values():
		if sound.original.is_empty():
			assert_almost_eq(sound.evening(false), 0.0, 0.0001, sound.id)
			continue
		assert_almost_eq(sound.loudness + sound.evening(false), sound.original_loudness + sound.evening(true), 0.01, sound.id)
		assert_true(sound.evening(true) <= 0.0 and sound.evening(false) <= 0.0, "si abbassa e basta: alzare taglierebbe")


func test_gli_strati_di_un_brano_durano_tutti_uguale() -> void:
	for track: AudioCatalog.Track in _catalog.tracks.values():
		for path: String in track.files:
			assert_almost_eq((load(path) as AudioStream).get_length(), track.seconds, 0.0005, path)


func test_ogni_stato_ha_i_suoi_strati() -> void:
	var town: AudioCatalog.Track = _catalog.tracks[&"aldoria"]
	assert_eq(town.states, [&"esplorazione", &"notte"] as Array[StringName])
	assert_true(town.gains(&"esplorazione") != town.gains(&"notte"), "giorno e notte sono diversi")
	var boss: AudioCatalog.Track = _catalog.tracks[&"grugnak"]
	assert_eq(boss.states, [&"fase1", &"fase2", &"fase3"] as Array[StringName])
	var heard: Array[int] = []
	for state: StringName in boss.states:
		var count: int = 0
		for gain: float in boss.gains(state):
			count += 1 if gain > 0.0 else 0
		heard.append(count)
	assert_eq(heard, [1, 2, 3] as Array[int], "ogni fase aggiunge uno strato")


func test_la_prossima_battuta() -> void:
	var track: AudioCatalog.Track = _catalog.tracks[&"menu"]
	assert_almost_eq(track.next_bar(0.0), track.bars[1], 0.0001)
	assert_almost_eq(track.next_bar(track.bars[2] - 0.01), track.bars[2], 0.0001)
	assert_almost_eq(track.next_bar(track.bars[-1] + 0.01), track.seconds, 0.0001)


## Il brano gira nel motore vero: a cavallo della fine non ci sono scatti, e nessun campione passa il limite.
func test_il_giro_si_chiude_senza_scatti() -> void:
	for id: StringName in _catalog.tracks:
		var track: AudioCatalog.Track = _catalog.tracks[id]
		var deck := MusicDeck.new(track, track.states[-1], false)
		var playback: AudioStreamPlayback = deck.stream.instantiate_playback()
		playback.start(track.seconds - 1.0)
		var sound: PackedVector2Array = playback.mix_audio(1.0, int(AudioServer.get_mix_rate() * 2.0))
		var middle: int = int(sound.size() / 2.0)
		var usual: float = _biggest_jump(sound, 200, middle - 400)
		var seam: float = _biggest_jump(sound, middle - 300, middle + 300)
		assert_true(usual > 0.0005, "%s: si sente qualcosa (%f)" % [id, usual])
		assert_true(seam <= usual * 1.5, "%s: salto alla giunzione %f contro %f" % [id, seam, usual])
		assert_true(playback.is_playing(), "%s: continua" % id)
		var loudest: float = 0.0
		for frame: Vector2 in sound:
			loudest = maxf(loudest, maxf(absf(frame.x), absf(frame.y)))
		assert_true(loudest < LOUDEST, "%s: picco %f" % [id, loudest])
		deck.free()


## Dopo un giro intero gli strati sono ancora allineati al campione: la somma del motore è la somma dei file.
func test_gli_strati_restano_insieme() -> void:
	var track: AudioCatalog.Track = _catalog.tracks[&"grugnak"]
	var deck := MusicDeck.new(track, &"fase3", false)
	var together: AudioStreamPlayback = deck.stream.instantiate_playback()
	together.start(track.seconds - 0.5)
	var sum: PackedVector2Array = together.mix_audio(1.0, 48000)
	var gains: PackedFloat32Array = track.gains(&"fase3")
	var by_hand := PackedVector2Array()
	by_hand.resize(sum.size())
	for index: int in track.files.size():
		var alone: AudioStreamPlayback = (load(track.files[index]) as AudioStream).instantiate_playback()
		alone.start(track.seconds - 0.5)
		var layer: PackedVector2Array = alone.mix_audio(1.0, 48000)
		for frame: int in layer.size():
			by_hand[frame] += layer[frame] * gains[index]
	var worst: float = 0.0
	for frame: int in sum.size():
		worst = maxf(worst, (sum[frame] - by_hand[frame]).length())
	assert_almost_eq(worst, 0.0, 0.002)
	deck.free()


func _biggest_jump(sound: PackedVector2Array, from: int, to: int) -> float:
	var biggest: float = 0.0
	for index: int in range(from, to):
		biggest = maxf(biggest, (sound[index] - sound[index - 1]).length())
	return biggest
