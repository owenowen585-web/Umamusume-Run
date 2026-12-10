extends Panel

@onready var anim = $condorasustado

func _ready() -> void :
	self.visible = false

	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :
	if self.visible and anim:
		anim.play("condorasustado")

func _on_button_pressed() -> void :

	self.visible = false
