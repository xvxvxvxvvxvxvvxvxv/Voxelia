class_name AudioCatalog
extends RefCounted
## Che cosa si può suonare: brani a strati e suoni con le loro varianti. Lo scrive [code]tools/audio/rifai.mjs[/code].

const PATH: String = "res://audio/catalogo.json"


## Un brano. Gli strati durano tutti uguale e suonano sempre insieme: uno stato dice quali si sentono.
class Track extends RefCounted:
	var id: StringName
	var seconds: float
	var layers: Array[StringName] = []
	var files: PackedStringArray = []
	## Dove comincia ogni battuta, in secondi: il tempo respira, quindi non sono tutte lunghe uguali.
	var bars: PackedFloat64Array = []
	var states: Array[StringName] = []
	var original: String
	var _layers_of: Dictionary[StringName, PackedStringArray] = {}
	var _gain_of: Dictionary[StringName, float] = {}

	## Quanto si sente ogni strato in uno stato: 0 vuol dire muto.
	func gains(state: StringName) -> PackedFloat32Array:
		var list := PackedFloat32Array()
		for layer: StringName in layers:
			list.append(_gain_of[state] if String(layer) in _layers_of[state] else 0.0)
		return list

	## Uno stato che c'è di sicuro: quello chiesto, o il primo.
	func valid_state(state: StringName) -> StringName:
		return state if state in states else states[0]

	## L'inizio della prossima battuta. Dopo l'ultima si ricomincia: è la fine del brano.
	func next_bar(position: float) -> float:
		var index: int = bars.bsearch(position, false)
		return bars[index] if index < bars.size() else seconds


class Sound extends RefCounted:
	var id: StringName
	var files: PackedStringArray = []
	var original: String
	## Quanto può cambiare l'altezza a ogni ascolto (0,04 = quattro centesimi). Zero per i suoni che danno un'informazione.
	var pitch_spread: float
	var volume_spread: float
	## Quanti se ne possono sentire insieme: oltre, si ferma il più vecchio.
	var voices: int
	## Secondi fra l'inizio del file e il colpo.
	var impact: float
	## Volume del momento più forte, in LUFS: serve a confrontare due suoni ad armi pari.
	var loudness: float
	## Lo stesso per l'originale registrato. Certi suoni di allora sono così brevi che alzarli di più li taglierebbe.
	var original_loudness: float

	## Di quanti decibel abbassare un lato perché tutti e due si sentano forti uguale.
	func evening(of_original: bool) -> float:
		if original.is_empty():
			return 0.0
		return minf(0.0, loudness - original_loudness if of_original else original_loudness - loudness)


var tracks: Dictionary[StringName, Track] = {}
var sounds: Dictionary[StringName, Sound] = {}


static func read(path: String = PATH) -> AudioCatalog:
	var catalog := AudioCatalog.new()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		push_error("il catalogo dell'audio non si legge: %s" % path)
		return catalog
	var root: Dictionary = data
	var tracks_data: Dictionary = root["brani"]
	for id: String in tracks_data:
		catalog.tracks[StringName(id)] = _track(StringName(id), tracks_data[id] as Dictionary)
	var sounds_data: Dictionary = root["suoni"]
	var old: Dictionary = (root["originale"] as Dictionary)["suoni"]
	for id: String in sounds_data:
		var sound: Sound = _sound(StringName(id), sounds_data[id] as Dictionary)
		if not sound.original.is_empty():
			var recorded: Dictionary = old[sound.original.get_file().get_basename()]
			sound.original_loudness = float(recorded["lufsVero"]) + float(recorded["spostato"])
		catalog.sounds[StringName(id)] = sound
	return catalog


static func _track(id: StringName, data: Dictionary) -> Track:
	var track := Track.new()
	track.id = id
	track.seconds = float(data["campioni"]) / 44100.0
	track.original = _path(data["originale"])
	for bar: float in data["battute"]:
		track.bars.append(bar)
	var files: Dictionary = data["strati"]
	for layer: String in files:
		track.layers.append(StringName(layer))
		track.files.append(_path(files[layer]))
	var states: Dictionary = data["stati"]
	for state: String in states:
		var state_data: Dictionary = states[state]
		var heard: PackedStringArray = []
		for layer: String in state_data["strati"]:
			heard.append(layer)
		track.states.append(StringName(state))
		track._layers_of[StringName(state)] = heard
		track._gain_of[StringName(state)] = db_to_linear(float(state_data["db"]))
	return track


static func _sound(id: StringName, data: Dictionary) -> Sound:
	var sound := Sound.new()
	sound.id = id
	for file: String in data["file"]:
		sound.files.append(_path(file))
	sound.original = _path(data["originale"])
	sound.pitch_spread = data["altezza"]
	sound.volume_spread = data["volume"]
	sound.voices = int(data["voci"] as float)
	var measured: Dictionary = data["misure"]
	var impact: Array = measured["attacco"]
	var loudness: Array = measured["lufs"]
	sound.impact = (float(impact[0]) + float(impact[1])) / 2000.0
	sound.loudness = (float(loudness[0]) + float(loudness[1])) / 2.0
	return sound


static func _path(file: Variant) -> String:
	var text: String = file
	return "" if text.is_empty() else "res://" + text
