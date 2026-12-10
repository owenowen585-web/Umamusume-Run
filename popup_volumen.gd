extends Panel

@onready var slider_inicio: HSlider = $Inicio
@onready var slider_principal: HSlider = $Principal
@onready var slider_carrera: HSlider = $Carrera

func _ready() -> void :

	await get_tree().process_frame
	sincronizar_interfaz()

func sincronizar_interfaz() -> void :
	if MusicManager:
		slider_inicio.value = MusicManager.volumenes["autenticacion"]
		slider_principal.value = MusicManager.volumenes["menu"]
		slider_carrera.value = MusicManager.volumenes["carrera"]
		print("[PopupVolumen] Sliders cargados correctamente con los valores actuales.")


func _on_cancelar_pressed() -> void :
	if MusicManager:

		MusicManager.aplicar_y_guardar_cambios()
	hide()



func _on_inicio_value_changed(value: float) -> void :
	if MusicManager:
		MusicManager.set_section_volume("autenticacion", value)

func _on_principal_value_changed(value: float) -> void :
	if MusicManager:
		MusicManager.set_section_volume("menu", value)

func _on_carrera_value_changed(value: float) -> void :
	if MusicManager:
		MusicManager.set_section_volume("carrera", value)
