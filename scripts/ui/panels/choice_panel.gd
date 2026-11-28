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
## Imagem opcional acima da grade (ex.: escaninhos_zoom). Sem arquivo, fica só a grade.
var art_name := ""


func setup(new_title: String, new_caption: String, new_options: Array, new_art: String = "") -> void:
	title_text = new_title
	caption = new_caption
	options = new_options
	art_name = new_art


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	v.custom_minimum_size = Vector2(1100, 0)
	add_child(v)
	v.add_child(ThemeFactory.title(title_text))
	var tex := Art.load_art(art_name) if art_name != "" else null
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
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	v.add_child(grid)
	for option in options:
		var b := ThemeFactory.button(str(option), Vector2(250, 130))
		b.add_theme_font_size_override("font_size", 52)
		b.pressed.connect(chosen.emit.bind(str(option)))
		grid.add_child(b)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(actions)
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	actions.add_child(back)
