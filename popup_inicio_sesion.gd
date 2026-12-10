extends Panel


signal confirmado
signal cancelado

@onready var animacion_urara = $GifInicio

func _ready() -> void :

	if animacion_urara:
		animacion_urara.play("Harusaludando")


func _on_confirmar_pressed() -> void :
	emit_signal("confirmado")
	hide()


func _on_cancelar_pressed() -> void :
	emit_signal("cancelado")
	hide()
