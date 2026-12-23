class_name CornerTiles
extends RefCounted
## La griglia doppia: ogni mattonella di terreno sta a cavallo di quattro caselle, quindi i confini vengono curvi.
## Una maschera dice quali dei quattro angoli sono «pieni» (pietra, terra ferma, roccia). Bastano sei pezzi: gli altri si girano.

const NORTH_WEST: int = 1
const NORTH_EAST: int = 2
const SOUTH_EAST: int = 4
const SOUTH_WEST: int = 8
const FULL: int = 15
## Gli stessi di MASKS in tools/voxel/modelli/terreno.mjs.
const BASES: PackedByteArray = [1, 3, 5, 7, 15]


## La maschera dopo [param quarters] quarti di giro in senso orario visti dall'alto.
static func turned(mask: int, quarters: int) -> int:
	for i: int in quarters:
		mask = ((mask << 1) | (mask >> 3)) & FULL
	return mask


## (pezzo, quarti di giro) che insieme danno la maschera chiesta.
static func piece_for(mask: int) -> Vector2i:
	if mask == 0:
		return Vector2i.ZERO
	for base: int in BASES:
		for quarters: int in 4:
			if turned(base, quarters) == mask:
				return Vector2i(base, quarters)
	return Vector2i.ZERO


## La maschera della mattonella fra le caselle ([param x], [param y]) e (x + 1, y + 1). Fuori dalla mappa vale la casella più vicina.
static func mask_at(solid: PackedByteArray, size: int, x: int, y: int) -> int:
	var west: int = clampi(x, 0, size - 1)
	var east: int = clampi(x + 1, 0, size - 1)
	var north: int = clampi(y, 0, size - 1) * size
	var south: int = clampi(y + 1, 0, size - 1) * size
	return (solid[north + west] * NORTH_WEST) | (solid[north + east] * NORTH_EAST) \
			| (solid[south + east] * SOUTH_EAST) | (solid[south + west] * SOUTH_WEST)


## Dove va la mattonella nel mondo, già girata.
static func place(x: int, y: int, quarters: int) -> Transform3D:
	# Un quarto di giro in senso orario visto dall'alto è un giro negativo intorno a Y.
	var turn := Basis(Vector3.UP, -quarters * PI * 0.5)
	return Transform3D(turn.orthonormalized(), Vector3((x + 1) * VoxelModel.TILE, 0.0, (y + 1) * VoxelModel.TILE))
