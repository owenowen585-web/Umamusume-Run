extends Button


const REGISTRO_PATH = "res://inicio_sesion.tscn"

func _ready() -> void :

	self.pressed.connect(_on_registrar_pressed)

func _on_registrar_pressed() -> void :

	var error = get_tree().change_scene_to_file(REGISTRO_PATH)

	if error != OK:
		print("Error al cargar la escena de registro: ", error)
