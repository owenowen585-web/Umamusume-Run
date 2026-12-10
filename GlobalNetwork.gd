extends Node

var usuario_logueado: String = ""
var datos_usuario_cache: Dictionary = {}

const PROJECT_ID = "umamusumerun-ad3ca"
const API_KEY = "AIzaSyAk4Mr3bY8otmV_l_725oZkgz_UBRm7QhE"
const BASE_URL = "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/" % PROJECT_ID

var http: HTTPRequest

func _ready() -> void :
	http = HTTPRequest.new()
	add_child(http)
	print("Network: Sistema REST listo.")

func consultar_documento(coleccion: String, documento_id: String) -> Dictionary:
	var url = BASE_URL + coleccion + "/" + documento_id + "?key=" + API_KEY
	var http_temp = HTTPRequest.new()
	add_child(http_temp)
	var error = http_temp.request(url)

	if error != OK:
		http_temp.queue_free()
		return {"status": 0, "data": {}}

	var respuesta = await http_temp.request_completed
	var json = JSON.new()
	json.parse(respuesta[3].get_string_from_utf8())
	var res_data = json.get_data()
	var resultado = {"status": respuesta[1], "data": res_data}

	if respuesta[1] == 200 and res_data.has("fields"):
		datos_usuario_cache.clear()
		datos_usuario_cache = res_data["fields"]

	http_temp.queue_free()
	return resultado

func registrar_documento(coleccion: String, documento_id: String, datos: Dictionary) -> Dictionary:
	var url = BASE_URL + coleccion + "?documentId=" + documento_id + "&key=" + API_KEY
	var fields = {}

	for clave in datos.keys():
		var valor = datos[clave]
		if typeof(valor) == TYPE_STRING:
			fields[clave] = {"stringValue": valor}
		elif typeof(valor) == TYPE_FLOAT or typeof(valor) == TYPE_INT:
			fields[clave] = {"doubleValue": float(valor)}
		elif typeof(valor) == TYPE_BOOL:
			fields[clave] = {"booleanValue": valor}

	var cuerpo = {"fields": fields}
	var headers = ["Content-Type: application/json"]
	var http_temp = HTTPRequest.new()
	add_child(http_temp)
	http_temp.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(cuerpo))

	var respuesta = await http_temp.request_completed
	http_temp.queue_free()
	return {"status": respuesta[1]}


func actualizar_multiples_campos(documento_id: String, campos: Dictionary):

	var mask = "?"
	var keys = campos.keys()
	for i in range(keys.size()):
		mask += "updateMask.fieldPaths=" + keys[i]
		if i < keys.size() - 1:
			mask += "&"

	var url = BASE_URL + "usuarios/" + documento_id + mask + "&key=" + API_KEY
	var fields = {}

	for clave in campos.keys():
		var valor = campos[clave]
		if typeof(valor) == TYPE_STRING:
			fields[clave] = {"stringValue": valor}
		elif typeof(valor) == TYPE_FLOAT or typeof(valor) == TYPE_INT:
			fields[clave] = {"doubleValue": float(valor)}
		elif typeof(valor) == TYPE_BOOL:
			fields[clave] = {"booleanValue": valor}

	var cuerpo = {"fields": fields}
	var headers = ["Content-Type: application/json"]
	var http_temp = HTTPRequest.new()
	add_child(http_temp)

	var error = http_temp.request(url, headers, HTTPClient.METHOD_PATCH, JSON.stringify(cuerpo))
	if error != OK:
		print("Network Error: Fallo al enviar PATCH.")
		http_temp.queue_free()
		return


	await http_temp.request_completed
	http_temp.queue_free()
	print("Network: Múltiples campos guardados con éxito en Firebase.")

func actualizar_progreso_uma(documento_id: String, nombre_campo: String, nuevo_valor: float):
	var mask = "?updateMask.fieldPaths=" + nombre_campo
	var url = BASE_URL + "usuarios/" + documento_id + mask + "&key=" + API_KEY
	var cuerpo = {"fields": {nombre_campo: {"doubleValue": nuevo_valor}}}
	var http_temp = HTTPRequest.new()
	add_child(http_temp)
	var headers = ["Content-Type: application/json"]
	http_temp.request(url, headers, HTTPClient.METHOD_PATCH, JSON.stringify(cuerpo))
	await http_temp.request_completed
	http_temp.queue_free()

func actualizar_sesion_login(documento_id: String, campos: Dictionary):
	var mask = "?updateMask.fieldPaths=activo&updateMask.fieldPaths=ultimoAcceso"
	var url = BASE_URL + "usuarios/" + documento_id + mask + "&key=" + API_KEY
	var cuerpo = {
		"fields": {
			"activo": {"booleanValue": campos["activo"]}, 
			"ultimoAcceso": {"doubleValue": campos["ultimoAcceso"]}
		}
	}
	var headers = ["Content-Type: application/json"]
	http.request(url, headers, HTTPClient.METHOD_PATCH, JSON.stringify(cuerpo))
	await http.request_completed

func actualizar_latido(documento_id: String):
	var url = BASE_URL + "usuarios/" + documento_id + "?updateMask.fieldPaths=ultimoAcceso&key=" + API_KEY
	var cuerpo = {"fields": {"ultimoAcceso": {"doubleValue": Time.get_unix_time_from_system()}}}
	var headers = ["Content-Type: application/json"]
	http.request(url, headers, HTTPClient.METHOD_PATCH, JSON.stringify(cuerpo))
