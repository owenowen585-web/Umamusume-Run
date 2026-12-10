extends Panel


@onready var foto_uma = $UmaFoto
@onready var label_nombre = $Nombre
@onready var label_apodo = $Apodo
@onready var label_puntos_disponibles = $PuntosMejora
@onready var label_monedas_cambio = $MonedasCambio
@onready var label_taza = $Taza
@onready var line_edit_cantidad = $cantidad


@onready var popup_insuficiente = $PopupPuntosInsuficientes


var uma_actual: String = ""
var puntos_valor: int = 0
var coins_valor: int = 0
var taza_actual: int = 1


var nombres_umas = {
	"Special": "Special Week", "Grass": "Grass Wonder", "Elcondor": "El Condor Pasa", 
	"Teio": "Tokai Teio", "Golshi": "Gold Ship", "Agnes": "Agnes Tachyon", 
	"Kitasan": "Kitasan Black", "Satono": "Satono Diamond", 
	"Still": "Still in Love", "Rudolf": "Symboli Rudolf", "Oguri": "Oguri Cap", 
	"Narita": "Narita Brian"
}

var apodos_umas = {
	"Special": "La Racista", "Grass": "La Jariosa", "Elcondor": "La mucha lucha", 
	"Teio": "La Hachimi", "Golshi": "La creatura Loca", "Agnes": "La Cortisol", 
	"Kitasan": "La novia de Satono", "Satono": "La que saca la lenguita", 
	"Still": "La yandere", "Rudolf": "La chistosa", "Oguri": "La tragona", 
	"Narita": "La edgy"
}


var rarezas = {
	"Rudolf": 1, "Oguri": 1, "Narita": 1, 
	"Agnes": 3, "Kitasan": 3, "Satono": 3, "Still": 3, 
	"Special": 5, "Grass": 5, "Elcondor": 5, "Golshi": 5, "Teio": 5
}

func _ready() -> void :
	self.hide()

	line_edit_cantidad.text_changed.connect(_on_cantidad_text_changed)

func abrir_popup(nombre_uma: String):
	uma_actual = nombre_uma
	taza_actual = rarezas.get(uma_actual, 1)
	self.show()
	actualizar_desde_cache()

func actualizar_desde_cache():
	var fields = Network.datos_usuario_cache
	if fields.is_empty(): return

	puntos_valor = int(fields.get(uma_actual + "Puntos", {}).get("doubleValue", 0))
	coins_valor = int(fields.get("UmaCoins", {}).get("doubleValue", 0))

	line_edit_cantidad.text = ""
	actualizar_interfaz()

func actualizar_interfaz():
	label_nombre.text = nombres_umas.get(uma_actual, uma_actual)
	label_apodo.text = "[ " + apodos_umas.get(uma_actual, "---") + " ]"

	var anim_name = uma_actual.to_lower()
	if foto_uma.sprite_frames.has_animation(anim_name):
		foto_uma.play(anim_name)

	label_puntos_disponibles.text = str(puntos_valor)
	label_taza.text = str(taza_actual) + " punto(s) = 1 UmaCoin"


	var max_monedas = puntos_valor / taza_actual
	label_monedas_cambio.text = str(max_monedas)


func _on_cantidad_text_changed(nuevo_texto: String):
	if nuevo_texto == "" or not nuevo_texto.is_valid_int():
		line_edit_cantidad.modulate = Color.WHITE
		return

	var cantidad_pedida = int(nuevo_texto)
	var max_posible = puntos_valor / taza_actual

	if cantidad_pedida > max_posible:
		line_edit_cantidad.modulate = Color.RED
	else:
		line_edit_cantidad.modulate = Color.WHITE



func _on_cambio_pressed() -> void :
	var cantidad_texto = line_edit_cantidad.text
	if cantidad_texto == "" or not cantidad_texto.is_valid_int(): return

	var monedas_a_pedir = int(cantidad_texto)
	var puntos_necesarios = monedas_a_pedir * taza_actual

	if monedas_a_pedir > 0 and puntos_valor >= puntos_necesarios:
		realizar_canje(monedas_a_pedir, puntos_necesarios)
	else:

		if popup_insuficiente:
			popup_insuficiente.mostrar_popup_insuficiente()

func _on_cambiototal_pressed() -> void :
	var max_monedas = puntos_valor / taza_actual
	var puntos_a_usar = max_monedas * taza_actual

	if max_monedas > 0:
		realizar_canje(max_monedas, puntos_a_usar)
	else:

		if popup_insuficiente:
			popup_insuficiente.mostrar_popup_insuficiente()

func realizar_canje(monedas: int, puntos_gastados: int):
	puntos_valor -= puntos_gastados
	coins_valor += monedas


	Network.datos_usuario_cache[uma_actual + "Puntos"] = {"doubleValue": float(puntos_valor)}
	Network.datos_usuario_cache["UmaCoins"] = {"doubleValue": float(coins_valor)}

	var datos = {
		uma_actual + "Puntos": float(puntos_valor), 
		"UmaCoins": float(coins_valor)
	}
	Network.actualizar_multiples_campos(Network.usuario_logueado, datos)

	actualizar_interfaz()
	line_edit_cantidad.text = ""
	print("Canje realizado en Umamusume Run: +", monedas, " monedas.")

func _on_salir_pressed() -> void :
	if get_parent().has_method("descargar_datos_y_actualizar_interfaz"):
		get_parent().descargar_datos_y_actualizar_interfaz()
	self.hide()
