extends TestCase
## Il corridore delle prove dev'essere affidabile: se non si accorge di un errore, tutto il resto non vale.


func test_un_asserzione_falsa_lascia_un_errore() -> void:
	var inner := TestCase.new()
	inner.assert_eq(1, 2)
	inner.assert_true(false)
	inner.assert_almost_eq(1.0, 1.2, 0.1)
	inner.assert_empty(["uno"])
	assert_eq(inner.failures.size(), 4)
	assert_eq(inner.checks, 4)
	inner.free()


func test_un_asserzione_vera_non_lascia_errori() -> void:
	var inner := TestCase.new()
	inner.assert_eq("a", "a")
	inner.assert_true(true)
	inner.assert_false(false)
	inner.assert_almost_eq(1.0, 1.05, 0.1)
	inner.assert_empty([])
	assert_eq(inner.failures.size(), 0)
	inner.free()


func test_intero_e_decimale_non_sono_uguali() -> void:
	var inner := TestCase.new()
	inner.assert_eq(1, 1.0)
	assert_eq(inner.failures.size(), 1)
	inner.free()


func test_nan_non_e_quasi_uguale_a_niente() -> void:
	var inner := TestCase.new()
	inner.assert_almost_eq(NAN, 1.0, 1000.0)
	assert_eq(inner.failures.size(), 1)
	inner.free()


func test_un_errore_del_motore_dichiarato_non_fa_fallire() -> void:
	expect_error("errore di prova")
	push_error("errore di prova")
	assert_true(true)


func test_un_errore_del_motore_non_dichiarato_viene_segnalato() -> void:
	assert_eq(TestRunner.unexpected(["errore del motore: x — y"], []).size(), 1)


func test_un_errore_dichiarato_che_non_arriva_viene_segnalato() -> void:
	assert_eq(TestRunner.unexpected([], ["manca"]).size(), 1)


func test_trova_i_file_di_prova() -> void:
	assert_true("res://tests/unit/test_runner_test.gd" in TestRunner.find_tests("res://tests"))


func test_le_parti_fanno_tutto_una_volta_sola() -> void:
	var files: PackedStringArray = ["a", "b", "c", "d", "e", "f", "g"]
	var done: PackedStringArray = []
	for i: int in 3:
		done.append_array(TestRunner.part_of(files, "%d/3" % (i + 1)))
	done.sort()
	assert_eq(done, files)
	assert_eq(TestRunner.part_of(files, ""), files)


func test_il_filtro_accetta_piu_parole() -> void:
	assert_true(TestRunner.is_wanted("res://tests/unit/fonts_test.gd · licenza", ""))
	assert_true(TestRunner.is_wanted("res://tests/unit/fonts_test.gd · licenza", "zaino,Fonts"))
	assert_false(TestRunner.is_wanted("res://tests/unit/fonts_test.gd · licenza", "zaino,mappa"))
