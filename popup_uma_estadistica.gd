extends Panel


@onready var foto_uma = $UmaFoto
@onready var label_nombre = $Nombre
@onready var label_apodo = $Apodo
@onready var label_stats1 = $Estadistica1
@onready var label_stats2 = $Estadistica2
@onready var letra_rango1 = $Letra1
@onready var letra_rango2 = $Letra2
@onready var label_puntos_disponibles = $PuntosMejora
@onready var label_puntos_necesarios = $"Puntos necesarios"


@onready var popup_maximos = $PopupStatsMaximos
@onready var popup_insuficiente = $PopupPuntosInsuficientes


var uma_actual: String = ""
var stats_valor: int = 0
var puntos_valor: int = 0
const MAX_STAT: int = 1200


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

func _ready() -> void :
	self.hide()

func abrir_popup(nombre_uma: String):
	uma_actual = nombre_uma
	self.show()

	actualizar_desde_cache()

func actualizar_desde_cache():

	var fields = Network.datos_usuario_cache
	if fields.is_empty():
		return

	stats_valor = int(fields.get(uma_actual + "Stats", {}).get("doubleValue", 0))
	puntos_valor = int(fields.get(uma_actual + "Puntos", {}).get("doubleValue", 0))
	actualizar_interfaz()

func actualizar_interfaz():
	label_nombre.text = nombres_umas.get(uma_actual, uma_actual)
	label_apodo.text = "[ " + apodos_umas.get(uma_actual, "---") + " ]"

	var anim_name = uma_actual.to_lower()
	if foto_uma.sprite_frames.has_animation(anim_name):
		foto_uma.play(anim_name)

	label_stats1.text = str(stats_valor)
	label_stats2.text = str(stats_valor)

	var info_rango = calcular_rango_y_costo(stats_valor)

	if letra_rango1.sprite_frames.has_animation(info_rango.letra):
		letra_rango1.play(info_rango.letra)
		letra_rango2.play(info_rango.letra)

	label_puntos_disponibles.text = str(puntos_valor)


	if stats_valor >= MAX_STAT:
		label_puntos_necesarios.text = "MAX"
	else:
		label_puntos_necesarios.text = str(info_rango.costo)

func calcular_rango_y_costo(puntos: int) -> Dictionary:
	var res = {"letra": "g", "costo": 5}
	if puntos >= 1200: res = {"letra": "m", "costo": 0}
	elif puntos >= 1150: res = {"letra": "ss2", "costo": 200}
	elif puntos >= 1100: res = {"letra": "ss", "costo": 150}
	elif puntos >= 1000: res = {"letra": "s2", "costo": 125}
	elif puntos >= 900: res = {"letra": "s", "costo": 100}
	elif puntos >= 800: res = {"letra": "a2", "costo": 90}
	elif puntos >= 700: res = {"letra": "a", "costo": 80}
	elif puntos >= 600: res = {"letra": "b2", "costo": 70}
	elif puntos >= 500: res = {"letra": "b", "costo": 50}
	elif puntos >= 450: res = {"letra": "c2", "costo": 25}
	elif puntos >= 400: res = {"letra": "c", "costo": 25}
	elif puntos >= 350: res = {"letra": "d2", "costo": 20}
	elif puntos >= 300: res = {"letra": "d", "costo": 20}
	elif puntos >= 250: res = {"letra": "e2", "costo": 15}
	elif puntos >= 200: res = {"letra": "e", "costo": 15}
	elif puntos >= 150: res = {"letra": "f2", "costo": 10}
	elif puntos >= 100: res = {"letra": "f", "costo": 10}
	return res



func _on_mejorar_pressed() -> void :
	if stats_valor >= MAX_STAT:
		if popup_maximos: popup_maximos.mostrar_popup_maximo()
		return

	var info = calcular_rango_y_costo(stats_valor)
	if puntos_valor >= info.costo:
		puntos_valor -= info.costo
		stats_valor = min(stats_valor + 10, MAX_STAT)

		guardar_en_db()
		actualizar_interfaz()
	else:
		if popup_insuficiente: popup_insuficiente.mostrar_popup_insuficiente()

func _on_todoslospuntos_pressed() -> void :
	if stats_valor >= MAX_STAT:
		if popup_maximos: popup_maximos.mostrar_popup_maximo()
		return

	var cambios = false
	var primer_intento = true

	while stats_valor < MAX_STAT:
		var info = calcular_rango_y_costo(stats_valor)
		if puntos_valor >= info.costo:
			puntos_valor -= info.costo
			stats_valor = min(stats_valor + 10, MAX_STAT)
			cambios = true
		else:
			if primer_intento:
				if popup_insuficiente: popup_insuficiente.mostrar_popup_insuficiente()
			break
		primer_intento = false

	if cambios:
		guardar_en_db()
		actualizar_interfaz()

func guardar_en_db():

	Network.datos_usuario_cache[uma_actual + "Stats"] = {"doubleValue": float(stats_valor)}
	Network.datos_usuario_cache[uma_actual + "Puntos"] = {"doubleValue": float(puntos_valor)}


	var datos = {
		uma_actual + "Stats": float(stats_valor), 
		uma_actual + "Puntos": float(puntos_valor)
	}
	Network.actualizar_multiples_campos(Network.usuario_logueado, datos)

func _on_salir_pressed() -> void :

	if get_parent().has_method("descargar_datos_y_actualizar_interfaz"):
		get_parent().descargar_datos_y_actualizar_interfaz()
	self.hide()
