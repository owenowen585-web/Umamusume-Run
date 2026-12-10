extends Panel

func _ready():
	hide()

func ejecutar_gacha() -> void :
	var posiciones = [
		Vector2(27, -32), Vector2(41, -25), Vector2(42, -33), 
		Vector2(61, -29), Vector2(211, -33)
	]

	for i in range(1, 6):
		var uma = GachaManager.obtener_uma_aleatoria()
		var nombre = "Uma" + str(i)
		var nodo = get_node_or_null(nombre)
		if nodo == null: nodo = get_node_or_null("uma" + str(i))

		if nodo:
			GachaManager.instanciar_uma(uma, nodo, posiciones[i - 1], Vector2(4, 4))

			await GachaManager.procesar_puntos_firebase(uma)

func _on_confirmado_pressed() -> void :
	$Confirmado.disabled = true


	Network.datos_usuario_cache.clear()


	print("Popup5Tiradas: Sincronizando datos finales de las 5 tiradas...")
	await Network.consultar_documento("usuarios", Network.usuario_logueado)


	if get_parent().get_parent().has_method("actualizar_texto_label"):
		get_parent().get_parent().actualizar_texto_label()

	get_parent().queue_free()
