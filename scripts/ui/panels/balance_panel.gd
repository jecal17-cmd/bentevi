extends PanelContainer
## Balança de pratos: o frasco escuro num prato, pesos de latão no outro.
## Só mostra para que lado pende depois de "Soltar o travessão", como uma balança de verdade.
##
## Com arte (0.6.4): o fundo balanca_zoom traz a base e a coluna; travessão, prato, frasco
## e pesos são recortes (assets/art/balanca/, folha 6) desenhados por cima. Assim o
## travessão gira no pivô de verdade e os pratos ficam sempre na vertical, presos às pontas.

signal submitted(weights: Array)
signal closed

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Art := preload("res://scripts/ui/art.gd")

## Pontos medidos na arte. Fundo: coordenadas de balanca_zoom em 1920x1080.
const PIVOT := Vector2(960, 233)
## Orelhas do bloco do pivô: redesenhadas por cima do travessão, que passa por dentro delas.
const PIVOT_EARS := Rect2(916, 207, 90, 56)
## Peças: coordenadas dentro de cada PNG recortado.
const BEAM_PIVOT := Vector2(602.5, 48.5)
const BEAM_EYE_X := 572.5
const PAN_RING := Vector2(152, 23)
const PAN_FLOOR := Vector2(152, 500)
const PAN_INNER_WIDTH := 250.0
## Escalas das peças sobre o fundo, tiradas das proporções da balança da cena (balcao_1924).
const BEAM_SCALE := 0.476
const PAN_SCALE := 0.97
const FLASK_SCALE := 0.7
const WEIGHT_SCALE := 0.5
## Inclinação máxima do travessão (rad) e duração do movimento ao soltar.
const MAX_ANGLE := 0.12
const SWING_TIME := 0.7

var weights: Array = [1, 2, 5, 10, 20, 50]
var chosen: Array = []
## -1 frasco desce, 0 equilíbrio, 1 pesos descem. Só muda ao soltar.
var tilt := -1
var _angle := -MAX_ANGLE
var _canvas: Control
var _buttons: Dictionary = {}
var _bg: Texture2D
var _pieces: Dictionary = {}
var _tween: Tween


func setup(available: Array) -> void:
	weights = available


func _ready() -> void:
	_bg = Art.load_art("balanca_zoom")
	_load_pieces()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	add_child(row)
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(620, 560)
	frame.clip_contents = true
	row.add_child(frame)
	if _bg != null:
		var image := TextureRect.new()
		image.texture = _bg
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		frame.add_child(image)
	_canvas = Control.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_scale)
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


func _load_pieces() -> void:
	var names := ["travessao", "prato", "frasco"]
	for w in weights:
		names.append("peso_%d" % w)
	for n in names:
		var tex := Art.load_art("balanca/" + n)
		if tex == null:
			# Sem todas as peças, volta ao desenho em linhas (nada pela metade).
			_pieces.clear()
			return
		_pieces[n] = tex


func has_art() -> bool:
	return _bg != null and not _pieces.is_empty()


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
	if _tween != null:
		_tween.kill()
	# Um balanço curto que passa um pouco do ponto e assenta, como um travessão solto.
	_tween = create_tween()
	_tween.tween_method(_set_angle, _angle, MAX_ANGLE * tilt, SWING_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_canvas.queue_redraw()


func _set_angle(a: float) -> void:
	_angle = a
	_canvas.queue_redraw()


func _draw_scale() -> void:
	if has_art():
		_draw_art()
	else:
		_draw_lines()
	var font := ThemeFactory.FONT_SEMIBOLD
	var size := _canvas.size
	var status := tr("Equilibrada.") if tilt == 0 else tr("Pende para o frasco." if tilt < 0 else "Pende para os pesos.")
	var w := font.get_string_size(status, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 40
	# No alto, acima da coluna: embaixo cobriria a gavetinha de onde sai a chave.
	_canvas.draw_rect(Rect2((size.x - w) * 0.5, 8, w, 50), Color(0.08, 0.05, 0.03, 0.72))
	_canvas.draw_string(font, Vector2(0, 45), status, HORIZONTAL_ALIGNMENT_CENTER, size.x, 34, ThemeFactory.INK)


## Escala e deslocamento do fundo (cobre o quadro, cortando as laterais).
func _k() -> float:
	return maxf(_canvas.size.x / 1920.0, _canvas.size.y / 1080.0)


func _to_canvas(p: Vector2) -> Vector2:
	var k := _k()
	return p * k + (_canvas.size - Vector2(1920, 1080) * k) * 0.5


func _draw_art() -> void:
	var k := _k()
	var pivot := _to_canvas(PIVOT)
	var arm := BEAM_EYE_X * BEAM_SCALE * k
	var eyes := [pivot + Vector2(-arm, 0).rotated(_angle), pivot + Vector2(arm, 0).rotated(_angle)]
	# Pratos primeiro: os ganchos ficam atrás das pontas do travessão.
	var pan: Texture2D = _pieces["prato"]
	var floors: Array = []
	for eye in eyes:
		var top_left: Vector2 = eye - PAN_RING * PAN_SCALE * k + Vector2(0, 6 * k)
		_canvas.draw_texture_rect(pan, Rect2(top_left, pan.get_size() * PAN_SCALE * k), false)
		floors.append(top_left + PAN_FLOOR * PAN_SCALE * k)
	_draw_on_pan(_pieces["frasco"], floors[0], FLASK_SCALE * k)
	_draw_weights(floors[1], k)
	var beam: Texture2D = _pieces["travessao"]
	_canvas.draw_set_transform(pivot, _angle, Vector2.ONE * BEAM_SCALE * k)
	_canvas.draw_texture(beam, -BEAM_PIVOT)
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# O travessão passa por dentro do bloco do pivô: as orelhas do fundo vão por cima.
	var r := _bg.get_size().x / 1920.0
	_canvas.draw_texture_rect_region(_bg, Rect2(_to_canvas(PIVOT_EARS.position), PIVOT_EARS.size * k),
		Rect2(PIVOT_EARS.position * r, PIVOT_EARS.size * r))


func _draw_on_pan(tex: Texture2D, floor_center: Vector2, scale: float) -> void:
	var s := tex.get_size() * scale
	_canvas.draw_texture_rect(tex, Rect2(floor_center - Vector2(s.x * 0.5, s.y), s), false)


## Pesos lado a lado, do menor ao maior; se não couberem no prato, se sobrepõem.
func _draw_weights(floor_center: Vector2, k: float) -> void:
	if chosen.is_empty():
		return
	var sorted := chosen.duplicate()
	sorted.sort()
	var sizes: Array = []
	var total := 0.0
	for w in sorted:
		var sz: Vector2 = _pieces["peso_%d" % w].get_size() * WEIGHT_SCALE * k
		sizes.append(sz)
		total += sz.x
	var room := PAN_INNER_WIDTH * PAN_SCALE * k
	var gap := 4.0 * k
	if sorted.size() > 1 and total + gap * (sorted.size() - 1) > room:
		gap = (room - total) / (sorted.size() - 1)
	var x := floor_center.x - minf(room, total + gap * (sorted.size() - 1)) * 0.5
	for i in sorted.size():
		var sz: Vector2 = sizes[i]
		_canvas.draw_texture_rect(_pieces["peso_%d" % sorted[i]], Rect2(Vector2(x, floor_center.y - sz.y), sz), false)
		x += sz.x + gap


## Sem arte: a balança desenhada em linhas (arte provisória).
func _draw_lines() -> void:
	var size := _canvas.size
	if _bg == null:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("3a2e24"))
	var pivot := Vector2(size.x * 0.5, size.y * 0.3)
	var half := size.x * 0.36
	var left := pivot + Vector2(-half, 0).rotated(_angle)
	var right := pivot + Vector2(half, 0).rotated(_angle)
	var brass := Color("9a8460")
	_canvas.draw_line(Vector2(pivot.x, size.y * 0.9), pivot, brass, 10.0)
	_canvas.draw_rect(Rect2(pivot.x - 120, size.y * 0.88, 240, 30), Color("6b4a32"))
	_canvas.draw_line(left, right, brass, 8.0)
	for p in [left, right]:
		_canvas.draw_line(p, p + Vector2(-60, 160), brass, 2.0)
		_canvas.draw_line(p, p + Vector2(60, 160), brass, 2.0)
		_canvas.draw_rect(Rect2(p.x - 80, p.y + 160, 160, 12), brass)
	_canvas.draw_rect(Rect2(left.x - 28, left.y + 80, 56, 80), Color("1b140f"))
	_canvas.draw_rect(Rect2(left.x - 14, left.y + 62, 28, 20), Color("1b140f"))
	var x := right.x - 70
	for w in chosen:
		var hgt := 18.0 + int(w) * 0.6
		_canvas.draw_rect(Rect2(x, right.y + 160 - hgt, 26, hgt), Color("8a7450"))
		x += 30
