class_name Good
extends RefCounted
## Una cosa su un banco o in un vassoio: che modello mostrare, che cosa dire e quanto costa. Non sa se si compra, si vende o si sposta.

## Il pezzo di equipaggiamento, se lo è.
var item: GearItem
## Il modello a voxel, per le altre cose («merce/pozione»).
var model: String = ""
## Un posto vuoto: niente modello, solo il segno di che cosa ci andrebbe.
var sign: StringName = &""
## Il nome, come chiave; per un pezzo vale il suo.
var title: String = ""
## Meno di zero: niente cartellino del prezzo.
var price: int = -1
var is_enough: bool = true
## Quanti ce ne sono: si scrive da due in su.
var count: int = 1
## Quanto si guadagna a indossarlo.
var gain: int = 0
var is_sold: bool = false
var is_deal: bool = false
## Il prezzo rispetto a ieri, in percentuale.
var change: int = 0
## Sono monete che si prendono: se il prezzo sale è una buona notizia.
var is_income: bool = false
## Da dove viene: un'offerta, o l'identificativo di un raccolto.
var source: Variant


static func of(from: GearItem, difference: int = 0) -> Good:
	var good := Good.new()
	good.item = from
	good.model = from.model_name()
	good.title = from.name
	good.gain = difference
	return good


static func missing(what: StringName) -> Good:
	var good := Good.new()
	good.sign = what
	return good


## Il colore di un prezzo salito o sceso.
func change_tone() -> Color:
	return WorkshopInterface.GOOD if (change > 0) == is_income else WorkshopInterface.BAD


## Il nome nella lingua di adesso.
func name() -> String:
	return item.title() if item != null else tr(title)


func mesh() -> Mesh:
	var made: VoxelModel = VoxelModel.named(model)
	return made.whole() if made.whole() != null else made.parts.values()[0]


## Come si corica sul panno, visto dall'alto: le armi lunghe in diagonale, il resto di tre quarti.
func pose() -> Basis:
	if item == null:
		# Gli zaini sono fatti per stare sulla schiena: si voltano, così si vedono le tasche.
		var turn: float = 160.0 if model.begins_with("eroe/") else -24.0
		return Basis(Vector3.RIGHT, deg_to_rad(-48.0)) * Basis(Vector3.UP, deg_to_rad(turn))
	if item.type in ItemStudio.LONG:
		return Basis(Vector3.RIGHT, deg_to_rad(-84.0)) * Basis(Vector3.BACK, deg_to_rad(-42.0))
	return Basis(Vector3.RIGHT, deg_to_rad(-62.0)) * Basis(Vector3.UP, deg_to_rad(-20.0))
