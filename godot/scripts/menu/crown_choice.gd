class_name CrownChoice
extends RefCounted
## Le sei gemme della Corona e dove portano. La scelta gira la corona sempre dalla parte corta.

signal changed

enum State { OPEN, LOCKED, COMING }

## Quello che il remake sa già aprire. Le altre arrivano con le loro tappe, e il menu lo dice.
const READY: PackedStringArray = ["story", "film"]
## La Storia a questo punto è finita: si apre Tomorrow.
const STORY_DONE: int = 4


class Gem extends RefCounted:
	var key: String
	var title: String
	var subtitle: String
	var about: String
	var locked_note: String
	var color: Color
	var is_broken: bool


var gems: Array[Gem] = []
var selected: int = 0
## Il giro della corona, in radianti: cresce e cala senza mai saltare.
var angle: float = 0.0
## A che punto è la Storia nel salvataggio migliore.
var story_stage: int = 0


func _init() -> void:
	for source: Dictionary in GameTables.list("corona", "CRGEM"):
		var gem := Gem.new()
		gem.key = source["k"]
		gem.title = source["m"]
		gem.subtitle = source["s"]
		gem.about = source["d"]
		# L'originale mette un lucchetto disegnato davanti al testo: qui lo dice già la forma del cartellino.
		gem.locked_note = (source.get("lk", "") as String).trim_prefix("🔒 ")
		var tone: Array = source["c"]
		gem.color = Color8(int(tone[0] as float), int(tone[1] as float), int(tone[2] as float))
		gem.is_broken = source.has("broken")
		gems.append(gem)


func chosen() -> Gem:
	return gems[selected]


func turn(steps: int) -> void:
	choose(posmod(selected + steps, gems.size()))


func choose(index: int) -> void:
	var steps: int = wrapi(index - selected, -gems.size() / 2, gems.size() / 2)
	selected = index
	angle += steps * TAU / gems.size()
	changed.emit()


func state() -> State:
	var gem: Gem = chosen()
	if gem.is_broken or (gem.key == "ow" and story_stage < STORY_DONE):
		return State.LOCKED
	return State.OPEN if gem.key in READY else State.COMING


## Che cosa dire sotto il titolo quando la gemma non si apre.
func note() -> String:
	match state():
		State.LOCKED:
			return chosen().locked_note
		State.COMING:
			return "menu.coming"
	return ""
