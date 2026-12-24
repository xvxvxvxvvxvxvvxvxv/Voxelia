class_name Films
extends RefCounted
## I filmati dell'originale, pronti da mostrare. Che cosa si vede lo disegna qualcun altro.

const PROLOGUE: String = "prologo"
## Quanto si aspetta dopo aver raccolto un frammento, prima del suo filmato.
const SHARD_DELAY: float = 2.2
const LAIR_LENGTH: float = 7.5
## La sala del signore: telecamera e comparse, in caselle a partire da lui.
const LAIR_CAMERA: Array = [[0.0, 2.4, 1.25], [0.0, 0.6, 1.55]]
const LAIR_HERO := Vector2(0.0, 3.0)
const LAIR_FADE := Vector2(0.6, 3.6)
## Il frammento che si alza dal punto in cui il signore è svanito. Il disegno è da rifare a mano, come il bagliore.
const LAIR_SHARD: Dictionary = {"id": "fr", "L": {"$code": "fShardL"}, "p": [0.0, 0.6], "in": [0.2, 1.2], "noshadow": 1}
const LAIR_GLOW: String = "frFilm.fx"


## Un filmato dal suo identificativo. [param shards] sono i frammenti presi: il ricordo dipende da quando si è trovato. Null se non esiste.
static func of(id: String, shards: Array[String] = []) -> Film:
	if id.begins_with(Journey.SHARD_FILM):
		return _of_shard(id.trim_prefix(Journey.SHARD_FILM), shards)
	var table: Dictionary = GameTables.table("filmati", "FILMS")
	if not table.has(id):
		return null
	var data: Dictionary = table[id]
	var film := Film.new(id, Phrase.new(data["n"]), data.get("mus", ""))
	_add_scenes(film, data)
	if id == Journey.OATH_FILM:
		# Il giuramento e l'arrivo ad Aldoria sono un filmato solo, con la musica che cambia a metà.
		film.title = Phrase.new("story.oath_film")
		var second: int = film.scenes.size()
		_add_scenes(film, table[Journey.ARRIVAL_FILM])
		if film.scenes[second].music.is_empty():
			film.scenes[second].music = table[Journey.ARRIVAL_FILM]["mus"]
	return film


static func _add_scenes(film: Film, table: Dictionary) -> void:
	for scene: Dictionary in table["L"]:
		film.add(FilmScene.from_table(scene))


## Il signore che svanisce, poi un ricordo di Malakar: il primo, il secondo… nell'ordine in cui si trovano i frammenti.
static func _of_shard(dungeon: String, shards: Array[String]) -> Film:
	if dungeon not in GameTables.list("dungeon", "SHARDS"):
		return null
	var number: int = clampi(shards.find(dungeon) + 1 if dungeon in shards else shards.size(), 1, StoryProgress.SHARD_COUNT)
	var place: Phrase = Phrase.new(GameTables.table("dungeon", "DG")[dungeon]["n"])
	var film := Film.new(Journey.SHARD_FILM + dungeon, Phrase.new("Frammento: {0}", [place]), dungeon)
	var lair := FilmScene.new()
	lair.length = LAIR_LENGTH
	lair.lair = dungeon
	lair.aim(LAIR_CAMERA)
	lair.text = Phrase.new(GameTables.table("dungeon", "DLORE")[dungeon])
	lair.actors.append(_lord(dungeon))
	lair.actors.append(FilmActor.from_table({"id": "hero", "hero": 1, "p": [LAIR_HERO.x, LAIR_HERO.y], "f": "boss"}))
	lair.actors.append(FilmActor.from_table(LAIR_SHARD))
	lair.effects["fx"] = LAIR_GLOW
	film.add(lair)
	var memory: FilmScene = FilmScene.from_table(GameTables.list("filmati", "FRMEM")[number - 1])
	memory.title = Phrase.new("IL RICORDO DEL FRAMMENTO · {0}/6", [number])
	memory.is_vision = true
	film.add(memory)
	return film


static func _lord(dungeon: String) -> FilmActor:
	return FilmActor.from_table({"id": "boss", "boss": GameTables.table("filmati", "FRBOSS")[dungeon], "f": "cam", "out": [LAIR_FADE.x, LAIR_FADE.y]})
