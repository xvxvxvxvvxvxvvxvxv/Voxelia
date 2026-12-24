class_name VerdictMark
extends Control
## Il segno di un giudizio: freccia in su, freccia in giù, giro da rifare. La forma dice tutto anche senza il colore.

const TONES: Dictionary[AudioJudgements.Verdict, Color] = {
	AudioJudgements.Verdict.BETTER: Color("2f6b2c"), AudioJudgements.Verdict.WORSE: Color("a5301f"), AudioJudgements.Verdict.REDO: Color("1f5f93"),
}

var verdict := AudioJudgements.Verdict.NONE:
	set(value):
		verdict = value
		queue_redraw()


func _init(side: float = 26.0) -> void:
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if verdict == AudioJudgements.Verdict.NONE:
		return
	var middle: Vector2 = size * 0.5
	var arm: float = minf(size.x, size.y) * 0.5
	var tone: Color = TONES[verdict]
	if verdict == AudioJudgements.Verdict.REDO:
		draw_arc(middle, arm * 0.62, -PI * 0.25, PI * 1.35, 24, tone, arm * 0.34, true)
		var tip: Vector2 = middle + Vector2.from_angle(-PI * 0.25) * arm * 0.62
		draw_colored_polygon([tip + Vector2(-arm * 0.6, -arm * 0.05), tip + Vector2(arm * 0.32, -arm * 0.6), tip + Vector2(arm * 0.3, arm * 0.4)], tone)
		return
	var up: float = -1.0 if verdict == AudioJudgements.Verdict.BETTER else 1.0
	var arrow: PackedVector2Array = []
	for point: Vector2 in [Vector2(0, 0.9), Vector2(0.85, 0), Vector2(0.32, 0), Vector2(0.32, -0.85), Vector2(-0.32, -0.85), Vector2(-0.32, 0), Vector2(-0.85, 0)]:
		arrow.append(middle + Vector2(point.x, point.y * up) * arm)
	draw_colored_polygon(arrow, tone)
