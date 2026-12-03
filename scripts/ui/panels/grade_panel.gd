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
const Art := preload("res://scripts/ui/art.gd")

const AREA := Vector2(1240, 620)
const HEADER := 120.0
const MARGIN := 72.0
## Distância do centro da plaquinha da cruz até a borda da grade.
const MARK_OFFSET := 34.0
const MARK_HEIGHT := 60.0
const WOOD := Color(0.24, 0.15, 0.08, 1.0)
const WOOD_EDGE := Color(0.42, 0.28, 0.15, 1.0)

var page_key := ""
var quarter_turns := 0
var grid: Cardan
var _canvas: Control
## Arte da grade (0.7.6): página lisa, madeira da grade e o medalhão com a cruz.
## Os furos dependem das palavras de cada idioma, então a madeira é recortada em código
## célula a célula. Sem a arte, fica o desenho em cores lisas.
var _page_tex: Texture2D
var _wood_tex: Texture2D
var _cross_tex: Texture2D


func setup(new_page_key: String) -> void:
	page_key = new_page_key


func _ready() -> void:
	grid = Cardan.new(tr(page_key))
	_page_tex = Art.load_art("grade_pagina")
	_wood_tex = Art.load_art("grade_madeira")
	_cross_tex = Art.load_art("grade_cruz")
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
	if _page_tex != null:
		_canvas.draw_texture_rect(_page_tex, Rect2(Vector2.ZERO, AREA), false)
	else:
		_canvas.draw_rect(Rect2(Vector2.ZERO, AREA), Color(0.93, 0.88, 0.77))
	_canvas.draw_rect(Rect2(Vector2.ZERO, AREA), Color(0.42, 0.3, 0.18), false, 3.0)
	# A marca do Padre Bento no alto da página: a cruz de duas travessas.
	_draw_lorena(_canvas, Vector2(AREA.x * 0.5, 36.0), 24.0, Color(0.25, 0.15, 0.08))
	# Margem em volta da grade para a plaquinha da cruz caber em qualquer lado, depois de girar.
	var area := Rect2(MARGIN, HEADER, AREA.x - 2 * MARGIN, AREA.y - HEADER - MARGIN)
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
	var frame := area.grow(14)
	for r in n:
		for c in n:
			var box := Rect2(area.position + Vector2(c, r) * cell, cell)
			if open.has(Vector2i(c, r)):
				# Borda do furo: sombra por dentro, como um corte na madeira.
				_canvas.draw_rect(box, Color(0.1, 0.06, 0.03, 0.85), false, 5.0)
				_canvas.draw_rect(box.grow(-4), Color(0.1, 0.06, 0.03, 0.25), false, 3.0)
				continue
			_draw_wood(box, frame)
	# Moldura da grade, do mesmo pedaço de madeira (o grão continua sem emenda).
	for strip in [Rect2(frame.position, Vector2(frame.size.x, area.position.y - frame.position.y)),
			Rect2(Vector2(frame.position.x, area.end.y), Vector2(frame.size.x, frame.end.y - area.end.y)),
			Rect2(Vector2(frame.position.x, area.position.y), Vector2(area.position.x - frame.position.x, area.size.y)),
			Rect2(Vector2(area.end.x, area.position.y), Vector2(frame.end.x - area.end.x, area.size.y))]:
		_draw_wood(strip, frame)
	_canvas.draw_rect(frame, WOOD_EDGE, false, 4.0)
	# A cruz entalhada numa borda da grade gira junto com ela.
	var o := MARK_OFFSET
	var marks := [Vector2(area.get_center().x, area.position.y - o), Vector2(area.end.x + o, area.get_center().y),
		Vector2(area.get_center().x, area.end.y + o), Vector2(area.position.x - o, area.get_center().y)]
	if _cross_tex != null:
		# A plaquinha é mais alta que larga; a base dela encosta na moldura e gira junto.
		var ts := _cross_tex.get_size() * (MARK_HEIGHT / _cross_tex.get_size().y)
		_canvas.draw_set_transform(marks[quarter_turns], quarter_turns * PI * 0.5, Vector2.ONE)
		_canvas.draw_texture_rect(_cross_tex, Rect2(-ts * 0.5, ts), false)
		_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	_canvas.draw_circle(marks[quarter_turns], 22, WOOD)
	_draw_lorena(_canvas, marks[quarter_turns], 14.0, Color(0.93, 0.85, 0.65), quarter_turns * PI * 0.5)


## Um pedaço da grade: com a arte, recorta da textura a parte que cai sob o retângulo
## (a textura cobre a moldura inteira); sem ela, cor lisa.
func _draw_wood(box: Rect2, frame: Rect2) -> void:
	if _wood_tex == null:
		_canvas.draw_rect(box, WOOD)
		return
	var tex_size := _wood_tex.get_size()
	var k := tex_size / frame.size
	var src := Rect2((box.position - frame.position) * k, box.size * k)
	_canvas.draw_texture_rect_region(_wood_tex, box, src)


## Cruz de Lorena (duas travessas), girada pelo ângulo dado.
static func _draw_lorena(ci: CanvasItem, c: Vector2, s: float, color: Color, angle: float = 0.0) -> void:
	ci.draw_set_transform(c, angle, Vector2.ONE)
	ci.draw_line(Vector2(0, -s), Vector2(0, s), color, maxf(2.0, s * 0.18))
	ci.draw_line(Vector2(-s * 0.4, -s * 0.55), Vector2(s * 0.4, -s * 0.55), color, maxf(2.0, s * 0.16))
	ci.draw_line(Vector2(-s * 0.6, -s * 0.05), Vector2(s * 0.6, -s * 0.05), color, maxf(2.0, s * 0.16))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
