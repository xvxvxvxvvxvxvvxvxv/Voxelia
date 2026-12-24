extends TestCase
## Le finestre del gioco: si impilano, si chiudono una alla volta e ridanno il focus a chi l'aveva.


class Sheet extends GameWindow:
	var button := Button.new()
	var goodbyes: int = 0

	func _ready() -> void:
		add_child(button)
		button.grab_focus()

	func _on_leave() -> void:
		goodbyes += 1


var stack: WindowStack
var hand: RealHand


func before_each() -> void:
	stack = WindowStack.new()
	add_child(stack)
	hand = RealHand.new()
	add_child(hand)


func _open() -> Sheet:
	var sheet := Sheet.new()
	stack.open(sheet)
	return sheet


func test_si_apre_e_si_chiude() -> void:
	var told: Array[bool] = []
	stack.changed.connect(func(is_open: bool) -> void: told.append(is_open))
	assert_false(stack.is_open())
	var sheet: Sheet = _open()
	assert_true(stack.is_open())
	assert_eq(stack.top(), sheet)
	sheet.leave()
	sheet.leave()
	assert_eq(sheet.goodbyes, 1, "si saluta una volta sola")
	assert_false(stack.is_open())
	assert_eq(told, [true, false] as Array[bool])


func test_esc_chiude_solo_quella_davanti_e_il_focus_torna_dietro() -> void:
	var first: Sheet = _open()
	var second: Sheet = _open()
	assert_false(first.visible, "quella dietro non si vede")
	await hand.key(KEY_ESCAPE)
	assert_eq(stack.top(), first)
	assert_false(is_instance_valid(second), "quella chiusa non resta in giro")
	assert_eq(first.goodbyes, 0)
	assert_true(first.visible)
	assert_true(first.button.has_focus())
	await hand.key(KEY_ESCAPE)
	assert_false(stack.is_open())


## Il bottone che ha aperto la finestra può sparire mentre lei è aperta.
func test_regge_se_chi_l_ha_aperta_non_c_e_piu() -> void:
	var opener := Button.new()
	add_child(opener)
	opener.grab_focus()
	var sheet: Sheet = _open()
	opener.free()
	sheet.leave()
	assert_false(stack.is_open())


func test_chiudere_tutto_saluta_ognuna() -> void:
	var first: Sheet = _open()
	var second: Sheet = _open()
	stack.close_all()
	assert_eq([first.goodbyes, second.goodbyes], [1, 1])
	assert_false(stack.is_open())
