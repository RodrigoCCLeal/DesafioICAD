Estrutura geral do JSON
 - personagens: dicionario de id -> nome de exibição e cor
 - inicio: id do primeiro nó
 - reinicio: id do nó que voltamos em caso de restart
 - nos: dicionario de id->nó

Tipos de nós:
	fala, (personagem, texto, proximo)
	perguntaExtenso, (personagem, texto, variavel, proximo)
	perguntaOpcoes, (personagem, texto, opcoes)
	resultado (personagem, resultados) - resultados: por classe, com texto e proximo
	fim ()

Cada opcao tem:
	texto dos botoes
	pontos que serao somados ao contador
	proximo
	condicao para a opcao aparecer
	variavel e o valor que aquela opcao define
	reiniciar

IDs sempre como nomes legiveis, nunca numeros magicos
Texto pode usar {player_name} para substituir pelo nome do jogador
Para esse desafio vou usar só o nome do jogador como valor especial
Vence a classe empatada dependente da ultima pergunta
Se ainda houver empate, vence a classe que ganhou pontos em q2_cont
