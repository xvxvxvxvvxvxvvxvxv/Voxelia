class_name Elements
extends RefCounted
## I nove elementi: chi batte chi e che cosa succede quando un'arma ne ha uno (docs/regole/combattimento.md, §9).

const STRONG: float = 1.3
const SAME: float = 0.7
const WEAK: float = 0.85
## L'elemento di chi non ne dichiara uno: quello del luogo. Nella Foresta e nella Tana è la terra.
const OF_PLACE: StringName = &"terra"


## L'elemento di una specie: prima dal nome, poi dal colore dei suoi proiettili.
static func of_foe(name: String, shot: String) -> StringName:
	for rule: Array in GameTables.list("combattimento", "ELRX55"):
		var pattern: Dictionary = rule[0]
		if RegEx.create_from_string("(?i)" + (pattern["$regex"] as String)).search(name) != null:
			return StringName(rule[1] as String)
	if RegEx.create_from_string("ff[5-9a]").search(shot) != null:
		return &"fuoco"
	return OF_PLACE


static func factor(weapon: StringName, foe: StringName) -> float:
	if weapon == &"" or foe == &"":
		return 1.0
	var beats: Dictionary = GameTables.table("combattimento", "ELW55")
	if String(foe) in (beats[String(weapon)] as Array):
		return STRONG
	if weapon == foe:
		return SAME
	return WEAK if String(weapon) in (beats[String(foe)] as Array) else 1.0


## Ogni quanti colpi scatta l'effetto.
static func chance(level: int) -> float:
	return 0.18 + level * 0.06


static func tint(element: StringName) -> Color:
	return Color.html(GameTables.table("combattimento", "EL55")[String(element)]["c"] as String)


## L'effetto dell'elemento dell'arma su un nemico ancora vivo. [param damage] è quello appena fatto.
static func strike(battle: Battle, foe: Foe, element: StringName, level: int, damage: int) -> void:
	var now: float = battle.now()
	var away: Vector2 = (foe.at - battle.hero.at).normalized()
	var attack: int = battle.sheet.attack()
	battle.tell(&"element", foe).what = element
	match element:
		&"fuoco":
			foe.scorch(now + 2.5 + 0.5 * level, maxi(1, roundi(attack * 0.12)), &"fuoco")
		&"veleno":
			foe.scorch(now + 3.0 + 0.6 * level, maxi(1, roundi(attack * 0.07)), &"veleno")
		&"ghiaccio":
			foe.slowed_until = now + 1.6 + 0.3 * level
			foe.slow_factor = 0.6 - 0.04 * level
			if level >= 3 and not foe.is_boss and battle.dice.chance(0.25 + 0.05 * level):
				foe.stunned_until = maxf(foe.stunned_until, now + 1.0)
		&"terra":
			foe.stunned_until = maxf(foe.stunned_until, now + (0.25 if foe.is_boss else 0.6 + 0.12 * level))
		&"vento":
			if not foe.is_boss:
				foe.shove(away * (0.6 + 0.12 * level), battle.frame)
		&"acqua":
			foe.wet_until = now + 4.0
			foe.scorched_until = -1.0
			if not foe.is_boss:
				foe.shove(away * 0.55, battle.frame)
			battle.hero.heal(maxi(1, roundi(damage * 0.04 * level)))
		&"fulmine":
			if foe.wet_until > now:
				battle.hurt_foe(foe, maxi(1, roundi(damage * 0.6)), false, false, element)
			for other: Foe in battle.nearest_foes(foe.at, 3.4 + 0.3 * level, 1 + floori(level / 2.0), [foe]):
				battle.hurt_foe(other, maxi(1, roundi(damage * (1.0 if other.wet_until > now else 0.5))), false, false, element)
		&"ombra":
			battle.hero.heal(maxi(1, roundi(damage * (0.06 + 0.02 * level))))
		&"luce":
			battle.hero.heal(maxi(1, roundi(battle.sheet.life_max() * (0.012 + 0.006 * level))))
			if foe.element == &"ombra":
				battle.hurt_foe(foe, maxi(1, roundi(damage * 0.3)), false, false, element)
