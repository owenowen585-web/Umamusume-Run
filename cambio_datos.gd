extends Panel


@onready var edit_nombre: LineEdit = $Nombre
@onready var edit_contrasena: LineEdit = $Contraseña
@onready var edit_url: LineEdit = $Url


@onready var popup_usuario_existe: Panel = $PopupUsuarioexistente
@onready var popup_confir: Panel = $Popupconfir


var datos_preparados: Dictionary = {}

func _ready() -> void :
	if is_instance_valid(popup_usuario_existe):
		popup_usuario_existe.visible = false
	if is_instance_valid(popup_confir):
		popup_confir.visible = false

func limpiar_campos() -> void :
	if edit_nombre: edit_nombre.text = ""
	if edit_contrasena: edit_contrasena.text = ""
	if edit_url: edit_url.text = ""
	datos_preparados.clear()


func _on_cancelar_pressed() -> void :
	print("[CambioDatos] Cerrando panel principal de edición.")
	limpiar_campos()
	self.visible = false


func _on_confirmar_pressed() -> void :
	var nuevo_nombre = edit_nombre.text.strip_edges()
	var nueva_contra = edit_contrasena.text.strip_edges()
	var nueva_url = edit_url.text.strip_edges()

	if nuevo_nombre == "" and nueva_contra == "" and nueva_url == "":
		print("[CambioDatos] Campos vacíos, cancelando flujo.")
		self.visible = false
		return

	datos_preparados.clear()


	if nuevo_nombre != "":
		print("[CambioDatos] Validando disponibilidad del documento de usuario: ", nuevo_nombre)

		var respuesta = await Network.consultar_documento("usuarios", nuevo_nombre)

		if respuesta.status == 200 and Network.usuario_logueado != nuevo_nombre:
			print("[Alerta] Nombre de usuario ocupado en Firebase. Mostrando PopupUsuarioexiste.")
			if is_instance_valid(popup_usuario_existe):
				if popup_usuario_existe.has_method("mostrar_popup"):
					popup_usuario_existe.mostrar_popup()
				elif popup_usuario_existe.has_method("abrir_popup"):
					popup_usuario_existe.abrir_popup()
				else:
					popup_usuario_existe.show()
					popup_usuario_existe.move_to_front()
			return
		else:
			datos_preparados["nombre"] = nuevo_nombre


	if nueva_contra != "":
		datos_preparados["password"] = nueva_contra

	if nueva_url != "":
		datos_preparados["url"] = nueva_url


	if not datos_preparados.is_empty():
		print("[CambioDatos] Datos validados con éxito. Esperando confirmación final...")
		if is_instance_valid(popup_confir):
			if popup_confir.has_method("mostrar_popup"):
				popup_confir.mostrar_popup()
			elif popup_confir.has_method("abrir_popup"):
				popup_confir.abrir_popup()
			else:
				popup_confir.show()
				popup_confir.move_to_front()


func aplicar_cambios_servidor() -> void :
	if datos_preparados.is_empty():
		return

	print("[CambioDatos] Procesando cambios de perfil en Firebase...")
	var usuario_actual = Network.usuario_logueado


	if datos_preparados.has("nombre") and datos_preparados["nombre"] != usuario_actual:
		var nuevo_usuario = datos_preparados["nombre"]
		print("[CambioDatos] Detectado cambio de nombre. Migrando ID de documento de '", usuario_actual, "' a '", nuevo_usuario, "'")


		var nuevos_campos_completos = Network.datos_usuario_cache.duplicate(true)


		for clave in datos_preparados.keys():
			if clave == "nombre":
				nuevos_campos_completos["nombre"] = {"stringValue": datos_preparados["nombre"]}
			elif clave == "password":
				nuevos_campos_completos["password"] = {"stringValue": datos_preparados["password"]}
			elif clave == "url":
				nuevos_campos_completos["url"] = {"stringValue": datos_preparados["url"]}


		var cuerpo = {"fields": nuevos_campos_completos}
		var url_registro = Network.BASE_URL + "usuarios?documentId=" + nuevo_usuario + "&key=" + Network.API_KEY
		var headers = ["Content-Type: application/json"]


		var http_migrar = HTTPRequest.new()
		add_child(http_migrar)
		var err = http_migrar.request(url_registro, headers, HTTPClient.METHOD_POST, JSON.stringify(cuerpo))
		if err == OK:
			await http_migrar.request_completed
		http_migrar.queue_free()


		var url_borrar = Network.BASE_URL + "usuarios/" + usuario_actual + "?key=" + Network.API_KEY
		var http_borrar = HTTPRequest.new()
		add_child(http_borrar)
		http_borrar.request(url_borrar, headers, HTTPClient.METHOD_DELETE)
		await http_borrar.request_completed
		http_borrar.queue_free()


		Network.usuario_logueado = nuevo_usuario
		Network.datos_usuario_cache = nuevos_campos_completos


	else:
		await Network.actualizar_multiples_campos(usuario_actual, datos_preparados)

		for clave in datos_preparados.keys():
			Network.datos_usuario_cache[clave] = {"stringValue": datos_preparados[clave]}


	var nodo_perfil = get_parent()
	if is_instance_valid(nodo_perfil):
		if nodo_perfil.has_node("Nombre"):
			nodo_perfil.get_node("Nombre").text = Network.usuario_logueado

		if nodo_perfil.has_method("actualizar_interfaz_perfil"):
			nodo_perfil.actualizar_interfaz_perfil()

	print("[CambioDatos] ¡Cambio de datos y alineación de ID completados con éxito!")
	limpiar_campos()
