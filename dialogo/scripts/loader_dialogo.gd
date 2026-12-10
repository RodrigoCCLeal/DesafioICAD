class_name DialogueLoader
extends RefCounted

const CAMPOS_OBRIGATORIOS := {
	"fala": ["personagem", "texto", "proximo"],
	"perguntaExtenso": ["personagem", "texto", "variavel", "proximo"],
	"perguntaOpcoes": ["personagem", "texto", "opcoes"],
	"resultado": ["personagem", "resultados"],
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
		if no.has("personagem"):
			if not dados["personagens"].has(no["personagem"]):
				erros.append("Personagem nao encontrado no nó %s" %id_no)
		if no.has("proximo"):
			_checar_destino(nos, no["proximo"], id_no, erros)
		if no.has("opcoes"):
			if no["opcoes"]==[]:
				erros.append("Lista de opcoes vazia em %s" %id_no)
			for opcao in no["opcoes"]:
				_checar_destino(nos, opcao["proximo"], id_no, erros)
		if no.has("resultados"):
			for classe in no["resultados"]:
				var r = no["resultados"][classe]
				if not (r.has("texto") and r.has("proximo")):
					erros.append("Nó %s, resultado '%s': precisa de 'texto' e 'proximo'" % [id_no, classe])
					continue
				_checar_destino(nos, r["proximo"], "%s (resultado %s)" % [id_no, classe], erros)
	return erros
	
static func _checar_destino(nos: Dictionary, destino, contexto:String, erros:Array[String])->void:
	if not destino in nos:
		erros.append("Nó %s nao aponta para ninguem, destino invalido" %contexto)
	pass
