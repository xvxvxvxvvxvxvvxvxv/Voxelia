class_name GameSounds
extends Node
## La colonna sonora di una partita: che musica si sente in ogni posto e a ogni ora, il boss, i passi. I colpi li fa [BattleSounds].

## I soli brani rifatti finora: gli altri posti tacciono finché l'autore non ha giudicato questi tre.
const CITY: StringName = &"aldoria"
const LAIR: StringName = &"grugnak"
## Dove suona la musica di ogni signore.
const BOSS_MUSIC: Dictionary[String, StringName] = {"tana": LAIR}
const FADE: float = 2.0
const STONE: StringName = &"passo_pietra"
const GRASS: StringName = &"passo_erba"

var audio: AudioDirector
var _trip: Expedition
var _battle: BattleSounds
var _boss: Foe
var _is_film: bool = false


func _init(director: AudioDirector) -> void:
	audio = director


## Il brano e lo stato di una zona a quest'ora. Vuoto dove la musica non c'è ancora.
static func music_of(zone: String, is_dark: bool) -> Array[StringName]:
	if zone == "town" or (InteriorBuilder.knows(zone) and ZoneMap.outdoors_of(zone).zone_id == "town"):
		return [CITY, &"notte" if is_dark else &"esplorazione"]
	return [&"", &""]


func follow(trip: Expedition) -> void:
	drop()
	_trip = trip
	_battle = BattleSounds.new(trip.battle, trip.stage.world, audio)
	trip.battle.happened.connect(_on_battle)
	trip.hero_view.figure.stepped.connect(_on_step)
	refresh()


func drop() -> void:
	if _battle != null:
		_battle.stop()
		_battle = null
	_boss = null
	_trip = null


## La musica giusta per adesso: il boss, se c'è uno scontro con lui, se no quella del posto.
func refresh() -> void:
	if _trip == null or _is_film or _boss != null:
		return
	var wanted: Array[StringName] = music_of(_trip.zone, _trip.journey.clock.darkness() >= 0.5)
	if wanted[0] == &"":
		if audio.music_track() != &"":
			audio.stop_music(FADE)
	elif audio.music_track() != wanted[0]:
		audio.play_music(wanted[0], wanted[1], FADE)
	elif audio.music_state() != wanted[1]:
		audio.set_music_state(wanted[1])


func set_film(is_on: bool) -> void:
	_is_film = is_on
	if not is_on:
		refresh()


## La musica chiesta da un filmato: se il brano non c'è ancora, silenzio.
func play_film_music(track: String) -> void:
	var id: StringName = CITY if track == "town" else StringName(track)
	if audio.catalog.tracks.has(id):
		audio.play_music(id)
	else:
		audio.stop_music(FADE)


func _process(_delta: float) -> void:
	if _trip == null:
		return
	if _boss == null:
		for foe: Foe in _trip.battle.foes:
			var dungeon: String = _trip.outing.dungeon()
			if foe.is_boss and foe.is_alert and not foe.has_surrendered and BOSS_MUSIC.has(dungeon):
				_boss = foe
				audio.play_music(BOSS_MUSIC[dungeon], &"fase1", 0.6)
	refresh()


func _on_battle(event: BattleEvent) -> void:
	if event.foe == null or event.foe != _boss:
		return
	match event.kind:
		&"phase":
			audio.set_music_state(StringName("fase%d" % event.amount))
		&"surrender", &"foe_died":
			_boss = null


func _on_step(at: Vector3, strength: float) -> void:
	if _trip == null:
		return
	var tile: int = _trip.battle.grid.at(int(at.x / VoxelModel.TILE), int(at.z / VoxelModel.TILE))
	var is_grass: bool = _trip.outing.is_outdoors() and tile == TileGrid.Tile.FLOOR
	var player: AudioStreamPlayer3D = audio.play_at(GRASS if is_grass else STONE, at, 0.0, _trip.stage.world)
	if player != null:
		player.volume_db += linear_to_db(clampf(strength, 0.2, 1.0))
