class_name FilmPreview
extends CanvasLayer
## Un filmato fotografato a uno o più secondi: «--foto=filmato --film=prologo --secondo=3,12». Con più secondi viene un foglio di provini.

## Il filmato arriva al momento chiesto girando davvero per un poco: passi, polvere e schegge devono essere a metà del loro movimento.
const RUN_UP: float = 0.9

var film_id: String = Films.PROLOGUE


func _ready() -> void:
	add_to_group(PhotoMode.BUSY_GROUP)
	var line := CommandLine.of_game()
	var seconds: PackedStringArray = line.text("secondo", "3").split(",", false)
	var journey: Journey = Journey.newborn("Lyra", {}, 1)
	var film: Film = Films.of(line.text("film", film_id), [] as Array[String])
	if film == null:
		push_error("il filmato «%s» non esiste" % line.text("film", film_id))
		remove_from_group(PhotoMode.BUSY_GROUP)
		return
	var began: int = Time.get_ticks_msec()
	var player := FilmPlayer.new(film, journey)
	player.stop_at = 0.0
	add_child(player)
	while player.is_in_group(PhotoMode.BUSY_GROUP):
		await get_tree().process_frame
	print("MISURA filmato %s: preparato in %d ms" % [film.id, Time.get_ticks_msec() - began])
	var shots: Array[Image] = []
	for second: String in seconds:
		await player.show_at(float(second), RUN_UP)
		if seconds.size() > 1:
			await RenderingServer.frame_post_draw
			shots.append(get_viewport().get_texture().get_image())
	if not shots.is_empty():
		player.hide()
		_lay_out(shots)
	remove_from_group(PhotoMode.BUSY_GROUP)


func _lay_out(shots: Array[Image]) -> void:
	var grid := GridContainer.new()
	grid.columns = ceili(sqrt(shots.size()))
	grid.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(grid)
	for image: Image in shots:
		image.generate_mipmaps()
		var picture := TextureRect.new()
		picture.texture = ImageTexture.create_from_image(image)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		picture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_child(picture)
