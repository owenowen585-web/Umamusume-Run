extends Panel


@onready var popup_confirmado: Panel = $Popupconfirmado


func _on_cancelar_pressed() -> void :
	print("[Popupconfir] Volviendo al panel de edición.")
	self.visible = false


func _on_confirmar_pressed() -> void :
	print("[Popupconfir] Procesando subida...");
	var nodo_padre = get_parent()

	if is_instance_valid(nodo_padre) and nodo_padre.has_method("aplicar_cambios_servidor"):



		if has_node("Label"): $Label.visible = false
		if has_node("Label2"): $Label2.visible = false
		if has_node("ok"): $ok.visible = false
		if has_node("Cancelar"): $Cancelar.visible = false
		if has_node("Confirmar"): $Confirmar.visible = false


		await nodo_padre.aplicar_cambios_servidor()


		if is_instance_valid(popup_confirmado):
			print("[Popupconfir] Mostrando Popupconfirmado de éxito.")
			popup_confirmado.show()
			popup_confirmado.move_to_front()
		else:
			print("[Error] No se encontró el nodo hijo $Popupconfirmado.")
			nodo_padre.visible = false
	else:
		print("[Error] No se pudo conectar con el método del panel superior.")
		self.visible = false


func mostrar_popup() -> void :
	self.show()
	self.move_to_front()

	if has_node("Label"): $Label.visible = true
	if has_node("Label2"): $Label2.visible = true
	if has_node("ok"): $ok.visible = true
	if has_node("Cancelar"): $Cancelar.visible = true
	if has_node("Confirmar"): $Confirmar.visible = true
	if is_instance_valid(popup_confirmado):
		popup_confirmado.visible = false
