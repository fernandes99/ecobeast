extends Node
## A compra de Pérolas pela Google Play (.specs/premium-currency/04-google-play.md). Fala
## com o plugin oficial de pagamentos só por aqui, carregado pelo caminho: sem ele (no
## editor, no PC ou antes de o dono instalar o plugin), `available` fica falso e nada roda.
## Depois do pagamento, manda o token ao servidor, que confere com o Google, soma as
## Pérolas e consome a compra. Ao abrir o jogo, reenvia as compras pagas e não consumidas.

signal prices_changed
signal purchase_finished(result: Result)

const SINGLETON := "GodotGooglePlayBilling"
const CLIENT_SCRIPT := "res://addons/GodotGooglePlayBilling/BillingClient.gd"
const RESPONSE_OK := 0
const RESPONSE_CANCELED := 1
const PURCHASED := 1
const INAPP := 0
const CANCELED_TEXT := "Compra cancelada."
const FAILED_TEXT := "A Google Play não concluiu a compra. Tente de novo."
const OFF_TEXT := "A compra de Pérolas só funciona no celular, pela Google Play."

var available := false
var connected := false
## product_id → o preço já formatado na moeda do jogador, como a Google Play devolve.
var prices: Dictionary[String, String] = {}

var _client: Object = null
var _resent := false


func _ready() -> void:
	if not Engine.has_singleton(SINGLETON) or not ResourceLoader.exists(CLIENT_SCRIPT):
		return
	var script: GDScript = load(CLIENT_SCRIPT)
	_client = script.new()
	available = true
	_client.connect("connected", _on_connected)
	_client.connect("disconnected", _on_disconnected)
	_client.connect("query_product_details_response", _on_product_details)
	_client.connect("query_purchases_response", _on_purchases)
	_client.connect("on_purchase_updated", _on_purchase_updated)
	Session.player_changed.connect(_resend_pending)
	_client.call("start_connection")


func off_text() -> String:
	return OFF_TEXT


## Pede os preços de novo; a tela dos pacotes chama ao abrir.
func refresh_prices() -> void:
	if not connected or _client == null:
		return
	var ids := PackedStringArray()
	for pack: Dictionary in GameData.pearl_packs():
		ids.append(String(pack["product_id"]))
	if not ids.is_empty():
		_client.call("query_product_details", ids, INAPP)


func buy(product_id: String) -> void:
	if not connected or _client == null:
		purchase_finished.emit(Result.failure(OFF_TEXT if not available else FAILED_TEXT))
		return
	_client.call("purchase", product_id)


func _on_connected() -> void:
	connected = true
	refresh_prices()
	_resend_pending()


func _on_disconnected() -> void:
	connected = false


func _on_product_details(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		return
	for details: Dictionary in response.get("product_details", []):
		var offer: Dictionary = details.get("one_time_purchase_offer_details", {})
		prices[String(details.get("product_id", ""))] = String(offer.get("formatted_price", ""))
	prices_changed.emit()


## Uma vez por abertura, com o Domador já carregado (premium-currency/04, RF-06).
func _resend_pending() -> void:
	if _resent or not connected or Session.player == null:
		return
	_resent = true
	_client.call("query_purchases", INAPP)


func _on_purchases(response: Dictionary) -> void:
	if int(response.get("response_code", -1)) != RESPONSE_OK:
		return
	for purchase: Dictionary in response.get("purchases", []):
		await _deliver(purchase)


func _on_purchase_updated(response: Dictionary) -> void:
	var code := int(response.get("response_code", -1))
	if code != RESPONSE_OK:
		purchase_finished.emit(Result.failure(CANCELED_TEXT if code == RESPONSE_CANCELED else FAILED_TEXT))
		return
	for purchase: Dictionary in response.get("purchases", []):
		var result: Result = await _deliver(purchase)
		if result != null:
			purchase_finished.emit(result)


## Nulo se a compra ainda não está paga (pendente): ela volta no próximo _resend_pending.
func _deliver(purchase: Dictionary) -> Result:
	if int(purchase.get("purchase_state", PURCHASED)) != PURCHASED:
		return null
	var token := String(purchase.get("purchase_token", ""))
	var products: Array = purchase.get("product_ids", purchase.get("products", []))
	if token.is_empty() or products.is_empty():
		return null
	var result: Result = await Session.purchase_pearls(String(products[0]), token)
	return result
