extends PanelContainer
## Tela de desbloqueio do jogo completo (depois do Capítulo 1).
## Mostra o preço que a Google Play devolve, compra, restaura e acompanha a situação
## da compra (pendente, cancelada, sem conexão). As regras ficam em scripts/game/store.gd.

signal closed
signal unlocked

const ThemeFactory := preload("res://scripts/ui/theme_factory.gd")
const I18n := preload("res://scripts/game/i18n.gd")

const STATUS_TEXT := {
	"connecting": "Conectando à Google Play…",
	"buying": "Abrindo a Google Play…",
	"restoring": "Procurando uma compra anterior…",
	"pending": "Pagamento pendente. O jogo libera sozinho assim que a Google Play confirmar.",
	"canceled": "Compra cancelada. Nada foi cobrado.",
	"offline": "Sem conexão com a Google Play. Confira a internet e tente de novo.",
	"unavailable": "A compra não está disponível neste aparelho. Instale o jogo pela Google Play.",
	"nothing": "Nenhuma compra encontrada nesta conta Google.",
	"error": "A Google Play não concluiu a compra. Tente de novo.",
}

var _body: Label
var _status: Label
var _buy: Button
var _restore: Button
var _back: Button
var _go_on: Button
## Rótulo do botão que aparece depois da compra.
var go_on_text := "Continuar"


func setup(new_go_on_text: String) -> void:
	go_on_text = new_go_on_text


func _ready() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 22)
	v.custom_minimum_size = Vector2(1100, 0)
	add_child(v)
	var heading := ThemeFactory.title("O jogo completo")
	heading.add_theme_color_override("font_color", ThemeFactory.ACCENT)
	v.add_child(heading)
	_body = ThemeFactory.label("")
	v.add_child(_body)
	_status = ThemeFactory.label("", 0, ThemeFactory.INK_QUIET)
	v.add_child(_status)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 20)
	v.add_child(actions)
	_back = ThemeFactory.button("Agora não", Vector2(260, 96))
	_back.pressed.connect(closed.emit)
	actions.add_child(_back)
	_restore = ThemeFactory.button("Restaurar compra", Vector2(320, 96))
	_restore.pressed.connect(func(): Store.restore())
	actions.add_child(_restore)
	_buy = ThemeFactory.button("", Vector2(380, 96))
	_buy.theme_type_variation = "SelectedButton"
	_buy.pressed.connect(func(): Store.buy())
	actions.add_child(_buy)
	_go_on = ThemeFactory.button(go_on_text, Vector2(380, 96))
	_go_on.theme_type_variation = "SelectedButton"
	_go_on.pressed.connect(unlocked.emit)
	actions.add_child(_go_on)

	Store.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	var full := Store.has_full_game()
	if full:
		_body.text = tr("Jogo completo liberado. Obrigado por apoiar o Bentevi!")
	elif Store.can_buy():
		_body.text = tr("O prólogo e o Capítulo 1 são grátis. Com uma compra única, você libera os Capítulos 2 a 5 e o epílogo, sem anúncios.")
	else:
		_body.text = tr("Esta é a versão de demonstração: o prólogo e o Capítulo 1. O jogo completo está na Google Play.")
	_status.text = "" if full else tr(STATUS_TEXT.get(Store.status, ""))
	_status.visible = _status.text != ""
	var busy := Store.status in ["connecting", "buying", "restoring"]
	_buy.visible = Store.can_buy() and not full
	_buy.disabled = busy or Store.status == "unavailable"
	_buy.text = I18n.f("Desbloquear por %s", [Store.price_text]) if Store.price_text != "" else tr("Desbloquear")
	_restore.visible = Store.can_buy() and not full
	_restore.disabled = busy
	_back.text = tr("Voltar") if not Store.can_buy() else tr("Agora não")
	_back.visible = not full
	_go_on.visible = full
