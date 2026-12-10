extends EditorScript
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
