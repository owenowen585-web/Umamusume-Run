extends Panel

@onready var popup_umas_carreras = get_node_or_null("UmasCarreras")
@onready var menu_control = get_node_or_null("Control")

func _ready() -> void :
	self.hide()
	set_elementos_menu_visibles(true)
	if popup_umas_carreras:
		popup_umas_carreras.hide()

func configurar_carrera_normal(id: String, coins: int, puntos: int, nivel: String):
	CarreraManager.dificultad_elegida = "normal"
	CarreraManager.carrera_id = id
	CarreraManager.recompensa_coins = coins
	CarreraManager.recompensa_puntos = puntos
	CarreraManager.nivel_recomendado = nivel

	print("Carrera Normal Seleccionada: ", id, " | Nivel: ", nivel)

	if popup_umas_carreras:
		set_elementos_menu_visibles(false)
		popup_umas_carreras.show()

		var pantalla_raiz = get_parent()
		if pantalla_raiz and pantalla_raiz.has_method("set_menu_principal_visible"):
			pantalla_raiz.set_menu_principal_visible(false)
	else:
		print("Error: No se encontró el nodo 'UmasCarreras' dentro de CarrerasNormales")

func set_elementos_menu_visibles(valor: bool):
	if menu_control:
		menu_control.visible = valor

	for hijo in get_children():
		if hijo != popup_umas_carreras and hijo != menu_control:
			if hijo is CanvasItem:
				hijo.visible = valor

	if valor:
		self.self_modulate.a = 1.0
	else:
		self.self_modulate.a = 0.0


func _on_carrera_n_1_pressed() -> void : configurar_carrera_normal("N1", 60, 20, "B o Superior")
func _on_carrera_n_2_pressed() -> void : configurar_carrera_normal("N2", 60, 25, "b2 o Superior")
func _on_carrera_n_3_pressed() -> void : configurar_carrera_normal("N3", 60, 30, "A o Superior")
func _on_carrera_n_4_pressed() -> void : configurar_carrera_normal("N4", 75, 35, "a2 o Superior")

func _on_cancelar_pressed() -> void :
	set_elementos_menu_visibles(true)
	self.hide()
	var pantalla_raiz = get_parent()
	if pantalla_raiz and pantalla_raiz.has_method("set_menu_principal_visible"):
		pantalla_raiz.set_menu_principal_visible(true)
