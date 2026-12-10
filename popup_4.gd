extends Panel

@onready var anim = $doto

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)


	self.visible = false

func _on_visibility_changed() -> void :
	if self.visible and anim:

		anim.play("doto")

func _on_cancelar_pressed() -> void :

	self.visible = false

func _on_confirmar_pressed() -> void :

	var url_tutorial = "https://youtube.com/shorts/wXezVXWKHbI?si=Qoy6G-W_IVvgFp1X"


	OS.shell_open(url_tutorial)


	self.visible = false
