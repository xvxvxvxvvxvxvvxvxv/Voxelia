class_name TapestryGround
extends RefCounted
## Il telo dello zaino: rosso di robbia seminato di fiori, un'isola scura al centro per l'eroe, due alberi e il bordo.
## Si tesse sempre uguale. Se la finestra è più grande, il disegno sta al centro e attorno continuano i fiori.

const SIZE := Vector2i(640, 318)
const BORDER: int = 10
const ISLAND := Rect2(182.0, 214.0, 276.0, 92.0)
const RABBITS: Array[Vector2i] = [Vector2i(246, 282), Vector2i(378, 280)]
const FLOWERS: Array[StringName] = [&"daisy", &"bell", &"pink", &"berry", &"iris", &"sprig", &"bud", &"sprig", &"bud"]


## Di quanti punti è spostato il disegno, per stare al centro di un telo grande [param size].
static func shift(size: Vector2i) -> Vector2i:
	return Vector2i(floori((size.x - SIZE.x) * 0.5), floori((size.y - SIZE.y) * 0.5))


## [param quiet] sono i rettangoli dove non si ricama niente.
static func weave(quiet: Array[Rect2], size: Vector2i = SIZE) -> ImageTexture:
	var design: Image = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	_island(design)
	for tree: float in [216.0, 424.0]:
		_tree(design, tree)
	for rabbit: Vector2i in RABBITS:
		var picture: Image = Stitch.motif_image(&"rabbit")
		if rabbit.x > 320:
			picture.flip_x()
		_sew(design, picture, rabbit)
	var cloth: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	cloth.fill(Stitch.MADDER)
	_sew(cloth, design, shift(size))
	_flowers(cloth, quiet)
	border(cloth, Rect2i(0, 0, size.x, size.y + BORDER))
	return ImageTexture.create_from_image(cloth)


## Un prato rotondo e scuro, con il ciglio chiaro.
static func _island(cloth: Image) -> void:
	for layer: int in 3:
		var oval: Rect2 = ISLAND.grow(-layer * 2.0)
		var tone: Color = [Stitch.INK, Stitch.GREEN, Color("24403c")][layer]
		for row: int in int(oval.size.y):
			var t: float = (row + 0.5) / oval.size.y * 2.0 - 1.0
			var half: int = int(oval.size.x * 0.5 * pow(maxf(0.0, 1.0 - t * t), 0.42))
			cloth.fill_rect(Rect2i(int(oval.get_center().x) - half, int(oval.position.y) + row, half * 2, 1), tone)


static func _tree(cloth: Image, x: float) -> void:
	var foot: int = 262
	cloth.fill_rect(Rect2i(int(x) - 4, 60, 8, foot - 60), Stitch.INK)
	cloth.fill_rect(Rect2i(int(x) - 3, 60, 6, foot - 61), Color("6b5238"))
	cloth.fill_rect(Rect2i(int(x) - 3, 60, 2, foot - 61), Color("957a55"))
	for root: int in 4:
		cloth.fill_rect(Rect2i(int(x) - 5 - root, foot - 4 + root, 10 + root * 2, 1), Stitch.INK)
	var crown := Rect2(x - 26.0, 18.0, 52.0, 62.0)
	for py: int in int(crown.size.y):
		for px: int in int(crown.size.x):
			var at: Vector2 = Vector2(px + 0.5, py + 0.5) / crown.size * 2.0 - Vector2.ONE
			var clump: float = 0.10 * sin(px * 0.75 + py * 0.3) + 0.09 * sin(py * 0.8 - px * 0.22)
			var out: float = at.length() + clump
			if out > 1.0:
				continue
			var leaf: float = _dice(floori(px / 3.0 + (py / 2) % 2 * 0.5), floori(py / 2.0), int(x))
			var light: float = 0.62 - at.y * 0.28 - at.x * 0.18 + (leaf - 0.5) * 0.75
			var tone: Color = Color("9aac52") if light > 0.85 else (Color("67894a") if light > 0.5 else Color("3f6340"))
			cloth.set_pixel(int(crown.position.x) + px, int(crown.position.y) + py, Stitch.INK if out > 0.93 else tone)
	for i: int in 7:
		var spot := Vector2i(crown.get_center() + Vector2.from_angle(i * 2.4 + x) * Vector2(17.0, 22.0) * sqrt((i + 1) / 7.0))
		cloth.fill_rect(Rect2i(spot - Vector2i(2, 2), Vector2i(5, 5)), Stitch.INK)
		cloth.fill_rect(Rect2i(spot - Vector2i(1, 1), Vector2i(3, 3)), Color("dd9562"))
		cloth.set_pixelv(spot - Vector2i(1, 1), Stitch.LINEN)


static func _flowers(cloth: Image, quiet: Array[Rect2]) -> void:
	var step := Vector2i(13, 14)
	var size: Vector2i = cloth.get_size()
	var moved := Vector2(shift(size))
	for row: int in ceili(size.y / float(step.y)):
		for column: int in ceili(size.x / float(step.x)):
			var picture: Image = Stitch.motif_image(FLOWERS[int(_dice(column, row, 1) * FLOWERS.size())])
			if _dice(column, row, 2) > 0.5:
				picture.flip_x()
			var loose := Vector2i(int(_dice(column, row, 3) * 5.0), int(_dice(column, row, 4) * 6.0))
			var at: Vector2i = Vector2i(column * step.x + (row % 2) * 6, row * step.y) + loose
			var box := Rect2(at, picture.get_size())
			if at.y < BORDER or at.x < BORDER or box.end.x > size.x - BORDER or quiet.any(func(area: Rect2) -> bool: return Rect2(area.position + moved, area.size).intersects(box)):
				continue
			_sew(cloth, picture, at)


static func _sew(cloth: Image, picture: Image, at: Vector2i) -> void:
	cloth.blend_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), at)


## Il bordo: due fili di lino e, in mezzo, rombi che cambiano lana.
static func border(cloth: Image, box: Rect2i) -> void:
	for side: int in 4:
		var along: bool = side < 2
		var far: bool = side % 2 == 1
		var length: int = box.size.x if along else box.size.y
		var start: int = (box.size.y if along else box.size.x) - BORDER if far else 0
		for layer: Array in [[0, BORDER, Stitch.INK], [1, BORDER - 2, Stitch.CORD], [2, BORDER - 4, Stitch.BLUE]]:
			var from: int = start + (layer[0] as int)
			var deep: int = layer[1]
			cloth.fill_rect(Rect2i(box.position + (Vector2i(0, from) if along else Vector2i(from, 0)), Vector2i(length, deep) if along else Vector2i(deep, length)), layer[2] as Color)
		for i: int in floori(length / 10.0):
			var middle: int = i * 10 + 5
			var wool: Color = [Stitch.GOLD, Stitch.RED, Stitch.LINEN][i % 3]
			for ring: int in 3:
				var spread: int = 2 - ring
				for way: int in [-1, 1]:
					var cross: int = start + 4 + (0 if way < 0 else 1) + way * ring
					var at := Vector2i(middle - spread, cross) if along else Vector2i(cross, middle - spread)
					cloth.fill_rect(Rect2i(box.position + at, Vector2i(spread * 2 + 1, 1) if along else Vector2i(1, spread * 2 + 1)), wool)


static func _dice(a: int, b: int, c: int) -> float:
	return absi(hash(Vector3i(a, b, c))) % 9973 / 9973.0
