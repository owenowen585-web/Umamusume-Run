extends Panel


@onready var anim = $Umazing

func _ready() -> void :
	self.hide()


func mostrar_popup_maximo():
	self.show()
	if anim and anim.has_method("play"):
		anim.play("umazing")

func _on_confirmado_pressed() -> void :
	self.hide()
	if anim and anim.has_method("stop"):
		anim.stop()
