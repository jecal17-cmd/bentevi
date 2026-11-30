extends RefCounted
## Os 31 nomes bordados no manto de Celeste, em 4 colunas, coluna por coluna.
## Usado no zoom do manto e na cena do bastidor (1924), para os dois mostrarem
## exatamente os mesmos nomes e as mesmas letras amarelas: a arte vem com o tecido liso.

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

## Linha amarela de bordado: um pouco mais fechada que o acento da interface, para ter
## contraste no linho claro sem precisar de contorno grosso.
const THREAD_YELLOW := Color("d6a026")
const INK := Color(0.2, 0.12, 0.07, 0.92)
## Área lisa do manto na cena bastidor_1924 (e no baú aberto), acima da agulha.
const SCENE_AREA := Rect2(752, 298, 496, 268)


## detailed: no zoom, cada letra amarela ganha contorno fino (o ponto atrás que contorna
## o bordado) e três pontinhos embaixo, para não depender só da cor. Na cena a letra é
## pequena demais para isso.
static func draw(ci: CanvasItem, area: Rect2, names: Array, marks: Array, detailed: bool) -> void:
	var marked := {}
	for m in marks:
		marked[m[0]] = m[1]
	var columns := 4
	var rows := ceili(names.size() / float(columns))
	var cell := Vector2(area.size.x / columns, area.size.y / rows)
	var fs := int(minf(cell.y * 0.66, cell.x * 0.21))
	var font: Font = ThemeFactory.FONT_ITALIC
	var outline := maxi(2, int(fs * 0.06))
	for i in names.size():
		var text: String = names[i]
		var col := int(i / rows)
		var row := i % rows
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var x := area.position.x + cell.x * col + (cell.x - width) * 0.5
		var y := area.position.y + cell.y * (row + 0.5) + fs * 0.35
		for c in text.length():
			var ch := text[c]
			var cw := font.get_char_size(ch.unicode_at(0), fs).x
			if marked.get(i, -1) == c:
				if detailed:
					ci.draw_char_outline(font, Vector2(x, y), ch, fs, outline, Color(INK, 0.75))
				ci.draw_char(font, Vector2(x, y), ch, fs, THREAD_YELLOW)
				if detailed:
					var dash := maxf(cw / 5.0, 2.0)
					for d in 3:
						var dx := x + cw * 0.5 + (d - 1) * dash * 1.6 - dash * 0.5
						ci.draw_line(Vector2(dx, y + fs * 0.2), Vector2(dx + dash, y + fs * 0.2), THREAD_YELLOW, float(outline))
			else:
				ci.draw_char(font, Vector2(x, y), ch, fs, INK)
			x += cw
