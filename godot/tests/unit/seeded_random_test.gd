extends TestCase
## Il caso ripetibile è quello dell'originale: stesse formule, stessi numeri. I valori attesi escono dal gioco in JavaScript.


func test_il_seme_di_un_testo() -> void:
	assert_eq(SeededRandom.hash_text(""), 2166136261)
	assert_eq(SeededRandom.hash_text("solotana@1#0"), 2281396612)
	assert_eq(SeededRandom.hash_text("perché ⓐ"), 2317576762)


func test_la_serie_di_un_seme() -> void:
	var random := SeededRandom.from_text("solotana@1#0")
	for expected: float in [0.5376880010589957, 0.36397779593244195, 0.06592694018036127, 0.936327796895057]:
		assert_almost_eq(random.next(), expected, 1e-15)
	random = SeededRandom.new(4294967295)
	assert_almost_eq(random.next(), 0.8964226141106337, 1e-15)
	assert_almost_eq(random.next(), 0.189478256739676, 1e-15)


func test_gli_estremi_sono_compresi() -> void:
	var random := SeededRandom.new(7)
	var seen: Dictionary[int, bool] = {}
	for i: int in 200:
		seen[random.between(3, 6)] = true
	var values: Array = seen.keys()
	values.sort()
	assert_eq(values, [3, 4, 5, 6])


func test_la_grana_di_una_casella() -> void:
	assert_almost_eq(SeededRandom.grain(0, 0), 0.0, 1e-9)
	assert_almost_eq(SeededRandom.grain(3, 7), 0.387775416700606, 1e-7)
	assert_almost_eq(SeededRandom.grain(55, 41), 0.47862646000521636, 1e-7)
