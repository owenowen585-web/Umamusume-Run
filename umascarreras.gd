extends Panel


@onready var lista_umas = ["Rudolf", "Oguri", "Narita", "Agnes", "Kitasan", "Satono", "Still", "Special", "Grass", "Elcondor", "Golshi", "Teio"]

var letras_asignadas = {
	"Special": "Letra1", "Grass": "Letra2", "Elcondor": "Letra3", 
	"Golshi": "Letra4", "Teio": "Letra5", "Agnes": "Letra6", 
	"Kitasan": "Letra7", "Satono": "Letra8", "Still": "Letra9", 
	"Rudolf": "Letra10", "Oguri": "Letra11", "Narita": "Letra12"
}

@onready var popup_bloqueo = $PopupUmaNoDesbloqueada
@onready var popup_confirmar = $PopupConfirmarCarrera
@onready var menu_seleccion = $MenuSeleccion

var umas_desbloqueadas = {}

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)

	if Network.usuario_logueado != "":
		if not Network.datos_usuario_cache.is_empty():
			actualizar_interfaz_con_cache()
		else:
			actualizar_interfaz_carreras()

func _on_visibility_changed() -> void :

	if self.visible and Network.usuario_logueado != "":
		actualizar_interfaz_con_cache()

func actualizar_interfaz_carreras():
	if Network.usuario_logueado == "": return

	var res = await Network.consultar_documento("usuarios", Network.usuario_logueado)
	if res.status == 200:
		actualizar_interfaz_con_cache()


func actualizar_interfaz_con_cache():
	var fields = Network.datos_usuario_cache

	for uma in lista_umas:
		var stat_key = uma + "Stats"
		var boton = find_child(uma, true, false)
		var nombre_nodo_letra = letras_asignadas.get(uma, "")
		var nodo_letra = find_child(nombre_nodo_letra, true, false)

		if fields.has(stat_key) and boton:
			var valor_v = fields[stat_key]
			var valor_stat = int(valor_v.get("doubleValue", valor_v.get("integerValue", 0)))

			if valor_stat > 0:
				boton.modulate = Color(1, 1, 1, 1)
				umas_desbloqueadas[uma] = true
				if nodo_letra:
					nodo_letra.show()
					nodo_letra.play(calcular_letra_rango(valor_stat))
			else:
				boton.modulate = Color(0, 0, 0, 1)
				umas_desbloqueadas[uma] = false
				if nodo_letra: nodo_letra.hide()
		elif boton:
			boton.modulate = Color(0, 0, 0, 1)
			umas_desbloqueadas[uma] = false
			if nodo_letra: nodo_letra.hide()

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
		if popup_bloqueo:
			popup_bloqueo.mostrar_popup()
	else:
		CarreraManager.uma_seleccionada = nombre_uma
		print("Uma seleccionada: ", nombre_uma)

		if popup_confirmar:
			if menu_seleccion:
				menu_seleccion.hide()

			self.hide()

			if popup_confirmar.has_method("abrir_popup"):
				popup_confirmar.abrir_popup(nombre_uma)
			else:
				popup_confirmar.show()

func restaurar_selector_umas():
	self.show()
	if menu_seleccion:
		menu_seleccion.show()

	var padre = get_parent()
	if padre and padre.has_method("set_elementos_menu_visibles"):
		padre.set_elementos_menu_visibles(false)
	if padre and padre.has_method("set_labels_nivel_visibles"):
		padre.set_labels_nivel_visibles(false)



func _on_rudolf_pressed() -> void : verificar_acceso("Rudolf")
func _on_oguri_pressed() -> void : verificar_acceso("Oguri")
func _on_narita_pressed() -> void : verificar_acceso("Narita")
func _on_agnes_pressed() -> void : verificar_acceso("Agnes")
func _on_kitasan_pressed() -> void : verificar_acceso("Kitasan")
func _on_satono_pressed() -> void : verificar_acceso("Satono")
func _on_still_pressed() -> void : verificar_acceso("Still")
func _on_special_pressed() -> void : verificar_acceso("Special")
func _on_grass_pressed() -> void : verificar_acceso("Grass")
func _on_elcondor_pressed() -> void : verificar_acceso("Elcondor")
func _on_golshi_pressed() -> void : verificar_acceso("Golshi")
func _on_teio_pressed() -> void : verificar_acceso("Teio")

func _on_cancelar_pressed() -> void :
	self.hide()
	var padre = get_parent()
	if padre and padre.has_method("set_elementos_menu_visibles"):
		padre.set_elementos_menu_visibles(true)
