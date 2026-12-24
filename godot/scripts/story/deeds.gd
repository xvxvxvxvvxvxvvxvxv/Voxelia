class_name Deeds
extends RefCounted
## Le scelte che restano: che cosa si è fatto dei signori dei dungeon, i dilemmi del Viandante, i doni degli alleati.
## Da qui nasce la via dell'eroe: misericordia, spada o equilibrio.

const MERCY: StringName = &"pace"
const SWORD: StringName = &"spada"
const BALANCE: StringName = &"equi"
## Quanto deve pesare il bilancio per cambiare via, e quanto possono pesare al massimo i dilemmi.
const TURNING: int = 3
const DILEMMAS_WEIGHT: int = 5
## Dei dilemmi si ricorda l'ultimo mese.
const DILEMMAS_KEPT: int = 30
const SWORD_LIFE: float = 1.06
const MERCY_GIFTS: float = 1.5

## Per ogni dungeon 1 se il signore è stato risparmiato, −1 se è stato finito: vale l'ultima scelta.
var lords: Dictionary[String, int] = {}
## Per ogni giorno vero («2026-06-15») 1 o −1.
var dilemmas: Dictionary[String, int] = {}
## Il giorno dell'ultimo dono e chi l'ha già fatto.
var gift_day: String = ""
var givers: Array[String] = []


static func from_data(data: Dictionary) -> Deeds:
	var deeds := Deeds.new()
	deeds.lords = _choices(Record.table(data, "lords"))
	for id: String in deeds.lords.keys():
		if not GameTables.table("dungeon", "DG").has(id):
			deeds.lords.erase(id)
	deeds.dilemmas = _choices(Record.table(data, "dilemmas"))
	for day: String in deeds.dilemmas.keys():
		if not Time.get_unix_time_from_datetime_string(day) > 0:
			deeds.dilemmas.erase(day)
	deeds._forget_old()
	deeds.gift_day = Record.text(data, "gift_day")
	deeds.givers = Record.names(data, "givers")
	return deeds


static func _choices(source: Dictionary) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = {}
	for id: Variant in source:
		var choice: int = signi(Record.whole(source, id))
		if choice != 0:
			found[str(id)] = choice
	return found


func to_data() -> Dictionary:
	return {"lords": lords.duplicate(), "dilemmas": dilemmas.duplicate(), "gift_day": gift_day, "givers": givers.duplicate()}


func karma() -> int:
	return _sum(lords) + clampi(_sum(dilemmas), -DILEMMAS_WEIGHT, DILEMMAS_WEIGHT)


func path() -> StringName:
	var weight: int = karma()
	return MERCY if weight >= TURNING else SWORD if weight <= -TURNING else BALANCE


## La via della spada tempra: più vita.
func life_factor() -> float:
	return SWORD_LIFE if path() == SWORD else 1.0


# ---------------------------------------------------------------- il Viandante
## Il giorno vero, in UTC come nell'originale: la chiave dei dilemmi e dei doni.
static func today() -> String:
	return Time.get_date_string_from_system(true)


## Il dilemma di un giorno: la domanda e le due risposte, prima quella generosa.
static func dilemma(day: String) -> Array[Phrase]:
	var one: Dictionary = _dilemma(day)
	return [Phrase.new(one["q"]), Phrase.new(one["a"][0]), Phrase.new(one["b"][0])]


static func _dilemma(day: String) -> Dictionary:
	var all: Array = GameTables.list("storia", "DIL48")
	return all[SeededRandom.hash_text("dil48|" + day) % all.size()]


## Risponde al dilemma. Restituisce null se è andata, altrimenti perché non si può. Se la risposta è comprare l'arma, il pezzo lo fa
## chi sa farne: la risposta è in [method buys_gear].
func answer(day: String, is_kind: bool, hero: HeroSheet) -> Phrase:
	if dilemmas.has(day):
		return Phrase.new("story.dilemma_done")
	var chosen: Array = _dilemma(day)["a" if is_kind else "b"]
	var amount: int = int(chosen[2])
	match chosen[1]:
		"g" when hero.gold < -amount:
			return Phrase.new("Non hai abbastanza oro")
		"i" when hero.gold < -amount:
			return Phrase.new("Servono {0} monete", [-amount])
		"i" when hero.backpack.is_full():
			return Phrase.new("Lo zaino è pieno")
		"p" when hero.potions < -amount:
			return Phrase.new("Non hai pozioni da dargli")
	dilemmas[day] = 1 if is_kind else -1
	_forget_old()
	match chosen[1]:
		"g", "i":
			hero.gold += amount
		"p":
			hero.potions += amount
		"x":
			hero.gain_xp(int(amount * maxf(1.0, hero.level / 4.0)))
	return null


## Vero se quella risposta compra un'arma rara del livello dell'eroe.
static func buys_gear(day: String, is_kind: bool) -> bool:
	return _dilemma(day)["a" if is_kind else "b"][1] == "i"


func _forget_old() -> void:
	var days: Array[String] = dilemmas.keys()
	days.sort()
	for i: int in maxi(0, days.size() - DILEMMAS_KEPT):
		dilemmas.erase(days[i])


# ---------------------------------------------------------------- la Casa degli alleati
## I signori risparmiati, che ora vivono ad Aldoria.
func allies() -> Array[String]:
	return lords.keys().filter(func(id: String) -> bool: return lords[id] > 0)


func has_given(day: String, dungeon: String) -> bool:
	return gift_day == day and dungeon in givers


## Il dono di un alleato, uno al giorno: restituisce le monete (con loro c'è sempre una pozione), 0 se l'ha già fatto.
func take_gift(day: String, dungeon: String, hero: HeroSheet) -> int:
	if lords.get(dungeon, 0) <= 0 or has_given(day, dungeon):
		return 0
	if gift_day != day:
		gift_day = day
		givers.clear()
	givers.append(dungeon)
	var coins: int = roundi((80 + hero.level * 15) * (MERCY_GIFTS if path() == MERCY else 1.0))
	hero.gold += coins
	hero.potions += 1
	return coins


static func _sum(choices: Dictionary[String, int]) -> int:
	return choices.values().reduce(func(total: int, choice: int) -> int: return total + choice, 0)
