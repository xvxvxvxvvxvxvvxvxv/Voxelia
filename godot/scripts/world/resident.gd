class_name Resident
extends RefCounted
## Una persona (o una bestia) che abita una zona: chi è, che orari fa, dove sta e che cosa sta facendo. A muoverla è [Population].

enum Shift {
	## Non se ne va mai: guardie, bestie, chi vive negli interni.
	ALWAYS,
	DAY,
	## I banchi del mercato e Ugo.
	MARKET,
	## La ronda con la torcia.
	NIGHT,
}
enum State {
	## Al suo posto, o a passeggio.
	POST,
	## Dalla porta al suo posto.
	OUTWARD,
	## Verso la porta di casa.
	HOMEWARD,
	## In casa: in strada non c'è.
	AWAY,
}

## Il primo che si trova fra queste parole, nel nome o nell'id, non lascia mai il suo posto.
const GUARDS: String = "(?i)guardia|sentinella|capitano|recluta|ronda"
const IDLE: StringName = &"idle"
## Chi è preso da queste cose non alza gli occhi.
const ABSORBED: Array[StringName] = [&"fish", &"sleep"]
const CAT: StringName = &"gatto"
## La voce del personaggio nella tabella NPS: pelle, capelli, barba, cappello, accessori, oggetto, modo di stare fermo, corporatura.
const HABIT_FIELD: int = 6

static var _guards: RegEx = RegEx.create_from_string(GUARDS)

## L'id dell'originale: «ugo», «mv_pane», «v3». Le guardie ai cancelli hanno tutte lo stesso.
var id: StringName
## Il nome in italiano: è anche la chiave della traduzione.
var title: String
## Che cosa fa per l'eroe: &"shop", &"smith", &"alch", &"inn", &"heal"… Vuoto se si parla soltanto.
var role: StringName
var model: String
## Il suo gesto da fermo: &"hammer", &"stir", &"guard"…
var habit: StringName = IDLE
var is_animal: bool = false
var has_torch: bool = false
## Le frasi che grida ai passanti.
var cries: PackedStringArray = []

var shift: Shift = Shift.ALWAYS
## Quanto è in ritardo sugli orari di tutti, da 0 a 1: sempre uguale per la stessa persona.
var lateness: float = 0.0
## Va a spasso per le strade.
var strolls: bool = false
## Cammina anche sui prati, ma per pochi passi.
var grazes: bool = false
## Il suo posto, e la porta da cui esce e rientra ([constant DungeonFloor.NOWHERE] se non ne ha).
var home: Vector2
var door: Vector2i = DungeonFloor.NOWHERE
var rest_facing := Vector2.DOWN
## Nei dati è scritto da che parte guarda.
var has_own_facing: bool = false

var state: State = State.POST
var at: Vector2
## In caselle al secondo. Zero quando è fermo.
var velocity := Vector2.ZERO
var facing := Vector2.DOWN
var is_talking: bool = false
var is_asleep: bool = false
## Quello che sta facendo: &"walk", &"talk", &"sleep", o il suo gesto da fermo.
var gesture: StringName:
	get:
		if is_asleep:
			return &"sleep"
		if is_talking:
			return &"talk"
		return &"walk" if velocity != Vector2.ZERO else habit

# Da qui in giù è roba di [Population].
## La casella che occupa e quella dove sta mettendo il piede: da fermo sono la stessa.
var cell: Vector2i
var next_cell: Vector2i
var goal: Vector2i
var route: Array[Vector2i] = []
var steps_done: int = 0
## I secondi che mancano al prossimo giretto, quelli da cui aspetta che si liberi il passo, quelli in cui resta fermo dopo aver parlato.
var pause: float = 0.0
var waited: float = 0.0
var hold: float = 0.0
var talked: float = 0.0
var cry_in: float = 0.0
## Fermo davvero: chi cammina ci gira intorno.
var is_still: bool = false


static func from_entity(entity: ZoneData.Entity) -> Resident:
	var who := Resident.new()
	who._be(StringName(entity.data.get("nid", "") as String), entity.title, entity.at)
	who.role = StringName(entity.data.get("role", "") as String)
	who.model = entity.model
	who.strolls = entity.data.has("wd")
	who.grazes = entity.data.has("wg")
	who.cries = PackedStringArray(entity.data.get("sh", []) as Array)
	if who.never_leaves():
		who.shift = Shift.ALWAYS
	else:
		who.shift = Shift.MARKET if entity.data.has("mkt") else Shift.DAY
	who.has_own_facing = entity.data.has("fc0")
	if who.has_own_facing:
		# Otto direzioni in senso orario a partire da sud.
		who.rest_facing = Vector2.from_angle(((entity.data["fc0"] as float) + 2.0) * PI / 4.0)
		who.facing = who.rest_facing
	return who


## Una guardia che di notte gira con la torcia.
static func patrol(post: Vector2) -> Resident:
	var who := Resident.new()
	who._be(&"ronda", (GameTables.table("personaggi", "NPCS")["ronda"] as Dictionary)["n"] as String, post)
	who.model = "personaggi/ronda_town"
	who.strolls = true
	who.has_torch = true
	who.shift = Shift.NIGHT
	return who


func _be(who_id: StringName, name: String, where: Vector2) -> void:
	id = who_id
	title = name
	home = where
	at = where
	lateness = (SeededRandom.hash_text(id + title) % 1000) / 1000.0
	is_animal = (GameTables.table("personaggi", "ANIMN")["$set"] as Array).has(String(id))
	var looks: String = GameTables.table("personaggi", "NPS").get(String(id), "")
	if looks != "":
		habit = StringName(looks.get_slice("|", HABIT_FIELD))


## Vero per chi resta fuori giorno e notte. La ronda fa eccezione: ha il suo turno.
func never_leaves() -> bool:
	return is_animal or grazes or _guards.search(id + " " + title) != null


## Vero se a quest'ora sta fuori casa. [param hour] è l'ora con la virgola.
func is_on_duty(hour: float) -> bool:
	match shift:
		Shift.DAY:
			return hour >= 6.4 + lateness * 0.9 and hour < 19.7 + lateness * 0.9
		Shift.MARKET:
			return hour >= 6.6 + lateness * 0.4 and hour < 19.0 + lateness * 0.3
		Shift.NIGHT:
			return hour >= 20.0 + lateness * 0.6 or hour < 6.2 + lateness * 0.4
	return true


## Vero se è fermo e non deve andare da nessuna parte per ora.
func is_settled() -> bool:
	return state == State.POST and not is_walking()


func is_walking() -> bool:
	return next_cell != cell or steps_done < route.size()
