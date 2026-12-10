extends Panel


@onready var anim_pausa = $Pausa
@onready var popup_salir_menu = $PopupsalirMenu

func _ready() -> void :
	self.hide()

	process_mode = Node.PROCESS_MODE_ALWAYS
	if anim_pausa:
		anim_pausa.process_mode = Node.PROCESS_MODE_ALWAYS

func mostrar_popup_pausa():
	self.show()
	get_tree().paused = true

	if anim_pausa:
		anim_pausa.play("pause")
		print("Animación Agnes 'pause' iniciada")



func _on_confirmar_pressed() -> void :

	get_tree().paused = false
	if anim_pausa:
		anim_pausa.stop()
	self.hide()

func _on_cancelar_pressed() -> void :

	if popup_salir_menu:
		popup_salir_menu.mostrar_confirmacion_salida()
	else:
		print("Error: No se encontró el nodo $PopupsalirMenu")
