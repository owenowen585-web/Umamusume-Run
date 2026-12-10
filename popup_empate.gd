extends Panel


@onready var boton_empate: Button = $empate
@onready var animacion_meta: AnimatedSprite2D = $meta

func _ready() -> void :
	if is_instance_valid(boton_empate) and not boton_empate.pressed.is_connected(_on_empate_pressed):
		boton_empate.pressed.connect(_on_empate_pressed)

func mostrar_popup_empate() -> void :
	self.show()
	self.z_index = 25

	if is_instance_valid(animacion_meta):
		animacion_meta.play("meta")
	print("[Popup Empate] Abierto con éxito. Animación de meta corriendo.")

func _on_empate_pressed() -> void :
	print("[Popup Empate] Reiniciando pista...")
	get_tree().reload_current_scene()
