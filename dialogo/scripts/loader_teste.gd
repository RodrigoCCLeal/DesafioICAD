@tool
extends EditorScript

func _run()->void:
	var r:= DialogueLoader.carregar("res://dialogo/data/teste_personalidade.json")
	if r["erros"].is_empty():
		print("Nós carregados: ", r["dados"]["nos"].size())
	else:
		for e in r["erros"]:
			print("Erro: ", e)
