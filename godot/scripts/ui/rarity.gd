class_name Rarity
extends RefCounted
## Le cinque rarità: nome, colore e forma. La forma le distingue anche per chi non vede bene i colori.

const NAMES: PackedStringArray = ["Comune", "Raro", "Epico", "Leggendario", "Arena"]


## Il segno di una rarità dentro un cerchio di raggio [param radius]: tondo, rombo, triangolo, stella, spade incrociate.
static func shape(rarity: int, center: Vector2, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = []
	match rarity:
		0:
			for i: int in 16:
				points.append(center + Vector2.from_angle(TAU * i / 16.0) * radius * 0.72)
		1:
			for i: int in 4:
				points.append(center + Vector2.from_angle(TAU * i / 4.0) * radius)
		2:
			for i: int in 3:
				points.append(center + Vector2(0.0, radius * 0.12) + Vector2.from_angle(-PI * 0.5 + TAU * i / 3.0) * radius * 1.08)
		3:
			for i: int in 10:
				points.append(center + Vector2.from_angle(-PI * 0.5 + TAU * i / 10.0) * radius * (1.12 if i % 2 == 0 else 0.5))
		_:
			for i: int in 4:
				var arm := Vector2.from_angle(PI * 0.25 + PI * 0.5 * i)
				points.append_array([center + (arm + arm.orthogonal() * 0.3) * radius, center + (arm - arm.orthogonal() * 0.3) * radius, center + arm.rotated(PI * 0.25) * radius * 0.42])
	return points
