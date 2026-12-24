class_name FigureMotions
extends RefCounted
## Tutti i gesti. Ogni colpo ha anticipo (il corpo si carica dalla parte opposta), scatto e peso che continua dopo l'impatto.
## L'arma a riposo punta in alto, con il filo in avanti: il polso (HELD_RIGHT) a 90 la mette in avanti, a 170 la allunga sul braccio.
## Il secondo numero del polso gira l'arma intorno al manico: a -90 il filo va verso la mano sinistra, a 90 torna indietro.

const ROOT := FigurePose.Part.ROOT
const BODY := FigurePose.Part.BODY
const HEAD := FigurePose.Part.HEAD
const LEFT := FigurePose.Part.ARM_LEFT
const RIGHT := FigurePose.Part.ARM_RIGHT
const LEG_L := FigurePose.Part.LEG_LEFT
const LEG_R := FigurePose.Part.LEG_RIGHT
const HELD := FigurePose.Part.HELD_RIGHT
const BOW := FigurePose.Part.HELD_LEFT
const SMOOTH := FigureMotion.Ease.SMOOTH
const SNAP := FigureMotion.Ease.SNAP
const FALL := FigureMotion.Ease.FALL
const EVEN := FigureMotion.Ease.EVEN

static var _made: Dictionary[StringName, FigureMotion] = {}


static func named(motion: StringName) -> FigureMotion:
	if _made.is_empty():
		_make()
	return _made.get(motion)


static func names() -> Array[StringName]:
	if _made.is_empty():
		_make()
	return _made.keys()


static func _make() -> void:
	# --- la catena dei tre colpi: fuori-dentro, dentro-fuori, dall'alto
	_made[&"slash_1"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0]}],
		[0.62, SNAP, {BODY: [2, 48, 0], HEAD: [0, -38, 0], RIGHT: [-78, 62, 14], LEFT: [-38, -20, -14], HELD: [128, -90, 0], ROOT: [0, 0, 0, 0, -0.03, -0.05]}],
		[1.0, FALL, {BODY: [8, -18, 0], HEAD: [0, 12, 0], RIGHT: [-88, -8, 0], LEFT: [18, 0, -22], HELD: [172, -90, 0], ROOT: [0, 0, 0, 0, -0.05, 0.12]}],
		[1.3, SNAP, {BODY: [10, -46, 0], HEAD: [0, 36, 0], RIGHT: [-78, -40, 0], LEFT: [30, 0, -26], HELD: [176, -90, 0], ROOT: [0, 0, 0, 0, -0.05, 0.14]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0]}],
	])
	_made[&"slash_2"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [6, -30, 0], HEAD: [0, 24, 0], RIGHT: [-78, -36, 0], LEFT: [20, 0, -20], HELD: [170, -90, 0], ROOT: [0, 0, 0]}],
		[0.55, SNAP, {BODY: [4, -52, 0], HEAD: [0, 42, 0], RIGHT: [-82, -44, 0], LEFT: [34, 0, -20], HELD: [150, 90, 0], ROOT: [0, 0, 0, 0, -0.04, -0.03]}],
		[1.0, FALL, {BODY: [6, 14, 0], HEAD: [0, -10, 0], RIGHT: [-90, 10, 6], LEFT: [-24, 0, -30], HELD: [174, 90, 0], ROOT: [0, 0, 0, 0, -0.05, 0.12]}],
		[1.3, SNAP, {BODY: [4, 50, 0], HEAD: [0, -40, 0], RIGHT: [-80, 62, 16], LEFT: [-40, 0, -26], HELD: [166, 90, 0], ROOT: [0, 0, 0, 0, -0.04, 0.14]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0]}],
	])
	_made[&"slash_3"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 20, 0], HEAD: [0, -16, 0], RIGHT: [-60, 30, 10], LEFT: [-20, 0, -10], HELD: [110, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.66, SNAP, {BODY: [-20, 22, 0], HEAD: [10, -14, 0], RIGHT: [-196, 10, 12], LEFT: [-150, 0, -14], HELD: [96, 0, 0], ROOT: [0, 0, 0, 0, 0.30, 0.02], LEG_L: [-34, 0, 0], LEG_R: [26, 0, 0]}],
		[1.0, FALL, {BODY: [24, -8, 0], HEAD: [-14, 4, 0], RIGHT: [-80, -8, 0], LEFT: [24, 0, -34], HELD: [160, 0, 0], ROOT: [0, 0, 0, 0, -0.10, 0.20], LEG_L: [-30, 0, 0], LEG_R: [30, 0, 0]}],
		[1.38, SNAP, {BODY: [30, -10, 0], HEAD: [-18, 6, 0], RIGHT: [-70, -8, 0], LEFT: [30, 0, -36], HELD: [156, 0, 0], ROOT: [0, 0, 0, 0, -0.12, 0.20]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
	])
	# --- colpo caricato: si raccoglie (fermo, trema) e poi gira su se stesso
	_made[&"charge"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0]}],
		[1.0, SNAP, {BODY: [14, 64, 0], HEAD: [-6, -56, 0], RIGHT: [-58, 84, 20], LEFT: [-70, -30, -8], HELD: [120, -90, 0], ROOT: [0, 0, 0, 0, -0.10, -0.06]}],
		[2.0, SMOOTH, {BODY: [16, 68, 0], HEAD: [-6, -60, 0], RIGHT: [-58, 88, 20], LEFT: [-72, -30, -8], HELD: [120, -90, 0], ROOT: [0, 0, 0, 0, -0.11, -0.07]}],
	])
	_made[&"whirl"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [16, 60, 0], HEAD: [-6, -50, 0], RIGHT: [-70, 80, 14], LEFT: [-60, -30, -10], HELD: [140, -90, 0], ROOT: [0, 0, 0, 0, -0.10, 0]}],
		[1.0, FALL, {BODY: [10, 0, 0], HEAD: [0, 0, 0], RIGHT: [-92, 10, 0], LEFT: [-80, -10, -40], HELD: [174, -90, 0], ROOT: [0, -180, 0, 0, 0.06, 0.05]}],
		[1.5, EVEN, {BODY: [10, -40, 0], HEAD: [0, 20, 0], RIGHT: [-86, -36, 0], LEFT: [10, 0, -60], HELD: [176, -90, 0], ROOT: [0, -360, 0, 0, -0.04, 0.05]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, -360, 0]}],
	])
	# --- affondo: tutto il corpo dietro la punta
	_made[&"lunge"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 30, 0], HEAD: [0, -26, 0], RIGHT: [-30, 20, 10], LEFT: [-30, 0, -8], HELD: [90, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.5, SNAP, {BODY: [10, 56, 0], HEAD: [-6, -50, 0], RIGHT: [24, 20, 12], LEFT: [-74, 10, -4], HELD: [68, 0, 0], ROOT: [0, 0, 0, 0, -0.12, -0.10], LEG_L: [-30, 0, 0], LEG_R: [26, 0, 0]}],
		[1.0, FALL, {BODY: [26, -34, 0], HEAD: [-20, 28, 0], RIGHT: [-88, 24, 0], LEFT: [52, 0, -30], HELD: [176, 0, 0], ROOT: [0, 0, 0, 0, -0.10, 0.16], LEG_L: [-62, 0, 0], LEG_R: [54, 0, 0]}],
		[1.45, SMOOTH, {BODY: [24, -34, 0], ROOT: [0, 0, 0, 0, -0.10, 0.18]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
	])
	# --- colpo di punta da fermo, per la catena di lance e stocchi
	_made[&"thrust"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 10, 0], HEAD: [0, -8, 0], RIGHT: [-30, 10, 10], LEFT: [-10, 0, -8], HELD: [80, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.55, SNAP, {BODY: [4, 44, 0], HEAD: [0, -38, 0], RIGHT: [6, 26, 12], LEFT: [-60, 6, -8], HELD: [84, 0, 0], ROOT: [0, 0, 0, 0, -0.06, -0.08], LEG_L: [-16, 0, 0], LEG_R: [16, 0, 0]}],
		[1.0, FALL, {BODY: [14, -26, 0], HEAD: [-10, 22, 0], RIGHT: [-88, 18, 0], LEFT: [38, 0, -24], HELD: [176, 0, 0], ROOT: [0, 0, 0, 0, -0.06, 0.12], LEG_L: [-36, 0, 0], LEG_R: [28, 0, 0]}],
		[1.3, SMOOTH, {BODY: [14, -28, 0], RIGHT: [-88, 18, 0], ROOT: [0, 0, 0, 0, -0.06, 0.13]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
	])
	# --- doppia pugnalata: la prima finta, la seconda fa male
	_made[&"stab_twice"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 20, 0], HEAD: [0, -16, 0], RIGHT: [-10, 20, 10], LEFT: [-20, 0, -8], HELD: [90, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.4, SNAP, {BODY: [12, -20, 0], HEAD: [-8, 16, 0], RIGHT: [-84, 14, 0], HELD: [172, 0, 0], ROOT: [0, 0, 0, 0, -0.05, 0.06], LEG_L: [-24, 0, 0], LEG_R: [18, 0, 0]}],
		[0.7, SNAP, {BODY: [8, 30, 0], HEAD: [-4, -24, 0], RIGHT: [0, 12, 12], HELD: [92, 0, 0], ROOT: [0, 0, 0, 0, -0.06, 0.02]}],
		[1.0, FALL, {BODY: [20, -34, 0], HEAD: [-14, 28, 0], RIGHT: [-90, 20, 0], LEFT: [44, 0, -26], HELD: [176, 0, 0], ROOT: [0, 0, 0, 0, -0.08, 0.16], LEG_L: [-44, 0, 0], LEG_R: [34, 0, 0]}],
		[1.35, SMOOTH, {ROOT: [0, 0, 0, 0, -0.08, 0.16]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
	])
	# --- capriola: una palla che rotola nella direzione del passo
	_made[&"roll"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [10, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.3, SNAP, {BODY: [46, 0, 0], HEAD: [34, 0, 0], RIGHT: [-84, -20, 0], LEFT: [-84, 20, 0], HELD: [150, 0, 0], ROOT: [40, 0, 0, 0, 0.04, 0], LEG_L: [-66, 0, 0], LEG_R: [-66, 0, 0]}],
		[1.0, SMOOTH, {ROOT: [200, 0, 0, 0, 0.06, 0]}],
		[1.6, SMOOTH, {BODY: [40, 0, 0], HEAD: [20, 0, 0], ROOT: [340, 0, 0, 0, 0.0, 0], LEG_L: [-50, 0, 0], LEG_R: [-20, 0, 0]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0], ROOT: [360, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
	])
	# --- scivolata di lato di chi non ha gambe (ratti, lupi): un balzo
	_made[&"pounce"] = FigureMotion.new([
		[0.0, SMOOTH, {ROOT: [0, 0, 0]}],
		[0.6, SMOOTH, {ROOT: [-8, 0, 0, 0, -0.05, -0.18]}],
		[1.0, FALL, {ROOT: [10, 0, 0, 0, 0.22, 0.42]}],
		[1.3, FALL, {ROOT: [6, 0, 0, 0, 0.0, 0.30]}],
		[2.0, SMOOTH, {ROOT: [0, 0, 0]}],
	])
	# --- colpo dall'alto dei nemici: l'anticipo è lungo e si legge da lontano
	_made[&"smash"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-10, 0, 8], LEFT: [0, 0, 0], HELD: [40, 0, 0], ROOT: [0, 0, 0]}],
		[0.45, SNAP, {BODY: [-22, 16, 0], HEAD: [12, -10, 0], RIGHT: [-186, 0, 16], LEFT: [-50, 0, -26], HELD: [70, 0, 0], ROOT: [0, 0, 0, 0, 0.0, -0.08]}],
		[0.88, SMOOTH, {BODY: [-28, 20, 0], RIGHT: [-200, 0, 18], ROOT: [0, 0, 0, 0, 0.04, -0.12]}],
		[1.0, FALL, {BODY: [26, -10, 0], HEAD: [-14, 6, 0], RIGHT: [-76, -6, 0], LEFT: [30, 0, -34], HELD: [150, 0, 0], ROOT: [0, 0, 0, 0, -0.08, 0.16]}],
		[1.4, SNAP, {BODY: [30, -12, 0], RIGHT: [-70, -6, 0]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-10, 0, 8], LEFT: [0, 0, 0], HELD: [40, 0, 0], ROOT: [0, 0, 0]}],
	])
	_made[&"shoot"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0], BOW: [0, 0, 0]}],
		[0.4, SNAP, {BODY: [0, 50, 0], HEAD: [0, -48, 0], LEFT: [-88, -46, 0], RIGHT: [-86, -40, 0], BOW: [88, 0, 0]}],
		[0.95, SMOOTH, {BODY: [-4, 60, 0], HEAD: [0, -58, 0], RIGHT: [-84, 10, 0]}],
		[1.0, SNAP, {RIGHT: [-60, 60, 20]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0], BOW: [0, 0, 0]}],
	])
	_made[&"cast"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0], HELD: [0, 0, 0], ROOT: [0, 0, 0]}],
		[0.7, SMOOTH, {BODY: [-12, 0, 0], HEAD: [-14, 0, 0], RIGHT: [-150, 0, 14], LEFT: [-130, 0, -30], HELD: [130, 0, 0], ROOT: [0, 0, 0, 0, 0.05, 0]}],
		[1.0, FALL, {BODY: [18, 0, 0], HEAD: [6, 0, 0], RIGHT: [-84, 0, 0], LEFT: [-84, 0, 0], HELD: [100, 0, 0], ROOT: [0, 0, 0, 0, -0.04, 0.06]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0], HELD: [0, 0, 0], ROOT: [0, 0, 0]}],
	])
	# --- subire
	_made[&"hurt"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [-26, 14, 0], HEAD: [-20, 0, 0], RIGHT: [30, 0, 34], LEFT: [30, 0, -34], ROOT: [0, 0, 0, 0, 0, -0.10]}],
		[1.0, SNAP, {BODY: [-14, 8, 0], HEAD: [-6, 0, 0], ROOT: [0, 0, 0, 0, 0, -0.05]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0], ROOT: [0, 0, 0]}],
	])
	_made[&"stunned"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [22, 0, 8], HEAD: [22, 0, 12], RIGHT: [-10, 0, 6], LEFT: [-10, 0, -6]}],
		[1.0, SMOOTH, {BODY: [22, 0, -8], HEAD: [22, 0, -12], RIGHT: [-14, 0, 6], LEFT: [-14, 0, -6]}],
		[2.0, SMOOTH, {BODY: [22, 0, 8], HEAD: [22, 0, 12], RIGHT: [-10, 0, 6], LEFT: [-10, 0, -6]}],
	], true)
	_made[&"die"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [-20, 0, 0], HEAD: [-16, 0, 0], RIGHT: [20, 0, 30], LEFT: [20, 0, -30], HELD: [40, 0, 0], ROOT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.5, SMOOTH, {BODY: [16, 0, 0], HEAD: [20, 0, 0], ROOT: [-14, 0, 0, 0, -0.05, -0.08], LEG_L: [-20, 0, 0], LEG_R: [16, 0, 0]}],
		[1.4, FALL, {BODY: [0, 0, 0], HEAD: [-8, 0, 0], RIGHT: [-30, 0, 70], LEFT: [-20, 0, -78], HELD: [80, 0, 0], ROOT: [-90, 0, 0, 0, -0.24, -0.40], LEG_L: [-6, 0, -8], LEG_R: [4, 0, 10]}],
		[2.0, SNAP, {ROOT: [-90, 0, 0, 0, -0.27, -0.40]}],
	])
	# --- chi ha quattro zampe: si muove tutto il corpo, le zampe restano sotto
	_made[&"beast_hurt"] = FigureMotion.new([
		[0.0, SMOOTH, {HEAD: [-24, 0, 14], ROOT: [-7, 0, 5, 0, 0.03, -0.14]}],
		[1.0, SNAP, {HEAD: [-8, 0, 4], ROOT: [-3, 0, 2, 0, 0.0, -0.08]}],
		[2.0, SMOOTH, {HEAD: [0, 0, 0], ROOT: [0, 0, 0]}],
	])
	_made[&"beast_stunned"] = FigureMotion.new([
		[0.0, SMOOTH, {HEAD: [26, 0, 16], ROOT: [3, 0, 4]}],
		[1.0, SMOOTH, {HEAD: [26, 0, -16], ROOT: [3, 0, -4]}],
		[2.0, SMOOTH, {HEAD: [26, 0, 16], ROOT: [3, 0, 4]}],
	], true)
	_made[&"beast_die"] = FigureMotion.new([
		[0.0, SMOOTH, {HEAD: [-22, 0, 0], ROOT: [-8, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0]}],
		[0.4, SMOOTH, {HEAD: [10, 0, 10], ROOT: [6, 0, 14, 0, -0.04, 0]}],
		[1.3, FALL, {HEAD: [8, 0, 6], ROOT: [0, 0, 88, 0.35, 0.3, 0], RIGHT: [-24, 0, 0], LEFT: [-14, 0, 0], LEG_L: [20, 0, 0], LEG_R: [30, 0, 0]}],
		[2.0, SNAP, {ROOT: [0, 0, 90, 0.35, 0.28, 0]}],
	])
	# --- fuori dal combattimento
	_made[&"drink"] = FigureMotion.new([
		[0.0, SMOOTH, {HEAD: [0, 0, 0], LEFT: [0, 0, 0], BODY: [0, 0, 0]}],
		[0.6, SMOOTH, {LEFT: [-128, 34, 0], HEAD: [-10, 0, 0], BODY: [-6, 0, 0]}],
		[1.4, SMOOTH, {LEFT: [-146, 34, 0], HEAD: [-28, 0, 0], BODY: [-12, 0, 0]}],
		[2.0, SMOOTH, {HEAD: [0, 0, 0], LEFT: [0, 0, 0], BODY: [0, 0, 0]}],
	])
	_made[&"use"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], LEFT: [0, 0, 0], ROOT: [0, 0, 0]}],
		[1.0, SMOOTH, {BODY: [30, 10, 0], HEAD: [-10, 0, 0], LEFT: [-74, 10, 0], ROOT: [0, 0, 0, 0, -0.06, 0.05]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], LEFT: [0, 0, 0], ROOT: [0, 0, 0]}],
	])
	_made[&"talk"] = FigureMotion.new([
		[0.0, SMOOTH, {HEAD: [0, 0, 0], LEFT: [0, 0, 0], BODY: [0, 0, 0]}],
		[0.5, SMOOTH, {HEAD: [6, 8, 0], LEFT: [-52, 14, -14], BODY: [2, 6, 0]}],
		[1.0, SMOOTH, {HEAD: [-4, -4, 4], LEFT: [-38, -10, -20], BODY: [0, -2, 0]}],
		[1.5, SMOOTH, {HEAD: [5, 4, -2], LEFT: [-56, 10, -12]}],
		[2.0, SMOOTH, {HEAD: [0, 0, 0], LEFT: [0, 0, 0], BODY: [0, 0, 0]}],
	])
	_made[&"kneel"] = FigureMotion.new([
		[0.0, SMOOTH, {ROOT: [0, 0, 0], BODY: [0, 0, 0], HEAD: [0, 0, 0], LEG_L: [0, 0, 0], LEG_R: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0]}],
		[1.0, SMOOTH, {ROOT: [0, 0, 0, 0, -0.22, 0], BODY: [16, 0, 0], HEAD: [26, 0, 0], LEG_L: [-84, 0, 0], LEG_R: [62, 0, 0], RIGHT: [-52, 0, 0], LEFT: [-44, 16, 0], HELD: [232, 0, 0]}],
		[2.0, SMOOTH, {}],
	])
	_made[&"cheer"] = FigureMotion.new([
		[0.0, SMOOTH, {ROOT: [0, 0, 0], BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0]}],
		[0.5, SMOOTH, {ROOT: [0, 0, 0, 0, -0.06, 0], BODY: [12, 0, 0], RIGHT: [-60, 0, 10]}],
		[1.0, SNAP, {ROOT: [0, 0, 0, 0, 0.16, 0], BODY: [-10, 0, 0], HEAD: [-12, 0, 0], RIGHT: [-172, 0, 10], LEFT: [-160, 0, -16], HELD: [150, 0, 0]}],
		[1.4, FALL, {ROOT: [0, 0, 0]}],
		[2.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [-20, 0, 10], LEFT: [0, 0, 0], HELD: [60, 0, 0]}],
	])
	# --- il muratore: tiene fermo il mattone con la sinistra e batte
	_made[&"hammer"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [18, 8, 0], HEAD: [12, -6, 0], RIGHT: [-118, 0, 8], LEFT: [-66, 10, 0], HELD: [70, 0, 0]}],
		[1.0, FALL, {BODY: [26, -6, 0], HEAD: [10, 4, 0], RIGHT: [-58, -8, 4], LEFT: [-68, 12, 0], HELD: [110, 0, 0]}],
		[1.2, SNAP, {BODY: [24, -4, 0], RIGHT: [-68, -6, 4]}],
		[2.0, SMOOTH, {BODY: [18, 8, 0], HEAD: [12, -6, 0], RIGHT: [-118, 0, 8], LEFT: [-66, 10, 0], HELD: [70, 0, 0]}],
	], true)
	# --- la mano tesa verso qualcosa che non si dovrebbe toccare
	_made[&"reach"] = FigureMotion.new([
		[0.0, SMOOTH, {BODY: [0, 0, 0], HEAD: [0, 0, 0], RIGHT: [0, 0, 0], LEFT: [0, 0, 0]}],
		[1.0, SMOOTH, {BODY: [10, 10, 0], HEAD: [-8, -8, 0], RIGHT: [-84, -6, 0], LEFT: [-8, 0, -8]}],
		[2.0, SMOOTH, {}],
	])
