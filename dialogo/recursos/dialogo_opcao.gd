class_name DialogoOpcao
extends Resource

@export var texto: String
@export var pontos: Dictionary[String, int] = {}
@export var proximo: String
@export var define: Dictionary[String, String] = {}
@export var condicao_variavel: String #se for vazio sempre aparece
@export var condicao_valor: String
@export var reiniciar: bool = false
