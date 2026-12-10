extends Control


@onready var popups = [
	$Popup1, 
	$Popup2, 
	$Popup3, 
	$Popup4, 
	$Popup5, 
	$Popup6
]


@onready var label_nombre: Label = $Nombre
@onready var rect_foto: TextureButton = $Foto
@onready var popup_cambio_datos: Panel = $CambioDatos


var descargador_foto: HTTPRequest

func _ready() -> void :

	for p in popups:
		if is_instance_valid(p):
			p.visible = false

	if is_instance_valid(popup_cambio_datos):
		popup_cambio_datos.visible = false


	descargador_foto = HTTPRequest.new()
	add_child(descargador_foto)
	descargador_foto.request_completed.connect(_on_foto_web_descargada)


	if label_nombre:
		label_nombre.text = "Cargando datos..."


	if Network.usuario_logueado != "":
		if not Network.datos_usuario_cache.is_empty():
			print("[Perfil] Cargando datos directo desde la caché local...")
			actualizar_interfaz_perfil()
		else:
			print("[Perfil] Caché vacía, consultando en segundo plano...")

			_solicitar_datos_asincronos()


	var timer_latido = Timer.new()
	timer_latido.wait_time = 20.0
	timer_latido.autostart = true
	timer_latido.timeout.connect(_enviar_latido_perfil)
	add_child(timer_latido)


func _solicitar_datos_asincronos() -> void :
	var res = await Network.consultar_documento("usuarios", Network.usuario_logueado)
	if res.status == 200:
		actualizar_interfaz_perfil()
	else:
		if label_nombre:
			label_nombre.text = "Error al cargar"
		print("[Error Perfil] Error de red. Status: ", res.status)

func _enviar_latido_perfil() -> void :
	if Network.usuario_logueado != "":
		Network.actualizar_latido(Network.usuario_logueado)


func actualizar_interfaz_perfil() -> void :
	var fields = Network.datos_usuario_cache


	if fields.has("nombre") and label_nombre:
		var datos_nombre = fields["nombre"]
		label_nombre.text = datos_nombre.get("stringValue", "Sin Nombre")


	if fields.has("url") and rect_foto:
		var datos_url = fields["url"]
		var string_url = datos_url.get("stringValue", "")

		if string_url != "" and string_url != "default.png" and string_url.begins_with("http"):
			if "?" in string_url:
				string_url = string_url.split("?")[0]

			print("[Perfil] Descargando foto desde URL limpia: ", string_url)
			rect_foto.texture_normal = null

			var error = descargador_foto.request(string_url)
			if error != OK:
				print("[Error Perfil] No se pudo iniciar la petición HTTP: ", error)
		else:
			print("[Perfil] Usando foto por defecto Hachimi.")

func _on_foto_web_descargada(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void :
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		print("[Error Perfil] Error al obtener la imagen web.")
		return

	var imagen = Image.new()
	var error_formato = ERR_INVALID_DATA

	error_formato = imagen.load_png_from_buffer(body)
	if error_formato != OK:
		error_formato = imagen.load_jpg_from_buffer(body)
	if error_formato != OK:
		error_formato = imagen.load_webp_from_buffer(body)

	if error_formato == OK:
		var textura_perfil = ImageTexture.create_from_image(imagen)
		rect_foto.ignore_texture_size = true
		rect_foto.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		rect_foto.texture_normal = textura_perfil
		print("[Perfil] ¡Foto de usuario cargada exitosamente!")

func abrir_popup(indice: int) -> void :
	if indice >= 0 and indice < popups.size():
		var popup_seleccionado = popups[indice]
		if is_instance_valid(popup_seleccionado):
			popup_seleccionado.z_index = 100
			popup_seleccionado.top_level = true
			if popup_seleccionado.has_method("mostrar_popup"):
				popup_seleccionado.mostrar_popup()
			else:
				popup_seleccionado.show()

func _on_xd_1_pressed() -> void : abrir_popup(0)
func _on_xd_2_pressed() -> void : abrir_popup(1)
func _on_xd_3_pressed() -> void : abrir_popup(2)
func _on_xd_4_pressed() -> void : abrir_popup(3)
func _on_xd_5_pressed() -> void : abrir_popup(4)
func _on_xd_6_pressed() -> void : abrir_popup(5)

func _on_foto_pressed() -> void :
	if is_instance_valid(popup_cambio_datos):
		popup_cambio_datos.z_index = 100
		popup_cambio_datos.top_level = true
		if popup_cambio_datos.has_method("mostrar_popup"):
			popup_cambio_datos.mostrar_popup()
		else:
			popup_cambio_datos.show()
