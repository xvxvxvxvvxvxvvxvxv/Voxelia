class_name TalkOption
extends RefCounted
## Una cosa che si può fare in una conversazione: il pulsante, senza il pulsante.

## Che cosa succede scegliendola. Le usa [Conversation]:
## [code]listen next[/code] le pagine della storia · [code]oath[/code] il giuramento · [code]question drink[/code] le domande ·
## [code]quest_accept quest_deliver[/code] le missioni · [code]tale[/code] una storia da ascoltare · [code]goodbye[/code] ·
## e i mestieri, che fa chi sta fuori: [code]shop smith upgrade alchemist heal inn song sell motel learn journal[/code].
var kind: StringName
var label: Phrase
## Di che cosa si parla: la missione, la leggenda, la tecnica, la risorsa. Vuoto se non serve.
var id: String = ""
## Il posto nell'elenco delle domande.
var index: int = -1
## Quanto costa, prima dei prezzi del giorno. 0 = gratis.
var cost: int = 0
var is_enabled: bool = true
## La riga piccola sotto il pulsante: la ricompensa, o perché è spento.
var note: Phrase
## La domanda a cui si sta rispondendo adesso.
var is_open: bool = false


func _init(what: StringName, text: Phrase, about: String = "", price: int = 0) -> void:
	kind = what
	label = text
	id = about
	cost = price
