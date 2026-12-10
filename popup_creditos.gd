extends Panel


@onready var boton_cerrar: Button = $cerrar
@onready var boton_video: TextureButton = $Video



@onready var popup_mi_video: Panel = get_node_or_null("/root/Login/Popupmivideo")

func _ready() -> void :

	if is_instance_valid(boton_cerrar) and not boton_cerrar.pressed.is_connected(_on_cerrar_pressed):
		boton_cerrar.pressed.connect(_on_cerrar_pressed)


	if is_instance_valid(boton_video) and not boton_video.pressed.is_connected(_on_video_pressed):
		boton_video.pressed.connect(_on_video_pressed)


func _on_cerrar_pressed() -> void :
	print("[Popup Creditos] Cerrando panel de créditos.")
	self.visible = false


func _on_video_pressed() -> void :

	if popup_mi_video == null:
		popup_mi_video = get_tree().current_scene.get_node_or_null("Popupmivideo")


	if is_instance_valid(popup_mi_video):

		self.visible = false
		print("[Popup Creditos] Panel de créditos cerrado para dar paso al video.")


		popup_mi_video.z_index = 150
		popup_mi_video.top_level = true

		if popup_mi_video.has_method("mostrar_popup"):
			popup_mi_video.mostrar_popup()
		elif popup_mi_video.has_method("abrir_popup"):
			popup_mi_video.abrir_popup()
		else:
			popup_mi_video.show()

		print("[Popup Creditos] ¡Popupmivideo global abierto con éxito!")
	else:

		print("[Error Crítico] No se pudo localizar el 'Popupmivideo' global en la raíz. El panel de créditos se mantendrá abierto.")
