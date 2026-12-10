extends Panel


@onready var anim_sky = $Skyahhh

func _ready() -> void :
	hide()
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :

	if visible and anim_sky:
		anim_sky.play("skyahhh")

func _on_button_pressed() -> void :
	if anim_sky:
		anim_sky.stop()
	hide()
