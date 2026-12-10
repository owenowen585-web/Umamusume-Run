extends Panel


const REGISTRO_PATH = "res://registro.tscn"


@onready var animacion_turbo = $turbommm

func _ready() -> void :
	hide()

	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :

	if visible and animacion_turbo:
		animacion_turbo.play("Turbommm")


func _on_no_pressed() -> void :
	if animacion_turbo:
		animacion_turbo.stop()
	hide()


func _on_ir_registro_pressed() -> void :

	var error = get_tree().change_scene_to_file(REGISTRO_PATH)
	if error != OK:
		print("Error al ir a registro: ", error)
