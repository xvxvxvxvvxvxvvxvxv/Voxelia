extends TestCase
## I giudizi dell'autore: si salvano subito, si rileggono, si copiano come testo.

const FOLDER: String = "user://prove"

var _path: String


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	_path = FOLDER.path_join("giudizi_%d.json" % Time.get_ticks_usec())


func after_each() -> void:
	for path: String in [_path, _path.get_basename() + ".txt"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func test_un_giudizio_resta_dopo_aver_chiuso() -> void:
	var first := AudioJudgements.new(_path)
	assert_eq(first.of(&"menu"), AudioJudgements.Verdict.NONE)
	assert_eq(first.give(&"menu", AudioJudgements.Verdict.BETTER), OK)
	first.give(&"parata", AudioJudgements.Verdict.REDO)
	var second := AudioJudgements.new(_path)
	assert_eq(second.of(&"menu"), AudioJudgements.Verdict.BETTER)
	assert_eq(second.of(&"parata"), AudioJudgements.Verdict.REDO)
	assert_eq(second.count(), 2)


func test_lo_stesso_giudizio_due_volte_si_toglie() -> void:
	var judgements := AudioJudgements.new(_path)
	judgements.give(&"menu", AudioJudgements.Verdict.WORSE)
	judgements.give(&"menu", AudioJudgements.Verdict.WORSE)
	assert_eq(judgements.count(), 0)
	assert_eq(AudioJudgements.new(_path).count(), 0)


func test_il_testo_da_copiare() -> void:
	var judgements := AudioJudgements.new(_path)
	judgements.give(&"parata", AudioJudgements.Verdict.REDO)
	judgements.give(&"menu", AudioJudgements.Verdict.REDO)
	judgements.give(&"arco", AudioJudgements.Verdict.BETTER)
	var text: String = "Giudizi sull'audio di Voxelia\nmeglio: arco\npeggio: nessuno\nda rifare: menu, parata\n"
	assert_eq(judgements.as_text(), text)
	assert_eq(FileAccess.get_file_as_string(judgements.text_path()), text)


func test_un_file_rovinato_non_blocca() -> void:
	for content: String in ["non è json", "[1, 2]", "{\"menu\": 3, \"arco\": \"boh\"}"]:
		var file := FileAccess.open(_path, FileAccess.WRITE)
		file.store_string(content)
		file.close()
		assert_eq(AudioJudgements.new(_path).count(), 0, content)
