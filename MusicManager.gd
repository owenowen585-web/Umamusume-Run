extends Node


var reproductor: AudioStreamPlayer
var tween_volumen: Tween


const RUTA_GUARDADO = "user://configuracion_audio.txt"


var biblioteca_musica = {
	"autenticacion": "res://Assets/musica/inicio.MP3", 
	"menu": "res://Assets/musica/menu.MP3", 
	"carrera": "res://Assets/musica/carrera.MP3"
}

var pista_actual: String = ""
var estado_actual: String = ""


var volumenes = {
	"autenticacion": 40.0, 
	"menu": 40.0, 
	"carrera": 40.0
}

func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS

	reproductor = AudioStreamPlayer.new()
	add_child(reproductor)

	if AudioServer.get_bus_index("Music") != -1:
		reproductor.bus = "Music"
	else:
		reproductor.bus = "Master"


	volumenes["autenticacion"] = 40.0
	volumenes["menu"] = 40.0
	volumenes["carrera"] = 40.0


	_cargar_volumenes_locales()


	get_tree().node_added.connect(_on_scene_changed)

	if get_tree().current_scene:
		_evaluar_escena_actual(get_tree().current_scene)

func _on_scene_changed(nodo: Node) -> void :
	if nodo == get_tree().current_scene:
		_evaluar_escena_actual(nodo)

func _evaluar_escena_actual(escena: Node) -> void :
	if not escena: return
	var ruta_escena = escena.scene_file_path

	if ruta_escena == "res://inicio_sesion.tscn" or ruta_escena == "res://registro.tscn":
		play_music("autenticacion")
	elif ruta_escena == "res://menu.tscn" or ruta_escena == "res://perfil.tscn" or ruta_escena == "res://tutorial.tscn":
		play_music("menu")
	elif ruta_escena == "res://carrera.tscn":
		play_music("carrera")

func play_music(estado_pantalla: String, tiempo_fade: float = 0.5) -> void :
	if not biblioteca_musica.has(estado_pantalla): return

	var ruta_audio = biblioteca_musica[estado_pantalla]
	estado_actual = estado_pantalla

	if pista_actual == ruta_audio and reproductor.playing:
		actualizar_volumen_actual()
		return

	pista_actual = ruta_audio
	var stream_audio = load(ruta_audio)

	if not stream_audio:
		return

	if stream_audio is AudioStreamMP3:
		stream_audio.loop = true

	if reproductor.playing:
		if tween_volumen: tween_volumen.kill()
		tween_volumen = create_tween()
		tween_volumen.tween_property(reproductor, "volume_db", -80.0, tiempo_fade / 2.0)
		await tween_volumen.finished

	var db_objetivo = calcular_decibelios(volumenes[estado_pantalla])

	reproductor.stream = stream_audio
	reproductor.volume_db = db_objetivo
	reproductor.play()

func set_section_volume(estado_pantalla: String, porcentaje: float) -> void :
	volumenes[estado_pantalla] = clamp(porcentaje, 0.0, 100.0)
	if estado_pantalla == estado_actual:
		actualizar_volumen_actual()

func aplicar_y_guardar_cambios() -> void :
	if tween_volumen:
		tween_volumen.kill()
	actualizar_volumen_actual()
	_guardar_volumenes_locales()

func actualizar_volumen_actual() -> void :
	if estado_actual != "" and is_instance_valid(reproductor):
		var db_convertido = calcular_decibelios(volumenes[estado_actual])
		reproductor.volume_db = db_convertido


func calcular_decibelios(porcentaje: float) -> float:
	var valor = round(porcentaje)
	if valor <= 5:
		return -80.0
	elif valor <= 25:
		return -24.0
	elif valor <= 45:
		return -12.0
	elif valor <= 65:
		return -6.0
	elif valor <= 85:
		return -3.0
	else:
		return 0.0


func _guardar_volumenes_locales() -> void :
	var archivo = FileAccess.open(RUTA_GUARDADO, FileAccess.WRITE)
	if archivo:

		archivo.store_line(str(volumenes["autenticacion"]))
		archivo.store_line(str(volumenes["menu"]))
		archivo.store_line(str(volumenes["carrera"]))
		archivo.close()
		print("[MusicManager] Guardado físico exitoso. Menu quedó en: ", volumenes["menu"], "%")
	else:
		print("[MusicManager] Error fatal: El sistema operativo bloqueó la escritura del archivo.")

func _cargar_volumenes_locales() -> void :

	if not FileAccess.file_exists(RUTA_GUARDADO):
		print("[MusicManager] No se encontró archivo previo. Se quedan los valores iniciales a 40%")
		return

	var archivo = FileAccess.open(RUTA_GUARDADO, FileAccess.READ)
	if archivo:
		var linea_inicio = archivo.get_line()
		var linea_menu = archivo.get_line()
		var linea_carrera = archivo.get_line()
		archivo.close()


		if linea_inicio != "": volumenes["autenticacion"] = clampi(int(linea_inicio), 0, 100)
		if linea_menu != "": volumenes["menu"] = clampi(int(linea_menu), 0, 100)
		if linea_carrera != "": volumenes["carrera"] = clampi(int(linea_carrera), 0, 100)

		print("[MusicManager] Configuración cargada desde el disco. Volumen de Menú leído: ", volumenes["menu"], "%")
