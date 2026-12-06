extends Control
## Abertura do "Novo jogo": quatro quadros com a arte do próprio jogo, em movimento
## lento (aproxima e desliza), com uma legenda cada. Feita em código, sem vídeo, para
## não pesar no APK e na web e para a legenda ser traduzida como o resto do texto.
## Toque avança um quadro; "Pular" e o voltar do Android encerram.

signal finished

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const Art := preload("res://scripts/ui/art.gd")

## [arte, legenda, zoom final, deslize final em fração da tela]. Só o que a premissa
## aprovada já conta: nada dos segredos dos capítulos.
const SLIDES := [
	["capa", "Arraial de São Lázaro das Cinzas, Minas Gerais. Julho de 1924.", 1.12, Vector2(-0.03, 0.0)],
	["salao_1924", "O Coronel Joaquim Monteverde, dono da Mina da Aurora, morreu \"de causas naturais\". Na mesma noite, o bem-te-vi da gaiola parou de cantar.", 1.10, Vector2(0.02, -0.02)],
	["estacao_1899", "Vinte e cinco anos antes, em 14 de agosto de 1899, a mina desabou. Trinta e um mineiros nunca saíram de lá.", 1.10, Vector2(0.03, 0.0)],
	["estacao_1924", "Lúcia Vaz, perita de uma seguradora do Rio, vem avaliar a apólice do coronel. Na mala, uma câmera de fole.", 1.14, Vector2(0.0, 0.02)],
]
const SLIDE_TIME := 7.0
const FADE := 1.0

var _index := -1
var _art: TextureRect
var _caption: Label
var _veil: ColorRect
var _tween: Tween
var _done := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	var bg := ColorRect.new()
	bg.color = Color("1b140f")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_art = TextureRect.new()
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)
	# Faixa escura embaixo: a legenda lê bem sobre qualquer arte, sem moldura nem margem.
	# Degradê, e não faixa reta: a borda de cima não aparece como uma tarja.
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 0.0))
	grad.set_color(1, Color(0, 0, 0, 0.7))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var shade := TextureRect.new()
	shade.texture = tex
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.anchor_left = 0.0
	shade.anchor_right = 1.0
	shade.anchor_top = 0.6
	shade.anchor_bottom = 1.0
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_caption = ThemeFactory.label("", ThemeFactory.FONT_BODY_LARGE)
	_caption.add_theme_font_override("font", ThemeFactory.FONT_ITALIC)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.anchor_left = 0.08
	_caption.anchor_right = 0.92
	_caption.anchor_top = 0.75
	_caption.anchor_bottom = 0.98
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)
	_veil = ColorRect.new()
	_veil.color = Color("1b140f")
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	var skip := ThemeFactory.button("Pular", Vector2(220, ThemeFactory.TOUCH_MIN))
	skip.anchor_left = 1.0
	skip.anchor_right = 1.0
	skip.offset_left = -260
	skip.offset_right = -40
	skip.offset_top = 30
	skip.offset_bottom = 30 + ThemeFactory.TOUCH_MIN
	skip.pressed.connect(finish)
	add_child(skip)
	_next()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_next()
	elif event is InputEventScreenTouch and event.pressed:
		_next()


func _next() -> void:
	if _done:
		return
	_index += 1
	if _index >= SLIDES.size():
		finish()
		return
	if _tween:
		_tween.kill()
	var slide: Array = SLIDES[_index]
	_tween = create_tween()
	if _index > 0:
		_tween.tween_property(_veil, "color:a", 1.0, FADE * 0.5)
	_tween.tween_callback(_show.bind(slide))
	_tween.tween_property(_veil, "color:a", 0.0, FADE)
	_tween.tween_interval(SLIDE_TIME - FADE)
	_tween.tween_callback(_next)


func _show(slide: Array) -> void:
	_art.texture = Art.load_art(slide[0])
	_caption.text = tr(slide[1])
	var screen := size
	_art.position = Vector2.ZERO
	_art.size = screen
	_art.pivot_offset = screen * 0.5
	_art.scale = Vector2.ONE
	# O movimento corre em paralelo ao fade, numa animação própria.
	var move := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	move.tween_property(_art, "scale", Vector2.ONE * float(slide[2]), SLIDE_TIME + FADE)
	move.tween_property(_art, "position", screen * (slide[3] as Vector2), SLIDE_TIME + FADE)


func finish() -> void:
	if _done:
		return
	_done = true
	if _tween:
		_tween.kill()
	var out := create_tween()
	out.tween_property(_veil, "color:a", 1.0, FADE * 0.6)
	out.tween_callback(finished.emit)
