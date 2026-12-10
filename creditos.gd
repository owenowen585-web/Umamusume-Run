extends TextureButton



@onready var popup_creditos: Panel = get_node_or_null("../PopupCreditos")

func _ready() -> void :

	if not self.pressed.is_connected(_on_creditos_button_pressed):
		self.pressed.connect(_on_creditos_button_pressed)

func _on_creditos_button_pressed() -> void :
	if is_instance_valid(popup_creditos):

		popup_creditos.z_index = 120
		popup_creditos.top_level = true



		if popup_creditos.has_method("mostrar_popup"):
			popup_creditos.mostrar_popup()
		elif popup_creditos.has_method("abrir_popup"):
			popup_creditos.abrir_popup()
		else:
			popup_creditos.show()

		print("[Menú] Desplegando el popup de créditos ($PopupCreditos).")
	else:
		print("[Error Menú] No se encontró el nodo '../PopupCreditos' en la escena.")
