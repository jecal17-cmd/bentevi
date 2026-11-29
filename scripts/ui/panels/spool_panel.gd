extends PanelContainer
## Caixa de carretéis: um carretel em cada encaixe da tampa, da esquerda para a direita.
## Os botões mostram o nome da cor (as etiquetas), porque em sépia as cores não se distinguem.

signal submitted(order: Array)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Cap3 := preload("res://scripts/game/logic_cap3.gd")

## Desenhos entalhados sobre cada encaixe.
var slots: Array = []
var spools: Array = []
var chosen: Array = []
var _slot_labels: Array[Label] = []


func setup(slot_names: Array, spool_names: Array) -> void:
	slots = slot_names
	spools = spool_names


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	v.custom_minimum_size = Vector2(1300, 0)
	add_child(v)
	v.add_child(ThemeFactory.title("Caixa de carretéis"))
	v.add_child(ThemeFactory.label("Encaixe um carretel sob cada desenho da tampa, da esquerda para a direita.", 0, ThemeFactory.INK_QUIET))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	for motif in slots:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 6)
		var head := ThemeFactory.label(str(motif), 40)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.autowrap_mode = TextServer.AUTOWRAP_OFF
		head.custom_minimum_size = Vector2(230, 0)
		var slot := ThemeFactory.label("", 36, ThemeFactory.INK_QUIET)
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot.autowrap_mode = TextServer.AUTOWRAP_OFF
		slot.custom_minimum_size = Vector2(230, 70)
		slot.add_theme_font_override("font", ThemeFactory.FONT_ITALIC)
		col.add_child(head)
		col.add_child(slot)
		row.add_child(col)
		_slot_labels.append(slot)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)
	for s in spools:
		# Traduz antes de pôr a maiúscula: "Linha preta" não é chave de tradução, "linha preta" é.
		var label := tr(Cap3.thread_name(str(s)))
		var b := ThemeFactory.button(label[0].to_upper() + label.substr(1), Vector2(310, 100))
		b.pressed.connect(add.bind(str(s)))
		grid.add_child(b)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	var clear := ThemeFactory.button("Tirar todos", Vector2(240, 96))
	clear.pressed.connect(func():
		chosen.clear()
		_update())
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	var fit := ThemeFactory.button("Fechar a tampa", Vector2(300, 96))
	fit.pressed.connect(func(): submitted.emit(chosen.duplicate()))
	actions.add_child(clear)
	actions.add_child(back)
	actions.add_child(fit)
	_update()


func add(spool: String) -> void:
	if chosen.size() >= slots.size() or chosen.has(spool):
		return
	chosen.append(spool)
	GameState.play("click")
	_update()


func _update() -> void:
	for i in _slot_labels.size():
		_slot_labels[i].text = _slot_text(chosen[i]) if i < chosen.size() else "—"


# Em português, "preta"/"amarela" concordam com "linha"; nos outros idiomas, o nome da cor basta.
func _slot_text(color: String) -> String:
	if TranslationServer.get_locale().begins_with("pt"):
		return Cap3.thread_name(color).trim_prefix("linha ")
	return tr(color)
