extends StoryCase
## Ogni testo di questo pezzo esiste nelle due lingue: quelli scritti nel codice come chiavi, e quelli delle tabelle che mostra.

const FOLDER: String = "res://scripts/story"
## Parti che contengono solo segni e numeri, o altre frasi già tradotte.
const NO_WORDS: Array[String] = ["", "...", ", ", "{0}/{1}", "{0}: {1}/{2}", "{0} · {1}", "{0} · {1}/{2}", "{0} ({1}/{2})", "{0}\n\n{1}"]


static func _in(language: String, key: String) -> String:
	TranslationServer.set_locale(language)
	var text: String = Phrase.new(key).text()
	TranslationServer.set_locale("it")
	return text


## Vero se in inglese è rimasta la frase italiana. I nomi propri possono restare uguali.
static func _is_missing(key: String) -> bool:
	return _in("en", key) == key and key.split(" ").size() > 2


func test_i_testi_scritti_nel_codice() -> void:
	var found := RegEx.create_from_string("Phrase\\.new\\((\"(?:[^\"\\\\]|\\\\.)*\")(?: if [^\"]* else (\"(?:[^\"\\\\]|\\\\.)*\"))?")
	var problems: Array = []
	var seen: int = 0
	for file: String in DirAccess.get_files_at(FOLDER):
		if file.get_extension() != "gd":
			continue
		for hit: RegExMatch in found.search_all(FileAccess.get_file_as_string(FOLDER.path_join(file))):
			for i: int in [1, 2]:
				if hit.get_string(i).is_empty():
					continue
				var key: String = str_to_var(hit.get_string(i))
				seen += 1
				if key not in NO_WORDS and _in("en", key) == key:
					problems.append("%s: «%s»" % [file, key])
	assert_true(seen > 60, "%d testi" % seen)
	assert_empty(problems)


## L'Atto I, le pagine, i segreti, i dilemmi, le vie, le frasi del Re e di Manuel, le missioni, il giro della città.
func test_i_testi_delle_tabelle() -> void:
	var keys: Array = Conversation.KING_LINES + Grump.OUTBURSTS + Grump.THANKS + Grump.FAREWELLS + [Grump.TIP, Grump.NO_MONEY,
			Conversation.SAGE_BEFORE, Conversation.SAGE_HINT, Conversation.SAGE_AFTER, Conversation.CAT_LINE, HeroFile.OLD_STORY]
	for chapter: Dictionary in GameTables.list("atto1", "A1C"):
		keys.append(chapter["ti"])
		for step: Dictionary in chapter["passi"]:
			for field: String in ["ti", "ob", "tx", "it"]:
				if step.has(field):
					keys.append(step[field])
			# Gli altri capitoli dicono «Recupera il frammento: {0}», uno solo per tutti.
			if step.has("rq") and chapter == GameTables.list("atto1", "A1C")[-1]:
				keys.append(step["rq"])
	keys.append_array(GameTables.table("atto1", "A1LOCK").values())
	for one: Dictionary in GameTables.list("atto1", "A1CU"):
		keys.append(one["tx"])
	for page: Array in GameTables.table("storia", "LORE").values():
		keys.append_array([page[0], page[1]])
	for secret: Array in GameTables.table("segreti", "SECD").values():
		keys.append_array([secret[4], secret[5]])
	for one: Dictionary in GameTables.list("storia", "DIL48"):
		keys.append_array([one["q"], one["a"][0], one["b"][0]])
	for way: Dictionary in GameTables.table("storia", "STP").values():
		keys.append_array([way["n"], way["d"]])
	keys.append_array(GameTables.table("storia", "SHT").values())
	keys.append(GameTables.table("storia", "STORY")["intro"])
	for id: String in GameTables.table("missioni", "QT"):
		var quest: Dictionary = QuestLog.info(id)
		keys.append_array([quest["ti"], quest["tx"]])
		if quest.has("it") and quest["t"] == "col":
			keys.append(quest["it"])
	for stop: Dictionary in GameTables.list("varie", "TOURS"):
		keys.append_array([stop["ti"], stop["tx"]])
	assert_empty(keys.filter(_is_missing).map(func(key: String) -> String: return "«%s»" % key.left(90)))
