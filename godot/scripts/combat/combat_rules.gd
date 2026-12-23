class_name CombatRules
extends RefCounted
## I conti del combattimento, uguali all'originale (docs/regole/combattimento.md, §9 e §10). Si arrotonda solo dove arrotonda lui.

const CRITICAL: float = 1.8
const PERFECT: float = 1.3
const COUNTER: float = 2.0
const BROKEN: float = 1.3
const PARRIED: float = 0.2


class Roll extends RefCounted:
	var damage: int
	var is_critical: bool


## Il tiro di un colpo dell'eroe. [param critical] è in percentuale.
static func roll(attack: int, factor: float, critical: int, is_sure: bool, dice: SeededRandom) -> Roll:
	var result := Roll.new()
	var damage: float = attack * factor * (0.8 + dice.next() * 0.4)
	result.is_critical = is_sure or dice.next() * 100.0 < critical
	if result.is_critical:
		damage *= CRITICAL
	result.damage = maxi(1, roundi(damage))
	return result


## Quanto fa male all'eroe un colpo.
static func taken(attack: float, defense: int, dice: SeededRandom) -> int:
	return maxi(1, roundi(attack * (0.8 + dice.next() * 0.4) * 100.0 / (100.0 + 2.0 * defense)))
