extends Control

@export var dialogo: Dialogo

@onready var nome_label: Label = %NomeLabel
@onready var texto_label: Label = %TextoLabel
@onready var opcoes: VBoxContainer = %Opcoes
@onready var entrada_nome: HBoxContainer = %EntradaNome
@onready var campo_nome: LineEdit = %CampoNome
@onready var botao_ok: Button = %BotaoOk
@onready var botao_continuar: Button = %BotaoContinuar

var runner := DialogueRunner.new()

func _ready() -> void:
	runner.fala_exibida.connect(_on_fala)
	runner.nome_solicitado.connect(_on_nome_solicitado)
	runner.opcoes_exibidas.connect(_on_opcoes)
	runner.dialogo_encerrado.connect(_on_encerrado)
	botao_continuar.pressed.connect(runner.avancar)
	botao_ok.pressed.connect(_enviar_nome)
	campo_nome.text_submitted.connect(func(_texto): _enviar_nome())
	runner.iniciar(dialogo)

func _on_fala(nome: String, cor: Color, texto: String) -> void:
	_mostrar(nome, cor, texto)
	botao_continuar.show()

func _on_nome_solicitado(nome: String, cor: Color, texto: String) -> void:
	_mostrar(nome, cor, texto)
	campo_nome.text = ""
	entrada_nome.show()
	campo_nome.grab_focus()

func _on_opcoes(nome: String, cor: Color, texto: String, rotulos: Array[String]) -> void:
	_mostrar(nome, cor, texto)
	for i in rotulos.size():
		var botao := Button.new()
		botao.text = rotulos[i]
		botao.pressed.connect(runner.escolher.bind(i))
		opcoes.add_child(botao)

func _on_encerrado() -> void:
	_esconder_controles()
	texto_label.text = "(fim)"

func _mostrar(nome: String, cor: Color, texto: String) -> void:
	_esconder_controles()
	nome_label.text = nome
	nome_label.add_theme_color_override("font_color", cor)
	texto_label.text = texto

func _esconder_controles() -> void:
	botao_continuar.hide()
	entrada_nome.hide()
	for botao in opcoes.get_children():
		opcoes.remove_child(botao)
		botao.queue_free()

func _enviar_nome() -> void:
	var nome := campo_nome.text.strip_edges()
	if nome == "":
		return
	runner.responder_texto(nome)
