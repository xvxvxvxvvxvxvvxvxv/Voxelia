class_name InkSign
extends TextureRect
## Un pittogramma dentro una riga: quadrato, a voxel netti, dell'inchiostro che serve.


func _init(sign: StringName, side: float, fill: Color = WorkshopTheme.INK, light: Color = Color("9a6d40")) -> void:
	texture = Pictogram.texture(sign, fill, light)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	custom_minimum_size = Vector2(side, side)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
