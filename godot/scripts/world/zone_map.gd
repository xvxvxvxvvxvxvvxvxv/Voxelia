class_name ZoneMap
extends RefCounted
## I segni della minimappa e della mappa grande, come dati: chi disegna li mette sopra la pianta della zona. Si vede subito tutto, senza nebbia, e il
## nord è sempre in alto. Le regole sono in docs/regole/mondo.md, §13.

const DOOR: StringName = &"door"
const EXIT: StringName = &"exit"
const PERSON: StringName = &"person"
const FOE: StringName = &"foe"
const BOSS: StringName = &"boss"
const CHEST: StringName = &"chest"
## Un frammento della Corona o una pagina di diario.
const STAR: StringName = &"star"
## Erbe e altri raccolti.
const HARVEST: StringName = &"harvest"
const OTHER: StringName = &"other"

## I colori dell'originale. Chi ha qualcosa da dire si vede di più.
const COLORS: Dictionary[StringName, Color] = {
	DOOR: Color("44eeff"), EXIT: Color("44eeff"), PERSON: Color("eeee99"), FOE: Color("ff4444"), BOSS: Color("ff00ff"), CHEST: Color("ffaa33"),
	STAR: Color.WHITE, HARVEST: Color("dddddd"), OTHER: Color("dddddd"),
}
const CALLING := Color("ffd84a")
## Quanto è largo un segno su una minimappa di 130 punti: i passaggi e i boss un po' di più.
const DOT: float = 3.0
const WIDE_DOT: float = 4.0
const WIDE: Array[StringName] = [DOOR, EXIT, BOSS]
const LARGEST_HOUSE: int = 24
## Quante caselle dal bordo della zona è ancora «sul bordo».
const BORDER: float = 3.0


class Mark extends RefCounted:
	var kind: StringName
	## In caselle con la virgola.
	var at: Vector2
	## Il nome, da tradurre, e i pezzi da metterci dentro. Vuoto se basta il segno.
	var title: String
	var title_args: Array = []
	## [code]"!"[/code], [code]"?"[/code] o quello che dice la storia, sopra un personaggio.
	var sign: String = ""
	## Per un passaggio: dove porta, e se è chiuso.
	var to: String = ""
	var is_barred: bool = false
	## Da che parte porta fuori: una delle quattro direzioni, o zero se è in mezzo alla zona.
	var toward := Vector2.ZERO

	func _init(what: StringName, where: Vector2, name: String = "") -> void:
		kind = what
		at = where
		title = name

	func color() -> Color:
		return CALLING if kind == PERSON and sign != "" else COLORS[kind]

	func size() -> float:
		return WIDE_DOT if kind in WIDE else DOT


## Quale mappa si mostra stando in un posto: la zona all'aperto e, da dentro una casa, il suo edificio.
class Place extends RefCounted:
	var zone_id: String
	## La pianta dell'edificio in caselle, vuota se si è fuori.
	var building := Rect2i()


static var _places: Dictionary[String, Place] = {}

var zone_id: String
var grid: TileGrid
## Gli edifici della zona, per colorarne i tetti.
var buildings: Array[ZoneData.Building] = []
## Tutti i segni, dal basso verso l'alto: cose, passaggi, persone, nemici.
var marks: Array[Mark]:
	get:
		return _things + _passages + _residents + _foes

var _things: Array[Mark] = []
var _passages: Array[Mark] = []
var _residents: Array[Mark] = []
var _foes: Array[Mark] = []


func _init(zone: ZoneData = null) -> void:
	if zone != null:
		zone_id = zone.id
		grid = zone.grid
		buildings = zone.buildings


## La mappa di un piano di dungeon.
static func of_floor(plan: DungeonFloor) -> ZoneMap:
	var map := ZoneMap.new()
	map.zone_id = "%s@%d" % [plan.dungeon, plan.number]
	map.grid = plan.grid
	return map


## Le quattro funzioni «show» rifanno ognuna i suoi segni: i passaggi solo entrando o quando si apre una porta, chi si muove più spesso.
## [param can_open] è la stessa domanda di [ZoneLinks]: [code](lock: StringName) -> bool[/code].
func show_passages(links: ZoneLinks, can_open: Callable) -> void:
	_passages.clear()
	for passage: ZoneLinks.Passage in links.passages:
		var name: String = ZoneData.title_of(passage.to)
		var mark := Mark.new(DOOR if passage.kind == &"door" else EXIT, passage.at, name if name != "" else passage.title)
		if name == "":
			mark.title_args = passage.title_args
		mark.to = passage.to
		mark.is_barred = passage.is_barred(can_open)
		if mark.kind == EXIT:
			mark.toward = _way_out(passage.at)
		_passages.append(mark)


## Un'uscita sul bordo della zona porta fuori da quel bordo.
func _way_out(at: Vector2) -> Vector2:
	var side: float = minf(minf(at.x, at.y), minf(grid.size - at.x, grid.size - at.y))
	if side > BORDER:
		return Vector2.ZERO
	return Vector2.LEFT if side == at.x else Vector2.UP if side == at.y else Vector2.RIGHT if side == grid.size - at.x else Vector2.DOWN


## Chi si vede adesso. [param signs] dice che segno ha sopra la testa ognuno, per id; chi non c'è non ne ha.
func show_residents(people: Population, signs: Dictionary[StringName, String]) -> void:
	_residents.clear()
	for who: Resident in people.present:
		var mark := Mark.new(PERSON, who.at, who.title)
		mark.sign = signs.get(who.id, "")
		_residents.append(mark)


func show_foes(foes: Array[Foe]) -> void:
	_foes.clear()
	for foe: Foe in foes:
		if foe.life > 0:
			_foes.append(Mark.new(BOSS if foe.is_boss else FOE, foe.at, foe.title if foe.is_boss else ""))


## Forzieri ancora chiusi, frammenti, pagine, erbe da cogliere: li elenca chi li tiene. Torce, forzieri aperti ed erba già colta non si segnano.
func show_things(things: Array[Mark]) -> void:
	_things = things


## Il segno più vicino a un punto, per il fumetto della mappa grande, o null.
func nearest(from: Vector2, within: float = 1.0) -> Mark:
	var best: Mark = null
	for mark: Mark in marks:
		var away: float = mark.at.distance_to(from)
		if away <= within:
			within = away
			best = mark
	return best


## Dove cade un punto della zona sulla mappa: da 0 a 1, in alto a sinistra il nord-ovest.
func place(at: Vector2) -> Vector2:
	return at / grid.size


## Da dentro una casa si mostra la zona dove sta, seguendo le porte fino all'aperto. Un dungeon e un posto da cui non si esce hanno la loro mappa.
static func outdoors_of(from_zone: String) -> Place:
	if not _places.has(from_zone):
		_places[from_zone] = _search(from_zone)
	return _places[from_zone]


static func _search(from_zone: String) -> Place:
	var found := Place.new()
	found.zone_id = from_zone
	if not ZoneData.is_interior(from_zone):
		return found
	var seen: Array[String] = [from_zone]
	var i: int = 0
	while i < mini(seen.size(), LARGEST_HOUSE):
		for passage: ZoneLinks.Passage in ZoneLinks.of_zone(ZoneData.from_file(seen[i])).passages:
			if passage.to in seen or "@" in passage.to:
				continue
			if ZoneData.is_interior(passage.to):
				seen.append(passage.to)
				continue
			found.zone_id = passage.to
			for building: ZoneData.Building in ZoneData.from_file(passage.to).buildings:
				if building.leads_to == seen[i]:
					found.building = building.footprint
			return found
		i += 1
	return found
