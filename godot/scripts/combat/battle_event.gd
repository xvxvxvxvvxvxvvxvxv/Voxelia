class_name BattleEvent
extends RefCounted
## Una cosa successa in battaglia. La logica le racconta, chi disegna e chi suona ascolta.

var kind: StringName
## Il nemico coinvolto, o niente se riguarda solo l'eroe.
var foe: Foe
var at := Vector2.ZERO
var direction := Vector2.ZERO
var amount: int = 0
var is_critical: bool = false
## Un colpo che deve sentirsi di più: il terzo della catena, i caricati, i colpi pesanti.
var is_strong: bool = false
## Il dettaglio: il tipo di mossa, di segno a terra, di stato.
var what: String = ""
var radius: float = 0.0
var seconds: float = 0.0
## Il ritmo del tempo, per gli eventi «slow».
var scale: float = 1.0


func _init(which: StringName, about: Foe = null) -> void:
	kind = which
	foe = about
	if about != null:
		at = about.at
