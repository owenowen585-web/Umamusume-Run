extends Node

var pool = {
	"comun": [
		{"name": "Special Week", "file": "special_week", "db_prefix": "Special"}, 
		{"name": "El Condor Pasa", "file": "el_condor_pasa", "db_prefix": "Elcondor"}, 
		{"name": "Gold Ship", "file": "gold_ship", "db_prefix": "Golshi"}, 
		{"name": "Grass Wonder", "file": "grass_wonder", "db_prefix": "Grass"}, 
		{"name": "Tokai Teio", "file": "tokai_teio", "db_prefix": "Teio"}
	], 
	"rara": [
		{"name": "Agnes Tachyon", "file": "agnes_tachyon", "db_prefix": "Agnes"}, 
		{"name": "Kitasan Black", "file": "kitasan_black", "db_prefix": "Kitasan"}, 
		{"name": "Satono Diamond", "file": "satono_diamond", "db_prefix": "Satono"}, 
		{"name": "Still in Love", "file": "still_in_love", "db_prefix": "Still"}
	], 
	"super_rara": [
		{"name": "Oguri Cap", "file": "oguri_cap", "db_prefix": "Oguri"}, 
		{"name": "Symboli Rudolf", "file": "symboli_rudolf", "db_prefix": "Rudolf"}, 
		{"name": "Narita Brian", "file": "narita_brian", "db_prefix": "Narita"}
	]
}

func obtener_uma_aleatoria():
	var suerte = randf() * 100
	var lista = pool["super_rara"] if suerte <= 2 else (pool["rara"] if suerte <= 20 else pool["comun"])
	return lista[randi() % lista.size()]

func instanciar_uma(datos_uma, contenedor, pos, escala):
	if not contenedor: return
	for child in contenedor.get_children():
		if child is Node2D or child is AnimatedSprite2D: child.queue_free()

	var escena = load("res://Personajes/" + datos_uma["file"] + ".tscn")
	if escena:
		var instancia = escena.instantiate()
		contenedor.add_child(instancia)
		instancia.position = pos
		instancia.scale = escala
		var mov = instancia.get_node_or_null("movimiento")
		if mov:
			mov.play("default")
			if mov.has_node("pelo"): mov.get_node("pelo").play("default")

	var num = contenedor.name.right(1)
	var label = contenedor.get_node_or_null("Nombre" + num)
	if not label: label = contenedor.get_parent().get_node_or_null("Nombre" + num)
	if label: label.text = datos_uma["name"]


func procesar_puntos_firebase(datos_uma):
	var pref = datos_uma["db_prefix"]
	var c_stats = pref + "Stats"
	var c_puntos = pref + "Puntos"

	var stats_actuales = 0
	if Network.datos_usuario_cache.has(c_stats):
		var v = Network.datos_usuario_cache[c_stats]
		stats_actuales = int(v.get("doubleValue", v.get("integerValue", 0)))

	if stats_actuales <= 0:

		Network.datos_usuario_cache[c_stats] = {"doubleValue": 50.0}
		Network.datos_usuario_cache[c_puntos] = {"doubleValue": 0.0}

		var nuevos_datos = {c_stats: 50.0, c_puntos: 0.0}

		await Network.actualizar_multiples_campos(Network.usuario_logueado, nuevos_datos)
		print("Gacha: ", pref, " desbloqueada.")
	else:

		var puntos_previos = 0
		if Network.datos_usuario_cache.has(c_puntos):
			var pv = Network.datos_usuario_cache[c_puntos]
			puntos_previos = int(pv.get("doubleValue", pv.get("integerValue", 0)))

		var n_puntos = puntos_previos + 50

		Network.datos_usuario_cache[c_puntos] = {"doubleValue": float(n_puntos)}


		await Network.actualizar_progreso_uma(Network.usuario_logueado, c_puntos, float(n_puntos))
		print("Gacha: ", pref, " repetida. Puntos: ", n_puntos)
