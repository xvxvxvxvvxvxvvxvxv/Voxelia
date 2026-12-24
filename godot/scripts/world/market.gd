class_name Market
extends RefCounted
## I prezzi del regno: cambiano ogni giorno a mezzanotte, uguali per tutti, e crescono con il livello dell'eroe e con la storia.
## Ogni voce ha una sigla dell'originale («pot», «fr1»): è lei a decidere il prezzo del giorno. Le regole sono in docs/regole/mondo.md, §11.

enum Mood { CALM, SALE, RISE }

## I saldi di stagione, il mercato in rialzo, un'offerta: quanto capitano e quanto pesano.
const SALE_UNDER: float = 0.14
const RISE_OVER: float = 0.88
const SALE: float = 0.8
const RISE: float = 1.2
const DEAL_CHANCE: float = 0.2
const DEAL: float = 0.65
const PER_CHAPTER: float = 0.08
const PER_LEVEL: float = 0.012
## La scelta fatta con il Re: chi cerca la pace paga meno, chi ha preso la spada di più.
const PATHS: Dictionary[StringName, float] = {&"pace": 0.9, &"spada": 1.1}
const CITY_LOST: float = 1.1
## Quanto si paga in vetrina rispetto a quello che si ricava rivendendo, quanto conta la rarità, e quanto la forza del pezzo.
const OVER_VALUE: float = 2.2
const POWER_SHARE: float = 800.0
const POWER_LIMIT: float = 0.6
const CHEAPEST_GEAR: int = 10
## Le voci che fanno la media del giorno, quella scritta in cima a ogni negozio.
const BASKET: Array[String] = ["pot", "pot5", "rnd", "ela", "eld", "fr1", "fr2", "upg"]

var clock: WorldClock
var hero: HeroSheet
## A che punto è la storia: 0 prima del giuramento, 1 dopo, 2 alla fine.
var stage: int = 0
## [code]&"pace"[/code], [code]&"spada"[/code], o vuoto finché non si è scelto.
var path: StringName = &""
## L'invasione della città è finita male.
var is_city_lost: bool = false


func _init(world_clock: WorldClock, sheet: HeroSheet) -> void:
	clock = world_clock
	hero = sheet


## Un numero da 0 a 1 da una scritta, sempre lo stesso: la sorte del giorno è uguale per tutti.
static func roll(text: String) -> float:
	var value: int = SeededRandom.hash_text(text)
	value ^= value >> 13
	value = (value * 0x5bd1e995) & SeededRandom.MASK
	value ^= value >> 15
	return value / 4294967296.0


static func mood_of(day: int) -> Mood:
	var luck: float = roll("ev%d" % day)
	return Mood.SALE if luck < SALE_UNDER else (Mood.RISE if luck > RISE_OVER else Mood.CALM)


## Oggi questa voce è in offerta?
static func is_deal(key: String, day: int) -> bool:
	return roll("of%s%d" % [key, day]) < DEAL_CHANCE


## Quanto costa una voce in un certo giorno rispetto al suo prezzo di base.
static func factor(key: String, day: int) -> float:
	var amount: float = 0.75 + roll("%s:%d" % [key, day]) * 0.6
	match mood_of(day):
		Mood.SALE:
			amount *= SALE
		Mood.RISE:
			amount *= RISE
	return amount * DEAL if is_deal(key, day) else amount


func mood() -> Mood:
	return mood_of(clock.day())


## Quanto pesa la partita su tutti i prezzi.
func multiplier() -> float:
	var steep: Dictionary = GameTables.table("combattimento", "MER83")
	var amount: float = (1.0 + PER_CHAPTER * stage) * (1.0 + PER_LEVEL * hero.level)
	amount *= (1.0 + (steep["per"] as float) * maxf(0.0, hero.level - (steep["da"] as float))) * (PATHS.get(path, 1.0) as float)
	return amount * CITY_LOST if is_city_lost else amount


## Il prezzo di oggi. [param base] è quello scritto nelle regole.
func price(key: String, base: float) -> int:
	return maxi(1, _round(base * factor(key, clock.day()) * multiplier()))


## Quanto è cambiata una voce rispetto a ieri, in percentuale.
func change(key: String) -> int:
	return _round((_against_yesterday(key) - 1.0) * 100.0)


## Quanto sono cambiati i prezzi in media rispetto a ieri, in percentuale: sotto il 2 per cento si dice «simili».
func average_change() -> int:
	var total: float = 0.0
	for key: String in BASKET:
		total += _against_yesterday(key)
	return _round((total / BASKET.size() - 1.0) * 100.0)


## Il prezzo di un pezzo in vetrina.
func gear_price(item: GearItem, key: String) -> int:
	var rare: float = GameTables.list("oggetti", "RMP")[item.rarity]
	var strong: float = 1.0 + minf(POWER_LIMIT, item.power() / POWER_SHARE)
	return maxi(CHEAPEST_GEAR, _round(item.price * OVER_VALUE * factor(key, clock.day()) * rare * multiplier() * strong))


func _against_yesterday(key: String) -> float:
	return factor(key, clock.day()) / factor(key, clock.day() - 1)


## Come arrotonda l'originale: la metà va sempre in su, anche sotto zero.
static func _round(value: float) -> int:
	return floori(value + 0.5)
