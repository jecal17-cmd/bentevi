extends Control
## Vídeo de encerramento (0.10.1): toca depois que o pássaro sai da gaiola, antes da
## tela "Fim". A narração é em português, então só toca com o jogo em português; nos
## outros idiomas o fim segue direto para o painel traduzido.
## "Pular" e o voltar do Android encerram.

signal finished

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const VIDEO := "res://assets/video/encerramento.ogv"
const FADE := 0.8

var _player: VideoStreamPlayer
var _veil: ColorRect
var _done := false


## Só há vídeo quando o arquivo está no pacote (a web fica sem ele) e o jogo está em português.
static func available() -> bool:
	return TranslationServer.get_locale().begins_with("pt") and ResourceLoader.exists(VIDEO)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_player = VideoStreamPlayer.new()
	_player.stream = load(VIDEO)
	_player.expand = true
	_player.set_anchors_preset(Control.PRESET_FULL_RECT)
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Segue o volume da música das configurações.
	_player.bus = "Music"
	_player.finished.connect(finish)
	add_child(_player)
	_veil = ColorRect.new()
	_veil.color = Color(0, 0, 0, 0)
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
	if _player.stream == null:
		finish.call_deferred()
		return
	_player.play()


func finish() -> void:
	if _done:
		return
	_done = true
	var out := create_tween()
	out.tween_property(_veil, "color:a", 1.0, FADE)
	out.tween_callback(func():
		_player.stop()
		finished.emit())
