extends RefCounted
## Marcas dos nomes escondidos (Hotspots.NAME_MARKS): um rabisco curto, ilegível de propósito,
## no material que o achado descreve. Serve só para dizer "aqui tem alguma coisa escrita";
## o nome em si aparece no caderno ao tocar. Cada marca usa uma semente fixa (o id do ponto),
## então o desenho é sempre o mesmo. Depois de achado, o nome continua lá, mais apagado.

## Multiplica a opacidade da marca de um nome já encontrado.
const FOUND_ALPHA := 0.55


## marks: [{"id", "at", "w", "kind", "angle", "ink", "found"}].
static func draw(ci: CanvasItem, marks: Array) -> void:
	for m in marks:
		var rng := RandomNumberGenerator.new()
		rng.seed = String(m["id"]).hash()
		var a: float = FOUND_ALPHA if m.get("found", false) else 1.0
		var w: float = m["w"]
		var h := clampf(w * 0.22, 8.0, 18.0)
		ci.draw_set_transform(m["at"], m.get("angle", 0.0), Vector2.ONE)
		match m["kind"]:
			"risco":
				_draw_scratch(ci, rng, w, h, a)
			"giz":
				_draw_chalk(ci, rng, w, h, a)
			"lapis":
				_draw_pencil(ci, rng, w, h, a)
			"bordado":
				_draw_stitches(ci, rng, w, h, a, m.get("ink", "escuro"))
			"ferro":
				_draw_brand(ci, rng, w, h, a)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Letras cursivas: uma linha por palavra, centrada na origem, com um espaço entre palavras.
static func _words(rng: RandomNumberGenerator, w: float, h: float, angular: bool) -> Array:
	var letters := maxi(3, int(w / 14.0))
	var gap_at := rng.randi_range(1, letters - 2)
	var gap := w * 0.12
	var lw := (w - gap) / letters
	var words: Array = []
	var line := PackedVector2Array()
	var x := -w * 0.5
	var y_prev := 0.0
	for i in letters:
		if i == gap_at:
			words.append(line)
			line = PackedVector2Array()
			x += gap
		# De vez em quando uma letra alta (l, d, t), como na escrita de verdade.
		var amp := h * 0.42 * (1.6 if rng.randf() < 0.25 else 1.0)
		if angular:
			# Letra entalhada: dois ou três cortes retos, sem voltar sempre ao mesmo nível.
			var steps := rng.randi_range(2, 3)
			for k in steps + 1:
				var t := float(k) / steps
				var y := -amp * rng.randf_range(0.4, 1.0) if (k + i) % 2 == 0 else amp * rng.randf_range(0.1, 0.6)
				if k == 0 and line.size() > 0:
					y = y_prev
				line.append(Vector2(x + t * lw + rng.randf_range(-0.8, 0.8), y))
				y_prev = y
		else:
			var steps := 6
			var freq := rng.randf_range(0.8, 1.2)
			for k in steps + 1:
				var t := float(k) / steps
				var y := -sin(t * TAU * freq) * amp * (0.6 if t > 0.5 else 1.0)
				line.append(Vector2(x + t * lw + rng.randf_range(-0.6, 0.6), y))
		x += lw
	words.append(line)
	return words


## Canivete, prego ou gravado: traço claro (madeira ou ferro arranhados) com a borda escura do sulco.
static func _draw_scratch(ci: CanvasItem, rng: RandomNumberGenerator, w: float, h: float, a: float) -> void:
	for line in _words(rng, w, h, true):
		if line.size() < 2:
			continue
		ci.draw_polyline(_offset(line, Vector2(1.2, 1.2)), Color(0.08, 0.05, 0.03, 0.55 * a), 2.4, true)
		ci.draw_polyline(line, Color(0.94, 0.88, 0.75, 0.8 * a), 1.6, true)


## Giz: traço largo e falhado, quase branco.
static func _draw_chalk(ci: CanvasItem, rng: RandomNumberGenerator, w: float, h: float, a: float) -> void:
	for line in _words(rng, w, h, false):
		for i in line.size() - 1:
			if rng.randf() < 0.15:
				continue
			ci.draw_line(line[i], line[i + 1], Color(0.96, 0.95, 0.9, 0.3 * a), 5.0, true)
			ci.draw_line(line[i], line[i + 1], Color(0.98, 0.97, 0.93, 0.75 * a), 2.6, true)


## Lápis: grafite fino, com um sublinhado curto como nas contas.
static func _draw_pencil(ci: CanvasItem, rng: RandomNumberGenerator, w: float, h: float, a: float) -> void:
	var ink := Color(0.2, 0.18, 0.17, 0.8 * a)
	for line in _words(rng, w, h, false):
		if line.size() >= 2:
			ci.draw_polyline(line, ink, 1.6, true)
	ci.draw_line(Vector2(-w * 0.45, h * 0.75), Vector2(w * 0.2, h * 0.8), Color(ink, ink.a * 0.7), 1.2, true)


## Bordado: pontos de linha, um sim, um não, ao longo das letras (passos de ~4 px).
static func _draw_stitches(ci: CanvasItem, rng: RandomNumberGenerator, w: float, h: float, a: float, ink: String) -> void:
	var thread := Color(0.28, 0.2, 0.32, 0.9 * a) if ink == "escuro" else Color(0.93, 0.86, 0.7, 0.9 * a)
	var shade := Color(0.98, 0.95, 0.88, 0.35 * a) if ink == "escuro" else Color(0.08, 0.05, 0.04, 0.5 * a)
	for line in _words(rng, w, h, false):
		var on := true
		for i in line.size() - 1:
			var p0: Vector2 = line[i]
			var p1: Vector2 = line[i + 1]
			var n := maxi(1, int(p0.distance_to(p1) / 4.0))
			for k in n:
				if on:
					var q0 := p0.lerp(p1, float(k) / n)
					var q1 := p0.lerp(p1, float(k + 1) / n)
					ci.draw_line(q0 + Vector2(0.8, 0.8), q1 + Vector2(0.8, 0.8), shade, 2.6, true)
					ci.draw_line(q0, q1, thread, 2.0, true)
				on = not on


## Ferro quente: mancha chamuscada com o sinal do ferreiro (um ferro de cavalo) e letras queimadas.
static func _draw_brand(ci: CanvasItem, rng: RandomNumberGenerator, w: float, h: float, a: float) -> void:
	for i in 6:
		ci.draw_circle(Vector2(rng.randf_range(-w * 0.3, w * 0.3), rng.randf_range(-h * 0.3, h * 0.3)),
			h * rng.randf_range(0.8, 1.3), Color(0.15, 0.07, 0.02, 0.12 * a))
	var burn := Color(0.13, 0.06, 0.02, 0.85 * a)
	var sign_c := Vector2(-w * 0.5 + h * 0.6, 0.0)
	ci.draw_arc(sign_c, h * 0.45, PI * 0.15, PI * 1.85, 14, burn, 2.6, true)
	for line in _words(rng, w * 0.7, h * 0.8, true):
		if line.size() >= 2:
			ci.draw_polyline(_offset(line, Vector2(w * 0.12, 0.0)), burn, 2.4, true)


static func _offset(line: PackedVector2Array, d: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in line:
		out.append(p + d)
	return out
