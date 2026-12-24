class_name ZoneThing
extends RefCounted
## Una cosa di una zona con cui si può fare qualcosa: un passaggio, un forziere, un oggetto a terra, una leva.
## È solo un dato: la disegna qualcun altro, la fa funzionare [Outing].

const PORTAL: StringName = &"portal"
const CHEST: StringName = &"chest"
const DROP: StringName = &"drop"
const LEVER: StringName = &"lever"
const LORE: StringName = &"lore"
const SHARD: StringName = &"shard"
const HERB: StringName = &"herb"
const DIG: StringName = &"dig"
const NPC: StringName = &"npc"
## Il boss che si è arreso e aspetta di sapere che ne sarà di lui.
const FATE: StringName = &"fate"

## Qualcosa da leggere che è nascosto nei muri e fra gli scaffali.
const SECRET: StringName = &"secret"
## Il letto e il baule della stanza affittata.
const BED: StringName = &"bed"
const STASH: StringName = &"stash"
## Un manifesto, o i fiori sotto la statua.
const NOTICE: StringName = &"notice"
## Un luogo che nel remake non è ancora aperto: lo dice, invece di far finta di niente.
const LATER: StringName = &"later"

var kind: StringName
## In caselle con la virgola.
var at := Vector2.ZERO
## Il nome in italiano, che è anche la chiave della traduzione, con i valori da metterci dentro.
var title: String = ""
var title_values: Array = []
## Chi o che cosa è: il personaggio, la pagina («tana1»), il frammento («tana»), il raccolto («lunare»), la leva («L1»), la buca.
var id: String = ""
## Per un passaggio: dove porta e com'è fatto («cancello», «door», «dun», «up», «down», «exit»).
var to: String = ""
var look: String = ""
## Per un oggetto a terra.
var item: GearItem
var is_rich: bool = false
## Una grata chiude il passaggio.
var is_sealed: bool = false
## L'uscita comparsa dopo il boss: prima di portare via l'eroe chiede conferma.
var is_exit: bool = false
## Fatto: forziere aperto, erba colta, leva bloccata, terra scavata.
var is_open: bool = false
## Il secondo, sull'orologio della battaglia, in cui cambia da sola: la leva risale, l'erba ricresce, dalla terra esce qualcosa.
var until: float = -1.0
## La sorte già decisa di una buca, da 0 a 1.
var roll: float = 0.0
## Il numero dell'oggetto che resta a terra anche cambiando zona, o -1.
var kept_as: int = -1


func _init(what: StringName, where: Vector2, italian_title: String = "") -> void:
	kind = what
	at = where
	title = italian_title


## Un personaggio con cui parlare: chi lo muove aggiorna [member at].
static func person(who: String, italian_name: String, where: Vector2) -> ZoneThing:
	var thing := ZoneThing.new(NPC, where, italian_name)
	thing.id = who
	return thing


## Il centro di una casella.
static func middle(cell: Vector2i) -> Vector2:
	return Vector2(cell) + Vector2(0.5, 0.5)


func cell() -> Vector2i:
	return Vector2i(at)


## Vero se adesso ci si può fare qualcosa.
func is_usable() -> bool:
	return not is_open or kind == LEVER


## Il nome tradotto.
func label() -> String:
	if item != null:
		return item.title()
	return OutingEvent.fill(title, title_values)
