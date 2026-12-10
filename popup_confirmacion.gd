extends Panel

var costo_tirada: float = 0
var cantidad_tirada: int = 0
@onready var anim = $Control / Agnesconfirmacion

func _ready() -> void :
	if has_node("Popup1tirada"): $Popup1tirada.hide()
	if has_node("Popup5tiradas"): $Popup5tiradas.hide()

	set_elementos_confirmacion_visibles(true)

	self.visibility_changed.connect(_on_visibility_changed)
	if self.visible:
		_on_visibility_changed()

func _on_visibility_changed() -> void :
	if self.visible and anim:
		anim.play("agnesconfirmacion")

func _on_cancelar_pressed() -> void :
	queue_free()

func _on_confirmar_pressed() -> void :
	if !Network.datos_usuario_cache.has("UmaCoins"):
		return

	var actuales = Network.datos_usuario_cache["UmaCoins"].get("doubleValue", 
		Network.datos_usuario_cache["UmaCoins"].get("integerValue", 0))

	if actuales < costo_tirada:
		return


	if has_node("Confirmar"):
		$Confirmar.disabled = true


	var nuevas_monedas = actuales - costo_tirada
	Network.datos_usuario_cache["UmaCoins"] = {"doubleValue": nuevas_monedas}

	if get_parent().has_method("actualizar_texto_label"):
		get_parent().actualizar_texto_label()


	set_elementos_confirmacion_visibles(false)


	print("PopupConfirmacion: Cobrando monedas en el servidor...")
	await Network.actualizar_progreso_uma(Network.usuario_logueado, "UmaCoins", nuevas_monedas)


	if cantidad_tirada == 1:
		if has_node("Popup1tirada"):
			$Popup1tirada.show()
			await $Popup1tirada.ejecutar_gacha()
	else:
		if has_node("Popup5tiradas"):
			$Popup5tiradas.show()
			await $Popup5tiradas.ejecutar_gacha()


func set_elementos_confirmacion_visibles(valor: bool):


	for hijo in get_children():
		if hijo.name != "Popup1tirada" and hijo.name != "Popup5tiradas":
			if hijo is CanvasItem:
				hijo.visible = valor


	if valor:
		self.self_modulate.a = 1.0
	else:
		self.self_modulate.a = 0.0
