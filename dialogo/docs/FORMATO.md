Estrutura geral do JSON
 - personagens: dicionario de id -> nome de exibição e cor
 - inicio: id do primeiro nó
 - nos: dicionario de id->nó

Tipos de nós:
	fala, (personagem, texto, proximo)
	pergunta, (personagem, texto, opcoes)
	resultado (personagem, textos_por_classe)
	fim ()

Cada pergunta tem:
	texto dos botoes
	pontos que serao somados ao contador
	proximo

IDs sempre como nomes legiveis, nunca numeros magicos
Texto pode usar {player_name} para substituir pelo nome do jogador
Para esse desafio vou usar só o nome do jogador como valor especial
