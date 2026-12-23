extends TestCase
## Gli argomenti dopo «--» sulla riga di comando.


func test_legge_opzioni_con_valore() -> void:
	var line := CommandLine.new(["--foto=piazza", "--lingua=it"])
	assert_eq(line.text("foto"), "piazza")
	assert_eq(line.text("lingua"), "it")


func test_il_valore_puo_contenere_un_uguale() -> void:
	assert_eq(CommandLine.new(["--uscita=C:/a=b.png"]).text("uscita"), "C:/a=b.png")


func test_un_opzione_assente_da_il_valore_di_riserva() -> void:
	var line := CommandLine.new([])
	assert_false(line.has("foto"))
	assert_eq(line.text("foto", "niente"), "niente")
	assert_eq(line.integer("attesa", 7), 7)


func test_un_opzione_senza_valore_conta_come_accesa() -> void:
	var line := CommandLine.new(["--veloce"])
	assert_true(line.has("veloce"))
	assert_eq(line.text("veloce", "x"), "")


func test_legge_interi_e_dimensioni() -> void:
	var line := CommandLine.new(["--attesa=30", "--dimensioni=1280x720"])
	assert_eq(line.integer("attesa", 1), 30)
	assert_eq(line.size("dimensioni", Vector2i(1, 1)), Vector2i(1280, 720))


func test_un_valore_sbagliato_da_un_avviso_e_la_riserva() -> void:
	expect_error("attesa")
	expect_error("dimensioni")
	var line := CommandLine.new(["--attesa=boh", "--dimensioni=grande"])
	assert_eq(line.integer("attesa", 5), 5)
	assert_eq(line.size("dimensioni", Vector2i(4, 3)), Vector2i(4, 3))
