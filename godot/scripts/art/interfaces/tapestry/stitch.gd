class_name Stitch
extends RefCounted
## I punti dell'Arazzo: le lane, i motivi disegnati a mano e le forme araldiche. Una unità è un punto, cioè [constant SIDE] pixel.

const SIDE: float = 3.0
const LINEN := Color("f0e6cc")
const CORD := Color("bfa67a")
const INK := Color("2a1f1c")
const NIGHT := Color("1f2f42")
const BLUE := Color("2b4766")
const MADDER := Color("7b2825")
const RED := Color("b8402f")
const GOLD := Color("e6b64e")
const GREEN := Color("67894a")
const RARITY: PackedStringArray = ["bfb08c", "3f7fa8", "8f5f96", "e0a83c", "c8452f"]

const _WOOLS: Dictionary[String, String] = {
	"k": "2a1f1c", "g": "67894a", "G": "3f6340", "l": "9aac52", "r": "c04a35", "w": "f0e6cc", "y": "e6b64e", "b": "8fb9c2", "B": "3f6f90",
	"p": "a97fa3", "o": "dd9562", "n": "6b5238", "t": "bfa67a", "#": "ffffff",
}
const _MOTIFS: Dictionary[StringName, String] = {
	&"daisy": "...w.w.../.w.www.w./..wwyww../.wwyyyww./..wwyww../.w.www.w./...wgw.../.l..g..../.ll.g.ll./..lgggl../...GgG.../....g....",
	&"bell": "..bbb../.bbBbb./.bBBBb./.b.b.b./...g.../.l.g.../.llg.l./..ggll./...gl../...g.../..GgG../...g...",
	&"pink": ".y.y.y./yyyoyyy/.yoooy./..yoy../...g.../l..g..l/ll.g.ll/.llgll./...g.../..GgG..",
	&"berry": "..w.....w../.wyw...wyw./..w..g..w../..g.ggg.g../.lgggGgggl./.o.g.G.g.o./ooo..g..ooo/ooo..g..ooo/.o..GgG..o.",
	&"iris": "...p.../.p.p.p./.ppppp./p.pyp.p/..pyp../...g.../...g.l./.l.gll./.llgl../..lg.../..GgG..",
	&"sprig": "..l../.lgl./..g../l.g.l/.lgl./..g../l.g.l/.GgG.",
	&"bud": ".y./ywy/.y.",
	&"rabbit": "...ww.ww......./...wt.wt......./...wtwwt......./...wwwww......./..wwwwkw......./..owwwwwwwww.../...wwwwwwwwwww./....wwwwwwwwwwt/....wwwwwwwwwtw/....wwtwwwwwwt./...www..wwwww..",
	&"rarity0": "..###../.#####./#######/#######/#######/.#####./..###..",
	&"rarity1": "...#.../..###../.#####./#######/.#####./..###../...#...",
	&"rarity2": "...#.../...#.../..###../..###../.#####./.#####./#######",
	&"rarity3": "...#.../...#.../#######/.#####./..###../.##.##./.#...#.",
	&"rarity4": "##...##/###.###/.#####./..###../.#####./###.###/##...##",
	&"better": "...#.../..###../.#####./#######/..###../..###../..###..",
	&"worse": "..###../..#.#../..#.#../###.###/.#...#./..#.#../...#...",
	&"lock": "..###../.#...#./.#...#./#######/###.###/###.###/#######",
}

static var _woven: Dictionary[StringName, ImageTexture] = {}


static func motif_image(name: StringName) -> Image:
	var lines: PackedStringArray = _MOTIFS[name].split("/")
	var picture: Image = Image.create_empty(lines[0].length(), lines.size(), false, Image.FORMAT_RGBA8)
	for y: int in lines.size():
		for x: int in lines[y].length():
			if lines[y][x] != ".":
				picture.set_pixel(x, y, Color(_WOOLS[lines[y][x]]))
	return picture


static func motif(name: StringName) -> ImageTexture:
	if not _woven.has(name):
		_woven[name] = ImageTexture.create_from_image(motif_image(name))
	return _woven[name]


## Un segno di 16×16 nelle lane scelte.
static func sign(icon: StringName, fill: Color, light: Color) -> ImageTexture:
	var id := StringName("%s %s %s" % [icon, fill.to_html(), light.to_html()])
	if not _woven.has(id):
		_woven[id] = Pictogram.texture(icon, fill, light)
	return _woven[id]


## Un motivo con il contorno scuro, come le figure degli arazzi.
static func outlined(canvas: CanvasItem, picture: Texture2D, box: Rect2, tone: Color = Color.WHITE) -> void:
	for step: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		canvas.draw_texture_rect(picture, Rect2(box.position + step, box.size), false, Color.BLACK)
	canvas.draw_texture_rect(picture, box, false, tone)


## Una toppa rettangolare: bordo scuro, filo chiaro, fondo.
static func patch(canvas: CanvasItem, box: Rect2, ground: Color, trim: Color) -> void:
	canvas.draw_rect(box, INK)
	canvas.draw_rect(box.grow(-1.0), trim)
	canvas.draw_rect(box.grow(-2.0), ground)


## Lo scudo dell'araldica: dritto in alto, a punta in basso.
static func shield(canvas: CanvasItem, box: Rect2, ground: Color, trim: Color) -> void:
	for layer: int in 3:
		var tone: Color = [INK, trim, ground][layer]
		var inner: Rect2 = box.grow(-layer)
		for row: int in int(inner.size.y):
			var low: float = maxf(0.0, (row / inner.size.y - 0.42) / 0.58)
			var half: float = roundf(inner.size.x * 0.5 * (1.0 - pow(low, 2.3)))
			canvas.draw_rect(Rect2(inner.get_center().x - half, inner.position.y + row, half * 2.0, 1.0), tone)


## Un cartiglio di lino con le code piegate.
static func scroll(canvas: CanvasItem, box: Rect2) -> void:
	for side: float in [-1.0, 1.0]:
		var x: float = box.position.x - 5.0 if side < 0.0 else box.end.x - 3.0
		canvas.draw_rect(Rect2(x, box.position.y + 3.0, 8.0, box.size.y), INK)
		canvas.draw_rect(Rect2(x + 1.0, box.position.y + 4.0, 6.0, box.size.y - 2.0), CORD.darkened(0.2))
		for row: int in 3:
			canvas.draw_rect(Rect2(x if side < 0.0 else x + 8.0 - 3.0 + row, box.get_center().y + 1.0 + row, 3.0 - row, 1.0), INK)
	patch(canvas, box, LINEN, CORD)


## Ordito nudo: quello che resta quando la trama si disfa.
static func bare_warp(canvas: CanvasItem, box: Rect2) -> void:
	canvas.draw_rect(box, INK)
	for x: int in range(0, int(box.size.x), 2):
		canvas.draw_rect(Rect2(box.position.x + x, box.position.y, 1.0, box.size.y), Color("8d7a59"))
