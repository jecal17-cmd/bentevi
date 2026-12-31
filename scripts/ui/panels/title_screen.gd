extends Control
## Menu principal. Usa assets/art/capa.jpg como fundo se existir.

signal chosen(id: String)

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Art := preload("res://scripts/ui/art.gd")
const Content := preload("res://scripts/game/content.gd")

var can_continue := false
var continue_label := "Continuar"


func setup(has_save: bool, where: String) -> void:
	can_continue = has_save
	if where != "":
		continue_label = tr("Continuar · %s") % where


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("1b140f")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var cover := Art.load_art("capa")
	if cover != null:
		var art := TextureRect.new()
		art.texture = cover
		art.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(art)
		# Escurece a metade direita, onde fica o menu, para o texto ler bem.
		var shade := ColorRect.new()
		shade.color = Color(0, 0, 0, 0.45)
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_right", 140)
	margin.add_theme_constant_override("margin_top", 50)
	margin.add_theme_constant_override("margin_bottom", 30)
	add_child(margin)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_SHRINK_END
	v.add_theme_constant_override("separation", 12)
	margin.add_child(v)

	var name_label := ThemeFactory.title("BENTEVI", ThemeFactory.FONT_HERO)
	name_label.add_theme_color_override("font_color", ThemeFactory.ACCENT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_label)
	var tagline := ThemeFactory.title("O pássaro viu tudo", 48)
	tagline.add_theme_font_override("font", ThemeFactory.FONT_ITALIC)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tagline)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 8)
	v.add_child(gap)

	var options: Array = []
	if can_continue:
		options.append([continue_label, "continue"])
	options.append_array([["Novo jogo", "new"], ["Capítulos", "chapters"], ["Configurações", "settings"], ["Créditos", "credits"]])
	if OS.get_name() in ["Windows", "macOS", "Linux"]:
		options.append(["Sair", "quit"])
	for option in options:
		var b := ThemeFactory.button(option[0], Vector2(560, 92))
		b.pressed.connect(chosen.emit.bind(option[1]))
		v.add_child(b)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	# A versão vem do projeto, para o rodapé não ficar desatualizado a cada versão.
	var footer := ThemeFactory.title("v%s · Bentevi Apps" % ProjectSettings.get_setting("application/config/version", ""), 26)
	footer.add_theme_color_override("font_color", ThemeFactory.INK_QUIET)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(footer)
	add_child(_more_games())


## Botão "Mais jogos", embaixo à esquerda: a coluna do menu já ocupa a altura toda.
func _more_games() -> Button:
	var b := ThemeFactory.button("", Vector2(0, 0))
	b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	b.grow_vertical = Control.GROW_DIRECTION_BEGIN
	b.position += Vector2(70, -40)
	b.pressed.connect(chosen.emit.bind("games"))
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	b.add_child(row)
	for game in Content.OTHER_GAMES.slice(0, 5):
		var icon := TextureRect.new()
		icon.texture = load("res://assets/art/jogos/%s.png" % game["id"])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.custom_minimum_size = Vector2(60, 60)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	var text := ThemeFactory.title("Mais jogos", 34)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text)
	row.minimum_size_changed.connect(func(): b.custom_minimum_size.x = row.get_combined_minimum_size().x + 56)
	b.custom_minimum_size.x = row.get_combined_minimum_size().x + 56
	return b
