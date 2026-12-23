class_name TapestryFrieze
extends Control
## L'HUD dell'Arazzo: un fregio lungo tutto il bordo in basso. Vita e fiato sono trama tessuta; quello che manca è ordito nudo.
## In una finestra più larga il fregio si allunga e i suoi tre gruppi (eroe, mosse, bussola) si allontanano.

const BOX := Rect2(0.0, 316.0, 640.0, 44.0)
const LIFE := Rect2(54.0, 11.0, 172.0, 13.0)
const STAMINA := Rect2(54.0, 28.0, 126.0, 7.0)
const FIRST_SKILL: float = 262.0
const SKILL_STEP: float = 42.0
const COMPASS := Rect2(450.0, 10.0, 176.0, 27.0)
const TONES: PackedStringArray = ["8a2c28", "2b4766", "bd8a30", "3f6340"]
## Quanto cielo si vede nella bussola, in radianti.
const SIGHT: float = PI * 1.1

var hero: HeroSheet
var stage: ArtStage
var _loom := Loom.new(BOX)
## Quanti punti è largo adesso.
var _wide: float = BOX.size.x
var _life_text: Label
var _potions_text: Label
var _winds: Array[Label] = []
var _sky := Control.new()
var _yaw: float = INF
var _goal: float = 0.0


func _init(sheet: HeroSheet, on_stage: ArtStage) -> void:
	hero = sheet
	stage = on_stage
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_loom.weaving.connect(_weave)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_loom)
	var left: Control = ArtInterface.pin(Control.new(), Vector2(0.0, 1.0))
	var middle: Control = ArtInterface.pin(Control.new(), Vector2(0.5, 1.0))
	var right: Control = ArtInterface.pin(Control.new(), Vector2(1.0, 1.0))
	for sheet: Control in [left, middle, right]:
		add_child(sheet)
	var level: Label = ArtInterface.label(str(hero.level), &"Level")
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(left, level, Rect2(12.0, 7.0, 34.0, 34.0))
	_life_text = ArtInterface.label("", &"Yarn")
	_life_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_put(left, _life_text, Rect2(LIFE.position + Vector2(5.0, 0.0), LIFE.size))
	for i: int in ArtInterface.SKILLS.size():
		var key := InputGlyph.new(ArtInterface.SKILLS[i], 32.0)
		middle.add_child(key)
		key.center_on((BOX.position + Vector2(FIRST_SKILL + i * SKILL_STEP + 15.0, 1.0)) * Stitch.SIDE)
	_potions_text = ArtInterface.label("", &"Yarn")
	_put(middle, _potions_text, Rect2(FIRST_SKILL + 3 * SKILL_STEP + 21.0, 23.0, 12.0, 12.0))
	_sky.clip_contents = true
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(right, _sky, COMPASS.grow(-3.0))
	for wind: String in ["compass.north", "compass.east", "compass.south", "compass.west"]:
		var letter: Label = ArtInterface.label(wind, &"Wind")
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.size = Vector2(60.0, 60.0)
		_sky.add_child(letter)
		_winds.append(letter)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	_wide = ceilf(size.x / Stitch.SIDE)
	_loom.fit(Rect2(0.0, 0.0, _wide, BOX.size.y))
	_loom.position.y = size.y - BOX.size.y * Stitch.SIDE


func _put(sheet: Control, node: Control, box: Rect2) -> void:
	sheet.add_child(node)
	ArtInterface.place(node, Rect2((BOX.position + box.position) * Stitch.SIDE, box.size * Stitch.SIDE))


func refresh() -> void:
	_life_text.text = "%d / %d" % [hero.life, hero.life_max()]
	_potions_text.text = str(hero.potions)
	_loom.again()


## La bussola si ritesse solo quando la telecamera gira.
func _process(_delta: float) -> void:
	var toward: Vector3 = stage.goal - stage.hero.position
	var yaw: float = -deg_to_rad(stage.camera.yaw)
	var goal: float = atan2(toward.x, -toward.z)
	if is_equal_approx(yaw, _yaw) and is_equal_approx(goal, _goal):
		return
	_yaw = yaw
	_goal = goal
	for i: int in 4:
		_winds[i].position = Vector2(_sky.size.x * 0.5 + _across(i * PI * 0.5) * Stitch.SIDE - 30.0, 8.0)
	_loom.again()


## Dove cade una direzione del mondo nella striscia, in punti dal centro.
func _across(heading: float) -> float:
	return angle_difference(_yaw, heading) / SIGHT * COMPASS.size.x


func _weave(canvas: CanvasItem) -> void:
	var wide: float = _wide
	canvas.draw_rect(Rect2(0.0, 0.0, wide, 1.0), Color(0.05, 0.04, 0.05, 0.35))
	canvas.draw_rect(Rect2(0.0, 1.0, wide, 1.0), Color(0.05, 0.04, 0.05, 0.6))
	canvas.draw_rect(Rect2(0.0, 2.0, wide, 42.0), Stitch.INK)
	canvas.draw_rect(Rect2(0.0, 3.0, wide, 1.0), Stitch.CORD)
	canvas.draw_rect(Rect2(0.0, 8.0, wide, 31.0), Stitch.NIGHT)
	# Denti di lupo in alto, un filo di lino in basso.
	for i: int in int(wide / 8.0):
		var wool: Color = Stitch.RED if i % 2 == 0 else Stitch.GOLD
		for row: int in 4:
			canvas.draw_rect(Rect2(i * 8.0 + row, 4.0 + row, 8.0 - row * 2.0, 1.0), wool)
	canvas.draw_rect(Rect2(0.0, 40.0, wide, 1.0), Stitch.CORD)
	for i: int in int(wide / 6.0):
		canvas.draw_rect(Rect2(i * 6.0 + 1.0, 41.0, 4.0, 2.0), Stitch.RED if i % 2 == 0 else Stitch.LINEN)
	_medal(canvas)
	_thread(canvas, LIFE, hero.life / float(hero.life_max()), Color("b8402f"), Color("dd7a56"))
	_thread(canvas, STAMINA, hero.stamina / float(hero.stamina_max), Color("bd8a30"), Color("f0cf78"))
	canvas.draw_set_transform(Vector2(floorf((wide - BOX.size.x) * 0.5), 0.0))
	for i: int in ArtInterface.SKILLS.size():
		var box := Rect2(FIRST_SKILL + i * SKILL_STEP, 9.0, 30.0, 32.0)
		Stitch.shield(canvas, box, Color(TONES[i]), Stitch.LINEN)
		canvas.draw_texture_rect(Stitch.sign(ArtInterface.SKILLS[i], Stitch.LINEN, Color(TONES[i]).lightened(0.55)), Rect2(box.position + Vector2(7.0, 6.0), Vector2(16.0, 16.0)), false)
	for sprig: float in [240.0, 434.0]:
		canvas.draw_texture_rect(Stitch.motif(&"iris"), Rect2(sprig, 18.0, 7.0, 11.0), false)
	canvas.draw_set_transform(Vector2(wide - BOX.size.x, 0.0))
	_compass(canvas)


## Il livello in un rombo araldico.
func _medal(canvas: CanvasItem) -> void:
	var middle := Vector2(29.0, 23.0)
	for layer: int in 4:
		var reach: int = 20 - layer * 1 - (1 if layer == 3 else 0)
		var tone: Color = [Stitch.INK, Stitch.GOLD, Stitch.GOLD, Stitch.MADDER][layer]
		for row: int in range(-reach, reach + 1):
			var half: float = reach - absi(row)
			canvas.draw_rect(Rect2(middle.x - half, middle.y + row, half * 2.0 + 1.0, 1.0), tone)


## Una fascia di trama. Il confine con l'ordito è sfilacciato: ogni fila finisce in un punto diverso.
func _thread(canvas: CanvasItem, box: Rect2, amount: float, wool: Color, light: Color) -> void:
	canvas.draw_rect(box.grow(1.0), Stitch.CORD)
	Stitch.bare_warp(canvas, box)
	var full: float = roundf(box.size.x * clampf(amount, 0.0, 1.0))
	for row: int in int(box.size.y):
		var loose: float = 0.0 if amount >= 1.0 else float((row * 7 + 3) % 5)
		canvas.draw_rect(Rect2(box.position.x, box.position.y + row, maxf(0.0, full - loose), 1.0), wool)
	# Un tralcio più chiaro corre nella trama.
	var middle: float = box.get_center().y - 0.5
	for x: int in range(0, int(full) - 5):
		var lift: float = roundf(sin(x * 0.42) * (box.size.y * 0.5 - 1.5))
		canvas.draw_rect(Rect2(box.position.x + x, floorf(middle + lift), 1.0, 1.0), light)
		if x % 15 == 7 and box.size.y > 10.0:
			canvas.draw_rect(Rect2(box.position.x + x - 1.0, middle - 1.0, 3.0, 3.0), light)


func _compass(canvas: CanvasItem) -> void:
	Stitch.patch(canvas, COMPASS, Color("e3d3ab"), Stitch.CORD)
	var middle: float = COMPASS.get_center().x
	for step: int in 24:
		var across: float = roundf(_across(step * TAU / 24.0))
		if absf(across) < COMPASS.size.x * 0.5 - 4.0:
			var tall: float = 5.0 if step % 3 == 0 else 3.0
			canvas.draw_rect(Rect2(middle + across, COMPASS.end.y - 2.0 - tall, 1.0, tall), Color("6b5238"))
	# La meta: una corona. Quando è alle spalle resta sul bordo, dalla parte in cui conviene girarsi.
	var reach: float = COMPASS.size.x * 0.5 - 12.0
	var spot: float = clampf(roundf(_across(_goal)), -reach, reach)
	Stitch.outlined(canvas, Stitch.sign(&"crown", Stitch.GOLD, Color("f6df9a")), Rect2(middle + spot - 8.0, COMPASS.position.y + 4.0, 16.0, 16.0))
	for row: int in 5:
		canvas.draw_rect(Rect2(middle - 4.0 + row, COMPASS.position.y + row, 9.0 - row * 2.0, 1.0), Stitch.RED)
