extends Control


@onready var label_coins = find_child("Umacoins", true, false)


@onready var popup_facil = $CarrerasFaciles
@onready var popup_normal = $CarrerasNormales
@onready var popup_dificil = $CarrerasDificiles

func _ready() -> void :

	self.visibility_changed.connect(_on_visibility_changed)

	if Network.usuario_logueado != "":
		descargar_datos_y_actualizar_interfaz()

func _on_visibility_changed() -> void :
	if self.visible and Network.usuario_logueado != "":
		descargar_datos_y_actualizar_interfaz()

func descargar_datos_y_actualizar_interfaz():
	if Network.usuario_logueado == "" or Network.usuario_logueado == null:
		return


	var res = await Network.consultar_documento("usuarios", Network.usuario_logueado)

	if res.status == 200:
		var fields = Network.datos_usuario_cache


		if fields.has("UmaCoins") and label_coins:
			var valor_c = fields["UmaCoins"]
			var coins_float = valor_c.get("doubleValue", valor_c.get("integerValue", 0))
			label_coins.text = str(int(coins_float))



func _on_facil_pressed() -> void :
	if popup_facil:
		popup_facil.show()

func _on_normal_pressed() -> void :
	if popup_normal:
		popup_normal.show()

func _on_dificil_pressed() -> void :
	if popup_dificil:
		popup_dificil.show()
