extends TestCase
## Il riassunto dei tempi: media, fotogrammi al secondo e il fotogramma lento che si sente in mano.


func test_il_riassunto_conta_anche_i_fotogrammi_lenti() -> void:
	var times: PackedFloat64Array = []
	times.resize(100)
	times.fill(10.0)
	times[42] = 50.0
	var summary: Dictionary[String, float] = FrameMeter.summary(times)
	assert_almost_eq(summary["media"], 10.4, 0.001)
	assert_almost_eq(summary["fps"], 1000.0 / 10.4, 0.001)
	assert_almost_eq(summary["lento"], 50.0, 0.001, "l'uno per cento peggiore")


func test_senza_fotogrammi_non_si_divide_per_zero() -> void:
	assert_eq(FrameMeter.summary([])["fps"], 0.0)
