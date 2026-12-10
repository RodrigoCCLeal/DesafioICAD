class_name DialogoNode
extends Resource
enum Tipo{FALA, PERGUNTA_EXTENSO, PERGUNTA_OPCOES, RESULTADO, FIM}
@export var id: String
@export var tipo: Tipo
@export var personagem: String
@export var texto: String
@export var variavel: String
@export var proximo: String
@export var opcoes: Array[DialogoOpcao]
@export var resultados: Dictionary[String, DialogoResultado]
