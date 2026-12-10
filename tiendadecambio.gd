extends Control


@onready var lista_umas = ["Rudolf", "Oguri", "Narita", "Agnes", "Kitasan", "Satono", "Still", "Special", "Grass", "Elcondor", "Golshi", "Teio"]


@onready var label_coins = find_child("Label", true, false)
@onready var popup_sin_puntos = $PopupUmaNoPuntos
@onready var popup_cambio = $PopupCambiopuntos


var umas_con_puntos = {}

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)
	if Network.usuario_logueado != "":
		descargar_datos_y_actualizar_interfaz()

func _on_visibility_changed() -> void :
	if self.visible and Network.usuario_logueado != "":
		descargar_datos_y_actualizar_interfaz()

func descargar_datos_y_actualizar_interfaz():
	if Network.usuario_logueado == "" or Network.usuario_logueado == null:
		return


	var res = await Network.consultar_documento("usuarios", Network.usuario_logueado)

	if res.status == 200:
		var fields = Network.datos_usuario_cache


		if fields.has("UmaCoins") and label_coins:
			var valor_c = fields["UmaCoins"]
			var coins_float = valor_c.get("doubleValue", valor_c.get("integerValue", 0))
			label_coins.text = "UmaCoins = " + str(int(coins_float))


		for uma in lista_umas:
			var puntos_key = uma + "Puntos"
			var boton = find_child(uma, true, false)

			if fields.has(puntos_key) and boton:
				var valor_v = fields[puntos_key]
				var valor_puntos = int(valor_v.get("doubleValue", valor_v.get("integerValue", 0)))


				if valor_puntos > 0:
					boton.modulate = Color(1, 1, 1, 1)
					umas_con_puntos[uma] = true
				else:
					boton.modulate = Color(0, 0, 0, 1)
					umas_con_puntos[uma] = false
			elif boton:
				boton.modulate = Color(0, 0, 0, 1)
				umas_con_puntos[uma] = false



func verificar_puntos(nombre_uma: String):

	if not umas_con_puntos.get(nombre_uma, false):
		if popup_sin_puntos:
			popup_sin_puntos.mostrar_popup()
	else:

		if popup_cambio:
			popup_cambio.abrir_popup(nombre_uma)


func _on_rudolf_pressed() -> void : verificar_puntos("Rudolf")
func _on_oguri_pressed() -> void : verificar_puntos("Oguri")
func _on_narita_pressed() -> void : verificar_puntos("Narita")
func _on_agnes_pressed() -> void : verificar_puntos("Agnes")
func _on_kitasan_pressed() -> void : verificar_puntos("Kitasan")
func _on_satono_pressed() -> void : verificar_puntos("Satono")
func _on_still_pressed() -> void : verificar_puntos("Still")
func _on_special_pressed() -> void : verificar_puntos("Special")
func _on_grass_pressed() -> void : verificar_puntos("Grass")
func _on_elcondor_pressed() -> void : verificar_puntos("Elcondor")
func _on_golshi_pressed() -> void : verificar_puntos("Golshi")
func _on_teio_pressed() -> void : verificar_puntos("Teio")
