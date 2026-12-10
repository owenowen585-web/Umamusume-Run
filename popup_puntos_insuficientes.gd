extends Panel


@onready var anim = $Agnesexplosion

func _ready() -> void :
	self.hide()


func mostrar_popup_insuficiente():
	self.show()
	if anim:

		anim.frame = 0
		anim.play("Agnesexplosion")
		print("Animación de Agnes iniciada")

func _on_confirmado_pressed() -> void :
	self.hide()
	if anim:
		anim.stop()
