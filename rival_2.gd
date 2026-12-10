extends Node2D


@onready var contenedor = $Contenedor

var sprite_cuerpo: AnimatedSprite2D = null
var sprite_pelo: AnimatedSprite2D = null


var puede_moverse = false
var velocidad = 0.0
var friccion = 6.0

var velocidad_maxima = 1000.0
var impulso = 300.0
var delay_base = 0.12


var fase_carrera = "inicio"
var apodo_uma = ""
var modo_maximo_activado = false
var tiempo_proximo_paso = 0.0
var alternancia_boton = false

func _ready() -> void :
	if apodo_uma == "":
		if CarreraManager.has_method("obtener_rival_2"):
			inicializar_rival(CarreraManager.obtener_rival_2())
		else:
			inicializar_rival("Golshi")

func inicializar_rival(nuevo_nombre: String):
	apodo_uma = nuevo_nombre
	for n in contenedor.get_children():
		n.queue_free()

	cargar_personaje_dinamico()
	reproducir_animacion("default", true)
	print("Rival 2 listo y esperando inyección estática. Uma: ", apodo_uma)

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

func permitir_movimiento():
	puede_moverse = true
	reproducir_animacion("correr", true)

func _process(delta: float) -> void :
	if not puede_moverse: return

	tiempo_proximo_paso -= delta
	if tiempo_proximo_paso <= 0.0:
		dar_impulso()

		tiempo_proximo_paso = delay_base
		alternancia_boton = not alternancia_boton

	if velocidad > 0:
		position.y -= velocidad * delta
		velocidad = lerp(velocidad, 0.0, friccion * delta)

func dar_impulso():
	velocidad = min(velocidad + impulso, velocidad_maxima)

func _on_area_2d_area_entered(area: Area2D) -> void :
	if area.name == "Finalcarrera" or area.name == "Meta":
		if fase_carrera != "final":
			fase_carrera = "final"
			puede_moverse = false
			velocidad = 0
			reproducir_animacion("default", true)

			var escena_carrera = get_parent()

			if escena_carrera and escena_carrera.has_method("mostrar_popup_derrota"):
				escena_carrera.mostrar_popup_derrota(apodo_uma)

	elif area.name == "MitadCarrera" and not modo_maximo_activado:
		modo_maximo_activado = true
		fase_carrera = "mitad"
		reproducir_animacion("maximo", true)

func reproducir_animacion(tipo: String, loop: bool):
	var tipo_ajustado = tipo
	if tipo == "correr": tipo_ajustado = "Correr"
	elif tipo == "maximo": tipo_ajustado = "Maximo"
	elif tipo == "default": tipo_ajustado = "Default"

	var anim = apodo_uma + tipo_ajustado
	var fps_objetivo = 10.0 if tipo == "correr" else (20.0 if tipo == "maximo" else 8.0)

	if sprite_cuerpo:
		var tiene_anim_compuesta = sprite_cuerpo.sprite_frames.has_animation(anim)
		var tiene_anim_simple = sprite_cuerpo.sprite_frames.has_animation(tipo_ajustado) or sprite_cuerpo.sprite_frames.has_animation(tipo)
		var anim_simple_a_usar = tipo_ajustado if sprite_cuerpo.sprite_frames.has_animation(tipo_ajustado) else tipo

		if tiene_anim_compuesta:
			if sprite_cuerpo.animation == anim and sprite_cuerpo.is_playing(): return
			sprite_cuerpo.sprite_frames.set_animation_loop(anim, loop)
			sprite_cuerpo.sprite_frames.set_animation_speed(anim, fps_objetivo)
			sprite_cuerpo.play(anim)
			if sprite_pelo and sprite_pelo.sprite_frames.has_animation(anim):
				sprite_pelo.sprite_frames.set_animation_loop(anim, loop)
				sprite_pelo.sprite_frames.set_animation_speed(anim, fps_objetivo)
				sprite_pelo.play(anim)
		elif tiene_anim_simple:
			if sprite_cuerpo.animation == anim_simple_a_usar and sprite_cuerpo.is_playing(): return
			sprite_cuerpo.sprite_frames.set_animation_loop(anim_simple_a_usar, loop)
			sprite_cuerpo.sprite_frames.set_animation_speed(anim_simple_a_usar, fps_objetivo)
			sprite_cuerpo.play(anim_simple_a_usar)
			if sprite_pelo and sprite_pelo.sprite_frames.has_animation(anim_simple_a_usar):
				sprite_pelo.sprite_frames.set_animation_loop(anim_simple_a_usar, loop)
				sprite_pelo.sprite_frames.set_animation_speed(anim_simple_a_usar, fps_objetivo)
				sprite_pelo.play(anim_simple_a_usar)
