class_name DialogueRunner
extends RefCounted

signal fala_exibida(nome: String, cor:Color, texto: String)
signal nome_solicitado(nome:String, cor:Color, texto:String)
signal opcoes_exibidas(nome: String, cor: Color, texto: String, opcoes: Array[String])
signal dialogo_encerrado

var variaveis := {}
var pontos := {}
var historico: Array[Dictionary]= []
var classe_final := ""
var _dialogo: Dialogo
var _indice := {}
var _no_atual: DialogoNode
var _opcoes_visiveis: Array[DialogoOpcao] = []
var _escolhas := {} 
var _ultima_pergunta := ""
var _chaves_definidas: Array[String] = []

func iniciar(dialogo: Dialogo) -> void:
	_dialogo = dialogo
	_indice.clear()
	for no in dialogo.nos:
		_indice[no.id] = no
	variaveis.clear()
	_zerar()
	_ir_para(dialogo.inicio)

func avancar() -> void:
	_ir_para(_proximo_do_no())

# Em nós de resultado, o destino depende da classe vencedora
func _proximo_do_no() -> String:
	if _no_atual.tipo == DialogoNode.Tipo.RESULTADO and _no_atual.resultados.has(classe_final):
		return _no_atual.resultados[classe_final].proximo
	return _no_atual.proximo

func responder_texto(valor: String) -> void:
	variaveis[_no_atual.variavel] = valor
	_registrar("Você", Color.WHITE, valor)
	_ir_para(_no_atual.proximo)

func escolher(indice: int) -> void:
	if indice < 0 or indice >= _opcoes_visiveis.size():
		return
	var opcao := _opcoes_visiveis[indice]
	_registrar("Você", Color.WHITE, _substituir(opcao.texto))
	_escolhas[_no_atual.id] = opcao
	_ultima_pergunta = _no_atual.id
	for classe in opcao.pontos:
		pontos[classe] = pontos.get(classe, 0) + opcao.pontos[classe]
	for chave in opcao.define:
		variaveis[chave] = opcao.define[chave]
		if not _chaves_definidas.has(chave):
			_chaves_definidas.append(chave)
	if opcao.reiniciar:
		_zerar()
	_ir_para(opcao.proximo)

func reiniciar(destino: String = "") -> void:
	_zerar()
	_ir_para(destino if destino != "" else _dialogo.reinicio)

func _ir_para(id_no: String)-> void:
	_no_atual = _indice[id_no]
	match _no_atual.tipo:
		DialogoNode.Tipo.FALA:
			var p := _personagem(_no_atual)
			var texto := _substituir(_no_atual.texto)
			_registrar(p.nome, p.cor, texto)
			fala_exibida.emit(p.nome, p.cor, texto)
		DialogoNode.Tipo.PERGUNTA_EXTENSO:
			var p := _personagem(_no_atual)
			var texto := _substituir(_no_atual.texto)
			_registrar(p.nome, p.cor, texto)
			nome_solicitado.emit(p.nome, p.cor, texto)
		DialogoNode.Tipo.PERGUNTA_OPCOES:
			var p := _personagem(_no_atual)
			var texto := _substituir(_no_atual.texto)
			_registrar(p.nome, p.cor, texto)
			_opcoes_visiveis.clear()
			var rotulos: Array[String] = []
			for opcao in _no_atual.opcoes:
				if _condicao_ok(opcao):
					_opcoes_visiveis.append(opcao)
					rotulos.append(_substituir(opcao.texto))
			if rotulos.is_empty():
				push_error("DialogueRunner: o nó '%s' ficou sem opções visíveis." % id_no)
				return
			opcoes_exibidas.emit(p.nome, p.cor, texto, rotulos)
		DialogoNode.Tipo.RESULTADO:
			var p := _personagem(_no_atual)
			classe_final = _vencedora()
			var modelo := "(sem texto para %s)" % classe_final
			if _no_atual.resultados.has(classe_final):
				modelo = _no_atual.resultados[classe_final].texto
			var texto := _substituir(modelo)
			_registrar(p.nome, p.cor, texto)
			fala_exibida.emit(p.nome, p.cor, texto)
		DialogoNode.Tipo.FIM:
			dialogo_encerrado.emit()

func _personagem(no: DialogoNode) -> Personagem:
	return _dialogo.personagens[no.personagem]

func _substituir(texto: String) -> String:
	for chave in variaveis:
		texto = texto.replace("{" + chave + "}", str(variaveis[chave]))
	return texto

func _registrar(nome: String, cor: Color, texto: String) -> void:
	historico.append({"nome": nome, "cor": cor, "texto": texto})

func _condicao_ok(opcao: DialogoOpcao) -> bool:
	if opcao.condicao_variavel == "":
		return true
	return str(variaveis.get(opcao.condicao_variavel, "")) == opcao.condicao_valor

func _zerar() -> void:
	pontos.clear()
	historico.clear()
	_escolhas.clear()
	_ultima_pergunta = ""
	classe_final = ""
	for chave in _chaves_definidas:
		variaveis.erase(chave)
	_chaves_definidas.clear()

func _vencedora() -> String:
	if pontos.is_empty():
		return ""
	var maximo: int = pontos.values().max()
	var candidatas: Array = []
	for classe in pontos:
		if pontos[classe] == maximo:
			candidatas.append(classe)
	var criterios: Array[String] = [_ultima_pergunta]
	criterios.append_array(_dialogo.desempate)
	for id_no in criterios:
		if candidatas.size() <= 1:
			break
		if not _escolhas.has(id_no):
			continue
		var favorecidas: Array = []
		for classe in candidatas:
			if _escolhas[id_no].pontos.get(classe, 0) > 0:
				favorecidas.append(classe)
		if not favorecidas.is_empty():
			candidatas = favorecidas
	return candidatas[0]
