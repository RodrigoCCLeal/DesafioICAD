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

func iniciar(dialogo: Dialogo)->void:
	_dialogo = dialogo
	_indice.clear()
	for node in dialogo.nos:
		_indice[node.id]=node
	variaveis.clear()
	historico.clear()
	_ir_para(dialogo.inicio)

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
