class_name DialogueLoader
extends RefCounted

static func carregar(caminho: String) -> Dictionary:
	var erros: Array[String] = []
	
	var arquivo := FileAccess.open(caminho, FileAccess.READ)
	if arquivo == null:
		erros.append("Não foi possivel abrir arquivo" + caminho)
		return {"dados":{}, "erros":erros}
	
	var texto := arquivo.get_as_text()
	var json := JSON.new()
	if json.parse(texto)!=OK:
		erros.append("JSON invalido na linha %d: %s" %[json.get_error_line(),json.get_error_message()])
		return {"dados":{}, "erros":erros}
	
	return{"dados":json.data, "erros":erros}
