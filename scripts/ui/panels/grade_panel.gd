extends PanelContainer
## A grade do confessionário sobre a página do Livro de Tombo (grade de Cardano).
## A página é desenhada em código numa grade quadrada de palavras; os furos da grade
## ficam sobre as palavras marcadas entre colchetes na tradução da página. Girar a grade
## gira os furos: só com a cruz entalhada para cima, como a cruz da página, a frase aparece.
## Por isso a cifra funciona em qualquer idioma: cada tradução marca as próprias palavras.

signal submitted(quarter_turns: int)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Cardan := preload("res://scripts/game/cardan.gd")

const AREA := Vector2(1240, 620)
const HEADER := 120.0
const WOOD := Color(0.24, 0.15, 0.08, 1.0)
const WOOD_EDGE := Color(0.42, 0.28, 0.15, 1.0)

var page_key := ""
var quarter_turns := 0
var grid: Cardan
var _canvas: Control


func setup(new_page_key: String) -> void:
	page_key = new_page_key


func _ready() -> void:
	grid = Cardan.new(tr(page_key))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	add_child(v)
	v.add_child(ThemeFactory.title("A grade sobre a página"))
	_canvas = Control.new()
	_canvas.custom_minimum_size = AREA
	_canvas.draw.connect(_draw_page)
	v.add_child(_canvas)
	v.add_child(ThemeFactory.label("A grade cobre a página do Livro de Tombo. Pelos furos, só algumas palavras aparecem.", 0, ThemeFactory.INK_QUIET))
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	var turn := ThemeFactory.button("Girar a grade", Vector2(300, 96))
	turn.pressed.connect(rotate_grille)
	var read := ThemeFactory.button("Ler pela grade", Vector2(300, 96))
	read.pressed.connect(func(): submitted.emit(quarter_turns))
	actions.add_child(back)
	actions.add_child(turn)
	actions.add_child(read)


func rotate_grille() -> void:
	quarter_turns = (quarter_turns + 1) % 4
	GameState.play("tick")
	_canvas.queue_redraw()


## Palavras visíveis pelos furos agora (usado pelo teste de interface).
func visible_words() -> Array:
	return grid.visible_words(quarter_turns)


func _draw_page() -> void:
	var font := ThemeFactory.FONT_ITALIC
	_canvas.draw_rect(Rect2(Vector2.ZERO, AREA), Color(0.93, 0.88, 0.77))
	_canvas.draw_rect(Rect2(Vector2.ZERO, AREA), Color(0.42, 0.3, 0.18), false, 3.0)
	# A marca do Padre Bento no alto da página: a cruz de duas travessas.
	_draw_lorena(_canvas, Vector2(AREA.x * 0.5, 44.0), 30.0, Color(0.25, 0.15, 0.08))
	var area := Rect2(40, HEADER, AREA.x - 80, AREA.y - HEADER - 30)
	var n: int = grid.size
	var cell := area.size / n
	for i in grid.tokens.size():
		var r: int = i / n
		var c: int = i % n
		var box := Rect2(area.position + Vector2(c, r) * cell, cell)
		var fs := int(minf(cell.y * 0.5, 34))
		var w := font.get_string_size(grid.tokens[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if w > box.size.x * 0.92:
			fs = maxi(int(fs * box.size.x * 0.92 / w), 10)
		_canvas.draw_string(font, Vector2(box.position.x, box.get_center().y + fs * 0.35), grid.tokens[i],
			HORIZONTAL_ALIGNMENT_CENTER, box.size.x, fs, Color(0.2, 0.12, 0.07))
	# A grade de madeira: cobre tudo menos os furos.
	var open: Dictionary = {}
	for h in grid.hole_cells(quarter_turns):
		open[h] = true
	for r in n:
		for c in n:
			if open.has(Vector2i(c, r)):
				_canvas.draw_rect(Rect2(area.position + Vector2(c, r) * cell, cell), WOOD_EDGE, false, 3.0)
				continue
			_canvas.draw_rect(Rect2(area.position + Vector2(c, r) * cell, cell), WOOD)
	_canvas.draw_rect(area.grow(6), WOOD_EDGE, false, 10.0)
	# A cruz entalhada numa borda da grade gira junto com ela.
	var marks := [Vector2(area.get_center().x, area.position.y - 22), Vector2(area.end.x + 22, area.get_center().y),
		Vector2(area.get_center().x, area.end.y + 22), Vector2(area.position.x - 22, area.get_center().y)]
	_canvas.draw_circle(marks[quarter_turns], 22, WOOD)
	_draw_lorena(_canvas, marks[quarter_turns], 14.0, Color(0.93, 0.85, 0.65), quarter_turns * PI * 0.5)


## Cruz de Lorena (duas travessas), girada pelo ângulo dado.
static func _draw_lorena(ci: CanvasItem, c: Vector2, s: float, color: Color, angle: float = 0.0) -> void:
	ci.draw_set_transform(c, angle, Vector2.ONE)
	ci.draw_line(Vector2(0, -s), Vector2(0, s), color, maxf(2.0, s * 0.18))
	ci.draw_line(Vector2(-s * 0.4, -s * 0.55), Vector2(s * 0.4, -s * 0.55), color, maxf(2.0, s * 0.16))
	ci.draw_line(Vector2(-s * 0.6, -s * 0.05), Vector2(s * 0.6, -s * 0.05), color, maxf(2.0, s * 0.16))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
