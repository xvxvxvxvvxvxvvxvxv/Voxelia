extends TestCase
## Le sei gemme del menu: ordine, giro e porte chiuse.


func test_sono_le_sei_dell_originale() -> void:
	var crown := CrownChoice.new()
	assert_eq(crown.gems.size(), 6)
	assert_eq(crown.chosen().key, "story", "si comincia dalla Storia")
	assert_eq(crown.gems[1].title, "Tomorrow")


func test_si_gira_nei_due_versi() -> void:
	var crown := CrownChoice.new()
	crown.turn(-1)
	assert_eq(crown.chosen().key, "film")
	crown.turn(2)
	assert_eq(crown.chosen().key, "ow")
	for i: int in 6:
		crown.turn(1)
	assert_eq(crown.chosen().key, "ow", "sei passi sono un giro")


## Sempre dalla parte corta: dall'ultima alla prima è un passo, non cinque indietro.
func test_la_corona_gira_dalla_parte_corta() -> void:
	var crown := CrownChoice.new()
	crown.turn(-1)
	assert_almost_eq(crown.angle, -TAU / 6.0, 0.001)
	crown.choose(3)
	assert_almost_eq(absf(crown.angle + TAU / 6.0), TAU / 3.0, 0.001)


func test_tomorrow_si_apre_a_chi_ha_finito_la_storia() -> void:
	var crown := CrownChoice.new()
	crown.choose(1)
	assert_eq(crown.state(), CrownChoice.State.LOCKED)
	assert_true(crown.note().begins_with("Tomorrow si apre"), "senza il lucchetto disegnato: " + crown.note())
	crown.story_stage = 4
	assert_eq(crown.state(), CrownChoice.State.COMING, "aperta, ma il remake non ci è ancora arrivato")


func test_quello_che_non_c_e_ancora_lo_dice() -> void:
	var crown := CrownChoice.new()
	assert_eq(crown.state(), CrownChoice.State.OPEN)
	for key: String in ["parco", "mondi"]:
		crown.choose(crown.gems.find_custom(func(gem: CrownChoice.Gem) -> bool: return gem.key == key))
		assert_eq(crown.state(), CrownChoice.State.COMING, key)
		assert_eq(crown.note(), "menu.coming")
	crown.choose(2)
	assert_eq(crown.state(), CrownChoice.State.LOCKED, "lo zaffiro è spezzato")
