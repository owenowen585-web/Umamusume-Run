extends Panel


@onready var animacion_oguri = $GifError

func _ready() -> void :
	hide()
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :

	if visible and animacion_oguri:
		animacion_oguri.play("Oguritragando")

func _on_confirmado_pressed() -> void :
	if animacion_oguri:
		animacion_oguri.stop()
	hide()
