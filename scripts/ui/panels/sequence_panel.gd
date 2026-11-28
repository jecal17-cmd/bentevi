extends PanelContainer
## Sequência de toques curtos e longos (o apito do chefe da estação).
## L = longo, C = curto. Cada toque já soa, para o jogador comparar com o sino.

signal submitted(sequence: Array)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

const MAX_LENGTH := 6

var title_text := ""
var caption := ""
var sequence: Array = []
var _display: Label


func setup(new_title: String, new_caption: String) -> void:
	title_text = new_title
	caption = new_caption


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

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	v.add_child(row)
	var short := ThemeFactory.button("Curto", Vector2(300, 130))
	short.pressed.connect(add.bind("C"))
	var long := ThemeFactory.button("Longo", Vector2(300, 130))
	long.pressed.connect(add.bind("L"))
	row.add_child(short)
	row.add_child(long)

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
	var blow := ThemeFactory.button("Apitar o sinal", Vector2(320, 96))
	blow.pressed.connect(func():
		submitted.emit(sequence.duplicate())
		sequence.clear()
		_update())
	actions.add_child(clear)
	actions.add_child(back)
	actions.add_child(blow)
	_update()


func add(kind: String) -> void:
	if sequence.size() >= MAX_LENGTH:
		return
	sequence.append(kind)
	GameState.play("apito_longo" if kind == "L" else "apito_curto")
	_update()


func _update() -> void:
	# Traço para longo, ponto para curto: o mesmo desenho para quem joga sem som.
	var marks: Array[String] = []
	for k in sequence:
		marks.append("—" if k == "L" else "•")
	_display.text = "  ".join(marks) if not marks.is_empty() else "…"
