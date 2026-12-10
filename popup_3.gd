extends Panel

@onready var anim = $tamamo

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)


	self.visible = false

func _on_visibility_changed() -> void :
	if self.visible and anim:

		anim.play("tamamo")

func _on_cancelar_pressed() -> void :

	self.visible = false

func _on_confirmar_pressed() -> void :

	var url_tutorial = "https://youtu.be/rTY0RTs3mss?si=oIxpVmd4V2CD3psn"


	OS.shell_open(url_tutorial)


	self.visible = false
