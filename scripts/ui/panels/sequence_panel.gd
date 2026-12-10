extends PanelContainer
## Sequência de toques: por padrão, curtos e longos (o apito do chefe da estação,
## L = longo, C = curto); com "buttons", qualquer conjunto (os três sinos da capela).
## Cada toque já soa, para o jogador comparar com o que ouviu ou calculou.

signal submitted(sequence: Array)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

const APITO_BUTTONS := [["Curto", "C", "apito_curto"], ["Longo", "L", "apito_longo"]]

var title_text := ""
var caption := ""
var sequence: Array = []
## [rótulo, valor enviado, som] de cada botão.
var buttons: Array = APITO_BUTTONS
var submit_text := "Apitar o sinal"
var max_length := 6
var _display: Label


func setup(new_title: String, new_caption: String, new_buttons: Array = [], new_submit: String = "", new_max: int = 0) -> void:
	title_text = new_title
	caption = new_caption
	if not new_buttons.is_empty():
		buttons = new_buttons
	if new_submit != "":
		submit_text = new_submit
	if new_max > 0:
		max_length = new_max


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	v.custom_minimum_size = Vector2(1100, 0)
	add_child(v)
	v.add_child(ThemeFactory.title(title_text))
	v.add_child(ThemeFactory.label(caption, 0, ThemeFactory.INK_QUIET))
	_display = ThemeFactory.label("", 72)
	_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_display.custom_minimum_size = Vector2(0, 110)
	v.add_child(_display)

	# Até 4 botões numa linha; mais que isso (lamparina: 6) em grade de 3, para caber.
	var row := GridContainer.new()
	row.columns = buttons.size() if buttons.size() <= 4 else 3
	row.add_theme_constant_override("h_separation", 24)
	row.add_theme_constant_override("v_separation", 18)
	var center := CenterContainer.new()
	center.add_child(row)
	v.add_child(center)
	for spec in buttons:
		var b := ThemeFactory.button(spec[0], Vector2(300, 110 if buttons.size() > 4 else 130))
		b.pressed.connect(add.bind(spec[1]))
		row.add_child(b)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	var clear := ThemeFactory.button("Apagar", Vector2(220, 96))
	clear.pressed.connect(func():
		sequence.clear()
		_update())
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	var blow := ThemeFactory.button(submit_text, Vector2(320, 96))
	blow.pressed.connect(func():
		submitted.emit(sequence.duplicate())
		sequence.clear()
		_update())
	actions.add_child(clear)
	actions.add_child(back)
	actions.add_child(blow)
	_update()


func add(kind: String) -> void:
	if sequence.size() >= max_length:
		return
	sequence.append(kind)
	for spec in buttons:
		if spec[1] == kind:
			GameState.play(spec[2])
	_update()


## O texto do botão que gerou o valor (na lamparina o valor é um id, "carb_baixo").
func _label_for(value) -> String:
	for spec in buttons:
		if spec[1] == value:
			return str(spec[0])
	return str(value)


func _update() -> void:
	# Traço para longo, ponto para curto: o mesmo desenho para quem joga sem som.
	# Nos sinos, o nome de cada um, para não depender de ouvir a diferença.
	var marks: Array[String] = []
	for k in sequence:
		if buttons == APITO_BUTTONS:
			marks.append("—" if k == "L" else "•")
		else:
			marks.append(tr(_label_for(k)))
	_display.text = ("  " if buttons == APITO_BUTTONS else " · ").join(marks) if not marks.is_empty() else "…"
	if buttons != APITO_BUTTONS:
		_display.add_theme_font_size_override("font_size", 44 if _display.text.length() <= 40 else 32)
		_display.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
