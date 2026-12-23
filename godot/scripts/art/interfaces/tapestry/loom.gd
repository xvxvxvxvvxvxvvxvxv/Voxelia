class_name Loom
extends TextureRect
## Il telaio: una tela a bassa risoluzione, un pixel per punto, mostrata grande dallo shader che disegna i fili.

signal weaving(canvas: CanvasItem)

var glass := ShaderMaterial.new()
var _frame := SubViewport.new()
var _canvas := Control.new()


## [param box] è in punti; il telaio si mette da solo al posto giusto sullo schermo.
func _init(box: Rect2, folds: float = 0.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fit(box)
	_frame.transparent_bg = true
	_frame.disable_3d = true
	_frame.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_canvas.draw.connect(func() -> void: weaving.emit(_canvas))
	_frame.add_child(_canvas)
	add_child(_frame)
	glass.shader = load("res://shaders/ui/stitch.gdshader")
	glass.set_shader_parameter(&"folds", folds)
	material = glass


func _ready() -> void:
	texture = _frame.get_texture()
	glass.set_shader_parameter(&"cloth", _frame.get_texture())


## Cambia la misura della tela, in punti.
func fit(box: Rect2) -> void:
	ArtInterface.place(self, Rect2(box.position * Stitch.SIDE, box.size * Stitch.SIDE))
	_frame.size = Vector2i(box.size)
	_canvas.queue_redraw()


## Ridisegna la tela.
func again() -> void:
	_canvas.queue_redraw()


## Ferma il telaio quando il telo è chiuso.
func rest(resting: bool) -> void:
	_frame.render_target_update_mode = SubViewport.UPDATE_DISABLED if resting else SubViewport.UPDATE_ALWAYS
