extends PanelContainer
## Grade de opções (ex.: os escaninhos numerados da bilheteria). Escolher não fecha o
## painel: quem decide é a regra do jogo, que pode responder "vazio" e deixar tentar outro.

signal chosen(option: String)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Art := preload("res://scripts/ui/art.gd")

const COLUMNS := 4

var title_text := ""
var caption := ""
var options: Array = []
## Imagem opcional (ex.: escaninhos_zoom). Com "cells" (um retângulo por opção, em
## coordenadas da arte 1920x1080), toca-se direto na imagem; sem arquivo, fica a grade.
var art_name := ""
var cells: Array = []
var columns := COLUMNS
## Com arte e células: escreve o texto de cada opção no canto da célula (ex.: os números dos
## ganchos do quadro de chapas, que a arte traz lisos).
var show_labels := false


func setup(new_title: String, new_caption: String, new_options: Array, new_art: String = "", new_cells: Array = [], new_columns: int = 0, new_labels: bool = false) -> void:
	show_labels = new_labels
	title_text = new_title
	caption = new_caption
	options = new_options
	art_name = new_art
	cells = new_cells
	if new_columns > 0:
		columns = new_columns


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	v.custom_minimum_size = Vector2(1100, 0)
	add_child(v)
	v.add_child(ThemeFactory.title(title_text))
	var tex := Art.load_art(art_name) if art_name != "" else null
	if tex != null and cells.size() == options.size():
		v.add_child(_art_with_cells(tex))
		if caption != "":
			v.add_child(ThemeFactory.label(caption, 0, ThemeFactory.INK_QUIET))
		_add_back(v)
		return
	if tex != null:
		var image := TextureRect.new()
		image.texture = tex
		image.custom_minimum_size = Vector2(1100, 360)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.clip_contents = true
		v.add_child(image)
	if caption != "":
		v.add_child(ThemeFactory.label(caption, 0, ThemeFactory.INK_QUIET))
	var grid := GridContainer.new()
	grid.columns = columns
	# Rótulos longos (ex.: "Perna com a botina remendada") em letra menor, para a grade
	# caber na tela em qualquer idioma; números e palavras curtas seguem grandes.
	var longest := 0
	for option in options:
		longest = maxi(longest, tr(str(option)).length())
	var font_size := 52 if longest <= 12 else 36
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	v.add_child(grid)
	for option in options:
		var b := ThemeFactory.button(str(option), Vector2(250, 130))
		b.add_theme_font_size_override("font_size", font_size)
		b.pressed.connect(chosen.emit.bind(str(option)))
		grid.add_child(b)
	_add_back(v)


func _add_back(v: VBoxContainer) -> void:
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(actions)
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	actions.add_child(back)


## A imagem inteira (16:9) com um botão invisível sobre cada escaninho. Ao tocar,
## aparece só um contorno creme, como nos objetos da cena.
func _art_with_cells(tex: Texture2D) -> Control:
	var area := Control.new()
	# 1152×648 (60% da arte) deixa título, legenda de duas linhas e "Voltar" dentro dos 1080.
	area.custom_minimum_size = Vector2(1152, 648)
	var image := TextureRect.new()
	image.texture = tex
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_SCALE
	area.add_child(image)
	var k := 1152.0 / 1920.0
	var empty := StyleBoxEmpty.new()
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color(0, 0, 0, 0)
	ring.border_color = ThemeFactory.INK
	ring.set_border_width_all(4)
	ring.set_corner_radius_all(ThemeFactory.RADIUS)
	for i in options.size():
		var r: Rect2 = cells[i]
		var b := Button.new()
		b.flat = true
		b.position = r.position * k
		b.size = r.size * k
		b.tooltip_text = str(options[i])
		for state in ["normal", "disabled"]:
			b.add_theme_stylebox_override(state, empty)
		for state in ["hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, ring)
		b.pressed.connect(chosen.emit.bind(str(options[i])))
		area.add_child(b)
		if show_labels:
			var l := Label.new()
			l.text = str(options[i])
			l.position = r.position * k + Vector2(4, 4)
			l.add_theme_font_override("font", ThemeFactory.FONT_SEMIBOLD)
			l.add_theme_font_size_override("font_size", 24)
			l.add_theme_color_override("font_color", ThemeFactory.INK)
			l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03, 0.9))
			l.add_theme_constant_override("outline_size", 8)
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			area.add_child(l)
	return area
