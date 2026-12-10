extends Panel

func _ready():
	hide()

func ejecutar_gacha() -> void :
	var uma = GachaManager.obtener_uma_aleatoria()
	var contenedor = get_node_or_null("Uma1")
	if contenedor == null: contenedor = get_node_or_null("1Uma1")

	if contenedor:
		GachaManager.instanciar_uma(uma, contenedor, Vector2(-10, -50), Vector2(4, 4))

		await GachaManager.procesar_puntos_firebase(uma)

func _on_confirmado_pressed() -> void :
	$Confirmado.disabled = true


	Network.datos_usuario_cache.clear()


	print("Popup1Tirada: Sincronizando datos finales con la caché global...")
	await Network.consultar_documento("usuarios", Network.usuario_logueado)


	if get_parent().get_parent().has_method("actualizar_texto_label"):
		get_parent().get_parent().actualizar_texto_label()

	get_parent().queue_free()
