extends TestCase
## L'autoload Audio: canali, volumi, brani, varianti, suoni nello spazio.

var _before: PlayerSettings


func before_each() -> void:
	_before = PlayerSettings.new()
	_copy(Settings.current, _before)
	_copy(PlayerSettings.new(), Settings.current)


func after_each() -> void:
	Audio.stop_music(0.0)
	Audio.set_ducked(false)
	_copy(_before, Settings.current)
	await wait_frames(3)


func test_i_canali_ci_sono_e_finiscono_nel_master() -> void:
	for channel: StringName in AudioDirector.VOLUME_OF:
		var index: int = AudioServer.get_bus_index(channel)
		assert_true(index >= 0, channel)
		if channel != AudioDirector.MASTER:
			assert_eq(AudioServer.get_bus_send(index), AudioDirector.MASTER, channel)
	assert_true(AudioServer.get_bus_effect(0, 0) is AudioEffectHardLimiter, "limitatore sul master")


func test_ogni_preferenza_muove_il_suo_canale() -> void:
	for channel: StringName in AudioDirector.VOLUME_OF:
		Settings.current.set(AudioDirector.VOLUME_OF[channel], 0.5)
		assert_almost_eq(_db(channel), AudioDirector.to_db(0.5), 0.01, channel)
		Settings.current.set(AudioDirector.VOLUME_OF[channel], 0.0)
		assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(channel)), channel)
	Settings.current.master_volume = 1.0
	assert_almost_eq(_db(AudioDirector.MASTER), 0.0, 0.01)
	assert_false(AudioServer.is_bus_mute(0))


func test_la_musica_parte_cambia_stato_e_si_ferma() -> void:
	Audio.play_music(&"aldoria", &"esplorazione", 0.0)
	assert_eq(Audio.music_track(), &"aldoria")
	assert_true(Audio.deck.playing)
	var deck: MusicDeck = Audio.deck
	Audio.play_music(&"aldoria", &"notte")
	assert_true(Audio.deck == deck, "lo stesso brano non ricomincia")
	assert_eq(Audio.music_state(), &"notte")
	assert_eq(deck.mix.state, &"notte")
	Audio.play_music(&"grugnak", &"", 0.05)
	assert_true(Audio.deck != deck)
	assert_eq(Audio.music_state(), &"fase1")
	assert_true(is_instance_valid(deck) and deck.playing, "quello di prima sfuma, non si taglia")
	await get_tree().create_timer(0.2).timeout
	assert_false(is_instance_valid(deck), "sfumato, sparisce")
	Audio.stop_music(0.0)
	assert_eq(Audio.music_track(), &"")


func test_cambiare_preferenza_scambia_nuova_e_originale() -> void:
	Audio.play_music(&"grugnak", &"fase2", 0.0)
	assert_false(Audio.deck.is_original)
	Settings.current.music_style = PlayerSettings.MusicStyle.ORIGINAL
	assert_true(Audio.deck.is_original)
	Audio.set_music_state(&"fase3")
	Settings.current.music_style = PlayerSettings.MusicStyle.NEW
	assert_false(Audio.deck.is_original)
	assert_eq(Audio.deck.mix.state, &"fase3", "lo stato chiesto intanto non si perde")


func test_nei_dialoghi_la_musica_si_abbassa_e_poi_torna() -> void:
	var full: float = _db(AudioDirector.MUSIC)
	Audio.set_ducked(true)
	await get_tree().create_timer(AudioDirector.DUCK_TIME + 0.2).timeout
	assert_almost_eq(_db(AudioDirector.MUSIC), full + AudioDirector.DUCK, 0.05)
	Settings.current.music_volume = 0.5
	assert_almost_eq(_db(AudioDirector.MUSIC), AudioDirector.to_db(0.5) + AudioDirector.DUCK, 0.05, "il volume si muove anche mentre si parla")
	Audio.set_ducked(false)
	await get_tree().create_timer(AudioDirector.DUCK_TIME + 0.2).timeout
	assert_almost_eq(_db(AudioDirector.MUSIC), AudioDirector.to_db(0.5), 0.05)


## Non solo «playing»: nel canale passa davvero del suono.
func test_la_musica_si_sente_nel_suo_canale() -> void:
	Audio.play_music(&"grugnak", &"fase3", 0.0)
	assert_true(await _loudest(AudioDirector.MUSIC, 0.8) > -30.0, "musica")


func test_un_suono_lontano_non_si_sente() -> void:
	var eye := Camera3D.new()
	add_child(eye)
	eye.make_current()
	Audio.play_at(&"colpo_caricato", Vector3(0, 0, -AudioDirector.HEARING * 2.0), 0.0, self)
	assert_true(await _loudest(AudioDirector.EFFECTS, 0.5) < -60.0, "a due volte la distanza d'udito")
	Audio.play_at(&"colpo_caricato", Vector3(0, 0, -5), 0.0, self)
	assert_true(await _loudest(AudioDirector.EFFECTS, 0.5) > -30.0, "a cinque metri")


func test_mai_due_volte_di_fila_la_stessa_variante() -> void:
	for sound: StringName in Audio.catalog.sounds:
		var count: int = Audio.catalog.sounds[sound].files.size()
		var last: String = ""
		var seen: Dictionary[String, int] = {}
		for turn: int in count * 6:
			var file: String = Audio.next_variant(sound)
			assert_true(file != last, sound)
			last = file
			seen[file] = seen.get(file, 0) + 1
		assert_eq(seen.size(), count, "%s: escono tutte" % sound)


func test_i_suoni_che_avvisano_non_cambiano_altezza() -> void:
	for sound: StringName in [&"avviso_nemico", &"schivata_perfetta", &"colpo_perfetto"] as Array[StringName]:
		for turn: int in 4:
			assert_almost_eq(Audio.play(sound).pitch_scale, 1.0, 0.0001, sound)


func test_un_suono_sta_nel_suo_posto_e_poi_sparisce() -> void:
	var player: AudioStreamPlayer3D = Audio.play_at(&"passo_pietra", Vector3(3, 0, -4), 0.0, self)
	assert_eq(player.global_position, Vector3(3, 0, -4))
	assert_eq(player.bus, AudioDirector.EFFECTS)
	assert_true(player.playing)
	await get_tree().create_timer(0.8).timeout
	assert_false(is_instance_valid(player), "finito, non resta in giro")


func test_oltre_il_numero_di_voci_si_ferma_la_piu_vecchia() -> void:
	var first: AudioStreamPlayer = Audio.play(&"eroe_colpito")
	Audio.play(&"eroe_colpito")
	Audio.play(&"eroe_colpito")
	await wait_frames(2)
	assert_false(is_instance_valid(first))


func test_un_suono_in_ritardo_aspetta() -> void:
	var player: AudioStreamPlayer = Audio.play(&"parata", AudioDirector.EFFECTS, 0.15)
	assert_false(player.playing)
	await get_tree().create_timer(0.25).timeout
	assert_true(player.playing)


func test_un_nome_sbagliato_si_dice() -> void:
	expect_error("suono sconosciuto: boh")
	assert_true(Audio.play(&"boh") == null)
	expect_error("brano sconosciuto: boh")
	Audio.play_music(&"boh")
	assert_eq(Audio.music_track(), &"")


func _loudest(channel: StringName, seconds: float) -> float:
	var index: int = AudioServer.get_bus_index(channel)
	var loudest: float = -200.0
	var end: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		loudest = maxf(loudest, maxf(AudioServer.get_bus_peak_volume_left_db(index, 0), AudioServer.get_bus_peak_volume_right_db(index, 0)))
	return loudest


func _db(channel: StringName) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(channel))


func _copy(from: PlayerSettings, to: PlayerSettings) -> void:
	to.music_style = from.music_style
	for key: StringName in PlayerSettings.VOLUMES:
		to.set(key, from.get(key))
