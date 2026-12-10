extends Panel


@onready var foto_uma = $UmaFoto
@onready var label_nombre = $Nombre
@onready var label_apodo = $Apodo
@onready var label_stats1 = $Estadistica1
@onready var label_stats2 = $Estadistica2
@onready var letra_rango1 = $Letra1
@onready var letra_rango2 = $Letra2

var uma_actual: String = ""
var stats_valor: int = 0
var nodo_padre_original: Node = null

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
	nodo_padre_original = get_parent()

func abrir_popup(nombre_uma: String):
	uma_actual = nombre_uma


	if nodo_padre_original and get_parent() == nodo_padre_original:
		var abuelo = nodo_padre_original.get_parent()
		if abuelo:
			nodo_padre_original.remove_child(self)
			abuelo.add_child(self)

	self.show()
	actualizar_desde_cache()

func actualizar_desde_cache():
	var fields = Network.datos_usuario_cache
	if fields.is_empty():
		return

	stats_valor = int(fields.get(uma_actual + "Stats", {}).get("doubleValue", 0))
	actualizar_interfaz()

func actualizar_interfaz():
	label_nombre.text = nombres_umas.get(uma_actual, uma_actual)
	label_apodo.text = "[ " + apodos_umas.get(uma_actual, "---") + " ]"

	var anim_name = uma_actual.to_lower()
	if foto_uma.sprite_frames.has_animation(anim_name):
		foto_uma.play(anim_name)

	label_stats1.text = str(stats_valor)
	label_stats2.text = str(stats_valor)

	var letra = calcular_letra_visual(stats_valor)
	if letra_rango1.sprite_frames.has_animation(letra):
		letra_rango1.play(letra)
		letra_rango2.play(letra)

func calcular_letra_visual(puntos: int) -> String:
	if puntos >= 1200: return "m"
	elif puntos >= 1150: return "ss2"
	elif puntos >= 1100: return "ss"
	elif puntos >= 1000: return "s2"
	elif puntos >= 900: return "s"
	elif puntos >= 800: return "a2"
	elif puntos >= 700: return "a"
	elif puntos >= 600: return "b2"
	elif puntos >= 500: return "b"
	elif puntos >= 450: return "c2"
	elif puntos >= 400: return "c"
	elif puntos >= 350: return "d2"
	elif puntos >= 300: return "d"
	elif puntos >= 250: return "e2"
	elif puntos >= 200: return "e"
	elif puntos >= 150: return "f2"
	elif puntos >= 100: return "f"
	else: return "g"




func _on_cancelar_pressed() -> void :
	self.hide()


	if nodo_padre_original and get_parent() != nodo_padre_original:
		get_parent().remove_child(self)
		nodo_padre_original.add_child(self)


	if nodo_padre_original and nodo_padre_original.has_method("restaurar_selector_umas"):
		nodo_padre_original.restaurar_selector_umas()

func _on_confirmar_pressed() -> void :
	CarreraManager.uma_seleccionada = uma_actual
	print("Iniciando carrera con: ", uma_actual)
	get_tree().change_scene_to_file("res://carrera.tscn")
