class_name BlockLetters
extends Node3D
## Una parola fatta di cubetti di legno in piedi, come quelli con cui si impara a leggere.

const ROWS: int = 7
## Una riga per piano, dall'alto. Sono stringhe perché una costante con dentro degli array compatti fa cadere il motore (4.8).
const GLYPHS: Dictionary[String, String] = {
	"V": "#...#/#...#/#...#/#...#/.#.#./.#.#./..#..",
	"O": ".###./#...#/#...#/#...#/#...#/#...#/.###.",
	"X": "#...#/#...#/.#.#./..#../.#.#./#...#/#...#",
	"E": "#####/#..../#..../####./#..../#..../#####",
	"L": "#..../#..../#..../#..../#..../#..../#####",
	"I": "###/.#./.#./.#./.#./.#./###",
	"A": ".###./#...#/#...#/#####/#...#/#...#/#...#",
}

## Quanto è larga la parola, in metri.
var width: float = 0.0


## [param side] è il lato di un cubetto, in metri.
func _init(word: String, side: float) -> void:
	var spots: PackedVector3Array = []
	var column: int = 0
	for letter: String in word:
		var rows: PackedStringArray = GLYPHS[letter].split("/")
		for y: int in ROWS:
			for x: int in rows[y].length():
				if rows[y][x] == "#":
					spots.append(Vector3(column + x + 0.5, ROWS - y - 0.5, 0.0) * side)
		column += rows[0].length() + 1
	width = (column - 1) * side
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	# Un filo di luce fra un cubetto e l'altro: si deve vedere che sono pezzi.
	many.mesh = WorkshopCraft.chamfered(Vector3(side * 0.985, side * 0.985, side * 1.7), side * 0.09)
	many.instance_count = spots.size()
	for i: int in spots.size():
		many.set_instance_transform(i, Transform3D(Basis.IDENTITY, spots[i]))
	var node := MultiMeshInstance3D.new()
	node.multimesh = many
	node.material_override = WorkshopCraft.wood(Color("f0d3a0"), Color("cf9f60"), Vector3.UP)
	add_child(node)
