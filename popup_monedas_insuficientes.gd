extends Panel

@onready var anim = $taikino

func _ready() -> void :
	self.visibility_changed.connect(_on_visibility_changed)
	if self.visible:
		_on_visibility_changed()

func _on_visibility_changed() -> void :
	if self.visible and anim and anim.sprite_frames.has_animation("taikono"):
		anim.play("taikono")

func _on_confirmado_pressed() -> void :
	queue_free()
