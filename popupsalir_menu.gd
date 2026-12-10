extends Panel


@onready var anim_salir = $SalirPausa

func _ready() -> void :
	self.hide()

	process_mode = Node.PROCESS_MODE_ALWAYS

func mostrar_confirmacion_salida():
	self.show()


	if anim_salir:
		anim_salir.process_mode = Node.PROCESS_MODE_ALWAYS

		anim_salir.play("SalirPausa")
		print("Animación de salida iniciada")



func _on_confirmar_pressed() -> void :

	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")

func _on_cancelar_pressed() -> void :

	if anim_salir:
		anim_salir.stop()
	self.hide()
