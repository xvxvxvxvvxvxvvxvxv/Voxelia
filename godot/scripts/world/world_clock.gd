class_name WorldClock
extends RefCounted
## L'ora del mondo: un secondo vero è un minuto di gioco, un giorno dura ventiquattro minuti. Dice anche quanto è buio e di che colore è il cielo.
## Le regole sono in docs/regole/mondo.md, §2.

## È passata la mezzanotte: i mercanti cambiano merce e prezzi.
signal day_began(day: int)

const DAY: float = 1440.0
## Una partita nuova comincia il giorno 1 alle otto.
const START: float = 480.0
const WAKE_UP: float = 420.0
const NIGHT_XP: float = 1.2
const MARKET_OPENS: float = 7.0
const MARKET_CLOSES: float = 19.0
## Le fasi del giorno: fino a che ora, e il nome (che è la chiave della traduzione).
const PHASES: Array[Array] = [[5.0, "Notte"], [7.0, "Alba"], [12.0, "Mattina"], [18.0, "Pomeriggio"], [21.0, "Tramonto"], [24.0, "Notte"]]
## Il colore del cielo alle varie ore: fra una e l'altra sfuma.
const SKY: Array[Array] = [
	[0.0, Color("0b1230")], [4.6, Color("16204a")], [5.6, Color("5a3a6a")], [6.3, Color("e88a4a")], [7.5, Color("7ab8e8")], [12.0, Color("a8d8f8")],
	[17.6, Color("7ab8e8")], [19.3, Color("e8804a")], [20.4, Color("4a2a5a")], [21.5, Color("16204a")], [24.0, Color("0b1230")],
]

## I minuti dall'inizio della partita, contando dalla mezzanotte del primo giorno.
var minutes: float = START


static func at(day_number: int, hour_of_day: float) -> WorldClock:
	var clock := WorldClock.new()
	clock.minutes = (day_number - 1) * DAY + hour_of_day * 60.0
	return clock


## Va chiamato anche con una finestra aperta: l'orologio si ferma solo nei filmati e nel menu.
func step(delta: float) -> void:
	_go_to(minutes + delta)


func day() -> int:
	return floori(minutes / DAY) + 1


## L'ora con la virgola, da 0 a 24.
func hour() -> float:
	return fposmod(minutes, DAY) / 60.0


## «08:10».
func text() -> String:
	var today: int = floori(fposmod(minutes, DAY))
	return "%02d:%02d" % [today / 60, today % 60]


func phase() -> String:
	for entry: Array in PHASES:
		if hour() < (entry[0] as float):
			return entry[1]
	return PHASES[0][1]


## Da 0 in pieno giorno a 1 dalle 21 alle 5.
func darkness() -> float:
	var now: float = hour()
	if now < 5.0 or now >= 21.0:
		return 1.0
	if now < 7.0:
		return 1.0 - (now - 5.0) / 2.0
	return maxf(0.0, (now - 18.5) / 2.5)


## L'arancio dell'alba e del tramonto, da 0 a 1.
func glow() -> float:
	return maxf(0.0, maxf(1.0 - absf(hour() - 6.2) / 1.3, 1.0 - absf(hour() - 19.3) / 1.5))


func sky() -> Color:
	var now: float = hour()
	for i: int in range(1, SKY.size()):
		var to: float = SKY[i][0]
		if now <= to:
			var from: float = SKY[i - 1][0]
			return (SKY[i - 1][1] as Color).lerp(SKY[i][1] as Color, (now - from) / (to - from))
	return SKY[0][1]


func is_sun_up() -> bool:
	return hour() >= 6.0 and hour() < 19.5


## Dov'è il sole: 0 quando sorge a est (6:00), 1 quando tramonta a ovest (19:00). Fuori da 0–1 non si vede.
func sun_path() -> float:
	return (hour() - 6.0) / 13.0


## Dov'è la luna: parte alle 19:00 e dura undici ore. Oltre 1 non si vede.
func moon_path() -> float:
	return fposmod(hour() - 19.0, 24.0) / 11.0


func is_market_open() -> bool:
	return hour() >= MARKET_OPENS and hour() < MARKET_CLOSES


## Le zone all'aperto sono quelle che hanno un cielo.
static func is_outdoors(zone_id: String) -> bool:
	return GameTables.table("zone", "SKY").has(zone_id)


## La notte delle regole: dalle 19:45 alle 6:00, solo all'aperto.
func is_night(zone_id: String) -> bool:
	return darkness() > 0.5 and is_outdoors(zone_id)


## Di notte, all'aperto, i nemici insegnano di più.
func xp_factor(zone_id: String) -> float:
	return NIGHT_XP if is_night(zone_id) else 1.0


## Ci si sveglia alle sette: del giorno dopo, o di oggi se la mezzanotte è già passata.
func skip_to_morning() -> void:
	var late: int = 1 if hour() >= 12.0 else 0
	_go_to((day() - 1 + late) * DAY + WAKE_UP)


func _go_to(moment: float) -> void:
	var before: int = day()
	minutes = moment
	if day() != before:
		day_began.emit(day())


func to_data() -> Dictionary:
	return {"minutes": minutes}


static func from_data(data: Dictionary) -> WorldClock:
	var clock := WorldClock.new()
	var saved: Variant = data.get("minutes")
	if saved is float or saved is int:
		clock.minutes = maxf(0.0, saved as float)
	return clock
