extends Control


@onready var lista_umas = ["Rudolf", "Oguri", "Narita", "Agnes", "Kitasan", "Satono", "Still", "Special", "Grass", "Elcondor", "Golshi", "Teio"]


var letras_asignadas = {
	"Special": "Letra1", 
	"Grass": "Letra2", 
	"Elcondor": "Letra3", 
	"Golshi": "Letra4", 
	"Teio": "Letra5", 
	"Agnes": "Letra6", 
	"Kitasan": "Letra7", 
	"Satono": "Letra8", 
	"Still": "Letra9", 
	"Rudolf": "Letra10", 
	"Oguri": "Letra11", 
	"Narita": "Letra12"
}

@onready var label_coins = find_child("Umacoins", true, false)
@onready var popup_bloqueo = $"PopupUmaNoDesbloqueada"
@onready var popup_estadisticas = $"PopupUmaEstadistica"

var umas_desbloqueadas = {}


static var tutorial_comprobado_esta_sesion = false

func _ready() -> void :
	if Network.usuario_logueado != "":

		if not Network.datos_usuario_cache.is_empty():
			print("Cargando Umas instantáneamente desde la caché local...")
			actualizar_interfaz_con_cache()
		else:
			print("Caché vacía, descargando datos de Firebase...")
			descargar_datos_y_actualizar_interfaz()

func descargar_datos_y_actualizar_interfaz():
	if Network.usuario_logueado == "" or Network.usuario_logueado == null:
		return

	var res = await Network.consultar_documento("usuarios", Network.usuario_logueado)
	if res.status == 200:
		actualizar_interfaz_con_cache()


func actualizar_interfaz_con_cache():
	var fields = Network.datos_usuario_cache


	var todas_en_cero = true


	if fields.has("UmaCoins") and label_coins:
		var valor_c = fields["UmaCoins"]
		var coins_float = valor_c.get("doubleValue", valor_c.get("integerValue", 0))
		label_coins.text = str(int(coins_float))


	for uma in lista_umas:
		var stat_key = uma + "Stats"
		var boton = find_child(uma, true, false)


		var nombre_nodo_letra = letras_asignadas.get(uma, "")
		var nodo_letra = find_child(nombre_nodo_letra, true, false)


		if boton:
			boton.show()

		if fields.has(stat_key) and boton:
			var valor_v = fields[stat_key]
			var valor_stat = int(valor_v.get("doubleValue", valor_v.get("integerValue", 0)))


			if valor_stat > 0:
				todas_en_cero = false
				boton.modulate = Color(1, 1, 1, 1)
				umas_desbloqueadas[uma] = true

				if nodo_letra:
					var letra_anim = calcular_letra_rango(valor_stat)
					nodo_letra.show()
					nodo_letra.play(letra_anim)
			else:

				boton.modulate = Color(0, 0, 0, 1)
				umas_desbloqueadas[uma] = false
				if nodo_letra: nodo_letra.hide()

		elif boton:
			boton.modulate = Color(0, 0, 0, 1)
			umas_desbloqueadas[uma] = false
			if nodo_letra: nodo_letra.hide()


	if todas_en_cero and not tutorial_comprobado_esta_sesion:
		tutorial_comprobado_esta_sesion = true


		if has_node("Popuptutorial"):
			var popup_tuto = get_node("Popuptutorial")


			popup_tuto.z_index = 100
			popup_tuto.top_level = true
			popup_tuto.visible = true

			if popup_tuto.has_method("mostrar_popup"):
				popup_tuto.mostrar_popup()
			else:
				popup_tuto.show()
			print("[Detector] Todas las Umas están en 0. Popuptutorial activado directamente en la pantalla.")
		else:
			print("[Error Detector] No se encontró el nodo Popuptutorial dentro de la escena Umamusumes.")


func calcular_letra_rango(puntos: int) -> String:
	if puntos >= 1200: return "m"
	elif puntos >= 1150: return "ss2"
	elif puntos >= 1100: return "ss"
	elif puntos >= 1000: return "s2"
	elif puntos >= 900: return "s"
	elif puntos >= 800: return "a2"
	elif puntos >= 700: return "a"
	elif puntos >= 600: return "b2"
	elif puntos >= 500: return "b"
	elif puntos >= 450: return "c2"
	elif puntos >= 400: return "c"
	elif puntos >= 350: return "d2"
	elif puntos >= 300: return "d"
	elif puntos >= 250: return "e2"
	elif puntos >= 200: return "e"
	elif puntos >= 150: return "f2"
	elif puntos >= 100: return "f"
	else: return "g"

func verificar_acceso(nombre_uma: String):
	if not umas_desbloqueadas.get(nombre_uma, false):
		if popup_bloqueo: popup_bloqueo.mostrar_popup()
	else:
		if popup_estadisticas: popup_estadisticas.abrir_popup(nombre_uma)


func _on_rudolf_pressed() -> void : verificar_acceso("Rudolf")
func _on_oguri_pressed() -> void : verificar_acceso("Oguri")
func _on_narita_pressed() -> void : verificar_acceso("Narita")
func _on_agnes_pressed() -> void : verificar_acceso("Agnes")
func _on_kitasan_pressed() -> void : verificar_acceso("Kitasan")
func _on_satono_pressed() -> void : verificar_acceso("Satono")
func _on_still_pressed() -> void : verificar_acceso("Still")
func _on_spechan_pressed() -> void : verificar_acceso("Special")
func _on_grass_pressed() -> void : verificar_acceso("Grass")
func _on_elcondor_pressed() -> void : verificar_acceso("Elcondor")
func _on_golshi_pressed() -> void : verificar_acceso("Golshi")
func _on_teio_pressed() -> void : verificar_acceso("Teio")
