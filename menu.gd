extends Control

@onready var panel_menu = $PanelContainer
@onready var boton_tutorial = $PanelContainer / VBoxContainer / Tutorial
@onready var boton_perfil = $PanelContainer / VBoxContainer / Perfil
@onready var boton_volumen = $PanelContainer / VBoxContainer / Volumen
@onready var boton_cerrar = $PanelContainer / VBoxContainer / Cerrar
@onready var popup_cerrar = $PopupCerrarSesion
@onready var popup_tutorial = $Popuptutorial
@onready var popup_volumen = $PopupVolumen


@onready var pantallas = [
	get_node_or_null("Umamusumes"), 
	get_node_or_null("Carreras"), 
	get_node_or_null("Gacha"), 
	get_node_or_null("Tiendadecambio")
]

@onready var botones = [
	get_node_or_null("Botones_menu/Umas"), 
	get_node_or_null("Botones_menu/Carreras"), 
	get_node_or_null("Botones_menu/Gacha")
]

func _ready() -> void :
	for i in range(botones.size()):
		if botones[i]:
			botones[i].pressed.connect( func(): cambiar_pestana(i))

	boton_tutorial.pressed.connect(_on_tutorial_pressed)
	boton_perfil.pressed.connect(_on_perfil_pressed)
	boton_cerrar.pressed.connect(_on_cerrar_sesion_pressed)


	if boton_volumen:
		boton_volumen.pressed.connect(_on_volumen_pressed)

	panel_menu.visible = false
	if popup_cerrar:
		popup_cerrar.visible = false

	if popup_tutorial:
		popup_tutorial.visible = false

	if popup_volumen:
		popup_volumen.visible = false

	cambiar_pestana(0)

	var timer_latido = Timer.new()
	timer_latido.wait_time = 30.0
	timer_latido.autostart = true
	timer_latido.timeout.connect(_enviar_latido)
	add_child(timer_latido)

func _enviar_latido():
	if Network.usuario_logueado != "":
		Network.actualizar_latido(Network.usuario_logueado)

func cambiar_pestana(indice: int) -> void :
	for i in range(pantallas.size()):
		if is_instance_valid(pantallas[i]):
			pantallas[i].visible = (i == indice)

	for i in range(botones.size()):
		if is_instance_valid(botones[i]):
			var es_la_activa = (i == indice)
			botones[i].set_pressed_no_signal(es_la_activa)
			botones[i].mouse_filter = Control.MOUSE_FILTER_IGNORE if es_la_activa else Control.MOUSE_FILTER_STOP

	if (indice == 0 or indice == 3) and is_instance_valid(pantallas[indice]):
		if pantallas[indice].has_method("descargar_datos_y_actualizar_interfaz"):
			pantallas[indice].descargar_datos_y_actualizar_interfaz()



func _on_tienda_2_pressed() -> void :
	if is_instance_valid(pantallas[3]):
		cambiar_pestana(3)
		if botones[2]: botones[2].set_pressed_no_signal(true)
	else:
		print("Error: El nodo Tiendadecambio no se encuentra.")

func _on_gacharegreso_pressed() -> void :
	cambiar_pestana(2)



func _on_hambur_pressed() -> void :
	if not panel_menu.visible:
		panel_menu.visible = true
		panel_menu.modulate.a = 0
		create_tween().tween_property(panel_menu, "modulate:a", 1.0, 0.2)
	else:
		var tween = create_tween()
		tween.tween_property(panel_menu, "modulate:a", 0.0, 0.2)
		tween.finished.connect( func(): panel_menu.visible = false)

func _on_tutorial_pressed() -> void :
	panel_menu.visible = false
	get_tree().change_scene_to_file.call_deferred("res://tutorial.tscn")

func _on_perfil_pressed() -> void :
	panel_menu.visible = false

	get_tree().change_scene_to_file.call_deferred("res://perfil.tscn")

func _on_cerrar_sesion_pressed() -> void :
	panel_menu.visible = false
	if popup_cerrar:
		popup_cerrar.show()

func _on_confirmar_salida_final_pressed() -> void :
	if Network.usuario_logueado != "":
		var datos_salida = {"activo": false, "ultimoAcceso": Time.get_unix_time_from_system()}
		await Network.actualizar_sesion_login(Network.usuario_logueado, datos_salida)
		Network.usuario_logueado = ""
		get_tree().change_scene_to_file("res://login.tscn")


func _on_volumen_pressed() -> void :
	panel_menu.visible = false
	if popup_volumen:
		popup_volumen.show()
