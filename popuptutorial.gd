extends Panel

@onready var anim = $Tuto

func _ready() -> void :
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :
	if self.visible and anim:
		anim.play("tuto")

func mostrar_popup() -> void :
	self.show()

func _on_cancelar_pressed() -> void :
	self.visible = false

func _on_confirmar_pressed() -> void :
	self.visible = false
	get_tree().change_scene_to_file.call_deferred("res://tutorial.tscn")
