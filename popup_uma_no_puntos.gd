extends Panel


@onready var anim = $GifUmaNoDesbloqueada

func _ready() -> void :
	self.hide()

func mostrar_popup():
	self.show()

	if anim.has_method("play"):
		anim.play("teionoo")


func _on_confirmado_pressed() -> void :
	self.hide()

	if anim.has_method("stop"):
		anim.stop()
