extends Node
## Compra do jogo completo (autoload "Store").
##
## Prólogo e Capítulo 1 são grátis. Os Capítulos 2 a 5 e o Epílogo são liberados por
## uma compra única, sem anúncios:
##   - Android: produto não consumível na Google Play (plugin oficial GodotGooglePlayBilling,
##     em addons/). O preço vem da loja, já na moeda do jogador.
##   - Web (ou exportação com o recurso "demo"): só a demonstração, sem compra.
##   - PC: jogo completo (a versão da Steam já é paga na compra).
##
## A compra fica guardada em user://bentevi_compra.cfg, separada do jogo salvo e das
## configurações: "Apagar progresso" e "Novo jogo" não a perdem. Em toda abertura do
## app, a Google Play é consultada de novo: um reembolso tira o desbloqueio e uma compra
## ainda sem confirmação (acknowledge) é confirmada.
##
## Não usa outros autoloads, para poder ser testado em tests/run_tests.gd com uma loja falsa.

signal changed

const PRODUCT_ID := "jogo_completo"
const LAST_FREE_CHAPTER := 1
const PLUGIN_SINGLETON := "GodotGooglePlayBilling"
const PATH := "user://bentevi_compra.cfg"

enum Mode { FULL, PLAY, DEMO }

## Códigos da Google Play Billing (BillingClient.BillingResponseCode).
const RESPONSE_OK := 0
const RESPONSE_USER_CANCELED := 1
const RESPONSE_ITEM_ALREADY_OWNED := 7
## Purchase.PurchaseState.
const STATE_PURCHASED := 1
const STATE_PENDING := 2

## Situação mostrada na tela de desbloqueio.
## "" · "connecting" · "ready" · "buying" · "pending" · "canceled" · "offline" ·
## "unavailable" · "restoring" · "nothing" · "done" · "error"
var status := ""
var mode: int = Mode.FULL
var owned := false
## Preço formatado pela loja ("R$ 19,99", "US$ 4.99"). Vazio até a loja responder.
var price_text := ""
var save_enabled := true
var save_path := PATH

var _billing: Object = null
var _product_ready := false
var _want_purchase := false
var _restoring := false


func _ready() -> void:
	load_owned()
	mode = detect_mode()
	if mode == Mode.PLAY and Engine.has_singleton(PLUGIN_SINGLETON):
		use_backend(Engine.get_singleton(PLUGIN_SINGLETON))


static func detect_mode() -> int:
	# Só no ramo de teste teste/jogo-liberado: o APK de teste vem com o jogo todo aberto.
	if OS.has_feature("liberado"):
		return Mode.FULL
	if OS.has_feature("web") or OS.has_feature("demo"):
		return Mode.DEMO
	if OS.has_feature("android"):
		return Mode.PLAY
	return Mode.FULL


## Liga a loja: o singleton do plugin no Android, ou uma loja falsa nos testes.
## A loja precisa ter os mesmos sinais e métodos do plugin (initPlugin, startConnection...).
func use_backend(backend: Object) -> void:
	_billing = backend
	_billing.initPlugin()
	_billing.connect("connected", _on_connected)
	_billing.connect("disconnected", _on_disconnected)
	_billing.connect("connect_error", _on_connect_error)
	_billing.connect("query_product_details_response", _on_product_details)
	_billing.connect("query_purchases_response", _on_purchases)
	_billing.connect("on_purchase_updated", _on_purchase_updated)
	_billing.connect("acknowledge_purchase_response", _on_acknowledged)
	_set_status("connecting")
	_billing.startConnection()


func has_full_game() -> bool:
	return mode == Mode.FULL or owned


func chapter_allowed(chapter: int) -> bool:
	return chapter <= LAST_FREE_CHAPTER or has_full_game()


func can_buy() -> bool:
	return mode == Mode.PLAY and _billing != null


## Abre a janela de compra da Google Play. Se a loja ainda não respondeu, compra assim
## que o produto chegar.
func buy() -> void:
	if not can_buy() or owned:
		return
	if not _billing.isReady():
		_want_purchase = true
		_set_status("connecting")
		_billing.startConnection()
		return
	if not _product_ready:
		_want_purchase = true
		_set_status("connecting")
		_billing.queryProductDetails(PackedStringArray([PRODUCT_ID]), "inapp")
		return
	_launch_purchase()


## Procura uma compra feita antes (outro aparelho, reinstalação).
func restore() -> void:
	if not can_buy():
		return
	_restoring = true
	_set_status("restoring")
	if _billing.isReady():
		_billing.queryPurchases("inapp", false)
	else:
		_billing.startConnection()


## Voltar ao app depois de pagar fora dele (boleto, Pix, cartão de loja) confirma a compra pendente.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and _billing != null and _billing.isReady():
		_billing.queryPurchases("inapp", false)


func _launch_purchase() -> void:
	_want_purchase = false
	_set_status("buying")
	var result = _billing.purchase(PRODUCT_ID, "", "", false)
	var code := int(result.get("response_code", -999)) if typeof(result) == TYPE_DICTIONARY else -999
	if code != RESPONSE_OK:
		_handle_error(code)


func _on_connected() -> void:
	_billing.queryProductDetails(PackedStringArray([PRODUCT_ID]), "inapp")
	_billing.queryPurchases("inapp", false)


func _on_disconnected() -> void:
	# O plugin reconecta sozinho na próxima chamada; só deixa de dizer "pronto".
	_product_ready = false


func _on_connect_error(_code: int, _message: String) -> void:
	_want_purchase = false
	_restoring = false
	_set_status("offline")


func _on_product_details(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		_want_purchase = false
		_handle_error(int(response.get("response_code", -1)))
		return
	for details in response.get("product_details", []):
		if details == null or details.get("product_id", "") != PRODUCT_ID:
			continue
		var offers = details.get("one_time_purchase_offer_details_list", [])
		if offers != null and not offers.is_empty():
			price_text = str(offers[0].get("formatted_price", ""))
		_product_ready = true
	if not _product_ready:
		# Produto ainda não ativo no Play Console, ou app instalado fora da Google Play.
		_want_purchase = false
		_set_status("unavailable")
		return
	if status == "connecting":
		_set_status("ready")
	else:
		changed.emit()
	if _want_purchase and not owned:
		_launch_purchase()


func _on_purchases(response: Dictionary) -> void:
	var restoring := _restoring
	_restoring = false
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		if restoring:
			_handle_error(int(response.get("response_code", -1)))
		return
	var found := false
	var pending := false
	for purchase in response.get("purchases", []):
		if not _is_ours(purchase):
			continue
		var state := int(purchase.get("purchase_state", 0))
		if state == STATE_PURCHASED:
			found = true
			_grant(purchase)
		elif state == STATE_PENDING:
			pending = true
	if found:
		return
	# A loja respondeu e a compra não está lá: reembolso ou nunca comprou.
	if owned:
		_set_owned(false)
	if pending:
		_set_status("pending")
	elif restoring:
		_set_status("nothing")


func _on_purchase_updated(response: Dictionary) -> void:
	var code := int(response.get("response_code", -1))
	if code == RESPONSE_ITEM_ALREADY_OWNED:
		# Já comprou antes (outro aparelho): busca a compra e libera.
		_restoring = true
		_billing.queryPurchases("inapp", false)
		return
	if code != RESPONSE_OK:
		_handle_error(code)
		return
	for purchase in response.get("purchases", []):
		if not _is_ours(purchase):
			continue
		var state := int(purchase.get("purchase_state", 0))
		if state == STATE_PURCHASED:
			_grant(purchase)
		elif state == STATE_PENDING:
			_set_status("pending")


func _on_acknowledged(response: Dictionary) -> void:
	# Se falhar, a compra continua sem confirmação e é confirmada na próxima abertura
	# (a Google Play reembolsa sozinha o que ficar 3 dias sem confirmação).
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		push_warning("Confirmação da compra falhou: %s" % response.get("debug_message", ""))


func _is_ours(purchase) -> bool:
	if typeof(purchase) != TYPE_DICTIONARY:
		return false
	return Array(purchase.get("product_ids", [])).has(PRODUCT_ID)


func _grant(purchase: Dictionary) -> void:
	if not bool(purchase.get("is_acknowledged", false)):
		_billing.acknowledgePurchase(str(purchase.get("purchase_token", "")))
	var was_owned := owned
	_set_owned(true)
	if not was_owned or status in ["buying", "restoring", "pending"]:
		_set_status("done")


func _handle_error(code: int) -> void:
	match code:
		RESPONSE_USER_CANCELED:
			_set_status("canceled")
		RESPONSE_ITEM_ALREADY_OWNED:
			_billing.queryPurchases("inapp", false)
		2, 6, 12, -1, -3:  # serviço indisponível, erro, rede, desconectado, tempo esgotado
			_set_status("offline")
		3, 4, -2:  # cobrança indisponível, produto indisponível, recurso sem suporte
			_set_status("unavailable")
		_:
			_set_status("error")


func _set_status(new_status: String) -> void:
	status = new_status
	changed.emit()


func _set_owned(value: bool) -> void:
	if owned == value:
		return
	owned = value
	save_owned()
	changed.emit()


func save_owned() -> void:
	if not save_enabled:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("compra", PRODUCT_ID, owned)
	cfg.save(save_path)


func load_owned() -> void:
	var cfg := ConfigFile.new()
	if save_enabled and cfg.load(save_path) == OK:
		owned = bool(cfg.get_value("compra", PRODUCT_ID, false))
