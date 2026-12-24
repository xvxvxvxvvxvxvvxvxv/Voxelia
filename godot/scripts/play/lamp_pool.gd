class_name LampPool
extends Node3D
## Le lampade vere, quelle che fanno luce. Un luogo può avere centinaia di candele, ma se ne accendono poche: sempre le più vicine a dove
## si guarda. Si accendono e si spengono piano, così nessuno le vede cambiare.

const FADE: float = 2.2
## Ogni quanto si sceglie di nuovo.
const LOOK_AGAIN: float = 0.2
const SHADOW_FADE: float = 1.6
## Nell'acqua il riflesso pieno di una lampada è una macchia bianca.
const SHINE: float = 0.08


class Slot extends RefCounted:
	var lamp := OmniLight3D.new()
	## Quale luce del luogo sta facendo, o -1.
	var source: int = -1
	var share: float = 0.0
	var power: float = 0.0


## Quanto contano tutte insieme: di giorno, all'aperto, zero.
var strength: float = 1.0
var _lights: Array[Array]
var _slots: Array[Slot] = []
var _wanted: Array[int] = []
var _shadows: int
var _until_look: float = 0.0


## [param lights] sono quelle di un costruttore: [posto, raggio, colore, forza].
func _init(lights: Array[Array], count: int, energy: float, reach: float = 1.0, with_shadow: int = 0) -> void:
	for light: Array in lights:
		_lights.append([light[0], (light[1] as float) * reach, light[2], (light[3] as float) * ArtDirection.lit(energy)])
	# Nel renderer leggero ogni ombra è un passaggio in più, e si vede il taglio netto.
	_shadows = 0 if ArtDirection.is_light_renderer() else with_shadow
	for i: int in mini(count, lights.size()):
		var slot := Slot.new()
		slot.lamp.omni_attenuation = 1.4
		slot.lamp.light_size = 0.12
		slot.lamp.light_specular = SHINE
		slot.lamp.visible = false
		_slots.append(slot)
		add_child(slot.lamp)


## Da chiamare a ogni fotogramma con il punto guardato.
func follow(delta: float, focus: Vector3) -> void:
	_until_look -= delta
	if _until_look <= 0.0:
		_until_look = LOOK_AGAIN
		_choose(focus)
	var free: Array[Slot] = []
	var held: Array[int] = []
	for slot: Slot in _slots:
		if slot.source >= 0 and not slot.source in _wanted:
			slot.share = move_toward(slot.share, 0.0, delta * FADE)
			if slot.share <= 0.0:
				slot.source = -1
		if slot.source < 0:
			free.append(slot)
		else:
			held.append(slot.source)
	for source: int in _wanted:
		if source in held:
			continue
		if free.is_empty():
			break
		_give(free.pop_back() as Slot, source)
	for slot: Slot in _slots:
		_show(slot, delta)


func _choose(focus: Vector3) -> void:
	var away: PackedFloat32Array = []
	for light: Array in _lights:
		away.append((light[0] as Vector3).distance_squared_to(focus))
	var order: Array[int] = []
	order.assign(range(_lights.size()))
	order.sort_custom(func(a: int, b: int) -> bool: return away[a] < away[b])
	_wanted = order.slice(0, _slots.size())


func _give(slot: Slot, source: int) -> void:
	slot.source = source
	slot.share = 0.0
	slot.lamp.position = _lights[source][0]
	slot.lamp.omni_range = _lights[source][1]
	slot.lamp.light_color = _lights[source][2]
	slot.power = _lights[source][3]
	slot.lamp.shadow_opacity = 0.0


func _show(slot: Slot, delta: float) -> void:
	if slot.source in _wanted:
		slot.share = move_toward(slot.share, 1.0, delta * FADE)
	slot.lamp.light_energy = slot.power * slot.share * strength
	slot.lamp.visible = slot.source >= 0 and slot.lamp.light_energy > 0.01
	# Solo le più vicine fanno ombra, e l'ombra arriva sfumando.
	var rank: int = _wanted.find(slot.source)
	var casts: bool = rank >= 0 and rank < _shadows
	slot.lamp.shadow_opacity = move_toward(slot.lamp.shadow_opacity, 1.0 if casts else 0.0, delta * SHADOW_FADE)
	slot.lamp.shadow_enabled = slot.lamp.shadow_opacity > 0.0


func lit_count() -> int:
	return _slots.filter(func(slot: Slot) -> bool: return slot.lamp.visible).size()


func energy_at(place: Vector3) -> float:
	for slot: Slot in _slots:
		if slot.source >= 0 and (_lights[slot.source][0] as Vector3).is_equal_approx(place):
			return slot.lamp.light_energy
	return 0.0


func is_lit(place: Vector3) -> bool:
	return energy_at(place) > 0.01
