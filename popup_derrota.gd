extends Panel


@onready var label_ganador = $Ganador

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

func mostrar_popup_derrota(apodo_recibido: String = "Rival"):
	self.show()


	if nodo_animacion_actual:
		nodo_animacion_actual.queue_free()
		nodo_animacion_actual = null


	var apodo_real_ganador = apodo_recibido

	if apodo_real_ganador == "Rival" or apodo_real_ganador == "":
		print("PopupDerrota: No se recibió un apodo claro. Buscando alternativas en el Manager...")
		var r1 = CarreraManager.obtener_rival_1()
		var r2 = CarreraManager.obtener_rival_2()



		if r1 != "" and r2 != "":
			var opciones = [r1, r2]
			opciones.shuffle()
			apodo_real_ganador = opciones[0]
		else:
			apodo_real_ganador = r1 if r1 != "" else "Agnes"


	if label_ganador:
		if nombres_reales.has(apodo_real_ganador):
			label_ganador.text = nombres_reales[apodo_real_ganador] + " Ganó"
		else:
			label_ganador.text = apodo_real_ganador + " Ganó"


	var sufijo_turno = "victoria1" if turno_animacion_uno else "victoria2"
	turno_animacion_uno = not turno_animacion_uno


	var nombre_completo_anim = apodo_real_ganador + sufijo_turno
	var ruta_escena_anim = "res://Victoria/" + nombre_completo_anim + ".tscn"

	if ResourceLoader.exists(ruta_escena_anim):
		var escena_cargada = load(ruta_escena_anim)
		nodo_animacion_actual = escena_cargada.instantiate() as AnimatedSprite2D
		add_child(nodo_animacion_actual)
		nodo_animacion_actual.show()

		if nodo_animacion_actual.sprite_frames.has_animation(nombre_completo_anim):
			nodo_animacion_actual.play(nombre_completo_anim)
		else:
			var anims = nodo_animacion_actual.sprite_frames.get_animation_names()
			if anims.size() > 0:
				nodo_animacion_actual.play(anims[0])
	else:
		print("Error Crítico: No se encontró el archivo de animación en: ", ruta_escena_anim)



func _on_confirmar_button_down() -> void :
	var boton = $Confirmar if has_node("Confirmar") else null
	if boton:
		boton.disabled = true

	if Network.usuario_logueado != "":
		print("PopupDerrota: Sincronizando caché antes de salir...")
		await Network.consultar_documento("usuarios", Network.usuario_logueado)

	if nodo_animacion_actual:
		nodo_animacion_actual.queue_free()
		nodo_animacion_actual = null

	CarreraManager.limpiar_sesion()
	get_tree().paused = false

	get_tree().change_scene_to_file("res://menu.tscn")
