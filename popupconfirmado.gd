extends Panel

@onready var anim_listo: AnimatedSprite2D = $listo

func _ready() -> void :
	self.visibility_changed.connect(_on_visibility_changed)

func _on_visibility_changed() -> void :
	if self.visible and is_instance_valid(anim_listo):
		print("[Popupconfirmado] Reproduciendo animación 'listo'.")
		anim_listo.play("listo")


func _on_button_pressed() -> void :
	print("[Popupconfirmado] Flujo terminado. Reseteando paneles...")

	if is_instance_valid(anim_listo):
		anim_listo.stop()


	self.visible = false


	var padre_confir = get_parent()
	if is_instance_valid(padre_confir):
		padre_confir.visible = false


		var abuelo_cambio = padre_confir.get_parent()
		if is_instance_valid(abuelo_cambio):
			abuelo_cambio.visible = false
