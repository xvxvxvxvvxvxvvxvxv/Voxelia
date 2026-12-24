class_name OutingEvent
extends RefCounted
## Una cosa successa durante una visita, oltre ai colpi. [Outing] le racconta; storia, interfacce, scena e suoni ascoltano.

## Le frasi che vanno con alcuni fatti: sono chiavi, si leggono tradotte con [method message]. Le due nuove tolgono un'emoji e un tasto
## scritto a mano dalle frasi dell'originale.
const WORDS: Dictionary[StringName, String] = {
	&"chest": "Forziere aperto! +{0} oro",
	&"picked_up": "Raccolto: {0}",
	&"backpack_full": "Zaino pieno ({0}/{1}): getta, distruggi o vendi qualcosa per raccogliere {2}",
	&"gate_hint": "La scala per il piano di sotto è chiusa da una grata: cerca le due leve e tirale insieme.",
	&"sealed": "Una grata di ferro chiude la scala. Tira le due leve del piano nello stesso momento.",
	&"lever": "Leva tirata: hai {0} secondi per tirare l'altra (o fatti aiutare da un compagno)!",
	&"lever_both": "Leva tirata!",
	&"lever_down": "La leva è già giù: {0} secondi",
	&"lever_done": "La leva è già bloccata: la grata è aperta.",
	&"gate_open": "Le leve scattano insieme: la grata si alza!",
	&"guardians": "Guardiani!",
	&"resting": "Ti riposi accanto al fuoco: la vita torna piano piano.",
	&"lore": "{0}",
	&"shard": "Frammento della Corona",
	&"dig_near": "outing.dig_near",
	&"dug_treasure": "Hai dissotterrato un tesoro: {0}!",
	&"dug_item": "Sotto la terra c'era {0}",
	&"dug_potion": "Hai trovato una pozione sepolta",
	&"dug_potions": "Hai trovato due pozioni sepolte",
	&"dug_gold": "Hai dissotterrato {0} monete",
	&"level_up": "Livello {0}! Attacco e vita aumentati.",
	&"yielded": "Si arrende!",
	&"spared": "Hai risparmiato {0}",
	&"finished": "Hai finito {0}",
	&"boss_slain": "Hai sconfitto {0}!",
	&"cleared": "Dungeon completato! Al prossimo ingresso si rigenererà, più forte (ciclo {0}{1}).",
	&"exit_open": "outing.exit_open",
	&"parched": "Gola secca: niente pozioni",
	&"hero_fell": "Sei stato sconfitto: ti risvegli ad Aldoria.",
}

var kind: StringName
var at := Vector2.ZERO
var thing: ZoneThing
var foe: Foe
var item: GearItem
var amount: int = 0
## Il dettaglio: la specie, l'elemento, il raccolto, la pagina, il dungeon.
var what: String = ""
## Dove porta un passaggio.
var to: String = ""
## La chiave della frase, vuota se il fatto non ne ha una, e i valori che ci vanno dentro.
var text: String = ""
var values: Array = []
## Il testo lungo di una pagina o di un frammento.
var body: String = ""


func _init(which: StringName, where: Vector2) -> void:
	kind = which
	at = where


## La frase pronta da mostrare, nella lingua del gioco.
func message() -> String:
	return fill(text, values)


## Traduce una chiave e ci mette dentro i valori: gli oggetti col loro titolo, le parole tradotte, i numeri come sono.
static func fill(key: String, parts: Array) -> String:
	if key.is_empty():
		return ""
	var shown: Array = parts.map(func(part: Variant) -> String:
		if part is GearItem:
			return (part as GearItem).title()
		return String(TranslationServer.translate(part as String)) if part is String and part != "" else str(part))
	var sentence: String = TranslationServer.translate(key)
	for i: int in shown.size():
		sentence = sentence.replace("{%d}" % i, shown[i])
	return sentence
