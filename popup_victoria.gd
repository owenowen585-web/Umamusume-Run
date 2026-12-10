extends Panel


@onready var label_ganador = $Ganador
@onready var label_ganador2 = $Ganador2

var nodo_animacion_actual: AnimatedSprite2D = null


static var turno_animacion_uno = true

var nombres_reales = {
	"Special": "Special Week", 
	"Grass": "Grass Wonder", 
	"Elcondor": "El Condor Pasa", 
	"Teio": "Tokai Teio", 
	"Golshi": "Gold Ship", 
	"Agnes": "Agnes Tachyon", 
	"Kitasan": "Kitasan Black", 
	"Satono": "Satono Diamond", 
	"Still": "Still in Love", 
	"Rudolf": "Symboli Rudolf", 
	"Oguri": "Oguri Cap", 
	"Narita": "Narita Brian"
}

func _ready() -> void :
	self.hide()
	process_mode = Node.PROCESS_MODE_ALWAYS

func mostrar_popup_victoria():
	self.show()


	if nodo_animacion_actual:
		nodo_animacion_actual.queue_free()
		nodo_animacion_actual = null

	var apodo_uma = CarreraManager.uma_seleccionada


	if label_ganador:
		if nombres_reales.has(apodo_uma):
			label_ganador.text = nombres_reales[apodo_uma] + " Ganó"
		else:
			label_ganador.text = apodo_uma + " Ganó"


	var puntos_ganados = CarreraManager.recompensa_puntos
	var coins_ganados = CarreraManager.recompensa_coins

	if label_ganador2:
		label_ganador2.text = "P.M.: +" + str(puntos_ganados) + "-----Umacoins: +" + str(coins_ganados)


	var sufijo_turno = "victoria1" if turno_animacion_uno else "victoria2"
	turno_animacion_uno = not turno_animacion_uno

	var nombre_completo_victoria = apodo_uma + sufijo_turno
	var ruta_escena_anim = "res://Victoria/" + nombre_completo_victoria + ".tscn"

	if ResourceLoader.exists(ruta_escena_anim):
		var escena_cargada = load(ruta_escena_anim)
		nodo_animacion_actual = escena_cargada.instantiate() as AnimatedSprite2D
		add_child(nodo_animacion_actual)
		nodo_animacion_actual.show()

		if nodo_animacion_actual.sprite_frames.has_animation(nombre_completo_victoria):
			nodo_animacion_actual.play(nombre_completo_victoria)
		else:
			var anims = nodo_animacion_actual.sprite_frames.get_animation_names()
			if anims.size() > 0: nodo_animacion_actual.play(anims[0])
	else:
		print("Error: No existe el archivo TSCN en ", ruta_escena_anim)


func guardar_progreso_victoria(apodo: String, puntos: int, coins: int):
	if Network.usuario_logueado == "":
		print("Error: No hay usuario logueado, no se pudo guardar en Firebase.")
		return


	var campo_puntos = apodo + "Puntos"

	var puntos_actuales = 0.0
	var coins_actuales = 0.0


	if Network.datos_usuario_cache.has(campo_puntos):
		var nodo_puntos = Network.datos_usuario_cache[campo_puntos]
		if typeof(nodo_puntos) == TYPE_DICTIONARY:
			if nodo_puntos.has("doubleValue"):
				puntos_actuales = float(nodo_puntos["doubleValue"])
			elif nodo_puntos.has("integerValue"):
				puntos_actuales = float(nodo_puntos["integerValue"])
		else:
			puntos_actuales = float(nodo_puntos)


	if Network.datos_usuario_cache.has("UmaCoins"):
		var nodo_coins = Network.datos_usuario_cache["UmaCoins"]
		if typeof(nodo_coins) == TYPE_DICTIONARY:
			if nodo_coins.has("doubleValue"):
				coins_actuales = float(nodo_coins["doubleValue"])
			elif nodo_coins.has("integerValue"):
				coins_actuales = float(nodo_coins["integerValue"])
		else:
			coins_actuales = float(nodo_coins)


	var nuevos_puntos = puntos_actuales + puntos
	var nuevas_coins = coins_actuales + coins


	var campos_a_actualizar = {
		campo_puntos: nuevos_puntos, 
		"UmaCoins": nuevas_coins
	}


	Network.datos_usuario_cache.clear()


	print("PopupVictoria: Guardando en Firebase -> ", campo_puntos, ": ", nuevos_puntos, " | UmaCoins: ", nuevas_coins)
	await Network.actualizar_multiples_campos(Network.usuario_logueado, campos_a_actualizar)



func _on_confirmar_pressed() -> void :
	var boton = $Confirmar if has_node("Confirmar") else null
	if boton: boton.disabled = true

	var apodo_uma = CarreraManager.uma_seleccionada
	var puntos_ganados = CarreraManager.recompensa_puntos
	var coins_ganados = CarreraManager.recompensa_coins


	await guardar_progreso_victoria(apodo_uma, puntos_ganados, coins_ganados)


	print("PopupVictoria: Actualizando caché global desde Firebase...")
	await Network.consultar_documento("usuarios", Network.usuario_logueado)


	if nodo_animacion_actual:
		nodo_animacion_actual.queue_free()
		nodo_animacion_actual = null

	CarreraManager.limpiar_sesion()
	get_tree().paused = false


	get_tree().change_scene_to_file("res://menu.tscn")
