class_name FilmShots
extends RefCounted
## La regia: per ogni scena gli stacchi, l'umore della luce e i gesti in più. L'originale guardava sempre dall'alto con una telecamera sola;
## qui si scende fra la gente. Una scena che manca usa la telecamera dei dati, che inquadra lo stesso punto.
##
## Uno stacco va da «a» a «b»: [x e y in caselle, altezza in metri, giro, alzo, larghezza inquadrata in metri]. Con «with» x e y partono da una
## comparsa. «lens» è l'obiettivo in gradi, «sharp» quanto è lunga la zona nitida. «hide»: gli abitanti che starebbero fra i piedi, oltre a
## quelli che toglieva già l'originale.

const SHOTS: Dictionary = {
	"prologo/0": {"mood": "morning", "cuts": [
		{"t": 0.0, "a": [0.6, -0.2, 0.75, -14, 5, 7.5], "b": [0.9, -0.4, 0.9, 10, 8, 8.5], "with": "b1", "sharp": 1.5},
		{"t": 4.3, "a": [36.4, 41.5, 1.6, -22, 9, 19], "b": [36.2, 36.5, 5.0, 8, 24, 34], "sharp": 2.2}]},
	"prologo/1": {"mood": "hall", "gestures": [["pri", 7.0, "cheer", 0.6, 1.9, false]], "cuts": [
		{"t": 0.0, "a": [7.5, 4.0, 1.95, -24, -6, 8.0], "b": [7.5, 4.0, 1.95, 12, -5, 6.2], "lens": 46.0, "sharp": 1.7}]},
	"prologo/2": {"mood": "hall", "cuts": [
		{"t": 0.0, "a": [7.5, 9.6, 0.85, 10, 6, 8.0], "b": [7.5, 6.6, 0.95, -4, 8, 7.0], "sharp": 1.6},
		{"t": 5.0, "a": [8.3, 6.6, 0.95, -48, 6, 6.4], "b": [8.2, 6.4, 1.0, -36, 7, 5.6], "sharp": 1.6}]},
	"prologo/3": {"mood": "hall_night", "cuts": [
		{"t": 0.0, "a": [7.5, 7.6, 1.2, 24, 6, 8.0], "b": [7.5, 5.4, 1.35, -18, 7, 4.8], "sharp": 1.4}]},
	"prologo/4": {"mood": "fog_night", "cuts": [
		{"t": 0.0, "a": [84.0, 20.8, 1.1, -84, 4, 8.0], "b": [79.5, 20.8, 1.1, -78, 5, 7.0], "sharp": 1.8},
		{"t": 4.7, "a": [0.0, 0.0, 1.25, -80, 3, 6.2], "b": [0.0, 0.1, 1.3, -70, 5, 4.8], "with": "f3", "lens": 40.0, "sharp": 1.8}]},
	"prologo/5": {"mood": "night", "hide": ["v1"], "cuts": [
		{"t": 0.0, "a": [8.5, 9.0, 8.0, 34, -16, 27], "b": [8.5, 9.0, 9.4, 30, -19, 26], "lens": 66.0, "sharp": 4.0}]},
	"prologo/6": {"mood": "wild_night", "cuts": [{"t": 0.0, "a": [27.4, 24.2, 1.4, 3, 7, 8.2], "b": [27.4, 24.2, 0.9, -6, 9, 6.4], "lens": 56.0, "sharp": 2.0}]},
	"prologo/7": {"mood": "wild_night", "cuts": [{"t": 0.0, "a": [44.5, 44.5, 1.6, -20, 5, 12], "b": [44.5, 44.5, 0.9, -10, 7, 7.5], "sharp": 2.2}]},
	"prologo/8": {"mood": "wild_night", "cuts": [{"t": 0.0, "a": [25.5, 27.5, 1.8, 14, 4, 13], "b": [25.5, 27.5, 1.0, 4, 6, 7.5], "sharp": 2.2}]},
	"prologo/9": {"mood": "dusk", "hide": ["moreau"], "cuts": [
		{"t": 0.0, "a": [0.0, 0.0, 1.25, -66, 3, 4.4], "b": [0.0, 0.0, 1.35, -60, 4, 3.6], "with": "re", "sharp": 1.3},
		{"t": 4.2, "a": [3.0, 52.4, 1.5, 88, 8, 10.0], "b": [2.4, 52.3, 1.5, 78, 8, 8.0], "sharp": 1.8}]},
	"prologo/10": {"mood": "dawn", "cuts": [
		{"t": 0.0, "a": [0.0, 0.0, 1.0, 14, 3, 5.4], "b": [0.0, -0.6, 1.2, 8, 5, 6.4], "with": "hero", "sharp": 1.8},
		{"t": 4.0, "a": [0.0, 0.0, 1.25, 158, 4, 3.4], "b": [0.0, 0.0, 1.3, 168, 5, 3.0], "with": "hero", "sharp": 1.2},
		{"t": 6.7, "a": [36.5, 44.0, 2.4, 4, 9, 18], "b": [36.5, 40.0, 7.0, 0, 6, 30], "lens": 52.0, "sharp": 3.0}]},
	"giuramento/0": {"mood": "hall", "cuts": [
		{"t": 0.0, "a": [0.0, -1.2, 1.2, 10, 5, 6.5], "b": [0.0, -1.6, 1.4, 4, 7, 7.5], "with": "hero", "sharp": 1.8},
		{"t": 4.4, "a": [7.5, 3.0, 1.35, -22, 4, 5.4], "b": [7.5, 2.8, 1.4, -14, 4, 4.2], "sharp": 1.3}]},
	"giuramento/1": {"mood": "morning", "cuts": [{"t": 0.0, "a": [8.0, 14.2, 1.1, 34, 5, 8.6], "b": [8.4, 14.0, 1.2, 20, 7, 7.6], "lens": 60.0, "sharp": 2.0}]},
	"giuramento/2": {"mood": "night", "cuts": [
		{"t": 0.0, "a": [8.0, 13.6, 1.3, 24, 3, 7.0], "b": [8.2, 14.4, 1.3, 14, 4, 5.8], "lens": 58.0, "sharp": 1.8},
		{"t": 3.3, "a": [9.2, 16.4, 1.3, -82, 4, 7.6], "b": [10.4, 16.4, 1.5, -76, 6, 8.6], "lens": 50.0, "sharp": 2.0}]},
	"giuramento/3": {"mood": "hall", "gestures": [["hero", 1.2, "kneel", 0.9, 1.6, true]], "cuts": [
		{"t": 0.0, "a": [7.5, 2.7, 1.4, 12, 3, 4.2], "b": [7.5, 2.7, 1.45, 8, 4, 3.6], "sharp": 1.2},
		{"t": 3.4, "a": [7.5, 4.6, 1.0, -34, 8, 7.0], "b": [7.5, 4.4, 1.1, -26, 9, 6.0], "sharp": 1.6}]},
	"giuramento/4": {"mood": "map", "cuts": [{"t": 0.0, "a": [0.0, 0.0, 0.6, -16, 40, 9.0], "b": [0.0, 0.0, 0.3, 10, 52, 12.8], "sharp": 3.0}]},
	"giuramento/5": {"mood": "dawn", "cuts": [{"t": 0.0, "a": [0.0, -0.6, 1.2, -6, 5, 6.6], "b": [0.2, -1.4, 1.7, -17, 11, 9.5], "with": "hero", "lens": 50.0, "sharp": 1.8}]},
	"giuramento/6": {"mood": "hall_night", "changes": {"sun_force": 1.0, "lamps": 1.8}, "cuts": [{"t": 0.0, "a": [12.5, 13.0, 1.2, 26, 4, 5.0], "b": [12.5, 13.1, 1.4, 14, 5, 3.4], "sharp": 1.2}]},
	"fr/0": {"mood": "lair", "cuts": [{"t": 0.0, "a": [0.0, 0.6, 1.2, 20, 9, 7.6], "b": [0.0, 0.4, 1.45, 11, 10, 6.4], "lens": 60.0, "sharp": 2.0}]},
	"fr/1": {"mood": "hall_night", "gestures": [["mal", 5.4, "reach", 1.2, 2.0, true]], "cuts": [
		{"t": 0.0, "a": [7.5, 5.6, 1.2, 24, 5, 7.6], "b": [7.5, 3.4, 1.4, -16, 6, 4.6], "sharp": 1.5}]},
}


## La regia di una scena; vuota se non c'è.
static func of(film: Film, index: int) -> Dictionary:
	return SHOTS.get(key_of(film, index), {})


## I filmati dei frammenti hanno la stessa regia, ma solo i ricordi nella sala del trono: gli altri usano la telecamera dei dati.
static func key_of(film: Film, index: int) -> String:
	if not film.id.begins_with(Journey.SHARD_FILM):
		return "%s/%d" % [film.id, index]
	return "fr/0" if index == 0 else "fr/1" if film.scenes[index].zone == "in_castle" else "fr/altrove"


## Lo stacco che si vede a [param time], e quando finisce.
static func cut_at(direction: Dictionary, time: float, length: float) -> Array:
	var cuts: Array = direction["cuts"]
	for i: int in range(cuts.size() - 1, -1, -1):
		var cut: Dictionary = cuts[i]
		if time >= (cut["t"] as float) or i == 0:
			return [cut, ((cuts[i + 1] as Dictionary)["t"] as float) if i + 1 < cuts.size() else length]
	return []


## Dove sta la telecamera dentro uno stacco: [caselle, altezza, giro, alzo, larghezza] mescolati fra partenza e arrivo.
static func view(cut: Dictionary, ends: float, time: float) -> PackedFloat32Array:
	var starts: float = cut["t"]
	var raw: float = clampf((time - starts) / maxf(ends - starts, 0.01), 0.0, 1.0)
	# Quasi costante: una carrellata che rallenta prima dello stacco si sente finta.
	var amount: float = lerpf(raw, smoothstep(0.0, 1.0, raw), 0.35)
	var from: Array = cut["a"]
	var to: Array = cut["b"]
	var values: PackedFloat32Array = []
	for i: int in from.size():
		values.append(lerpf(from[i] as float, to[i] as float, amount))
	return values
