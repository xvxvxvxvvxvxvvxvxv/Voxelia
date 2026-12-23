class_name ThemeScaler
extends RefCounted
## Ingrandisce le scritte di un tema. Perché funzioni ovunque, le scene non scrivono mai una
## dimensione del testo a mano: usano le varianti del tema («Title», «Small»…).


static func scaled(source: Theme, factor: float) -> Theme:
	var copy: Theme = source.duplicate()
	copy.default_font_size = roundi(source.default_font_size * factor)
	for type: String in source.get_font_size_type_list():
		for item: String in source.get_font_size_list(type):
			copy.set_font_size(item, type, roundi(source.get_font_size(item, type) * factor))
	return copy
