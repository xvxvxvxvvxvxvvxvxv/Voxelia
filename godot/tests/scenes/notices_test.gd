extends TestCase
## Quello che il gioco dice a schermo: cartellini, insegne, tasto da premere, timbro.

var notices: Notices


func before_each() -> void:
	var root := Control.new()
	root.theme = WorkshopTheme.make()
	root.size = ArtInterface.DESIGN
	add_child(root)
	notices = Notices.new()
	root.add_child(notices)
	await wait_frames(2)


func after_each() -> void:
	InputDevice.current = InputDevice.Kind.KEYBOARD


func _pass(seconds: float) -> void:
	for i: int in ceili(seconds / 0.05):
		notices._process(0.05)


func test_lo_stesso_testo_si_conta() -> void:
	notices.tell("+5 oro")
	notices.tell("Pozione")
	notices.tell("+5 oro")
	notices.tell("+5 oro")
	assert_eq(notices.shown(), PackedStringArray(["+5 oro ×3", "Pozione"]))


func test_un_conto_che_avanza_aggiorna_il_suo_cartellino() -> void:
	notices.tell("Goblin: 2/6")
	notices.tell("Goblin: 3/6")
	assert_eq(notices.shown(), PackedStringArray(["Goblin: 3/6"]))
	notices.tell("Goblin: 3/8")
	assert_eq(notices.shown(), PackedStringArray(["Goblin: 3/6", "Goblin: 3/8"]), "un altro totale è un'altra cosa")
	notices.tell("+5 oro")
	notices.tell("+8 oro")
	assert_eq(notices.shown().size(), 4, "due premi diversi restano due")


func test_i_cartellini_se_ne_vanno_e_non_sono_mai_troppi() -> void:
	for i: int in 7:
		notices.tell("Numero %s" % ["uno", "due", "tre", "quattro", "cinque", "sei", "sette"][i])
	assert_eq(notices.shown().size(), Notices.MOST_CARDS)
	assert_eq(notices.shown()[-1], "Numero sette", "resta l'ultimo")
	_pass(5.0)
	assert_empty(Array(notices.shown()))


func test_le_insegne_una_alla_volta_e_aspettano_se_c_e_una_finestra() -> void:
	notices.is_held = true
	notices.announce("Livello 3", "")
	notices.announce("Foresta di Elmwood", "Livello 1")
	_pass(1.0)
	assert_eq(notices.announced(), "", "con una finestra aperta non esce niente")
	notices.is_held = false
	_pass(0.5)
	assert_eq(notices.announced(), "Livello 3")
	_pass(4.5)
	assert_eq(notices.announced(), "Foresta di Elmwood", "poi la seconda")
	_pass(6.0)
	assert_eq(notices.announced(), "")


func test_il_tasto_da_premere_segue_il_dispositivo() -> void:
	notices.prompt("Apri il forziere", &"interact")
	await wait_frames(2)
	assert_eq(notices.prompted(), "Apri il forziere")
	var glyph: InputGlyph = notices.find_children("*", "InputGlyph", true, false)[0]
	assert_eq(InputGlyph.label_of(glyph.action, InputDevice.current), "R")
	var hand := RealHand.new()
	add_child(InputDevice.new())
	add_child(hand)
	await hand.pad(JOY_BUTTON_DPAD_UP)
	assert_eq(InputGlyph.label_of(glyph.action, InputDevice.current), "X")
	notices.is_held = true
	assert_eq(notices.prompted(), "", "non si vede sopra una finestra")
	notices.is_held = false
	assert_eq(notices.prompted(), "Apri il forziere")
	notices.prompt("")
	assert_eq(notices.prompted(), "")


func test_il_timbro_del_salvataggio_dura_poco() -> void:
	assert_false(notices.is_stamping())
	notices.save_mark()
	_pass(0.3)
	assert_true(notices.is_stamping())
	_pass(2.0)
	assert_false(notices.is_stamping())


## Tutto resta dentro lo schermo anche con testi lunghi e scritte al massimo.
func test_i_testi_lunghi_stanno_nello_schermo() -> void:
	(notices.get_parent() as Control).theme = ThemeScaler.scaled(WorkshopTheme.make(), PlayerSettings.MAX_TEXT_SCALE)
	var long: String = "Missione aggiornata: Il gatto scomparso, torna da Tommaso il pescatore che ti aspetta alla fontana della piazza"
	for i: int in 4:
		notices.tell(long + str(["a", "b", "c", "d"][i]))
	notices.prompt("Parla con il Ciambellano Orsino, che vuole parlarti nella sala del trono")
	notices.announce("I segreti del castello di Aldoria", "Hai scoperto tutto ciò che il castello nascondeva · +400 oro")
	await wait_frames(60)
	var screen := Rect2(Vector2.ZERO, ArtInterface.DESIGN)
	var outside: Array = []
	for node: Node in notices.find_children("*", "Label", true, false):
		var label := node as Label
		if label.is_visible_in_tree() and label.text != "" and not screen.encloses(label.get_global_rect()):
			outside.append("%s %s" % [label.text.left(20), label.get_global_rect()])
	assert_empty(outside)
