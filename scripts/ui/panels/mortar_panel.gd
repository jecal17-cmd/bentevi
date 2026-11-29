extends PanelContainer
## Almofariz: escolher as ervas do armário na ordem e a dose em colheres.

signal submitted(herbs: Array, spoons: int)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

const MAX_HERBS := 4

## Nomes em latim, como nas etiquetas do armário.
var herbs: Array = []
var chosen: Array = []
var spoons := 1
var _display: Label
var _spoons_label: Label


func setup(herb_names: Array) -> void:
	herbs = herb_names


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	v.custom_minimum_size = Vector2(1300, 0)
	add_child(v)
	v.add_child(ThemeFactory.title("Almofariz"))
	v.add_child(ThemeFactory.label("Tire as ervas das gavetinhas, na ordem em que vão ao pilão.", 0, ThemeFactory.INK_QUIET))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)
	for h in herbs:
		var b := ThemeFactory.button(str(h), Vector2(310, 100))
		# Nomes em latim: iguais em todos os idiomas ("Valeriana" não pode virar "Valerian").
		b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		b.add_theme_font_override("font", ThemeFactory.FONT_ITALIC)
		b.pressed.connect(add.bind(str(h)))
		grid.add_child(b)
	_display = ThemeFactory.label("", 40)
	_display.custom_minimum_size = Vector2(0, 70)
	v.add_child(_display)

	var dose := HBoxContainer.new()
	dose.add_theme_constant_override("separation", 16)
	v.add_child(dose)
	var dose_label := ThemeFactory.label("Colheres de chá:")
	# Dentro de uma linha, o texto não pode quebrar letra a letra.
	dose_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	dose_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dose.add_child(dose_label)
	var minus := ThemeFactory.button("−", Vector2(110, 96))
	minus.pressed.connect(func(): set_spoons(spoons - 1))
	_spoons_label = ThemeFactory.label("", 60)
	_spoons_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_spoons_label.custom_minimum_size = Vector2(80, 0)
	_spoons_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var plus := ThemeFactory.button("+", Vector2(110, 96))
	plus.pressed.connect(func(): set_spoons(spoons + 1))
	dose.add_child(minus)
	dose.add_child(_spoons_label)
	dose.add_child(plus)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	var clear := ThemeFactory.button("Esvaziar", Vector2(220, 96))
	clear.pressed.connect(func():
		chosen.clear()
		_update())
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	var grind := ThemeFactory.button("Moer e servir", Vector2(300, 96))
	grind.pressed.connect(func(): submitted.emit(chosen.duplicate(), spoons))
	actions.add_child(clear)
	actions.add_child(back)
	actions.add_child(grind)
	_update()


func add(herb: String) -> void:
	if chosen.size() >= MAX_HERBS or chosen.has(herb):
		return
	chosen.append(herb)
	GameState.play("click")
	_update()


func set_spoons(value: int) -> void:
	spoons = clampi(value, 1, 6)
	GameState.play("tick")
	_update()


func _update() -> void:
	_display.text = tr("No pilão: %s") % (" → ".join(chosen) if not chosen.is_empty() else tr("nada ainda"))
	_spoons_label.text = str(spoons)
