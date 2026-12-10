extends Node


var dificultad_elegida: String = ""
var carrera_id: String = ""
var nivel_recomendado: String = ""


var recompensa_coins: int = 0
var recompensa_puntos: int = 0

var uma_seleccionada: String = ""


var _rival_1_actual: String = ""
var _rival_2_actual: String = ""

func limpiar_sesion():
	dificultad_elegida = ""
	carrera_id = ""
	nivel_recomendado = ""
	recompensa_coins = 0
	recompensa_puntos = 0
	uma_seleccionada = ""
	_rival_1_actual = ""
	_rival_2_actual = ""

func guardar_rivales_seleccionados(r1: String, r2: String):
	_rival_1_actual = r1
	_rival_2_actual = r2

func obtener_rival_1() -> String:
	return _rival_1_actual

func obtener_rival_2() -> String:
	return _rival_2_actual
