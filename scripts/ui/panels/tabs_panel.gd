extends PanelContainer
## Gaveta de abas numeradas (exame de consciência do genuflexório). O jogador baixa
## as abas que quiser, em qualquer ordem: o que conta é o conjunto, não a sequência.
## Ao lado, o cartão que vem com a gaveta (os mandamentos), para não depender de memória.

signal submitted(chosen: Array)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

const PER_ROW := 5

var title_text := ""
var caption := ""
var options: Array = []
## Linhas do cartão, já traduzidas.
var lines: Array = []
var chosen: Array = []
var _buttons: Dictionary = {}


func setup(new_title: String, new_caption: String, new_options: Array, new_lines: Array) -> void:
	title_text = new_title
	caption = new_caption
	options = new_options
	lines = new_lines


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	v.custom_minimum_size = Vector2(1500, 0)
	add_child(v)
	v.add_child(ThemeFactory.title(title_text))

	# O cartão em duas colunas, como papel, para caber com as abas na mesma tela.
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", ThemeFactory.box(ThemeFactory.PAPER, ThemeFactory.LINE, 2, 14))
	v.add_child(card)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	card.add_child(columns)
	var half := ceili(lines.size() / 2.0)
	for c in 2:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		columns.add_child(col)
		for line in lines.slice(c * half, (c + 1) * half):
			var l := ThemeFactory.label(str(line), 30, ThemeFactory.INK_DARK)
			l.add_theme_font_override("font", ThemeFactory.FONT_ITALIC)
			col.add_child(l)
	v.add_child(ThemeFactory.label(caption, 0, ThemeFactory.INK_QUIET))

	var grid := GridContainer.new()
	grid.columns = PER_ROW
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)
	for option in options:
		var b := ThemeFactory.button(str(option), Vector2(200, 112))
		b.add_theme_font_size_override("font_size", 44)
		b.pressed.connect(toggle.bind(str(option)))
		grid.add_child(b)
		_buttons[str(option)] = b

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	var clear := ThemeFactory.button("Levantar todas", Vector2(260, 96))
	clear.pressed.connect(func():
		chosen.clear()
		_update())
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	var open := ThemeFactory.button("Abrir a gaveta", Vector2(300, 96))
	open.pressed.connect(func(): submitted.emit(chosen.duplicate()))
	actions.add_child(clear)
	actions.add_child(back)
	actions.add_child(open)
	_update()


func toggle(option: String) -> void:
	if chosen.has(option):
		chosen.erase(option)
	else:
		chosen.append(option)
	GameState.play("tick")
	_update()


func _update() -> void:
	# Aba baixada fica realçada em creme, como os outros itens escolhidos.
	for option in _buttons:
		_buttons[option].theme_type_variation = "SelectedButton" if chosen.has(option) else ""
