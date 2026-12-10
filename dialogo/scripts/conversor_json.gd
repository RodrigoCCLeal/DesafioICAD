@tool
extends EditorScript

const caminho_json:="res://dialogo/data/teste_personalidade.json"
const caminho_tres:="res://dialogo/data/teste_personalidade.tres"

const TIPOS := {
	"fala": DialogoNode.Tipo.FALA,
	"perguntaExtenso": DialogoNode.Tipo.PERGUNTA_EXTENSO,
	"perguntaOpcoes": DialogoNode.Tipo.PERGUNTA_OPCOES,
	"resultado": DialogoNode.Tipo.RESULTADO,
	"fim": DialogoNode.Tipo.FIM,
}

func _run() -> void:
	var r := DialogueLoader.carregar(caminho_json)
	if not r["erros"].is_empty():
		for e in r["erros"]:
			print("ERRO: ", e)
		print("Conversão cancelada: corrija o JSON primeiro.")
		return
	var dados: Dictionary = r["dados"]
	var dialogo := Dialogo.new()
	dialogo.inicio = dados["inicio"]
	dialogo.reinicio = dados.get("reinicio", "")
	for id_pergunta in dados.get("desempate", []):
		dialogo.desempate.append(id_pergunta)
	for id_personagem in dados["personagens"]:
		dialogo.personagens[id_personagem] = _converter_personagem(dados["personagens"][id_personagem])

	for id_no in dados["nos"]:
		dialogo.nos.append(_converter_no(id_no, dados["nos"][id_no]))
	var resultado := ResourceSaver.save(dialogo, caminho_tres)
	if resultado == OK:
		print("Salvo em ", caminho_tres, " (", dialogo.personagens.size(), " personagens, ", dialogo.nos.size(), " nós)")
	else:
		print("ERRO ao salvar. Código: ", resultado)

func _converter_opcao(d: Dictionary)->DialogoOpcao:
	var o:= DialogoOpcao.new()
	o.texto=d["texto"]
	o.proximo = d["proximo"]
	o.reiniciar = d.get("reiniciar", false)
	for classe in d["pontos"]:
		o.pontos[classe]=int(d["pontos"][classe])
	if d.has("define"):
		for variavel in d["define"]:
			o.define[variavel] = d["define"][variavel]
	if d.has("condicao"):
		o.condicao_variavel = d["condicao"]["variavel"]
		o.condicao_valor = d["condicao"]["valor"]
	return o

func _converter_no(id_no: String, d: Dictionary)->DialogoNode:
	var no := DialogoNode.new()
	no.id = id_no
	no.tipo = TIPOS[d["tipo"]]
	no.personagem = d.get("personagem", "")
	no.texto = d.get("texto", "")
	no.variavel = d.get("variavel", "")
	no.proximo = d.get("proximo", "")
	for opcao in d.get("opcoes", []):
		no.opcoes.append(_converter_opcao(opcao))
	var resultados: Dictionary = d.get("resultados", {})
	for classe in resultados:
		var r := DialogoResultado.new()
		r.texto = resultados[classe]["texto"]
		r.proximo = resultados[classe]["proximo"]
		no.resultados[classe] = r
	return no

func _converter_personagem(d: Dictionary) -> Personagem:
	var p := Personagem.new()
	p.nome = d["nome"]
	p.cor = Color.html(d["cor"])
	return p
