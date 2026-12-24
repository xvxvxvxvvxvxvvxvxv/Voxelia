extends StoryCase
## Il JSON scritto come lo scrive JavaScript, e il codice di controllo dei file dell'originale (S33).

## Numeri scritti da JSON.stringify in Node: il testo a destra è quello giusto.
const NUMBERS: Dictionary[float, String] = {
	0.0: "0", 3.0: "3", -7.0: "-7", 2292.35: "2292.35", 0.1: "0.1", 0.30000000000000004: "0.30000000000000004", 1e12: "1000000000000",
	1e20: "100000000000000000000", 1e21: "1e+21", 1.5e-7: "1.5e-7", 0.000001: "0.000001",
	123456.789012: "123456.789012", 3.141592653589793: "3.141592653589793", 1234.56789012345: "1234.56789012345", 1e-10: "1e-10",
	573.3333333333334: "573.3333333333334", 1.7976931348623157e308: "1.7976931348623157e+308", 6.02e23: "6.02e+23",
}


func test_s33_il_codice_di_controllo() -> void:
	for row: Dictionary in rows("S33"):
		assert_eq(JsonText.checksum(row["ingresso"]["testo"]), row["uscita"]["controllo"], row["ingresso"]["testo"])


func test_i_numeri_come_in_javascript() -> void:
	for number: float in NUMBERS:
		assert_eq(JsonText.write(number), NUMBERS[number])
	assert_eq(JsonText.write(float((1 << 53) - 1)), "9007199254740991")
	assert_eq(JsonText.write(-1.5e20), "-150000000000000000000")
	assert_eq(JsonText.write(INF), "null")


func test_parole_e_ordine_delle_chiavi() -> void:
	assert_eq(JsonText.write("È \"già\" / \\ \n\t\u0001 \U01F409"), "\"È \\\"già\\\" / \\\\ \\n\\t\\u0001 \U01F409\"")
	assert_eq(JsonText.write({"b": 1, "10": true, "2": null, "a": [1.0, 2.5, []]}), "{\"2\":null,\"10\":true,\"b\":1,\"a\":[1,2.5,[]]}")
	assert_eq(JsonText.write({}), "{}")


## Il file vero, letto e riscritto: lo stesso testo, lettera per lettera.
func test_il_file_dell_originale_si_riscrive_identico() -> void:
	var text: String = original_text().strip_edges()
	assert_eq(JsonText.write(JSON.parse_string(text)), text)
	var raw: String = JsonText.member(text, "dati")
	assert_eq(JsonText.checksum(raw), JSON.parse_string(text)["controllo"])
	assert_eq(JsonText.write(JSON.parse_string(raw)), raw)


func test_il_pezzo_di_testo_esatto() -> void:
	assert_eq(JsonText.member("{\"a\" : { \"dati\":1, \"x\":\"}\\\"\" } , \"dati\" : [1, {\"dati\":2}] }", "dati"), "[1, {\"dati\":2}]")
	assert_eq(JsonText.member("{\"dati\":1,\"dati\":2}", "dati"), "2", "vale l'ultimo")
	assert_eq(JsonText.member("{\"altro\":\"dati\"}", "dati"), "")
	assert_eq(JsonText.member("", "dati"), "")
	assert_eq(JsonText.member("{\"dati\":\"mai chiusa", "dati"), "")


## JavaScript rifà il codice di controllo sul testo che scriverebbe lui: con quindici cifre al massimo il testo torna identico.
## Prima questi orologi (misurati in Node) uscivano con l'ultima cifra diversa, e l'originale rifiutava l'eroe.
func test_i_decimali_lunghi_non_cambiano_in_javascript() -> void:
	var wanted: Dictionary[float, String] = {
		513.0171333333305: "513.017133333331", 512.6128395851701: "512.61283958517", 494.4581867515694: "494.458186751569", 0.1 + 0.2: "0.3",
		0.00008016129136085: "0.00008016129136085", -2.5: "-2.5", 999999.9999999999: "1000000", 1.0 / 3.0: "0.333333333333333", 0.000001: "0.000001", 0.0000005: "5e-7", 1.5e21: "1.5e+21",
	}
	for number: float in wanted:
		assert_eq(JsonText.write(number, JsonText.SAFE), wanted[number])
