class_name DialogueLoader
extends RefCounted

const CAMPOS_OBRIGATORIOS := {
	"fala": ["personagem", "texto", "proximo"],
	"perguntaExtenso": ["personagem", "texto", "variavel", "proximo"],
	"perguntaOpcoes": ["personagem", "texto", "opcoes"],
	"resultado": ["personagem", "textos_por_classe", "proximo"],
	"fim": [],
}

static func carregar(caminho: String) -> Dictionary:
	var erros: Array[String] = []
	
	var arquivo := FileAccess.open(caminho, FileAccess.READ)
	if arquivo == null:
		erros.append("Não foi possivel abrir arquivo " + caminho)
		return {"dados":{}, "erros":erros}
	
	var texto := arquivo.get_as_text()
	var json := JSON.new()
	if json.parse(texto)!=OK:
		erros.append("JSON invalido na linha %d: %s" %[json.get_error_line(),json.get_error_message()])
		return {"dados":{}, "erros":erros}
	
	var dados = json.data
	erros.append_array(_validar(dados))
	return {"dados": dados, "erros": erros}

static func _validar(dados) -> Array[String]:
	var erros: Array[String] = []
	if typeof(dados) != TYPE_DICTIONARY:
		erros.append("JSON precisa ser um dicionario")
		return erros
	for chave in ["personagens", "inicio", "nos"]:
		if not dados.has(chave):
			erros.append("Falta a chave %s no topo do arquivo" %chave)
	if not erros.is_empty():
		return erros
	var nos: Dictionary = dados["nos"]
	if not nos.has(dados["inicio"]):
		erros.append("'inicio' aponta para %s, que nao existe em 'nos'" %dados["inicio"])
	for id_no in nos:
		var no = nos[id_no]
		if not no.has("tipo"):
			erros.append("'Tipo' vazio no nó %s" %id_no)
			continue
		elif not CAMPOS_OBRIGATORIOS.has(no["tipo"]):
			erros.append("'Tipo' não reconhecido no nó %s" %id_no)
			continue
		for campo in CAMPOS_OBRIGATORIOS[no["tipo"]]:
			if not no.has(campo):
				erros.append("Falta o campo %s no nó %s" %[campo, id_no])
	return erros
