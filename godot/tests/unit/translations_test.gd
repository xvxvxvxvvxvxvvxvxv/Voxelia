extends TestCase
## I testi dell'originale si leggono nelle due lingue: la chiave è la frase italiana, l'inglese sta in i18n/game.en.po.

const PLACEHOLDER: String = "\\{\\d+\\}"

var _language_before: String = ""


func before_each() -> void:
	_language_before = TranslationServer.get_locale()


func after_each() -> void:
	TranslationServer.set_locale(_language_before)


func test_i_testi_del_gioco_in_inglese() -> void:
	TranslationServer.set_locale("en")
	assert_eq(tr("Leggendario"), "Legendary")
	assert_eq(tr("Tana dei Goblin"), "Goblin Den")
	assert_eq(tr("Benvenuto al Motel della Rosa dei Venti! Stanze pulite e bauli robusti."),
			"Welcome to the Compass Rose Motel! Clean rooms and sturdy chests.")


func test_in_italiano_resta_la_frase_originale() -> void:
	TranslationServer.set_locale("it")
	assert_eq(tr("Leggendario"), "Leggendario")
	assert_eq(tr("Tana dei Goblin"), "Tana dei Goblin")


func test_le_parti_che_cambiano_ci_sono_in_tutte_e_due_le_lingue() -> void:
	var english: Translation = load("res://i18n/game.en.po")
	var pattern := RegEx.create_from_string(PLACEHOLDER)
	var problems: Array = []
	for key: String in english.get_message_list():
		var wanted: Array = pattern.search_all(key).map(func(found: RegExMatch) -> String: return found.get_string())
		var got: Array = pattern.search_all(english.get_message(key)).map(func(found: RegExMatch) -> String: return found.get_string())
		for part: String in wanted:
			if part not in got:
				problems.append("%s → %s" % [key, english.get_message(key)])
	assert_true(english.get_message_count() > 14500, "testi: %d" % english.get_message_count())
	assert_empty(problems, "parti perse nella traduzione")
