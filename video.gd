extends TextureButton


@onready var popup_mi_video: Panel = get_node_or_null("../../Popupmivideo")

func _ready() -> void :

	if not self.pressed.is_connected(_on_video_button_pressed):
		self.pressed.connect(_on_video_button_pressed)

func _on_video_button_pressed() -> void :
	if is_instance_valid(popup_mi_video):

		popup_mi_video.z_index = 130
		popup_mi_video.top_level = true


		if popup_mi_video.has_method("mostrar_popup"):
			popup_mi_video.mostrar_popup()
		elif popup_mi_video.has_method("abrir_popup"):
			popup_mi_video.abrir_popup()
		else:
			popup_mi_video.show()

		print("[Botón] Abriendo de forma remota el popup de video ($Popupmivideo).")
	else:
		print("[Error Botón] No se pudo localizar el nodo en la ruta '../../Popupmivideo'.")
