class_name SaveCard
extends VBoxContainer
## La partita salvata, raccontata in poche righe: chi è, a che punto è, da quanto si gioca. Legge [method SaveStore.summary].

const DAY: int = 86400
const GEM := Vector2(26.0, 26.0)

var _card: Dictionary


func _init(card: Dictionary, is_short: bool = false) -> void:
	_card = card
	add_theme_constant_override(&"separation", 4)
	var name_label := ArtInterface.label(card["name"] as String, &"Big")
	name_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(name_label)
	var level: String = GameTables.list("combattimento", "DFS")[card["difficulty"]]["n"]
	_line("{0} · {1}", [Phrase.new("Livello {0}", [card["level"]]), Phrase.new(level)], &"InkStrong")
	if is_short:
		_line("menu.card.gold", [card["gold"]], &"Ink")
	else:
		var chapter: Phrase = card["chapter"]
		_line("{0}", [chapter if chapter != null else card["goal"]], &"Ink")
		_line("menu.card.time", [card["day"], _hours(card["playtime"] as float)], &"Ink")
		_build_shards()
	_line("Ultimo salvataggio {0}", [_moment(card["saved_at"] as int)], &"Small")


func _line(key: String, parts: Array, variant: StringName) -> void:
	var label := ArtInterface.label(Phrase.new(key, parts).text(), variant)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)


## I frammenti della Corona, uno per castone: pieni quelli trovati.
func _build_shards() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	var gems := Control.new()
	gems.custom_minimum_size = Vector2((GEM.x + 8.0) * StoryProgress.SHARD_COUNT, GEM.y + 6.0)
	gems.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gems.draw.connect(func() -> void:
		for i: int in StoryProgress.SHARD_COUNT:
			var middle := Vector2((GEM.x + 8.0) * i + GEM.x * 0.5, gems.size.y * 0.5)
			var cut: PackedVector2Array = [middle + Vector2(0.0, -14.0), middle + Vector2(11.0, 0.0), middle + Vector2(0.0, 14.0), middle + Vector2(-11.0, 0.0)]
			if i < (_card["shards"] as int):
				gems.draw_colored_polygon(cut, WorkshopCraft.RED)
				gems.draw_colored_polygon([cut[0], cut[1], middle], WorkshopCraft.RED.lightened(0.35))
			cut.append(cut[0])
			gems.draw_polyline(cut, Color(WorkshopTheme.INK, 0.8), 2.5, true))
	row.add_child(gems)
	var count := ArtInterface.label(Phrase.new("menu.card.shards", [_card["shards"], StoryProgress.SHARD_COUNT]).text(), &"Ink")
	row.add_child(count)
	add_child(row)


static func _hours(seconds: float) -> Phrase:
	var minutes: int = floori(seconds / 60.0)
	return Phrase.new("time.minutes", [minutes]) if minutes < 60 else Phrase.new("time.hours", [minutes / 60, minutes % 60])


## «oggi alle 14:03», come lo dice l'originale.
static func _moment(unix: int) -> Phrase:
	var shift: int = int(Time.get_time_zone_from_system()["bias"]) * 60
	var then: int = unix + shift
	var days: int = (floori(Time.get_unix_time_from_system()) + shift) / DAY - then / DAY
	var date: Dictionary = Time.get_datetime_dict_from_unix_time(then)
	var hour: String = "%02d:%02d" % [date["hour"], date["minute"]]
	if days == 0:
		return Phrase.new("oggi alle {0}", [hour])
	if days == 1:
		return Phrase.new("ieri alle {0}", [hour])
	return Phrase.new("time.on_date", [Phrase.new("time.date", ["%02d" % date["day"], "%02d" % date["month"], date["year"]]), hour])
