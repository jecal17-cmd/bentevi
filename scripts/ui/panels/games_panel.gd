extends PanelContainer
## "Mais jogos": os outros jogos da Bentevi Apps, em cartões (Content.OTHER_GAMES).

signal closed

const Content := preload("res://scripts/game/content.gd")
const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")

const CARD_WIDTH := 830.0
const ICON := 148.0


func _ready() -> void:
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	add_child(outer)

	# "Voltar" fica no alto, para os seis cartões caberem sem rolar.
	var top := HBoxContainer.new()
	outer.add_child(top)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 0)
	top.add_child(titles)
	titles.add_child(ThemeFactory.title("Mais jogos"))
	titles.add_child(ThemeFactory.label("Outros jogos feitos pela Bentevi Apps.", 30, ThemeFactory.INK_QUIET))
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	top.add_child(back)

	# Com "texto grande" os cartões crescem: rolam em vez de estourar a tela.
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(CARD_WIDTH * 2 + 48, 790)
	outer.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 18)
	scroll.add_child(grid)
	for game in Content.OTHER_GAMES:
		grid.add_child(_card(game))


func _card(game: Dictionary) -> Control:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(CARD_WIDTH, 0)
	frame.size_flags_vertical = Control.SIZE_FILL
	frame.add_theme_stylebox_override("panel", ThemeFactory.box(ThemeFactory.PANEL_RAISED, Color(ThemeFactory.LINE, 0.6), 2, 14))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	frame.add_child(row)
	var icon := TextureRect.new()
	icon.texture = load("res://assets/art/jogos/%s.png" % game["id"])
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size = Vector2(ICON, ICON)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(icon)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texts.add_theme_constant_override("separation", 2)
	row.add_child(texts)
	var game_name := ThemeFactory.title(game["name"], 38)
	game_name.add_theme_font_override("font", ThemeFactory.FONT_SEMIBOLD)
	# Nome próprio: fica igual em todos os idiomas.
	game_name.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	texts.add_child(game_name)
	texts.add_child(ThemeFactory.label(game["status"], 26, ThemeFactory.INK_QUIET))
	texts.add_child(ThemeFactory.label(game["text"], 30))
	if game.has("url"):
		var b := ThemeFactory.button("Ver na Google Play", Vector2(330, 0))
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.pressed.connect(func():
			GameState.play("click")
			OS.shell_open(game["url"]))
		texts.add_child(b)
	return frame
