extends RefCounted
## Grade de Cardano do Capítulo 4, sem interface (para o painel e para os testes).
## A página vira uma grade quadrada de palavras; as marcadas com [ ] ficam sob os furos
## quando a cruz da grade está para cima. Girar a grade gira os furos no quadrado.

var tokens: Array = []
## Índice (na ordem de leitura) de cada palavra sob um furo, com a cruz para cima.
var holes: Array = []
var size := 1


func _init(text: String = "") -> void:
	parse(text)


## Palavras separadas por espaço; as marcadas com [ ] são os furos.
func parse(text: String) -> void:
	tokens.clear()
	holes.clear()
	for raw in text.split(" ", false):
		var word := str(raw)
		if word.contains("["):
			holes.append(tokens.size())
			word = word.replace("[", "").replace("]", "")
		tokens.append(word)
	size = maxi(1, ceili(sqrt(tokens.size())))


## Célula (coluna, linha) de cada furo depois de k quartos de volta no sentido horário.
func hole_cells(k: int) -> Array:
	var result: Array = []
	for i in holes:
		var r: int = i / size
		var c: int = i % size
		for _t in posmod(k, 4):
			var nr := c
			c = size - 1 - r
			r = nr
		result.append(Vector2i(c, r))
	return result


## Palavras que aparecem pelos furos, na ordem de leitura.
func visible_words(k: int) -> Array:
	var cells := hole_cells(k)
	cells.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	var words: Array = []
	for cell in cells:
		var i: int = cell.y * size + cell.x
		if i < tokens.size():
			words.append(tokens[i])
	return words
