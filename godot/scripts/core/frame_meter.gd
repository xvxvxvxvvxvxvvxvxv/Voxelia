class_name FrameMeter
extends Node
## Misura quanto costa disegnare la scena aperta, senza sincronia verticale:
##   node godot/tools/foto.mjs vetrata_piazza --misura=4
## Stampa i fotogrammi al secondo, il fotogramma lento (l'uno per cento peggiore) e il tempo della scheda video.

const WARM_UP_FRAMES: int = 60


func measure(shot_name: String, seconds: float) -> void:
	var before: DisplayServer.VSyncMode = DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var view: RID = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	for i: int in WARM_UP_FRAMES:
		await get_tree().process_frame
	var frames: PackedFloat64Array = []
	var gpu: PackedFloat64Array = []
	var last: int = Time.get_ticks_usec()
	var end: int = last + roundi(seconds * 1000000.0)
	while last < end:
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		last = now
	RenderingServer.viewport_set_measure_render_time(view, false)
	DisplayServer.window_set_vsync_mode(before)
	var whole: Dictionary[String, float] = summary(frames)
	print("MISURA %s %s: %d fps, fotogramma %.1f ms, lento %.1f ms, scheda video %.1f ms, %d chiamate, %.1f milioni di triangoli" % [
		shot_name, RenderingServer.get_current_rendering_method(), roundi(whole["fps"]), whole["media"], whole["lento"], summary(gpu)["media"],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000000.0])


static func summary(times: PackedFloat64Array) -> Dictionary[String, float]:
	if times.is_empty():
		return {"media": 0.0, "fps": 0.0, "lento": 0.0}
	var total: float = 0.0
	for time: float in times:
		total += time
	var sorted: PackedFloat64Array = times.duplicate()
	sorted.sort()
	var mean: float = total / times.size()
	return {"media": mean, "fps": 1000.0 / mean if mean > 0.0 else 0.0, "lento": sorted[mini(times.size() - 1, floori(times.size() * 0.99))]}
