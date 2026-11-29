extends PanelContainer
## Balança de pratos: o frasco escuro num prato, pesos de latão no outro.
## Só mostra para que lado pende depois de "Soltar o travessão", como uma balança de verdade.

signal submitted(weights: Array)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Art := preload("res://scripts/ui/art.gd")

var weights: Array = [1, 2, 5, 10, 20, 50]
var chosen: Array = []
## -1 frasco desce, 0 equilíbrio, 1 pesos descem. Só muda ao soltar.
var tilt := -1
var _canvas: Control
var _buttons: Dictionary = {}


func setup(available: Array) -> void:
	weights = available


func _ready() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	add_child(row)
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(620, 560)
	frame.clip_contents = true
	row.add_child(frame)
	var tex := Art.load_art("balanca_zoom")
	if tex != null:
		var image := TextureRect.new()
		image.texture = tex
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		frame.add_child(image)
	_canvas = Control.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_scale.bind(tex != null))
	frame.add_child(_canvas)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	v.custom_minimum_size = Vector2(600, 0)
	row.add_child(v)
	v.add_child(ThemeFactory.title("Balança de pratos"))
	v.add_child(ThemeFactory.label("Na base: \"Peso certo, gaveta aberta.\" Toque nos pesos para pô-los no prato.", 0, ThemeFactory.INK_QUIET))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	v.add_child(grid)
	for w in weights:
		var b := ThemeFactory.button(tr("%d g") % w, Vector2(180, 110))
		b.pressed.connect(toggle.bind(w))
		grid.add_child(b)
		_buttons[w] = b
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	var back := ThemeFactory.button("Voltar", Vector2(200, 96))
	back.pressed.connect(closed.emit)
	var release := ThemeFactory.button("Soltar o travessão", Vector2(340, 96))
	release.pressed.connect(release_beam)
	actions.add_child(back)
	actions.add_child(release)


func toggle(w: int) -> void:
	if chosen.has(w):
		chosen.erase(w)
	else:
		chosen.append(w)
	_buttons[w].theme_type_variation = "SelectedButton" if chosen.has(w) else ""
	GameState.play("click")
	_canvas.queue_redraw()


## O painel não sabe o peso do frasco: a regra responde e chama show_result.
func release_beam() -> void:
	submitted.emit(chosen.duplicate())


func show_result(total_diff: int) -> void:
	tilt = clampi(total_diff, -1, 1)
	_canvas.queue_redraw()


func _draw_scale(has_art: bool) -> void:
	var size := _canvas.size
	if not has_art:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("3a2e24"))
	var pivot := Vector2(size.x * 0.5, size.y * 0.3)
	var angle := 0.12 * tilt
	var half := size.x * 0.36
	var left := pivot + Vector2(-half, 0).rotated(angle)
	var right := pivot + Vector2(half, 0).rotated(angle)
	var brass := Color("c9a86a")
	_canvas.draw_line(Vector2(pivot.x, size.y * 0.9), pivot, brass, 10.0)
	_canvas.draw_rect(Rect2(pivot.x - 120, size.y * 0.88, 240, 30), Color("6b4a32"))
	_canvas.draw_line(left, right, brass, 8.0)
	for p in [left, right]:
		_canvas.draw_line(p, p + Vector2(-60, 160), brass, 2.0)
		_canvas.draw_line(p, p + Vector2(60, 160), brass, 2.0)
		_canvas.draw_rect(Rect2(p.x - 80, p.y + 160, 160, 12), brass)
	# Frasco escuro no prato esquerdo.
	_canvas.draw_rect(Rect2(left.x - 28, left.y + 80, 56, 80), Color("1b140f"))
	_canvas.draw_rect(Rect2(left.x - 14, left.y + 62, 28, 20), Color("1b140f"))
	# Pesos no prato direito, empilhados.
	var x := right.x - 70
	for w in chosen:
		var hgt := 18.0 + int(w) * 0.6
		_canvas.draw_rect(Rect2(x, right.y + 160 - hgt, 26, hgt), Color("b08d4f"))
		x += 30
	var font := ThemeFactory.FONT_SEMIBOLD
	var status := "Equilibrada." if tilt == 0 else ("Pende para o frasco." if tilt < 0 else "Pende para os pesos.")
	_canvas.draw_string(font, Vector2(0, size.y - 40), status, HORIZONTAL_ALIGNMENT_CENTER, size.x, 36, ThemeFactory.INK)
