extends TestCase
## Quale suono per quale fatto, e quando. Gli scontri sono veri: li gioca [Arena].

var _catalog: AudioCatalog
var _arena: Arena


func before_each() -> void:
	_catalog = AudioCatalog.read()
	_arena = Arena.new()


func test_ogni_nemico_dell_elenco_esiste() -> void:
	var kinds: Dictionary = GameTables.table("nemici", "E")
	var unknown: Array = []
	for kind: String in BattleSounds.HARD + BattleSounds.DRY + BattleSounds.ARCHERS + BattleSounds.GUNNERS:
		if not kinds.has(kind):
			unknown.append(kind)
	assert_empty(unknown)


func test_tutti_i_suoni_del_catalogo_servono_a_qualcosa() -> void:
	var source: String = FileAccess.get_file_as_string("res://scripts/core/battle_sounds.gd")
	var idle: Array = []
	for sound: StringName in _catalog.sounds:
		# I passi li chiama il corpo che cammina, non la battaglia.
		if not String(sound).begins_with("passo_") and not source.contains("&\"%s\"" % sound):
			idle.append(sound)
	assert_empty(idle)


func test_il_materiale_del_nemico_cambia_il_colpo() -> void:
	assert_eq(_names(&"hit", "goblin"), [&"colpo_carne"] as Array[StringName])
	assert_eq(_names(&"hit", "sentinella88"), [&"colpo_metallo"] as Array[StringName])
	assert_eq(_names(&"hit", "radice88"), [&"colpo_legno"] as Array[StringName])


func test_critici_e_scottature() -> void:
	var event := BattleEvent.new(&"hit", Foe.of_kind("goblin"))
	event.is_critical = true
	assert_eq(_of(event), [&"colpo_carne", &"critico"] as Array[StringName])
	event.what = "fuoco"
	assert_eq(_of(event), [] as Array[StringName], "il fuoco addosso non è un colpo d'arma")


func test_chi_tira_da_lontano() -> void:
	assert_eq(_names(&"shot", "arciere"), [&"arco"] as Array[StringName])
	assert_eq(_names(&"shot", "mago"), [&"magia"] as Array[StringName])
	assert_eq(_names(&"shot", "soldato"), [] as Array[StringName], "lo sparo manca: meglio il silenzio")


## Un colpo vero della catena: il soffio della lama arriva al massimo insieme al danno, mai dopo più di un battito di ciglio.
func test_il_fendente_cade_quando_cade_il_danno() -> void:
	_arena.dummy(1.0)
	_arena.hero.press_attack()
	_arena.hero.release_attack()
	assert_true(_arena.until(&"hit", 60) >= 0, "il colpo arriva")
	var swing: BattleEvent = _arena.of(&"swing")[0]
	var cue: BattleSounds.Cue = BattleSounds.cues(swing, _catalog)[0]
	assert_eq(cue.sound, &"fendente")
	var contact: float = swing.seconds * swing.scale
	assert_almost_eq(cue.delay + _catalog.sounds[&"fendente"].impact, contact, 0.03)


func test_ascolta_la_battaglia_finche_non_si_ferma() -> void:
	var world := Node3D.new()
	add_child(world)
	var ears := BattleSounds.new(_arena.battle, world, Audio)
	_arena.battle.say(&"roll", Vector2(3.0, 2.0))
	_arena.battle.flush()
	assert_eq(world.get_child_count(), 1)
	assert_eq((world.get_child(0) as Node3D).global_position, Vector3(4.8, 1.0, 3.2), "caselle da 1,6 metri")
	ears.stop()
	_arena.battle.say(&"roll", Vector2.ZERO)
	_arena.battle.flush()
	assert_eq(world.get_child_count(), 1)


func _names(kind: StringName, foe: String) -> Array[StringName]:
	return _of(BattleEvent.new(kind, Foe.of_kind(foe)))


func _of(event: BattleEvent) -> Array[StringName]:
	var names: Array[StringName] = []
	for cue: BattleSounds.Cue in BattleSounds.cues(event, _catalog):
		names.append(cue.sound)
	return names
