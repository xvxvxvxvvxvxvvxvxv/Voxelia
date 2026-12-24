class_name WorkshopTheme
extends RefCounted
## Il tema della Bottega. Testo scuro sulla carta, gesso sul legno scuro; i bottoni sono pezzi di legno.

const INK := Color("2e1d13")
const SOFT_INK := Color("6b4a31")


## Font, colori e bottoni della Bottega: un tema solo per tutte le schermate.
static func make() -> Theme:
	var theme := Theme.new()
	var plain: Font = load("res://resources/fonts/alegreya_sans_medium.res")
	var heavy: Font = load("res://resources/fonts/alegreya_sans_extrabold.res")
	var wood_type: Font = load("res://resources/fonts/averia_serif_libre_bold.res")
	theme.default_font = plain
	theme.default_font_size = 26
	theme.set_color(&"font_color", &"Label", WorkshopCraft.CHALK)
	for variant: Array in [[&"Title", wood_type, 58, WorkshopCraft.CHALK], [&"Heading", wood_type, 33, INK], [&"Number", heavy, 30, WorkshopCraft.CHALK], [&"Big", wood_type, 40, INK], [&"PageTitle", wood_type, 50, INK],
			[&"Small", plain, 22, SOFT_INK], [&"Hit", heavy, 34, Color.WHITE], [&"HitStrong", heavy, 50, Color.WHITE], [&"HitWord", wood_type, 30, Color.WHITE], [&"BossName", wood_type, 40, WorkshopCraft.CHALK], [&"Ink", plain, 26, INK], [&"Reading", plain, 31, INK], [&"InkStrong", heavy, 28, INK]]:
		var type: StringName = variant[0]
		theme.set_type_variation(type, &"Label")
		theme.set_font(&"font", type, variant[1] as Font)
		theme.set_font_size(&"font_size", type, variant[2] as int)
		theme.set_color(&"font_color", type, variant[3] as Color)
	# Quello che sta sopra il mondo ha un contorno scuro: si legge su qualunque sfondo.
	for over: StringName in [&"Hit", &"HitStrong", &"HitWord", &"BossName"]:
		theme.set_constant(&"outline_size", over, 12)
		theme.set_color(&"font_outline_color", over, Color(0.12, 0.07, 0.04, 0.95))
	theme.set_font(&"font", &"Button", heavy)
	theme.set_font_size(&"font_size", &"Button", 24)
	_key_style(theme, &"Button", WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, INK)
	theme.set_type_variation(&"Primary", &"Button")
	_key_style(theme, &"Primary", WorkshopCraft.RED, Color("7d2118"), WorkshopCraft.CHALK)
	theme.set_type_variation(&"Quiet", &"Button")
	_key_style(theme, &"Quiet", Color("b98d58"), Color("8a6238"), INK)
	for tab: Array in [[&"Tab", Color("b98d58"), Color("8a6238")], [&"TabOn", WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK]]:
		var type: StringName = tab[0]
		theme.set_type_variation(type, &"Button")
		_key_style(theme, type, tab[1] as Color, tab[2] as Color, INK, 9.0)
		theme.set_constant(&"icon_max_width", type, 48)
	theme.set_type_variation(&"PlaqueOn", &"Button")
	_key_style(theme, &"PlaqueOn", WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, INK, 16.0)
	_plaque_style(theme)
	_row_style(theme)
	_scroll_style(theme)
	_speech_style(theme)
	theme.set_font(&"font", &"InputGlyph", heavy)
	theme.set_color(&"cap", &"InputGlyph", Color("f3eee2"))
	theme.set_color(&"edge", &"InputGlyph", Color("4a3123"))
	theme.set_color(&"letter", &"InputGlyph", INK)
	return theme


## La voce non scelta: lo stesso posto di quella scelta, ma senza spessore.
static func _plaque_style(theme: Theme) -> void:
	theme.set_type_variation(&"Plaque", &"Button")
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		var flat := StyleBoxFlat.new()
		flat.bg_color = Color(INK, 0.22 if state == &"hover" else 0.12)
		flat.set_corner_radius_all(7)
		flat.content_margin_left = 16.0
		flat.content_margin_right = 16.0
		flat.content_margin_top = 10.0
		flat.content_margin_bottom = 10.0
		theme.set_stylebox(state, &"Plaque", flat)
	for color: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"]:
		theme.set_color(color, &"Plaque", INK)


static func _row_style(theme: Theme) -> void:
	theme.set_type_variation(&"OptionRow", &"PanelContainer")
	var plain := StyleBoxEmpty.new()
	plain.content_margin_left = 14.0
	plain.content_margin_right = 14.0
	plain.content_margin_top = 10.0
	plain.content_margin_bottom = 10.0
	theme.set_stylebox(&"panel", &"OptionRow", plain)
	var pencil := StyleBoxFlat.new()
	pencil.bg_color = Color(WorkshopCraft.CHALK, 0.28)
	pencil.border_color = WorkshopWell.PENCIL
	pencil.set_border_width_all(4)
	pencil.set_corner_radius_all(12)
	theme.set_stylebox(&"focus", &"OptionRow", pencil)


## Quello che dice la gente per strada: un cartoncino chiaro, senza spago perché sta in aria.
static func _speech_style(theme: Theme) -> void:
	theme.set_type_variation(&"SpeechTag", &"PanelContainer")
	var card := StyleBoxFlat.new()
	card.bg_color = Color(WorkshopCraft.CHALK, 0.94)
	card.border_color = WorkshopCraft.BIRCH_DARK
	card.border_width_bottom = 4
	card.set_corner_radius_all(5)
	card.content_margin_left = 14.0
	card.content_margin_right = 14.0
	card.content_margin_top = 5.0
	card.content_margin_bottom = 7.0
	theme.set_stylebox(&"panel", &"SpeechTag", card)


## La barra per scorrere: un listello che corre in una scanalatura.
static func _scroll_style(theme: Theme) -> void:
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color(INK, 0.16)
	groove.set_corner_radius_all(6)
	groove.content_margin_left = 6.0
	groove.content_margin_right = 6.0
	theme.set_stylebox(&"scroll", &"VScrollBar", groove)
	theme.set_stylebox(&"scroll_focus", &"VScrollBar", groove)
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		var slat := StyleBoxFlat.new()
		slat.bg_color = WorkshopCraft.BIRCH_DARK if state == &"grabber" else WorkshopCraft.BIRCH_LIGHT
		slat.set_corner_radius_all(6)
		theme.set_stylebox(state, &"VScrollBar", slat)


## Un bottone è un pezzo di legno: ha uno spessore, e quando si preme scende.
static func _key_style(theme: Theme, type: StringName, face: Color, side: Color, text: Color, margin: float = 20.0) -> void:
	for state: StringName in [&"normal", &"hover", &"pressed", &"disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = face.lightened(0.12) if state == &"hover" else face
		style.border_color = side
		style.border_width_bottom = 2 if state == &"pressed" else 7
		style.expand_margin_top = -4.0 if state == &"pressed" else 0.0
		style.set_corner_radius_all(7)
		style.content_margin_left = margin
		style.content_margin_right = margin
		style.content_margin_top = 10.0 if state == &"pressed" else 7.0
		style.content_margin_bottom = 10.0 if state == &"pressed" else 13.0
		if state == &"disabled":
			style.bg_color = face.lerp(Color("7a6a58"), 0.6)
		theme.set_stylebox(state, type, style)
	var pencil := StyleBoxFlat.new()
	pencil.draw_center = false
	pencil.border_color = WorkshopWell.PENCIL
	pencil.set_border_width_all(4)
	pencil.set_corner_radius_all(12)
	pencil.set_expand_margin_all(6.0)
	theme.set_stylebox(&"focus", type, pencil)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_focus_color", &"font_pressed_color"]:
		theme.set_color(state, type, text)
	theme.set_color(&"font_disabled_color", type, Color(text, 0.5))
