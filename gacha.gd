extends Control

@onready var label_umacoin = find_child("UmaCoins", true, false)

func _ready() -> void :


	self.visibility_changed.connect(_on_visibility_changed)

	if label_umacoin:
		label_umacoin.text = "UmaCoins = ..."
	descargar_datos_y_actualizar_interfaz()

func _on_visibility_changed() -> void :
	if self.visible and Network.usuario_logueado != "":
		descargar_datos_y_actualizar_interfaz()

func descargar_datos_y_actualizar_interfaz():
	if Network.usuario_logueado == "" or Network.usuario_logueado == null:
		return

	var res = await Network.consultar_documento("usuarios", Network.usuario_logueado)
	if res.status == 200:
		actualizar_texto_label()

func actualizar_texto_label():
	var fields = Network.datos_usuario_cache
	if fields.has("UmaCoins") and label_umacoin:
		var data = fields["UmaCoins"]
		var coins_val = data.get("doubleValue", data.get("integerValue", 0))

		label_umacoin.text = "UmaCoins = " + str(int(coins_val))


func _on_trada_pressed() -> void :
	validar_tirada(1, 150)

func _on__tiradas_pressed() -> void :
	validar_tirada(5, 750)

func validar_tirada(cantidad: int, costo: float):
	var monedas_actuales = 0
	if Network.datos_usuario_cache.has("UmaCoins"):
		var data = Network.datos_usuario_cache["UmaCoins"]
		monedas_actuales = data.get("doubleValue", data.get("integerValue", 0))

	if monedas_actuales >= costo:
		var popup = preload("res://popup_confirmacion.tscn").instantiate()
		popup.costo_tirada = costo
		popup.cantidad_tirada = cantidad
		add_child(popup)
	else:

		var popup_error = preload("res://popup_monedas_insuficientes.tscn").instantiate()
		add_child(popup_error)
