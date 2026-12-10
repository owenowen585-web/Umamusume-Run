extends Node2D


@onready var popup_pausa = $PopupPausa
@onready var popup_victoria = $PopupVictoria
@onready var popup_derrota = $PopupDerrota
@onready var popup_empate = $PopupEmpate
@onready var label_inicio = $Contador2
@onready var contador_sprite = $Contador


@onready var fondo_facil = $Facil
@onready var barda_facil = $BardaF
@onready var gradas_facil = $GradasF

@onready var fondo_normal = $Normal
@onready var barda_normal = $BardaN
@onready var gradas_normal = $GradasN


@onready var fondo_dificil = $Dificil
@onready var barda_dificil = $BardaD
@onready var gradas_dificil = $GradasD

@onready var rival_1 = $Rival1
@onready var rival_2 = $Rival2
@onready var jugador = $Jugador


var carrera_iniciada = false
var temporizador_conteo: Timer = null
var fase_conteo = 3


var carrera_finalizada = false
var alguien_llego_este_frame = false
var ganador_detectado: String = ""


static var turno_ganar_rival = false


var tabla_carreras_fijas = {
	"f1": {"impulso": 100.0, "velocidad_maxima": 600.0, "delay": 0.12}, 
	"f2": {"impulso": 110.0, "velocidad_maxima": 750.0, "delay": 0.12}, 
	"f3": {"impulso": 140.0, "velocidad_maxima": 1050.0, "delay": 0.12}, 
	"f4": {"impulso": 190.0, "velocidad_maxima": 1350.0, "delay": 0.12}, 
	"f5": {"impulso": 250.0, "velocidad_maxima": 1650.0, "delay": 0.12}, 

	"n1": {"impulso": 330.0, "velocidad_maxima": 1950.0, "delay": 0.12}, 
	"n2": {"impulso": 370.0, "velocidad_maxima": 2100.0, "delay": 0.12}, 
	"n3": {"impulso": 410.0, "velocidad_maxima": 2250.0, "delay": 0.12}, 
	"n4": {"impulso": 450.0, "velocidad_maxima": 2400.0, "delay": 0.12}, 

	"d1": {"impulso": 490.0, "velocidad_maxima": 2550.0, "delay": 0.12}, 
	"d2": {"impulso": 650.0, "velocidad_maxima": 3200.0, "delay": 0.12}, 
	"d3": {"impulso": 700.0, "velocidad_maxima": 3500.0, "delay": 0.12}
}

func _ready() -> void :
	randomize()

	if popup_pausa: popup_pausa.hide()
	if popup_victoria: popup_victoria.hide()
	if popup_derrota: popup_derrota.hide()
	if popup_empate: popup_empate.hide()
	if contador_sprite: contador_sprite.hide()
	if label_inicio: label_inicio.show()

	if popup_pausa: popup_pausa.z_index = 10
	if popup_derrota: popup_derrota.z_index = 10
	if popup_victoria: popup_victoria.z_index = 10
	if popup_empate: popup_empate.z_index = 25
	if contador_sprite: contador_sprite.z_index = 1
	if label_inicio: label_inicio.z_index = 1

	temporizador_conteo = Timer.new()
	temporizador_conteo.wait_time = 1.0
	temporizador_conteo.one_shot = false
	temporizador_conteo.timeout.connect(_on_segundo_conteo_timeout)
	add_child(temporizador_conteo)

	var timer_latido = Timer.new()
	timer_latido.wait_time = 30.0
	timer_latido.autostart = true
	timer_latido.process_mode = Node.PROCESS_MODE_ALWAYS
	timer_latido.timeout.connect(_enviar_latido_carrera)
	add_child(timer_latido)
	_enviar_latido_carrera()

	configurar_entorno_y_rivales()
	aplicar_alternancia_turnos()

	await get_tree().process_frame
	inyectar_stats_a_rivales()

func _input(event: InputEvent) -> void :
	if not carrera_iniciada:
		if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
			iniciar_secuencia_conteo()
		elif event is InputEventScreenTouch and event.pressed:
			iniciar_secuencia_conteo()

func iniciar_secuencia_conteo():
	if carrera_iniciada: return
	carrera_iniciada = true
	if label_inicio:
		label_inicio.hide()
	print("Cartel 'Toca para iniciar' (Contador2) ocultado con éxito.")
	if contador_sprite:
		contador_sprite.show()
		fase_conteo = 3
		contador_sprite.play("3")
		temporizador_conteo.start()

func _on_segundo_conteo_timeout():
	if fase_conteo == 3:
		fase_conteo = 2
		if contador_sprite: contador_sprite.play("2")
	elif fase_conteo == 2:
		fase_conteo = 1
		if contador_sprite: contador_sprite.play("1")
	elif fase_conteo == 1:
		fase_conteo = 0
		if contador_sprite: contador_sprite.play("Go")

		if jugador and jugador.has_method("permitir_movimiento"):
			jugador.permitir_movimiento()

		if rival_1 and rival_1.has_method("permitir_movimiento"):
			rival_1.permitir_movimiento()
		if rival_2 and rival_2.has_method("permitir_movimiento"):
			rival_2.permitir_movimiento()

		temporizador_conteo.wait_time = 0.5
	elif fase_conteo == 0:
		temporizador_conteo.stop()
		if contador_sprite: contador_sprite.hide()


func finalizar_carrera():
	if carrera_finalizada: return

	if alguien_llego_este_frame:

		evaluar_resolucion_meta("empate")
		return

	alguien_llego_este_frame = true
	ganador_detectado = "jugador"


	await get_tree().physics_frame

	if alguien_llego_este_frame and ganador_detectado == "jugador":
		evaluar_resolucion_meta("victoria")


func mostrar_popup_derrota(apodo_rival_ganador: String = "Rival"):
	if carrera_finalizada: return

	if alguien_llego_este_frame:
		evaluar_resolucion_meta("empate")
		return

	alguien_llego_este_frame = true
	ganador_detectado = apodo_rival_ganador

	await get_tree().physics_frame

	if alguien_llego_este_frame and ganador_detectado == apodo_rival_ganador:
		evaluar_resolucion_meta("derrota")


func evaluar_resolucion_meta(resultado: String):
	if carrera_finalizada: return
	carrera_finalizada = true


	if jugador: jugador.puede_moverse = false
	if rival_1: rival_1.puede_moverse = false
	if rival_2: rival_2.puede_moverse = false


	if popup_victoria: popup_victoria.hide()
	if popup_derrota: popup_derrota.hide()
	if popup_empate: popup_empate.hide()

	match resultado:
		"victoria":
			print("[Resultado] Victoria limpia del jugador.")
			turno_ganar_rival = false
			if popup_victoria: popup_victoria.mostrar_popup_victoria()
		"derrota":
			print("[Resultado] Derrota. Ganador: ", ganador_detectado)
			if rival_1 and ganador_detectado == rival_1.apodo_uma:
				turno_ganar_rival = true
			else:
				turno_ganar_rival = false
			if popup_derrota:
				if popup_derrota.has_method("mostrar_popup_derrota"):
					popup_derrota.mostrar_popup_derrota(ganador_detectado)
				else:
					popup_derrota.show()
		"empate":
			print("[Resultado] ¡Empate técnico detectado en meta!")
			if popup_empate:
				if popup_empate.has_method("mostrar_popup_empate"):
					popup_empate.mostrar_popup_empate()
				else:
					popup_empate.show()

func aplicar_alternancia_turnos():
	print("[Alternancia] Sistema preparado. Turno_ganar_rival = ", turno_ganar_rival)

func inyectar_stats_a_rivales():
	var id_carrera = "f1"
	if CarreraManager and CarreraManager.carrera_id != "":
		id_carrera = CarreraManager.carrera_id.to_lower()

	if not tabla_carreras_fijas.has(id_carrera):
		id_carrera = "f1"

	var datos_base = tabla_carreras_fijas[id_carrera]
	var stats_impulso = datos_base["impulso"]
	var stats_maxima = datos_base["velocidad_maxima"]

	var r1_delay = 0.0
	var r2_delay = 0.0

	if not turno_ganar_rival:
		r1_delay = 0.11
		r2_delay = 0.14
	else:
		r2_delay = 0.11
		r1_delay = 0.14

	if rival_1:
		rival_1.impulso = stats_impulso
		rival_1.velocidad_maxima = stats_maxima
		rival_1.delay_base = r1_delay

	if rival_2:
		rival_2.impulso = stats_impulso
		rival_2.velocidad_maxima = stats_maxima
		rival_2.delay_base = r2_delay

func configurar_entorno_y_rivales():
	var dif = CarreraManager.dificultad_elegida
	var jugador_uma = CarreraManager.uma_seleccionada
	var pool_facil = ["Special", "Elcondor", "Grass", "Teio", "Golshi"]
	var pool_normal = ["Agnes", "Satono", "Kitasan", "Still"]
	var pool_dificil = ["Rudolf", "Oguri", "Narita"]
	var pool_filtrado = []

	set_visibilidad_capa("facil", false)
	set_visibilidad_capa("normal", false)
	set_visibilidad_capa("dificil", false)

	if dif == "facil":
		set_visibilidad_capa("facil", true)
		pool_filtrado = pool_facil.duplicate()
	elif dif == "normal":
		set_visibilidad_capa("normal", true)
		pool_filtrado = pool_normal.duplicate()
	elif dif == "dificil":
		set_visibilidad_capa("dificil", true)
		pool_filtrado = pool_dificil.duplicate()

	if pool_filtrado.has(jugador_uma):
		pool_filtrado.erase(jugador_uma)

	pool_filtrado.shuffle()

	var seleccionado_rival1 = ""
	var seleccionado_rival2 = ""

	if pool_filtrado.size() >= 2:
		seleccionado_rival1 = pool_filtrado[0]
		seleccionado_rival2 = pool_filtrado[1]
	elif pool_filtrado.size() == 1:
		seleccionado_rival1 = pool_filtrado[0]
		seleccionado_rival2 = "Agnes" if jugador_uma != "Agnes" else "Satono"
	else:
		if dif == "dificil":
			seleccionado_rival1 = "Rudolf" if jugador_uma != "Rudolf" else "Narita"
			seleccionado_rival2 = "Narita" if jugador_uma != "Narita" else "Oguri"
		elif dif == "normal":
			seleccionado_rival1 = "Agnes" if jugador_uma != "Agnes" else "Satono"
			seleccionado_rival2 = "Satono" if jugador_uma != "Satono" else "Kitasan"
		else:
			seleccionado_rival1 = "Special" if jugador_uma != "Special" else "Grass"
			seleccionado_rival2 = "Elcondor" if jugador_uma != "Elcondor" else "Golshi"

	CarreraManager.guardar_rivales_seleccionados(seleccionado_rival1, seleccionado_rival2)

	if rival_1 and rival_1.has_method("inicializar_rival"):
		rival_1.inicializar_rival(seleccionado_rival1)
	if rival_2 and rival_2.has_method("inicializar_rival"):
		rival_2.inicializar_rival(seleccionado_rival2)

func set_visibilidad_capa(tipo: String, valor: bool):
	if tipo == "facil":
		fondo_facil.visible = valor;barda_facil.visible = valor;gradas_facil.visible = valor
	elif tipo == "normal":
		fondo_normal.visible = valor;barda_normal.visible = valor;gradas_normal.visible = valor
	elif tipo == "dificil":
		fondo_dificil.visible = valor;barda_dificil.visible = valor;gradas_dificil.visible = valor

func _enviar_latido_carrera():
	if Network.usuario_logueado != "": Network.actualizar_latido(Network.usuario_logueado)

func _on_pausa_pressed() -> void :
	if popup_pausa: popup_pausa.mostrar_popup_pausa()

func _on_paso_i_pressed() -> void :
	if not carrera_iniciada:
		iniciar_secuencia_conteo()
	else:
		if jugador and jugador.has_method("registrar_paso"):
			jugador.registrar_paso("izquierda")

func _on_paso_i_2_pressed() -> void :
	if not carrera_iniciada:
		iniciar_secuencia_conteo()
	else:
		if jugador and jugador.has_method("registrar_paso"):
			jugador.registrar_paso("derecha")
