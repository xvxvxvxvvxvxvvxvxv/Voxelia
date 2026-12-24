class_name PriceMark
extends HBoxContainer
## Una somma di monete: il numero e la moneta. Se non bastano il numero è rosso e la moneta è vuota: si capisce anche senza il colore,
## e non sembra un prezzo scontato come farebbe una riga sopra.

const POOR := Color("a5301f")

var _number: Label


func _init(amount: int, is_enough: bool = true, variant: StringName = &"PriceText", coin: float = 28.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_theme_constant_override(&"separation", 6)
	_number = ArtInterface.label(grouped(amount), variant)
	_number.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(_number)
	add_child(InkSign.new(&"coin", coin, Color("7a4d12") if is_enough else Color(POOR, 0.75), Color("e8b64a") if is_enough else Color(POOR, 0.12)))
	if not is_enough:
		_number.add_theme_color_override(&"font_color", POOR)


## 15000 → «15 000»: le migliaia si staccano, uguale in tutte le lingue.
static func grouped(amount: int) -> String:
	var digits: String = str(absi(amount))
	var text: String = ""
	while digits.length() > 3:
		text = " " + digits.right(3) + text
		digits = digits.left(-3)
	return ("−" if amount < 0 else "") + digits + text
