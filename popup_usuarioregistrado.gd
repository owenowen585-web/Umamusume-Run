extends Panel


@onready var anim_pocket = $buketsaludando

func _ready() -> void :
	hide()
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :

	if visible and anim_pocket:
		anim_pocket.play("poketsaludando")

func _on_button_pressed() -> void :
	if anim_pocket:
		anim_pocket.stop()

	get_tree().change_scene_to_file("res://inicio_sesion.tscn")
