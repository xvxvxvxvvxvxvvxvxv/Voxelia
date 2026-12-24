class_name FoePlates
extends Control
## La vita dei nemici: una riga di cubetti rossi sopra chi è stato ferito o è in allarme, e una riga grande in alto per il boss.

const CUBES: int = 6
const CUBE: float = 11.0
const GAP: float = 2.0
const WOOD := Color("4a2f20")
const EMPTY := Color("77553c")
const RED := Color("c23b2c")
const BOSS_CUBES: int = 24
const BOSS_WIDTH: float = 470.0

var camera: Camera3D
var boss_name := Label.new()
var _view: BattleView
var _shown_boss: float = 1.0


func _init(view: Camera3D, battle_view: BattleView) -> void:
	camera = view
	_view = battle_view
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_name.theme_type_variation = &"BossName"
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_name.visible = false
	boss_name.set_anchors_preset(Control.PRESET_TOP_WIDE)
	boss_name.offset_top = 34.0
	add_child(boss_name)


func _process(delta: float) -> void:
	var boss: Foe = boss()
	boss_name.visible = boss != null
	if boss != null:
		boss_name.text = tr(boss.title)
		_shown_boss = move_toward(_shown_boss, boss.life / float(boss.life_max), delta * 0.35)
	else:
		_shown_boss = 1.0
	queue_redraw()


## Il boss con cui si sta combattendo.
func boss() -> Foe:
	for foe: Foe in _view.battle.foes:
		if foe.is_boss and foe.is_alert and not foe.has_surrendered:
			return foe
	return null


func _draw() -> void:
	var ratio: Vector2 = get_viewport().get_visible_rect().size / size if size.x > 0.0 else Vector2.ONE
	for view: FoeView in _view.living():
		var foe: Foe = view.foe
		if foe.is_boss or foe.has_surrendered or not (foe.is_alert or foe.life < foe.life_max) or not view.figure.visible:
			continue
		var above: Vector3 = view.top() + Vector3.UP * 0.34
		if camera.is_position_behind(above):
			continue
		var middle: Vector2 = camera.unproject_position(above) / ratio
		var wide: float = CUBES * (CUBE + GAP) - GAP
		var corner: Vector2 = (middle - Vector2(wide * 0.5, CUBE)).round()
		draw_rect(Rect2(corner - Vector2(3.0, 3.0), Vector2(wide + 6.0, CUBE + 6.0)), WOOD)
		if foe.is_champion:
			draw_rect(Rect2(corner - Vector2(5.0, 5.0), Vector2(wide + 10.0, CUBE + 10.0)), Color("e0a63a"), false, 2.0)
		_cubes(corner, CUBES, CUBE, foe.life / float(foe.life_max), RED)
	var big: Foe = boss()
	if big != null:
		_draw_boss(big)


func _draw_boss(foe: Foe) -> void:
	var side: float = (BOSS_WIDTH - GAP * (BOSS_CUBES - 1)) / BOSS_CUBES
	var corner := Vector2(size.x * 0.5 - BOSS_WIDTH * 0.5, 92.0)
	draw_rect(Rect2(corner - Vector2(9.0, 9.0), Vector2(BOSS_WIDTH + 18.0, side + 18.0)), WOOD)
	draw_rect(Rect2(corner - Vector2(9.0, 9.0), Vector2(BOSS_WIDTH + 18.0, 4.0)), Color("8a6238"))
	var part: float = foe.life / float(foe.life_max)
	_cubes(corner, BOSS_CUBES, side, _shown_boss, Color("e8c47a"))
	_cubes(corner, BOSS_CUBES, side, part, RED, false)
	# Le due tacche dove cambia fase.
	for notch: float in [1.0 / 3.0, 2.0 / 3.0]:
		var x: float = corner.x + BOSS_WIDTH * notch - GAP * 0.5
		draw_rect(Rect2(x - 2.0, corner.y - 13.0, 4.0, side + 26.0), Color("e6c794"))


func _cubes(corner: Vector2, count: int, side: float, part: float, tone: Color, with_empty: bool = true) -> void:
	var filled: float = clampf(part, 0.0, 1.0) * count
	for i: int in count:
		var place := corner + Vector2(i * (side + GAP), 0.0)
		if with_empty:
			draw_rect(Rect2(place, Vector2(side, side)), EMPTY)
		var share: float = clampf(filled - i, 0.0, 1.0)
		if share > 0.05:
			draw_rect(Rect2(place, Vector2(side * share, side)), tone)
			draw_rect(Rect2(place, Vector2(side * share, side * 0.28)), tone.lightened(0.25))
