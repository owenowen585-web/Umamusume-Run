extends Button

@export var popup_vacios: Panel
@export var popup_existe: Panel
@export var popup_exito: Panel

@onready var edit_nombre = get_node("../Nombre")
@onready var edit_pass = get_node("../Contraseña2")
@onready var edit_url = get_node("../UrlImagen")

func _ready() -> void :
	if not popup_vacios: popup_vacios = get_node("../PopupDatosFaltantes")
	if not popup_existe: popup_existe = get_node("../PopupUsuarioexistente")
	if not popup_exito: popup_exito = get_node("../PopupUsuarioregistrado")

	if not self.pressed.is_connected(_on_registrar_pressed):
		self.pressed.connect(_on_registrar_pressed)

func _on_registrar_pressed() -> void :
	var nombre_ts = edit_nombre.text.strip_edges()
	var pass_ts = edit_pass.text.strip_edges()
	var url_ts = edit_url.text.strip_edges()

	if nombre_ts == "" or pass_ts == "":
		quitar_foco_teclado()
		if popup_vacios: popup_vacios.show()
		return

	quitar_foco_teclado()

	var consulta = await Network.consultar_documento("usuarios", nombre_ts)
	if consulta.status == 200:
		edit_nombre.text = ""
		if popup_existe: popup_existe.show()
		return


	var datos_nuevos = {
		"nombre": nombre_ts, 
		"password": pass_ts, 
		"url": url_ts if url_ts != "" else "default.png", 
		"UmaCoins": 150.0, 
		"activo": false, 
		"ultimoAcceso": Time.get_unix_time_from_system(), 

		"GolshiStats": 0.0, "GolshiPuntos": 0.0, 
		"TeioStats": 0.0, "TeioPuntos": 0.0, 
		"GrassStats": 0.0, "GrassPuntos": 0.0, 
		"SpecialStats": 0.0, "SpecialPuntos": 0.0, 
		"ElcondorStats": 0.0, "ElcondorPuntos": 0.0, 

		"AgnesStats": 0.0, "AgnesPuntos": 0.0, 
		"KitasanStats": 0.0, "KitasanPuntos": 0.0, 
		"SatonoStats": 0.0, "SatonoPuntos": 0.0, 
		"StillStats": 0.0, "StillPuntos": 0.0, 

		"RudolfStats": 0.0, "RudolfPuntos": 0.0, 
		"OguriStats": 0.0, "OguriPuntos": 0.0, 
		"NaritaStats": 0.0, "NaritaPuntos": 0.0
	}

	var registro = await Network.registrar_documento("usuarios", nombre_ts, datos_nuevos)

	if registro.status == 200:
		limpiar_todo_el_registro()
		if popup_exito: popup_exito.show()
	else:
		print("Error en el registro. Código: ", registro.status)

func quitar_foco_teclado():
	edit_nombre.release_focus()
	edit_pass.release_focus()
	edit_url.release_focus()

func limpiar_todo_el_registro():
	edit_nombre.text = ""
	edit_pass.text = ""
	edit_url.text = ""
