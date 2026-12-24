class_name Grump
extends RefCounted
## L'umore di Manuel, il più scontroso della Taverna: troppe domande in poco tempo e perde la pazienza, troppe birre e gli scappa un
## consiglio. Dura quanto la partita accesa, come nell'originale: non si salva.

const PATIENCE: int = 6
## Dopo tanti secondi senza domande si calma.
const CALM_AFTER: float = 60.0
const OUTBURST: float = 0.6
const DRINK_PRICE: int = 5
const DRINKS_FOR_TIP: int = 5

const OUTBURSTS: Array[String] = ["BASTA! Mi fai venire il mal di testa!", "Ancora?! Ti pago io per stare zitto!",
	"Ma tu non hai una casa? Un lavoro? Un drago da uccidere? VAI!"]
const THANKS: Array[String] = ["talk.manuel_thanks", "Lo bevo. Ma resto arrabbiato.",
	"Hmpf. Almeno qualcuno qui ha un po' di buon senso. Comunque vattene.", "Questa birra è calda. Come sempre. Come tutto, qui."]
const TIP: String = "... Va bene. Una cosa te la dico. Al porto c'è uno matto come un cavallo, Stefano. Dicono che sappia dove nuotano i pesci d'oro. E in caserma c'è un pelato che cerca gente per le sue battaglie. Ecco. Non ti ho detto niente. E ora sparisci."
const NO_MONEY: String = "Non hai neanche cinque monete? E vuoi offrire da bere a me? Ah!"
const FAREWELLS: Array[String] = ["Era ora!", "Finalmente!", "Non tornare!", "Hmpf."]

var _asked: int = 0
var _last: float = -INF
var _drinks: int = 0
var _told: bool = false


## Le sue otto domande. L'ultima è offrirgli da bere, e non ha risposte pronte.
static func questions() -> Array:
	return GameTables.list("dialoghi", "MANQ")


## Risponde a una domanda. [param now] sono i secondi di gioco.
func ask(index: int, now: float, hero: HeroSheet, dice: SeededRandom) -> Phrase:
	if now - _last > CALM_AFTER:
		_asked = 0
	_last = now
	_asked += 1
	var answers: Variant = questions()[index][1]
	if answers == null:
		return _drink(hero, dice)
	if _asked > PATIENCE and dice.chance(OUTBURST):
		return _one_of(OUTBURSTS, dice)
	return _one_of(answers, dice)


func farewell(dice: SeededRandom) -> Phrase:
	return _one_of(FAREWELLS, dice)


func _drink(hero: HeroSheet, dice: SeededRandom) -> Phrase:
	if hero.gold < DRINK_PRICE:
		return Phrase.new(NO_MONEY)
	hero.gold -= DRINK_PRICE
	_drinks += 1
	if _drinks >= DRINKS_FOR_TIP and not _told:
		_told = true
		return Phrase.new(TIP)
	return _one_of(THANKS, dice)


static func _one_of(lines: Array, dice: SeededRandom) -> Phrase:
	return Phrase.new(lines[dice.index(lines.size())])
