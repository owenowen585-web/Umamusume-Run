extends Panel

@onready var anim = $teioterror

func _ready() -> void :
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :
	if self.visible and anim:
		anim.play("teioterror")

func _on_cancelar_pressed() -> void :
	self.visible = false

func _on_confirmar_pressed() -> void :
	var usuario = Network.usuario_logueado

	if usuario != "":



		var datos_sesion = {
			"activo": false, 
			"ultimoAcceso": Time.get_unix_time_from_system()
		}


		await Network.actualizar_sesion_login(usuario, datos_sesion)


	Network.usuario_logueado = ""


	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://inicio_sesion.tscn")
