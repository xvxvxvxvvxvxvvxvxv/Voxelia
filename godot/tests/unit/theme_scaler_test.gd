extends TestCase
## «Dimensione del testo» ingrandisce solo le scritte, in tutte le finestre, senza toccare il tema di partenza.


func _theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 20
	theme.set_font_size("font_size", "Title", 40)
	theme.set_constant("separation", "HBoxContainer", 12)
	return theme


func test_ingrandisce_ogni_corpo_del_testo() -> void:
	var scaled: Theme = ThemeScaler.scaled(_theme(), 1.5)
	assert_eq(scaled.default_font_size, 30)
	assert_eq(scaled.get_font_size("font_size", "Title"), 60)


func test_non_tocca_gli_spazi_ne_il_tema_di_partenza() -> void:
	var source: Theme = _theme()
	var scaled: Theme = ThemeScaler.scaled(source, 1.5)
	assert_eq(scaled.get_constant("separation", "HBoxContainer"), 12)
	assert_eq(source.default_font_size, 20)
	assert_eq(source.get_font_size("font_size", "Title"), 40)


func test_le_impostazioni_cambiano_il_testo_del_gioco() -> void:
	var before: int = get_window().theme.default_font_size
	Settings.current.text_scale = 1.5
	assert_eq(get_window().theme.default_font_size, roundi(before * 1.5))
	Settings.current.text_scale = 1.0
	assert_eq(get_window().theme.default_font_size, before)
