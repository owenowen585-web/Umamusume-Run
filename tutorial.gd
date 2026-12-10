extends Control


@onready var boton_tutorial: TextureButton = $TextureButton
@onready var popup_tuto: Panel = $Popuptuto

func _ready() -> void :

	if is_instance_valid(popup_tuto):
		popup_tuto.visible = false


	if is_instance_valid(boton_tutorial):
		boton_tutorial.pressed.connect(_on_texture_button_pressed)



	var timer_latido = Timer.new()
	timer_latido.wait_time = 20.0
	timer_latido.autostart = true
	timer_latido.timeout.connect(_enviar_latido_tutorial)
	add_child(timer_latido)


func _enviar_latido_tutorial() -> void :
	if Network.usuario_logueado != "":
		print("[Tutorial] Enviando latido de actividad a Firebase...")
		Network.actualizar_latido(Network.usuario_logueado)


func _on_texture_button_pressed() -> void :
	if is_instance_valid(popup_tuto):

		popup_tuto.z_index = 100
		popup_tuto.top_level = true


		if popup_tuto.has_method("mostrar_popup"):
			popup_tuto.mostrar_popup()
		else:
			popup_tuto.show()

		print("[Tutorial] Abriendo el popup explicativo ($Popuptuto)")
