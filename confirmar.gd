extends Button

const MENU_PATH = "res://menu.tscn"


@onready var popup_inicio = get_node_or_null("../PopupInicio sesion")
@onready var popup_error = get_node_or_null("../PopupErrorDatos")
@onready var popup_inexistente = get_node_or_null("../PopupUsuarioInexistente")
@onready var popup_vacios = get_node_or_null("../PopupDatosFaltantes")
@onready var popup_activo = get_node_or_null("../PopupUsuarioActivo")

@onready var edit_entrenador = get_node("../Entrenador")
@onready var edit_pass = get_node("../Contraseña")

func _ready() -> void :
	if not self.pressed.is_connected(_on_confirmar_pressed):
		self.pressed.connect(_on_confirmar_pressed)


	if popup_inicio:
		if not popup_inicio.confirmado.is_connected(_on_finalizar_login):
			popup_inicio.confirmado.connect(_on_finalizar_login)
		if not popup_inicio.cancelado.is_connected(_on_cancelar_login):
			popup_inicio.cancelado.connect(_on_cancelar_login)

func _on_confirmar_pressed() -> void :
	var input_usuario = edit_entrenador.text.strip_edges()
	var input_password = edit_pass.text.strip_edges()


	if input_usuario == "" or input_password == "":
		quitar_foco_teclado()
		if popup_vacios: popup_vacios.show()
		return

	quitar_foco_teclado()


	var respuesta = await Network.consultar_documento("usuarios", input_usuario)

	if respuesta.status == 200:
		var fields = respuesta.data.get("fields", {})
		var password_en_nube = fields.get("password", {}).get("stringValue", "")
		var esta_activo = fields.get("activo", {}).get("booleanValue", false)
		var ultimo_acceso = float(fields.get("ultimoAcceso", {}).get("doubleValue", 0))


		if input_password == password_en_nube:

			if esta_activo:
				var diferencia = Time.get_unix_time_from_system() - ultimo_acceso
				if diferencia < 30:
					if popup_activo: popup_activo.show()
					return


			Network.usuario_logueado = input_usuario


			var campos_para_actualizar = {
				"activo": true, 
				"ultimoAcceso": Time.get_unix_time_from_system()
			}

			await Network.actualizar_sesion_login(input_usuario, campos_para_actualizar)

			limpiar_campos_texto()
			if popup_inicio: popup_inicio.show()
		else:
			if popup_error: popup_error.show()
	elif respuesta.status == 404:
		limpiar_campos_texto()
		if popup_inexistente: popup_inexistente.show()
	else:
		print("Error de conexión con Firebase")

func _on_finalizar_login():
	get_tree().change_scene_to_file(MENU_PATH)

func _on_cancelar_login():
	edit_entrenador.grab_focus()

func quitar_foco_teclado():
	edit_entrenador.release_focus()
	edit_pass.release_focus()

func limpiar_campos_texto():
	edit_entrenador.text = ""
	edit_pass.text = ""
