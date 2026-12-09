Estrutura geral do JSON
 - personagens: dicionario de id -> nome de exibição e cor
 - inicio: id do primeiro nó
 - nos: dicionario de id->nó

Tipos de nós:
	fala, (personagem, texto, proximo)
	perguntaExtenso, (personagem, texto, variavel, proximo)
	perguntaOpcoes, (personagem, texto, opcoes)
	resultado (personagem, textos_por_classe, proximo)
	fim ()

Cada pergunta tem:
	texto dos botoes
	pontos que serao somados ao contador
	proximo

IDs sempre como nomes legiveis, nunca numeros magicos
Texto pode usar {player_name} para substituir pelo nome do jogador
Para esse desafio vou usar só o nome do jogador como valor especial
Vence a classe empatada dependente da ultima pergunta
Se ainda houver empate, vence a classe que ganhou pontos em q2_cont
