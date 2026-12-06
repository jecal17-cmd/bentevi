extends PanelContainer
## Detalhe ampliado. Mostra a arte (ou um recorte dela) e, por cima, o que precisa
## ser legível ou mudar com o estado, desenhado em código: a fita da coroa, os
## encaixes do caixão, o número espelhado, os cinco relógios e o manto dos nomes.
## params: art, region (Rect2), caption, clock [h, m], overlay, data, action {label, id}

signal closed
signal action(id: String)

const SceneArt := preload("res://scripts/ui/scene_art.gd")
const Hotspots := preload("res://scripts/game/hotspots.gd")
const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const ClockFace := preload("res://scripts/ui/clock_face.gd")
const Art := preload("res://scripts/ui/art.gd")

const VIEW_SIZE := Vector2(1100, 620)
## Linha central da fita em coroa_zoom (coordenadas da imagem 1920x1080), curva cúbica.
const RIBBON_CURVE := [Vector2(625, 694), Vector2(830, 694), Vector2(1120, 542), Vector2(1325, 542)]
const COFFIN_SLOTS := [Vector2(676, 690), Vector2(962, 690), Vector2(1248, 690)]
const COFFIN_SLOT_DIAMETER := 198.0
## Nomes das plaquinhas da parede, na ordem de Hotspots.WALL_CLOCKS.
const CLOCK_NAMES := ["Joaquim", "Ester", "Augusto", "Celeste", "L."]
## Área lisa do tecido em manto_zoom (1920x1080) onde os nomes são bordados em código.
const MANTLE_AREA := Rect2(290, 190, 1340, 600)
const MantleNames := preload("res://scripts/ui/mantle_names.gd")

var params: Dictionary = {}
## Ícones das medalhas carregados antes do primeiro desenho (carregar dentro do
## draw deixava um quadrado branco no lugar da imagem no renderizador de compatibilidade).
var _medal_icons: Dictionary = {}
var _canvas: Control


func setup(new_params: Dictionary) -> void:
	params = new_params


func _ready() -> void:
	if params.get("overlay", "") == "slots":
		for key in ["torre", "muleta", "sol"]:
			_medal_icons[key] = Art.load_art("items/medalha_" + key)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	add_child(v)

	var frame := Control.new()
	frame.custom_minimum_size = VIEW_SIZE
	frame.clip_contents = true
	v.add_child(frame)
	var tex := _texture()
	if tex != null:
		var image := TextureRect.new()
		image.texture = tex
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if params.get("overlay", "") == "mirror" else TextureRect.STRETCH_KEEP_ASPECT_COVERED
		frame.add_child(image)
	_canvas = Control.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.draw.connect(_draw_canvas.bind(tex != null))
	frame.add_child(_canvas)

	var text := ThemeFactory.label(params.get("caption", ""))
	text.custom_minimum_size = Vector2(VIEW_SIZE.x, 0)
	v.add_child(text)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	if params.has("action"):
		var act: Dictionary = params["action"]
		var b := ThemeFactory.button(act["label"], Vector2(320, 96))
		b.pressed.connect(func(): action.emit(act["id"]))
		actions.add_child(b)
	var back := ThemeFactory.button("Voltar", Vector2(220, 96))
	back.pressed.connect(closed.emit)
	actions.add_child(back)


func _texture() -> Texture2D:
	var art_name: String = params.get("art", "")
	if art_name == "":
		return null
	var tex := Art.load_art(art_name)
	# Sem a arte do zoom, um recorte da cena serve de reserva (params.fallback: art + region).
	if tex == null and params.has("fallback"):
		var fb: Dictionary = params["fallback"]
		tex = Art.load_art(fb["art"])
		if tex != null:
			var crop := AtlasTexture.new()
			crop.atlas = tex
			crop.region = fb["region"]
			return crop
	if tex == null or not params.has("region"):
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = params["region"]
	return atlas


func _draw_canvas(has_art: bool) -> void:
	var size := _canvas.size
	var overlay: String = params.get("overlay", "")
	if not has_art:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("3a2e24"))
		if params.has("clock"):
			var t: Array = params["clock"]
			ClockFace.draw_clock(_canvas, size * 0.5, size.y * 0.42, t[0], t[1], Color("d9c8a6"))
	match overlay:
		"ribbon":
			_draw_ribbon(size, has_art)
		"slots":
			_draw_slots(size, has_art)
		"mirror":
			_draw_mirror(size, has_art)
		"paper":
			_draw_paper(size, has_art)
		"mantle":
			_draw_mantle(size, has_art)
		"ropes":
			_draw_ropes(size, has_art)
		"wall":
			if has_art:
				_draw_wall_clocks()
			else:
				_draw_clocks(size)


func _draw_ribbon(size: Vector2, has_art: bool) -> void:
	var font := ThemeFactory.FONT_ITALIC
	if not has_art:
		for i in 14:
			var a := TAU * i / 14.0
			_canvas.draw_circle(size * 0.5 + Vector2(cos(a), sin(a)) * 220, 48, Color("d9cfb8", 0.8))
		if params.has("action"):
			_canvas.draw_circle(size * 0.5 + Vector2(150, -120), 26, Color("c0c4c8"))
	if has_art:
		# Desde a 0.5.2 o texto vem pintado na fita (coroa_zoom); escrever por cima duplicaria.
		return
	var band := Rect2(0, size.y * 0.62, size.x, 90)
	_canvas.draw_rect(band, Color(0.94, 0.9, 0.8, 0.88))
	_canvas.draw_string(font, Vector2(0, band.get_center().y + 16), tr("Saudades eternas — Ester, Augusto e Celeste"),
		HORIZONTAL_ALIGNMENT_CENTER, size.x, 46, ThemeFactory.INK_DARK)


func _draw_slots(size: Vector2, has_art: bool) -> void:
	var data: Dictionary = params.get("data", {})
	var keys := ["torre", "muleta", "sol"]
	if has_art:
		# Os encaixes vazios estão na arte; desenhamos só as medalhas já colocadas.
		for i in 3:
			if not data.get(keys[i], false):
				continue
			# Mesma imagem da medalha do inventário, só o disco (sem a argola), do tamanho
			# exato da abertura de latão. Centros e diâmetro medidos em caixao_zoom (1920x1080).
			var icon: Texture2D = _medal_icons.get(keys[i])
			var c := _art_point(COFFIN_SLOTS[i])
			var d := COFFIN_SLOT_DIAMETER * _art_scale()
			if icon != null:
				var s := icon.get_size()
				var disc := Rect2(0, maxf(0.0, s.y - s.x), s.x, minf(s.x, s.y))
				_canvas.draw_texture_rect_region(icon, Rect2(c - Vector2(d, d) * 0.5, Vector2(d, d)), disc)
			else:
				_canvas.draw_circle(c, d * 0.48, Color(0.76, 0.78, 0.8))
				_draw_symbol(keys[i], c, Color("2b221b"))
		return
	_canvas.draw_rect(Rect2(size.x * 0.1, size.y * 0.3, size.x * 0.8, size.y * 0.4), Color("8a6a3a"))
	for i in 3:
		var c := Vector2(size.x * (0.27 + 0.23 * i), size.y * 0.5)
		var filled: bool = data.get(keys[i], false)
		_canvas.draw_circle(c, 70, Color(0.75, 0.77, 0.8, 0.95) if filled else Color(0.08, 0.05, 0.03, 0.85))
		_canvas.draw_arc(c, 70, 0, TAU, 48, Color("c9a86a"), 5.0)
		_draw_symbol(keys[i], c, Color("2b221b") if filled else Color(0.79, 0.66, 0.42, 0.7))


func _draw_symbol(kind: String, c: Vector2, color: Color) -> void:
	match kind:
		"torre":
			_canvas.draw_rect(Rect2(c.x - 16, c.y - 30, 32, 60), color)
			for x in [-16, -2, 12]:
				_canvas.draw_rect(Rect2(c.x + x, c.y - 42, 6, 12), color)
		"muleta":
			_canvas.draw_line(c + Vector2(0, -32), c + Vector2(0, 36), color, 7.0)
			_canvas.draw_line(c + Vector2(-20, -32), c + Vector2(20, -32), color, 7.0)
		"sol":
			_canvas.draw_circle(c + Vector2(0, 10), 18, color)
			for i in 7:
				var a := PI + PI * i / 6.0
				_canvas.draw_line(c + Vector2(0, 10) + Vector2(cos(a), sin(a)) * 26, c + Vector2(0, 10) + Vector2(cos(a), sin(a)) * 40, color, 4.0)


func _draw_mirror(size: Vector2, has_art: bool) -> void:
	# Área ocupada pelo vidro (a arte entra centralizada, sem corte).
	var glass := Rect2(Vector2.ZERO, size)
	if has_art:
		var r: Rect2 = params.get("region", Rect2(0, 0, 3, 4))
		var w := size.y * r.size.x / r.size.y
		glass = Rect2((size.x - w) * 0.5, 0, w, size.y)
	else:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("b8a888"))
		_canvas.draw_rect(Rect2(0, 0, size.x * 0.22, size.y), Color("6b4a32"))
	# Os números aparecem espelhados: o jogador precisa lê-los ao contrário.
	var font := ThemeFactory.FONT_SEMIBOLD
	var font_size := 150 if glass.size.x > 700 else 110
	_canvas.draw_set_transform(Vector2(glass.get_center().x, size.y * 0.42), 0.0, Vector2(-1, 1))
	_canvas.draw_string(font, Vector2(-200, 40), "1408", HORIZONTAL_ALIGNMENT_CENTER, 400, font_size, Color(0.97, 0.96, 0.92, 0.85))
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# A barra de um vestido claro, refletida no canto do vidro.
	var x0 := glass.end.x - glass.size.x * 0.3
	var hem := PackedVector2Array([Vector2(x0, size.y * 0.8), Vector2(x0 + glass.size.x * 0.2, size.y * 0.8),
		Vector2(x0 + glass.size.x * 0.26, size.y), Vector2(x0 - glass.size.x * 0.04, size.y)])
	_canvas.draw_colored_polygon(hem, Color(0.95, 0.93, 0.88, 0.8))


## Texto que precisa ser lido (rótulo, livro, herbário). Com arte e "rects" (áreas
## vazias da imagem, em coordenadas 1920x1080), escreve direto no papel pintado;
## sem arte, num cartão por cima. O texto fica no código para ser legível e traduzível.
func _draw_paper(size: Vector2, has_art: bool) -> void:
	var data: Dictionary = params.get("data", {})
	var lines: Array = data.get("lines", [])
	if has_art and data.get("painted", false):
		return
	if has_art and data.has("rects"):
		var ink := Color(0.93, 0.87, 0.74, 0.95) if data.get("ink", "") == "light" else Color(0.2, 0.12, 0.07, 0.92)
		if data.has("rules"):
			_draw_ruled_on_art(data.get("art_lines", lines), data["rects"][0], data["rules"], data.get("max_size", 46), ink)
		elif data.get("wrap", false):
			_draw_wrapped_on_art(data.get("art_lines", lines), data["rects"], data.get("max_size", 46), ink, data.get("angle", 0.0), data.get("angles", []))
		else:
			_draw_on_art(data.get("art_lines", lines), data["rects"], data.get("max_size", 46), ink)
		return
	var columns: int = data.get("columns", 1)
	var rows := ceili(lines.size() / float(columns))
	var font := ThemeFactory.FONT_ITALIC
	var fs := 40 if columns == 1 else 34
	var line_h := fs * 1.35
	var card := Rect2(Vector2.ZERO, Vector2(size.x * (0.6 if columns == 1 else 0.92), rows * line_h + 60))
	card.position = (size - card.size) * 0.5
	_canvas.draw_rect(card, Color(0.94, 0.89, 0.78, 0.94))
	_canvas.draw_rect(card, Color(0.42, 0.3, 0.18, 0.8), false, 3.0)
	var col_w := (card.size.x - 40) / columns
	for i in lines.size():
		var c := int(i / rows)
		var r := i % rows
		var pos := Vector2(card.position.x + 20 + c * col_w, card.position.y + 30 + (r + 0.75) * line_h)
		_canvas.draw_string(font, pos, tr(str(lines[i])), HORIZONTAL_ALIGNMENT_CENTER if columns == 1 else HORIZONTAL_ALIGNMENT_LEFT,
			col_w, fs, ThemeFactory.INK_DARK)


## Manto dos 31 nomes (MantleNames, o mesmo desenho da cena). Com arte, o tecido vem
## liso em MANTLE_AREA.
func _draw_mantle(size: Vector2, has_art: bool) -> void:
	var data: Dictionary = params.get("data", {})
	var area := Rect2(_art_point(MANTLE_AREA.position), MANTLE_AREA.size * _art_scale()) if has_art else Rect2(Vector2(40, 30), size - Vector2(80, 60))
	if not has_art:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("d8ccb2"))
		_canvas.draw_rect(area.grow(10), Color(0.35, 0.25, 0.15, 0.7), false, 4.0)
	MantleNames.draw(_canvas, area, data.get("names", []), data.get("marks", []), true)


## Viga do campanário: as três cordas sobem e se cruzam até os sinos. As cordas são
## sempre desenhadas em código (a arte traz só a viga e os sinos), para o caminho de
## cada uma ser exato. Ponta da esquerda → grande, do meio → pequeno, da direita → médio.
const ROPE_BELLS := [[0.27, 0.55], [0.5, 0.75], [0.73, 0.38]]
const ROPE_ENDS := [[0.27, 0.5], [0.5, 0.73], [0.73, 0.27]]
## Badalo de cada sino em viga_zoom (x, y relativos), na ordem das pontas de baixo
## (esquerda, meio, direita). Na arte da 0.7.2 os sinos vão do grande (esquerda) ao
## pequeno (direita), como na cena; a corda da esquerda sobe reta e as outras duas se cruzam.
const ROPE_ENDS_ART := [[0.305, 0.452], [0.754, 0.372], [0.567, 0.403]]


func _draw_ropes(size: Vector2, has_art: bool) -> void:
	var beam_y := size.y * 0.42
	if not has_art:
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color("2e241b"))
		_canvas.draw_rect(Rect2(0, beam_y - 22, size.x, 44), Color("5a4430"))
		# Sinos: x e raio (tamanho) — o grande no meio, o médio à esquerda, o pequeno à direita.
		for b in ROPE_BELLS:
			var c := Vector2(size.x * b[0], size.y * 0.16)
			var r: float = size.y * 0.16 * b[1]
			_canvas.draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.55, -r * 0.7), c + Vector2(r * 0.55, -r * 0.7),
				c + Vector2(r, r * 0.6), c + Vector2(-r, r * 0.6)]), Color("8c7350"))
			_canvas.draw_circle(c + Vector2(0, r * 0.75), r * 0.14, Color("6b5236"))
	var rope := Color(0.86, 0.78, 0.6)
	if has_art:
		beam_y = size.y * 0.6  # meio da viga pintada
	for ri in ROPE_ENDS.size():
		var pair: Array = ROPE_ENDS[ri]
		var start := Vector2(size.x * pair[0], size.y * 0.97)
		var end := Vector2(size.x * ROPE_ENDS_ART[ri][0], size.y * ROPE_ENDS_ART[ri][1]) if has_art else Vector2(size.x * pair[1], size.y * 0.24)
		var c1 := Vector2(start.x, beam_y + size.y * 0.25)
		var c2 := Vector2(end.x, beam_y - size.y * 0.05)
		var points := PackedVector2Array()
		for i in 41:
			var t := i / 40.0
			var u := 1.0 - t
			points.append(start * u * u * u + c1 * 3.0 * u * u * t + c2 * 3.0 * u * t * t + end * t * t * t)
		_canvas.draw_polyline(points, Color(0.1, 0.07, 0.04), 13.0)
		_canvas.draw_polyline(points, rope, 8.0)
	var font := ThemeFactory.FONT_SEMIBOLD
	var labels := [tr("Esquerda"), tr("Meio"), tr("Direita")]
	for i in 3:
		# Contorno escuro: sobre a arte, o rótulo cruza a corda e a madeira clara.
		var at := Vector2(size.x * ROPE_ENDS[i][0] - 140, size.y * 0.97 - 12)
		_canvas.draw_string_outline(font, at, labels[i], HORIZONTAL_ALIGNMENT_CENTER, 280, 30, 8, Color(0.08, 0.05, 0.03, 0.9))
		_canvas.draw_string(font, at, labels[i], HORIZONTAL_ALIGNMENT_CENTER, 280, 30, ThemeFactory.INK)


func _draw_on_art(lines: Array, rects: Array, max_size: int, ink: Color) -> void:
	var k := _art_scale()
	var per := ceili(lines.size() / float(rects.size()))
	for ri in rects.size():
		var r: Rect2 = rects[ri]
		var sub := lines.slice(ri * per, (ri + 1) * per)
		if sub.is_empty():
			continue
		var top := _art_point(r.position)
		var w := r.size.x * k
		var line_h := r.size.y * k / sub.size()
		var fs := int(minf(line_h * 0.72, max_size * k))
		for i in sub.size():
			var text := tr(str(sub[i]))
			# Traduções podem ser mais longas que o português: encolhe a letra para caber na etiqueta.
			var line_fs := fs
			var text_w := ThemeFactory.FONT_ITALIC.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if text_w > w * 0.94:
				line_fs = maxi(int(fs * w * 0.94 / text_w), 10)
			var y := top.y + line_h * (i + 0.5) + line_fs * 0.35
			_canvas.draw_string(ThemeFactory.FONT_ITALIC, Vector2(top.x, y), text, HORIZONTAL_ALIGNMENT_CENTER, w, line_fs, ink)


## Como _draw_on_art, mas para papéis estreitos ou tortos (bilhete, faixa da tábua): cada
## frase quebra em quantas linhas precisar, e a letra diminui até tudo caber no retângulo.
## Encolher sem quebrar deixava a letra ilegível no celular.
## angle (graus), ou angles (um por retângulo): para papel torto na arte, o texto gira em
## torno do centro do retângulo e acompanha as linhas pautadas.
func _draw_wrapped_on_art(lines: Array, rects: Array, max_size: int, ink: Color, angle: float = 0.0, angles: Array = []) -> void:
	var k := _art_scale()
	var font := ThemeFactory.FONT_ITALIC
	var per := ceili(lines.size() / float(rects.size()))
	var brk := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	for ri in rects.size():
		var r: Rect2 = rects[ri]
		var sub := lines.slice(ri * per, (ri + 1) * per)
		if sub.is_empty():
			continue
		var top := _art_point(r.position)
		var box := r.size * k
		var a: float = angles[ri] if ri < angles.size() else angle
		if a != 0.0:
			_canvas.draw_set_transform(top + box * 0.5, deg_to_rad(a), Vector2.ONE)
			top = -box * 0.5
		var fs := int(max_size * k)
		var heights: Array = []
		while true:
			heights.clear()
			var total := 0.0
			for t in sub:
				var h := font.get_multiline_string_size(tr(str(t)), HORIZONTAL_ALIGNMENT_CENTER, box.x, fs, -1, brk).y
				heights.append(h)
				total += h
			if total <= box.y or fs <= 12:
				break
			fs -= 1
		var used := 0.0
		for h in heights:
			used += h
		var y := top.y + (box.y - used) * 0.5 + fs
		for i in sub.size():
			_canvas.draw_multiline_string(font, Vector2(top.x, y), tr(str(sub[i])), HORIZONTAL_ALIGNMENT_CENTER, box.x, fs, -1, ink, brk)
			y += heights[i]
		if a != 0.0:
			_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Papel pautado: cada linha de texto se apoia numa linha pintada (y em coordenadas
## da arte), senão a pauta corta as letras ao meio. Se não couber, cai no modo livre.
func _draw_ruled_on_art(lines: Array, r: Rect2, rules: Array, max_size: int, ink: Color) -> void:
	var k := _art_scale()
	var font := ThemeFactory.FONT_ITALIC
	var step: float = (rules[-1] - rules[0]) / float(maxi(rules.size() - 1, 1))
	# As letras altas não podem encostar na linha de cima.
	var fs := int(minf(max_size, step * 0.62) * k)
	var width := r.size.x * k
	var rows: Array = []
	while true:
		rows.clear()
		for t in lines:
			rows.append_array(_wrap_text(tr(str(t)), font, fs, width))
		if rows.size() <= rules.size() or fs <= 12:
			break
		fs -= 1
	if rows.size() > rules.size():
		_draw_wrapped_on_art(lines, [r], max_size, ink)
		return
	var left := _art_point(r.position).x
	for i in rows.size():
		var base := _art_point(Vector2(0, rules[i])).y - 6.0 * k
		_canvas.draw_string(font, Vector2(left, base), rows[i], HORIZONTAL_ALIGNMENT_CENTER, width, fs, ink)


## Quebra por palavras; sem espaços (chinês, japonês), quebra por caractere.
func _wrap_text(text: String, font: Font, fs: int, width: float) -> Array:
	var out: Array = []
	var cur := ""
	var last_space := -1
	for ch in text:
		var trial := cur + ch
		if font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width and cur != "":
			if ch == " ":
				out.append(cur)
				cur = ""
				last_space = -1
				continue
			if last_space > 0:
				out.append(cur.substr(0, last_space))
				cur = cur.substr(last_space + 1) + ch
			else:
				out.append(cur)
				cur = ch
			last_space = cur.rfind(" ")
			continue
		cur = trial
		if ch == " ":
			last_space = cur.length() - 1
	if cur.strip_edges() != "":
		out.append(cur)
	return out


func _draw_clocks(size: Vector2) -> void:
	var times: Array = params.get("data", {}).get("times", [])
	var font := ThemeFactory.FONT_SEMIBOLD
	_canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.05, 0.03, 0.55))
	var n := times.size()
	var step := size.x / float(n)
	for i in n:
		var c := Vector2(step * (i + 0.5), size.y * 0.42)
		var t: Array = times[i]
		ClockFace.draw_clock(_canvas, c, 86, t[0], t[1], Color("d9c8a6"))
		var plate := Rect2(c.x - 92, c.y + 115, 184, 56)
		_canvas.draw_rect(plate, Color("8a6a3a"))
		_canvas.draw_string(font, Vector2(plate.position.x, plate.position.y + 40), CLOCK_NAMES[i], HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, 32, ThemeFactory.INK_DARK)


func _art_point(p: Vector2) -> Vector2:
	var size := _canvas.size
	var k := maxf(size.x / 1920.0, size.y / 1080.0)
	return p * k + (size - Vector2(1920, 1080) * k) * 0.5


func _art_scale() -> float:
	return maxf(_canvas.size.x / 1920.0, _canvas.size.y / 1080.0)


## Zoom da parede: recorte da cena (params.region). Ponteiros e plaquinhas nos mesmos
## pontos da cena, convertidos para o recorte; aqui a plaquinha mostra o nome.
func _draw_wall_clocks() -> void:
	var times: Array = params.get("data", {}).get("times", [])
	var to_canvas: Callable
	var k: float
	if params.has("region"):
		# Recorte da cena ampliado (1899, e 1924 sem a arte própria).
		var region: Rect2 = params["region"]
		var size := _canvas.size
		k = maxf(size.x / region.size.x, size.y / region.size.y)
		var offset := (size - region.size * k) * 0.5
		to_canvas = func(p: Vector2) -> Vector2: return (p - region.position) * k + offset
	else:
		# parede_zoom: o mesmo recorte redesenhado em 1920x1080 (alinhado com tools/alinhar_variante.py).
		var scene: Rect2 = params["data"]["scene_region"]
		var r := 1920.0 / scene.size.x
		k = r * _art_scale()
		to_canvas = func(p: Vector2) -> Vector2: return _art_point((p - scene.position) * r)
	for i in mini(times.size(), Hotspots.WALL_CLOCKS.size()):
		var c: Vector3 = Hotspots.WALL_CLOCKS[i]
		ClockFace.draw_clock(_canvas, to_canvas.call(Vector2(c.x, c.y)), c.z * k, times[i][0], times[i][1], Color.WHITE, false)
		var plate: Rect2 = Hotspots.WALL_PLATES[i]
		SceneArt.draw_plate(_canvas, Rect2(to_canvas.call(plate.position), plate.size * k), CLOCK_NAMES[i], k, ThemeFactory.FONT_SEMIBOLD)


## Escreve o texto centralizado ao longo de uma curva cúbica dada em coordenadas da
## arte (1920x1080). offset desloca a linha na perpendicular à curva.
func _text_on_curve(text: String, curve: Array, font: Font, font_size: int, offset: float, color: Color) -> void:
	var size := _canvas.size
	var k := maxf(size.x / 1920.0, size.y / 1080.0)
	var shift := (size - Vector2(1920, 1080) * k) * 0.5
	var p: Array[Vector2] = []
	for q in curve:
		p.append(q * k + shift)
	var steps := 120
	var points: Array[Vector2] = []
	var lengths: Array[float] = [0.0]
	for i in steps + 1:
		var t := i / float(steps)
		var u := 1.0 - t
		points.append(p[0] * u * u * u + p[1] * 3.0 * u * u * t + p[2] * 3.0 * u * t * t + p[3] * t * t * t)
		if i > 0:
			lengths.append(lengths[i - 1] + points[i].distance_to(points[i - 1]))
	var total: float = lengths[steps]
	var fs := font_size
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if width > total * 0.92:
		fs = int(fs * total * 0.92 / width)
		width = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var d := (total - width) * 0.5
	var seg := 0
	for ch in text:
		var cw := font.get_char_size(ch.unicode_at(0), fs).x
		var mid := d + cw * 0.5
		while seg < steps - 1 and lengths[seg + 1] < mid:
			seg += 1
		var span := maxf(lengths[seg + 1] - lengths[seg], 0.001)
		var at := points[seg].lerp(points[seg + 1], clampf((mid - lengths[seg]) / span, 0.0, 1.0))
		var angle := (points[seg + 1] - points[seg]).angle()
		_canvas.draw_set_transform(at, angle, Vector2.ONE)
		_canvas.draw_char(font, Vector2(-cw * 0.5, offset + fs * 0.32), ch, fs, color)
		d += cw
	_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
