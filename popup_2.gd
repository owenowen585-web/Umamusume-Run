extends Panel


@onready var anim = $mambo

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)


	self.visible = false

func _on_visibility_changed() -> void :
	if self.visible and anim:

		anim.play("mambo")

func _on_cancelar_pressed() -> void :

	self.visible = false

func _on_confirmar_pressed() -> void :

	var url_tutorial = "https://youtube.com/shorts/f5F_c3lsFM4?si=9yMlJjyBnP6uZlMa"


	OS.shell_open(url_tutorial)


	self.visible = false
