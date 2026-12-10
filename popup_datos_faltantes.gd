extends Panel


@onready var anim_decepcion = $OguriDecepcion

func _ready() -> void :
	hide()
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :

	if visible and anim_decepcion:
		anim_decepcion.play("oguridecepcion")

func _on_button_pressed() -> void :
	if anim_decepcion:
		anim_decepcion.stop()
	hide()
