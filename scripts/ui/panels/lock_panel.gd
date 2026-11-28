extends PanelContainer
## Cadeado de discos: números (3 ou 4 dígitos) ou símbolos (flores, letras).
## Com símbolos, o código enviado é a lista de símbolos separados por hífen.

signal submitted(code: String)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

var digit_count := 3
var title_text := "Cadeado"
## Vazio = discos de 0 a 9.
var symbols: Array = []
var digits: Array[int] = []
var _labels: Array[Label] = []


func setup(count: int, title_value: String, symbol_list: Array = []) -> void:
	digit_count = count
	title_text = title_value
	symbols = symbol_list


func _ready() -> void:
	digits.resize(digit_count)
	digits.fill(0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 24)
	add_child(v)

	var heading := ThemeFactory.title(title_text)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(heading)

	# Palavras (flores) pedem discos mais largos e letra menor que os algarismos.
	var wide := _longest_symbol() > 1
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	v.add_child(row)
	for i in digit_count:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		var up := ThemeFactory.button("+", Vector2(240 if wide else 130, 96))
		up.pressed.connect(_step.bind(i, 1))
		var digit := ThemeFactory.label(_symbol(0), 52 if wide else 100)
		digit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		digit.custom_minimum_size = Vector2(240 if wide else 130, 120)
		digit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var down := ThemeFactory.button("−", Vector2(240 if wide else 130, 96))
		down.pressed.connect(_step.bind(i, -1))
		col.add_child(up)
		col.add_child(digit)
		col.add_child(down)
		row.add_child(col)
		_labels.append(digit)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 24)
	v.add_child(actions)
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	var open := ThemeFactory.button("Abrir", Vector2(220, 96))
	open.pressed.connect(func(): submitted.emit(code()))
	actions.add_child(back)
	actions.add_child(open)


func code() -> String:
	if symbols.is_empty():
		var s := ""
		for d in digits:
			s += str(d)
		return s
	var parts: Array[String] = []
	for d in digits:
		parts.append(_symbol(d))
	return "-".join(parts)


## Gira o disco até o símbolo pedido (usado pelo teste de interface).
func set_symbol(index: int, symbol: String) -> void:
	var at := symbols.find(symbol) if not symbols.is_empty() else int(symbol)
	digits[index] = maxi(at, 0)
	_labels[index].text = _symbol(digits[index])


func _symbol(i: int) -> String:
	return str(i) if symbols.is_empty() else str(symbols[i])


func _longest_symbol() -> int:
	var n := 1
	for s in symbols:
		n = maxi(n, str(s).length())
	return n


func _step(index: int, delta: int) -> void:
	digits[index] = posmod(digits[index] + delta, 10 if symbols.is_empty() else symbols.size())
	_labels[index].text = _symbol(digits[index])
	GameState.play("tick")
