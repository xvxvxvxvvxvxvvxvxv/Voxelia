class_name WorkshopTheme
extends RefCounted
## Il tema della Bottega. Testo scuro sulla carta, gesso sul legno scuro; i bottoni sono pezzi di legno.

const INK := Color("2e1d13")
const SOFT_INK := Color("6b4a31")
## L'inchiostro dei timbri, più scuro della matita: si legge sulla carta anche in piccolo.
const STAMP := Color("9c2c1d")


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
			[&"Small", plain, 22, SOFT_INK], [&"Hit", heavy, 34, Color.WHITE], [&"HitStrong", heavy, 50, Color.WHITE], [&"HitWord", wood_type, 30, Color.WHITE], [&"BossName", wood_type, 40, WorkshopCraft.CHALK], [&"Ink", plain, 26, INK], [&"InkStrong", heavy, 28, INK],
			[&"Speech", plain, 33, INK], [&"Reading", plain, 31, INK], [&"PlankText", heavy, 25, INK], [&"PlankTextLight", heavy, 25, WorkshopCraft.CHALK],
			[&"PlankNote", plain, 21, SOFT_INK], [&"PlankNoteLight", plain, 21, Color("f3d9c4")], [&"StampText", heavy, 21, STAMP], [&"PriceText", heavy, 24, INK], [&"PriceBig", heavy, 34, INK], [&"SoldText", heavy, 25, Color("ffe9e0")], [&"PlainLight", plain, 24, Color("e6d3b8")]]:
		var type: StringName = variant[0]
		theme.set_type_variation(type, &"Label")
		theme.set_font(&"font", type, variant[1] as Font)
		theme.set_font_size(&"font_size", type, variant[2] as int)
		theme.set_color(&"font_color", type, variant[3] as Color)
	# Quello che sta sopra il mondo ha un contorno scuro: si legge su qualunque sfondo.
	for over: StringName in [&"Hit", &"HitStrong", &"HitWord", &"BossName"]:
		theme.set_constant(&"outline_size", over, 12)
		theme.set_color(&"font_outline_color", over, Color(0.12, 0.07, 0.04, 0.95))
	# I filmati: gesso su immagini in movimento, con un'ombra morbida al posto del contorno.
	for film: Array in [[&"FilmText", plain, 37], [&"FilmName", wood_type, 30], [&"FilmTitle", wood_type, 88], [&"FilmSubtitle", wood_type, 44]]:
		var type: StringName = film[0]
		theme.set_type_variation(type, &"Label")
		theme.set_font(&"font", type, film[1] as Font)
		theme.set_font_size(&"font_size", type, film[2] as int)
		theme.set_color(&"font_color", type, Color("f0c878") if type == &"FilmName" else WorkshopCraft.CHALK)
		theme.set_color(&"font_shadow_color", type, Color(0.04, 0.03, 0.05, 0.75))
		theme.set_constant(&"shadow_offset_x", type, 0)
		theme.set_constant(&"shadow_offset_y", type, 3)
		theme.set_constant(&"shadow_outline_size", type, 10)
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
	for plank: Array in [[&"Plank", WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK], [&"PlankMain", WorkshopCraft.RED, Color("7d2118")], [&"PlankQuiet", Color("c69c66"), Color("8a6238")]]:
		var type: StringName = plank[0]
		theme.set_type_variation(type, &"Button")
		_key_style(theme, type, plank[1] as Color, plank[2] as Color, INK, 16.0)
	theme.set_constant(&"line_spacing", &"Speech", 5)
	theme.set_constant(&"line_spacing", &"Reading", 6)
	theme.set_constant(&"line_spacing", &"PlankText", -2)
	theme.set_constant(&"line_spacing", &"PlankTextLight", -2)
	theme.set_constant(&"line_spacing", &"PlankNote", -3)
	theme.set_constant(&"line_spacing", &"PlankNoteLight", -3)
	_plate_style(theme)
	# I tasselli della cassetta delle lettere: tanti e stretti, senza margini.
	theme.set_type_variation(&"LetterKey", &"Button")
	_key_style(theme, &"LetterKey", WorkshopCraft.BIRCH_LIGHT, WorkshopCraft.BIRCH_DARK, INK, 4.0)
	theme.set_font_size(&"font_size", &"LetterKey", 29)
	# Un listello di noce: porta una riga di gesso sopra il mondo, dove lo sfondo cambia.
	theme.set_type_variation(&"DarkStrip", &"PanelContainer")
	var slat := StyleBoxFlat.new()
	slat.bg_color = Color(WorkshopCraft.WALNUT_DARK, 0.9)
	slat.set_corner_radius_all(9)
	slat.set_content_margin_all(8.0)
	slat.content_margin_right = 16.0
	theme.set_stylebox(&"panel", &"DarkStrip", slat)
	_plaque_style(theme)
	_field_style(theme, heavy)
	_row_style(theme)
	_scroll_style(theme)
	_speech_style(theme)
	theme.set_font(&"font", &"InputGlyph", heavy)
	theme.set_color(&"cap", &"InputGlyph", Color("f3eee2"))
	theme.set_color(&"edge", &"InputGlyph", Color("4a3123"))
	theme.set_color(&"letter", &"InputGlyph", INK)
	return theme


## La targhetta con un nome, avvitata sul foglio, e il timbro.
static func _plate_style(theme: Theme) -> void:
	theme.set_type_variation(&"NamePlate", &"PanelContainer")
	var plate := StyleBoxFlat.new()
	plate.bg_color = WorkshopCraft.BIRCH_LIGHT
	plate.border_color = WorkshopCraft.BIRCH_DARK
	plate.border_width_bottom = 7
	plate.set_corner_radius_all(6)
	plate.shadow_color = Color(0.08, 0.04, 0.02, 0.35)
	plate.shadow_size = 8
	plate.shadow_offset = Vector2(2.0, 5.0)
	plate.content_margin_left = 40.0
	plate.content_margin_right = 40.0
	plate.content_margin_top = 6.0
	plate.content_margin_bottom = 12.0
	theme.set_stylebox(&"panel", &"NamePlate", plate)
	theme.set_type_variation(&"Stamp", &"PanelContainer")
	var stamp := StyleBoxFlat.new()
	stamp.draw_center = false
	stamp.border_color = Color(STAMP, 0.85)
	stamp.set_border_width_all(3)
	stamp.set_corner_radius_all(5)
	stamp.content_margin_left = 12.0
	stamp.content_margin_right = 12.0
	stamp.content_margin_top = 1.0
	stamp.content_margin_bottom = 3.0
	theme.set_stylebox(&"panel", &"Stamp", stamp)
	# «Venduto» sta sul panno verde: un timbro pieno, che si legge anche lì.
	theme.set_type_variation(&"SoldStamp", &"PanelContainer")
	var sold := stamp.duplicate() as StyleBoxFlat
	sold.draw_center = true
	sold.bg_color = Color(STAMP, 0.94)
	sold.border_color = Color("e9a491")
	theme.set_stylebox(&"panel", &"SoldStamp", sold)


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


## Dove si scrive: un cartellino di carta chiara, con la riga d'inchiostro sotto.
static func _field_style(theme: Theme, font: Font) -> void:
	theme.set_font(&"font", &"LineEdit", font)
	theme.set_font_size(&"font_size", &"LineEdit", 30)
	theme.set_color(&"font_color", &"LineEdit", INK)
	theme.set_color(&"font_placeholder_color", &"LineEdit", Color(SOFT_INK, 0.75))
	theme.set_color(&"caret_color", &"LineEdit", WorkshopCraft.RED)
	theme.set_color(&"selection_color", &"LineEdit", Color(WorkshopCraft.MUSTARD, 0.6))
	theme.set_color(&"font_selected_color", &"LineEdit", INK)
	theme.set_constant(&"caret_width", &"LineEdit", 3)
	var paper := StyleBoxFlat.new()
	paper.bg_color = WorkshopCraft.CHALK
	paper.border_color = INK
	paper.border_width_bottom = 3
	paper.set_corner_radius_all(4)
	paper.content_margin_left = 16.0
	paper.content_margin_right = 16.0
	paper.content_margin_top = 6.0
	paper.content_margin_bottom = 6.0
	theme.set_stylebox(&"normal", &"LineEdit", paper)
	var pencil := StyleBoxFlat.new()
	pencil.draw_center = false
	pencil.border_color = WorkshopWell.PENCIL
	pencil.set_border_width_all(4)
	pencil.set_corner_radius_all(10)
	pencil.set_expand_margin_all(5.0)
	theme.set_stylebox(&"focus", &"LineEdit", pencil)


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
