extends Panel


@onready var anim = $ super

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)


	self.visible = false

func _on_visibility_changed() -> void :
	if self.visible and anim:

		anim.play("super")

func _on_cancelar_pressed() -> void :

	self.visible = false

func _on_confirmar_pressed() -> void :

	var url_tutorial = "https://youtube.com/shorts/-a5blegLFtI?si=lbl3JfVrsShTMHO7"


	OS.shell_open(url_tutorial)


	self.visible = false
