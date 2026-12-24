extends TestCase
## La scena che si gioca, usata come farebbe una persona: tasti, clic e levette veri.

const SCENE: String = "res://scenes/play/expedition.tscn"

var trip: Expedition
var _held: Array[InputEvent] = []


func before_each() -> void:
	trip = (load(SCENE) as PackedScene).instantiate()
	trip.zone = "tana@1"
	add_child(trip)
	# In mezzo a una stanza larga: vicino a un muro si scivola, e la direzione non sarebbe quella del tasto.
	var largest: DungeonFloor.Room = trip.stage.plan.rooms[0]
	for room: DungeonFloor.Room in trip.stage.plan.rooms:
		if room.area.get_area() > largest.area.get_area():
			largest = room
	trip.battle.hero.at = Vector2(trip.battle.grid.free_near(largest.center)) + Vector2(0.5, 0.5)
	for foe: Foe in trip.battle.foes:
		foe.is_passive = true
	await wait_frames(3)


func after_each() -> void:
	for event: InputEvent in _held:
		event.set(&"pressed", false)
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	InputDevice.current = InputDevice.Kind.KEYBOARD
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Engine.time_scale = 1.0


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	if pressed:
		_held.append(event.duplicate() as InputEvent)
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await wait_frames(1)


func _tap(code: Key) -> void:
	await _key(code, true)
	await _key(code, false)


## Lascia passare del tempo di gioco, non fotogrammi: qui lo schermo non ha un ritmo suo.
func _play(seconds: float) -> void:
	var until: int = trip.battle.frame + roundi(seconds * 60.0)
	for i: int in 6000:
		if trip.battle.frame >= until:
			return
		await wait_frames(1)
	fail("il tempo della partita non va avanti")


func _put_foe_ahead(distance: float) -> Foe:
	for foe: Foe in trip.battle.foes.duplicate():
		trip.battle.foes.erase(foe)
	var foe: Foe = Foe.of_kind("goblin")
	foe.is_passive = true
	foe.life = 5000
	foe.life_max = 5000
	foe.at = trip.battle.hero.at + trip.battle.hero.facing * distance
	trip.battle.add_foe(foe)
	return foe


func test_il_tasto_destro_porta_a_destra_sullo_schermo() -> void:
	var before: Vector2 = trip.stage.camera.unproject_position(trip.hero_view.figure.global_position)
	var from: Vector2 = trip.battle.hero.at
	await _key(KEY_D, true)
	await _play(0.4)
	assert_true(trip.battle.hero.at.distance_to(from) > 1.0, "si è mosso di %.2f" % trip.battle.hero.at.distance_to(from))
	var moved: Vector2 = trip.battle.hero.at - from
	var right := Vector2(cos(deg_to_rad(trip.stage.camera.yaw)), -sin(deg_to_rad(trip.stage.camera.yaw)))
	assert_true(moved.normalized().dot(right) > 0.99, "direzione %s, era in %s" % [moved, before])


func test_l_eroe_ha_addosso_quello_che_indossa() -> void:
	var hero: HeroFigure = trip.stage.hero
	assert_true(hero.has_weapon(), "il pugnale di partenza si vede in mano")
	var hammer := GearItem.new()
	hammer.name = "Martello"
	hammer.type = &"ham"
	var before: float = hero.weapon_line()[0].distance_to(hero.weapon_line()[1])
	trip.sheet.backpack.items.append(hammer)
	trip.sheet.backpack.wear(hammer)
	await wait_frames(2)
	assert_true(hero.weapon_line()[0].distance_to(hero.weapon_line()[1]) > before + 0.1, "il martello è più lungo del pugnale")


## La scia parte dalla lama vera: con un'arma corta è corta.
func test_la_scia_e_lunga_quanto_l_arma() -> void:
	await _tap(KEY_SPACE)
	await _play(0.08)
	var samples: Array[BladeTrail.Sample] = trip.hero_view.trail._samples
	assert_false(samples.is_empty(), "nessuna scia")
	if not samples.is_empty():
		var blade: PackedVector3Array = trip.stage.hero.weapon_line()
		assert_true(samples[-1].low.distance_to(samples[-1].high) < blade[0].distance_to(blade[1]) + 0.01)


## Due colpi cominciati e subito finiti, uno dietro l'altro: due punti, ma nessun tratto da disegnare.
func test_due_scie_appena_cominciate_non_disegnano_niente() -> void:
	var trail := BladeTrail.new()
	add_child(trail)
	for i: int in 2:
		trail.begin(Color.WHITE)
		trail.add(Vector3.ZERO, Vector3.UP, Vector3.LEFT)
		trail.end()
	trail._process(0.01)
	assert_eq(trail.mesh.get_surface_count(), 0)
	trail.queue_free()


func test_il_corpo_segue_le_regole() -> void:
	await _key(KEY_S, true)
	await _play(0.5)
	await _key(KEY_S, false)
	await _play(0.4)
	var at: Vector2 = trip.battle.hero.at * VoxelModel.TILE
	var body: Vector3 = trip.hero_view.figure.global_position
	assert_almost_eq(Vector2(body.x, body.z).distance_to(at), 0.0, 0.02)


func test_spazio_colpisce_chi_sta_davanti() -> void:
	var foe: Foe = _put_foe_ahead(1.0)
	await _tap(KEY_SPACE)
	await _play(0.5)
	assert_true(foe.life < 5000, "vita rimasta %d" % foe.life)


func test_il_clic_colpisce_verso_il_cursore() -> void:
	var hero: HeroFighter = trip.battle.hero
	hero.facing = Vector2.RIGHT
	var foe: Foe = _put_foe_ahead(1.0)
	hero.facing = Vector2.LEFT
	await wait_frames(2)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = trip.stage.camera.unproject_position(VoxelModel.spot(foe.at))
	click.global_position = click.position
	click.pressed = true
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _play(0.1)
	click = click.duplicate()
	click.pressed = false
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _play(0.5)
	assert_true(foe.life < 5000, "vita rimasta %d" % foe.life)


func test_con_lo_zaino_aperto_i_tasti_non_muovono_l_eroe_e_il_tempo_si_ferma() -> void:
	await _tap(KEY_I)
	assert_true(trip.interface.bag_open, "lo zaino è aperto")
	var from: Vector2 = trip.battle.hero.at
	var frame: int = trip.battle.frame
	await _key(KEY_D, true)
	await wait_frames(20)
	assert_eq(trip.battle.hero.at, from)
	assert_eq(trip.battle.frame, frame, "lo scontro aspetta")
	await _key(KEY_D, false)
	await _tap(KEY_I)
	assert_false(trip.interface.bag_open)


func test_b_passa_alla_vista_da_dietro_e_ritorna() -> void:
	assert_eq(trip.director.view, CameraDirector.View.DIORAMA)
	await _tap(KEY_B)
	assert_eq(trip.director.view, CameraDirector.View.BEHIND)
	await _play(1.5)
	var camera: OrbitCamera = trip.stage.camera
	assert_true(camera.distance() < 12.0, "vicina: %.1f m" % camera.distance())
	await _tap(KEY_B)
	await _play(1.5)
	assert_true(camera.distance() > 40.0, "lontana: %.1f m" % camera.distance())


func test_la_levetta_leggera_cammina_piano() -> void:
	var from: Vector2 = trip.battle.hero.at
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_Y
	stick.axis_value = 0.55
	Input.parse_input_event(stick)
	Input.flush_buffered_events()
	await _play(0.5)
	var slow: float = trip.battle.hero.at.distance_to(from)
	stick = stick.duplicate()
	stick.axis_value = 0.0
	Input.parse_input_event(stick)
	Input.flush_buffered_events()
	assert_true(slow > 0.2 and slow < 3.9 * 0.5 * 0.85, "strada %.2f" % slow)


func test_chi_muore_sparisce_e_la_vista_lo_dimentica() -> void:
	var foe: Foe = _put_foe_ahead(1.0)
	await wait_frames(2)
	assert_true(trip.battle_view.has_view(foe), "appena nato si vede")
	trip.battle.hurt_foe(foe, 9999, false, false)
	await _play(3.0)
	assert_false(trip.battle_view.has_view(foe))


func test_uscendo_il_tempo_torna_normale() -> void:
	trip.flow.slow(0.04, 5.0)
	await wait_frames(2)
	assert_true(Engine.time_scale < 0.1, "fermo immagine: %.2f" % Engine.time_scale)
	remove_child(trip)
	assert_almost_eq(Engine.time_scale, 1.0, 0.001)
	trip.free()


## Rifà la gita in un altro posto.
func _go(zone: String, journey: Journey = null) -> void:
	remove_child(trip)
	trip.free()
	trip = (load(SCENE) as PackedScene).instantiate()
	trip.zone = zone
	trip.journey = journey
	add_child(trip)
	await wait_frames(3)


func test_in_citta_c_e_la_gente_e_il_tempo_passa() -> void:
	await _go("town")
	assert_eq(trip.residents.bodies().size(), trip.people.present.size())
	assert_true(trip.people.present.size() > 25)
	var before: float = trip.journey.clock.minutes
	await _play(0.5)
	assert_true(trip.journey.clock.minutes > before + 0.4)


func test_r_parla_con_chi_e_vicino() -> void:
	await _go("in_castle")
	var king: Resident = trip.people.find(&"re")
	trip.battle.hero.at = king.at + Vector2(0.0, 1.1)
	await _play(0.1)
	assert_eq(trip.target.id, "re")
	var heard: Array[OutingEvent] = []
	trip.outing.happened.connect(func(event: OutingEvent) -> void: heard.append(event))
	await _tap(KEY_R)
	await _play(0.1)
	assert_eq(heard.map(func(event: OutingEvent) -> StringName: return event.kind), [&"talk"])


## Con una finestra aperta lo scontro aspetta e i tasti non arrivano all'eroe, ma il mondo va avanti.
func test_una_finestra_ferma_lo_scontro_ma_non_l_orologio() -> void:
	await _go("town")
	var window := BlankWindow.new()
	trip.windows.open(window)
	var frame: int = trip.battle.frame
	var minutes: float = trip.journey.clock.minutes
	await _key(KEY_D, true)
	await _tap(KEY_I)
	await wait_frames(20)
	assert_eq(trip.battle.frame, frame)
	assert_false(trip.interface.bag_open, "lo zaino non si apre sopra una finestra")
	assert_true(trip.journey.clock.minutes > minutes)
	window.leave()
	await _play(0.3)
	assert_true(trip.battle.frame > frame)


func test_le_cose_della_tana_si_vedono_e_si_usano() -> void:
	var chests: Array[ZoneThing] = trip.outing.of_kind(ZoneThing.CHEST)
	assert_true(trip.things.has_view(chests[0]))
	trip.battle.hero.at = chests[0].at + Vector2(0.0, 0.9)
	await _play(0.1)
	var gold: int = trip.sheet.gold
	await _tap(KEY_R)
	await _play(0.2)
	assert_true(trip.sheet.gold > gold)


## In una casa la telecamera guarda la stanza; seguendo l'eroe si vedrebbe mezzo banco vuoto.
func test_in_una_stanza_l_inquadratura_resta_sulla_stanza() -> void:
	await _go("in_house1")
	var middle: Vector2 = trip.stage.footprint.get_center()
	await _play(1.0)
	var focus: Vector3 = trip.stage.camera.focus
	assert_true(Vector2(focus.x, focus.z).distance_to(middle) < 2.5, "a %.1f m dal centro" % Vector2(focus.x, focus.z).distance_to(middle))


class BlankWindow extends GameWindow:
	pass
