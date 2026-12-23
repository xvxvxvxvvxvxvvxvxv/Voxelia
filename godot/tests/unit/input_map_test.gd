extends TestCase
## Ogni comando dell'originale esiste e si raggiunge dai dispositivi promessi (sezione 4 del documento).

## Azioni con un tasto e con un pulsante del controller.
const BOTH: PackedStringArray = [
	"move_up", "move_down", "move_left", "move_right",
	"attack", "lunge", "dodge", "potion", "skill_1", "skill_2", "skill_3", "skill_4", "lock_target",
	"interact", "mount", "map", "inventory", "quests", "action_wheel", "pause", "tab_previous", "tab_next",
]
## Azioni con il solo tasto: dal controller si aprono dalla ruota delle azioni o dalla pausa.
const KEYBOARD_ONLY: PackedStringArray = [
	"tame", "toggle_view", "photo_mode", "diary", "companions", "appearance", "options", "leaderboard", "players", "chat",
	"camera_drag", "zoom_in", "zoom_out",
]
## Azioni con la sola levetta: con il mouse si fanno trascinando.
const JOYPAD_ONLY: PackedStringArray = ["camera_up", "camera_down", "camera_left", "camera_right"]
## Comandi delle finestre: possono riusare i tasti del gioco, perché non valgono mai insieme.
const WINDOW_ACTIONS: PackedStringArray = ["tab_previous", "tab_next"]


func test_tutte_le_azioni_esistono() -> void:
	var missing: Array = []
	for action: String in BOTH + KEYBOARD_ONLY + JOYPAD_ONLY:
		if not InputMap.has_action(action):
			missing.append(action)
	assert_empty(missing)


func test_non_ci_sono_azioni_dimenticate_in_queste_liste() -> void:
	var unknown: Array = []
	for action: StringName in InputMap.get_actions():
		if not String(action).begins_with("ui_") and not String(action) in BOTH + KEYBOARD_ONLY + JOYPAD_ONLY:
			unknown.append(action)
	assert_empty(unknown)


func test_ogni_azione_ha_i_dispositivi_promessi() -> void:
	var problems: Array = []
	for action: String in BOTH + KEYBOARD_ONLY:
		if not _has_keyboard_or_mouse(action):
			problems.append("%s senza tasto" % action)
	for action: String in BOTH + JOYPAD_ONLY:
		if not _has_joypad(action):
			problems.append("%s senza controller" % action)
	assert_empty(problems)


func test_due_azioni_di_gioco_non_usano_lo_stesso_tasto() -> void:
	var owner_of: Dictionary[String, String] = {}
	var clashes: Array = []
	for action: String in BOTH + KEYBOARD_ONLY + JOYPAD_ONLY:
		if action in WINDOW_ACTIONS:
			continue
		for event: InputEvent in InputMap.action_get_events(action):
			var key: String = event.as_text()
			if key in owner_of:
				clashes.append("%s: %s e %s" % [key, owner_of[key], action])
			owner_of[key] = action
	assert_empty(clashes)


## I tasti seguono la posizione sulla tastiera, così WASD funziona anche con una tastiera francese.
func test_i_tasti_seguono_la_posizione() -> void:
	var problems: Array = []
	for action: String in BOTH + KEYBOARD_ONLY:
		for event: InputEvent in InputMap.action_get_events(action):
			var key := event as InputEventKey
			if key != null and key.physical_keycode == KEY_NONE:
				problems.append("%s: %s" % [action, key.as_text()])
	assert_empty(problems)


func test_le_finestre_si_usano_con_tasti_e_controller() -> void:
	for action: String in ["ui_accept", "ui_cancel", "ui_left", "ui_right", "ui_up", "ui_down"]:
		assert_true(_has_keyboard_or_mouse(action), "%s da tastiera" % action)
		assert_true(_has_joypad(action), "%s da controller" % action)


func _has_keyboard_or_mouse(action: String) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventKey or event is InputEventMouseButton:
			return true
	return false


func _has_joypad(action: String) -> bool:
	for event: InputEvent in InputMap.action_get_events(action):
		if event is InputEventJoypadButton or event is InputEventJoypadMotion:
			return true
	return false
