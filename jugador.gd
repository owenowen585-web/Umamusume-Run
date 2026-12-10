extends Node2D


@onready var contenedor = $Contenedor


var sprite_cuerpo: AnimatedSprite2D = null
var sprite_pelo: AnimatedSprite2D = null


var puede_moverse = false
var velocidad = 0.0
var velocidad_maxima = 1000.0
var friccion = 6.0
var impulso = 300.0


var ultimo_boton = ""
var fase_carrera = "inicio"
var apodo_uma = ""
var modo_maximo_activado = false

func _ready() -> void :
	apodo_uma = CarreraManager.uma_seleccionada


	cargar_personaje_dinamico()


	calibrar_velocidad_por_puntos()

	reproducir_animacion("default", true)
	print("Jugador listo. Uma: ", apodo_uma)

func cargar_personaje_dinamico():
	var nombre_archivo = ""
	match apodo_uma:
		"Oguri": nombre_archivo = "oguri_cap"
		"Agnes": nombre_archivo = "agnes_tachyon"
		"Narita": nombre_archivo = "narita_brian"
		"Rudolf": nombre_archivo = "symboli_rudolf"
		"Kitasan": nombre_archivo = "kitasan_black"
		"Satono": nombre_archivo = "satono_diamond"
		"Still": nombre_archivo = "still_in_love"
		"Special": nombre_archivo = "special_week"
		"Grass": nombre_archivo = "grass_wonder"
		"Elcondor": nombre_archivo = "el_condor_pasa"
		"Golshi": nombre_archivo = "gold_ship"
		"Teio": nombre_archivo = "tokai_teio"
		_: nombre_archivo = apodo_uma.to_lower()

	var ruta_escena = "res://Personajes/" + nombre_archivo + ".tscn"

	if ResourceLoader.exists(ruta_escena):
		var escena_cargada = load(ruta_escena)
		var instancia = escena_cargada.instantiate()
		contenedor.add_child(instancia)

		instancia.scale = Vector2(1, 1)

		var nodo_mov = instancia.get_node_or_null("movimiento")
		if nodo_mov:
			sprite_cuerpo = nodo_mov as AnimatedSprite2D
			if nodo_mov.has_node("pelo"):
				sprite_pelo = nodo_mov.get_node("pelo") as AnimatedSprite2D
		else:
			sprite_cuerpo = instancia.get_node_or_null("Cuerpo") as AnimatedSprite2D
			sprite_pelo = instancia.get_node_or_null("Pelo") as AnimatedSprite2D

		print("Personaje instanciado correctamente. Archivo: ", nombre_archivo)
	else:
		print("Error crítico: No existe el archivo de personaje en: ", ruta_escena)

func calibrar_velocidad_por_puntos():
	var puntos = 0
	var stat_key = apodo_uma + "Stats"

	if Network.datos_usuario_cache.has(stat_key):
		var valor_v = Network.datos_usuario_cache[stat_key]
		puntos = int(valor_v.get("doubleValue", valor_v.get("integerValue", 0)))

	if puntos >= 1200:
		impulso = 700.0;velocidad_maxima = 3500.0
	elif puntos >= 1150:
		impulso = 650.0;velocidad_maxima = 3200.0
	elif puntos >= 1100:
		impulso = 570.0;velocidad_maxima = 2850.0
	elif puntos >= 1000:
		impulso = 530.0;velocidad_maxima = 2700.0
	elif puntos >= 900:
		impulso = 490.0;velocidad_maxima = 2550.0
	elif puntos >= 800:
		impulso = 450.0;velocidad_maxima = 2400.0
	elif puntos >= 700:
		impulso = 410.0;velocidad_maxima = 2250.0
	elif puntos >= 600:
		impulso = 370.0;velocidad_maxima = 2100.0
	elif puntos >= 500:
		impulso = 330.0;velocidad_maxima = 1950.0
	elif puntos >= 450:
		impulso = 290.0;velocidad_maxima = 1800.0
	elif puntos >= 400:
		impulso = 250.0;velocidad_maxima = 1650.0
	elif puntos >= 350:
		impulso = 220.0;velocidad_maxima = 1500.0
	elif puntos >= 300:
		impulso = 190.0;velocidad_maxima = 1350.0
	elif puntos >= 250:
		impulso = 160.0;velocidad_maxima = 1200.0
	elif puntos >= 200:
		impulso = 140.0;velocidad_maxima = 1050.0
	elif puntos >= 150:
		impulso = 120.0;velocidad_maxima = 900.0
	elif puntos >= 100:
		impulso = 110.0;velocidad_maxima = 750.0
	else:
		impulso = 100.0;velocidad_maxima = 600.0

	print("Configuración de Movimiento -> Uma: ", apodo_uma, " | Puntos: ", puntos)

func permitir_movimiento():
	puede_moverse = true
	reproducir_animacion("correr", true)

func _process(delta: float) -> void :
	if not puede_moverse: return

	if Input.is_action_just_pressed("ui_left"): _on_paso_i_pressed()
	if Input.is_action_just_pressed("ui_right"): _on_paso_i_2_pressed()

	if velocidad > 0:
		position.y -= velocidad * delta
		velocidad = lerp(velocidad, 0.0, friccion * delta)



func registrar_paso(direccion: String) -> void :
	if not puede_moverse: return
	if direccion == "izquierda" and ultimo_boton != "izq":
		ultimo_boton = "izq"
		dar_impulso()
	elif direccion == "derecha" and ultimo_boton != "der":
		ultimo_boton = "der"
		dar_impulso()

func _on_paso_i_pressed() -> void :
	if not puede_moverse: return
	registrar_paso("izquierda")

func _on_paso_i_2_pressed() -> void :
	if not puede_moverse: return
	registrar_paso("derecha")

func dar_impulso():
	velocidad = min(velocidad + impulso, velocidad_maxima)


func _on_area_2d_area_entered(area: Area2D) -> void :
	if "Finalcarrera" in area.name or "Meta" in area.name or area.is_in_group("Meta"):
		if fase_carrera != "final":
			fase_carrera = "final"
			puede_moverse = false
			velocidad = 0
			reproducir_animacion("default", true)
			print("Meta alcanzada por el Jugador con éxito.")

			var escena_carrera = get_parent()
			if escena_carrera and escena_carrera.has_method("finalizar_carrera"):
				escena_carrera.finalizar_carrera()

	elif ("MitadCarrera" in area.name or area.is_in_group("Mitad")) and not modo_maximo_activado:
		modo_maximo_activado = true
		fase_carrera = "mitad"
		reproducir_animacion("maximo", true)


func reproducir_animacion(tipo: String, loop: bool):
	var tipo_ajustado = tipo
	if tipo == "correr":
		tipo_ajustado = "Correr"
	elif tipo == "maximo":
		tipo_ajustado = "Maximo"
	elif tipo == "default":
		tipo_ajustado = "Default"

	var anim = apodo_uma + tipo_ajustado

	var fps_objetivo = 10.0
	if tipo == "correr":
		fps_objetivo = 10.0
	elif tipo == "maximo":
		fps_objetivo = 20.0
	elif tipo == "default":
		fps_objetivo = 8.0

	if sprite_cuerpo:
		var tiene_anim_compuesta = sprite_cuerpo.sprite_frames.has_animation(anim)
		var tiene_anim_simple = sprite_cuerpo.sprite_frames.has_animation(tipo_ajustado) or sprite_cuerpo.sprite_frames.has_animation(tipo)
		var anim_simple_a_usar = tipo_ajustado if sprite_cuerpo.sprite_frames.has_animation(tipo_ajustado) else tipo

		if tiene_anim_compuesta:
			if sprite_cuerpo.animation == anim and sprite_cuerpo.is_playing():
				return

			sprite_cuerpo.sprite_frames.set_animation_loop(anim, loop)
			sprite_cuerpo.sprite_frames.set_animation_speed(anim, fps_objetivo)
			sprite_cuerpo.play(anim)

			if sprite_pelo and sprite_pelo.sprite_frames.has_animation(anim):
				sprite_pelo.sprite_frames.set_animation_loop(anim, loop)
				sprite_pelo.sprite_frames.set_animation_speed(anim, fps_objetivo)
				sprite_pelo.play(anim)

		elif tiene_anim_simple:
			if sprite_cuerpo.animation == anim_simple_a_usar and sprite_cuerpo.is_playing():
				return

			sprite_cuerpo.sprite_frames.set_animation_loop(anim_simple_a_usar, loop)
			sprite_cuerpo.sprite_frames.set_animation_speed(anim_simple_a_usar, fps_objetivo)
			sprite_cuerpo.play(anim_simple_a_usar)

			if sprite_pelo and sprite_pelo.sprite_frames.has_animation(anim_simple_a_usar):
				sprite_pelo.sprite_frames.set_animation_loop(anim_simple_a_usar, loop)
				sprite_pelo.sprite_frames.set_animation_speed(anim_simple_a_usar, fps_objetivo)
				sprite_pelo.play(anim_simple_a_usar)
	else:
		print("   [ERROR] 'sprite_cuerpo' es NULL en el momento de reproducir.")
