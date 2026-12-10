extends Panel

@onready var popup_umas_carreras = get_node_or_null("UmasCarreras")
@onready var menu_control = get_node_or_null("Control")

func _ready() -> void :
	self.hide()
	set_elementos_menu_visibles(true)
	if popup_umas_carreras:
		popup_umas_carreras.hide()

func configurar_carrera_dificil(id: String, coins: int, puntos: int, nivel: String):
	CarreraManager.dificultad_elegida = "dificil"
	CarreraManager.carrera_id = id
	CarreraManager.recompensa_coins = coins
	CarreraManager.recompensa_puntos = puntos
	CarreraManager.nivel_recomendado = nivel

	print("Carrera G1 Seleccionada: ", id, " | Recompensa: ", coins, " UmaCoins")

	if popup_umas_carreras:
		set_elementos_menu_visibles(false)
		popup_umas_carreras.show()

		var pantalla_raiz = get_parent()
		if pantalla_raiz and pantalla_raiz.has_method("set_menu_principal_visible"):
			pantalla_raiz.set_menu_principal_visible(false)
	else:
		print("Error: No se encontró el nodo 'UmasCarreras' en CarrerasDificiles")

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


func _on_carrera_d_1_pressed() -> void : configurar_carrera_dificil("D1", 80, 40, "S o Superior")
func _on_carrera_d_2_pressed() -> void : configurar_carrera_dificil("D2", 100, 45, "s2 o Superior")
func _on_carrera_d_3_pressed() -> void : configurar_carrera_dificil("D3", 150, 50, "ss2 o Superior")

func _on_cancelar_pressed() -> void :
	set_elementos_menu_visibles(true)
	self.hide()
	var pantalla_raiz = get_parent()
	if pantalla_raiz and pantalla_raiz.has_method("set_menu_principal_visible"):
		pantalla_raiz.set_menu_principal_visible(true)
