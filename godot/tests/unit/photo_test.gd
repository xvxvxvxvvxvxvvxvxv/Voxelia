extends TestCase
## La modalità foto deve accorgersi di un'immagine vuota: una foto tutta di un colore non è una foto.


func test_un_immagine_di_un_solo_colore_e_vuota() -> void:
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.3, 0.3, 0.3))
	assert_true(PhotoMode.is_blank(image))


func test_un_immagine_con_qualcosa_dentro_non_e_vuota() -> void:
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.3, 0.3, 0.3))
	image.fill_rect(Rect2i(20, 20, 24, 24), Color.WHITE)
	assert_false(PhotoMode.is_blank(image))


func test_il_nome_del_file_segue_la_foto_e_la_cartella() -> void:
	assert_eq(PhotoMode.output_path("C:/foto", "piazza"), "C:/foto/piazza.png")
